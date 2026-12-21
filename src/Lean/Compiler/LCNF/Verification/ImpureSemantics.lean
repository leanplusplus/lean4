/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
module

prelude
public import Init

@[expose] public section

/-!
# Small-Step Operational Semantics for Final Impure LCNF (`ImpureSemantics`)

Strictly non-circular concrete operational semantics for final impure LCNF executing over
explicit `Heap × StackFrames × Env` (with lexical join points/loops and call stack).

This file has **zero** imports of or references to static ownership/uniqueness/borrow analyzers.
It defines the ground-truth runtime machine and explicit `.stuck ErrorKind` transitions on:
- `useAfterFree`: reading, projecting, mutating, incrementing, branching on, or returning a
  deallocated heap object or dismantled reset shell / moved-out uninitialized slot.
- `doubleFree`: decrementing (`dec`) or freeing (`del` / `wipeFree`) an already-deallocated heap
  object, decrementing by more references than currently live (`rc < n`), or non-persistent `dec`
  on a zero-RC non-heap/persistent header.
- `aliasedMutation`: in-place mutation (`oset`, `sset`, `setTag`), `reset`, shallow `del`, or
  `wipeFree` when the target heap cell does not hold an exclusive reference count (`rc != 1`).
- `danglingStackEscape`: accessing, returning, or storing into any heap object / closure a
  stack-allocated pointer (`sallocCtor`), accessing a stack pointer after its lexical stack frame
  has popped, or freeing a stack pointer via heap `del` / `wipeFree`.
- `unwipedSecret`: deallocating (`dec` to `rc = 0` or `del`) or popping a lexical stack frame
  (`popFrame` / `ret`) containing an allocation marked `secret = true` while any payload byte is
  non-zero.
-/

namespace Lean.Compiler.LCNF.Verification

/-! ## Runtime Error Classification -/

/-- Concrete memory-safety, stack-lifetime, and zeroization hazards. -/
inductive ErrorKind where
  | useAfterFree
  | doubleFree
  | aliasedMutation
  | danglingStackEscape
  | unwipedSecret
  deriving DecidableEq, Repr, Inhabited

/-! ## Identifiers, Locations, Values, and Memory Cells -/

abbrev VarId := Nat
abbrev JpId  := Nat

/-- Concrete memory location: either a reference-counted heap address or a slot in a lexical stack frame. -/
inductive Loc where
  | heap (addr : Nat)
  | stack (frameId : Nat) (slot : Nat)
  deriving DecidableEq, Repr, Inhabited

/-- Runtime values stored in `Env` and object pointer slots. -/
inductive Val where
  | scalar (n : Nat)
  | ptr (loc : Loc)
  | resetTok (addr : Nat)
  | erased
  | uninit
  deriving DecidableEq, Repr, Inhabited

/-- Runtime object header matching `lean_object.m_rc` in `lean.h`. -/
inductive HeaderKind where
  /-- Standard heap-allocated reference count (`m_rc >= 1` while live, `0` once freed). -/
  | heapRC (rc : Nat)
  /-- Non-heap / persistent header (`m_rc = 0`, `lean_is_persistent(o) == true`), used for
      persistent constants and stack-allocated objects (`sallocCtor`). -/
  | nonHeapZeroRC
  deriving DecidableEq, Repr, Inhabited

/-- Kind of heap or stack object payload. -/
inductive CellKind where
  | ctor
  | closure (fnName : String)
  deriving DecidableEq, Repr, Inhabited

/-- Concrete allocated object cell in `Heap` or a `StackFrame`. -/
structure ObjCell where
  alive        : Bool
  header       : HeaderKind
  kind         : CellKind := .ctor
  tag          : Nat := 0
  fields       : List Val := []
  bytes        : List UInt8 := []
  /-- True when payload bytes carry sensitive data that must be zeroed prior to deallocation/pop. -/
  secret       : Bool := false
  /-- True after `reset` has dismantled the cell into a raw shell awaiting `reuse` or `del`. -/
  isResetShell : Bool := false
  deriving DecidableEq, Repr, Inhabited

/-- Explicit heap: flat sequence of allocated `ObjCell`s indexed by `addr : Nat`. -/
abbrev Heap := List ObjCell

/-- One lexical stack frame holding stack-allocated objects (`sallocCtor`) with `m_rc = 0`. -/
structure StackFrame where
  frameId : Nat
  slots   : List ObjCell
  deriving DecidableEq, Repr, Inhabited

/-- Active lexical stack frames (innermost frame at head). -/
abbrev StackFrames := List StackFrame

/-- Variable environment mapping SSA `VarId`s to `Val`s. -/
abbrev Env := List (VarId × Val)

/-! ## Impure LCNF Syntax -/

/-- Parameter and binding ownership annotations from impure LCNF. -/
inductive ParamOwn where
  | shared
  | borrowed
  | unique
  deriving DecidableEq, Repr, Inhabited

/-- Type identifier tag for impure LCNF parameters and bindings. -/
inductive TypeTag where
  | scalar
  | obj (name : String)
  deriving DecidableEq, Repr, Inhabited

/-- Formal parameter of a function or join point. -/
structure Param where
  id     : VarId
  ty     : TypeTag := .obj "obj"
  own    : ParamOwn := .shared
  /-- For `.borrowed` parameters: true when callee does not retain any reference after return. -/
  lends  : Bool := true
  deriving DecidableEq, Repr, Inhabited

/-- Instruction operand. -/
inductive Arg where
  | var (v : VarId)
  | lit (n : Nat)
  | erased
  deriving DecidableEq, Repr, Inhabited

/-- Pure scalar binary operators. -/
inductive BinOp where
  | add
  | sub
  | xor
  | eq
  | lt
  deriving DecidableEq, Repr, Inhabited

