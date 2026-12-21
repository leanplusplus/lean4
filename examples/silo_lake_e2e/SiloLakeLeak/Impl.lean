namespace SiloLakeLeak

structure PlainFe where
  a0 : UInt64
  a1 : UInt64
  a2 : UInt64
  a3 : UInt64

set_option compiler.ignoreBorrowAnnotation true in
/-- Deliberate short-circuit branch on limbs in memory (leaky negative control caught by Lake's post-link `sail-audit --strict`). -/
@[export silo_fe_same_leak, noinline]
def feSameLeakImpl (a b : @& PlainFe) : UInt64 :=
  if a.a0 != b.a0 then a.a0 ^^^ 1
  else if a.a1 != b.a1 then a.a1 ^^^ 2
  else if a.a2 != b.a2 then a.a2 ^^^ 3
  else if a.a3 != b.a3 then a.a3 ^^^ 4
  else 0

end SiloLakeLeak
