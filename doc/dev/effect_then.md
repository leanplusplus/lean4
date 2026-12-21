# `Lean.effectThen`: an effect, then a continuation, with no closure

Some functions take a closure only to say "afterwards":

```lean
@[extern "probe_hit", never_extract] def hit (site : USize) (k : Unit → α) : α := k ()

def f (d : @& Key) : UInt64 := hit 7 fun _ => use d
```

The C function behind `hit` records something and then calls `k`. The closure costs an allocation
and an indirect call, it turns a tail call in `k` into an ordinary one, and it captures every
variable `k` uses. That last point makes the idiom unusable where it is wanted most: a `@[secret]`
or `@*` value may not be captured by a closure, so a coverage probe written this way cannot be put
in a function that holds a key (`@[secret]` value cannot be captured by a closure).

`Lean.effectThen` says the same thing without the closure:

```lean
@[extern "probe_mark", never_extract] def mark (site : USize) : Bool := true

def f (d : @& Key) : UInt64 := Lean.effectThen (mark 7) fun _ => use d
```

`effectThen a k` is `k ()`. Its first argument is evaluated before it, as any argument is, and that
evaluation is the effect.

## What the compiler does

`Lean.Compiler.LCNF.lowerEffectThen` is the first pass of the base phase after `init`. It rewrites

```
let r := Lean.effectThen β α a k
```

to

```
let _x.1 := Lean.keepEffect β a
let _x.2 := PUnit.unit
let r := k _x.2
```

`simp` then puts the body of `k` in place, since `k` is a local function used once. From there on
the code is what the compiler makes of `k ()` alone, plus `keepEffect`: join points are found, a
loop stays a loop, and no closure is made, so the secret and uniqueness checks see straight-line
code.

`Lean.keepEffect a` keeps the evaluation of `a` where it was written once nothing reads `a`:

* `simp` and `elimDead` do not remove it (`Simp/Main.lean`, `LetValue.safeToElim`);
* `floatLetIn` does not move it into a branch;
* `cse` does not merge two of them and `extractClosed` does not move one out of its function,
  because it is `@[never_extract]`. The function that produces `a` has to be `@[never_extract]`
  too, as any function with a hidden effect must be.

The pass first ran late, just ahead of `lambdaLifting`. That also avoided the closure, but a
continuation shared by two probes had by then stayed a local function (it was called from inside
the closures, so it could not become a join point) and was lifted to a function of its own. A
`for` loop with probes in it then stopped being a loop in place: it built a result cell on every
turn, and the ownership check refused the shape that came out.

## What is not rewritten

`effectThen` used as a value, not applied (`List.map Lean.effectThen …`), stays a call to its
`@[extern]` implementation, which applies the closure. A continuation that is a function the caller
passed is called directly, with no new closure.

## Test

`tests/compile/effect_then.lean` marks numbered sites and prints how often each was reached: one
per branch, one per turn of a loop of three million turns (which overflows the stack if the tail
call is lost), a site ahead of a `match`, the same site twice on one path, and a continuation that
uses a `@[secret]` value.
