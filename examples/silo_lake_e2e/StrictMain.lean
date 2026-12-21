import SiloLakeE2E.Kernels
import SiloLakeE2E.Gate

open SiloLakeE2E

def main : IO UInt32 := do
  let w1 := silo_fe_select_word 1 0x11112222 0x33334444
  return if w1 == 0x11112222 then 0 else 1
