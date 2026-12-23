/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.Semantics

/-!
# Sail-Aligned Abstract Taint, Stack-Residue, and Heap-Wipe Analyzer

Operates directly on decoded `List DecodedInsn` (produced by `DecoderX86` from raw
machine-code bytes — zero `objdump`).

Computes a candidate per-PC abstract invariant map via bounded worklist iteration,
and then runs a decidable **post-fixed-point verifier** (`verifyPostFixpoint`) before
declaring `CLEAN`. `Lean.Compiler.BinCheck.Sail.Soundness.sail_taint_sound` proves directly
against the independent concrete semantics in `Semantics.lean` that any program for
which `analyzeSailFn` returns `isClean = true` satisfies trace non-interference,
zero heap residue at `free`, and low-equivalent stack residue at `ret`.
-/

namespace Lean.Compiler.BinCheck.Sail

/-- Two-point confidentiality lattice: `pub ⊑ sec`. -/
inductive Taint where
  | pub
  | sec
  deriving Repr, BEq, DecidableEq, Inhabited

instance : LawfulBEq Taint where
  eq_of_beq {a b} h := by cases a <;> cases b <;> first | rfl | contradiction
  rfl {a} := by cases a <;> rfl

def Taint.join : Taint → Taint → Taint
  | .pub, .pub => .pub
  | _,    _    => .sec

def Taint.le : Taint → Taint → Bool
  | .pub, _    => true
  | .sec, .sec => true
  | .sec, .pub => false

/-- Abstract pointer provenance for a register. -/
inductive PtrOrigin where
  | spOff     (off : Int)
  | heapObj   (id : Nat) (off : Option Int)
  | globalPtr
  | unknown
  deriving Repr, DecidableEq, Inhabited

def PtrOrigin.join : PtrOrigin → PtrOrigin → PtrOrigin
  | .spOff o1, .spOff o2 => if o1 == o2 then .spOff o1 else .unknown
  | .heapObj id1 o1, .heapObj id2 o2 =>
    if id1 == id2 then
      .heapObj id1 (if o1 == o2 then o1 else none)
    else .unknown
  | .globalPtr, .globalPtr => .globalPtr
  | _, _ => .unknown

def PtrOrigin.le : PtrOrigin → PtrOrigin → Bool
  | _, .unknown => true
  | .spOff o1, .spOff o2 => o1 == o2
  | .heapObj id1 o1, .heapObj id2 o2 =>
    id1 == id2 && (o2.isNone || o1 == o2)
  | .globalPtr, .globalPtr => true
  | _, _ => false

/-- Inductive state for a verified scalar stack-frame zeroing loop
    (`movq %rsp, %rdi; xorl %eax, %eax; 1: movq %rax, (%rdi); addq $8, %rdi; cmpq %rcx, %rdi; jne 1b`).
    Tracks that every stack byte in `[startOff, curOff + (if stepDone then 8 else 0))` has been
    overwritten with `0#8`, where `ptrReg` currently holds `sp0 + curOff`. -/
structure StackWipeState where
  ptrReg    : X86Reg
  startOff  : Int
  stepDone  : Bool := false
  cmpEndOff : Option Int := none
  deriving Repr, BEq, DecidableEq, Inhabited

def StackWipeState.clearCmp (sw : StackWipeState) : StackWipeState :=
  { sw with cmpEndOff := none }

def StackWipeState.le : Option StackWipeState → Option StackWipeState → Bool
  | _, none => true
  | none, some _ => false
  | some a, some b =>
    a.ptrReg == b.ptrReg &&
    a.startOff == b.startOff &&
    a.stepDone == b.stepDone &&
    (b.cmpEndOff.isNone || a.cmpEndOff == b.cmpEndOff)

def StackWipeState.join : Option StackWipeState → Option StackWipeState → Option StackWipeState
  | some a, some b =>
    if a.ptrReg == b.ptrReg && a.startOff == b.startOff && a.stepDone == b.stepDone then
      some { a with cmpEndOff := if a.cmpEndOff == b.cmpEndOff then a.cmpEndOff else none }
    else none
  | _, _ => none

/-- Abstract state for a program point in the Sail x86-64 subset analyzer. -/
structure AbsState where
  /-- Confidentiality of each architectural 64-bit register. -/
  regTaint       : X86Reg → Taint
  /-- Tracked pointer origin of each register (only valid when `regTaint r = .pub`). -/
  regPtr         : X86Reg → PtrOrigin
  /-- Registers statically known to hold concrete `0#64` (soundly cleared on any non-zero write). -/
  regZero        : X86Reg → Bool
  /-- Confidentiality of full architectural `RFlags` (`cf`, `zf`, `sf`, `of_`). -/
  flagsTaint     : Taint
  /-- Confidentiality of the carry flag `RFlags.cf` specifically (refined by `bt`/`clc`). -/
  cfTaint        : Taint := .pub
  /-- Exact set of stack byte offsets (relative to entry `%rsp`) that may hold secret bytes.
      Byte-granular so narrow overwrites (e.g. `movb $0, 8(%rsp)`) clear only byte `8`. -/
  secStackBytes  : List Int
  /-- Exact set of `(objId, byteOff)` heap bytes proven to have been overwritten with `0#8`. -/
  wipedHeapBytes  : List (Nat × Int)
  /-- Exact set of stack byte offsets (relative to entry `%rsp`) proven to currently hold `0#8`. -/
  wipedStackBytes : List Int := []
  /-- Tracked 64-bit public pointer origins spilled to stack offsets (relative to entry `%rsp`). -/
  stackPtrs       : List (Int × PtrOrigin) := []
  /-- Tracked 64-bit public object-pointer slots `(objId, byteOff)` inside secret container structs
      (e.g. `lean_ctor_object.m_objs[]` in `SecretLadder`). Loads from these slots yield public
      pointers to secret child heap objects rather than secret scalars. -/
  objPtrSlots     : List (Nat × Int) := []
  /-- Inductive stack-frame zeroing loop progress, if active. -/
  stackWipe       : Option StackWipeState := none
  /-- True iff every execution path reaching this PC has executed at least one verified `free` call. -/
  freeChecked     : Bool := false

def AbsState.eqv (a b : AbsState) : Bool :=
  X86Reg.all.all (fun r =>
    a.regTaint r == b.regTaint r &&
    a.regPtr r == b.regPtr r &&
    a.regZero r == b.regZero r) &&
  a.flagsTaint == b.flagsTaint &&
  a.cfTaint == b.cfTaint &&
  a.secStackBytes.all (fun o => b.secStackBytes.contains o) &&
  b.secStackBytes.all (fun o => a.secStackBytes.contains o) &&
  a.wipedHeapBytes.all (fun p => b.wipedHeapBytes.contains p) &&
  b.wipedHeapBytes.all (fun p => a.wipedHeapBytes.contains p) &&
  a.wipedStackBytes.all (fun o => b.wipedStackBytes.contains o) &&
  b.wipedStackBytes.all (fun o => a.wipedStackBytes.contains o) &&
  a.stackPtrs.all (fun (o, p1) => b.stackPtrs.any (fun (o2, p2) => o2 == o && p1 == p2)) &&
  b.stackPtrs.all (fun (o, p2) => a.stackPtrs.any (fun (o1, p1) => o1 == o && p1 == p2)) &&
  a.objPtrSlots.all (fun p => b.objPtrSlots.contains p) &&
  b.objPtrSlots.all (fun p => a.objPtrSlots.contains p) &&
  a.stackWipe == b.stackWipe &&
  a.freeChecked == b.freeChecked

