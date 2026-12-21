# lean-bincheck oracle corpus, part 2: hand-written x86-64 counterexamples (issue #1).
#
# Kept as assembly so that the patterns cannot be optimised away. Linked into the
# CI audit binary and into the Valgrind oracle next to corpus.c; the manifest is
# oracles/cx.secret.json. Every function below must be reported FAIL (secret-branch)
# by lean-bincheck, and Valgrind must flag every one of them.
#
# Six functions. Each takes %rdi = pointer to a 32-byte secret (four limbs) and
# returns 1 or 2 depending on whether the first limb is zero: a secret-dependent branch.
	.text
	.globl cx_base, cx_a_index, cx_b_narrow, cx_c_call, cx_d_ptr, cx_e_untracked, cx_ext
# baseline: direct load, test, branch
cx_base:
	movq	(%rdi), %rax
	testq	%rax, %rax
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
# A: load with a public index (%rsi = 0)
cx_a_index:
	movq	(%rdi,%rsi,8), %rax
	testq	%rax, %rax
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
# B: spill the secret, overwrite the low byte of the slot with a public value, reload
cx_b_narrow:
	subq	$24, %rsp
	movq	(%rdi), %rax
	movq	%rax, 8(%rsp)
	movb	$0, 8(%rsp)
	movq	8(%rsp), %rax
	movq	$0, 8(%rsp)
	addq	$24, %rsp
	testq	%rax, %rax
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
# C: branch on the return value of a call that returns the secret limb
cx_ext:
	movq	(%rdi), %rax
	ret
cx_c_call:
	subq	$8, %rsp
	callq	cx_ext
	addq	$8, %rsp
	testq	%rax, %rax
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
# D: add a public zero (%rsi) to the pointer, then load through the result
cx_d_ptr:
	movq	%rdi, %rax
	addq	%rsi, %rax
	movq	(%rax), %rax
	testq	%rax, %rax
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
# E: copy the secret through a caller-supplied public scratch pointer (%rsi), reload
cx_e_untracked:
	movq	(%rdi), %rax
	movq	%rax, (%rsi)
	movq	(%rsi), %rcx
	movq	$0, (%rsi)
	testq	%rcx, %rcx
	je	1f
	movl	$1, %eax
	ret
1:	movl	$2, %eax
	ret
	.section .note.GNU-stack,"",@progbits
