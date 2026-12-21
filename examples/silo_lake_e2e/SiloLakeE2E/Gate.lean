import SiloLakeE2E.Proofs

/-!
# Kernel Axiom Gate (`SiloLakeE2E.Gate`)

Enforces `0` `sorry` and strictly foundational axioms (`[propext]` / `[propext, Classical.choice, Quot.sound]`)
on every algebraic specification theorem of `SiloLakeE2E`.
-/

/-- info: 'SiloLakeE2E.silo_fe_select_word_one' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SiloLakeE2E.silo_fe_select_word_one

/-- info: 'SiloLakeE2E.silo_fe_select_word_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SiloLakeE2E.silo_fe_select_word_zero

/-- info: 'SiloLakeE2E.feCtEq_eq_one_iff' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SiloLakeE2E.feCtEq_eq_one_iff

/-- info: 'SiloLakeE2E.silo_fe_temp_stack_eq_spec' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SiloLakeE2E.silo_fe_temp_stack_eq_spec

/-- info: 'SiloLakeE2E.silo_fe_consume_wipe_eq' does not depend on any axioms -/
#guard_msgs in
#print axioms SiloLakeE2E.silo_fe_consume_wipe_eq

/-- info: 'SiloLakeE2E.feAddInPlace_mod_p' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms SiloLakeE2E.feAddInPlace_mod_p
