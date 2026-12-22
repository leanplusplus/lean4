/-
Copyright (c) 2026 Alex Newman. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
import Lean.Compiler.BinCheck.Manifest
import Lean.Compiler.BinCheck.Doit
import Lean.Compiler.BinCheck.Binary
import Lean.Compiler.BinCheck.Audit
import Lean.Compiler.BinCheck.MachOArm64
import Lean.Compiler.BinCheck.Sail.Types
import Lean.Compiler.BinCheck.Sail.DecoderX86
import Lean.Compiler.BinCheck.Sail.ElfExtract
import Lean.Compiler.BinCheck.Sail.Semantics
import Lean.Compiler.BinCheck.Sail.Analyze
import Lean.Compiler.BinCheck.Sail.Soundness
import Lean.Compiler.BinCheck.Gate
import Lean.Compiler.BinCheck.Sail.RelationalBv
