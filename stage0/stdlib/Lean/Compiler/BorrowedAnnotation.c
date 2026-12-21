// Lean compiler output
// Module: Lean.Compiler.BorrowedAnnotation
// Imports: public import Lean.Expr public import Lean.Util.ReplaceExpr public import Lean.Util.FindExpr public import Lean.EnvExtension
#include <lean/lean.h>
#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-parameter"
#pragma clang diagnostic ignored "-Wunused-label"
#elif defined(__GNUC__) && !defined(__CLANG__)
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wunused-label"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#endif
#ifdef __cplusplus
extern "C" {
#endif
lean_object* l_Lean_Name_mkStr1(lean_object*);
lean_object* l_Lean_mkAnnotation(lean_object*, lean_object*);
lean_object* l_Lean_annotation_x3f(lean_object*, lean_object*);
lean_object* lean_find_expr(lean_object*, lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l_Lean_Expr_mdataExpr_x21(lean_object*);
lean_object* lean_replace_expr(lean_object*, lean_object*);
lean_object* lean_array_push(lean_object*, lean_object*);
lean_object* l_List_reverse___redArg(lean_object*);
lean_object* lean_array_mk(lean_object*);
lean_object* lean_array_get_size(lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
size_t lean_usize_of_nat(lean_object*);
size_t lean_usize_add(size_t, size_t);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
uint8_t l_Lean_Expr_hasExprMVar(lean_object*);
lean_object* l_Lean_Expr_getAppFn(lean_object*);
uint8_t l_Lean_Expr_isMVar(lean_object*);
size_t lean_ptr_addr(lean_object*);
lean_object* l_Lean_Expr_forallE___override(lean_object*, lean_object*, lean_object*, uint8_t);
uint8_t l_Lean_instBEqBinderInfo_beq(uint8_t, uint8_t);
lean_object* l_Lean_Expr_lam___override(lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Expr_app___override(lean_object*, lean_object*);
lean_object* l_Lean_Expr_mdata___override(lean_object*, lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l_Lean_Name_mkStr2(lean_object*, lean_object*);
lean_object* l_Lean_mkMapDeclarationExtension___redArg(lean_object*, lean_object*, uint8_t, lean_object*);
lean_object* l_Lean_ConstantInfo_name(lean_object*);
lean_object* l_Lean_MapDeclarationExtension_find_x3f___redArg(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_ConstantInfo_type(lean_object*);
static const lean_string_object l_Lean_markBorrowed___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "borrowed"};
static const lean_object* l_Lean_markBorrowed___closed__0 = (const lean_object*)&l_Lean_markBorrowed___closed__0_value;
static const lean_ctor_object l_Lean_markBorrowed___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_markBorrowed___closed__0_value),LEAN_SCALAR_PTR_LITERAL(225, 236, 131, 74, 166, 247, 60, 76)}};
static const lean_object* l_Lean_markBorrowed___closed__1 = (const lean_object*)&l_Lean_markBorrowed___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_markBorrowed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_isMarkedBorrowed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_isMarkedBorrowed___boxed(lean_object*);
static const lean_string_object l_Lean_markUnique___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "unique"};
static const lean_object* l_Lean_markUnique___closed__0 = (const lean_object*)&l_Lean_markUnique___closed__0_value;
static const lean_ctor_object l_Lean_markUnique___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_markUnique___closed__0_value),LEAN_SCALAR_PTR_LITERAL(9, 122, 7, 109, 163, 97, 25, 219)}};
static const lean_object* l_Lean_markUnique___closed__1 = (const lean_object*)&l_Lean_markUnique___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_markUnique(lean_object*);
LEAN_EXPORT uint8_t l_Lean_isMarkedUnique(lean_object*);
LEAN_EXPORT lean_object* l_Lean_isMarkedUnique___boxed(lean_object*);
static const lean_string_object l_Lean_markUniqueIf___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "uniqueIf"};
static const lean_object* l_Lean_markUniqueIf___closed__0 = (const lean_object*)&l_Lean_markUniqueIf___closed__0_value;
static const lean_ctor_object l_Lean_markUniqueIf___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_markUniqueIf___closed__0_value),LEAN_SCALAR_PTR_LITERAL(87, 70, 90, 120, 31, 156, 70, 181)}};
static const lean_object* l_Lean_markUniqueIf___closed__1 = (const lean_object*)&l_Lean_markUniqueIf___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_markUniqueIf(lean_object*);
LEAN_EXPORT uint8_t l_Lean_isMarkedUniqueIf(lean_object*);
LEAN_EXPORT lean_object* l_Lean_isMarkedUniqueIf___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___lam__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___lam__0___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_dropInferredUniqueMarks(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_dropInferredUniqueMarks___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarksAtHoles(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarksAtHoles___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Expr_hasUniqueMarks___lam__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_hasUniqueMarks___lam__0___boxed(lean_object*);
static const lean_closure_object l_Lean_Expr_hasUniqueMarks___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Expr_hasUniqueMarks___lam__0___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Expr_hasUniqueMarks___closed__0 = (const lean_object*)&l_Lean_Expr_hasUniqueMarks___closed__0_value;
LEAN_EXPORT uint8_t l_Lean_Expr_hasUniqueMarks(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_hasUniqueMarks___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0___boxed(lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2____boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__1_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Lean"};
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__1_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__1_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__2_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 13, .m_capacity = 13, .m_length = 12, .m_data = "uniqueSigExt"};
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__2_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__2_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__1_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__2_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(239, 26, 24, 71, 152, 139, 63, 176)}};
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__4_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*0 + 8, .m_other = 0, .m_tag = 3}, .m_objs = {LEAN_SCALAR_PTR_LITERAL(0, 0, 0, 0, 0, 0, 0, 0)}};
static const lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__4_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__4_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_uniqueSigExt;
LEAN_EXPORT lean_object* l_Lean_markedType(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_markedType___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0 = (const lean_object*)&l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0_value;
LEAN_EXPORT lean_object* l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_mapTR_loop___at___00Lean_Declaration_takeUniqueMarks_spec__2(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1(lean_object*);
LEAN_EXPORT lean_object* l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1___boxed(lean_object*);
LEAN_EXPORT lean_object* l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__4(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Declaration_takeUniqueMarks(lean_object*);
LEAN_EXPORT lean_object* l_Lean_markBorrowed(lean_object* v_e_4_){
_start:
{
lean_object* v___x_5_; lean_object* v___x_6_; 
v___x_5_ = ((lean_object*)(l_Lean_markBorrowed___closed__1));
v___x_6_ = l_Lean_mkAnnotation(v___x_5_, v_e_4_);
return v___x_6_;
}
}
LEAN_EXPORT uint8_t l_Lean_isMarkedBorrowed(lean_object* v_e_7_){
_start:
{
lean_object* v___x_8_; lean_object* v___x_9_; 
v___x_8_ = ((lean_object*)(l_Lean_markBorrowed___closed__1));
v___x_9_ = l_Lean_annotation_x3f(v___x_8_, v_e_7_);
if (lean_obj_tag(v___x_9_) == 0)
{
uint8_t v___x_10_; 
v___x_10_ = 0;
return v___x_10_;
}
else
{
uint8_t v___x_11_; 
lean_dec_ref_known(v___x_9_, 1);
v___x_11_ = 1;
return v___x_11_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_isMarkedBorrowed___boxed(lean_object* v_e_12_){
_start:
{
uint8_t v_res_13_; lean_object* v_r_14_; 
v_res_13_ = l_Lean_isMarkedBorrowed(v_e_12_);
lean_dec_ref(v_e_12_);
v_r_14_ = lean_box(v_res_13_);
return v_r_14_;
}
}
LEAN_EXPORT lean_object* l_Lean_markUnique(lean_object* v_e_18_){
_start:
{
lean_object* v___x_19_; lean_object* v___x_20_; 
v___x_19_ = ((lean_object*)(l_Lean_markUnique___closed__1));
v___x_20_ = l_Lean_mkAnnotation(v___x_19_, v_e_18_);
return v___x_20_;
}
}
LEAN_EXPORT uint8_t l_Lean_isMarkedUnique(lean_object* v_e_21_){
_start:
{
lean_object* v___x_22_; lean_object* v___x_23_; 
v___x_22_ = ((lean_object*)(l_Lean_markUnique___closed__1));
v___x_23_ = l_Lean_annotation_x3f(v___x_22_, v_e_21_);
if (lean_obj_tag(v___x_23_) == 0)
{
uint8_t v___x_24_; 
v___x_24_ = 0;
return v___x_24_;
}
else
{
uint8_t v___x_25_; 
lean_dec_ref_known(v___x_23_, 1);
v___x_25_ = 1;
return v___x_25_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_isMarkedUnique___boxed(lean_object* v_e_26_){
_start:
{
uint8_t v_res_27_; lean_object* v_r_28_; 
v_res_27_ = l_Lean_isMarkedUnique(v_e_26_);
lean_dec_ref(v_e_26_);
v_r_28_ = lean_box(v_res_27_);
return v_r_28_;
}
}
LEAN_EXPORT lean_object* l_Lean_markUniqueIf(lean_object* v_e_32_){
_start:
{
lean_object* v___x_33_; lean_object* v___x_34_; 
v___x_33_ = ((lean_object*)(l_Lean_markUniqueIf___closed__1));
v___x_34_ = l_Lean_mkAnnotation(v___x_33_, v_e_32_);
return v___x_34_;
}
}
LEAN_EXPORT uint8_t l_Lean_isMarkedUniqueIf(lean_object* v_e_35_){
_start:
{
lean_object* v___x_36_; lean_object* v___x_37_; 
v___x_36_ = ((lean_object*)(l_Lean_markUniqueIf___closed__1));
v___x_37_ = l_Lean_annotation_x3f(v___x_36_, v_e_35_);
if (lean_obj_tag(v___x_37_) == 0)
{
uint8_t v___x_38_; 
v___x_38_ = 0;
return v___x_38_;
}
else
{
uint8_t v___x_39_; 
lean_dec_ref_known(v___x_37_, 1);
v___x_39_ = 1;
return v___x_39_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_isMarkedUniqueIf___boxed(lean_object* v_e_40_){
_start:
{
uint8_t v_res_41_; lean_object* v_r_42_; 
v_res_41_ = l_Lean_isMarkedUniqueIf(v_e_40_);
lean_dec_ref(v_e_40_);
v_r_42_ = lean_box(v_res_41_);
return v_r_42_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___lam__0(lean_object* v_e_43_){
_start:
{
uint8_t v___x_48_; 
v___x_48_ = l_Lean_isMarkedUnique(v_e_43_);
if (v___x_48_ == 0)
{
uint8_t v___x_49_; 
v___x_49_ = l_Lean_isMarkedUniqueIf(v_e_43_);
if (v___x_49_ == 0)
{
lean_object* v___x_50_; 
v___x_50_ = lean_box(0);
return v___x_50_;
}
else
{
goto v___jp_44_;
}
}
else
{
goto v___jp_44_;
}
v___jp_44_:
{
lean_object* v___x_45_; lean_object* v___x_46_; lean_object* v___x_47_; 
v___x_45_ = l_Lean_Expr_mdataExpr_x21(v_e_43_);
v___x_46_ = l_Lean_Expr_eraseUniqueMarks(v___x_45_);
lean_dec_ref(v___x_45_);
v___x_47_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_47_, 0, v___x_46_);
return v___x_47_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___lam__0___boxed(lean_object* v_e_51_){
_start:
{
lean_object* v_res_52_; 
v_res_52_ = l_Lean_Expr_eraseUniqueMarks___lam__0(v_e_51_);
lean_dec_ref(v_e_51_);
return v_res_52_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks(lean_object* v_e_53_){
_start:
{
lean_object* v___f_54_; lean_object* v___x_55_; 
v___f_54_ = lean_alloc_closure((void*)(l_Lean_Expr_eraseUniqueMarks___lam__0___boxed), 1, 0);
v___x_55_ = lean_replace_expr(v___f_54_, v_e_53_);
lean_dec_ref(v___f_54_);
return v___x_55_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarks___boxed(lean_object* v_e_56_){
_start:
{
lean_object* v_res_57_; 
v_res_57_ = l_Lean_Expr_eraseUniqueMarks(v_e_56_);
lean_dec_ref(v_e_56_);
return v_res_57_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_dropInferredUniqueMarks(lean_object* v_e_58_){
_start:
{
uint8_t v___x_59_; 
v___x_59_ = l_Lean_isMarkedUnique(v_e_58_);
if (v___x_59_ == 0)
{
uint8_t v___x_60_; 
v___x_60_ = l_Lean_isMarkedUniqueIf(v_e_58_);
if (v___x_60_ == 0)
{
lean_inc_ref(v_e_58_);
return v_e_58_;
}
else
{
lean_object* v___x_61_; 
v___x_61_ = l_Lean_Expr_eraseUniqueMarks(v_e_58_);
return v___x_61_;
}
}
else
{
lean_object* v___x_62_; 
v___x_62_ = l_Lean_Expr_eraseUniqueMarks(v_e_58_);
return v___x_62_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_dropInferredUniqueMarks___boxed(lean_object* v_e_63_){
_start:
{
lean_object* v_res_64_; 
v_res_64_ = l_Lean_Expr_dropInferredUniqueMarks(v_e_63_);
lean_dec_ref(v_e_63_);
return v_res_64_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarksAtHoles(lean_object* v_before_65_, lean_object* v_after_66_){
_start:
{
uint8_t v___x_67_; 
v___x_67_ = l_Lean_Expr_hasExprMVar(v_before_65_);
if (v___x_67_ == 0)
{
return v_after_66_;
}
else
{
lean_object* v___x_68_; uint8_t v___x_69_; 
v___x_68_ = l_Lean_Expr_getAppFn(v_before_65_);
v___x_69_ = l_Lean_Expr_isMVar(v___x_68_);
lean_dec_ref(v___x_68_);
if (v___x_69_ == 0)
{
switch(lean_obj_tag(v_before_65_))
{
case 7:
{
if (lean_obj_tag(v_after_66_) == 7)
{
lean_object* v_binderType_70_; lean_object* v_body_71_; lean_object* v_binderName_72_; lean_object* v_binderType_73_; lean_object* v_body_74_; uint8_t v_binderInfo_75_; lean_object* v___x_76_; lean_object* v___x_77_; size_t v___x_78_; size_t v___x_79_; uint8_t v___x_80_; 
v_binderType_70_ = lean_ctor_get(v_before_65_, 1);
v_body_71_ = lean_ctor_get(v_before_65_, 2);
v_binderName_72_ = lean_ctor_get(v_after_66_, 0);
v_binderType_73_ = lean_ctor_get(v_after_66_, 1);
v_body_74_ = lean_ctor_get(v_after_66_, 2);
v_binderInfo_75_ = lean_ctor_get_uint8(v_after_66_, sizeof(void*)*3 + 8);
lean_inc_ref(v_binderType_73_);
v___x_76_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_binderType_70_, v_binderType_73_);
lean_inc_ref(v_body_74_);
v___x_77_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_body_71_, v_body_74_);
v___x_78_ = lean_ptr_addr(v_binderType_73_);
v___x_79_ = lean_ptr_addr(v___x_76_);
v___x_80_ = lean_usize_dec_eq(v___x_78_, v___x_79_);
if (v___x_80_ == 0)
{
lean_object* v___x_81_; 
lean_inc(v_binderName_72_);
lean_dec_ref_known(v_after_66_, 3);
v___x_81_ = l_Lean_Expr_forallE___override(v_binderName_72_, v___x_76_, v___x_77_, v_binderInfo_75_);
return v___x_81_;
}
else
{
size_t v___x_82_; size_t v___x_83_; uint8_t v___x_84_; 
v___x_82_ = lean_ptr_addr(v_body_74_);
v___x_83_ = lean_ptr_addr(v___x_77_);
v___x_84_ = lean_usize_dec_eq(v___x_82_, v___x_83_);
if (v___x_84_ == 0)
{
lean_object* v___x_85_; 
lean_inc(v_binderName_72_);
lean_dec_ref_known(v_after_66_, 3);
v___x_85_ = l_Lean_Expr_forallE___override(v_binderName_72_, v___x_76_, v___x_77_, v_binderInfo_75_);
return v___x_85_;
}
else
{
uint8_t v___x_86_; 
v___x_86_ = l_Lean_instBEqBinderInfo_beq(v_binderInfo_75_, v_binderInfo_75_);
if (v___x_86_ == 0)
{
lean_object* v___x_87_; 
lean_inc(v_binderName_72_);
lean_dec_ref_known(v_after_66_, 3);
v___x_87_ = l_Lean_Expr_forallE___override(v_binderName_72_, v___x_76_, v___x_77_, v_binderInfo_75_);
return v___x_87_;
}
else
{
lean_dec_ref(v___x_77_);
lean_dec_ref(v___x_76_);
return v_after_66_;
}
}
}
}
else
{
return v_after_66_;
}
}
case 6:
{
if (lean_obj_tag(v_after_66_) == 6)
{
lean_object* v_binderType_88_; lean_object* v_body_89_; lean_object* v_binderName_90_; lean_object* v_binderType_91_; lean_object* v_body_92_; uint8_t v_binderInfo_93_; lean_object* v___x_94_; lean_object* v___x_95_; size_t v___x_96_; size_t v___x_97_; uint8_t v___x_98_; 
v_binderType_88_ = lean_ctor_get(v_before_65_, 1);
v_body_89_ = lean_ctor_get(v_before_65_, 2);
v_binderName_90_ = lean_ctor_get(v_after_66_, 0);
v_binderType_91_ = lean_ctor_get(v_after_66_, 1);
v_body_92_ = lean_ctor_get(v_after_66_, 2);
v_binderInfo_93_ = lean_ctor_get_uint8(v_after_66_, sizeof(void*)*3 + 8);
lean_inc_ref(v_binderType_91_);
v___x_94_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_binderType_88_, v_binderType_91_);
lean_inc_ref(v_body_92_);
v___x_95_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_body_89_, v_body_92_);
v___x_96_ = lean_ptr_addr(v_binderType_91_);
v___x_97_ = lean_ptr_addr(v___x_94_);
v___x_98_ = lean_usize_dec_eq(v___x_96_, v___x_97_);
if (v___x_98_ == 0)
{
lean_object* v___x_99_; 
lean_inc(v_binderName_90_);
lean_dec_ref_known(v_after_66_, 3);
v___x_99_ = l_Lean_Expr_lam___override(v_binderName_90_, v___x_94_, v___x_95_, v_binderInfo_93_);
return v___x_99_;
}
else
{
size_t v___x_100_; size_t v___x_101_; uint8_t v___x_102_; 
v___x_100_ = lean_ptr_addr(v_body_92_);
v___x_101_ = lean_ptr_addr(v___x_95_);
v___x_102_ = lean_usize_dec_eq(v___x_100_, v___x_101_);
if (v___x_102_ == 0)
{
lean_object* v___x_103_; 
lean_inc(v_binderName_90_);
lean_dec_ref_known(v_after_66_, 3);
v___x_103_ = l_Lean_Expr_lam___override(v_binderName_90_, v___x_94_, v___x_95_, v_binderInfo_93_);
return v___x_103_;
}
else
{
uint8_t v___x_104_; 
v___x_104_ = l_Lean_instBEqBinderInfo_beq(v_binderInfo_93_, v_binderInfo_93_);
if (v___x_104_ == 0)
{
lean_object* v___x_105_; 
lean_inc(v_binderName_90_);
lean_dec_ref_known(v_after_66_, 3);
v___x_105_ = l_Lean_Expr_lam___override(v_binderName_90_, v___x_94_, v___x_95_, v_binderInfo_93_);
return v___x_105_;
}
else
{
lean_dec_ref(v___x_95_);
lean_dec_ref(v___x_94_);
return v_after_66_;
}
}
}
}
else
{
return v_after_66_;
}
}
case 5:
{
if (lean_obj_tag(v_after_66_) == 5)
{
lean_object* v_fn_106_; lean_object* v_arg_107_; lean_object* v_fn_108_; lean_object* v_arg_109_; lean_object* v___x_110_; lean_object* v___x_111_; size_t v___x_112_; size_t v___x_113_; uint8_t v___x_114_; 
v_fn_106_ = lean_ctor_get(v_before_65_, 0);
v_arg_107_ = lean_ctor_get(v_before_65_, 1);
v_fn_108_ = lean_ctor_get(v_after_66_, 0);
v_arg_109_ = lean_ctor_get(v_after_66_, 1);
lean_inc_ref(v_fn_108_);
v___x_110_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_fn_106_, v_fn_108_);
lean_inc_ref(v_arg_109_);
v___x_111_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_arg_107_, v_arg_109_);
v___x_112_ = lean_ptr_addr(v_fn_108_);
v___x_113_ = lean_ptr_addr(v___x_110_);
v___x_114_ = lean_usize_dec_eq(v___x_112_, v___x_113_);
if (v___x_114_ == 0)
{
lean_object* v___x_115_; 
lean_dec_ref_known(v_after_66_, 2);
v___x_115_ = l_Lean_Expr_app___override(v___x_110_, v___x_111_);
return v___x_115_;
}
else
{
size_t v___x_116_; size_t v___x_117_; uint8_t v___x_118_; 
v___x_116_ = lean_ptr_addr(v_arg_109_);
v___x_117_ = lean_ptr_addr(v___x_111_);
v___x_118_ = lean_usize_dec_eq(v___x_116_, v___x_117_);
if (v___x_118_ == 0)
{
lean_object* v___x_119_; 
lean_dec_ref_known(v_after_66_, 2);
v___x_119_ = l_Lean_Expr_app___override(v___x_110_, v___x_111_);
return v___x_119_;
}
else
{
lean_dec_ref(v___x_111_);
lean_dec_ref(v___x_110_);
return v_after_66_;
}
}
}
else
{
return v_after_66_;
}
}
case 10:
{
if (lean_obj_tag(v_after_66_) == 10)
{
lean_object* v_expr_120_; lean_object* v_data_121_; lean_object* v_expr_122_; lean_object* v___x_123_; size_t v___x_124_; size_t v___x_125_; uint8_t v___x_126_; 
v_expr_120_ = lean_ctor_get(v_before_65_, 1);
v_data_121_ = lean_ctor_get(v_after_66_, 0);
v_expr_122_ = lean_ctor_get(v_after_66_, 1);
lean_inc_ref(v_expr_122_);
v___x_123_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_expr_120_, v_expr_122_);
v___x_124_ = lean_ptr_addr(v_expr_122_);
v___x_125_ = lean_ptr_addr(v___x_123_);
v___x_126_ = lean_usize_dec_eq(v___x_124_, v___x_125_);
if (v___x_126_ == 0)
{
lean_object* v___x_127_; 
lean_inc(v_data_121_);
lean_dec_ref_known(v_after_66_, 2);
v___x_127_ = l_Lean_Expr_mdata___override(v_data_121_, v___x_123_);
return v___x_127_;
}
else
{
lean_dec_ref(v___x_123_);
return v_after_66_;
}
}
else
{
return v_after_66_;
}
}
default: 
{
return v_after_66_;
}
}
}
else
{
lean_object* v___x_128_; 
v___x_128_ = l_Lean_Expr_eraseUniqueMarks(v_after_66_);
lean_dec_ref(v_after_66_);
return v___x_128_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_eraseUniqueMarksAtHoles___boxed(lean_object* v_before_129_, lean_object* v_after_130_){
_start:
{
lean_object* v_res_131_; 
v_res_131_ = l_Lean_Expr_eraseUniqueMarksAtHoles(v_before_129_, v_after_130_);
lean_dec_ref(v_before_129_);
return v_res_131_;
}
}
LEAN_EXPORT uint8_t l_Lean_Expr_hasUniqueMarks___lam__0(lean_object* v_e_132_){
_start:
{
uint8_t v___x_133_; 
v___x_133_ = l_Lean_isMarkedUnique(v_e_132_);
if (v___x_133_ == 0)
{
uint8_t v___x_134_; 
v___x_134_ = l_Lean_isMarkedUniqueIf(v_e_132_);
return v___x_134_;
}
else
{
return v___x_133_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_hasUniqueMarks___lam__0___boxed(lean_object* v_e_135_){
_start:
{
uint8_t v_res_136_; lean_object* v_r_137_; 
v_res_136_ = l_Lean_Expr_hasUniqueMarks___lam__0(v_e_135_);
lean_dec_ref(v_e_135_);
v_r_137_ = lean_box(v_res_136_);
return v_r_137_;
}
}
LEAN_EXPORT uint8_t l_Lean_Expr_hasUniqueMarks(lean_object* v_e_139_){
_start:
{
lean_object* v___f_140_; lean_object* v___x_141_; 
v___f_140_ = ((lean_object*)(l_Lean_Expr_hasUniqueMarks___closed__0));
v___x_141_ = lean_find_expr(v___f_140_, v_e_139_);
if (lean_obj_tag(v___x_141_) == 0)
{
uint8_t v___x_142_; 
v___x_142_ = 0;
return v___x_142_;
}
else
{
uint8_t v___x_143_; 
lean_dec_ref_known(v___x_141_, 1);
v___x_143_ = 1;
return v___x_143_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_hasUniqueMarks___boxed(lean_object* v_e_144_){
_start:
{
uint8_t v_res_145_; lean_object* v_r_146_; 
v_res_145_ = l_Lean_Expr_hasUniqueMarks(v_e_144_);
lean_dec_ref(v_e_144_);
v_r_146_ = lean_box(v_res_145_);
return v_r_146_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(lean_object* v_init_147_, lean_object* v_x_148_){
_start:
{
if (lean_obj_tag(v_x_148_) == 0)
{
lean_object* v_k_149_; lean_object* v_v_150_; lean_object* v_l_151_; lean_object* v_r_152_; lean_object* v___x_153_; lean_object* v___x_154_; lean_object* v___x_155_; 
v_k_149_ = lean_ctor_get(v_x_148_, 1);
v_v_150_ = lean_ctor_get(v_x_148_, 2);
v_l_151_ = lean_ctor_get(v_x_148_, 3);
v_r_152_ = lean_ctor_get(v_x_148_, 4);
v___x_153_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(v_init_147_, v_l_151_);
lean_inc(v_v_150_);
lean_inc(v_k_149_);
v___x_154_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_154_, 0, v_k_149_);
lean_ctor_set(v___x_154_, 1, v_v_150_);
v___x_155_ = lean_array_push(v___x_153_, v___x_154_);
v_init_147_ = v___x_155_;
v_x_148_ = v_r_152_;
goto _start;
}
else
{
return v_init_147_;
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0___boxed(lean_object* v_init_157_, lean_object* v_x_158_){
_start:
{
lean_object* v_res_159_; 
v_res_159_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(v_init_157_, v_x_158_);
lean_dec(v_x_158_);
return v_res_159_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_(lean_object* v_x_162_, lean_object* v_s_163_){
_start:
{
lean_object* v___x_164_; lean_object* v_ents_165_; lean_object* v___x_166_; 
v___x_164_ = ((lean_object*)(l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_));
v_ents_165_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(v___x_164_, v_s_163_);
lean_inc_ref_n(v_ents_165_, 2);
v___x_166_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_166_, 0, v_ents_165_);
lean_ctor_set(v___x_166_, 1, v_ents_165_);
lean_ctor_set(v___x_166_, 2, v_ents_165_);
return v___x_166_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2____boxed(lean_object* v_x_167_, lean_object* v_s_168_){
_start:
{
lean_object* v_res_169_; 
v_res_169_ = l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___lam__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_(v_x_167_, v_s_168_);
lean_dec(v_s_168_);
lean_dec_ref(v_x_167_);
return v_res_169_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_(){
_start:
{
lean_object* v___f_179_; lean_object* v___x_180_; lean_object* v___x_181_; uint8_t v___x_182_; lean_object* v___x_183_; 
v___f_179_ = ((lean_object*)(l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__0_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_));
v___x_180_ = ((lean_object*)(l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__3_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_));
v___x_181_ = ((lean_object*)(l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn___closed__4_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_));
v___x_182_ = 0;
v___x_183_ = l_Lean_mkMapDeclarationExtension___redArg(v___x_180_, v___x_181_, v___x_182_, v___f_179_);
return v___x_183_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2____boxed(lean_object* v_a_184_){
_start:
{
lean_object* v_res_185_; 
v_res_185_ = l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_();
return v_res_185_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0(lean_object* v_init_186_, lean_object* v_t_187_){
_start:
{
lean_object* v___x_188_; 
v___x_188_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0_spec__0(v_init_186_, v_t_187_);
return v___x_188_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0___boxed(lean_object* v_init_189_, lean_object* v_t_190_){
_start:
{
lean_object* v_res_191_; 
v_res_191_ = l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2__spec__0(v_init_189_, v_t_190_);
lean_dec(v_t_190_);
return v_res_191_;
}
}
LEAN_EXPORT lean_object* l_Lean_markedType(lean_object* v_env_192_, lean_object* v_info_193_){
_start:
{
lean_object* v___x_194_; lean_object* v_toEnvExtension_195_; lean_object* v_asyncMode_196_; lean_object* v___x_197_; uint8_t v___x_198_; lean_object* v___x_199_; 
v___x_194_ = l_Lean_uniqueSigExt;
v_toEnvExtension_195_ = lean_ctor_get(v___x_194_, 0);
v_asyncMode_196_ = lean_ctor_get(v_toEnvExtension_195_, 2);
v___x_197_ = l_Lean_ConstantInfo_name(v_info_193_);
v___x_198_ = 0;
v___x_199_ = l_Lean_MapDeclarationExtension_find_x3f___redArg(v___x_194_, v_env_192_, v___x_197_, v_asyncMode_196_, v___x_198_);
if (lean_obj_tag(v___x_199_) == 0)
{
lean_object* v___x_200_; 
v___x_200_ = l_Lean_ConstantInfo_type(v_info_193_);
return v___x_200_;
}
else
{
lean_object* v_val_201_; 
v_val_201_ = lean_ctor_get(v___x_199_, 0);
lean_inc(v_val_201_);
lean_dec_ref_known(v___x_199_, 1);
return v_val_201_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_markedType___boxed(lean_object* v_env_202_, lean_object* v_info_203_){
_start:
{
lean_object* v_res_204_; 
v_res_204_ = l_Lean_markedType(v_env_202_, v_info_203_);
lean_dec_ref(v_info_203_);
return v_res_204_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3(lean_object* v_as_205_, size_t v_i_206_, size_t v_stop_207_, lean_object* v_b_208_){
_start:
{
lean_object* v___y_210_; uint8_t v___x_214_; 
v___x_214_ = lean_usize_dec_eq(v_i_206_, v_stop_207_);
if (v___x_214_ == 0)
{
lean_object* v___x_215_; lean_object* v_toConstantVal_216_; lean_object* v_name_217_; lean_object* v_type_218_; uint8_t v___x_219_; 
v___x_215_ = lean_array_uget_borrowed(v_as_205_, v_i_206_);
v_toConstantVal_216_ = lean_ctor_get(v___x_215_, 0);
v_name_217_ = lean_ctor_get(v_toConstantVal_216_, 0);
v_type_218_ = lean_ctor_get(v_toConstantVal_216_, 2);
v___x_219_ = l_Lean_Expr_hasUniqueMarks(v_type_218_);
if (v___x_219_ == 0)
{
v___y_210_ = v_b_208_;
goto v___jp_209_;
}
else
{
lean_object* v___x_220_; lean_object* v___x_221_; 
lean_inc_ref(v_type_218_);
lean_inc(v_name_217_);
v___x_220_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_220_, 0, v_name_217_);
lean_ctor_set(v___x_220_, 1, v_type_218_);
v___x_221_ = lean_array_push(v_b_208_, v___x_220_);
v___y_210_ = v___x_221_;
goto v___jp_209_;
}
}
else
{
return v_b_208_;
}
v___jp_209_:
{
size_t v___x_211_; size_t v___x_212_; 
v___x_211_ = ((size_t)1ULL);
v___x_212_ = lean_usize_add(v_i_206_, v___x_211_);
v_i_206_ = v___x_212_;
v_b_208_ = v___y_210_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3___boxed(lean_object* v_as_222_, lean_object* v_i_223_, lean_object* v_stop_224_, lean_object* v_b_225_){
_start:
{
size_t v_i_boxed_226_; size_t v_stop_boxed_227_; lean_object* v_res_228_; 
v_i_boxed_226_ = lean_unbox_usize(v_i_223_);
lean_dec(v_i_223_);
v_stop_boxed_227_ = lean_unbox_usize(v_stop_224_);
lean_dec(v_stop_224_);
v_res_228_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3(v_as_222_, v_i_boxed_226_, v_stop_boxed_227_, v_b_225_);
lean_dec_ref(v_as_222_);
return v_res_228_;
}
}
LEAN_EXPORT lean_object* l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3(lean_object* v_as_231_, lean_object* v_start_232_, lean_object* v_stop_233_){
_start:
{
lean_object* v___x_234_; uint8_t v___x_235_; 
v___x_234_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_235_ = lean_nat_dec_lt(v_start_232_, v_stop_233_);
if (v___x_235_ == 0)
{
return v___x_234_;
}
else
{
lean_object* v___x_236_; uint8_t v___x_237_; 
v___x_236_ = lean_array_get_size(v_as_231_);
v___x_237_ = lean_nat_dec_le(v_stop_233_, v___x_236_);
if (v___x_237_ == 0)
{
uint8_t v___x_238_; 
v___x_238_ = lean_nat_dec_lt(v_start_232_, v___x_236_);
if (v___x_238_ == 0)
{
return v___x_234_;
}
else
{
size_t v___x_239_; size_t v___x_240_; lean_object* v___x_241_; 
v___x_239_ = lean_usize_of_nat(v_start_232_);
v___x_240_ = lean_usize_of_nat(v___x_236_);
v___x_241_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3(v_as_231_, v___x_239_, v___x_240_, v___x_234_);
return v___x_241_;
}
}
else
{
size_t v___x_242_; size_t v___x_243_; lean_object* v___x_244_; 
v___x_242_ = lean_usize_of_nat(v_start_232_);
v___x_243_ = lean_usize_of_nat(v_stop_233_);
v___x_244_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3_spec__3(v_as_231_, v___x_242_, v___x_243_, v___x_234_);
return v___x_244_;
}
}
}
}
LEAN_EXPORT lean_object* l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___boxed(lean_object* v_as_245_, lean_object* v_start_246_, lean_object* v_stop_247_){
_start:
{
lean_object* v_res_248_; 
v_res_248_ = l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3(v_as_245_, v_start_246_, v_stop_247_);
lean_dec(v_stop_247_);
lean_dec(v_start_246_);
lean_dec_ref(v_as_245_);
return v_res_248_;
}
}
LEAN_EXPORT lean_object* l_List_mapTR_loop___at___00Lean_Declaration_takeUniqueMarks_spec__2(lean_object* v_a_249_, lean_object* v_a_250_){
_start:
{
if (lean_obj_tag(v_a_249_) == 0)
{
lean_object* v___x_251_; 
v___x_251_ = l_List_reverse___redArg(v_a_250_);
return v___x_251_;
}
else
{
lean_object* v_head_252_; lean_object* v_toConstantVal_253_; lean_object* v_tail_254_; lean_object* v___x_256_; uint8_t v_isShared_257_; uint8_t v_isSharedCheck_286_; 
v_head_252_ = lean_ctor_get(v_a_249_, 0);
lean_inc(v_head_252_);
v_toConstantVal_253_ = lean_ctor_get(v_head_252_, 0);
lean_inc_ref(v_toConstantVal_253_);
v_tail_254_ = lean_ctor_get(v_a_249_, 1);
v_isSharedCheck_286_ = !lean_is_exclusive(v_a_249_);
if (v_isSharedCheck_286_ == 0)
{
lean_object* v_unused_287_; 
v_unused_287_ = lean_ctor_get(v_a_249_, 0);
lean_dec(v_unused_287_);
v___x_256_ = v_a_249_;
v_isShared_257_ = v_isSharedCheck_286_;
goto v_resetjp_255_;
}
else
{
lean_inc(v_tail_254_);
lean_dec(v_a_249_);
v___x_256_ = lean_box(0);
v_isShared_257_ = v_isSharedCheck_286_;
goto v_resetjp_255_;
}
v_resetjp_255_:
{
lean_object* v_value_258_; lean_object* v_hints_259_; uint8_t v_safety_260_; lean_object* v_all_261_; lean_object* v___x_263_; uint8_t v_isShared_264_; uint8_t v_isSharedCheck_284_; 
v_value_258_ = lean_ctor_get(v_head_252_, 1);
v_hints_259_ = lean_ctor_get(v_head_252_, 2);
v_safety_260_ = lean_ctor_get_uint8(v_head_252_, sizeof(void*)*4);
v_all_261_ = lean_ctor_get(v_head_252_, 3);
v_isSharedCheck_284_ = !lean_is_exclusive(v_head_252_);
if (v_isSharedCheck_284_ == 0)
{
lean_object* v_unused_285_; 
v_unused_285_ = lean_ctor_get(v_head_252_, 0);
lean_dec(v_unused_285_);
v___x_263_ = v_head_252_;
v_isShared_264_ = v_isSharedCheck_284_;
goto v_resetjp_262_;
}
else
{
lean_inc(v_all_261_);
lean_inc(v_hints_259_);
lean_inc(v_value_258_);
lean_dec(v_head_252_);
v___x_263_ = lean_box(0);
v_isShared_264_ = v_isSharedCheck_284_;
goto v_resetjp_262_;
}
v_resetjp_262_:
{
lean_object* v_name_265_; lean_object* v_levelParams_266_; lean_object* v_type_267_; lean_object* v___x_269_; uint8_t v_isShared_270_; uint8_t v_isSharedCheck_283_; 
v_name_265_ = lean_ctor_get(v_toConstantVal_253_, 0);
v_levelParams_266_ = lean_ctor_get(v_toConstantVal_253_, 1);
v_type_267_ = lean_ctor_get(v_toConstantVal_253_, 2);
v_isSharedCheck_283_ = !lean_is_exclusive(v_toConstantVal_253_);
if (v_isSharedCheck_283_ == 0)
{
v___x_269_ = v_toConstantVal_253_;
v_isShared_270_ = v_isSharedCheck_283_;
goto v_resetjp_268_;
}
else
{
lean_inc(v_type_267_);
lean_inc(v_levelParams_266_);
lean_inc(v_name_265_);
lean_dec(v_toConstantVal_253_);
v___x_269_ = lean_box(0);
v_isShared_270_ = v_isSharedCheck_283_;
goto v_resetjp_268_;
}
v_resetjp_268_:
{
lean_object* v___x_271_; lean_object* v___x_273_; 
v___x_271_ = l_Lean_Expr_eraseUniqueMarks(v_type_267_);
lean_dec_ref(v_type_267_);
if (v_isShared_270_ == 0)
{
lean_ctor_set(v___x_269_, 2, v___x_271_);
v___x_273_ = v___x_269_;
goto v_reusejp_272_;
}
else
{
lean_object* v_reuseFailAlloc_282_; 
v_reuseFailAlloc_282_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_282_, 0, v_name_265_);
lean_ctor_set(v_reuseFailAlloc_282_, 1, v_levelParams_266_);
lean_ctor_set(v_reuseFailAlloc_282_, 2, v___x_271_);
v___x_273_ = v_reuseFailAlloc_282_;
goto v_reusejp_272_;
}
v_reusejp_272_:
{
lean_object* v___x_274_; lean_object* v___x_276_; 
v___x_274_ = l_Lean_Expr_eraseUniqueMarks(v_value_258_);
lean_dec_ref(v_value_258_);
if (v_isShared_264_ == 0)
{
lean_ctor_set(v___x_263_, 1, v___x_274_);
lean_ctor_set(v___x_263_, 0, v___x_273_);
v___x_276_ = v___x_263_;
goto v_reusejp_275_;
}
else
{
lean_object* v_reuseFailAlloc_281_; 
v_reuseFailAlloc_281_ = lean_alloc_ctor(0, 4, 1);
lean_ctor_set(v_reuseFailAlloc_281_, 0, v___x_273_);
lean_ctor_set(v_reuseFailAlloc_281_, 1, v___x_274_);
lean_ctor_set(v_reuseFailAlloc_281_, 2, v_hints_259_);
lean_ctor_set(v_reuseFailAlloc_281_, 3, v_all_261_);
lean_ctor_set_uint8(v_reuseFailAlloc_281_, sizeof(void*)*4, v_safety_260_);
v___x_276_ = v_reuseFailAlloc_281_;
goto v_reusejp_275_;
}
v_reusejp_275_:
{
lean_object* v___x_278_; 
if (v_isShared_257_ == 0)
{
lean_ctor_set(v___x_256_, 1, v_a_250_);
lean_ctor_set(v___x_256_, 0, v___x_276_);
v___x_278_ = v___x_256_;
goto v_reusejp_277_;
}
else
{
lean_object* v_reuseFailAlloc_280_; 
v_reuseFailAlloc_280_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_280_, 0, v___x_276_);
lean_ctor_set(v_reuseFailAlloc_280_, 1, v_a_250_);
v___x_278_ = v_reuseFailAlloc_280_;
goto v_reusejp_277_;
}
v_reusejp_277_:
{
v_a_249_ = v_tail_254_;
v_a_250_ = v___x_278_;
goto _start;
}
}
}
}
}
}
}
}
}
LEAN_EXPORT uint8_t l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1(lean_object* v_x_288_){
_start:
{
if (lean_obj_tag(v_x_288_) == 0)
{
uint8_t v___x_289_; 
v___x_289_ = 0;
return v___x_289_;
}
else
{
lean_object* v_head_290_; lean_object* v_toConstantVal_291_; lean_object* v_tail_292_; lean_object* v_type_293_; uint8_t v___x_294_; 
v_head_290_ = lean_ctor_get(v_x_288_, 0);
v_toConstantVal_291_ = lean_ctor_get(v_head_290_, 0);
v_tail_292_ = lean_ctor_get(v_x_288_, 1);
v_type_293_ = lean_ctor_get(v_toConstantVal_291_, 2);
v___x_294_ = l_Lean_Expr_hasUniqueMarks(v_type_293_);
if (v___x_294_ == 0)
{
v_x_288_ = v_tail_292_;
goto _start;
}
else
{
return v___x_294_;
}
}
}
}
LEAN_EXPORT lean_object* l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1___boxed(lean_object* v_x_296_){
_start:
{
uint8_t v_res_297_; lean_object* v_r_298_; 
v_res_297_ = l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1(v_x_296_);
lean_dec(v_x_296_);
v_r_298_ = lean_box(v_res_297_);
return v_r_298_;
}
}
LEAN_EXPORT lean_object* l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__0(lean_object* v_x_299_, lean_object* v_x_300_){
_start:
{
if (lean_obj_tag(v_x_300_) == 0)
{
return v_x_299_;
}
else
{
lean_object* v_head_301_; lean_object* v_tail_302_; lean_object* v_name_303_; lean_object* v_type_304_; lean_object* v___x_306_; uint8_t v_isShared_307_; uint8_t v_isSharedCheck_315_; 
v_head_301_ = lean_ctor_get(v_x_300_, 0);
lean_inc(v_head_301_);
v_tail_302_ = lean_ctor_get(v_x_300_, 1);
lean_inc(v_tail_302_);
lean_dec_ref_known(v_x_300_, 2);
v_name_303_ = lean_ctor_get(v_head_301_, 0);
v_type_304_ = lean_ctor_get(v_head_301_, 1);
v_isSharedCheck_315_ = !lean_is_exclusive(v_head_301_);
if (v_isSharedCheck_315_ == 0)
{
v___x_306_ = v_head_301_;
v_isShared_307_ = v_isSharedCheck_315_;
goto v_resetjp_305_;
}
else
{
lean_inc(v_type_304_);
lean_inc(v_name_303_);
lean_dec(v_head_301_);
v___x_306_ = lean_box(0);
v_isShared_307_ = v_isSharedCheck_315_;
goto v_resetjp_305_;
}
v_resetjp_305_:
{
uint8_t v___x_308_; 
v___x_308_ = l_Lean_Expr_hasUniqueMarks(v_type_304_);
if (v___x_308_ == 0)
{
lean_del_object(v___x_306_);
lean_dec_ref(v_type_304_);
lean_dec(v_name_303_);
v_x_300_ = v_tail_302_;
goto _start;
}
else
{
lean_object* v___x_311_; 
if (v_isShared_307_ == 0)
{
v___x_311_ = v___x_306_;
goto v_reusejp_310_;
}
else
{
lean_object* v_reuseFailAlloc_314_; 
v_reuseFailAlloc_314_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_314_, 0, v_name_303_);
lean_ctor_set(v_reuseFailAlloc_314_, 1, v_type_304_);
v___x_311_ = v_reuseFailAlloc_314_;
goto v_reusejp_310_;
}
v_reusejp_310_:
{
lean_object* v___x_312_; 
v___x_312_ = lean_array_push(v_x_299_, v___x_311_);
v_x_299_ = v___x_312_;
v_x_300_ = v_tail_302_;
goto _start;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__4(lean_object* v_x_316_, lean_object* v_x_317_){
_start:
{
if (lean_obj_tag(v_x_317_) == 0)
{
return v_x_316_;
}
else
{
lean_object* v_head_318_; lean_object* v_tail_319_; lean_object* v_ctors_320_; lean_object* v___x_321_; 
v_head_318_ = lean_ctor_get(v_x_317_, 0);
lean_inc(v_head_318_);
v_tail_319_ = lean_ctor_get(v_x_317_, 1);
lean_inc(v_tail_319_);
lean_dec_ref_known(v_x_317_, 2);
v_ctors_320_ = lean_ctor_get(v_head_318_, 2);
lean_inc(v_ctors_320_);
lean_dec(v_head_318_);
v___x_321_ = l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__0(v_x_316_, v_ctors_320_);
v_x_316_ = v___x_321_;
v_x_317_ = v_tail_319_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Declaration_takeUniqueMarks(lean_object* v_decl_323_){
_start:
{
switch(lean_obj_tag(v_decl_323_))
{
case 1:
{
lean_object* v_val_324_; lean_object* v_toConstantVal_325_; lean_object* v_value_326_; lean_object* v_hints_327_; uint8_t v_safety_328_; lean_object* v_all_329_; lean_object* v___x_331_; uint8_t v_isShared_332_; uint8_t v_isSharedCheck_364_; 
v_val_324_ = lean_ctor_get(v_decl_323_, 0);
lean_inc_ref(v_val_324_);
v_toConstantVal_325_ = lean_ctor_get(v_val_324_, 0);
v_value_326_ = lean_ctor_get(v_val_324_, 1);
v_hints_327_ = lean_ctor_get(v_val_324_, 2);
v_safety_328_ = lean_ctor_get_uint8(v_val_324_, sizeof(void*)*4);
v_all_329_ = lean_ctor_get(v_val_324_, 3);
v_isSharedCheck_364_ = !lean_is_exclusive(v_val_324_);
if (v_isSharedCheck_364_ == 0)
{
v___x_331_ = v_val_324_;
v_isShared_332_ = v_isSharedCheck_364_;
goto v_resetjp_330_;
}
else
{
lean_inc(v_all_329_);
lean_inc(v_hints_327_);
lean_inc(v_value_326_);
lean_inc(v_toConstantVal_325_);
lean_dec(v_val_324_);
v___x_331_ = lean_box(0);
v_isShared_332_ = v_isSharedCheck_364_;
goto v_resetjp_330_;
}
v_resetjp_330_:
{
lean_object* v_name_333_; lean_object* v_levelParams_334_; lean_object* v_type_335_; lean_object* v___x_337_; uint8_t v_isShared_338_; uint8_t v_isSharedCheck_363_; 
v_name_333_ = lean_ctor_get(v_toConstantVal_325_, 0);
v_levelParams_334_ = lean_ctor_get(v_toConstantVal_325_, 1);
v_type_335_ = lean_ctor_get(v_toConstantVal_325_, 2);
v_isSharedCheck_363_ = !lean_is_exclusive(v_toConstantVal_325_);
if (v_isSharedCheck_363_ == 0)
{
v___x_337_ = v_toConstantVal_325_;
v_isShared_338_ = v_isSharedCheck_363_;
goto v_resetjp_336_;
}
else
{
lean_inc(v_type_335_);
lean_inc(v_levelParams_334_);
lean_inc(v_name_333_);
lean_dec(v_toConstantVal_325_);
v___x_337_ = lean_box(0);
v_isShared_338_ = v_isSharedCheck_363_;
goto v_resetjp_336_;
}
v_resetjp_336_:
{
uint8_t v___x_339_; 
v___x_339_ = l_Lean_Expr_hasUniqueMarks(v_type_335_);
if (v___x_339_ == 0)
{
lean_object* v___x_340_; lean_object* v___x_341_; 
lean_del_object(v___x_337_);
lean_dec_ref(v_type_335_);
lean_dec(v_levelParams_334_);
lean_dec(v_name_333_);
lean_del_object(v___x_331_);
lean_dec(v_all_329_);
lean_dec(v_hints_327_);
lean_dec_ref(v_value_326_);
v___x_340_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_341_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_341_, 0, v_decl_323_);
lean_ctor_set(v___x_341_, 1, v___x_340_);
return v___x_341_;
}
else
{
lean_object* v___x_343_; uint8_t v_isShared_344_; uint8_t v_isSharedCheck_361_; 
v_isSharedCheck_361_ = !lean_is_exclusive(v_decl_323_);
if (v_isSharedCheck_361_ == 0)
{
lean_object* v_unused_362_; 
v_unused_362_ = lean_ctor_get(v_decl_323_, 0);
lean_dec(v_unused_362_);
v___x_343_ = v_decl_323_;
v_isShared_344_ = v_isSharedCheck_361_;
goto v_resetjp_342_;
}
else
{
lean_dec(v_decl_323_);
v___x_343_ = lean_box(0);
v_isShared_344_ = v_isSharedCheck_361_;
goto v_resetjp_342_;
}
v_resetjp_342_:
{
lean_object* v___x_345_; lean_object* v___x_347_; 
v___x_345_ = l_Lean_Expr_eraseUniqueMarks(v_type_335_);
lean_inc(v_name_333_);
if (v_isShared_338_ == 0)
{
lean_ctor_set(v___x_337_, 2, v___x_345_);
v___x_347_ = v___x_337_;
goto v_reusejp_346_;
}
else
{
lean_object* v_reuseFailAlloc_360_; 
v_reuseFailAlloc_360_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_360_, 0, v_name_333_);
lean_ctor_set(v_reuseFailAlloc_360_, 1, v_levelParams_334_);
lean_ctor_set(v_reuseFailAlloc_360_, 2, v___x_345_);
v___x_347_ = v_reuseFailAlloc_360_;
goto v_reusejp_346_;
}
v_reusejp_346_:
{
lean_object* v___x_348_; lean_object* v___x_350_; 
v___x_348_ = l_Lean_Expr_eraseUniqueMarks(v_value_326_);
lean_dec_ref(v_value_326_);
if (v_isShared_332_ == 0)
{
lean_ctor_set(v___x_331_, 1, v___x_348_);
lean_ctor_set(v___x_331_, 0, v___x_347_);
v___x_350_ = v___x_331_;
goto v_reusejp_349_;
}
else
{
lean_object* v_reuseFailAlloc_359_; 
v_reuseFailAlloc_359_ = lean_alloc_ctor(0, 4, 1);
lean_ctor_set(v_reuseFailAlloc_359_, 0, v___x_347_);
lean_ctor_set(v_reuseFailAlloc_359_, 1, v___x_348_);
lean_ctor_set(v_reuseFailAlloc_359_, 2, v_hints_327_);
lean_ctor_set(v_reuseFailAlloc_359_, 3, v_all_329_);
lean_ctor_set_uint8(v_reuseFailAlloc_359_, sizeof(void*)*4, v_safety_328_);
v___x_350_ = v_reuseFailAlloc_359_;
goto v_reusejp_349_;
}
v_reusejp_349_:
{
lean_object* v___x_352_; 
if (v_isShared_344_ == 0)
{
lean_ctor_set(v___x_343_, 0, v___x_350_);
v___x_352_ = v___x_343_;
goto v_reusejp_351_;
}
else
{
lean_object* v_reuseFailAlloc_358_; 
v_reuseFailAlloc_358_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_358_, 0, v___x_350_);
v___x_352_ = v_reuseFailAlloc_358_;
goto v_reusejp_351_;
}
v_reusejp_351_:
{
lean_object* v___x_353_; lean_object* v___x_354_; lean_object* v___x_355_; lean_object* v___x_356_; lean_object* v___x_357_; 
v___x_353_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_353_, 0, v_name_333_);
lean_ctor_set(v___x_353_, 1, v_type_335_);
v___x_354_ = lean_unsigned_to_nat(1u);
v___x_355_ = lean_mk_empty_array_with_capacity(v___x_354_);
v___x_356_ = lean_array_push(v___x_355_, v___x_353_);
v___x_357_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_357_, 0, v___x_352_);
lean_ctor_set(v___x_357_, 1, v___x_356_);
return v___x_357_;
}
}
}
}
}
}
}
}
case 3:
{
lean_object* v_val_365_; lean_object* v_toConstantVal_366_; lean_object* v_value_367_; uint8_t v_isUnsafe_368_; lean_object* v_all_369_; lean_object* v___x_371_; uint8_t v_isShared_372_; uint8_t v_isSharedCheck_404_; 
v_val_365_ = lean_ctor_get(v_decl_323_, 0);
lean_inc_ref(v_val_365_);
v_toConstantVal_366_ = lean_ctor_get(v_val_365_, 0);
v_value_367_ = lean_ctor_get(v_val_365_, 1);
v_isUnsafe_368_ = lean_ctor_get_uint8(v_val_365_, sizeof(void*)*3);
v_all_369_ = lean_ctor_get(v_val_365_, 2);
v_isSharedCheck_404_ = !lean_is_exclusive(v_val_365_);
if (v_isSharedCheck_404_ == 0)
{
v___x_371_ = v_val_365_;
v_isShared_372_ = v_isSharedCheck_404_;
goto v_resetjp_370_;
}
else
{
lean_inc(v_all_369_);
lean_inc(v_value_367_);
lean_inc(v_toConstantVal_366_);
lean_dec(v_val_365_);
v___x_371_ = lean_box(0);
v_isShared_372_ = v_isSharedCheck_404_;
goto v_resetjp_370_;
}
v_resetjp_370_:
{
lean_object* v_name_373_; lean_object* v_levelParams_374_; lean_object* v_type_375_; lean_object* v___x_377_; uint8_t v_isShared_378_; uint8_t v_isSharedCheck_403_; 
v_name_373_ = lean_ctor_get(v_toConstantVal_366_, 0);
v_levelParams_374_ = lean_ctor_get(v_toConstantVal_366_, 1);
v_type_375_ = lean_ctor_get(v_toConstantVal_366_, 2);
v_isSharedCheck_403_ = !lean_is_exclusive(v_toConstantVal_366_);
if (v_isSharedCheck_403_ == 0)
{
v___x_377_ = v_toConstantVal_366_;
v_isShared_378_ = v_isSharedCheck_403_;
goto v_resetjp_376_;
}
else
{
lean_inc(v_type_375_);
lean_inc(v_levelParams_374_);
lean_inc(v_name_373_);
lean_dec(v_toConstantVal_366_);
v___x_377_ = lean_box(0);
v_isShared_378_ = v_isSharedCheck_403_;
goto v_resetjp_376_;
}
v_resetjp_376_:
{
uint8_t v___x_379_; 
v___x_379_ = l_Lean_Expr_hasUniqueMarks(v_type_375_);
if (v___x_379_ == 0)
{
lean_object* v___x_380_; lean_object* v___x_381_; 
lean_del_object(v___x_377_);
lean_dec_ref(v_type_375_);
lean_dec(v_levelParams_374_);
lean_dec(v_name_373_);
lean_del_object(v___x_371_);
lean_dec(v_all_369_);
lean_dec_ref(v_value_367_);
v___x_380_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_381_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_381_, 0, v_decl_323_);
lean_ctor_set(v___x_381_, 1, v___x_380_);
return v___x_381_;
}
else
{
lean_object* v___x_383_; uint8_t v_isShared_384_; uint8_t v_isSharedCheck_401_; 
v_isSharedCheck_401_ = !lean_is_exclusive(v_decl_323_);
if (v_isSharedCheck_401_ == 0)
{
lean_object* v_unused_402_; 
v_unused_402_ = lean_ctor_get(v_decl_323_, 0);
lean_dec(v_unused_402_);
v___x_383_ = v_decl_323_;
v_isShared_384_ = v_isSharedCheck_401_;
goto v_resetjp_382_;
}
else
{
lean_dec(v_decl_323_);
v___x_383_ = lean_box(0);
v_isShared_384_ = v_isSharedCheck_401_;
goto v_resetjp_382_;
}
v_resetjp_382_:
{
lean_object* v___x_385_; lean_object* v___x_387_; 
v___x_385_ = l_Lean_Expr_eraseUniqueMarks(v_type_375_);
lean_inc(v_name_373_);
if (v_isShared_378_ == 0)
{
lean_ctor_set(v___x_377_, 2, v___x_385_);
v___x_387_ = v___x_377_;
goto v_reusejp_386_;
}
else
{
lean_object* v_reuseFailAlloc_400_; 
v_reuseFailAlloc_400_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_400_, 0, v_name_373_);
lean_ctor_set(v_reuseFailAlloc_400_, 1, v_levelParams_374_);
lean_ctor_set(v_reuseFailAlloc_400_, 2, v___x_385_);
v___x_387_ = v_reuseFailAlloc_400_;
goto v_reusejp_386_;
}
v_reusejp_386_:
{
lean_object* v___x_388_; lean_object* v___x_390_; 
v___x_388_ = l_Lean_Expr_eraseUniqueMarks(v_value_367_);
lean_dec_ref(v_value_367_);
if (v_isShared_372_ == 0)
{
lean_ctor_set(v___x_371_, 1, v___x_388_);
lean_ctor_set(v___x_371_, 0, v___x_387_);
v___x_390_ = v___x_371_;
goto v_reusejp_389_;
}
else
{
lean_object* v_reuseFailAlloc_399_; 
v_reuseFailAlloc_399_ = lean_alloc_ctor(0, 3, 1);
lean_ctor_set(v_reuseFailAlloc_399_, 0, v___x_387_);
lean_ctor_set(v_reuseFailAlloc_399_, 1, v___x_388_);
lean_ctor_set(v_reuseFailAlloc_399_, 2, v_all_369_);
lean_ctor_set_uint8(v_reuseFailAlloc_399_, sizeof(void*)*3, v_isUnsafe_368_);
v___x_390_ = v_reuseFailAlloc_399_;
goto v_reusejp_389_;
}
v_reusejp_389_:
{
lean_object* v___x_392_; 
if (v_isShared_384_ == 0)
{
lean_ctor_set(v___x_383_, 0, v___x_390_);
v___x_392_ = v___x_383_;
goto v_reusejp_391_;
}
else
{
lean_object* v_reuseFailAlloc_398_; 
v_reuseFailAlloc_398_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v_reuseFailAlloc_398_, 0, v___x_390_);
v___x_392_ = v_reuseFailAlloc_398_;
goto v_reusejp_391_;
}
v_reusejp_391_:
{
lean_object* v___x_393_; lean_object* v___x_394_; lean_object* v___x_395_; lean_object* v___x_396_; lean_object* v___x_397_; 
v___x_393_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_393_, 0, v_name_373_);
lean_ctor_set(v___x_393_, 1, v_type_375_);
v___x_394_ = lean_unsigned_to_nat(1u);
v___x_395_ = lean_mk_empty_array_with_capacity(v___x_394_);
v___x_396_ = lean_array_push(v___x_395_, v___x_393_);
v___x_397_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_397_, 0, v___x_392_);
lean_ctor_set(v___x_397_, 1, v___x_396_);
return v___x_397_;
}
}
}
}
}
}
}
}
case 5:
{
lean_object* v_defns_405_; uint8_t v___x_406_; 
v_defns_405_ = lean_ctor_get(v_decl_323_, 0);
v___x_406_ = l_List_any___at___00Lean_Declaration_takeUniqueMarks_spec__1(v_defns_405_);
if (v___x_406_ == 0)
{
lean_object* v___x_407_; lean_object* v___x_408_; 
v___x_407_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_408_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_408_, 0, v_decl_323_);
lean_ctor_set(v___x_408_, 1, v___x_407_);
return v___x_408_;
}
else
{
lean_object* v___x_410_; uint8_t v_isShared_411_; uint8_t v_isSharedCheck_422_; 
lean_inc(v_defns_405_);
v_isSharedCheck_422_ = !lean_is_exclusive(v_decl_323_);
if (v_isSharedCheck_422_ == 0)
{
lean_object* v_unused_423_; 
v_unused_423_ = lean_ctor_get(v_decl_323_, 0);
lean_dec(v_unused_423_);
v___x_410_ = v_decl_323_;
v_isShared_411_ = v_isSharedCheck_422_;
goto v_resetjp_409_;
}
else
{
lean_dec(v_decl_323_);
v___x_410_ = lean_box(0);
v_isShared_411_ = v_isSharedCheck_422_;
goto v_resetjp_409_;
}
v_resetjp_409_:
{
lean_object* v___x_412_; lean_object* v___x_413_; lean_object* v___x_415_; 
v___x_412_ = lean_box(0);
lean_inc(v_defns_405_);
v___x_413_ = l_List_mapTR_loop___at___00Lean_Declaration_takeUniqueMarks_spec__2(v_defns_405_, v___x_412_);
if (v_isShared_411_ == 0)
{
lean_ctor_set(v___x_410_, 0, v___x_413_);
v___x_415_ = v___x_410_;
goto v_reusejp_414_;
}
else
{
lean_object* v_reuseFailAlloc_421_; 
v_reuseFailAlloc_421_ = lean_alloc_ctor(5, 1, 0);
lean_ctor_set(v_reuseFailAlloc_421_, 0, v___x_413_);
v___x_415_ = v_reuseFailAlloc_421_;
goto v_reusejp_414_;
}
v_reusejp_414_:
{
lean_object* v___x_416_; lean_object* v___x_417_; lean_object* v___x_418_; lean_object* v___x_419_; lean_object* v___x_420_; 
v___x_416_ = lean_array_mk(v_defns_405_);
v___x_417_ = lean_unsigned_to_nat(0u);
v___x_418_ = lean_array_get_size(v___x_416_);
v___x_419_ = l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3(v___x_416_, v___x_417_, v___x_418_);
lean_dec_ref(v___x_416_);
v___x_420_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_420_, 0, v___x_415_);
lean_ctor_set(v___x_420_, 1, v___x_419_);
return v___x_420_;
}
}
}
}
case 2:
{
lean_object* v_val_424_; lean_object* v_toConstantVal_425_; lean_object* v_value_426_; lean_object* v_all_427_; lean_object* v___x_429_; uint8_t v_isShared_430_; uint8_t v_isSharedCheck_458_; 
v_val_424_ = lean_ctor_get(v_decl_323_, 0);
lean_inc_ref(v_val_424_);
v_toConstantVal_425_ = lean_ctor_get(v_val_424_, 0);
v_value_426_ = lean_ctor_get(v_val_424_, 1);
v_all_427_ = lean_ctor_get(v_val_424_, 2);
v_isSharedCheck_458_ = !lean_is_exclusive(v_val_424_);
if (v_isSharedCheck_458_ == 0)
{
v___x_429_ = v_val_424_;
v_isShared_430_ = v_isSharedCheck_458_;
goto v_resetjp_428_;
}
else
{
lean_inc(v_all_427_);
lean_inc(v_value_426_);
lean_inc(v_toConstantVal_425_);
lean_dec(v_val_424_);
v___x_429_ = lean_box(0);
v_isShared_430_ = v_isSharedCheck_458_;
goto v_resetjp_428_;
}
v_resetjp_428_:
{
lean_object* v_name_431_; lean_object* v_levelParams_432_; lean_object* v_type_433_; lean_object* v___x_435_; uint8_t v_isShared_436_; uint8_t v_isSharedCheck_457_; 
v_name_431_ = lean_ctor_get(v_toConstantVal_425_, 0);
v_levelParams_432_ = lean_ctor_get(v_toConstantVal_425_, 1);
v_type_433_ = lean_ctor_get(v_toConstantVal_425_, 2);
v_isSharedCheck_457_ = !lean_is_exclusive(v_toConstantVal_425_);
if (v_isSharedCheck_457_ == 0)
{
v___x_435_ = v_toConstantVal_425_;
v_isShared_436_ = v_isSharedCheck_457_;
goto v_resetjp_434_;
}
else
{
lean_inc(v_type_433_);
lean_inc(v_levelParams_432_);
lean_inc(v_name_431_);
lean_dec(v_toConstantVal_425_);
v___x_435_ = lean_box(0);
v_isShared_436_ = v_isSharedCheck_457_;
goto v_resetjp_434_;
}
v_resetjp_434_:
{
uint8_t v___x_437_; 
v___x_437_ = l_Lean_Expr_hasUniqueMarks(v_type_433_);
if (v___x_437_ == 0)
{
lean_object* v___x_438_; lean_object* v___x_439_; 
lean_del_object(v___x_435_);
lean_dec_ref(v_type_433_);
lean_dec(v_levelParams_432_);
lean_dec(v_name_431_);
lean_del_object(v___x_429_);
lean_dec(v_all_427_);
lean_dec_ref(v_value_426_);
v___x_438_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_439_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_439_, 0, v_decl_323_);
lean_ctor_set(v___x_439_, 1, v___x_438_);
return v___x_439_;
}
else
{
lean_object* v___x_441_; uint8_t v_isShared_442_; uint8_t v_isSharedCheck_455_; 
v_isSharedCheck_455_ = !lean_is_exclusive(v_decl_323_);
if (v_isSharedCheck_455_ == 0)
{
lean_object* v_unused_456_; 
v_unused_456_ = lean_ctor_get(v_decl_323_, 0);
lean_dec(v_unused_456_);
v___x_441_ = v_decl_323_;
v_isShared_442_ = v_isSharedCheck_455_;
goto v_resetjp_440_;
}
else
{
lean_dec(v_decl_323_);
v___x_441_ = lean_box(0);
v_isShared_442_ = v_isSharedCheck_455_;
goto v_resetjp_440_;
}
v_resetjp_440_:
{
lean_object* v___x_443_; lean_object* v___x_445_; 
v___x_443_ = l_Lean_Expr_eraseUniqueMarks(v_type_433_);
lean_dec_ref(v_type_433_);
if (v_isShared_436_ == 0)
{
lean_ctor_set(v___x_435_, 2, v___x_443_);
v___x_445_ = v___x_435_;
goto v_reusejp_444_;
}
else
{
lean_object* v_reuseFailAlloc_454_; 
v_reuseFailAlloc_454_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_454_, 0, v_name_431_);
lean_ctor_set(v_reuseFailAlloc_454_, 1, v_levelParams_432_);
lean_ctor_set(v_reuseFailAlloc_454_, 2, v___x_443_);
v___x_445_ = v_reuseFailAlloc_454_;
goto v_reusejp_444_;
}
v_reusejp_444_:
{
lean_object* v___x_447_; 
if (v_isShared_430_ == 0)
{
lean_ctor_set(v___x_429_, 0, v___x_445_);
v___x_447_ = v___x_429_;
goto v_reusejp_446_;
}
else
{
lean_object* v_reuseFailAlloc_453_; 
v_reuseFailAlloc_453_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_453_, 0, v___x_445_);
lean_ctor_set(v_reuseFailAlloc_453_, 1, v_value_426_);
lean_ctor_set(v_reuseFailAlloc_453_, 2, v_all_427_);
v___x_447_ = v_reuseFailAlloc_453_;
goto v_reusejp_446_;
}
v_reusejp_446_:
{
lean_object* v___x_449_; 
if (v_isShared_442_ == 0)
{
lean_ctor_set(v___x_441_, 0, v___x_447_);
v___x_449_ = v___x_441_;
goto v_reusejp_448_;
}
else
{
lean_object* v_reuseFailAlloc_452_; 
v_reuseFailAlloc_452_ = lean_alloc_ctor(2, 1, 0);
lean_ctor_set(v_reuseFailAlloc_452_, 0, v___x_447_);
v___x_449_ = v_reuseFailAlloc_452_;
goto v_reusejp_448_;
}
v_reusejp_448_:
{
lean_object* v___x_450_; lean_object* v___x_451_; 
v___x_450_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_451_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_451_, 0, v___x_449_);
lean_ctor_set(v___x_451_, 1, v___x_450_);
return v___x_451_;
}
}
}
}
}
}
}
}
case 0:
{
lean_object* v_val_459_; lean_object* v_toConstantVal_460_; uint8_t v_isUnsafe_461_; lean_object* v___x_463_; uint8_t v_isShared_464_; uint8_t v_isSharedCheck_492_; 
v_val_459_ = lean_ctor_get(v_decl_323_, 0);
lean_inc_ref(v_val_459_);
v_toConstantVal_460_ = lean_ctor_get(v_val_459_, 0);
v_isUnsafe_461_ = lean_ctor_get_uint8(v_val_459_, sizeof(void*)*1);
v_isSharedCheck_492_ = !lean_is_exclusive(v_val_459_);
if (v_isSharedCheck_492_ == 0)
{
v___x_463_ = v_val_459_;
v_isShared_464_ = v_isSharedCheck_492_;
goto v_resetjp_462_;
}
else
{
lean_inc(v_toConstantVal_460_);
lean_dec(v_val_459_);
v___x_463_ = lean_box(0);
v_isShared_464_ = v_isSharedCheck_492_;
goto v_resetjp_462_;
}
v_resetjp_462_:
{
lean_object* v_name_465_; lean_object* v_levelParams_466_; lean_object* v_type_467_; lean_object* v___x_469_; uint8_t v_isShared_470_; uint8_t v_isSharedCheck_491_; 
v_name_465_ = lean_ctor_get(v_toConstantVal_460_, 0);
v_levelParams_466_ = lean_ctor_get(v_toConstantVal_460_, 1);
v_type_467_ = lean_ctor_get(v_toConstantVal_460_, 2);
v_isSharedCheck_491_ = !lean_is_exclusive(v_toConstantVal_460_);
if (v_isSharedCheck_491_ == 0)
{
v___x_469_ = v_toConstantVal_460_;
v_isShared_470_ = v_isSharedCheck_491_;
goto v_resetjp_468_;
}
else
{
lean_inc(v_type_467_);
lean_inc(v_levelParams_466_);
lean_inc(v_name_465_);
lean_dec(v_toConstantVal_460_);
v___x_469_ = lean_box(0);
v_isShared_470_ = v_isSharedCheck_491_;
goto v_resetjp_468_;
}
v_resetjp_468_:
{
uint8_t v___x_471_; 
v___x_471_ = l_Lean_Expr_hasUniqueMarks(v_type_467_);
if (v___x_471_ == 0)
{
lean_object* v___x_472_; lean_object* v___x_473_; 
lean_del_object(v___x_469_);
lean_dec_ref(v_type_467_);
lean_dec(v_levelParams_466_);
lean_dec(v_name_465_);
lean_del_object(v___x_463_);
v___x_472_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_473_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_473_, 0, v_decl_323_);
lean_ctor_set(v___x_473_, 1, v___x_472_);
return v___x_473_;
}
else
{
lean_object* v___x_475_; uint8_t v_isShared_476_; uint8_t v_isSharedCheck_489_; 
v_isSharedCheck_489_ = !lean_is_exclusive(v_decl_323_);
if (v_isSharedCheck_489_ == 0)
{
lean_object* v_unused_490_; 
v_unused_490_ = lean_ctor_get(v_decl_323_, 0);
lean_dec(v_unused_490_);
v___x_475_ = v_decl_323_;
v_isShared_476_ = v_isSharedCheck_489_;
goto v_resetjp_474_;
}
else
{
lean_dec(v_decl_323_);
v___x_475_ = lean_box(0);
v_isShared_476_ = v_isSharedCheck_489_;
goto v_resetjp_474_;
}
v_resetjp_474_:
{
lean_object* v___x_477_; lean_object* v___x_479_; 
v___x_477_ = l_Lean_Expr_eraseUniqueMarks(v_type_467_);
lean_dec_ref(v_type_467_);
if (v_isShared_470_ == 0)
{
lean_ctor_set(v___x_469_, 2, v___x_477_);
v___x_479_ = v___x_469_;
goto v_reusejp_478_;
}
else
{
lean_object* v_reuseFailAlloc_488_; 
v_reuseFailAlloc_488_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v_reuseFailAlloc_488_, 0, v_name_465_);
lean_ctor_set(v_reuseFailAlloc_488_, 1, v_levelParams_466_);
lean_ctor_set(v_reuseFailAlloc_488_, 2, v___x_477_);
v___x_479_ = v_reuseFailAlloc_488_;
goto v_reusejp_478_;
}
v_reusejp_478_:
{
lean_object* v___x_481_; 
if (v_isShared_464_ == 0)
{
lean_ctor_set(v___x_463_, 0, v___x_479_);
v___x_481_ = v___x_463_;
goto v_reusejp_480_;
}
else
{
lean_object* v_reuseFailAlloc_487_; 
v_reuseFailAlloc_487_ = lean_alloc_ctor(0, 1, 1);
lean_ctor_set(v_reuseFailAlloc_487_, 0, v___x_479_);
lean_ctor_set_uint8(v_reuseFailAlloc_487_, sizeof(void*)*1, v_isUnsafe_461_);
v___x_481_ = v_reuseFailAlloc_487_;
goto v_reusejp_480_;
}
v_reusejp_480_:
{
lean_object* v___x_483_; 
if (v_isShared_476_ == 0)
{
lean_ctor_set(v___x_475_, 0, v___x_481_);
v___x_483_ = v___x_475_;
goto v_reusejp_482_;
}
else
{
lean_object* v_reuseFailAlloc_486_; 
v_reuseFailAlloc_486_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_486_, 0, v___x_481_);
v___x_483_ = v_reuseFailAlloc_486_;
goto v_reusejp_482_;
}
v_reusejp_482_:
{
lean_object* v___x_484_; lean_object* v___x_485_; 
v___x_484_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_485_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_485_, 0, v___x_483_);
lean_ctor_set(v___x_485_, 1, v___x_484_);
return v___x_485_;
}
}
}
}
}
}
}
}
case 6:
{
lean_object* v_types_493_; lean_object* v___x_494_; lean_object* v___x_495_; lean_object* v___x_496_; 
v_types_493_ = lean_ctor_get(v_decl_323_, 2);
v___x_494_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
lean_inc(v_types_493_);
v___x_495_ = l_List_foldl___at___00Lean_Declaration_takeUniqueMarks_spec__4(v___x_494_, v_types_493_);
v___x_496_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_496_, 0, v_decl_323_);
lean_ctor_set(v___x_496_, 1, v___x_495_);
return v___x_496_;
}
default: 
{
lean_object* v___x_497_; lean_object* v___x_498_; 
v___x_497_ = ((lean_object*)(l_Array_filterMapM___at___00Lean_Declaration_takeUniqueMarks_spec__3___closed__0));
v___x_498_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_498_, 0, v_decl_323_);
lean_ctor_set(v___x_498_, 1, v___x_497_);
return v___x_498_;
}
}
}
}
lean_object* runtime_initialize_Lean_Expr(uint8_t builtin);
lean_object* runtime_initialize_Lean_Util_ReplaceExpr(uint8_t builtin);
lean_object* runtime_initialize_Lean_Util_FindExpr(uint8_t builtin);
lean_object* runtime_initialize_Lean_EnvExtension(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Expr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Util_ReplaceExpr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Util_FindExpr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_EnvExtension(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = l___private_Lean_Compiler_BorrowedAnnotation_0__Lean_initFn_00___x40_Lean_Compiler_BorrowedAnnotation_734796536____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_uniqueSigExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_uniqueSigExt);
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Expr(uint8_t builtin);
lean_object* initialize_Lean_Util_ReplaceExpr(uint8_t builtin);
lean_object* initialize_Lean_Util_FindExpr(uint8_t builtin);
lean_object* initialize_Lean_EnvExtension(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Expr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Util_ReplaceExpr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Util_FindExpr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_EnvExtension(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_BorrowedAnnotation(builtin);
}
#ifdef __cplusplus
}
#endif
