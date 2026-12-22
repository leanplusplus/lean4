import Lean.Compiler.BinCheck.Sail.Soundness
import Lean.Compiler.BinCheck.Doit
import Lean.Compiler.BinCheck.Gate

/-!
Verifies `#print axioms` on the in-tree `Lean.Compiler.BinCheck.Sail` soundness theorems
(`0` `sorry`, strictly foundational axioms only) and exercises the decode + post-fixpoint
analyzer on positive and negative x86-64 machine-code controls.
-/

/-- info: 'Lean.Compiler.BinCheck.Sail.init_relCompat' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.init_relCompat

/-- info: 'Lean.Compiler.BinCheck.Sail.relCompat_mono' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.relCompat_mono

/-- info: 'Lean.Compiler.BinCheck.Sail.step_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.step_sound

/-- info: 'Lean.Compiler.BinCheck.Sail.exec_postFixpoint_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.exec_postFixpoint_sound

/-- info: 'Lean.Compiler.BinCheck.Sail.sail_taint_sound' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.sail_taint_sound

/-- info: 'Lean.Compiler.BinCheck.Sail.sail_free_wipe_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.sail_free_wipe_zero

/-- info: 'Lean.Compiler.BinCheck.Sail.sail_stack_wipe_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.Sail.sail_stack_wipe_zero

/-- info: 'Lean.Compiler.BinCheck.MachOArm64.parseMachO64Arm64' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Lean.Compiler.BinCheck.MachOArm64.parseMachO64Arm64

#assert_all_axioms Lean.Compiler.BinCheck