/-- Right-hand side of an impure LCNF `let` binding. -/
inductive LetRhs where
  | lit (n : Nat)
  | copy (src : VarId)
  | binOp (op : BinOp) (lhs rhs : Arg)
  /-- Zero-arity persistent global constant allocation/reference (`m_rc = 0` on heap). -/
  | globalConst (tag : Nat) (scalarBytes : List UInt8)
  /-- Heap constructor allocation (`lean_alloc_ctor`, `m_rc = 1`). -/
  | allocCtor (tag : Nat) (args : List Arg) (scalarBytes : List UInt8) (secret : Bool)
  /-- Lexical stack-frame constructor allocation (`m_rc = 0` non-heap header). -/
  | sallocCtor (tag : Nat) (args : List Arg) (scalarBytes : List UInt8) (secret : Bool)
  /-- Object pointer field projection (`lean_ctor_get`). -/
  | oproj (slot : Nat) (src : VarId)
  /-- Scalar byte field projection (`lean_ctor_get_uint8` / scalar payload byte read). -/
  | sproj (byteIdx : Nat) (src : VarId)
  /-- Runtime sharing query (`!lean_is_exclusive(o)`: returns `0` iff heap `rc == 1`, else `1`). -/
  | isShared (src : VarId)
  /-- Perceus `reset`: requires heap `rc == 1`, drops pointer fields, yields a non-escaping reset token. -/
  | reset (numSlots : Nat) (src : VarId)
  /-- Perceus `reuse`: refills a live reset token shell in place with new tag, fields, and bytes. -/
  | reuse (tok : VarId) (tag : Nat) (args : List Arg) (scalarBytes : List UInt8)
  /-- Partial application closure allocation on the heap (`m_rc = 1`). -/
  | pap (fnName : String) (args : List Arg)
  /-- Direct function call to `fnName` in the enclosing `Prog`. -/
  | call (fnName : String) (args : List Arg)
  deriving DecidableEq, Repr, Inhabited

mutual

/-- Branch table for `Code.cases`. -/
inductive CaseAlts where
  | nil
  | cons (cidx : Nat) (branch : Code) (rest : CaseAlts)
  deriving DecidableEq, Repr

/-- Optional default branch for `Code.cases`. -/
inductive OptCode where
  | none
  | some (branch : Code)
  deriving DecidableEq, Repr

/-- Final impure LCNF statements and control flow. -/
inductive Code where
  | letBind (x : VarId) (own : ParamOwn) (ty : TypeTag) (rhs : LetRhs) (k : Code)
  | jp (j : JpId) (params : List Param) (body : Code) (k : Code)
  | jmp (j : JpId) (args : List Arg)
  | cases (discr : VarId) (alts : CaseAlts) (default? : OptCode)
  | ret (x : VarId)
  | unreach
  | oset (x : VarId) (slot : Nat) (y : Arg) (k : Code)
  | sset (x : VarId) (byteIdx : Nat) (y : VarId) (k : Code)
  | setTag (x : VarId) (cidx : Nat) (k : Code)
  | inc (x : VarId) (n : Nat) (persistent : Bool) (k : Code)
  | dec (x : VarId) (n : Nat) (persistent : Bool) (k : Code)
  | del (x : VarId) (k : Code)
  | wipeFree (x : VarId) (k : Code)
  | wipeStack (x : VarId) (k : Code)
  | pushFrame (k : Code)
  | popFrame (k : Code)
  deriving DecidableEq, Repr

end

instance : Inhabited CaseAlts := ⟨.nil⟩
instance : Inhabited OptCode := ⟨.none⟩
instance : Inhabited Code := ⟨.unreach⟩

/-- One impure LCNF function declaration. -/
structure FnDecl where
  name      : String
  params    : List Param
  resultOwn : ParamOwn := .shared
  resultTy  : TypeTag := .obj "obj"
  body      : Code
  deriving DecidableEq, Repr, Inhabited

/-- Program table of named impure LCNF functions. -/
abbrev Prog := List FnDecl

/-! ## Concrete Machine State (`Heap × StackFrames × Env`) -/

/-- Bound join-point closure in the current function activation. -/
structure JpClosure where
  params : List Param
  body   : Code
  deriving DecidableEq, Repr, Inhabited

abbrev JpEnv := List (JpId × JpClosure)

/-- Saved caller continuation on an interprocedural `call`. -/
structure CallCont where
  retVar           : VarId
  callerEnv        : Env
  callerJpEnv      : JpEnv
  /-- Number of outer `StackFrame`s belonging to callers (preserved when callee returns). -/
  callerFrameDepth : Nat
  contCode         : Code
  deriving DecidableEq, Repr, Inhabited

/-- Complete small-step operational state over `Heap × StackFrames × Env`. -/
structure MachineState where
  heap        : Heap
  stackFrames : StackFrames
  env         : Env
  jpEnv       : JpEnv := []
  code        : Code
  callStack   : List CallCont := []
  nextFrameId : Nat := 1
  deriving DecidableEq, Repr, Inhabited

/-- Outcome of a single small-step transition. -/
inductive StepOutcome where
  | next (s : MachineState)
  | halted (retVal : Val) (finalHeap : Heap)
  | stuck (err : ErrorKind)
  deriving DecidableEq, Repr, Inhabited

/-- Outcome of executing `n` small steps. -/
inductive ExecOutcome where
  | running (s : MachineState)
  | halted (retVal : Val) (finalHeap : Heap)
  | stuck (err : ErrorKind)
  deriving DecidableEq, Repr, Inhabited

/-! ## Environment, Heap, and Stack Frame Helpers -/

@[simp] def envLookup (env : Env) (x : VarId) : Option Val :=
  match env with
  | [] => none
  | (k, v) :: rest => if x == k then some v else envLookup rest x

@[simp] def envBind (env : Env) (x : VarId) (v : Val) : Env :=
  (x, v) :: env

def bindParams : List Param → List Val → Option Env → Option Env
  | [], [], some env => some env
  | p :: ps, v :: vs, some env => bindParams ps vs (some (envBind env p.id v))
  | _, _, _ => none

