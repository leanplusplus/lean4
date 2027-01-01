import Lean.Compiler.LCNF.EmitC
import Init.System.Volatile
import Init.Data.MutByteSlice

/-!
Verifies that importing header-only `@[extern_inline]` modules (`Init.System.Volatile` and
`Init.Data.MutByteSlice`) and calling `MutByteSlice.zeroRange` emits zero `initialize_*` calls
for those modules and zero references to `l_MutByteSlice_zeroLoop` or `memset`.
-/

def freestandingProbe (addr : UInt64) (len : UInt32) : BaseIO UInt32 := do
  let s := MutByteSlice.fromRawAddr addr len
  if s.size >= 16 then
    s.zeroRange 0 16
  let v ← Volatile.load32 addr
  Volatile.store32 (addr + 4) (v + 1)
  Volatile.fence
  Volatile.cpuPause
  return v

#eval open Lean Lean.Compiler.LCNF in show CoreM Unit from do
  let allDecls ← getLocalImpureDecls
  let cCode ← emitCForDecls `FreestandingNoInitTest allDecls
  let forbidden := [
    "initialize_Init_System_Volatile",
    "initialize_Init_Data_MutByteSlice",
    "l_MutByteSlice_zeroLoop",
    "memset("
  ]
  for pat in forbidden do
    if cCode.contains pat then
      throwError s!"unexpected freestanding glue reference `{pat}` in generated C"
