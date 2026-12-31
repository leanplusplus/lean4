import Lean
/-!
A `@*`, `@*?` or `@pub` mark in the statement of a theorem has no meaning and is erased. The
asynchronous elaboration of a theorem commits its signature before its proof is elaborated; that
signature must be the erased one, or `commitConst` reports a type mismatch.
-/

def put (out : @* ByteArray) (b : UInt8) : @* ByteArray := out.push b

theorem t₁ (b : @* ByteArray) : put b 1 = put b 1 := rfl
theorem t₂ (b : @*? ByteArray) (h : b.size = 0) : b.size = 0 := h
theorem t₃ (b : @pub ByteArray) : b.size = b.size := rfl
theorem t₄ (f : @* ByteArray → @* ByteArray) (b : ByteArray) : f b = f b := by rfl
theorem t₅ : ∀ (b : @* ByteArray), put b 1 = put b 1 := fun _ => rfl

theorem t₆ (b : @* ByteArray) : (n : Nat) → put b 1 = put b 1
  | 0 => rfl
  | n+1 => t₆ b n

@[simp] theorem size_put (b : @* ByteArray) (x : UInt8) : (put b x).size = b.size + 1 := by
  simp [put]

example (b : ByteArray) : (put b 1).size = b.size + 1 := by simp

section
variable (v : @* ByteArray)
theorem t₇ : put v 1 = put v 1 := rfl
end

namespace N
private theorem t₈ (b : @* ByteArray) : put b 1 = put b 1 := rfl
protected theorem t₉ (b : @* ByteArray) : put b 1 = put b 1 := N.t₈ b
end N

axiom ax (b : @* ByteArray) : put b 1 = put b 1
example (b : @* ByteArray) : put b 1 = put b 1 := rfl

/-- info: t₁ (b : ByteArray) : put b 1 = put b 1 -/
#guard_msgs in #check t₁
/-- info: t₄ (f : ByteArray → ByteArray) (b : ByteArray) : f b = f b -/
#guard_msgs in #check t₄
/-- info: size_put (b : ByteArray) (x : UInt8) : (put b x).size = b.size + 1 -/
#guard_msgs in #check size_put
/-- info: N.t₉ (b : ByteArray) : put b 1 = put b 1 -/
#guard_msgs in #check N.t₉

/-! Marks under a binder notation, in a `fun`, and inside the proof. -/

theorem tex : ∃ (b : @* ByteArray), b.size = 0 := ⟨.empty, rfl⟩
theorem tall : ∀ n : Nat, ∃ xs : @* Array Nat, xs.size = n := fun n => ⟨Array.replicate n 0, by simp⟩
theorem tfun : (fun (b : @* ByteArray) => b.size) = (fun b => b.size) := rfl
theorem tsub : {b : @* ByteArray // b.size = 0} = {b : ByteArray // b.size = 0} := rfl
theorem tsig : ((xs : @* Array Nat) × Fin (xs.size + 1)) = ((xs : Array Nat) × Fin (xs.size + 1)) := rfl
theorem tarr : ∀ (f : (@* ByteArray) → ByteArray) (b : @* ByteArray), f b = f b := fun _ _ => rfl
theorem thave (b : ByteArray) : put b 1 = put b 1 := by
  have h : ∀ (c : @* ByteArray), put c 1 = put c 1 := fun _ => rfl
  exact h b
theorem tshow (b : ByteArray) : put b 1 = put b 1 :=
  have h (c : @* ByteArray) : put c 1 = put c 1 := rfl
  h b
theorem tlet (b : ByteArray) : put b 1 = put b 1 :=
  let f : @* ByteArray → @* ByteArray := fun (c : @* ByteArray) => put c 1
  show f b = f b from rfl

/-- info: tex : ∃ b, b.size = 0 -/
#guard_msgs in #check tex
/-- info: tfun : (fun b => b.size) = fun b => b.size -/
#guard_msgs in #check tfun
/-- info: tsub : { b // b.size = 0 } = { b // b.size = 0 } -/
#guard_msgs in #check tsub
/-- info: tarr (f : ByteArray → ByteArray) (b : ByteArray) : f b = f b -/
#guard_msgs in #check tarr

/-- info: false -/
#guard_msgs in
#eval show Lean.CoreM Bool from do
  let names := [``tex, ``tall, ``tfun, ``tsub, ``tsig, ``tarr, ``thave, ``tshow, ``tlet]
  names.anyM fun n => return (← Lean.getConstInfo n).type.hasCompilerMarks

-- The same statements with synchronous elaboration.
set_option Elab.async false in
theorem s₁ (b : @* ByteArray) : put b 1 = put b 1 := rfl

set_option Elab.async false in
theorem s₂ : ∃ (b : @* ByteArray), (fun (c : @* ByteArray) => c.size) b = 0 := ⟨.empty, rfl⟩