@[simp] def jpLookup (jps : JpEnv) (j : JpId) : Option JpClosure :=
  match jps with
  | [] => none
  | (k, c) :: rest => if j == k then some c else jpLookup rest j

@[simp] def jpBind (jps : JpEnv) (j : JpId) (c : JpClosure) : JpEnv :=
  (j, c) :: jps

def findFn (prog : Prog) (name : String) : Option FnDecl :=
  match prog with
  | [] => none
  | f :: rest => if f.name == name then some f else findFn rest name

/-- Evaluate an `Arg` in `env` without dereferencing pointers. -/
def evalArgRaw (env : Env) : Arg → Option Val
  | .var x => envLookup env x
  | .lit n => some (.scalar n)
  | .erased => some .erased

def evalArgsRaw (env : Env) : List Arg → Option (List Val)
  | [] => some []
  | a :: as =>
    match evalArgRaw env a, evalArgsRaw env as with
    | some v, some vs => some (v :: vs)
    | _, _ => none

def evalBinOp (op : BinOp) (a b : Nat) : Nat :=
  match op with
  | .add => a + b
  | .sub => a - b
  | .xor => Nat.xor a b
  | .eq  => if a == b then 1 else 0
  | .lt  => if a < b then 1 else 0

/-- Check whether `fid` is an active lexical stack frame. -/
def isFrameActive (frames : StackFrames) (fid : Nat) : Bool :=
  frames.any (fun f => f.frameId == fid)

/-- Look up a stack-allocated cell in an active lexical frame. -/
def getStackCell (frames : StackFrames) (fid : Nat) (slot : Nat) : Option ObjCell :=
  match frames with
  | [] => none
  | f :: rest =>
    if f.frameId == fid then f.slots[slot]?
    else getStackCell rest fid slot

/-- Update a stack-allocated cell in an active lexical frame. -/
def setStackCell (frames : StackFrames) (fid : Nat) (slot : Nat) (cell : ObjCell) :
    Option StackFrames :=
  match frames with
  | [] => none
  | f :: rest =>
    if f.frameId == fid then
      if slot < f.slots.length then
        some ({ f with slots := f.slots.set slot cell } :: rest)
      else
        none
    else
      match setStackCell rest fid slot cell with
      | some rest' => some (f :: rest')
      | none => none

