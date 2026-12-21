import SiloLakeE2E.Kernels
import SiloLakeE2E.Proofs
import SiloLakeE2E.Gate

open SiloLakeE2E

@[noinline]
def mkSecretFe (x0 x1 x2 x3 : UInt64) : @* Fe :=
  ⟨x0, x1, x2, x3⟩

def main : IO UInt32 := do
  let w1 := silo_fe_select_word 1 0xdeadbeef 0xcafebabe
  let w0 := silo_fe_select_word 0 0xdeadbeef 0xcafebabe
  if w1 != 0xdeadbeef || w0 != 0xcafebabe then
    return 1
  let a := mkSecretFe 10 20 30 40
  let b := mkSecretFe (10 ^^^ 0xff) (20 ^^^ 0xff) (30 ^^^ 0xff) (40 ^^^ 0xff)
  let eqStack := silo_fe_temp_stack_eq a b 0xff
  let c := feAddInPlace a b
  let sumC := silo_fe_consume_wipe c
  let sumA := silo_fe_consume_wipe a
  if eqStack != 1 then
    return 2
  if sumA != 100 then
    return 3
  if sumC == 0 then
    return 4
  return 0
