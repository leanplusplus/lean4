/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck
import Lean.Compiler.BinCheck.Main

def main (args : List String) : IO UInt32 :=
  Lean.Compiler.BinCheck.binCheckMain args
