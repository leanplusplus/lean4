/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Lean.Compiler.LCNF.CompilerM
public import Lean.Compiler.LCNF.Uniqueness.Contract
import Init.While

/-!
# What the uniqueness check knows at one program point

Each value the check follows has a *token*. A variable's `Shape` says which tokens its value and
the tracked parts of its value have. A position is unique when its token has not escaped and no
other live variable holds the same token: the check counts holders, it does not track ownership.

Tokens are kept in a union-find, because several values can end up in one place that the types
describe as one position (the elements of an array), and because branches are merged.
-/

public section

namespace Lean.Compiler.LCNF.Uniqueness

inductive Shape where
  /-- No heap value here: a scalar, an erased term, a constructor without fields. -/
  | bot
  /-- A value the check knows nothing about; never unique. -/
  | shared
  /-- A tracked value, with one child per tracked position of its type (see `IndLayout`). -/
  | node (tok : Nat) (kids : Array Shape)
  deriving Inhabited

structure Tok where
  parent : Nat
  /-- Some reference to the value is held where the check cannot see it. -/
  escaped : Bool := false
  /-- Unique only if the caller's `@*?` arguments were. -/
  cond : Bool := false
  /-- The `let`s whose value contains this token. None of them may become a shared constant. -/
  sites : List FVarId := []
  deriving Inhabited

structure PState where
  shapes : FVarIdMap Shape := {}
  toks : Array Tok := #[]
  /-- `v ↦ (xs, i)`: `v` was read from index `i` of the array `xs`. -/
  reads : FVarIdMap (FVarId × FVarId) := {}
  deriving Inhabited

namespace PState

partial def find (s : PState) (t : Nat) : Nat :=
  let p := s.toks[t]!.parent
  if p == t then t else s.find p

def shape (s : PState) (x : FVarId) : Shape :=
  (s.shapes.get? x).getD .shared

def argShape (s : PState) : Arg .pure → Shape
  | .fvar x => s.shape x
  | _ => .bot

def fresh (s : PState) (sites : List FVarId := []) (cond := false) : Nat × PState :=
  let n := s.toks.size
  (n, { s with toks := s.toks.push { parent := n, sites, cond } })

def modifyRoot (s : PState) (t : Nat) (f : Tok → Tok) : PState :=
  { s with toks := s.toks.modify (s.find t) f }

partial def escape (s : PState) : Shape → PState
  | .node t kids => kids.foldl escape (s.modifyRoot t ({ · with escaped := true }))
  | _ => s

private def mergeSites (a b : List FVarId) : List FVarId :=
  b.foldl (init := a) fun a x => if a.contains x then a else x :: a

/-- Put two classes together. `self` says what holding one class twice means: an escape, or nothing. -/
def union (s : PState) (a b : Nat) (selfEscapes : Bool) : PState :=
  let ra := s.find a
  let rb := s.find b
  if ra == rb then
    if selfEscapes then s.modifyRoot ra ({ · with escaped := true }) else s
  else
    let tb := s.toks[rb]!
    let toks := s.toks.modify rb ({ · with parent := ra })
    let toks := toks.modify ra fun ta =>
      { ta with escaped := ta.escaped || tb.escaped, cond := ta.cond || tb.cond
                sites := mergeSites ta.sites tb.sites }
    { s with toks }

