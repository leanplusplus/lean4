/-!
`CT.barrier64` is the identity to the kernel and a value barrier in C. The compiler must leave
each application where it is written: merged, two barriers on one value let `a ^^^ b` fold to `0`
and the barriers disappear; moved out of the function, a barrier on a constant is computed once.
-/

set_option trace.Compiler.result true

/--
trace: [Compiler.result] size: 3
    def twoBarriers x : UInt64 :=
      let a := CT.barrier64 x;
      let b := CT.barrier64 x;
      let _x.1 := UInt64.xor a b;
      return _x.1
[Compiler.result] size: 4
    def twoBarriers._boxed x : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let res := twoBarriers x.boxed;
      let r := box res;
      return r
-/
#guard_msgs in
@[secret] def twoBarriers (x : UInt64) : UInt64 :=
  let a := CT.barrier64 x
  let b := CT.barrier64 x
  a ^^^ b

/--
trace: [Compiler.result] size: 3
    def barrierOnConstant x : UInt64 :=
      let _x.1 := 42;
      let _x.2 := CT.barrier64 _x.1;
      let _x.3 := UInt64.xor x _x.2;
      return _x.3
[Compiler.result] size: 4
    def barrierOnConstant._boxed x : obj :=
      let x.boxed := unbox x;
      dec[ref] x;
      let res := barrierOnConstant x.boxed;
      let r := box res;
      return r
-/
#guard_msgs in
@[secret] def barrierOnConstant (x : UInt64) : UInt64 :=
  x ^^^ CT.barrier64 42
