import Init.System.Volatile

-- Custom `@[extern_inline]` expression template (pure scalar).
@[extern_inline "(#1 + #2)"]
opaque inlineAdd (a b : UInt64) : UInt64

-- Custom `@[extern_inline]` statement template with `#0` result assignment.
@[extern_inline "{ uint64_t _t = #1 * #2; #0 = _t + #3; }"]
opaque inlineMulAdd (a b c : UInt64) : UInt64

-- Custom `@[extern_inline]` BaseIO Unit statement template with `#if` / inline asm.
@[extern_inline "#if defined(__x86_64__) || defined(_M_X64) || defined(__aarch64__) || defined(_M_ARM64)\n__asm__ __volatile__(\"\" ::: \"memory\");\n#endif"]
opaque inlineCompilerBarrier : BaseIO Unit

-- Scratch 64-bit aligned buffer address for runtime round-trip verification of `Volatile.*`.
@[extern_inline "{ static uint64_t _scratch_buf = 0; #0 = (uint64_t)(uintptr_t)&_scratch_buf; }"]
opaque getScratchAddr : BaseIO UInt64

@[noinline]
def testVolatileOps (addr : UInt64) : BaseIO UInt64 := do
  Volatile.store64 addr 0x0123456789ABCDEF
  Volatile.fence
  let v64 ← Volatile.load64 addr
  Volatile.store32 addr 0xDEADBEEF
  Volatile.cpuPause
  let v32 ← Volatile.load32 addr
  Volatile.store16 addr 0xCAFE
  let v16 ← Volatile.load16 addr
  Volatile.store8 addr 0x42
  let v8 ← Volatile.load8 addr
  inlineCompilerBarrier
  return inlineMulAdd (inlineAdd v8.toUInt64 v16.toUInt64) 2 (v32.toUInt64 ^^^ v64)

def main : IO Unit := do
  let addr ← getScratchAddr
  let res ← testVolatileOps addr
  IO.println res
