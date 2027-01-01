import Init.Data.MutByteSlice
import Lean.Compiler.ValueTypeAttr

/-!
Native compile+run tests for `@[value_type]` and `MutByteSlice` fixes from REVIEW-ergonomics-v5:
- Blocker 3: plain `MutByteSlice` and user `@[value_type]` passed to unbox-param+unbox-return fn with escaping result (`u4`, `u1`)
- Blocker 8: passing the FIRST nested field of a `@[value_type]` struct + derived `BEq` (`d1`, `y2`)
- Blocker 9: nested `@[value_type]` fields + `USize` field (`d4`, `d5`)
- Should-fix: `compiler.unique.elideExclusive` with in-place update of `@*` `@[value_type]` param (`r2`)
-/

-- Blocker 3 (plain MutByteSlice)
structure Info where
  p : UInt64
  n : UInt64

@[noinline] def info (s : MutByteSlice) : Info :=
  { p := s.ptr + 1, n := s.len.toUInt64 }

@[noinline] def keepInfo (a : UInt64) (n : UInt32) : List Info :=
  [info { ptr := a, len := n }]

-- Blocker 3 (user @[value_type])
@[value_type] structure V where
  a : UInt32
  b : UInt8

structure W where
  p : UInt64
  q : UInt64

@[noinline] def convV (v : V) : W :=
  { p := v.a.toUInt64 + 1, q := v.b.toUInt64 }

@[noinline] def keepW (n : UInt32) : List W :=
  [convV { a := n, b := 3 }]

-- Blocker 8 (first nested field + derived BEq)
@[value_type] structure Mac48 where
  lo : UInt32
  hi : UInt16
  deriving BEq

@[value_type] structure EthHdr where
  dst : Mac48
  src : Mac48
  ethType : UInt16
  deriving BEq

@[noinline] def macChecksum (m : Mac48) : UInt64 :=
  m.lo.toUInt64 + m.hi.toUInt64 * 7

@[noinline] def ethChecksum (e : EthHdr) : UInt64 :=
  macChecksum e.dst + macChecksum e.src + e.ethType.toUInt64

-- Blocker 9 (nested value_type + USize)
@[value_type] structure MixedE where
  d : Mac48
  s : Mac48
  u : USize
  t : UInt16

@[noinline] def getT (e : MixedE) : UInt64 :=
  e.t.toUInt64

@[noinline] def getTU (e : MixedE) : UInt64 :=
  e.t.toUInt64 + e.u.toUInt64

@[noinline] def mkMixedE (n : UInt32) (u : USize) : MixedE :=
  { d := { lo := n, hi := 1 }, s := { lo := n + 1, hi := 2 }, u := u, t := 5 }

-- Should-fix r2 (elideExclusive + @* value_type update)
set_option compiler.unique.elideExclusive true in
@[noinline] def updMac (m : @* Mac48) : UInt64 :=
  let m' := { m with lo := m.lo + 1 }
  macChecksum m' * 100

def main : IO Unit := do
  let r ← IO.mkRef (10 : UInt32)
  let n ← r.get
  IO.println s!"u4={(keepInfo 5 n).map fun w => w.p + w.n}"
  IO.println s!"u1={(keepW n).map fun w => w.p + w.q}"
  let e : EthHdr := { dst := { lo := n, hi := 1 }, src := { lo := 20, hi := 2 }, ethType := 0x0800 }
  IO.println s!"d1={ethChecksum e} y2={e == e}"
  let mr ← IO.mkRef (mkMixedE 7 99)
  let me ← mr.get
  IO.println s!"d4={getT me} {getTU me}"
  IO.println s!"r2={updMac { lo := n + 1, hi := 1 }}"