/--
The shape of a position that holds both `a` and `b` at once, such as the elements of an array
after a `push`. Holding one token twice there means two references to one value.
-/
partial def coexist (s : PState) (a b : Shape) : Shape × PState :=
  match a, b with
  | .bot, x | x, .bot => (x, s)
  | .shared, x | x, .shared => (.shared, s.escape x)
  | .node ta ka, .node tb kb =>
    let s := s.union ta tb (selfEscapes := true)
    let n := max ka.size kb.size
    let (kids, s) := n.fold (init := (#[], s)) fun i _ (kids, s) =>
      let (k, s) := s.coexist (ka[i]?.getD .bot) (kb[i]?.getD .bot)
      (kids.push k, s)
    (.node ta kids, s)

partial def count (s : PState) (root : Nat) : Shape → Nat
  | .node t kids => kids.foldl (init := if s.find t == root then 1 else 0) fun n k => n + s.count root k
  | _ => 0

partial def addSite (s : PState) (x : FVarId) : Shape → PState
  | .node t kids =>
    let s := s.modifyRoot t fun tok => if tok.sites.contains x then tok else { tok with sites := x :: tok.sites }
    kids.foldl (addSite · x) s
  | _ => s

/-- A copy of `sh` in which every token is new: the same value, known to be held nowhere else. -/
partial def refresh (s : PState) (sh : Shape) : Shape × PState :=
  let (sh, s, _) := go sh s []
  (sh, s)
where
  go (sh : Shape) (s : PState) (map : List (Nat × Nat)) : Shape × PState × List (Nat × Nat) :=
    match sh with
    | .node t kids =>
      let r := s.find t
      let (t', s, map) := match map.lookup r with
        | some t' => (t', s, map)
        | none =>
          let old := s.toks[r]!
          let n := s.toks.size
          (n, { s with toks := s.toks.push { old with parent := n } }, (r, n) :: map)
      let (kids, s, map) := kids.foldl (init := (#[], s, map)) fun (kids, s, map) k =>
        let (k, s, map) := go k s map
        (kids.push k, s, map)
      (.node t' kids, s, map)
    | sh => (sh, s, map)

end PState

/-- How many tracked values are nested in `sh`. -/
partial def Shape.depth : Shape → Nat
  | .node _ kids => 1 + kids.foldl (fun d k => max d k.depth) 0
  | _ => 0

/--
`sh` with nothing tracked below `limit` levels. What was there has a holder the state no longer
describes, so it counts as escaped.
-/
partial def PState.cut (s : PState) (sh : Shape) (limit : Nat) : Shape × PState :=
  match sh with
  | .node t kids =>
    if limit == 0 then (.shared, s.escape sh) else
      let (kids, s) := kids.foldl (init := (#[], s)) fun (acc, s) k =>
        let (k, s) := s.cut k (limit - 1)
        (acc.push k, s)
      (.node t kids, s)
  | sh => (sh, s)

/-! ## Merging the states that reach one program point -/

namespace Merge

structure St where
  out : PState := {}
  /-- Per incoming state: its token class ↦ the merged token. -/
  seen : Array (Std.HashMap Nat Nat)
  /-- Per incoming state: classes that had a holder the merged state forgot. -/
  lost : Array (Array Nat)

abbrev M := StateM St

private partial def lose (states : Array PState) (i : Nat) : Shape → M Unit
  | .node t kids => do
    let r := states[i]!.find t
    modify fun s => { s with lost := s.lost.modify i (·.push r) }
    kids.forM (lose states i)
  | _ => return ()

/-- One position, as each incoming state sees it. -/
partial def position (states : Array PState) (shs : Array Shape) : M Shape := do
  if shs.all (· matches .bot) then
    return .bot
  if shs.any (· matches .shared) then
    for h : i in *...shs.size do lose states i shs[i]
    return .shared
  let t ← modifyGet fun s => let (t, out) := s.out.fresh; (t, { s with out })
  let mut arity := 0
  for h : i in *...shs.size do
    let .node tok kids := shs[i] | continue
    arity := max arity kids.size
    let r := states[i]!.find tok
    let old := states[i]!.toks[r]!
    modify fun s =>
      let out := s.out.modifyRoot t fun new =>
        { new with escaped := new.escaped || old.escaped, cond := new.cond || old.cond
                   sites := old.sites.foldl (init := new.sites) fun a x => if a.contains x then a else x :: a }
      match s.seen[i]![r]? with
      | some t' => { s with out := out.union t t' (selfEscapes := false) }
      | none => { s with out, seen := s.seen.modify i (·.insert r t) }
  let mut kids := #[]
  for j in *...arity do
    let col := shs.map fun
      | .node _ ks => ks[j]?.getD .bot
      | sh => sh
    kids := kids.push (← position states col)
  return .node t kids

end Merge

/--
The state at a point several paths reach, over the variables that matter from there on. Two
positions share a token if they do on any path; a token has escaped if it has on any path.
-/
def mergeStates (states : Array PState) (vars : Array FVarId) : PState :=
  if h : states.size = 1 then states[0] else
  let go : Merge.M Unit := do
    for x in vars do
      if (← get).out.shapes.contains x then continue
      let sh ← Merge.position states (states.map (·.shape x))
      modify fun s => { s with out.shapes := s.out.shapes.insert x sh }
  let ((), s) := go.run { seen := states.map fun _ => {}, lost := states.map fun _ => #[] }
  let out := states.size.fold (init := s.out) fun i _ out =>
    s.lost[i]!.foldl (init := out) fun out r =>
      match s.seen[i]![r]? with
      | some t => out.modifyRoot t ({ · with escaped := true })
      | none => out
  let reads := match states[0]? with
    | none => {}
    | some first => first.reads.foldl (init := ({} : FVarIdMap (FVarId × FVarId))) fun acc v e =>
      if states.all (·.reads.get? v == some e) then acc.insert v e else acc
  { out with reads }

/-- A state's content over `vars` with tokens numbered by first use, to compare two states. -/
def canonical (s : PState) (vars : Array FVarId) : Array Nat := Id.run do
  let mut out := #[]
  let mut ids : Std.HashMap Nat Nat := {}
  let mut todo := vars.toList.map s.shape
  while !todo.isEmpty do
    let sh :: rest := todo | break
    todo := rest
    match sh with
    | .bot => out := out.push 0
    | .shared => out := out.push 1
    | .node t kids =>
      let r := s.find t
      let id := ids.getD r ids.size
      ids := ids.insert r id
      let tok := s.toks[r]!
      out := out.push 2 |>.push id |>.push (if tok.escaped then 1 else 0)
        |>.push (if tok.cond then 1 else 0) |>.push tok.sites.length |>.push kids.size
      todo := kids.toList ++ todo
  return out

/-! ## What a helper returns -/

/--
The result of a compiler-made helper apart from the state it was returned in: which positions
hold a value that nothing else holds. Used for the helper's calls to itself.
-/
inductive RShape where
  | bot
  | shared
  | node (cond : Bool) (sites : List FVarId) (kids : Array RShape)
  deriving Inhabited

namespace RShape

/-- `hs` are the shapes that hold a reference when the helper returns `sh`, `sh` among them. -/
partial def ofShape (s : PState) (hs : Array Shape) (sh : Shape) : RShape :=
  match sh with
  | .bot => .bot
  | .shared => .shared
  | .node t kids =>
    let r := s.find t
    let tok := s.toks[r]!
    if tok.escaped || hs.foldl (init := 0) (fun n h => n + s.count r h) != 1 then .shared
    else .node tok.cond tok.sites (kids.map (ofShape s hs ·))

partial def depth : RShape → Nat
  | .node _ _ kids => 1 + kids.foldl (fun d k => max d k.depth) 0
  | _ => 0

/-- `r` with nothing tracked below `limit` levels. -/
partial def cut (r : RShape) (limit : Nat) : RShape :=
  match r with
  | .node c sites kids => if limit == 0 then .shared else .node c sites (kids.map (·.cut (limit - 1)))
  | r => r

partial def join : RShape → RShape → RShape
  | .bot, x | x, .bot => x
  | .shared, _ | _, .shared => .shared
  | .node c1 s1 k1, .node c2 s2 k2 =>
    let sites := s2.foldl (init := s1) fun a x => if a.contains x then a else x :: a
    let kids := (Array.range (max k1.size k2.size)).map fun i => join (k1[i]?.getD .bot) (k2[i]?.getD .bot)
    .node (c1 || c2) sites kids

partial def same : RShape → RShape → Bool
  | .bot, .bot | .shared, .shared => true
  | .node c1 s1 k1, .node c2 s2 k2 =>
    c1 == c2 && s1.length == s2.length && k1.size == k2.size && k1.size.all fun i _ => same k1[i]! k2[i]!
  | _, _ => false

end RShape

/-- A value with the uniqueness `r` describes, on tokens of its own. -/
partial def PState.adopt (s : PState) : RShape → Shape × PState
  | .bot => (.bot, s)
  | .shared => (.shared, s)
  | .node cond sites kids =>
    let (t, s) := s.fresh sites cond
    let (kids, s) := kids.foldl (init := (#[], s)) fun (acc, s) k =>
      let (k, s) := s.adopt k
      (acc.push k, s)
    (.node t kids, s)

end Lean.Compiler.LCNF.Uniqueness