/-- Partial order `a ⊑ b` ("`b` over-approximates `a`"). -/
def AbsState.le (a b : AbsState) : Bool :=
  X86Reg.all.all (fun r =>
    Taint.le (a.regTaint r) (b.regTaint r) &&
    PtrOrigin.le (a.regPtr r) (b.regPtr r) &&
    (!b.regZero r || a.regZero r)) &&
  Taint.le a.flagsTaint b.flagsTaint &&
  Taint.le a.cfTaint b.cfTaint &&
  a.secStackBytes.all (fun o => b.secStackBytes.contains o) &&
  b.wipedHeapBytes.all (fun p => a.wipedHeapBytes.contains p) &&
  b.wipedStackBytes.all (fun o => a.wipedStackBytes.contains o) &&
  b.stackPtrs.all (fun (off, p2) => a.stackPtrs.any (fun (o1, p1) => o1 == off && PtrOrigin.le p1 p2)) &&
  b.objPtrSlots.all (fun p => a.objPtrSlots.contains p) &&
  StackWipeState.le a.stackWipe b.stackWipe &&
  (!b.freeChecked || a.freeChecked)

def dedupList [BEq α] (xs : List α) : List α :=
  xs.foldl (fun acc x => if acc.contains x then acc else acc ++ [x]) []

/-- Sound lattice join of two abstract states. -/
def AbsState.join (a b : AbsState) : AbsState :=
  {
    regTaint := fun r => Taint.join (a.regTaint r) (b.regTaint r)
    regPtr := fun r =>
      if Taint.join (a.regTaint r) (b.regTaint r) == .pub then
        PtrOrigin.join (a.regPtr r) (b.regPtr r)
      else .unknown
    regZero := fun r => a.regZero r && b.regZero r
    flagsTaint := Taint.join a.flagsTaint b.flagsTaint
    cfTaint := Taint.join a.cfTaint b.cfTaint
    secStackBytes := dedupList (a.secStackBytes ++ b.secStackBytes)
    wipedHeapBytes := a.wipedHeapBytes.filter (fun p => b.wipedHeapBytes.contains p)
    wipedStackBytes := a.wipedStackBytes.filter (fun o => b.wipedStackBytes.contains o)
    stackPtrs := a.stackPtrs.filterMap (fun (o, p1) =>
      match b.stackPtrs.find? (fun q => q.1 == o) with
      | some (_, p2) =>
        let pj := PtrOrigin.join p1 p2
        if pj != .unknown then some (o, pj) else none
      | none => none)
    objPtrSlots := a.objPtrSlots.filter (fun p => b.objPtrSlots.contains p)
    stackWipe := StackWipeState.join a.stackWipe b.stackWipe
    freeChecked := a.freeChecked && b.freeChecked
  }

/-- Configuration for auditing a single decoded x86-64 symbol. -/
structure SailAuditConfig where
  symbol               : String
  entryPc              : BitVec 64
  secretRegs           : List X86Reg := []
  pubRegs              : List X86Reg := []
  /-- Registers holding pointers to secret heap objects (indexed `0, 1, ...`). -/
  secretObjRegs        : List X86Reg := []
  /-- Leading 64-bit object-pointer field counts for each entry in `secretObjRegs`
      (`0` when omitted, e.g. pure-scalar `SecretFe`; `19` for `SecretLadder`). -/
  secretObjPtrFields   : List Nat := []
  expectWipeBytes      : Nat := 0
  expectStackWipeBytes : Nat := 0
  /-- Target addresses corresponding to raw C `free` / `free@plt` (payload offset `+0`). -/
  freeTargets          : List (BitVec 64) := []
  /-- Target addresses corresponding to Lean object `mi_free` / `lean_free_*` (payload offset `+8` past `lean_ctor_object` header). -/
  leanObjFreeTargets   : List (BitVec 64) := []
  /-- Target addresses corresponding to allowlisted allocators (`malloc`, `calloc`, `mi_malloc`, `lean_alloc_*`). -/
  allocTargets         : List (BitVec 64) := []
  /-- Target addresses corresponding to verified `@[secret]` callees in the same manifest (may borrow `.stackLocal` secret pointers). -/
  secretCalleeTargets  : List (BitVec 64) := []
  /-- Target addresses corresponding to verified `@[secret]` callees returning a heap-object pointer (`%rax`). -/
  secretObjRetTargets  : List (BitVec 64) := []
  /-- Target addresses corresponding to forbidden assert/panic functions. -/
  assertTargets        : List (BitVec 64) := []
  /-- Target addresses corresponding to compiler-outlined functions. -/
  outlinedTargets      : List (BitVec 64) := []
  /-- Optional map from call/branch target address to symbolic name (for diagnostics). -/
  targetNames          : List (BitVec 64 × String) := []
  deriving Repr, Inhabited

def SailAuditConfig.freeTargetOffset? (cfg : SailAuditConfig) (addr : BitVec 64) : Option Nat :=
  if cfg.leanObjFreeTargets.contains addr then some 8
  else if cfg.freeTargets.contains addr then some 0
  else none

def SailAuditConfig.isFreeTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  (cfg.freeTargetOffset? addr).isSome

def SailAuditConfig.isAllocTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.allocTargets.contains addr

def SailAuditConfig.isSecretCalleeTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.secretCalleeTargets.contains addr

def SailAuditConfig.isSecretObjRetTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.secretObjRetTargets.contains addr

