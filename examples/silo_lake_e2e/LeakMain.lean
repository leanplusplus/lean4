import SiloLakeE2E.Kernels
import SiloLakeLeak.Impl
import SiloLakeLeak.Spec

open SiloLakeE2E SiloLakeLeak

@[noinline]
def mkLeakFe (x : UInt64) : @* Fe :=
  ⟨x, x + 1, x + 2, x + 3⟩

def main : IO UInt32 := do
  let a := mkLeakFe 1
  let b := mkLeakFe 2
  let r := feSameLeak a b
  let _ := silo_fe_consume_wipe a
  let _ := silo_fe_consume_wipe b
  return r.toUInt32