/-- Allocate a new `.stackLocal` cell (`m_rc = 0`) in the innermost active lexical frame. -/
def allocInTopFrame (frames : StackFrames) (cell : ObjCell) : Option (Loc × StackFrames) :=
  match frames with
  | [] => none
  | top :: rest =>
    let slot := top.slots.length
    let top' := { top with slots := top.slots ++ [cell] }
    some (.stack top.frameId slot, top' :: rest)

/-- True iff `cell` requires zeroization (`secret = true`) and still holds a non-zero payload byte. -/
def cellNeedsZeroize (cell : ObjCell) : Bool :=
  cell.secret && cell.bytes.any (fun b => b != 0)

/-- Validate one popped lexical frame for unwiped zeroization-required bytes. -/
def checkFrameWiped (frame : StackFrame) : Bool :=
  !(frame.slots.any cellNeedsZeroize)

/-- Pop lexical stack frames down to `targetDepth` (structurally recursive on `frames`),
    failing with `.unwipedSecret` if any popped `secret = true` slot still has a non-zero payload byte. -/
def popFramesTo : StackFrames → Nat → Except ErrorKind StackFrames
  | [], _ => .ok []
  | top :: rest, targetDepth =>
    if (top :: rest).length ≤ targetDepth then
      .ok (top :: rest)
    else if !checkFrameWiped top then
      .error .unwipedSecret
    else
      popFramesTo rest targetDepth

/-- Validate an argument value being stored into a heap cell (`allocCtor`, `reuse`, `pap`, heap `oset`).
    Storing any `.stackLocal` pointer into heap memory transitions to `.danglingStackEscape`. -/
def validateHeapStoredVal (heap : Heap) (v : Val) : Except ErrorKind Unit :=
  match v with
  | .ptr (.stack _ _) => .error .danglingStackEscape
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some c => if c.alive && !c.isResetShell then .ok () else .error .useAfterFree
  | .resetTok _ => .error .useAfterFree
  | .uninit => .error .useAfterFree
  | .scalar _ | .erased => .ok ()

def validateHeapStoredVals (heap : Heap) : List Val → Except ErrorKind Unit
  | [] => .ok ()
  | v :: vs => do
    validateHeapStoredVal heap v
    validateHeapStoredVals heap vs

/-- Validate an argument value stored into a `.stackLocal` cell or passed to a call. -/
def validateLiveVal (heap : Heap) (frames : StackFrames) (v : Val) : Except ErrorKind Unit :=
  match v with
  | .ptr (.stack fid slot) =>
    match getStackCell frames fid slot with
    | some c => if c.alive then .ok () else .error .danglingStackEscape
    | none => .error .danglingStackEscape
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some c => if c.alive && !c.isResetShell then .ok () else .error .useAfterFree
  | .resetTok _ => .error .useAfterFree
  | .uninit => .error .useAfterFree
  | .scalar _ | .erased => .ok ()

def validateLiveVals (heap : Heap) (frames : StackFrames) : List Val → Except ErrorKind Unit
  | [] => .ok ()
  | v :: vs => do
    validateLiveVal heap frames v
    validateLiveVals heap frames vs

/-- Validate an intraprocedural SSA / join-point transfer value (`copy`, `jmp`), which also permits
    live `rc == 1` reset shells (`ExpandResetReuse` join-point tokens) while still trapping on dead
    reset shells, freed heap objects, or popped stack frames. -/
def validateLocalVal (heap : Heap) (frames : StackFrames) (v : Val) : Except ErrorKind Unit :=
  match v with
  | .resetTok a =>
    match heap[a]? with
    | some c =>
      if c.alive && c.isResetShell && c.header == .heapRC 1 then .ok ()
      else .error .useAfterFree
    | none => .error .useAfterFree
  | _ => validateLiveVal heap frames v

def validateLocalVals (heap : Heap) (frames : StackFrames) : List Val → Except ErrorKind Unit
  | [] => .ok ()
  | v :: vs => do
    validateLocalVal heap frames v
    validateLocalVals heap frames vs

/-- Resolve any live object cell (heap or active stack frame) for read access. -/
def readLiveCell (heap : Heap) (frames : StackFrames) (v : Val) : Except ErrorKind ObjCell :=
  match v with
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some c =>
      if !c.alive || c.isResetShell then .error .useAfterFree
      else .ok c
  | .ptr (.stack fid slot) =>
    match getStackCell frames fid slot with
    | none => .error .danglingStackEscape
    | some c =>
      if !c.alive then .error .danglingStackEscape
      else .ok c
  | .resetTok _ | .uninit | .scalar _ | .erased =>
    .error .useAfterFree

/-! ## Reference Counting, Zeroization, and Deallocation Transitions -/

/-- Number of currently live cells in `heap` (bounds recursive Perceus `dec` depth). -/
def countAlive : Heap → Nat
  | [] => 0
  | c :: rest => (if c.alive then 1 else 0) + countAlive rest

/-- Deep Perceus reference-count decrement on `.heap addr` by `n >= 1` (pure structural recursion on `fuel`).
    - Dead target or `rc < n` -> `.doubleFree`.
    - `.nonHeapZeroRC` field target -> no-op (`m_rc == 0` persistent object).
    - When `rc == n`, checks `cellNeedsZeroize` -> `.unwipedSecret`, marks cell dead,
      and recursively decrements child pointer fields by `1`. -/
def decHeapAddr : Nat → Nat → Nat → Heap → Except ErrorKind Heap
  | 0, _, _, _ => .error .doubleFree
  | fuel' + 1, addr, n, h =>
    match h[addr]? with
    | none => .error .doubleFree
    | some cell =>
      if !cell.alive then
        .error .doubleFree
      else
        match cell.header with
        | .nonHeapZeroRC => .ok h
        | .heapRC rc =>
          if rc < n then
            .error .doubleFree
          else if n < rc then
            .ok (h.set addr { cell with header := .heapRC (rc - n) })
          else
            if cellNeedsZeroize cell then
              .error .unwipedSecret
            else
              let deadCell : ObjCell := {
                cell with
                alive := false
                header := .heapRC 0
                isResetShell := false
              }
              let h' := h.set addr deadCell
              if cell.isResetShell then
                .ok h'
              else
                cell.fields.foldlM (fun hAcc v =>
                  match v with
                  | .ptr (.heap childAddr) => decHeapAddr fuel' childAddr 1 hAcc
                  | .ptr (.stack _ _) => .error .danglingStackEscape
                  | .resetTok _ => .error .useAfterFree
                  | .uninit | .scalar _ | .erased => .ok hAcc) h'

/-- Decrement each heap pointer in `vals` by `1` during deep deallocation or `reset`. -/
def decFieldVals (fuel : Nat) (vals : List Val) (h : Heap) : Except ErrorKind Heap :=
  vals.foldlM (fun hAcc v =>
    match v with
    | .ptr (.heap childAddr) => decHeapAddr fuel childAddr 1 hAcc
    | .ptr (.stack _ _) => .error .danglingStackEscape
    | .resetTok _ => .error .useAfterFree
    | .uninit | .scalar _ | .erased => .ok hAcc) h

/-- Execute `Code.inc x n persistent`. -/
def execInc (heap : Heap) (frames : StackFrames) (v : Val) (n : Nat) :
    Except ErrorKind Heap :=
  match v with
  | .scalar _ | .erased => .ok heap
  | .resetTok _ | .uninit => .error .useAfterFree
  | .ptr (.stack fid slot) =>
    -- `m_rc == 0` non-heap header (`lean_is_persistent(o)`): `lean_inc` is a no-op if frame is active.
    match getStackCell frames fid slot with
    | some c => if c.alive then .ok heap else .error .danglingStackEscape
    | none => .error .danglingStackEscape
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some cell =>
      if !cell.alive || cell.isResetShell then
        .error .useAfterFree
      else
        match cell.header with
        | .nonHeapZeroRC => .ok heap
        | .heapRC rc => .ok (heap.set a { cell with header := .heapRC (rc + n) })

/-- Execute `Code.dec x n persistent`. -/
def execDec (heap : Heap) (frames : StackFrames) (v : Val) (n : Nat) (_persistent : Bool) :
    Except ErrorKind Heap :=
  if n == 0 then
    .ok heap
  else
    match v with
    | .scalar _ | .erased => .ok heap
    | .resetTok _ | .uninit => .error .useAfterFree
    | .ptr (.stack fid slot) =>
      -- `m_rc == 0` non-heap header (`lean_is_persistent(o)`): `lean_dec` is a no-op while active.
      match getStackCell frames fid slot with
      | some c => if c.alive then .ok heap else .error .danglingStackEscape
      | none => .error .danglingStackEscape
    | .ptr (.heap a) =>
      decHeapAddr heap.length a n heap

/-- Execute shallow heap free `Code.del x` (used by expanded `reset`/`reuse` fast/slow paths).
    Freeing a `.stack` pointer via `del` transitions to `.danglingStackEscape`; freeing a non-exclusive
    heap cell transitions to `.aliasedMutation`; freeing an unwiped `secret = true` cell transitions
    to `.unwipedSecret`. -/
def execDel (heap : Heap) (v : Val) : Except ErrorKind Heap :=
  match v with
  | .ptr (.stack _ _) => .error .danglingStackEscape
  | .ptr (.heap a) | .resetTok a =>
    match heap[a]? with
    | none => .error .doubleFree
    | some cell =>
      if !cell.alive then
        .error .doubleFree
      else if cell.header != .heapRC 1 then
        .error .aliasedMutation
      else if cellNeedsZeroize cell then
        .error .unwipedSecret
      else
        .ok (heap.set a { cell with alive := false, header := .heapRC 0, isResetShell := false })
  | .scalar _ | .erased | .uninit =>
    .error .useAfterFree

/-- Execute explicit zeroizing heap free `Code.wipeFree x`:
    - On `.stack` pointer -> `.danglingStackEscape`.
    - On dead heap cell -> `.doubleFree`.
    - When `rc != 1` (`header != .heapRC 1`) -> `.aliasedMutation`.
    - When `rc == 1`: drops pointer children, zeroes 100% of payload bytes and pointer slots,
      and deallocates the cell cleanly. -/
def execWipeFree (heap : Heap) (v : Val) : Except ErrorKind Heap :=
  match v with
  | .ptr (.stack _ _) => .error .danglingStackEscape
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .doubleFree
    | some cell =>
      if !cell.alive then
        .error .doubleFree
      else if cell.header != .heapRC 1 then
        .error .aliasedMutation
      else if cell.isResetShell then
        .error .useAfterFree
      else
        let wipedCell : ObjCell := {
          cell with
          alive := false
          header := .heapRC 0
          fields := List.replicate cell.fields.length .erased
          bytes := List.replicate cell.bytes.length 0
          isResetShell := false
        }
        let hWiped := heap.set a wipedCell
        decFieldVals hWiped.length cell.fields hWiped
  | .resetTok _ | .scalar _ | .erased | .uninit =>
    .error .useAfterFree

/-- Execute explicit stack zeroization `Code.wipeStack x` on an active `.stackLocal` object:
    zeroes 100% of scalar payload bytes and clears pointer slots in place before frame pop. -/
def execWipeStack (frames : StackFrames) (v : Val) : Except ErrorKind StackFrames :=
  match v with
  | .ptr (.stack fid slot) =>
    match getStackCell frames fid slot with
    | none => .error .danglingStackEscape
    | some cell =>
      if !cell.alive then
        .error .danglingStackEscape
      else
        let wiped : ObjCell := {
          cell with
          fields := List.replicate cell.fields.length .erased
          bytes := List.replicate cell.bytes.length 0
        }
        match setStackCell frames fid slot wiped with
        | some frames' => .ok frames'
        | none => .error .danglingStackEscape
  | _ => .error .danglingStackEscape

/-! ## In-Place Mutation Transitions (`oset`, `sset`, `setTag`, `reset`, `reuse`) -/

/-- Execute `Code.oset x slot yVal` (pointer slot overwrite).
    - Heap target requires `alive = true`, `!isResetShell`, and `rc == 1` (else `.aliasedMutation`),
      and rejects storing `.stack` pointers into the heap (`.danglingStackEscape`).
    - Active `.stackLocal` target allows local field mutation within its active lexical frame. -/
def execOset (heap : Heap) (frames : StackFrames) (target : Val) (slot : Nat) (yVal : Val) :
    Except ErrorKind (Heap × StackFrames) :=
  match target with
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some cell =>
      if !cell.alive || cell.isResetShell then
        .error .useAfterFree
      else if cell.header != .heapRC 1 then
        .error .aliasedMutation
      else do
        validateHeapStoredVal heap yVal
        if slot < cell.fields.length then
          let cell' := { cell with fields := cell.fields.set slot yVal }
          .ok (heap.set a cell', frames)
        else
          .error .useAfterFree
  | .ptr (.stack fid sidx) =>
    match getStackCell frames fid sidx with
    | none => .error .danglingStackEscape
    | some cell =>
      if !cell.alive then
        .error .danglingStackEscape
      else do
        validateLiveVal heap frames yVal
        if slot < cell.fields.length then
          let cell' := { cell with fields := cell.fields.set slot yVal }
          match setStackCell frames fid sidx cell' with
          | some frames' => .ok (heap, frames')
          | none => .error .danglingStackEscape
        else
          .error .useAfterFree
  | _ => .error .useAfterFree

/-- Execute `Code.sset x byteIdx scalarVal` (scalar payload byte write). -/
def execSset (heap : Heap) (frames : StackFrames) (target : Val) (byteIdx : Nat) (yVal : Val) :
    Except ErrorKind (Heap × StackFrames) :=
  match yVal with
  | .scalar n =>
    let b : UInt8 := UInt8.ofNat (n % 256)
    match target with
    | .ptr (.heap a) =>
      match heap[a]? with
      | none => .error .useAfterFree
      | some cell =>
        if !cell.alive || cell.isResetShell then
          .error .useAfterFree
        else if cell.header != .heapRC 1 then
          .error .aliasedMutation
        else if byteIdx < cell.bytes.length then
          let cell' := { cell with bytes := cell.bytes.set byteIdx b }
          .ok (heap.set a cell', frames)
        else
          .error .useAfterFree
    | .ptr (.stack fid sidx) =>
      match getStackCell frames fid sidx with
      | none => .error .danglingStackEscape
      | some cell =>
        if !cell.alive then
          .error .danglingStackEscape
        else if byteIdx < cell.bytes.length then
          let cell' := { cell with bytes := cell.bytes.set byteIdx b }
          match setStackCell frames fid sidx cell' with
          | some frames' => .ok (heap, frames')
          | none => .error .danglingStackEscape
        else
          .error .useAfterFree
    | _ => .error .useAfterFree
  | _ => .error .useAfterFree

/-- Execute `Code.setTag x cidx` (in-place constructor tag update). -/
def execSetTag (heap : Heap) (frames : StackFrames) (target : Val) (cidx : Nat) :
    Except ErrorKind (Heap × StackFrames) :=
  match target with
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some cell =>
      if !cell.alive || cell.isResetShell then
        .error .useAfterFree
      else if cell.header != .heapRC 1 then
        .error .aliasedMutation
      else
        .ok (heap.set a { cell with tag := cidx }, frames)
  | .ptr (.stack fid sidx) =>
    match getStackCell frames fid sidx with
    | none => .error .danglingStackEscape
    | some cell =>
      if !cell.alive then
        .error .danglingStackEscape
      else
        match setStackCell frames fid sidx { cell with tag := cidx } with
        | some frames' => .ok (heap, frames')
        | none => .error .danglingStackEscape
  | _ => .error .useAfterFree

