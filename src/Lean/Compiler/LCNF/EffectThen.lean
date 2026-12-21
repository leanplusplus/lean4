/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.PassManager
import Lean.Compiler.LCNF.CompilerM
import Init.Util

/-!
# Lowering `Lean.effectThen` without a closure

`Lean.effectThen a k` means "evaluate `a` for its effect, then run `k ()`". Written with an
ordinary function that would cost a closure for `k`, and a closure may not capture a `@[secret]`
or `@*` value. This pass, the first of the base phase after `init`, rewrites

```
let r := Lean.effectThen β α a k
```

to

```
let _x.1 := Lean.keepEffect β a
let _x.2 := PUnit.unit
let r := k _x.2
```

`simp` then puts the body of `k` in place when `k` is a local function, which it is when
`effectThen` was applied to a `fun`. From there on the code is what the compiler makes of `k ()`
alone, plus `keepEffect`: join points are found, loops stay loops, and no closure is ever made.

`keepEffect` is what holds `a` in place: `simp` and `elimDead` do not remove it, `floatLetIn` does
not move it, and `cse` and `extractClosed` leave it alone because it is `@[never_extract]`.

Doing this late instead, just ahead of `lambdaLifting`, also avoids the closure, but by then a
continuation shared by two probes has stayed a local function (it was called from inside the
closures, so it could not become a join point) and is lifted to a function of its own.
-/

public section

namespace Lean.Compiler.LCNF

namespace EffectThen

partial def lowerCode (code : Code .pure) : CompilerM (Code .pure) := do
  match code with
  | .let decl k =>
    let k ← lowerCode k
    if let .const declName _ args := decl.value then
      if declName == ``Lean.effectThen && args.size ≥ 4 then
        if let .fvar f := args[3]! then
          let unitType := mkConst ``PUnit [Level.one]
          let keep ← mkLetDecl (← mkFreshBinderName `_x) unitType
            (.const ``Lean.keepEffect [] #[args[0]!, args[2]!])
          let unit ← mkLetDecl (← mkFreshBinderName `_x) unitType (.const ``PUnit.unit [Level.one] #[])
          let decl ← decl.updateValue (.fvar f (#[.fvar unit.fvarId] ++ args.extract 4 args.size))
          return .let keep (.let unit (.let decl k))
    return code.updateLet! decl k
  | .fun decl k =>
    let decl ← decl.updateValue (← lowerCode decl.value)
    return code.updateFun! decl (← lowerCode k)
  | .jp decl k =>
    let decl ← decl.updateValue (← lowerCode decl.value)
    return code.updateFun! decl (← lowerCode k)
  | .cases c =>
    let alts ← c.alts.mapM fun alt => return alt.updateCode (← lowerCode alt.getCode)
    return code.updateAlts! alts
  | .return _ | .jmp .. | .unreach _ =>
    return code

def visitDecl (decl : Decl .pure) : CompilerM (Decl .pure) := do
  let .code code := decl.value | return decl
  return { decl with value := .code (← lowerCode code) }

end EffectThen

def lowerEffectThen : Pass :=
  .mkPerDeclaration `lowerEffectThen .base EffectThen.visitDecl

builtin_initialize registerTraceClass `Compiler.lowerEffectThen (inherited := true)

end Lean.Compiler.LCNF