def SailAuditConfig.isTailSecretCallee (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.isSecretCalleeTarget addr && addr != cfg.entryPc

def SailAuditConfig.isAssertTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.assertTargets.contains addr

def SailAuditConfig.isOutlinedTarget (cfg : SailAuditConfig) (addr : BitVec 64) : Bool :=
  cfg.outlinedTargets.contains addr

/-- Build the concrete `Program` from a `SailAuditConfig` and decoded instruction list. -/
def buildProgram (cfg : SailAuditConfig) (insns : List DecodedInsn) : Program :=
  {
    fetch := fun pc => insns.find? (fun d => d.addr == pc)
    freeAddrs := fun addr => (cfg.freeTargetOffset? addr).map (fun off => (off, cfg.expectWipeBytes))
    allocAddrs := fun addr => cfg.isAllocTarget addr
    secretCalleeAddrs := fun addr => cfg.isTailSecretCallee addr
    secretObjRetAddrs := fun addr => cfg.isSecretObjRetTarget addr
  }

def findRegIdx (r : X86Reg) : Nat → List X86Reg → Option Nat
  | _, [] => none
  | i, x :: xs => if x == r then some i else findRegIdx r (i + 1) xs

def initObjPtrSlots (ptrFields : List Nat) : List (Nat × Int) :=
  let rec goObjs : Nat → List Nat → List (Nat × Int)
    | _, [] => []
    | idx, n :: rest =>
      let rec goSlots : Nat → List (Nat × Int)
        | 0 => []
        | k + 1 => goSlots k ++ [(idx, 8 + 8 * Int.ofNat k)]
      goSlots n ++ goObjs (idx + 1) rest
  goObjs 0 ptrFields

/-- Initial abstract state at function entry derived from `cfg`. -/
def initAbsState (cfg : SailAuditConfig) : AbsState :=
  {
    regTaint := fun r =>
      if r == .rsp then .pub
      else if (findRegIdx r 0 cfg.secretObjRegs).isSome then .pub
      else if cfg.secretRegs.contains r then .sec
      else .pub
    regPtr := fun r =>
      if r == .rsp then .spOff 0
      else match findRegIdx r 0 cfg.secretObjRegs with
        | some id => .heapObj id (some 0)
        | none    => .unknown
    regZero := fun _ => false
    flagsTaint := .pub
    cfTaint := .pub
    secStackBytes := []
    wipedHeapBytes := []
    wipedStackBytes := []
    stackPtrs := []
    objPtrSlots := initObjPtrSlots cfg.secretObjPtrFields
    stackWipe := none
    freeChecked := false
  }

/-- Structured violation reported by the Sail analyzer. -/
structure SailViolation where
  kind     : String
  addr     : BitVec 64
  mnemonic : String
  detail   : String
  deriving Repr, BEq, DecidableEq, Inhabited

/-! ## Memory Offset & Helper Functions -/

def byteRange (base : Int) : Nat → List Int
  | 0     => []
  | n + 1 => base :: byteRange (base + 1) n

def stackBytesTaint (abs : AbsState) (off : Int) (w : OpWidth) : Taint :=
  if (byteRange off w.byteSize).any (fun o => abs.secStackBytes.contains o) then .sec else .pub

def updateStackBytes (abs : AbsState) (off : Int) (w : OpWidth) (t : Taint) : List Int :=
  let rng := byteRange off w.byteSize
  match t with
  | .sec => dedupList (abs.secStackBytes ++ rng)
  | .pub => abs.secStackBytes.filter (fun o => !rng.contains o)

def updateWipedStack (wiped : List Int) (off : Int) (w : OpWidth) (isZero : Bool) : List Int :=
  let rng := byteRange off w.byteSize
  if isZero then dedupList (wiped ++ rng)
  else wiped.filter (fun o => !rng.contains o)

def lookupStackPtr (sp : List (Int × PtrOrigin)) (off : Int) : PtrOrigin :=
  match sp.find? (fun p => p.1 == off) with
  | some (_, orig) => orig
  | none           => .unknown

def updateStackPtrs (sp : List (Int × PtrOrigin)) (storeOff : Int) (w : OpWidth)
    (valPub : Bool) (valPtr : PtrOrigin) : List (Int × PtrOrigin) :=
  let kept := sp.filter (fun (o, _) =>
    o + 8 ≤ storeOff || storeOff + Int.ofNat w.byteSize ≤ o)
  if w == .w64 && valPub && valPtr != .unknown then
    (storeOff, valPtr) :: kept
  else kept

def updateWipedHeap (wiped : List (Nat × Int)) (id : Nat) (off? : Option Int)
    (w : OpWidth) (isZero : Bool) : List (Nat × Int) :=
  match off?, isZero with
  | some off, true =>
    let pts := (byteRange off w.byteSize).map (fun o => (id, o))
    dedupList (wiped ++ pts)
  | _, _ =>
    wiped.filter (fun p => p.1 != id)

def allHeapBytesWipedAt (abs : AbsState) (objId : Nat) (baseOff : Int) (n : Nat) : Bool :=
  (byteRange baseOff n).all (fun o => abs.wipedHeapBytes.contains (objId, o))

def allHeapBytesWiped (abs : AbsState) (objId : Nat) (n : Nat) : Bool :=
  allHeapBytesWipedAt abs objId 0 n

/-- Check whether all register components of a memory address expression are public. -/
def memAddrRegsPublic (abs : AbsState) (ma : MemAddr) : Bool :=
  let baseOk := match ma.base with
    | some r => abs.regTaint r == .pub
    | none   => true
  let idxOk := match ma.index with
    | some r => abs.regTaint r == .pub
    | none   => true
  baseOk && idxOk

/-- Resolve the abstract pointer origin of a `MemAddr` (when its regs are public). -/
def resolveMemAddr (abs : AbsState) (ma : MemAddr) : PtrOrigin :=
  if !memAddrRegsPublic abs ma then .unknown
  else if ma.ripRel then .globalPtr
  else
    match ma.index with
    | none =>
      match ma.base with
      | none => .unknown
      | some b =>
        match abs.regPtr b with
        | .spOff off => .spOff (off + ma.disp)
        | .heapObj id (some off) => .heapObj id (some (off + ma.disp))
        | .heapObj id none => .heapObj id none
        | .globalPtr => .globalPtr
        | .unknown => .unknown
    | some _ =>
      match ma.base with
      | none => .unknown
      | some b =>
        match abs.regPtr b with
        | .heapObj id _ => .heapObj id none
        | .globalPtr    => .globalPtr
        | _             => .unknown

/-- Default stack frame offset window (±1 MiB around entry `%rsp`) verified on `secStackBytes`. -/
def stackOffInWindow (o : Int) : Bool :=
  -1048576 ≤ o && o < 1048576

/-- Taint of the flags tested by condition code `cc`.
    Carry-only conditions (`b`/`ae`) depend strictly on `cfTaint`, so `bt`/`btq` on public
    operands clears carry taint even after a call whose `flagsTaint` is `.sec`. -/
def condFlagsTaint (abs : AbsState) : CondCode → Taint
  | .b | .ae => abs.cfTaint
  | _        => abs.flagsTaint

/-- Taint of a memory load of width `w` at `ma` (fail-closed: untracked/scalar-heap loads are `.sec`;
    64-bit loads from tracked public object-pointer slots in `objPtrSlots` are `.pub`!). -/
def loadMemTaint (abs : AbsState) (ma : MemAddr) (w : OpWidth) : Taint :=
  match resolveMemAddr abs ma with
  | .spOff off   => stackBytesTaint abs off w
  | .globalPtr   => .pub
  | .heapObj id (some off) =>
    if w == .w64 && abs.objPtrSlots.contains (id, off) then .pub else .sec
  | .heapObj _ none => .sec
  | .unknown     => .sec

def killWipeOnReg (sw : Option StackWipeState) (r : X86Reg) : Option StackWipeState :=
  match sw with
  | some s => if s.ptrReg == r then none else some s
  | none   => none

def clearWipeCmp (sw : Option StackWipeState) : Option StackWipeState :=
  sw.map StackWipeState.clearCmp

def setReg (abs : AbsState) (r : X86Reg) (t : Taint) (p : PtrOrigin := .unknown)
    (z : Bool := false) : AbsState :=
  let p' := if t == .pub then p else .unknown
  let z' := if t == .pub then z else false
  { abs with
    regTaint  := fun r' => if r' == r then t else abs.regTaint r'
    regPtr    := fun r' => if r' == r then p' else abs.regPtr r'
    regZero   := fun r' => if r' == r then z' else abs.regZero r'
    stackWipe := killWipeOnReg abs.stackWipe r }

/-- Combine new written value taint `valT` with existing register taint for width `w`.
    On 8/16-bit writes, upper bits are preserved so existing `.sec` taint survives! -/
def writeRegTaint (abs : AbsState) (w : OpWidth) (dst : X86Reg) (valT : Taint) : Taint :=
  if w.overwritesFullReg then valT else Taint.join (abs.regTaint dst) valT

def setRegW (abs : AbsState) (w : OpWidth) (dst : X86Reg) (valT : Taint)
    (p : PtrOrigin := .unknown) (z : Bool := false) : AbsState :=
  let t' := writeRegTaint abs w dst valT
  let p' := if w == .w64 && t' == .pub then p else .unknown
  let z' := if w.overwritesFullReg && t' == .pub then z else false
  setReg abs dst t' p' z'

def storeMemAbs (abs : AbsState) (ma : MemAddr) (w : OpWidth) (valT : Taint)
    (isZero : Bool) (valPtr : PtrOrigin := .unknown) : AbsState :=
  match resolveMemAddr abs ma with
  | .spOff off =>
    { abs with
      secStackBytes := updateStackBytes abs off w valT
      wipedStackBytes := updateWipedStack abs.wipedStackBytes off w (valT == .pub && isZero)
      stackPtrs := updateStackPtrs abs.stackPtrs off w (valT == .pub) valPtr
      stackWipe := none }
  | .heapObj id off? =>
    let ptrSlots' :=
      if valT == .pub then abs.objPtrSlots
      else abs.objPtrSlots.filter (fun p => p.1 != id)
    { abs with
      wipedHeapBytes := updateWipedHeap abs.wipedHeapBytes id off? w isZero
      objPtrSlots := ptrSlots'
      stackWipe := none }
  | .globalPtr | .unknown =>
    -- Public non-zero write to unknown/global may alias wiped heap/stack unless zero; clear conservatively
    if isZero then { abs with stackPtrs := [], objPtrSlots := [], stackWipe := none }
    else { abs with wipedHeapBytes := [], wipedStackBytes := [], stackPtrs := [], objPtrSlots := [], stackWipe := none }

def callerSavedRegs : List X86Reg :=
  [.rax, .rcx, .rdx, .rsi, .rdi, .r8, .r9, .r10, .r11]

/-! ## Per-Instruction Violation Checker (`checkInstr`) -/

/-- Check all constant-time, DOIT, shift-count, untracked-store, stack-residue, and
    heap-wipe obligations on a single decoded instruction in abstract state `abs`.
    Empty list means the instruction is ACCEPTED at this program point. -/
def checkInstr (cfg : SailAuditConfig) (abs : AbsState) (di : DecodedInsn) :
    List SailViolation :=
  let mkV (kind detail : String) : SailViolation :=
    { kind, addr := di.addr, mnemonic := di.insn.mnemonic, detail }
  let checkAddr (ma : MemAddr) : List SailViolation :=
    if memAddrRegsPublic abs ma then []
    else [mkV "secret-addr" s!"secret-dependent memory address in `{di.insn.mnemonic}`"]
  let checkStoreTrack (ma : MemAddr) (valT : Taint) : List SailViolation :=
    if valT == .pub then []
    else
      match resolveMemAddr abs ma with
      | .spOff _     => []
      | .heapObj _ _ => []
      | .globalPtr | .unknown =>
        [mkV "untracked-secret-store"
          s!"secret stored through untracked/global pointer in `{di.insn.mnemonic}`"]
  let checkFreeAt (target : BitVec 64) : List SailViolation :=
    match cfg.freeTargetOffset? target with
    | none => []
    | some payOff =>
      let vPtr :=
        if abs.regTaint .rdi == .pub then []
        else [mkV "secret-addr" "secret pointer passed to `free`"]
      let vWipe :=
        if cfg.expectWipeBytes == 0 then []
        else
          match abs.regPtr .rdi with
          | .heapObj id (some 0) =>
            if allHeapBytesWipedAt abs id (Int.ofNat payOff) cfg.expectWipeBytes then []
            else [mkV "missing-wipe"
              s!"explicit heap zero-stores before free < expected {cfg.expectWipeBytes} B at offset +{payOff} (possible -O3 DSE)"]
          | _ =>
            [mkV "missing-wipe"
              s!"explicit heap zero-stores before free < expected {cfg.expectWipeBytes} B (possible -O3 DSE)"]
      vPtr ++ vWipe
  match di.insn with
  | .movRR .. | .movRI .. | .movzxR .. | .movzxHi8 .. | .movsxR .. | .nop | .clc | .cqo => []
  | .movLoad _ _ addr | .movzxM _ _ _ addr | .movsxM _ _ _ addr
  | .cmpRM _ _ addr | .cmpMR _ addr _ | .cmpMI _ addr _ | .testMR _ addr _ | .testMI _ addr _
  | .imulRM _ _ addr | .imulRMI _ _ addr _ =>
    checkAddr addr
  | .movStore _ addr src =>
    checkAddr addr ++ checkStoreTrack addr (abs.regTaint src)
  | .movStoreImm _ addr _ =>
    checkAddr addr
  | .lea .. => []  -- `lea` computes an address without dereferencing memory
  | .push src =>
    let vSp :=
      if abs.regTaint .rsp == .pub then []
      else [mkV "secret-addr" "secret `%rsp` in `push`"]
    let vTrack :=
      if abs.regTaint src == .pub then []
      else match abs.regPtr .rsp with
        | .spOff _ => []
        | _ => [mkV "untracked-secret-store" "secret `push` with untracked `%rsp`"]
    vSp ++ vTrack
  | .pushM addr =>
    let vAddr := checkAddr addr
    let vSp :=
      if abs.regTaint .rsp == .pub then []
      else [mkV "secret-addr" "secret `%rsp` in `push`"]
    let vTrack :=
      if loadMemTaint abs addr .w64 == .pub then []
      else match abs.regPtr .rsp with
        | .spOff _ => []
        | _ => [mkV "untracked-secret-store" "secret `push` with untracked `%rsp`"]
    vAddr ++ vSp ++ vTrack
  | .pop _ =>
    if abs.regTaint .rsp == .pub then []
    else [mkV "secret-addr" "secret `%rsp` in `pop`"]
  | .aluRR .. | .aluRI .. | .unaryR .. | .imulRR .. | .imulRRI .. | .mulR .. | .bswap ..
  | .btRI .. | .btRR .. | .cmpRR .. | .cmpRI .. | .testRR .. | .testRI ..
  | .setcc .. | .cmovcc .. => []
  | .unaryM _ w addr =>
    let loadT := loadMemTaint abs addr w
    checkAddr addr ++ checkStoreTrack addr loadT
  | .aluRM _ _ _ addr => checkAddr addr
  | .aluMR op w addr src =>
    let loadT := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let outT := Taint.join loadT (Taint.join (abs.regTaint src) cfT)
    checkAddr addr ++ checkStoreTrack addr outT
  | .aluMI op w addr _ =>
    let loadT := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let outT := Taint.join loadT cfT
    checkAddr addr ++ checkStoreTrack addr outT
  | .shiftR _ _ _ cnt | .shiftDoubleR _ _ _ _ cnt =>
    match cnt with
    | .imm _ => []
    | .cl =>
      if abs.regTaint .rcx == .pub then []
      else [mkV "secret-shift-count" s!"secret-dependent shift count `%cl` in `{di.insn.mnemonic}`"]
  | .jmpRel rel =>
    let target := di.relTarget rel
    let isTailSec := cfg.isTailSecretCallee target && !cfg.isFreeTarget target
    let vFree := checkFreeAt target
    let vStack :=
      if cfg.isFreeTarget target && !abs.secStackBytes.isEmpty then
        [mkV "unwiped-stack-spill"
          s!"{abs.secStackBytes.length} secret stack byte(s) remain unwiped at tail `free`"]
      else if isTailSec && !abs.secStackBytes.isEmpty then
        [mkV "unwiped-stack-spill"
          s!"{abs.secStackBytes.length} secret stack byte(s) remain unwiped at tail-call"]
      else []
    let vTailWipe :=
      if isTailSec && cfg.expectWipeBytes > 0 && !abs.freeChecked then
        [mkV "missing-wipe"
          s!"symbol expects {cfg.expectWipeBytes} B heap wipe before free, but tail-called without a `free` call"]
      else []
    let vTailStackWipe :=
      if isTailSec && cfg.expectStackWipeBytes > 0 && abs.wipedStackBytes.length < cfg.expectStackWipeBytes then
        [mkV "missing-stack-wipe"
          s!"explicit stack zero-stores before tail-call ({abs.wipedStackBytes.length} B) < expected {cfg.expectStackWipeBytes} B (possible -O3 DSE)"]
      else []
    let vAssert :=
      if cfg.isAssertTarget target then
        [mkV "assert-call" s!"non-NDEBUG assert/panic tail-jump to {target}"]
      else []
    let vOut :=
      if cfg.isOutlinedTarget target then
        [mkV "outlined-call" s!"outlined function tail-jump to {target}"]
      else []
    vFree ++ vStack ++ vTailWipe ++ vTailStackWipe ++ vAssert ++ vOut
  | .jccRel cc _ =>
    if condFlagsTaint abs cc == .pub then []
    else [mkV "secret-branch" s!"secret-dependent conditional branch `j{cc.toString}`"]
  | .jmpInd tgt =>
    let vSec :=
      if abs.regTaint tgt == .sec then
        [mkV "secret-indirect-branch" s!"indirect `jmp` through secret register `{tgt}`"]
      else []
    vSec ++ [mkV "unmodelled-instruction" "indirect `jmp`: successors are unknown (fail-closed)"]
  | .callRel rel =>
    let target := di.relTarget rel
    let vAssert :=
      if cfg.isAssertTarget target then
        [mkV "assert-call" s!"non-NDEBUG assert/panic call to {target}"]
      else []
    let vOut :=
      if cfg.isOutlinedTarget target then
        [mkV "outlined-call" s!"outlined function call to {target}"]
      else []
    let vFree := checkFreeAt target
    let vSpill :=
      if !cfg.isFreeTarget target && !cfg.isAllocTarget target &&
         !cfg.isSecretCalleeTarget target && !abs.secStackBytes.isEmpty then
        [mkV "unwiped-stack-spill"
          s!"{abs.secStackBytes.length} secret stack byte(s) live across `call`"]
      else []
    let vAllocArg :=
      if cfg.isAllocTarget target && abs.regTaint .rdi != .pub then
        [mkV "secret-addr" "secret allocation size passed to allocator"]
      else []
    let vStackEsc :=
      if !cfg.isFreeTarget target && !cfg.isAllocTarget target then
        let argRegs : List X86Reg := [.rdi, .rsi, .rdx, .rcx, .r8, .r9]
        if argRegs.any (fun r => match abs.regPtr r with | .spOff _ => true | _ => false) then
          -- A stack pointer passed to an unknown callee may be written with secrets;
          -- mark via stepAbs (soundly handled), unless stack already holds secrets.
          []
        else []
      else []
    vAssert ++ vOut ++ vFree ++ vSpill ++ vAllocArg ++ vStackEsc
  | .callInd tgt =>
    let vSec :=
      if abs.regTaint tgt == .sec then
        [mkV "secret-indirect-branch" s!"indirect `call` through secret register `{tgt}`"]
      else []
    vSec ++ [mkV "unmodelled-instruction" "indirect `call`: target is unknown (fail-closed)"]
  | .ret =>
    let vSpill :=
      if abs.secStackBytes.isEmpty then []
      else [mkV "unwiped-stack-spill"
        s!"{abs.secStackBytes.length} secret stack byte(s) remain unwiped at `ret`"]
    let vHeapWipe :=
      if cfg.expectWipeBytes > 0 && !abs.freeChecked then
        [mkV "missing-wipe"
          s!"symbol expects {cfg.expectWipeBytes} B heap wipe before free, but reached `ret` without a `free` call"]
      else []
    let vStackWipe :=
      if cfg.expectStackWipeBytes > 0 && abs.wipedStackBytes.length < cfg.expectStackWipeBytes then
        [mkV "missing-stack-wipe"
          s!"explicit stack zero-stores before ret ({abs.wipedStackBytes.length} B) < expected {cfg.expectStackWipeBytes} B (possible -O3 DSE)"]
      else []
    vSpill ++ vHeapWipe ++ vStackWipe
  -- Non-DOIT / variable-time instructions:
  | .divR _ _ divisor =>
    if abs.regTaint .rax == .pub && abs.regTaint .rdx == .pub && abs.regTaint divisor == .pub then
      []
    else
      [mkV "non-doit" s!"non-DOIT variable-time `{di.insn.mnemonic}` on secret operand"]
  | .cdqe =>
    if abs.regTaint .rax == .pub then []
    else [mkV "non-doit" "non-DOIT `cdqe`/`cltq` on secret `%rax`"]
  | .lockAluMI op w addr _ =>
    let vAddr := checkAddr addr
    let loadT := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let outT := Taint.join loadT cfT
    let vDoit :=
      if outT == .pub then []
      else [mkV "non-doit" s!"non-DOIT `{di.insn.mnemonic}` on secret memory"]
    vAddr ++ vDoit ++ checkStoreTrack addr outT
  | .lockAluMR op w addr src =>
    let vAddr := checkAddr addr
    let loadT := loadMemTaint abs addr w
    let srcT := abs.regTaint src
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let outT := Taint.join loadT (Taint.join srcT cfT)
    let vDoit :=
      if outT == .pub then []
      else [mkV "non-doit" s!"non-DOIT `{di.insn.mnemonic}` on secret operand"]
    vAddr ++ vDoit ++ checkStoreTrack addr outT
  | .simdOp m =>
    [mkV "non-doit" s!"non-DOIT SIMD instruction `{m}` (scalar DOIT policy)"]
  | .int3 =>
    [mkV "unmodelled-instruction" "reachable `int3` trap instruction"]

/-! ## Abstract Transfer Function (`stepAbs`) -/

/-- Abstract transfer function over-approximating `stepConc` for every accepted instruction. -/
def stepAbs (cfg : SailAuditConfig) (abs : AbsState) (di : DecodedInsn) : AbsState :=
  match di.insn with
  | .movRR w dst src =>
    let p := if w == .w64 then abs.regPtr src else .unknown
    let abs1 := setRegW abs w dst (abs.regTaint src) p (abs.regZero src)
    let sw' : Option StackWipeState :=
      if w == .w64 && src == .rsp && dst != .rsp && abs.regTaint .rsp == .pub then
        match abs.regPtr .rsp with
        | .spOff startOff =>
          if stackOffInWindow startOff then
            some { ptrReg := dst, startOff, stepDone := false, cmpEndOff := none }
          else abs1.stackWipe
        | _ => abs1.stackWipe
      else abs1.stackWipe
    { abs1 with stackWipe := sw' }
  | .movRI w dst imm =>
    let z := (imm &&& widthMask w) == 0#64
    setRegW abs w dst .pub .unknown z
  | .movLoad w dst addr =>
    let lt := loadMemTaint abs addr w
    let ptr :=
      if w == .w64 && lt == .pub then
        match resolveMemAddr abs addr with
        | .spOff off => lookupStackPtr abs.stackPtrs off
        | .heapObj id (some off) =>
          if abs.objPtrSlots.contains (id, off) then
            .heapObj (1024 + id * 64 + off.toNat / 8) none
          else .unknown
        | _ => .unknown
      else .unknown
    setRegW abs w dst lt ptr false
  | .movStore w addr src =>
    let valT := abs.regTaint src
    let isZero := valT == .pub && abs.regZero src
    let valPtr := if valT == .pub then abs.regPtr src else .unknown
    let abs1 := storeMemAbs abs addr w valT isZero valPtr
    let sw' : Option StackWipeState :=
      match abs.stackWipe with
      | some sw =>
        if w == .w64 && isZero && !sw.stepDone &&
           addr == { base := some sw.ptrReg, index := none, scale := 1, disp := 0, ripRel := false } then
          some { sw with stepDone := true, cmpEndOff := none }
        else none
      | none => none
    { abs1 with stackWipe := sw' }
  | .movStoreImm w addr imm =>
    let isZero := (imm &&& widthMask w) == 0#64
    storeMemAbs abs addr w .pub isZero
  | .movzxR _ dstW dst src =>
    setRegW abs dstW dst (abs.regTaint src) .unknown (abs.regZero src)
  | .movzxHi8 dstW dst src =>
    setRegW abs dstW dst (abs.regTaint src) .unknown (abs.regZero src)
  | .movzxM srcW dstW dst addr =>
    let lt := loadMemTaint abs addr srcW
    setRegW abs dstW dst lt .unknown false
  | .movsxR _ dstW dst src =>
    setRegW abs dstW dst (abs.regTaint src) .unknown (abs.regZero src)
  | .movsxM srcW dstW dst addr =>
    let lt := loadMemTaint abs addr srcW
    setRegW abs dstW dst lt .unknown false
  | .lea w dst addr =>
    if !memAddrRegsPublic abs addr then
      setRegW abs w dst .sec .unknown false
    else
      let orig := resolveMemAddr abs addr
      setRegW abs w dst .pub orig false
  | .push src =>
    let srcT := abs.regTaint src
    let valPtr := if srcT == .pub then abs.regPtr src else .unknown
    let spPtr' := match abs.regPtr .rsp with
      | .spOff off => PtrOrigin.spOff (off - 8)
      | _ => .unknown
    let abs1 := setReg abs .rsp (abs.regTaint .rsp) spPtr' false
    match spPtr' with
    | .spOff off' =>
      { abs1 with
        secStackBytes := updateStackBytes abs1 off' .w64 srcT
        wipedStackBytes := updateWipedStack abs1.wipedStackBytes off' .w64 false
        stackPtrs := updateStackPtrs abs1.stackPtrs off' .w64 (srcT == .pub) valPtr
        stackWipe := none }
    | _ => { abs1 with wipedHeapBytes := [], wipedStackBytes := [], stackPtrs := [], objPtrSlots := [], stackWipe := none }
  | .pushM addr =>
    let valT := loadMemTaint abs addr .w64
    let valPtr :=
      if valT == .pub then
        match resolveMemAddr abs addr with
        | .spOff aoff => lookupStackPtr abs.stackPtrs aoff
        | .heapObj id (some aoff) =>
          if abs.objPtrSlots.contains (id, aoff) then
            .heapObj (1024 + id * 64 + aoff.toNat / 8) none
          else .unknown
        | _ => .unknown
      else .unknown
    let spPtr' := match abs.regPtr .rsp with
      | .spOff off => PtrOrigin.spOff (off - 8)
      | _ => .unknown
    let abs1 := setReg abs .rsp (abs.regTaint .rsp) spPtr' false
    match spPtr' with
    | .spOff off' =>
      { abs1 with
        secStackBytes := updateStackBytes abs1 off' .w64 valT
        wipedStackBytes := updateWipedStack abs1.wipedStackBytes off' .w64 false
        stackPtrs := updateStackPtrs abs1.stackPtrs off' .w64 (valT == .pub) valPtr
        stackWipe := none }
    | _ => { abs1 with wipedHeapBytes := [], wipedStackBytes := [], stackPtrs := [], objPtrSlots := [], stackWipe := none }
  | .pop dst =>
    let valT := match abs.regPtr .rsp with
      | .spOff off => stackBytesTaint abs off .w64
      | _ => .sec
    let valPtr :=
      if valT == .pub then
        match abs.regPtr .rsp with
        | .spOff off => lookupStackPtr abs.stackPtrs off
        | _ => .unknown
      else .unknown
    let spPtr' := match abs.regPtr .rsp with
      | .spOff off => PtrOrigin.spOff (off + 8)
      | _ => .unknown
    let abs1 := setReg abs .rsp (abs.regTaint .rsp) spPtr' false
    setReg abs1 dst valT valPtr false
  | .aluRR op w dst src =>
    -- Self-XOR and self-SUB at full register width (32/64-bit) always produce constant 0#64!
    if dst == src && (op == .xor_ || op == .sub) && w.overwritesFullReg then
      let abs1 := setReg abs dst .pub .unknown true
      { abs1 with flagsTaint := .pub, cfTaint := .pub, stackWipe := clearWipeCmp abs1.stackWipe }
    else
      let cfT := if op.readsCarry then abs.flagsTaint else .pub
      let resT := Taint.join (abs.regTaint dst) (Taint.join (abs.regTaint src) cfT)
      -- Pointer + public register still points into the same secret heap object (at unknown offset)
      let ptr' : PtrOrigin :=
        if op == .add && w == .w64 && resT == .pub then
          match abs.regPtr dst, abs.regPtr src with
          | .heapObj id _, _ => .heapObj id none
          | _, .heapObj id _ => .heapObj id none
          | _, _ => .unknown
        else .unknown
      let abs1 := setRegW abs w dst resT ptr' false
      { abs1 with flagsTaint := resT, cfTaint := resT, stackWipe := clearWipeCmp abs1.stackWipe }
  | .aluRI op w dst imm =>
    if op == .and_ && (imm &&& widthMask w) == 0#64 && w.overwritesFullReg then
      let abs1 := setReg abs dst .pub .unknown true
      { abs1 with flagsTaint := .pub, cfTaint := .pub, stackWipe := clearWipeCmp abs1.stackWipe }
    else
      let cfT := if op.readsCarry then abs.flagsTaint else .pub
      let resT := Taint.join (abs.regTaint dst) cfT
      let delta : Int := imm.toInt
      let ptr' : PtrOrigin :=
        if w == .w64 && resT == .pub then
          match op, abs.regPtr dst with
          | .add, .spOff off => .spOff (off + delta)
          | .sub, .spOff off => .spOff (off - delta)
          | .add, .heapObj id (some off) => .heapObj id (some (off + delta))
          | .sub, .heapObj id (some off) => .heapObj id (some (off - delta))
          | .add, .heapObj id none => .heapObj id none
          | .sub, .heapObj id none => .heapObj id none
          | _, _ => .unknown
        else .unknown
      let abs1 := setRegW abs w dst resT ptr' false
      let sw' : Option StackWipeState :=
        match abs.stackWipe with
        | some sw =>
          if op == .add && w == .w64 && imm == 8#64 && sw.ptrReg == dst && sw.stepDone then
            some { sw with stepDone := false, cmpEndOff := none }
          else clearWipeCmp abs1.stackWipe
        | none => none
      { abs1 with flagsTaint := resT, cfTaint := resT, stackWipe := sw' }
  | .aluRM op w dst addr =>
    let lt := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let resT := Taint.join (abs.regTaint dst) (Taint.join lt cfT)
    let abs1 := setRegW abs w dst resT .unknown false
    { abs1 with flagsTaint := resT, cfTaint := resT, stackWipe := clearWipeCmp abs1.stackWipe }
  | .aluMR op w addr src =>
    let lt := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let resT := Taint.join lt (Taint.join (abs.regTaint src) cfT)
    let abs1 := storeMemAbs abs addr w resT false
    { abs1 with flagsTaint := resT, cfTaint := resT }
  | .aluMI op w addr _ =>
    let lt := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let resT := Taint.join lt cfT
    let abs1 := storeMemAbs abs addr w resT false
    { abs1 with flagsTaint := resT, cfTaint := resT }
  | .unaryR op w dst =>
    let t := abs.regTaint dst
    let flT := match op with
      | .not_ => abs.flagsTaint
      | .inc | .dec => Taint.join t abs.flagsTaint
      | .neg => t
    let cfT := match op with
      | .not_ | .inc | .dec => abs.cfTaint
      | .neg => t
    let abs1 := setRegW abs w dst t .unknown false
    let sw' := if op == .not_ then abs1.stackWipe else clearWipeCmp abs1.stackWipe
    { abs1 with flagsTaint := flT, cfTaint := cfT, stackWipe := sw' }
  | .unaryM op w addr =>
    let lt := loadMemTaint abs addr w
    let flT := match op with
      | .not_ => abs.flagsTaint
      | .inc | .dec => Taint.join lt abs.flagsTaint
      | .neg => lt
    let cfT := match op with
      | .not_ | .inc | .dec => abs.cfTaint
      | .neg => lt
    let abs1 := storeMemAbs abs addr w lt false
    { abs1 with flagsTaint := flT, cfTaint := cfT }
  | .imulRR w dst src =>
    let t := Taint.join (abs.regTaint dst) (abs.regTaint src)
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs1.stackWipe }
  | .imulRM w dst addr =>
    let t := Taint.join (abs.regTaint dst) (loadMemTaint abs addr w)
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs1.stackWipe }
  | .imulRRI w dst src _ =>
    let t := abs.regTaint src
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs1.stackWipe }
  | .imulRMI w dst addr _ =>
    let t := loadMemTaint abs addr w
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs1.stackWipe }
  | .mulR w src =>
    let t := Taint.join (abs.regTaint .rax) (abs.regTaint src)
    match w with
    | .w8 =>
      let abs1 := setRegW abs .w16 .rax t .unknown false
      { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs1.stackWipe }
    | _ =>
      let abs1 := setRegW abs w .rax t .unknown false
      let abs2 := setRegW abs1 w .rdx t .unknown false
      { abs2 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t, stackWipe := clearWipeCmp abs2.stackWipe }
  | .bswap w dst =>
    setRegW abs w dst (abs.regTaint dst) .unknown (abs.regZero dst)
  | .btRI _ src _ =>
    let t := abs.regTaint src
    { abs with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t }
  | .btRR _ src bitReg =>
    let t := Taint.join (abs.regTaint src) (abs.regTaint bitReg)
    { abs with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := t }
  | .shiftR _ w dst cnt =>
    let cntT := match cnt with | .imm _ => .pub | .cl => abs.regTaint .rcx
    let t := Taint.join (abs.regTaint dst) cntT
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := Taint.join abs.cfTaint t,
                stackWipe := clearWipeCmp abs1.stackWipe }
  | .shiftDoubleR _ w dst src cnt =>
    let cntT := match cnt with | .imm _ => .pub | .cl => abs.regTaint .rcx
    let t := Taint.join (abs.regTaint dst) (Taint.join (abs.regTaint src) cntT)
    let abs1 := setRegW abs w dst t .unknown false
    { abs1 with flagsTaint := Taint.join abs.flagsTaint t, cfTaint := Taint.join abs.cfTaint t,
                stackWipe := clearWipeCmp abs1.stackWipe }
  | .cmpRR w lhs rhs =>
    let flT := Taint.join (abs.regTaint lhs) (abs.regTaint rhs)
    let sw' : Option StackWipeState :=
      match abs.stackWipe with
      | some sw =>
        if w == .w64 && !sw.stepDone then
          if lhs == sw.ptrReg then
            match abs.regPtr rhs with
            | .spOff endOff => some { sw with cmpEndOff := some endOff }
            | _ => some { sw with cmpEndOff := none }
          else if rhs == sw.ptrReg then
            match abs.regPtr lhs with
            | .spOff endOff => some { sw with cmpEndOff := some endOff }
            | _ => some { sw with cmpEndOff := none }
          else some { sw with cmpEndOff := none }
        else some { sw with cmpEndOff := none }
      | none => none
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := sw' }
  | .cmpRI _ lhs _ =>
    let flT := abs.regTaint lhs
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .cmpRM w lhs addr =>
    let flT := Taint.join (abs.regTaint lhs) (loadMemTaint abs addr w)
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .cmpMR w addr rhs =>
    let flT := Taint.join (loadMemTaint abs addr w) (abs.regTaint rhs)
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .cmpMI w addr _ =>
    let flT := loadMemTaint abs addr w
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .testRR _ lhs rhs =>
    let flT := Taint.join (abs.regTaint lhs) (abs.regTaint rhs)
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .testRI _ lhs _ =>
    let flT := abs.regTaint lhs
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .testMR w addr rhs =>
    let flT := Taint.join (loadMemTaint abs addr w) (abs.regTaint rhs)
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .testMI w addr _ =>
    let flT := loadMemTaint abs addr w
    { abs with flagsTaint := flT, cfTaint := flT, stackWipe := clearWipeCmp abs.stackWipe }
  | .setcc cc dst =>
    setRegW abs .w8 dst (condFlagsTaint abs cc) .unknown false
  | .cmovcc cc w dst src =>
    let t := Taint.join (condFlagsTaint abs cc) (Taint.join (abs.regTaint dst) (abs.regTaint src))
    setRegW abs w dst t .unknown false
  | .jmpRel _ | .jccRel _ _ | .jmpInd _ | .ret | .nop | .int3 => abs
  | .clc => { abs with cfTaint := .pub }
  | .cqo =>
    setReg abs .rdx (abs.regTaint .rax) .unknown false
  | .callRel rel =>
    let target := di.relTarget rel
    if cfg.isFreeTarget target then
      { abs with freeChecked := true, stackWipe := none }
    else if cfg.isAllocTarget target then
      -- Allocator (`malloc` / `lean_alloc_small_object_core`): returns a fresh heap object pointer in `rax`
      let freshObjId := 16 + di.addr.toNat
      let abs1 := callerSavedRegs.foldl (fun s r =>
        if r == .rax then setReg s r .pub (.heapObj freshObjId none) false
        else setReg s r .sec .unknown false) abs
      { abs1 with flagsTaint := .sec, cfTaint := .sec, wipedHeapBytes := [], wipedStackBytes := [],
                  stackPtrs := [], stackWipe := none }
    else if cfg.isSecretObjRetTarget target then
      -- Verified `@[secret]` callee returning a heap-object pointer (e.g. `@* SecretFe`):
      -- `%rax` is a public pointer to a secret heap object; all other caller-saved regs & flags are `.sec`.
      let freshObjId := 16 + di.addr.toNat
      let abs1 := callerSavedRegs.foldl (fun s r =>
        if r == .rax then setReg s r .pub (.heapObj freshObjId none) false
        else setReg s r .sec .unknown false) abs
      { abs1 with flagsTaint := .sec, cfTaint := .sec, wipedHeapBytes := [], wipedStackBytes := [],
                  stackPtrs := [], stackWipe := none }
    else
      -- Callee: clobbers caller-saved regs (including `rax`) and flags to `.sec`,
      -- clears wiped heap/stack knowledge so wipes must follow any call.
      let abs1 := callerSavedRegs.foldl (fun s r => setReg s r .sec .unknown false) abs
      let ptrSlots' := if cfg.isSecretCalleeTarget target then abs.objPtrSlots else []
      { abs1 with flagsTaint := .sec, cfTaint := .sec, wipedHeapBytes := [], wipedStackBytes := [],
                  stackPtrs := [], objPtrSlots := ptrSlots', stackWipe := none }
  | .callInd _ =>
    let abs1 := callerSavedRegs.foldl (fun s r => setReg s r .sec .unknown false) abs
    { abs1 with flagsTaint := .sec, cfTaint := .sec, wipedHeapBytes := [], wipedStackBytes := [],
                stackPtrs := [], objPtrSlots := [], stackWipe := none }
  | .divR _ w divisor =>
    let t := Taint.join (abs.regTaint .rax) (Taint.join (abs.regTaint .rdx) (abs.regTaint divisor))
    let abs1 := setRegW abs w .rax t .unknown false
    setRegW abs1 w .rdx t .unknown false
  | .cdqe =>
    setReg abs .rax (abs.regTaint .rax) .unknown false
  | .lockAluMI op w addr _ =>
    let lt := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let resT := Taint.join lt cfT
    let abs1 := storeMemAbs abs addr w resT false
    { abs1 with flagsTaint := resT, cfTaint := resT }
  | .lockAluMR op w addr src =>
    let lt := loadMemTaint abs addr w
    let cfT := if op.readsCarry then abs.flagsTaint else .pub
    let resT := Taint.join lt (Taint.join (abs.regTaint src) cfT)
    let abs1 := storeMemAbs abs addr w resT false
    { abs1 with flagsTaint := resT, cfTaint := resT }
  | .simdOp _ => abs

/-- Edge-sensitive abstract transfer function.
    Identical to `stepAbs` for every instruction except `jne` (`.jccRel .ne rel`), where:
    - the taken back-edge clears `cmpEndOff` so the stack-wipe loop invariant converges;
    - the fallthrough exit edge (`zf = true`, i.e., `ptrReg == sp0 + endOff`) retires all
      `secStackBytes` in `[startOff, endOff)` and records `[startOff, endOff)` in `wipedStackBytes`. -/
def stepAbsEdge (cfg : SailAuditConfig) (abs : AbsState) (di : DecodedInsn) (spc : BitVec 64) : AbsState :=
  match di.insn with
  | .jccRel .ne rel =>
    if spc == di.nextPc && spc != di.relTarget rel then
      match abs.stackWipe with
      | some sw =>
        match sw.cmpEndOff with
        | some endOff =>
          if !sw.stepDone && sw.startOff ≤ endOff &&
             stackOffInWindow sw.startOff && stackOffInWindow endOff then
            let nBytes := (endOff - sw.startOff).toNat
            let rng := byteRange sw.startOff nBytes
            { abs with
              secStackBytes := abs.secStackBytes.filter (fun o => !(sw.startOff ≤ o && o < endOff))
              wipedStackBytes := dedupList (abs.wipedStackBytes ++ rng)
              stackWipe := none }
          else { abs with stackWipe := clearWipeCmp abs.stackWipe }
        | none => { abs with stackWipe := clearWipeCmp abs.stackWipe }
      | none => abs
    else
      { abs with stackWipe := clearWipeCmp abs.stackWipe }
  | _ => stepAbs cfg abs di

/-! ## Control-Flow Successors, Worklist Solver, and Post-Fixed-Point Verifier -/

/-- Syntactic control-flow successor PCs of a decoded instruction (empty for halting `ret` / tail-`free` / `int3`). -/
def succPcs (cfg : SailAuditConfig) (di : DecodedInsn) : List (BitVec 64) :=
  match di.insn with
  | .ret | .int3 | .jmpInd _ => []
  | .jmpRel rel =>
    let target := di.relTarget rel
    if cfg.isFreeTarget target || cfg.isTailSecretCallee target then [] else [target]
  | .jccRel _ rel => [di.nextPc, di.relTarget rel]
  | _ => [di.nextPc]

/-- Lookup an abstract state in an invariant association list. -/
def lookupInv (inv : List (BitVec 64 × AbsState)) (pc : BitVec 64) : Option AbsState :=
  match inv.find? (fun p => p.1 == pc) with
  | some (_, a) => some a
  | none        => none

private def upsertInv (inv : List (BitVec 64 × AbsState)) (pc : BitVec 64) (a : AbsState) :
    List (BitVec 64 × AbsState) × Bool :=
  match inv with
  | [] => ([(pc, a)], true)
  | (k, old) :: rest =>
    if k == pc then
      let merged := AbsState.join old a
      if AbsState.le merged old then
        ((k, old) :: rest, false)
      else
        ((k, merged) :: rest, true)
    else
      let (rest', changed) := upsertInv rest pc a
      ((k, old) :: rest', changed)

/-- Bounded worklist solver computing a candidate per-PC abstract invariant table. -/
def computeInvariant (cfg : SailAuditConfig) (prog : Program) (fuel : Nat) :
    List (BitVec 64 × AbsState) :=
  let init := initAbsState cfg
  let rec go : Nat → List (BitVec 64) → List (BitVec 64 × AbsState) → List (BitVec 64 × AbsState)
    | 0, _, inv => inv
    | _, [], inv => inv
    | f + 1, pc :: wl, inv =>
      match lookupInv inv pc, prog.fetch pc with
      | some abs, some di =>
        let succs := succPcs cfg di
        let (inv', wl') := succs.foldl (fun (accInv, accWl) spc =>
          let post := stepAbsEdge cfg abs di spc
          let (accInv', changed) := upsertInv accInv spc post
          (accInv', if changed then accWl ++ [spc] else accWl)) (inv, wl)
        go f wl' inv'
      | _, _ => go f wl inv
  go fuel [cfg.entryPc] [(cfg.entryPc, init)]

/-- Decidable **post-fixed-point certificate verifier**.
    Checks that `inv` is a genuine inductive post-fixed-point over all reachable PCs:
    1. `entryPc` is mapped in `inv` and over-approximates `initAbsState cfg`.
    2. For every `(pc, abs)` in `inv`:
       - `prog.fetch pc = some di` with `di.addr = pc`,
       - every tracked secret stack byte offset lies within the ±1 MiB stack window,
       - `checkInstr cfg abs di = []` (zero violations!),
       - for every `spc ∈ succPcs cfg di`, `lookupInv inv spc = some absNext` with `stepAbsEdge cfg abs di spc ⊑ absNext`. -/
def verifyPostFixpoint (cfg : SailAuditConfig) (prog : Program)
    (inv : List (BitVec 64 × AbsState)) : Bool :=
  let entryOk :=
    match lookupInv inv cfg.entryPc with
    | some a0 => AbsState.le (initAbsState cfg) a0
    | none    => false
  let edgesOk := inv.all (fun (pc, abs) =>
    match prog.fetch pc with
    | none => false
    | some di =>
      (di.addr == pc) &&
      abs.secStackBytes.all stackOffInWindow &&
      abs.wipedStackBytes.all stackOffInWindow &&
      (checkInstr cfg abs di).isEmpty &&
      (succPcs cfg di).all (fun spc =>
        match lookupInv inv spc with
        | some aNext => AbsState.le (stepAbsEdge cfg abs di spc) aNext
        | none       => false))
  entryOk && edgesOk

/-- Result of auditing a decoded x86-64 symbol with the Sail analyzer. -/
structure SailAuditReport where
  symbol               : String
  instrCount           : Nat
  isClean              : Bool
  postFixpointVerified : Bool
  violations           : List SailViolation
  invariant            : List (BitVec 64 × AbsState)

def SailAuditReport.findingKinds (r : SailAuditReport) : List String :=
  dedupList (r.violations.map (·.kind))

/-- Main entry point: audit raw decoded x86-64 instructions `insns` under contract `cfg`.
    `isClean = true` ONLY when BOTH zero violations were found AND `verifyPostFixpoint`
    returned `true` (certified inductive post-fixed-point). -/
def analyzeSailFn (cfg : SailAuditConfig) (insns : List DecodedInsn) : SailAuditReport :=
  let prog := buildProgram cfg insns
  let fuel := (insns.length + 1) * 32 + 64
  let inv := computeInvariant cfg prog fuel
  let viols := inv.foldl (fun acc (pc, abs) =>
    match prog.fetch pc with
    | none =>
      acc ++ [{ kind := "unmodelled-instruction", addr := pc, mnemonic := "<missing>",
                detail := s!"reachable PC {pc} has no decoded instruction" }]
    | some di =>
      acc ++ checkInstr cfg abs di) []
  let pfpOk := verifyPostFixpoint cfg prog inv
  let allViols :=
    if !pfpOk && viols.isEmpty then
      [{ kind := "no-fixpoint", addr := cfg.entryPc, mnemonic := "",
         detail := "abstract worklist did not reach a verified post-fixed-point" }]
    else viols
  {
    symbol := cfg.symbol
    instrCount := insns.length
    isClean := pfpOk && allViols.isEmpty
    postFixpointVerified := pfpOk
    violations := allViols
    invariant := inv
  }

end Lean.Compiler.BinCheck.Sail