/-! ## `LetRhs` Evaluation and Small-Step `step` Transition -/

/-- Branch tag extraction for `Code.cases` (supports both scalar tags/booleans and live objects). -/
def extractTag (heap : Heap) (frames : StackFrames) (v : Val) : Except ErrorKind Nat :=
  match v with
  | .scalar n => .ok n
  | .ptr _ => do
    let c ← readLiveCell heap frames v
    .ok c.tag
  | .resetTok _ | .uninit | .erased =>
    .error .useAfterFree

/-- Select matching `cases` branch for `tag`. -/
def selectCaseAlt (tag : Nat) (alts : CaseAlts) (default? : OptCode) : Option Code :=
  match alts with
  | .nil =>
    match default? with
    | .none => none
    | .some c => some c
  | .cons cidx branch rest =>
    if tag == cidx then some branch else selectCaseAlt tag rest default?

/-- Validate a return value after popping the returning function's lexical stack frame(s). -/
def validateReturnVal (heap : Heap) (remainingFrames : StackFrames) (v : Val) :
    Except ErrorKind Unit :=
  match v with
  | .ptr (.stack fid slot) =>
    if isFrameActive remainingFrames fid then
      match getStackCell remainingFrames fid slot with
      | some c => if c.alive then .ok () else .error .danglingStackEscape
      | none => .error .danglingStackEscape
    else
      .error .danglingStackEscape
  | .ptr (.heap a) =>
    match heap[a]? with
    | none => .error .useAfterFree
    | some c => if c.alive && !c.isResetShell then .ok () else .error .useAfterFree
  | .resetTok _ | .uninit =>
    .error .useAfterFree
  | .scalar _ | .erased =>
    .ok ()

