/* Freestanding minimal math.h stub for integer-only x86-64 ELF cross-compilation of Lean C. */
#pragma once
#define isnan(x) __builtin_isnan(x)
#define signbit(x) __builtin_signbit(x)
