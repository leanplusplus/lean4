/-
Copyright (c) 2026 Lean FRO, LLC. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alex Newman
-/
module

prelude
public import Init.System.IO

public section

namespace Volatile

/-- Volatile 8-bit load from raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint8_t *)(uintptr_t)#1" c inline "*(volatile uint8_t *)(uintptr_t)#1"]
opaque load8 (addr : UInt64) : BaseIO UInt8

/-- Volatile 16-bit load from raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint16_t *)(uintptr_t)#1" c inline "*(volatile uint16_t *)(uintptr_t)#1"]
opaque load16 (addr : UInt64) : BaseIO UInt16

/-- Volatile 32-bit load from raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint32_t *)(uintptr_t)#1" c inline "*(volatile uint32_t *)(uintptr_t)#1"]
opaque load32 (addr : UInt64) : BaseIO UInt32

/-- Volatile 64-bit load from raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint64_t *)(uintptr_t)#1" c inline "*(volatile uint64_t *)(uintptr_t)#1"]
opaque load64 (addr : UInt64) : BaseIO UInt64

/-- Volatile 8-bit store of `v` to raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint8_t *)(uintptr_t)#1 = #2;" c inline "(*(volatile uint8_t *)(uintptr_t)#1 = #2, lean_box(0))"]
opaque store8 (addr : UInt64) (v : UInt8) : BaseIO Unit

/-- Volatile 16-bit store of `v` to raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint16_t *)(uintptr_t)#1 = #2;" c inline "(*(volatile uint16_t *)(uintptr_t)#1 = #2, lean_box(0))"]
opaque store16 (addr : UInt64) (v : UInt16) : BaseIO Unit

/-- Volatile 32-bit store of `v` to raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint32_t *)(uintptr_t)#1 = #2;" c inline "(*(volatile uint32_t *)(uintptr_t)#1 = #2, lean_box(0))"]
opaque store32 (addr : UInt64) (v : UInt32) : BaseIO Unit

/-- Volatile 64-bit store of `v` to raw memory/MMIO address `addr`. -/
@[extern c_inline inline "*(volatile uint64_t *)(uintptr_t)#1 = #2;" c inline "(*(volatile uint64_t *)(uintptr_t)#1 = #2, lean_box(0))"]
opaque store64 (addr : UInt64) (v : UInt64) : BaseIO Unit

/-- Full hardware memory barrier (`mfence` on x86_64, `dmb sy` on aarch64). -/
@[extern c_inline inline "#if defined(__x86_64__) || defined(_M_X64)\n__asm__ __volatile__(\"mfence\" ::: \"memory\");\n#elif defined(__aarch64__) || defined(_M_ARM64)\n__asm__ __volatile__(\"dmb sy\" ::: \"memory\");\n#else\n__atomic_thread_fence(__ATOMIC_SEQ_CST);\n#endif" c inline "lean_volatile_fence()"]
opaque fence : BaseIO Unit

/-- CPU spin-wait hint (`pause` on x86_64, `yield` on aarch64). -/
@[extern c_inline inline "#if defined(__x86_64__) || defined(_M_X64)\n__asm__ __volatile__(\"pause\" ::: \"memory\");\n#elif defined(__aarch64__) || defined(_M_ARM64)\n__asm__ __volatile__(\"yield\" ::: \"memory\");\n#else\n__asm__ __volatile__(\"\" ::: \"memory\");\n#endif" c inline "lean_volatile_cpu_pause()"]
opaque cpuPause : BaseIO Unit

end Volatile