/-- Validate entry arguments at a function call boundary against callee `@*` unique parameters. -/
def checkCalleeEntryParams (heap : Heap) (frames : StackFrames) :
    List Param → List Val → Except ErrorKind Unit
  | [], [] => .ok ()
  | p :: ps, v :: vs => do
    validateLiveVal heap frames v
    if p.own == .unique then
      match v with
      | .ptr (.heap a) =>
        match heap[a]? with
        | some c =>
          if c.alive && !c.isResetShell && c.header == .heapRC 1 then .ok ()
          else .error .aliasedMutation
        | none => .error .useAfterFree
      | .ptr (.stack _ _) =>
        -- `.stackLocal` objects (`m_rc = 0`) cannot be transferred to an owned `@*` parameter.
        .error .danglingStackEscape
      | .scalar _ | .erased => .ok ()
      | .resetTok _ | .uninit => .error .useAfterFree
    else if p.own == .shared then
      match v with
      | .ptr (.stack _ _) =>
        -- `.stackLocal` objects cannot be transferred to an owned `.shared` parameter either.
        .error .danglingStackEscape
      | _ => .ok ()
    checkCalleeEntryParams heap frames ps vs
  | _, _ => .error .useAfterFree

/-- Single small-step transition of final impure LCNF over `MachineState`. -/
def step (prog : Prog) (s : MachineState) : StepOutcome :=
  match s.code with
  | .letBind x _ _ rhs k =>
    match rhs with
    | .lit n =>
      .next { s with env := envBind s.env x (.scalar n), code := k }
    | .copy src =>
      match envLookup s.env src with
      | some v =>
        match validateLocalVal s.heap s.stackFrames v with
        | .ok () => .next { s with env := envBind s.env x v, code := k }
        | .error e => .stuck e
      | none => .stuck .useAfterFree
    | .binOp op lhs rhsArg =>
      match evalArgRaw s.env lhs, evalArgRaw s.env rhsArg with
      | some (.scalar a), some (.scalar b) =>
        .next { s with env := envBind s.env x (.scalar (evalBinOp op a b)), code := k }
      | _, _ => .stuck .useAfterFree
    | .globalConst tag scalarBytes =>
      let addr := s.heap.length
      let cell : ObjCell := {
        alive := true
        header := .nonHeapZeroRC
        kind := .ctor
        tag := tag
        fields := []
        bytes := scalarBytes
        secret := false
        isResetShell := false
      }
      .next {
        s with
        heap := s.heap ++ [cell]
        env := envBind s.env x (.ptr (.heap addr))
        code := k
      }
    | .allocCtor tag args scalarBytes secret =>
      match evalArgsRaw s.env args with
      | none => .stuck .useAfterFree
      | some argVals =>
        match validateHeapStoredVals s.heap argVals with
        | .error e => .stuck e
        | .ok () =>
          let addr := s.heap.length
          let cell : ObjCell := {
            alive := true
            header := .heapRC 1
            kind := .ctor
            tag := tag
            fields := argVals
            bytes := scalarBytes
            secret := secret
            isResetShell := false
          }
          .next {
            s with
            heap := s.heap ++ [cell]
            env := envBind s.env x (.ptr (.heap addr))
            code := k
          }
    | .sallocCtor tag args scalarBytes secret =>
      match evalArgsRaw s.env args with
      | none => .stuck .useAfterFree
      | some argVals =>
        match validateLiveVals s.heap s.stackFrames argVals with
        | .error e => .stuck e
        | .ok () =>
          let cell : ObjCell := {
            alive := true
            header := .nonHeapZeroRC
            kind := .ctor
            tag := tag
            fields := argVals
            bytes := scalarBytes
            secret := secret
            isResetShell := false
          }
          match allocInTopFrame s.stackFrames cell with
          | some (loc, frames') =>
            .next {
              s with
              stackFrames := frames'
              env := envBind s.env x (.ptr loc)
              code := k
            }
          | none => .stuck .danglingStackEscape
    | .oproj slot src =>
      match envLookup s.env src with
      | none => .stuck .useAfterFree
      | some v =>
        match readLiveCell s.heap s.stackFrames v with
        | .error e => .stuck e
        | .ok cell =>
          match cell.fields[slot]? with
          | none => .stuck .useAfterFree
          | some .uninit => .stuck .useAfterFree
          | some fv =>
            match validateLiveVal s.heap s.stackFrames fv with
            | .error e => .stuck e
            | .ok () => .next { s with env := envBind s.env x fv, code := k }
    | .sproj byteIdx src =>
      match envLookup s.env src with
      | none => .stuck .useAfterFree
      | some v =>
        match readLiveCell s.heap s.stackFrames v with
        | .error e => .stuck e
        | .ok cell =>
          match cell.bytes[byteIdx]? with
          | none => .stuck .useAfterFree
          | some b => .next { s with env := envBind s.env x (.scalar b.toNat), code := k }
    | .isShared src =>
      match envLookup s.env src with
      | none => .stuck .useAfterFree
      | some v =>
        match readLiveCell s.heap s.stackFrames v with
        | .error e => .stuck e
        | .ok cell =>
          let sharedFlag : Nat := if cell.header == .heapRC 1 then 0 else 1
          .next { s with env := envBind s.env x (.scalar sharedFlag), code := k }
    | .reset _ src =>
      match envLookup s.env src with
      | some (.ptr (.heap a)) =>
        match s.heap[a]? with
        | none => .stuck .useAfterFree
        | some cell =>
          if !cell.alive || cell.isResetShell then
            .stuck .useAfterFree
          else if cell.header != .heapRC 1 then
            .stuck .aliasedMutation
          else
            let shell : ObjCell := {
              cell with
              fields := List.replicate cell.fields.length .uninit
              isResetShell := true
            }
            let hShell := s.heap.set a shell
            match decFieldVals hShell.length cell.fields hShell with
            | .error e => .stuck e
            | .ok hAfterKids =>
              .next {
                s with
                heap := hAfterKids
                env := envBind s.env x (.resetTok a)
                code := k
              }
      | some (.ptr (.stack _ _)) => .stuck .danglingStackEscape
      | _ => .stuck .useAfterFree
    | .reuse tok tag args scalarBytes =>
      match envLookup s.env tok, evalArgsRaw s.env args with
      | some (.resetTok a), some argVals =>
        match s.heap[a]? with
        | none => .stuck .useAfterFree
        | some cell =>
          if !cell.alive || !cell.isResetShell then
            .stuck .useAfterFree
          else if cell.header != .heapRC 1 then
            .stuck .aliasedMutation
          else
            match validateHeapStoredVals s.heap argVals with
            | .error e => .stuck e
            | .ok () =>
              let reused : ObjCell := {
                cell with
                tag := tag
                fields := argVals
                bytes := scalarBytes
                isResetShell := false
              }
              .next {
                s with
                heap := s.heap.set a reused
                env := envBind s.env x (.ptr (.heap a))
                code := k
              }
      | _, _ => .stuck .useAfterFree
    | .pap fnName args =>
      match evalArgsRaw s.env args with
      | none => .stuck .useAfterFree
      | some argVals =>
        match validateHeapStoredVals s.heap argVals with
        | .error e => .stuck e
        | .ok () =>
          let addr := s.heap.length
          let cell : ObjCell := {
            alive := true
            header := .heapRC 1
            kind := .closure fnName
            tag := 0
            fields := argVals
            bytes := []
            secret := false
            isResetShell := false
          }
          .next {
            s with
            heap := s.heap ++ [cell]
            env := envBind s.env x (.ptr (.heap addr))
            code := k
          }
    | .call fnName args =>
      match findFn prog fnName, evalArgsRaw s.env args with
      | some callee, some argVals =>
        match checkCalleeEntryParams s.heap s.stackFrames callee.params argVals with
        | .error e => .stuck e
        | .ok () =>
          match bindParams callee.params argVals (some []) with
          | none => .stuck .useAfterFree
          | some calleeEnv =>
            let cont : CallCont := {
              retVar := x
              callerEnv := s.env
              callerJpEnv := s.jpEnv
              callerFrameDepth := s.stackFrames.length
              contCode := k
            }
            let calleeFrame : StackFrame := { frameId := s.nextFrameId, slots := [] }
            .next {
              s with
              stackFrames := calleeFrame :: s.stackFrames
              env := calleeEnv
              jpEnv := []
              code := callee.body
              callStack := cont :: s.callStack
              nextFrameId := s.nextFrameId + 1
            }
      | _, _ => .stuck .useAfterFree
  | .jp j params body k =>
    .next { s with jpEnv := jpBind s.jpEnv j { params := params, body := body }, code := k }
  | .jmp j args =>
    match jpLookup s.jpEnv j, evalArgsRaw s.env args with
    | some clos, some argVals =>
      match validateLocalVals s.heap s.stackFrames argVals with
      | .error e => .stuck e
      | .ok () =>
        match bindParams clos.params argVals (some s.env) with
        | some env' => .next { s with env := env', code := clos.body }
        | none => .stuck .useAfterFree
    | _, _ => .stuck .useAfterFree
  | .cases discr alts default? =>
    match envLookup s.env discr with
    | none => .stuck .useAfterFree
    | some dv =>
      match extractTag s.heap s.stackFrames dv with
      | .error e => .stuck e
      | .ok tag =>
        match selectCaseAlt tag alts default? with
        | some branch => .next { s with code := branch }
        | none => .stuck .useAfterFree
  | .ret x =>
    match envLookup s.env x with
    | none => .stuck .useAfterFree
    | some retVal =>
      let targetDepth := match s.callStack with
        | [] => 0
        | cont :: _ => cont.callerFrameDepth
      match popFramesTo s.stackFrames targetDepth with
      | .error e => .stuck e
      | .ok remainingFrames =>
        match validateReturnVal s.heap remainingFrames retVal with
        | .error e => .stuck e
        | .ok () =>
          match s.callStack with
          | [] => .halted retVal s.heap
          | cont :: restStack =>
            .next {
              s with
              stackFrames := remainingFrames
              env := envBind cont.callerEnv cont.retVar retVal
              jpEnv := cont.callerJpEnv
              code := cont.contCode
              callStack := restStack
            }
  | .unreach =>
    .halted .erased s.heap
  | .oset x slot y k =>
    match envLookup s.env x, evalArgRaw s.env y with
    | some target, some yVal =>
      match execOset s.heap s.stackFrames target slot yVal with
      | .ok (heap', frames') => .next { s with heap := heap', stackFrames := frames', code := k }
      | .error e => .stuck e
    | _, _ => .stuck .useAfterFree
  | .sset x byteIdx y k =>
    match envLookup s.env x, envLookup s.env y with
    | some target, some yVal =>
      match execSset s.heap s.stackFrames target byteIdx yVal with
      | .ok (heap', frames') => .next { s with heap := heap', stackFrames := frames', code := k }
      | .error e => .stuck e
    | _, _ => .stuck .useAfterFree
  | .setTag x cidx k =>
    match envLookup s.env x with
    | some target =>
      match execSetTag s.heap s.stackFrames target cidx with
      | .ok (heap', frames') => .next { s with heap := heap', stackFrames := frames', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .inc x n _ k =>
    match envLookup s.env x with
    | some v =>
      match execInc s.heap s.stackFrames v n with
      | .ok heap' => .next { s with heap := heap', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .dec x n persistent k =>
    match envLookup s.env x with
    | some v =>
      match execDec s.heap s.stackFrames v n persistent with
      | .ok heap' => .next { s with heap := heap', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .del x k =>
    match envLookup s.env x with
    | some v =>
      match execDel s.heap v with
      | .ok heap' => .next { s with heap := heap', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .wipeFree x k =>
    match envLookup s.env x with
    | some v =>
      match execWipeFree s.heap v with
      | .ok heap' => .next { s with heap := heap', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .wipeStack x k =>
    match envLookup s.env x with
    | some v =>
      match execWipeStack s.stackFrames v with
      | .ok frames' => .next { s with stackFrames := frames', code := k }
      | .error e => .stuck e
    | none => .stuck .useAfterFree
  | .pushFrame k =>
    let newFrame : StackFrame := { frameId := s.nextFrameId, slots := [] }
    .next {
      s with
      stackFrames := newFrame :: s.stackFrames
      code := k
      nextFrameId := s.nextFrameId + 1
    }
  | .popFrame k =>
    let minDepth := match s.callStack with
      | [] => 1
      | cont :: _ => cont.callerFrameDepth + 1
    if s.stackFrames.length ≤ minDepth then
      .stuck .danglingStackEscape
    else
      match s.stackFrames with
      | [] => .stuck .danglingStackEscape
      | top :: rest =>
        if !checkFrameWiped top then
          .stuck .unwipedSecret
        else
          .next { s with stackFrames := rest, code := k }

/-- Execute up to `n` small-step transitions of `prog` starting from `s`. -/
def stepsN (prog : Prog) : Nat → MachineState → ExecOutcome
  | 0, s => .running s
  | n + 1, s =>
    match step prog s with
    | .next s' => stepsN prog n s'
    | .halted v h => .halted v h
    | .stuck e => .stuck e

/-- Construct an entry `MachineState` for invoking `fn` on `heap₀` and `env₀` with one root lexical stack frame. -/
def mkEntryState (fn : FnDecl) (heap₀ : Heap) (env₀ : Env) : MachineState where
  heap        := heap₀
  stackFrames := [{ frameId := 0, slots := [] }]
  env         := env₀
  jpEnv       := []
  code        := fn.body
  callStack   := []
  nextFrameId := 1

/-! ## Foundational Operational Lemmas -/

@[simp] theorem stepsN_zero (prog : Prog) (s : MachineState) :
    stepsN prog 0 s = .running s := rfl

@[simp] theorem stepsN_succ (prog : Prog) (n : Nat) (s : MachineState) :
    stepsN prog (n + 1) s =
      match step prog s with
      | .next s' => stepsN prog n s'
      | .halted v h => .halted v h
      | .stuck e => .stuck e := rfl

theorem envLookup_bind_eq (env : Env) (x : VarId) (v : Val) :
    envLookup (envBind env x v) x = some v := by
  simp [envBind, envLookup]

theorem envLookup_bind_ne (env : Env) (x y : VarId) (v : Val) (h : y ≠ x) :
    envLookup (envBind env x v) y = envLookup env y := by
  simp [envBind, envLookup, h]

theorem jpLookup_bind_eq (jps : JpEnv) (j : JpId) (c : JpClosure) :
    jpLookup (jpBind jps j c) j = some c := by
  simp [jpBind, jpLookup]

theorem jpLookup_bind_ne (jps : JpEnv) (j j' : JpId) (c : JpClosure) (h : j' ≠ j) :
    jpLookup (jpBind jps j c) j' = jpLookup jps j' := by
  simp [jpBind, jpLookup, h]

theorem cellNeedsZeroize_wiped (flag : Bool) (len : Nat) :
    cellNeedsZeroize {
      alive := false
      header := .heapRC 0
      bytes := List.replicate len 0
      secret := flag
    } = false := by
  unfold cellNeedsZeroize
  induction len with
  | zero => simp
  | succ k ih =>
    cases flag <;> simp_all [List.replicate_succ]

end Lean.Compiler.LCNF.Verification
