// Lean compiler output
// Module: Lean.Compiler.LCNF.Uniqueness.Lend
// Imports: public import Lean.Compiler.LCNF.CompilerM public import Lean.Compiler.LCNF.Uniqueness.Contract import Lean.Compiler.ExternAttr import Init.While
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
lean_object* lean_st_ref_get(lean_object*);
lean_object* l_Lean_FVarIdSet_insert(lean_object*, lean_object*);
lean_object* lean_st_ref_swap(lean_object*, lean_object*);
lean_object* lean_array_get_size(lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
size_t lean_usize_of_nat(lean_object*);
size_t lean_usize_add(size_t, size_t);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
uint8_t l___private_Lean_Data_Name_0__Lean_Name_quickCmpImpl(lean_object*, lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarType(lean_object*);
lean_object* l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(lean_object*, lean_object*, lean_object*);
lean_object* lean_array_push(lean_object*, lean_object*);
uint8_t lean_usize_dec_lt(size_t, size_t);
lean_object* lean_array_uset(lean_object*, size_t, lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* lean_st_ref_take(lean_object*);
lean_object* lean_st_ref_put(lean_object*, lean_object*);
lean_object* lean_array_get(lean_object*, lean_object*, lean_object*);
lean_object* lean_array_set(lean_object*, lean_object*, lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
size_t lean_array_size(lean_object*);
lean_object* l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_NameMap_insert_spec__0___redArg(lean_object*, lean_object*, lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
lean_object* lean_st_mk_ref(lean_object*);
lean_object* lean_nat_add(lean_object*, lean_object*);
lean_object* lean_array_fget(lean_object*, lean_object*);
lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_isExtern(lean_object*, lean_object*);
lean_object* l_Lean_Environment_setExporting(lean_object*, uint8_t);
uint8_t l_Lean_Environment_contains(lean_object*, lean_object*, uint8_t);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l_Lean_Name_mkStr5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_mkMapDeclarationExtension___redArg(lean_object*, lean_object*, uint8_t, lean_object*);
lean_object* l_Lean_MapDeclarationExtension_find_x3f___redArg(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Environment_find_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_ConstantInfo_type(lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarResult(lean_object*);
lean_object* l_Lean_Name_mkStr1(lean_object*);
lean_object* l_Lean_annotation_x3f(lean_object*, lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(lean_object*);
uint8_t l_Std_DTreeMap_Internal_Impl_contains___at___00Lean_NameMap_contains_spec__0___redArg(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(lean_object*, lean_object*, lean_object*);
lean_object* lean_array_uget(lean_object*, size_t);
lean_object* l_Lean_MapDeclarationExtension_insert___redArg(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
lean_object* l_Array_extract___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1(lean_object*, lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2(lean_object*, lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2____boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Lean"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "Compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "LCNF"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "Uniqueness"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 8, .m_capacity = 8, .m_length = 7, .m_data = "lendExt"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(250, 40, 2, 170, 158, 76, 201, 175)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_lendExt;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "borrowed"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__0_value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__0_value),LEAN_SCALAR_PTR_LITERAL(225, 236, 131, 74, 166, 247, 60, 76)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__1 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__1_value;
LEAN_EXPORT uint8_t l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_lendsAt(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_lendsAt___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1(lean_object*, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3(lean_object*, uint8_t, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0(size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2(lean_object*, lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2(size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___closed__0 = (const lean_object*)&l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___closed__0_value;
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0(size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0;
static lean_once_cell_t l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1;
static lean_once_cell_t l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_computeLends(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_computeLends___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1(lean_object* v_env_1_, lean_object* v_as_2_, size_t v_i_3_, size_t v_stop_4_, lean_object* v_b_5_){
_start:
{
lean_object* v___y_7_; uint8_t v___x_11_; 
v___x_11_ = lean_usize_dec_eq(v_i_3_, v_stop_4_);
if (v___x_11_ == 0)
{
lean_object* v___x_12_; lean_object* v_fst_13_; uint8_t v___x_14_; lean_object* v___x_15_; uint8_t v___x_16_; 
v___x_12_ = lean_array_uget_borrowed(v_as_2_, v_i_3_);
v_fst_13_ = lean_ctor_get(v___x_12_, 0);
v___x_14_ = 1;
lean_inc_ref(v_env_1_);
v___x_15_ = l_Lean_Environment_setExporting(v_env_1_, v___x_14_);
lean_inc(v_fst_13_);
v___x_16_ = l_Lean_Environment_contains(v___x_15_, v_fst_13_, v___x_14_);
if (v___x_16_ == 0)
{
v___y_7_ = v_b_5_;
goto v___jp_6_;
}
else
{
lean_object* v___x_17_; 
lean_inc(v___x_12_);
v___x_17_ = lean_array_push(v_b_5_, v___x_12_);
v___y_7_ = v___x_17_;
goto v___jp_6_;
}
}
else
{
lean_dec_ref(v_env_1_);
return v_b_5_;
}
v___jp_6_:
{
size_t v___x_8_; size_t v___x_9_; 
v___x_8_ = ((size_t)1ULL);
v___x_9_ = lean_usize_add(v_i_3_, v___x_8_);
v_i_3_ = v___x_9_;
v_b_5_ = v___y_7_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1___boxed(lean_object* v_env_18_, lean_object* v_as_19_, lean_object* v_i_20_, lean_object* v_stop_21_, lean_object* v_b_22_){
_start:
{
size_t v_i_boxed_23_; size_t v_stop_boxed_24_; lean_object* v_res_25_; 
v_i_boxed_23_ = lean_unbox_usize(v_i_20_);
lean_dec(v_i_20_);
v_stop_boxed_24_ = lean_unbox_usize(v_stop_21_);
lean_dec(v_stop_21_);
v_res_25_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1(v_env_18_, v_as_19_, v_i_boxed_23_, v_stop_boxed_24_, v_b_22_);
lean_dec_ref(v_as_19_);
return v_res_25_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(lean_object* v_init_26_, lean_object* v_x_27_){
_start:
{
if (lean_obj_tag(v_x_27_) == 0)
{
lean_object* v_k_28_; lean_object* v_v_29_; lean_object* v_l_30_; lean_object* v_r_31_; lean_object* v___x_32_; lean_object* v___x_33_; lean_object* v___x_34_; 
v_k_28_ = lean_ctor_get(v_x_27_, 1);
v_v_29_ = lean_ctor_get(v_x_27_, 2);
v_l_30_ = lean_ctor_get(v_x_27_, 3);
v_r_31_ = lean_ctor_get(v_x_27_, 4);
v___x_32_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(v_init_26_, v_l_30_);
lean_inc(v_v_29_);
lean_inc(v_k_28_);
v___x_33_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_33_, 0, v_k_28_);
lean_ctor_set(v___x_33_, 1, v_v_29_);
v___x_34_ = lean_array_push(v___x_32_, v___x_33_);
v_init_26_ = v___x_34_;
v_x_27_ = v_r_31_;
goto _start;
}
else
{
return v_init_26_;
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0___boxed(lean_object* v_init_36_, lean_object* v_x_37_){
_start:
{
lean_object* v_res_38_; 
v_res_38_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(v_init_36_, v_x_37_);
lean_dec(v_x_37_);
return v_res_38_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2(lean_object* v_env_39_, lean_object* v_as_40_, size_t v_i_41_, size_t v_stop_42_, lean_object* v_b_43_){
_start:
{
lean_object* v___y_45_; uint8_t v___x_49_; 
v___x_49_ = lean_usize_dec_eq(v_i_41_, v_stop_42_);
if (v___x_49_ == 0)
{
lean_object* v___x_50_; lean_object* v_fst_51_; uint8_t v___x_52_; 
v___x_50_ = lean_array_uget_borrowed(v_as_40_, v_i_41_);
v_fst_51_ = lean_ctor_get(v___x_50_, 0);
lean_inc(v_fst_51_);
lean_inc_ref(v_env_39_);
v___x_52_ = l_Lean_Environment_contains(v_env_39_, v_fst_51_, v___x_49_);
if (v___x_52_ == 0)
{
v___y_45_ = v_b_43_;
goto v___jp_44_;
}
else
{
lean_object* v___x_53_; 
lean_inc(v___x_50_);
v___x_53_ = lean_array_push(v_b_43_, v___x_50_);
v___y_45_ = v___x_53_;
goto v___jp_44_;
}
}
else
{
lean_dec_ref(v_env_39_);
return v_b_43_;
}
v___jp_44_:
{
size_t v___x_46_; size_t v___x_47_; 
v___x_46_ = ((size_t)1ULL);
v___x_47_ = lean_usize_add(v_i_41_, v___x_46_);
v_i_41_ = v___x_47_;
v_b_43_ = v___y_45_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2___boxed(lean_object* v_env_54_, lean_object* v_as_55_, lean_object* v_i_56_, lean_object* v_stop_57_, lean_object* v_b_58_){
_start:
{
size_t v_i_boxed_59_; size_t v_stop_boxed_60_; lean_object* v_res_61_; 
v_i_boxed_59_ = lean_unbox_usize(v_i_56_);
lean_dec(v_i_56_);
v_stop_boxed_60_ = lean_unbox_usize(v_stop_57_);
lean_dec(v_stop_57_);
v_res_61_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2(v_env_54_, v_as_55_, v_i_boxed_59_, v_stop_boxed_60_, v_b_58_);
lean_dec_ref(v_as_55_);
return v_res_61_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_(lean_object* v_env_66_, lean_object* v_s_67_){
_start:
{
lean_object* v___x_68_; lean_object* v___y_70_; lean_object* v___x_79_; lean_object* v___x_80_; lean_object* v___x_81_; lean_object* v___x_82_; uint8_t v___x_83_; 
v___x_68_ = lean_unsigned_to_nat(0u);
v___x_79_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_));
v___x_80_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(v___x_79_, v_s_67_);
v___x_81_ = lean_array_get_size(v___x_80_);
v___x_82_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_));
v___x_83_ = lean_nat_dec_lt(v___x_68_, v___x_81_);
if (v___x_83_ == 0)
{
lean_dec_ref(v___x_80_);
v___y_70_ = v___x_82_;
goto v___jp_69_;
}
else
{
size_t v___x_84_; size_t v___x_85_; lean_object* v___x_86_; 
v___x_84_ = ((size_t)0ULL);
v___x_85_ = lean_usize_of_nat(v___x_81_);
lean_inc_ref(v_env_66_);
v___x_86_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__2(v_env_66_, v___x_80_, v___x_84_, v___x_85_, v___x_82_);
lean_dec_ref(v___x_80_);
v___y_70_ = v___x_86_;
goto v___jp_69_;
}
v___jp_69_:
{
lean_object* v___x_71_; lean_object* v___x_72_; uint8_t v___x_73_; 
v___x_71_ = lean_array_get_size(v___y_70_);
v___x_72_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_));
v___x_73_ = lean_nat_dec_lt(v___x_68_, v___x_71_);
if (v___x_73_ == 0)
{
lean_object* v___x_74_; 
lean_dec_ref(v_env_66_);
v___x_74_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_74_, 0, v___x_72_);
lean_ctor_set(v___x_74_, 1, v___x_72_);
lean_ctor_set(v___x_74_, 2, v___y_70_);
return v___x_74_;
}
else
{
size_t v___x_75_; size_t v___x_76_; lean_object* v___x_77_; lean_object* v___x_78_; 
v___x_75_ = ((size_t)0ULL);
v___x_76_ = lean_usize_of_nat(v___x_71_);
v___x_77_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__1(v_env_66_, v___y_70_, v___x_75_, v___x_76_, v___x_72_);
lean_inc_ref(v___x_77_);
v___x_78_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_78_, 0, v___x_77_);
lean_ctor_set(v___x_78_, 1, v___x_77_);
lean_ctor_set(v___x_78_, 2, v___y_70_);
return v___x_78_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2____boxed(lean_object* v_env_87_, lean_object* v_s_88_){
_start:
{
lean_object* v_res_89_; 
v_res_89_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_(v_env_87_, v_s_88_);
lean_dec(v_s_88_);
return v_res_89_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_(){
_start:
{
lean_object* v___f_103_; lean_object* v___x_104_; lean_object* v___x_105_; uint8_t v___x_106_; lean_object* v___x_107_; 
v___f_103_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_));
v___x_104_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_));
v___x_105_ = lean_box(0);
v___x_106_ = 0;
v___x_107_ = l_Lean_mkMapDeclarationExtension___redArg(v___x_104_, v___x_105_, v___x_106_, v___f_103_);
return v___x_107_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2____boxed(lean_object* v_a_108_){
_start:
{
lean_object* v_res_109_; 
v_res_109_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_();
return v_res_109_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0(lean_object* v_init_110_, lean_object* v_t_111_){
_start:
{
lean_object* v___x_112_; 
v___x_112_ = l_Std_DTreeMap_Internal_Impl_foldlM___at___00Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0_spec__0(v_init_110_, v_t_111_);
return v___x_112_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0___boxed(lean_object* v_init_113_, lean_object* v_t_114_){
_start:
{
lean_object* v_res_115_; 
v_res_115_ = l_Std_DTreeMap_Internal_Impl_foldl___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2__spec__0(v_init_113_, v_t_114_);
lean_dec(v_t_114_);
return v_res_115_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg(lean_object* v_declName_116_, lean_object* v_a_117_){
_start:
{
lean_object* v___x_119_; lean_object* v_env_120_; lean_object* v___x_121_; lean_object* v_toEnvExtension_122_; lean_object* v_asyncMode_123_; uint8_t v___x_124_; lean_object* v___x_125_; lean_object* v___x_126_; 
v___x_119_ = lean_st_ref_get(v_a_117_);
v_env_120_ = lean_ctor_get(v___x_119_, 0);
lean_inc_ref(v_env_120_);
lean_dec(v___x_119_);
v___x_121_ = l_Lean_Compiler_LCNF_Uniqueness_lendExt;
v_toEnvExtension_122_ = lean_ctor_get(v___x_121_, 0);
v_asyncMode_123_ = lean_ctor_get(v_toEnvExtension_122_, 2);
v___x_124_ = 0;
v___x_125_ = l_Lean_MapDeclarationExtension_find_x3f___redArg(v___x_121_, v_env_120_, v_declName_116_, v_asyncMode_123_, v___x_124_);
v___x_126_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_126_, 0, v___x_125_);
return v___x_126_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg___boxed(lean_object* v_declName_127_, lean_object* v_a_128_, lean_object* v_a_129_){
_start:
{
lean_object* v_res_130_; 
v_res_130_ = l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg(v_declName_127_, v_a_128_);
lean_dec(v_a_128_);
return v_res_130_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f(lean_object* v_declName_131_, lean_object* v_a_132_, lean_object* v_a_133_){
_start:
{
lean_object* v___x_135_; 
v___x_135_ = l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg(v_declName_131_, v_a_133_);
return v___x_135_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___boxed(lean_object* v_declName_136_, lean_object* v_a_137_, lean_object* v_a_138_, lean_object* v_a_139_){
_start:
{
lean_object* v_res_140_; 
v_res_140_ = l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f(v_declName_136_, v_a_137_, v_a_138_);
lean_dec(v_a_138_);
lean_dec_ref(v_a_137_);
return v_res_140_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder(lean_object* v_x_144_, lean_object* v_x_145_){
_start:
{
switch(lean_obj_tag(v_x_144_))
{
case 7:
{
lean_object* v_binderType_146_; lean_object* v_body_147_; lean_object* v_zero_148_; uint8_t v_isZero_149_; 
v_binderType_146_ = lean_ctor_get(v_x_144_, 1);
v_body_147_ = lean_ctor_get(v_x_144_, 2);
v_zero_148_ = lean_unsigned_to_nat(0u);
v_isZero_149_ = lean_nat_dec_eq(v_x_145_, v_zero_148_);
if (v_isZero_149_ == 1)
{
lean_object* v___x_150_; lean_object* v___x_151_; 
lean_dec(v_x_145_);
v___x_150_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___closed__1));
v___x_151_ = l_Lean_annotation_x3f(v___x_150_, v_binderType_146_);
if (lean_obj_tag(v___x_151_) == 0)
{
uint8_t v___x_152_; 
v___x_152_ = 0;
return v___x_152_;
}
else
{
lean_dec_ref_known(v___x_151_, 1);
return v_isZero_149_;
}
}
else
{
lean_object* v_one_153_; lean_object* v_n_154_; 
v_one_153_ = lean_unsigned_to_nat(1u);
v_n_154_ = lean_nat_sub(v_x_145_, v_one_153_);
lean_dec(v_x_145_);
v_x_144_ = v_body_147_;
v_x_145_ = v_n_154_;
goto _start;
}
}
case 10:
{
lean_object* v_expr_156_; 
v_expr_156_ = lean_ctor_get(v_x_144_, 1);
v_x_144_ = v_expr_156_;
goto _start;
}
default: 
{
uint8_t v___x_158_; 
lean_dec(v_x_145_);
v___x_158_ = 0;
return v___x_158_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder___boxed(lean_object* v_x_159_, lean_object* v_x_160_){
_start:
{
uint8_t v_res_161_; lean_object* v_r_162_; 
v_res_161_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder(v_x_159_, v_x_160_);
lean_dec_ref(v_x_159_);
v_r_162_ = lean_box(v_res_161_);
return v_r_162_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_lendsAt(lean_object* v_assumed_163_, lean_object* v_declName_164_, lean_object* v_i_165_, lean_object* v_a_166_, lean_object* v_a_167_){
_start:
{
lean_object* v_bits_170_; lean_object* v___x_177_; 
v___x_177_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v_assumed_163_, v_declName_164_);
if (lean_obj_tag(v___x_177_) == 1)
{
lean_object* v_val_178_; 
lean_dec(v_declName_164_);
v_val_178_ = lean_ctor_get(v___x_177_, 0);
lean_inc(v_val_178_);
lean_dec_ref_known(v___x_177_, 1);
v_bits_170_ = v_val_178_;
goto v___jp_169_;
}
else
{
lean_object* v___x_179_; 
lean_dec(v___x_177_);
lean_inc(v_declName_164_);
v___x_179_ = l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(v_declName_164_, v_a_166_, v_a_167_);
if (lean_obj_tag(v___x_179_) == 0)
{
lean_object* v_a_180_; lean_object* v___x_182_; uint8_t v_isShared_183_; uint8_t v_isSharedCheck_228_; 
v_a_180_ = lean_ctor_get(v___x_179_, 0);
v_isSharedCheck_228_ = !lean_is_exclusive(v___x_179_);
if (v_isSharedCheck_228_ == 0)
{
v___x_182_ = v___x_179_;
v_isShared_183_ = v_isSharedCheck_228_;
goto v_resetjp_181_;
}
else
{
lean_inc(v_a_180_);
lean_dec(v___x_179_);
v___x_182_ = lean_box(0);
v_isShared_183_ = v_isSharedCheck_228_;
goto v_resetjp_181_;
}
v_resetjp_181_:
{
if (lean_obj_tag(v_a_180_) == 1)
{
lean_object* v_val_184_; lean_object* v_borrowed_185_; lean_object* v___x_186_; uint8_t v___x_187_; 
lean_dec(v_declName_164_);
v_val_184_ = lean_ctor_get(v_a_180_, 0);
lean_inc(v_val_184_);
lean_dec_ref_known(v_a_180_, 1);
v_borrowed_185_ = lean_ctor_get(v_val_184_, 2);
lean_inc_ref(v_borrowed_185_);
lean_dec(v_val_184_);
v___x_186_ = lean_array_get_size(v_borrowed_185_);
v___x_187_ = lean_nat_dec_lt(v_i_165_, v___x_186_);
if (v___x_187_ == 0)
{
lean_object* v___x_188_; lean_object* v___x_190_; 
lean_dec_ref(v_borrowed_185_);
lean_dec(v_i_165_);
v___x_188_ = lean_box(v___x_187_);
if (v_isShared_183_ == 0)
{
lean_ctor_set(v___x_182_, 0, v___x_188_);
v___x_190_ = v___x_182_;
goto v_reusejp_189_;
}
else
{
lean_object* v_reuseFailAlloc_191_; 
v_reuseFailAlloc_191_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_191_, 0, v___x_188_);
v___x_190_ = v_reuseFailAlloc_191_;
goto v_reusejp_189_;
}
v_reusejp_189_:
{
return v___x_190_;
}
}
else
{
lean_object* v___x_192_; lean_object* v___x_194_; 
v___x_192_ = lean_array_fget(v_borrowed_185_, v_i_165_);
lean_dec(v_i_165_);
lean_dec_ref(v_borrowed_185_);
if (v_isShared_183_ == 0)
{
lean_ctor_set(v___x_182_, 0, v___x_192_);
v___x_194_ = v___x_182_;
goto v_reusejp_193_;
}
else
{
lean_object* v_reuseFailAlloc_195_; 
v_reuseFailAlloc_195_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_195_, 0, v___x_192_);
v___x_194_ = v_reuseFailAlloc_195_;
goto v_reusejp_193_;
}
v_reusejp_193_:
{
return v___x_194_;
}
}
}
else
{
lean_object* v___x_196_; lean_object* v_env_197_; uint8_t v___x_198_; 
lean_dec(v_a_180_);
v___x_196_ = lean_st_ref_get(v_a_167_);
v_env_197_ = lean_ctor_get(v___x_196_, 0);
lean_inc_ref_n(v_env_197_, 2);
lean_dec(v___x_196_);
lean_inc(v_declName_164_);
v___x_198_ = l_Lean_isExtern(v_env_197_, v_declName_164_);
if (v___x_198_ == 0)
{
lean_object* v___x_199_; lean_object* v_a_200_; lean_object* v___x_202_; uint8_t v_isShared_203_; uint8_t v_isSharedCheck_209_; 
lean_dec_ref(v_env_197_);
lean_del_object(v___x_182_);
v___x_199_ = l_Lean_Compiler_LCNF_Uniqueness_getLends_x3f___redArg(v_declName_164_, v_a_167_);
v_a_200_ = lean_ctor_get(v___x_199_, 0);
v_isSharedCheck_209_ = !lean_is_exclusive(v___x_199_);
if (v_isSharedCheck_209_ == 0)
{
v___x_202_ = v___x_199_;
v_isShared_203_ = v_isSharedCheck_209_;
goto v_resetjp_201_;
}
else
{
lean_inc(v_a_200_);
lean_dec(v___x_199_);
v___x_202_ = lean_box(0);
v_isShared_203_ = v_isSharedCheck_209_;
goto v_resetjp_201_;
}
v_resetjp_201_:
{
if (lean_obj_tag(v_a_200_) == 1)
{
lean_object* v_val_204_; 
lean_del_object(v___x_202_);
v_val_204_ = lean_ctor_get(v_a_200_, 0);
lean_inc(v_val_204_);
lean_dec_ref_known(v_a_200_, 1);
v_bits_170_ = v_val_204_;
goto v___jp_169_;
}
else
{
lean_object* v___x_205_; lean_object* v___x_207_; 
lean_dec(v_a_200_);
lean_dec(v_i_165_);
v___x_205_ = lean_box(v___x_198_);
if (v_isShared_203_ == 0)
{
lean_ctor_set(v___x_202_, 0, v___x_205_);
v___x_207_ = v___x_202_;
goto v_reusejp_206_;
}
else
{
lean_object* v_reuseFailAlloc_208_; 
v_reuseFailAlloc_208_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_208_, 0, v___x_205_);
v___x_207_ = v_reuseFailAlloc_208_;
goto v_reusejp_206_;
}
v_reusejp_206_:
{
return v___x_207_;
}
}
}
}
else
{
uint8_t v___x_210_; lean_object* v___x_211_; 
v___x_210_ = 0;
v___x_211_ = l_Lean_Environment_find_x3f(v_env_197_, v_declName_164_, v___x_210_);
if (lean_obj_tag(v___x_211_) == 1)
{
lean_object* v_val_212_; lean_object* v___x_213_; uint8_t v___x_214_; 
v_val_212_ = lean_ctor_get(v___x_211_, 0);
lean_inc(v_val_212_);
lean_dec_ref_known(v___x_211_, 1);
v___x_213_ = l_Lean_ConstantInfo_type(v_val_212_);
lean_dec(v_val_212_);
v___x_214_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarResult(v___x_213_);
if (v___x_214_ == 0)
{
lean_object* v___x_215_; lean_object* v___x_217_; 
lean_dec_ref(v___x_213_);
lean_dec(v_i_165_);
v___x_215_ = lean_box(v___x_214_);
if (v_isShared_183_ == 0)
{
lean_ctor_set(v___x_182_, 0, v___x_215_);
v___x_217_ = v___x_182_;
goto v_reusejp_216_;
}
else
{
lean_object* v_reuseFailAlloc_218_; 
v_reuseFailAlloc_218_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_218_, 0, v___x_215_);
v___x_217_ = v_reuseFailAlloc_218_;
goto v_reusejp_216_;
}
v_reusejp_216_:
{
return v___x_217_;
}
}
else
{
uint8_t v___x_219_; lean_object* v___x_220_; lean_object* v___x_222_; 
v___x_219_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_borrowedBinder(v___x_213_, v_i_165_);
lean_dec_ref(v___x_213_);
v___x_220_ = lean_box(v___x_219_);
if (v_isShared_183_ == 0)
{
lean_ctor_set(v___x_182_, 0, v___x_220_);
v___x_222_ = v___x_182_;
goto v_reusejp_221_;
}
else
{
lean_object* v_reuseFailAlloc_223_; 
v_reuseFailAlloc_223_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_223_, 0, v___x_220_);
v___x_222_ = v_reuseFailAlloc_223_;
goto v_reusejp_221_;
}
v_reusejp_221_:
{
return v___x_222_;
}
}
}
else
{
lean_object* v___x_224_; lean_object* v___x_226_; 
lean_dec(v___x_211_);
lean_dec(v_i_165_);
v___x_224_ = lean_box(v___x_210_);
if (v_isShared_183_ == 0)
{
lean_ctor_set(v___x_182_, 0, v___x_224_);
v___x_226_ = v___x_182_;
goto v_reusejp_225_;
}
else
{
lean_object* v_reuseFailAlloc_227_; 
v_reuseFailAlloc_227_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_227_, 0, v___x_224_);
v___x_226_ = v_reuseFailAlloc_227_;
goto v_reusejp_225_;
}
v_reusejp_225_:
{
return v___x_226_;
}
}
}
}
}
}
else
{
lean_object* v_a_229_; lean_object* v___x_231_; uint8_t v_isShared_232_; uint8_t v_isSharedCheck_236_; 
lean_dec(v_i_165_);
lean_dec(v_declName_164_);
v_a_229_ = lean_ctor_get(v___x_179_, 0);
v_isSharedCheck_236_ = !lean_is_exclusive(v___x_179_);
if (v_isSharedCheck_236_ == 0)
{
v___x_231_ = v___x_179_;
v_isShared_232_ = v_isSharedCheck_236_;
goto v_resetjp_230_;
}
else
{
lean_inc(v_a_229_);
lean_dec(v___x_179_);
v___x_231_ = lean_box(0);
v_isShared_232_ = v_isSharedCheck_236_;
goto v_resetjp_230_;
}
v_resetjp_230_:
{
lean_object* v___x_234_; 
if (v_isShared_232_ == 0)
{
v___x_234_ = v___x_231_;
goto v_reusejp_233_;
}
else
{
lean_object* v_reuseFailAlloc_235_; 
v_reuseFailAlloc_235_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_235_, 0, v_a_229_);
v___x_234_ = v_reuseFailAlloc_235_;
goto v_reusejp_233_;
}
v_reusejp_233_:
{
return v___x_234_;
}
}
}
}
v___jp_169_:
{
lean_object* v___x_171_; uint8_t v___x_172_; 
v___x_171_ = lean_array_get_size(v_bits_170_);
v___x_172_ = lean_nat_dec_lt(v_i_165_, v___x_171_);
if (v___x_172_ == 0)
{
lean_object* v___x_173_; lean_object* v___x_174_; 
lean_dec_ref(v_bits_170_);
lean_dec(v_i_165_);
v___x_173_ = lean_box(v___x_172_);
v___x_174_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_174_, 0, v___x_173_);
return v___x_174_;
}
else
{
lean_object* v___x_175_; lean_object* v___x_176_; 
v___x_175_ = lean_array_fget(v_bits_170_, v_i_165_);
lean_dec(v_i_165_);
lean_dec_ref(v_bits_170_);
v___x_176_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_176_, 0, v___x_175_);
return v___x_176_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_lendsAt___boxed(lean_object* v_assumed_237_, lean_object* v_declName_238_, lean_object* v_i_239_, lean_object* v_a_240_, lean_object* v_a_241_, lean_object* v_a_242_){
_start:
{
lean_object* v_res_243_; 
v_res_243_ = l_Lean_Compiler_LCNF_Uniqueness_lendsAt(v_assumed_237_, v_declName_238_, v_i_239_, v_a_240_, v_a_241_);
lean_dec(v_a_241_);
lean_dec_ref(v_a_240_);
lean_dec(v_assumed_237_);
return v_res_243_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(lean_object* v_t_244_, lean_object* v_k_245_){
_start:
{
if (lean_obj_tag(v_t_244_) == 0)
{
lean_object* v_k_246_; lean_object* v_v_247_; lean_object* v_l_248_; lean_object* v_r_249_; uint8_t v___x_250_; 
v_k_246_ = lean_ctor_get(v_t_244_, 1);
v_v_247_ = lean_ctor_get(v_t_244_, 2);
v_l_248_ = lean_ctor_get(v_t_244_, 3);
v_r_249_ = lean_ctor_get(v_t_244_, 4);
v___x_250_ = l___private_Lean_Data_Name_0__Lean_Name_quickCmpImpl(v_k_245_, v_k_246_);
switch(v___x_250_)
{
case 0:
{
v_t_244_ = v_l_248_;
goto _start;
}
case 1:
{
lean_object* v___x_252_; 
lean_inc(v_v_247_);
v___x_252_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_252_, 0, v_v_247_);
return v___x_252_;
}
default: 
{
v_t_244_ = v_r_249_;
goto _start;
}
}
}
else
{
lean_object* v___x_254_; 
v___x_254_ = lean_box(0);
return v___x_254_;
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg___boxed(lean_object* v_t_255_, lean_object* v_k_256_){
_start:
{
lean_object* v_res_257_; 
v_res_257_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(v_t_255_, v_k_256_);
lean_dec(v_k_256_);
lean_dec(v_t_255_);
return v_res_257_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(lean_object* v_fvarId_258_, lean_object* v_a_259_){
_start:
{
uint8_t v___x_261_; lean_object* v___x_262_; lean_object* v_derived_263_; lean_object* v___x_264_; 
v___x_261_ = 0;
v___x_262_ = lean_st_ref_get(v_a_259_);
v_derived_263_ = lean_ctor_get(v___x_262_, 0);
lean_inc(v_derived_263_);
lean_dec(v___x_262_);
v___x_264_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(v_derived_263_, v_fvarId_258_);
lean_dec(v_derived_263_);
if (lean_obj_tag(v___x_264_) == 1)
{
lean_object* v_val_265_; lean_object* v___x_267_; uint8_t v_isShared_268_; uint8_t v_isSharedCheck_303_; 
v_val_265_ = lean_ctor_get(v___x_264_, 0);
v_isSharedCheck_303_ = !lean_is_exclusive(v___x_264_);
if (v_isSharedCheck_303_ == 0)
{
v___x_267_ = v___x_264_;
v_isShared_268_ = v_isSharedCheck_303_;
goto v_resetjp_266_;
}
else
{
lean_inc(v_val_265_);
lean_dec(v___x_264_);
v___x_267_ = lean_box(0);
v_isShared_268_ = v_isSharedCheck_303_;
goto v_resetjp_266_;
}
v_resetjp_266_:
{
lean_object* v___x_269_; lean_object* v_fst_271_; lean_object* v_snd_272_; lean_object* v_derived_277_; lean_object* v_kept_278_; lean_object* v_left_279_; uint8_t v_guessed_280_; uint8_t v_allocs_281_; lean_object* v_closed_282_; lean_object* v___x_283_; lean_object* v___x_284_; lean_object* v___x_285_; uint8_t v___x_286_; 
v___x_269_ = lean_st_ref_take(v_a_259_);
v_derived_277_ = lean_ctor_get(v___x_269_, 0);
v_kept_278_ = lean_ctor_get(v___x_269_, 1);
v_left_279_ = lean_ctor_get(v___x_269_, 2);
v_guessed_280_ = lean_ctor_get_uint8(v___x_269_, sizeof(void*)*4);
v_allocs_281_ = lean_ctor_get_uint8(v___x_269_, sizeof(void*)*4 + 1);
v_closed_282_ = lean_ctor_get(v___x_269_, 3);
v___x_283_ = lean_box(0);
v___x_284_ = lean_box(v___x_261_);
v___x_285_ = lean_array_get(v___x_284_, v_kept_278_, v_val_265_);
lean_dec(v___x_284_);
v___x_286_ = lean_unbox(v___x_285_);
lean_dec(v___x_285_);
if (v___x_286_ == 0)
{
lean_object* v___x_288_; uint8_t v_isShared_289_; uint8_t v_isSharedCheck_298_; 
lean_inc(v_closed_282_);
lean_inc(v_left_279_);
lean_inc_ref(v_kept_278_);
lean_inc(v_derived_277_);
v_isSharedCheck_298_ = !lean_is_exclusive(v___x_269_);
if (v_isSharedCheck_298_ == 0)
{
lean_object* v_unused_299_; lean_object* v_unused_300_; lean_object* v_unused_301_; lean_object* v_unused_302_; 
v_unused_299_ = lean_ctor_get(v___x_269_, 3);
lean_dec(v_unused_299_);
v_unused_300_ = lean_ctor_get(v___x_269_, 2);
lean_dec(v_unused_300_);
v_unused_301_ = lean_ctor_get(v___x_269_, 1);
lean_dec(v_unused_301_);
v_unused_302_ = lean_ctor_get(v___x_269_, 0);
lean_dec(v_unused_302_);
v___x_288_ = v___x_269_;
v_isShared_289_ = v_isSharedCheck_298_;
goto v_resetjp_287_;
}
else
{
lean_dec(v___x_269_);
v___x_288_ = lean_box(0);
v_isShared_289_ = v_isSharedCheck_298_;
goto v_resetjp_287_;
}
v_resetjp_287_:
{
uint8_t v___x_290_; lean_object* v___x_291_; lean_object* v___x_292_; lean_object* v___x_293_; lean_object* v___x_294_; lean_object* v___x_296_; 
v___x_290_ = 1;
v___x_291_ = lean_box(v___x_290_);
v___x_292_ = lean_array_set(v_kept_278_, v_val_265_, v___x_291_);
lean_dec(v_val_265_);
v___x_293_ = lean_unsigned_to_nat(1u);
v___x_294_ = lean_nat_sub(v_left_279_, v___x_293_);
lean_dec(v_left_279_);
if (v_isShared_289_ == 0)
{
lean_ctor_set(v___x_288_, 2, v___x_294_);
lean_ctor_set(v___x_288_, 1, v___x_292_);
v___x_296_ = v___x_288_;
goto v_reusejp_295_;
}
else
{
lean_object* v_reuseFailAlloc_297_; 
v_reuseFailAlloc_297_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_297_, 0, v_derived_277_);
lean_ctor_set(v_reuseFailAlloc_297_, 1, v___x_292_);
lean_ctor_set(v_reuseFailAlloc_297_, 2, v___x_294_);
lean_ctor_set(v_reuseFailAlloc_297_, 3, v_closed_282_);
lean_ctor_set_uint8(v_reuseFailAlloc_297_, sizeof(void*)*4, v_guessed_280_);
lean_ctor_set_uint8(v_reuseFailAlloc_297_, sizeof(void*)*4 + 1, v_allocs_281_);
v___x_296_ = v_reuseFailAlloc_297_;
goto v_reusejp_295_;
}
v_reusejp_295_:
{
v_fst_271_ = v___x_283_;
v_snd_272_ = v___x_296_;
goto v___jp_270_;
}
}
}
else
{
lean_dec(v_val_265_);
v_fst_271_ = v___x_283_;
v_snd_272_ = v___x_269_;
goto v___jp_270_;
}
v___jp_270_:
{
lean_object* v___x_273_; lean_object* v___x_275_; 
v___x_273_ = lean_st_ref_put(v_a_259_, v_snd_272_);
if (v_isShared_268_ == 0)
{
lean_ctor_set_tag(v___x_267_, 0);
lean_ctor_set(v___x_267_, 0, v_fst_271_);
v___x_275_ = v___x_267_;
goto v_reusejp_274_;
}
else
{
lean_object* v_reuseFailAlloc_276_; 
v_reuseFailAlloc_276_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_276_, 0, v_fst_271_);
v___x_275_ = v_reuseFailAlloc_276_;
goto v_reusejp_274_;
}
v_reusejp_274_:
{
return v___x_275_;
}
}
}
}
else
{
lean_object* v___x_304_; lean_object* v___x_305_; 
lean_dec(v___x_264_);
v___x_304_ = lean_box(0);
v___x_305_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_305_, 0, v___x_304_);
return v___x_305_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg___boxed(lean_object* v_fvarId_306_, lean_object* v_a_307_, lean_object* v_a_308_){
_start:
{
lean_object* v_res_309_; 
v_res_309_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_306_, v_a_307_);
lean_dec(v_a_307_);
lean_dec(v_fvarId_306_);
return v_res_309_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep(lean_object* v_fvarId_310_, lean_object* v_a_311_, lean_object* v_a_312_, lean_object* v_a_313_, lean_object* v_a_314_, lean_object* v_a_315_, lean_object* v_a_316_){
_start:
{
lean_object* v___x_318_; 
v___x_318_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_310_, v_a_312_);
return v___x_318_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___boxed(lean_object* v_fvarId_319_, lean_object* v_a_320_, lean_object* v_a_321_, lean_object* v_a_322_, lean_object* v_a_323_, lean_object* v_a_324_, lean_object* v_a_325_, lean_object* v_a_326_){
_start:
{
lean_object* v_res_327_; 
v_res_327_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep(v_fvarId_319_, v_a_320_, v_a_321_, v_a_322_, v_a_323_, v_a_324_, v_a_325_);
lean_dec(v_a_325_);
lean_dec_ref(v_a_324_);
lean_dec(v_a_323_);
lean_dec_ref(v_a_322_);
lean_dec(v_a_321_);
lean_dec(v_a_320_);
lean_dec(v_fvarId_319_);
return v_res_327_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0(lean_object* v_00_u03b4_328_, lean_object* v_t_329_, lean_object* v_k_330_){
_start:
{
lean_object* v___x_331_; 
v___x_331_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(v_t_329_, v_k_330_);
return v___x_331_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___boxed(lean_object* v_00_u03b4_332_, lean_object* v_t_333_, lean_object* v_k_334_){
_start:
{
lean_object* v_res_335_; 
v_res_335_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0(v_00_u03b4_332_, v_t_333_, v_k_334_);
lean_dec(v_k_334_);
lean_dec(v_t_333_);
return v_res_335_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg(lean_object* v_arg_336_, lean_object* v_a_337_){
_start:
{
if (lean_obj_tag(v_arg_336_) == 1)
{
lean_object* v_fvarId_339_; lean_object* v___x_340_; 
v_fvarId_339_ = lean_ctor_get(v_arg_336_, 0);
v___x_340_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_339_, v_a_337_);
return v___x_340_;
}
else
{
lean_object* v___x_341_; lean_object* v___x_342_; 
v___x_341_ = lean_box(0);
v___x_342_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_342_, 0, v___x_341_);
return v___x_342_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg___boxed(lean_object* v_arg_343_, lean_object* v_a_344_, lean_object* v_a_345_){
_start:
{
lean_object* v_res_346_; 
v_res_346_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg(v_arg_343_, v_a_344_);
lean_dec(v_a_344_);
lean_dec(v_arg_343_);
return v_res_346_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg(lean_object* v_arg_347_, lean_object* v_a_348_, lean_object* v_a_349_, lean_object* v_a_350_, lean_object* v_a_351_, lean_object* v_a_352_, lean_object* v_a_353_){
_start:
{
lean_object* v___x_355_; 
v___x_355_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg(v_arg_347_, v_a_349_);
return v___x_355_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___boxed(lean_object* v_arg_356_, lean_object* v_a_357_, lean_object* v_a_358_, lean_object* v_a_359_, lean_object* v_a_360_, lean_object* v_a_361_, lean_object* v_a_362_, lean_object* v_a_363_){
_start:
{
lean_object* v_res_364_; 
v_res_364_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg(v_arg_356_, v_a_357_, v_a_358_, v_a_359_, v_a_360_, v_a_361_, v_a_362_);
lean_dec(v_a_362_);
lean_dec_ref(v_a_361_);
lean_dec(v_a_360_);
lean_dec_ref(v_a_359_);
lean_dec(v_a_358_);
lean_dec(v_a_357_);
lean_dec(v_arg_356_);
return v_res_364_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(lean_object* v_fvarId_365_, lean_object* v_type_366_, lean_object* v_parent_367_, lean_object* v_a_368_){
_start:
{
uint8_t v___x_370_; 
v___x_370_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarType(v_type_366_);
if (v___x_370_ == 0)
{
lean_object* v___x_371_; lean_object* v_derived_372_; lean_object* v___x_373_; 
v___x_371_ = lean_st_ref_get(v_a_368_);
v_derived_372_ = lean_ctor_get(v___x_371_, 0);
lean_inc(v_derived_372_);
lean_dec(v___x_371_);
v___x_373_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep_spec__0___redArg(v_derived_372_, v_parent_367_);
lean_dec(v_derived_372_);
if (lean_obj_tag(v___x_373_) == 1)
{
lean_object* v_val_374_; lean_object* v___x_376_; uint8_t v_isShared_377_; uint8_t v_isSharedCheck_398_; 
v_val_374_ = lean_ctor_get(v___x_373_, 0);
v_isSharedCheck_398_ = !lean_is_exclusive(v___x_373_);
if (v_isSharedCheck_398_ == 0)
{
v___x_376_ = v___x_373_;
v_isShared_377_ = v_isSharedCheck_398_;
goto v_resetjp_375_;
}
else
{
lean_inc(v_val_374_);
lean_dec(v___x_373_);
v___x_376_ = lean_box(0);
v_isShared_377_ = v_isSharedCheck_398_;
goto v_resetjp_375_;
}
v_resetjp_375_:
{
lean_object* v___x_378_; lean_object* v_derived_379_; lean_object* v_kept_380_; lean_object* v_left_381_; uint8_t v_guessed_382_; uint8_t v_allocs_383_; lean_object* v_closed_384_; lean_object* v___x_386_; uint8_t v_isShared_387_; uint8_t v_isSharedCheck_397_; 
v___x_378_ = lean_st_ref_take(v_a_368_);
v_derived_379_ = lean_ctor_get(v___x_378_, 0);
v_kept_380_ = lean_ctor_get(v___x_378_, 1);
v_left_381_ = lean_ctor_get(v___x_378_, 2);
v_guessed_382_ = lean_ctor_get_uint8(v___x_378_, sizeof(void*)*4);
v_allocs_383_ = lean_ctor_get_uint8(v___x_378_, sizeof(void*)*4 + 1);
v_closed_384_ = lean_ctor_get(v___x_378_, 3);
v_isSharedCheck_397_ = !lean_is_exclusive(v___x_378_);
if (v_isSharedCheck_397_ == 0)
{
v___x_386_ = v___x_378_;
v_isShared_387_ = v_isSharedCheck_397_;
goto v_resetjp_385_;
}
else
{
lean_inc(v_closed_384_);
lean_inc(v_left_381_);
lean_inc(v_kept_380_);
lean_inc(v_derived_379_);
lean_dec(v___x_378_);
v___x_386_ = lean_box(0);
v_isShared_387_ = v_isSharedCheck_397_;
goto v_resetjp_385_;
}
v_resetjp_385_:
{
lean_object* v___x_388_; lean_object* v___x_389_; lean_object* v___x_391_; 
v___x_388_ = lean_box(0);
v___x_389_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(v_fvarId_365_, v_val_374_, v_derived_379_);
if (v_isShared_387_ == 0)
{
lean_ctor_set(v___x_386_, 0, v___x_389_);
v___x_391_ = v___x_386_;
goto v_reusejp_390_;
}
else
{
lean_object* v_reuseFailAlloc_396_; 
v_reuseFailAlloc_396_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_396_, 0, v___x_389_);
lean_ctor_set(v_reuseFailAlloc_396_, 1, v_kept_380_);
lean_ctor_set(v_reuseFailAlloc_396_, 2, v_left_381_);
lean_ctor_set(v_reuseFailAlloc_396_, 3, v_closed_384_);
lean_ctor_set_uint8(v_reuseFailAlloc_396_, sizeof(void*)*4, v_guessed_382_);
lean_ctor_set_uint8(v_reuseFailAlloc_396_, sizeof(void*)*4 + 1, v_allocs_383_);
v___x_391_ = v_reuseFailAlloc_396_;
goto v_reusejp_390_;
}
v_reusejp_390_:
{
lean_object* v___x_392_; lean_object* v___x_394_; 
v___x_392_ = lean_st_ref_put(v_a_368_, v___x_391_);
if (v_isShared_377_ == 0)
{
lean_ctor_set_tag(v___x_376_, 0);
lean_ctor_set(v___x_376_, 0, v___x_388_);
v___x_394_ = v___x_376_;
goto v_reusejp_393_;
}
else
{
lean_object* v_reuseFailAlloc_395_; 
v_reuseFailAlloc_395_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_395_, 0, v___x_388_);
v___x_394_ = v_reuseFailAlloc_395_;
goto v_reusejp_393_;
}
v_reusejp_393_:
{
return v___x_394_;
}
}
}
}
}
else
{
lean_object* v___x_399_; lean_object* v___x_400_; 
lean_dec(v___x_373_);
lean_dec(v_fvarId_365_);
v___x_399_ = lean_box(0);
v___x_400_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_400_, 0, v___x_399_);
return v___x_400_;
}
}
else
{
lean_object* v___x_401_; lean_object* v___x_402_; 
lean_dec(v_fvarId_365_);
v___x_401_ = lean_box(0);
v___x_402_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_402_, 0, v___x_401_);
return v___x_402_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg___boxed(lean_object* v_fvarId_403_, lean_object* v_type_404_, lean_object* v_parent_405_, lean_object* v_a_406_, lean_object* v_a_407_){
_start:
{
lean_object* v_res_408_; 
v_res_408_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(v_fvarId_403_, v_type_404_, v_parent_405_, v_a_406_);
lean_dec(v_a_406_);
lean_dec(v_parent_405_);
return v_res_408_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive(lean_object* v_fvarId_409_, lean_object* v_type_410_, lean_object* v_parent_411_, lean_object* v_a_412_, lean_object* v_a_413_, lean_object* v_a_414_, lean_object* v_a_415_, lean_object* v_a_416_, lean_object* v_a_417_){
_start:
{
lean_object* v___x_419_; 
v___x_419_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(v_fvarId_409_, v_type_410_, v_parent_411_, v_a_413_);
return v___x_419_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___boxed(lean_object* v_fvarId_420_, lean_object* v_type_421_, lean_object* v_parent_422_, lean_object* v_a_423_, lean_object* v_a_424_, lean_object* v_a_425_, lean_object* v_a_426_, lean_object* v_a_427_, lean_object* v_a_428_, lean_object* v_a_429_){
_start:
{
lean_object* v_res_430_; 
v_res_430_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive(v_fvarId_420_, v_type_421_, v_parent_422_, v_a_423_, v_a_424_, v_a_425_, v_a_426_, v_a_427_, v_a_428_);
lean_dec(v_a_428_);
lean_dec_ref(v_a_427_);
lean_dec(v_a_426_);
lean_dec_ref(v_a_425_);
lean_dec(v_a_424_);
lean_dec(v_a_423_);
lean_dec(v_parent_422_);
return v_res_430_;
}
}
LEAN_EXPORT uint8_t l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(lean_object* v_k_431_, lean_object* v_t_432_){
_start:
{
if (lean_obj_tag(v_t_432_) == 0)
{
lean_object* v_k_433_; lean_object* v_l_434_; lean_object* v_r_435_; uint8_t v___x_436_; 
v_k_433_ = lean_ctor_get(v_t_432_, 1);
v_l_434_ = lean_ctor_get(v_t_432_, 3);
v_r_435_ = lean_ctor_get(v_t_432_, 4);
v___x_436_ = l___private_Lean_Data_Name_0__Lean_Name_quickCmpImpl(v_k_431_, v_k_433_);
switch(v___x_436_)
{
case 0:
{
v_t_432_ = v_l_434_;
goto _start;
}
case 1:
{
uint8_t v___x_438_; 
v___x_438_ = 1;
return v___x_438_;
}
default: 
{
v_t_432_ = v_r_435_;
goto _start;
}
}
}
else
{
uint8_t v___x_440_; 
v___x_440_ = 0;
return v___x_440_;
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg___boxed(lean_object* v_k_441_, lean_object* v_t_442_){
_start:
{
uint8_t v_res_443_; lean_object* v_r_444_; 
v_res_443_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_k_441_, v_t_442_);
lean_dec(v_t_442_);
lean_dec(v_k_441_);
v_r_444_ = lean_box(v_res_443_);
return v_r_444_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1(lean_object* v_val_445_, lean_object* v_as_446_, size_t v_i_447_, size_t v_stop_448_){
_start:
{
uint8_t v___x_453_; 
v___x_453_ = lean_usize_dec_eq(v_i_447_, v_stop_448_);
if (v___x_453_ == 0)
{
lean_object* v___x_454_; 
v___x_454_ = lean_array_uget_borrowed(v_as_446_, v_i_447_);
if (lean_obj_tag(v___x_454_) == 1)
{
lean_object* v_fvarId_455_; lean_object* v_closed_456_; uint8_t v___x_457_; 
v_fvarId_455_ = lean_ctor_get(v___x_454_, 0);
v_closed_456_ = lean_ctor_get(v_val_445_, 3);
v___x_457_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_fvarId_455_, v_closed_456_);
if (v___x_457_ == 0)
{
uint8_t v___x_458_; 
v___x_458_ = 1;
return v___x_458_;
}
else
{
goto v___jp_449_;
}
}
else
{
goto v___jp_449_;
}
}
else
{
uint8_t v___x_459_; 
v___x_459_ = 0;
return v___x_459_;
}
v___jp_449_:
{
size_t v___x_450_; size_t v___x_451_; 
v___x_450_ = ((size_t)1ULL);
v___x_451_ = lean_usize_add(v_i_447_, v___x_450_);
v_i_447_ = v___x_451_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1___boxed(lean_object* v_val_460_, lean_object* v_as_461_, lean_object* v_i_462_, lean_object* v_stop_463_){
_start:
{
size_t v_i_boxed_464_; size_t v_stop_boxed_465_; uint8_t v_res_466_; lean_object* v_r_467_; 
v_i_boxed_464_ = lean_unbox_usize(v_i_462_);
lean_dec(v_i_462_);
v_stop_boxed_465_ = lean_unbox_usize(v_stop_463_);
lean_dec(v_stop_463_);
v_res_466_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1(v_val_460_, v_as_461_, v_i_boxed_464_, v_stop_boxed_465_);
lean_dec_ref(v_as_461_);
lean_dec_ref(v_val_460_);
v_r_467_ = lean_box(v_res_466_);
return v_r_467_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg(lean_object* v_decl_468_, lean_object* v_ctor_469_, lean_object* v_args_470_, lean_object* v_a_471_){
_start:
{
lean_object* v___x_473_; lean_object* v___x_496_; lean_object* v___x_497_; uint8_t v___x_498_; 
v___x_473_ = lean_st_ref_get(v_a_471_);
v___x_496_ = lean_unsigned_to_nat(0u);
v___x_497_ = lean_array_get_size(v_args_470_);
v___x_498_ = lean_nat_dec_lt(v___x_496_, v___x_497_);
if (v___x_498_ == 0)
{
goto v___jp_477_;
}
else
{
if (v___x_498_ == 0)
{
goto v___jp_477_;
}
else
{
size_t v___x_499_; size_t v___x_500_; uint8_t v___x_501_; 
v___x_499_ = ((size_t)0ULL);
v___x_500_ = lean_usize_of_nat(v___x_497_);
v___x_501_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__1(v___x_473_, v_args_470_, v___x_499_, v___x_500_);
if (v___x_501_ == 0)
{
goto v___jp_477_;
}
else
{
lean_object* v_numFields_502_; uint8_t v___x_503_; 
v_numFields_502_ = lean_ctor_get(v_ctor_469_, 4);
v___x_503_ = lean_nat_dec_lt(v___x_496_, v_numFields_502_);
if (v___x_503_ == 0)
{
lean_dec(v___x_473_);
lean_dec_ref(v_decl_468_);
goto v___jp_474_;
}
else
{
lean_object* v_fvarId_504_; lean_object* v_type_505_; uint8_t v___x_506_; 
v_fvarId_504_ = lean_ctor_get(v_decl_468_, 0);
lean_inc(v_fvarId_504_);
v_type_505_ = lean_ctor_get(v_decl_468_, 2);
lean_inc_ref(v_type_505_);
lean_dec_ref(v_decl_468_);
v___x_506_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarType(v_type_505_);
if (v___x_506_ == 0)
{
lean_object* v_derived_507_; lean_object* v_kept_508_; lean_object* v_left_509_; uint8_t v_guessed_510_; uint8_t v_allocs_511_; lean_object* v_closed_512_; lean_object* v___x_514_; uint8_t v_isShared_515_; uint8_t v_isSharedCheck_526_; 
v_derived_507_ = lean_ctor_get(v___x_473_, 0);
v_kept_508_ = lean_ctor_get(v___x_473_, 1);
v_left_509_ = lean_ctor_get(v___x_473_, 2);
v_guessed_510_ = lean_ctor_get_uint8(v___x_473_, sizeof(void*)*4);
v_allocs_511_ = lean_ctor_get_uint8(v___x_473_, sizeof(void*)*4 + 1);
v_closed_512_ = lean_ctor_get(v___x_473_, 3);
v_isSharedCheck_526_ = !lean_is_exclusive(v___x_473_);
if (v_isSharedCheck_526_ == 0)
{
v___x_514_ = v___x_473_;
v_isShared_515_ = v_isSharedCheck_526_;
goto v_resetjp_513_;
}
else
{
lean_inc(v_closed_512_);
lean_inc(v_left_509_);
lean_inc(v_kept_508_);
lean_inc(v_derived_507_);
lean_dec(v___x_473_);
v___x_514_ = lean_box(0);
v_isShared_515_ = v_isSharedCheck_526_;
goto v_resetjp_513_;
}
v_resetjp_513_:
{
lean_object* v___x_516_; lean_object* v___x_517_; lean_object* v___x_518_; lean_object* v___x_519_; lean_object* v___x_521_; 
v___x_516_ = lean_array_get_size(v_kept_508_);
v___x_517_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(v_fvarId_504_, v___x_516_, v_derived_507_);
v___x_518_ = lean_box(v___x_506_);
v___x_519_ = lean_array_push(v_kept_508_, v___x_518_);
if (v_isShared_515_ == 0)
{
lean_ctor_set(v___x_514_, 1, v___x_519_);
lean_ctor_set(v___x_514_, 0, v___x_517_);
v___x_521_ = v___x_514_;
goto v_reusejp_520_;
}
else
{
lean_object* v_reuseFailAlloc_525_; 
v_reuseFailAlloc_525_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_525_, 0, v___x_517_);
lean_ctor_set(v_reuseFailAlloc_525_, 1, v___x_519_);
lean_ctor_set(v_reuseFailAlloc_525_, 2, v_left_509_);
lean_ctor_set(v_reuseFailAlloc_525_, 3, v_closed_512_);
lean_ctor_set_uint8(v_reuseFailAlloc_525_, sizeof(void*)*4, v_guessed_510_);
lean_ctor_set_uint8(v_reuseFailAlloc_525_, sizeof(void*)*4 + 1, v_allocs_511_);
v___x_521_ = v_reuseFailAlloc_525_;
goto v_reusejp_520_;
}
v_reusejp_520_:
{
lean_object* v___x_522_; lean_object* v___x_523_; lean_object* v___x_524_; 
v___x_522_ = lean_box(0);
v___x_523_ = lean_st_ref_swap(v_a_471_, v___x_521_);
lean_dec(v___x_523_);
v___x_524_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_524_, 0, v___x_522_);
return v___x_524_;
}
}
}
else
{
lean_dec(v_fvarId_504_);
lean_dec(v___x_473_);
goto v___jp_474_;
}
}
}
}
}
v___jp_474_:
{
lean_object* v___x_475_; lean_object* v___x_476_; 
v___x_475_ = lean_box(0);
v___x_476_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_476_, 0, v___x_475_);
return v___x_476_;
}
v___jp_477_:
{
lean_object* v_derived_478_; lean_object* v_kept_479_; lean_object* v_left_480_; uint8_t v_guessed_481_; uint8_t v_allocs_482_; lean_object* v_closed_483_; lean_object* v___x_485_; uint8_t v_isShared_486_; uint8_t v_isSharedCheck_495_; 
v_derived_478_ = lean_ctor_get(v___x_473_, 0);
v_kept_479_ = lean_ctor_get(v___x_473_, 1);
v_left_480_ = lean_ctor_get(v___x_473_, 2);
v_guessed_481_ = lean_ctor_get_uint8(v___x_473_, sizeof(void*)*4);
v_allocs_482_ = lean_ctor_get_uint8(v___x_473_, sizeof(void*)*4 + 1);
v_closed_483_ = lean_ctor_get(v___x_473_, 3);
v_isSharedCheck_495_ = !lean_is_exclusive(v___x_473_);
if (v_isSharedCheck_495_ == 0)
{
v___x_485_ = v___x_473_;
v_isShared_486_ = v_isSharedCheck_495_;
goto v_resetjp_484_;
}
else
{
lean_inc(v_closed_483_);
lean_inc(v_left_480_);
lean_inc(v_kept_479_);
lean_inc(v_derived_478_);
lean_dec(v___x_473_);
v___x_485_ = lean_box(0);
v_isShared_486_ = v_isSharedCheck_495_;
goto v_resetjp_484_;
}
v_resetjp_484_:
{
lean_object* v_fvarId_487_; lean_object* v___x_488_; lean_object* v___x_490_; 
v_fvarId_487_ = lean_ctor_get(v_decl_468_, 0);
lean_inc(v_fvarId_487_);
lean_dec_ref(v_decl_468_);
v___x_488_ = l_Lean_FVarIdSet_insert(v_closed_483_, v_fvarId_487_);
if (v_isShared_486_ == 0)
{
lean_ctor_set(v___x_485_, 3, v___x_488_);
v___x_490_ = v___x_485_;
goto v_reusejp_489_;
}
else
{
lean_object* v_reuseFailAlloc_494_; 
v_reuseFailAlloc_494_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_494_, 0, v_derived_478_);
lean_ctor_set(v_reuseFailAlloc_494_, 1, v_kept_479_);
lean_ctor_set(v_reuseFailAlloc_494_, 2, v_left_480_);
lean_ctor_set(v_reuseFailAlloc_494_, 3, v___x_488_);
lean_ctor_set_uint8(v_reuseFailAlloc_494_, sizeof(void*)*4, v_guessed_481_);
lean_ctor_set_uint8(v_reuseFailAlloc_494_, sizeof(void*)*4 + 1, v_allocs_482_);
v___x_490_ = v_reuseFailAlloc_494_;
goto v_reusejp_489_;
}
v_reusejp_489_:
{
lean_object* v___x_491_; lean_object* v___x_492_; lean_object* v___x_493_; 
v___x_491_ = lean_box(0);
v___x_492_ = lean_st_ref_swap(v_a_471_, v___x_490_);
lean_dec(v___x_492_);
v___x_493_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_493_, 0, v___x_491_);
return v___x_493_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg___boxed(lean_object* v_decl_527_, lean_object* v_ctor_528_, lean_object* v_args_529_, lean_object* v_a_530_, lean_object* v_a_531_){
_start:
{
lean_object* v_res_532_; 
v_res_532_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg(v_decl_527_, v_ctor_528_, v_args_529_, v_a_530_);
lean_dec(v_a_530_);
lean_dec_ref(v_args_529_);
lean_dec_ref(v_ctor_528_);
return v_res_532_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc(lean_object* v_decl_533_, lean_object* v_ctor_534_, lean_object* v_args_535_, lean_object* v_a_536_, lean_object* v_a_537_, lean_object* v_a_538_, lean_object* v_a_539_, lean_object* v_a_540_, lean_object* v_a_541_){
_start:
{
lean_object* v___x_543_; 
v___x_543_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg(v_decl_533_, v_ctor_534_, v_args_535_, v_a_537_);
return v___x_543_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___boxed(lean_object* v_decl_544_, lean_object* v_ctor_545_, lean_object* v_args_546_, lean_object* v_a_547_, lean_object* v_a_548_, lean_object* v_a_549_, lean_object* v_a_550_, lean_object* v_a_551_, lean_object* v_a_552_, lean_object* v_a_553_){
_start:
{
lean_object* v_res_554_; 
v_res_554_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc(v_decl_544_, v_ctor_545_, v_args_546_, v_a_547_, v_a_548_, v_a_549_, v_a_550_, v_a_551_, v_a_552_);
lean_dec(v_a_552_);
lean_dec_ref(v_a_551_);
lean_dec(v_a_550_);
lean_dec_ref(v_a_549_);
lean_dec(v_a_548_);
lean_dec(v_a_547_);
lean_dec_ref(v_args_546_);
lean_dec_ref(v_ctor_545_);
return v_res_554_;
}
}
LEAN_EXPORT uint8_t l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0(lean_object* v_00_u03b2_555_, lean_object* v_k_556_, lean_object* v_t_557_){
_start:
{
uint8_t v___x_558_; 
v___x_558_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_k_556_, v_t_557_);
return v___x_558_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___boxed(lean_object* v_00_u03b2_559_, lean_object* v_k_560_, lean_object* v_t_561_){
_start:
{
uint8_t v_res_562_; lean_object* v_r_563_; 
v_res_562_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0(v_00_u03b2_559_, v_k_560_, v_t_561_);
lean_dec(v_t_561_);
lean_dec(v_k_560_);
v_r_563_ = lean_box(v_res_562_);
return v_r_563_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(lean_object* v_as_564_, size_t v_i_565_, size_t v_stop_566_, lean_object* v_b_567_, lean_object* v___y_568_){
_start:
{
uint8_t v___x_570_; 
v___x_570_ = lean_usize_dec_eq(v_i_565_, v_stop_566_);
if (v___x_570_ == 0)
{
lean_object* v___x_571_; lean_object* v___x_572_; 
v___x_571_ = lean_array_uget_borrowed(v_as_564_, v_i_565_);
v___x_572_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keepArg___redArg(v___x_571_, v___y_568_);
if (lean_obj_tag(v___x_572_) == 0)
{
lean_object* v_a_573_; size_t v___x_574_; size_t v___x_575_; 
v_a_573_ = lean_ctor_get(v___x_572_, 0);
lean_inc(v_a_573_);
lean_dec_ref_known(v___x_572_, 1);
v___x_574_ = ((size_t)1ULL);
v___x_575_ = lean_usize_add(v_i_565_, v___x_574_);
v_i_565_ = v___x_575_;
v_b_567_ = v_a_573_;
goto _start;
}
else
{
return v___x_572_;
}
}
else
{
lean_object* v___x_577_; 
v___x_577_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_577_, 0, v_b_567_);
return v___x_577_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg___boxed(lean_object* v_as_578_, lean_object* v_i_579_, lean_object* v_stop_580_, lean_object* v_b_581_, lean_object* v___y_582_, lean_object* v___y_583_){
_start:
{
size_t v_i_boxed_584_; size_t v_stop_boxed_585_; lean_object* v_res_586_; 
v_i_boxed_584_ = lean_unbox_usize(v_i_579_);
lean_dec(v_i_579_);
v_stop_boxed_585_ = lean_unbox_usize(v_stop_580_);
lean_dec(v_stop_580_);
v_res_586_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(v_as_578_, v_i_boxed_584_, v_stop_boxed_585_, v_b_581_, v___y_582_);
lean_dec(v___y_582_);
lean_dec_ref(v_as_578_);
return v_res_586_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg(lean_object* v_upperBound_587_, lean_object* v_args_588_, lean_object* v_declName_589_, lean_object* v_a_590_, lean_object* v_b_591_, lean_object* v___y_592_, lean_object* v___y_593_, lean_object* v___y_594_, lean_object* v___y_595_){
_start:
{
lean_object* v_a_598_; uint8_t v___x_602_; 
v___x_602_ = lean_nat_dec_lt(v_a_590_, v_upperBound_587_);
if (v___x_602_ == 0)
{
lean_object* v___x_603_; 
lean_dec(v_a_590_);
lean_dec(v_declName_589_);
v___x_603_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_603_, 0, v_b_591_);
return v___x_603_;
}
else
{
lean_object* v___x_604_; lean_object* v___x_605_; 
v___x_604_ = lean_box(0);
v___x_605_ = lean_array_fget_borrowed(v_args_588_, v_a_590_);
if (lean_obj_tag(v___x_605_) == 1)
{
lean_object* v_fvarId_606_; lean_object* v___x_607_; lean_object* v_derived_608_; uint8_t v___x_609_; 
v_fvarId_606_ = lean_ctor_get(v___x_605_, 0);
v___x_607_ = lean_st_ref_get(v___y_593_);
v_derived_608_ = lean_ctor_get(v___x_607_, 0);
lean_inc(v_derived_608_);
lean_dec(v___x_607_);
v___x_609_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_fvarId_606_, v_derived_608_);
lean_dec(v_derived_608_);
if (v___x_609_ == 0)
{
v_a_598_ = v___x_604_;
goto v___jp_597_;
}
else
{
lean_object* v___x_610_; 
lean_inc(v_a_590_);
lean_inc(v_declName_589_);
v___x_610_ = l_Lean_Compiler_LCNF_Uniqueness_lendsAt(v___y_592_, v_declName_589_, v_a_590_, v___y_594_, v___y_595_);
if (lean_obj_tag(v___x_610_) == 0)
{
lean_object* v_a_611_; uint8_t v___x_612_; 
v_a_611_ = lean_ctor_get(v___x_610_, 0);
lean_inc(v_a_611_);
lean_dec_ref_known(v___x_610_, 1);
v___x_612_ = lean_unbox(v_a_611_);
lean_dec(v_a_611_);
if (v___x_612_ == 0)
{
lean_object* v___x_613_; 
v___x_613_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_606_, v___y_593_);
if (lean_obj_tag(v___x_613_) == 0)
{
lean_dec_ref_known(v___x_613_, 1);
v_a_598_ = v___x_604_;
goto v___jp_597_;
}
else
{
lean_dec(v_a_590_);
lean_dec(v_declName_589_);
return v___x_613_;
}
}
else
{
v_a_598_ = v___x_604_;
goto v___jp_597_;
}
}
else
{
lean_object* v_a_614_; lean_object* v___x_616_; uint8_t v_isShared_617_; uint8_t v_isSharedCheck_621_; 
lean_dec(v_a_590_);
lean_dec(v_declName_589_);
v_a_614_ = lean_ctor_get(v___x_610_, 0);
v_isSharedCheck_621_ = !lean_is_exclusive(v___x_610_);
if (v_isSharedCheck_621_ == 0)
{
v___x_616_ = v___x_610_;
v_isShared_617_ = v_isSharedCheck_621_;
goto v_resetjp_615_;
}
else
{
lean_inc(v_a_614_);
lean_dec(v___x_610_);
v___x_616_ = lean_box(0);
v_isShared_617_ = v_isSharedCheck_621_;
goto v_resetjp_615_;
}
v_resetjp_615_:
{
lean_object* v___x_619_; 
if (v_isShared_617_ == 0)
{
v___x_619_ = v___x_616_;
goto v_reusejp_618_;
}
else
{
lean_object* v_reuseFailAlloc_620_; 
v_reuseFailAlloc_620_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_620_, 0, v_a_614_);
v___x_619_ = v_reuseFailAlloc_620_;
goto v_reusejp_618_;
}
v_reusejp_618_:
{
return v___x_619_;
}
}
}
}
}
else
{
v_a_598_ = v___x_604_;
goto v___jp_597_;
}
}
v___jp_597_:
{
lean_object* v___x_599_; lean_object* v___x_600_; 
v___x_599_ = lean_unsigned_to_nat(1u);
v___x_600_ = lean_nat_add(v_a_590_, v___x_599_);
lean_dec(v_a_590_);
v_a_590_ = v___x_600_;
v_b_591_ = v_a_598_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg___boxed(lean_object* v_upperBound_622_, lean_object* v_args_623_, lean_object* v_declName_624_, lean_object* v_a_625_, lean_object* v_b_626_, lean_object* v___y_627_, lean_object* v___y_628_, lean_object* v___y_629_, lean_object* v___y_630_, lean_object* v___y_631_){
_start:
{
lean_object* v_res_632_; 
v_res_632_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg(v_upperBound_622_, v_args_623_, v_declName_624_, v_a_625_, v_b_626_, v___y_627_, v___y_628_, v___y_629_, v___y_630_);
lean_dec(v___y_630_);
lean_dec_ref(v___y_629_);
lean_dec(v___y_628_);
lean_dec(v___y_627_);
lean_dec_ref(v_args_623_);
lean_dec(v_upperBound_622_);
return v_res_632_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3(lean_object* v_val_633_, uint8_t v___x_634_, lean_object* v_as_635_, size_t v_i_636_, size_t v_stop_637_){
_start:
{
uint8_t v___x_638_; 
v___x_638_ = lean_usize_dec_eq(v_i_636_, v_stop_637_);
if (v___x_638_ == 0)
{
uint8_t v___x_639_; uint8_t v___y_641_; lean_object* v___x_645_; 
v___x_639_ = 1;
v___x_645_ = lean_array_uget_borrowed(v_as_635_, v_i_636_);
if (lean_obj_tag(v___x_645_) == 1)
{
lean_object* v_fvarId_646_; lean_object* v_derived_647_; uint8_t v___x_648_; 
v_fvarId_646_ = lean_ctor_get(v___x_645_, 0);
v_derived_647_ = lean_ctor_get(v_val_633_, 0);
v___x_648_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_fvarId_646_, v_derived_647_);
v___y_641_ = v___x_648_;
goto v___jp_640_;
}
else
{
v___y_641_ = v___x_634_;
goto v___jp_640_;
}
v___jp_640_:
{
if (v___y_641_ == 0)
{
size_t v___x_642_; size_t v___x_643_; 
v___x_642_ = ((size_t)1ULL);
v___x_643_ = lean_usize_add(v_i_636_, v___x_642_);
v_i_636_ = v___x_643_;
goto _start;
}
else
{
return v___x_639_;
}
}
}
else
{
uint8_t v___x_649_; 
v___x_649_ = 0;
return v___x_649_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3___boxed(lean_object* v_val_650_, lean_object* v___x_651_, lean_object* v_as_652_, lean_object* v_i_653_, lean_object* v_stop_654_){
_start:
{
uint8_t v___x_24769__boxed_655_; size_t v_i_boxed_656_; size_t v_stop_boxed_657_; uint8_t v_res_658_; lean_object* v_r_659_; 
v___x_24769__boxed_655_ = lean_unbox(v___x_651_);
v_i_boxed_656_ = lean_unbox_usize(v_i_653_);
lean_dec(v_i_653_);
v_stop_boxed_657_ = lean_unbox_usize(v_stop_654_);
lean_dec(v_stop_654_);
v_res_658_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3(v_val_650_, v___x_24769__boxed_655_, v_as_652_, v_i_boxed_656_, v_stop_boxed_657_);
lean_dec_ref(v_as_652_);
lean_dec_ref(v_val_650_);
v_r_659_ = lean_box(v_res_658_);
return v_r_659_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg(lean_object* v_upperBound_660_, lean_object* v_args_661_, lean_object* v_val_662_, lean_object* v_decl_663_, lean_object* v_a_664_, lean_object* v_b_665_, lean_object* v___y_666_){
_start:
{
lean_object* v_a_669_; uint8_t v___x_673_; 
v___x_673_ = lean_nat_dec_lt(v_a_664_, v_upperBound_660_);
if (v___x_673_ == 0)
{
lean_object* v___x_674_; 
lean_dec(v_a_664_);
lean_dec_ref(v_decl_663_);
v___x_674_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_674_, 0, v_b_665_);
return v___x_674_;
}
else
{
lean_object* v___x_675_; lean_object* v___x_676_; 
v___x_675_ = lean_box(0);
v___x_676_ = lean_array_fget_borrowed(v_args_661_, v_a_664_);
if (lean_obj_tag(v___x_676_) == 1)
{
lean_object* v_fvarId_677_; lean_object* v_params_680_; lean_object* v_borrowed_681_; lean_object* v_result_682_; lean_object* v___y_692_; lean_object* v___x_698_; uint8_t v___x_699_; 
v_fvarId_677_ = lean_ctor_get(v___x_676_, 0);
v_params_680_ = lean_ctor_get(v_val_662_, 0);
v_borrowed_681_ = lean_ctor_get(v_val_662_, 2);
v_result_682_ = lean_ctor_get(v_val_662_, 3);
v___x_698_ = lean_array_get_size(v_params_680_);
v___x_699_ = lean_nat_dec_lt(v_a_664_, v___x_698_);
if (v___x_699_ == 0)
{
lean_object* v___x_700_; 
v___x_700_ = lean_box(0);
v___y_692_ = v___x_700_;
goto v___jp_691_;
}
else
{
lean_object* v___x_701_; 
v___x_701_ = lean_array_fget_borrowed(v_params_680_, v_a_664_);
v___y_692_ = v___x_701_;
goto v___jp_691_;
}
v___jp_678_:
{
lean_object* v___x_679_; 
v___x_679_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_677_, v___y_666_);
if (lean_obj_tag(v___x_679_) == 0)
{
lean_dec_ref_known(v___x_679_, 1);
v_a_669_ = v___x_675_;
goto v___jp_668_;
}
else
{
lean_dec(v_a_664_);
lean_dec_ref(v_decl_663_);
return v___x_679_;
}
}
v___jp_683_:
{
lean_object* v___x_684_; lean_object* v_derived_685_; uint8_t v___x_686_; 
v___x_684_ = lean_st_ref_get(v___y_666_);
v_derived_685_ = lean_ctor_get(v___x_684_, 0);
lean_inc(v_derived_685_);
lean_dec(v___x_684_);
v___x_686_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_fvarId_677_, v_derived_685_);
lean_dec(v_derived_685_);
if (v___x_686_ == 0)
{
v_a_669_ = v___x_675_;
goto v___jp_668_;
}
else
{
lean_object* v___x_687_; uint8_t v___x_688_; 
v___x_687_ = lean_array_get_size(v_borrowed_681_);
v___x_688_ = lean_nat_dec_lt(v_a_664_, v___x_687_);
if (v___x_688_ == 0)
{
goto v___jp_678_;
}
else
{
lean_object* v___x_689_; uint8_t v___x_690_; 
v___x_689_ = lean_array_fget_borrowed(v_borrowed_681_, v_a_664_);
v___x_690_ = lean_unbox(v___x_689_);
if (v___x_690_ == 0)
{
goto v___jp_678_;
}
else
{
v_a_669_ = v___x_675_;
goto v___jp_668_;
}
}
}
}
v___jp_691_:
{
uint8_t v___x_693_; 
v___x_693_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(v_result_682_);
if (v___x_693_ == 0)
{
goto v___jp_683_;
}
else
{
uint8_t v___x_694_; 
v___x_694_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(v___y_692_);
if (v___x_694_ == 0)
{
goto v___jp_683_;
}
else
{
lean_object* v_fvarId_695_; lean_object* v_type_696_; lean_object* v___x_697_; 
v_fvarId_695_ = lean_ctor_get(v_decl_663_, 0);
v_type_696_ = lean_ctor_get(v_decl_663_, 2);
lean_inc_ref(v_type_696_);
lean_inc(v_fvarId_695_);
v___x_697_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(v_fvarId_695_, v_type_696_, v_fvarId_677_, v___y_666_);
if (lean_obj_tag(v___x_697_) == 0)
{
lean_dec_ref_known(v___x_697_, 1);
v_a_669_ = v___x_675_;
goto v___jp_668_;
}
else
{
lean_dec(v_a_664_);
lean_dec_ref(v_decl_663_);
return v___x_697_;
}
}
}
}
}
else
{
v_a_669_ = v___x_675_;
goto v___jp_668_;
}
}
v___jp_668_:
{
lean_object* v___x_670_; lean_object* v___x_671_; 
v___x_670_ = lean_unsigned_to_nat(1u);
v___x_671_ = lean_nat_add(v_a_664_, v___x_670_);
lean_dec(v_a_664_);
v_a_664_ = v___x_671_;
v_b_665_ = v_a_669_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg___boxed(lean_object* v_upperBound_702_, lean_object* v_args_703_, lean_object* v_val_704_, lean_object* v_decl_705_, lean_object* v_a_706_, lean_object* v_b_707_, lean_object* v___y_708_, lean_object* v___y_709_){
_start:
{
lean_object* v_res_710_; 
v_res_710_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg(v_upperBound_702_, v_args_703_, v_val_704_, v_decl_705_, v_a_706_, v_b_707_, v___y_708_);
lean_dec(v___y_708_);
lean_dec_ref(v_val_704_);
lean_dec_ref(v_args_703_);
lean_dec(v_upperBound_702_);
return v_res_710_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet(lean_object* v_decl_711_, lean_object* v_a_712_, lean_object* v_a_713_, lean_object* v_a_714_, lean_object* v_a_715_, lean_object* v_a_716_, lean_object* v_a_717_){
_start:
{
lean_object* v_value_719_; 
v_value_719_ = lean_ctor_get(v_decl_711_, 3);
lean_inc(v_value_719_);
switch(lean_obj_tag(v_value_719_))
{
case 0:
{
lean_object* v_fvarId_720_; lean_object* v___x_722_; uint8_t v_isShared_723_; uint8_t v_isSharedCheck_744_; 
v_fvarId_720_ = lean_ctor_get(v_decl_711_, 0);
lean_inc(v_fvarId_720_);
lean_dec_ref(v_decl_711_);
v_isSharedCheck_744_ = !lean_is_exclusive(v_value_719_);
if (v_isSharedCheck_744_ == 0)
{
lean_object* v_unused_745_; 
v_unused_745_ = lean_ctor_get(v_value_719_, 0);
lean_dec(v_unused_745_);
v___x_722_ = v_value_719_;
v_isShared_723_ = v_isSharedCheck_744_;
goto v_resetjp_721_;
}
else
{
lean_dec(v_value_719_);
v___x_722_ = lean_box(0);
v_isShared_723_ = v_isSharedCheck_744_;
goto v_resetjp_721_;
}
v_resetjp_721_:
{
lean_object* v___x_724_; lean_object* v_derived_725_; lean_object* v_kept_726_; lean_object* v_left_727_; uint8_t v_guessed_728_; uint8_t v_allocs_729_; lean_object* v_closed_730_; lean_object* v___x_732_; uint8_t v_isShared_733_; uint8_t v_isSharedCheck_743_; 
v___x_724_ = lean_st_ref_take(v_a_713_);
v_derived_725_ = lean_ctor_get(v___x_724_, 0);
v_kept_726_ = lean_ctor_get(v___x_724_, 1);
v_left_727_ = lean_ctor_get(v___x_724_, 2);
v_guessed_728_ = lean_ctor_get_uint8(v___x_724_, sizeof(void*)*4);
v_allocs_729_ = lean_ctor_get_uint8(v___x_724_, sizeof(void*)*4 + 1);
v_closed_730_ = lean_ctor_get(v___x_724_, 3);
v_isSharedCheck_743_ = !lean_is_exclusive(v___x_724_);
if (v_isSharedCheck_743_ == 0)
{
v___x_732_ = v___x_724_;
v_isShared_733_ = v_isSharedCheck_743_;
goto v_resetjp_731_;
}
else
{
lean_inc(v_closed_730_);
lean_inc(v_left_727_);
lean_inc(v_kept_726_);
lean_inc(v_derived_725_);
lean_dec(v___x_724_);
v___x_732_ = lean_box(0);
v_isShared_733_ = v_isSharedCheck_743_;
goto v_resetjp_731_;
}
v_resetjp_731_:
{
lean_object* v___x_734_; lean_object* v___x_735_; lean_object* v___x_737_; 
v___x_734_ = lean_box(0);
v___x_735_ = l_Lean_FVarIdSet_insert(v_closed_730_, v_fvarId_720_);
if (v_isShared_733_ == 0)
{
lean_ctor_set(v___x_732_, 3, v___x_735_);
v___x_737_ = v___x_732_;
goto v_reusejp_736_;
}
else
{
lean_object* v_reuseFailAlloc_742_; 
v_reuseFailAlloc_742_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_742_, 0, v_derived_725_);
lean_ctor_set(v_reuseFailAlloc_742_, 1, v_kept_726_);
lean_ctor_set(v_reuseFailAlloc_742_, 2, v_left_727_);
lean_ctor_set(v_reuseFailAlloc_742_, 3, v___x_735_);
lean_ctor_set_uint8(v_reuseFailAlloc_742_, sizeof(void*)*4, v_guessed_728_);
lean_ctor_set_uint8(v_reuseFailAlloc_742_, sizeof(void*)*4 + 1, v_allocs_729_);
v___x_737_ = v_reuseFailAlloc_742_;
goto v_reusejp_736_;
}
v_reusejp_736_:
{
lean_object* v___x_738_; lean_object* v___x_740_; 
v___x_738_ = lean_st_ref_put(v_a_713_, v___x_737_);
if (v_isShared_723_ == 0)
{
lean_ctor_set(v___x_722_, 0, v___x_734_);
v___x_740_ = v___x_722_;
goto v_reusejp_739_;
}
else
{
lean_object* v_reuseFailAlloc_741_; 
v_reuseFailAlloc_741_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_741_, 0, v___x_734_);
v___x_740_ = v_reuseFailAlloc_741_;
goto v_reusejp_739_;
}
v_reusejp_739_:
{
return v___x_740_;
}
}
}
}
}
case 1:
{
lean_object* v___x_746_; lean_object* v___x_747_; 
lean_dec_ref(v_decl_711_);
v___x_746_ = lean_box(0);
v___x_747_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_747_, 0, v___x_746_);
return v___x_747_;
}
case 2:
{
lean_object* v_fvarId_748_; lean_object* v_type_749_; lean_object* v_struct_750_; lean_object* v___x_751_; 
v_fvarId_748_ = lean_ctor_get(v_decl_711_, 0);
lean_inc(v_fvarId_748_);
v_type_749_ = lean_ctor_get(v_decl_711_, 2);
lean_inc_ref(v_type_749_);
lean_dec_ref(v_decl_711_);
v_struct_750_ = lean_ctor_get(v_value_719_, 2);
lean_inc(v_struct_750_);
lean_dec_ref_known(v_value_719_, 3);
v___x_751_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(v_fvarId_748_, v_type_749_, v_struct_750_, v_a_713_);
lean_dec(v_struct_750_);
return v___x_751_;
}
case 3:
{
lean_object* v_declName_752_; lean_object* v_args_753_; lean_object* v___y_755_; lean_object* v___y_756_; lean_object* v___y_757_; lean_object* v___y_758_; lean_object* v___y_759_; lean_object* v___y_760_; uint8_t v___y_774_; lean_object* v___y_775_; lean_object* v___y_776_; lean_object* v___y_777_; lean_object* v___y_778_; lean_object* v___y_779_; lean_object* v___y_780_; lean_object* v___x_819_; uint8_t v_allocs_823_; lean_object* v___y_825_; 
v_declName_752_ = lean_ctor_get(v_value_719_, 0);
lean_inc(v_declName_752_);
v_args_753_ = lean_ctor_get(v_value_719_, 2);
lean_inc_ref(v_args_753_);
lean_dec_ref_known(v_value_719_, 3);
v___x_819_ = lean_st_ref_get(v_a_713_);
v_allocs_823_ = lean_ctor_get_uint8(v___x_819_, sizeof(void*)*4 + 1);
if (v_allocs_823_ == 0)
{
lean_object* v___x_844_; lean_object* v___x_845_; uint8_t v___x_846_; 
v___x_844_ = lean_unsigned_to_nat(0u);
v___x_845_ = lean_array_get_size(v_args_753_);
v___x_846_ = lean_nat_dec_lt(v___x_844_, v___x_845_);
if (v___x_846_ == 0)
{
lean_dec(v___x_819_);
lean_dec_ref(v_args_753_);
lean_dec(v_declName_752_);
lean_dec_ref(v_decl_711_);
goto v___jp_820_;
}
else
{
if (v___x_846_ == 0)
{
lean_dec(v___x_819_);
lean_dec_ref(v_args_753_);
lean_dec(v_declName_752_);
lean_dec_ref(v_decl_711_);
goto v___jp_820_;
}
else
{
size_t v___x_847_; size_t v___x_848_; uint8_t v___x_849_; 
v___x_847_ = ((size_t)0ULL);
v___x_848_ = lean_usize_of_nat(v___x_845_);
v___x_849_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__3(v___x_819_, v_allocs_823_, v_args_753_, v___x_847_, v___x_848_);
lean_dec(v___x_819_);
if (v___x_849_ == 0)
{
lean_dec_ref(v_args_753_);
lean_dec(v_declName_752_);
lean_dec_ref(v_decl_711_);
goto v___jp_820_;
}
else
{
goto v___jp_829_;
}
}
}
}
else
{
lean_dec(v___x_819_);
goto v___jp_829_;
}
v___jp_754_:
{
lean_object* v___x_761_; lean_object* v___x_762_; lean_object* v___x_763_; lean_object* v___x_764_; 
v___x_761_ = lean_array_get_size(v_args_753_);
v___x_762_ = lean_unsigned_to_nat(0u);
v___x_763_ = lean_box(0);
v___x_764_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg(v___x_761_, v_args_753_, v_declName_752_, v___x_762_, v___x_763_, v___y_755_, v___y_756_, v___y_759_, v___y_760_);
lean_dec_ref(v_args_753_);
if (lean_obj_tag(v___x_764_) == 0)
{
lean_object* v___x_766_; uint8_t v_isShared_767_; uint8_t v_isSharedCheck_771_; 
v_isSharedCheck_771_ = !lean_is_exclusive(v___x_764_);
if (v_isSharedCheck_771_ == 0)
{
lean_object* v_unused_772_; 
v_unused_772_ = lean_ctor_get(v___x_764_, 0);
lean_dec(v_unused_772_);
v___x_766_ = v___x_764_;
v_isShared_767_ = v_isSharedCheck_771_;
goto v_resetjp_765_;
}
else
{
lean_dec(v___x_764_);
v___x_766_ = lean_box(0);
v_isShared_767_ = v_isSharedCheck_771_;
goto v_resetjp_765_;
}
v_resetjp_765_:
{
lean_object* v___x_769_; 
if (v_isShared_767_ == 0)
{
lean_ctor_set(v___x_766_, 0, v___x_763_);
v___x_769_ = v___x_766_;
goto v_reusejp_768_;
}
else
{
lean_object* v_reuseFailAlloc_770_; 
v_reuseFailAlloc_770_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_770_, 0, v___x_763_);
v___x_769_ = v_reuseFailAlloc_770_;
goto v_reusejp_768_;
}
v_reusejp_768_:
{
return v___x_769_;
}
}
}
else
{
return v___x_764_;
}
}
v___jp_773_:
{
lean_object* v___x_781_; 
lean_inc(v_declName_752_);
v___x_781_ = l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(v_declName_752_, v___y_779_, v___y_780_);
if (lean_obj_tag(v___x_781_) == 0)
{
lean_object* v_a_782_; 
v_a_782_ = lean_ctor_get(v___x_781_, 0);
lean_inc(v_a_782_);
lean_dec_ref_known(v___x_781_, 1);
if (lean_obj_tag(v_a_782_) == 1)
{
lean_object* v_val_783_; lean_object* v___x_784_; lean_object* v___x_785_; lean_object* v___x_786_; lean_object* v___x_787_; 
lean_dec(v_declName_752_);
v_val_783_ = lean_ctor_get(v_a_782_, 0);
lean_inc(v_val_783_);
lean_dec_ref_known(v_a_782_, 1);
v___x_784_ = lean_array_get_size(v_args_753_);
v___x_785_ = lean_unsigned_to_nat(0u);
v___x_786_ = lean_box(0);
v___x_787_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg(v___x_784_, v_args_753_, v_val_783_, v_decl_711_, v___x_785_, v___x_786_, v___y_776_);
lean_dec(v_val_783_);
lean_dec_ref(v_args_753_);
if (lean_obj_tag(v___x_787_) == 0)
{
lean_object* v___x_789_; uint8_t v_isShared_790_; uint8_t v_isSharedCheck_794_; 
v_isSharedCheck_794_ = !lean_is_exclusive(v___x_787_);
if (v_isSharedCheck_794_ == 0)
{
lean_object* v_unused_795_; 
v_unused_795_ = lean_ctor_get(v___x_787_, 0);
lean_dec(v_unused_795_);
v___x_789_ = v___x_787_;
v_isShared_790_ = v_isSharedCheck_794_;
goto v_resetjp_788_;
}
else
{
lean_dec(v___x_787_);
v___x_789_ = lean_box(0);
v_isShared_790_ = v_isSharedCheck_794_;
goto v_resetjp_788_;
}
v_resetjp_788_:
{
lean_object* v___x_792_; 
if (v_isShared_790_ == 0)
{
lean_ctor_set(v___x_789_, 0, v___x_786_);
v___x_792_ = v___x_789_;
goto v_reusejp_791_;
}
else
{
lean_object* v_reuseFailAlloc_793_; 
v_reuseFailAlloc_793_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_793_, 0, v___x_786_);
v___x_792_ = v_reuseFailAlloc_793_;
goto v_reusejp_791_;
}
v_reusejp_791_:
{
return v___x_792_;
}
}
}
else
{
return v___x_787_;
}
}
else
{
uint8_t v___x_796_; 
lean_dec(v_a_782_);
lean_dec_ref(v_decl_711_);
v___x_796_ = l_Std_DTreeMap_Internal_Impl_contains___at___00Lean_NameMap_contains_spec__0___redArg(v_declName_752_, v___y_775_);
if (v___x_796_ == 0)
{
v___y_755_ = v___y_775_;
v___y_756_ = v___y_776_;
v___y_757_ = v___y_777_;
v___y_758_ = v___y_778_;
v___y_759_ = v___y_779_;
v___y_760_ = v___y_780_;
goto v___jp_754_;
}
else
{
lean_object* v___x_797_; lean_object* v_derived_798_; lean_object* v_kept_799_; lean_object* v_left_800_; uint8_t v_allocs_801_; lean_object* v_closed_802_; lean_object* v___x_804_; uint8_t v_isShared_805_; uint8_t v_isSharedCheck_810_; 
v___x_797_ = lean_st_ref_take(v___y_776_);
v_derived_798_ = lean_ctor_get(v___x_797_, 0);
v_kept_799_ = lean_ctor_get(v___x_797_, 1);
v_left_800_ = lean_ctor_get(v___x_797_, 2);
v_allocs_801_ = lean_ctor_get_uint8(v___x_797_, sizeof(void*)*4 + 1);
v_closed_802_ = lean_ctor_get(v___x_797_, 3);
v_isSharedCheck_810_ = !lean_is_exclusive(v___x_797_);
if (v_isSharedCheck_810_ == 0)
{
v___x_804_ = v___x_797_;
v_isShared_805_ = v_isSharedCheck_810_;
goto v_resetjp_803_;
}
else
{
lean_inc(v_closed_802_);
lean_inc(v_left_800_);
lean_inc(v_kept_799_);
lean_inc(v_derived_798_);
lean_dec(v___x_797_);
v___x_804_ = lean_box(0);
v_isShared_805_ = v_isSharedCheck_810_;
goto v_resetjp_803_;
}
v_resetjp_803_:
{
lean_object* v___x_807_; 
if (v_isShared_805_ == 0)
{
v___x_807_ = v___x_804_;
goto v_reusejp_806_;
}
else
{
lean_object* v_reuseFailAlloc_809_; 
v_reuseFailAlloc_809_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_809_, 0, v_derived_798_);
lean_ctor_set(v_reuseFailAlloc_809_, 1, v_kept_799_);
lean_ctor_set(v_reuseFailAlloc_809_, 2, v_left_800_);
lean_ctor_set(v_reuseFailAlloc_809_, 3, v_closed_802_);
lean_ctor_set_uint8(v_reuseFailAlloc_809_, sizeof(void*)*4 + 1, v_allocs_801_);
v___x_807_ = v_reuseFailAlloc_809_;
goto v_reusejp_806_;
}
v_reusejp_806_:
{
lean_object* v___x_808_; 
lean_ctor_set_uint8(v___x_807_, sizeof(void*)*4, v___y_774_);
v___x_808_ = lean_st_ref_put(v___y_776_, v___x_807_);
v___y_755_ = v___y_775_;
v___y_756_ = v___y_776_;
v___y_757_ = v___y_777_;
v___y_758_ = v___y_778_;
v___y_759_ = v___y_779_;
v___y_760_ = v___y_780_;
goto v___jp_754_;
}
}
}
}
}
else
{
lean_object* v_a_811_; lean_object* v___x_813_; uint8_t v_isShared_814_; uint8_t v_isSharedCheck_818_; 
lean_dec_ref(v_args_753_);
lean_dec(v_declName_752_);
lean_dec_ref(v_decl_711_);
v_a_811_ = lean_ctor_get(v___x_781_, 0);
v_isSharedCheck_818_ = !lean_is_exclusive(v___x_781_);
if (v_isSharedCheck_818_ == 0)
{
v___x_813_ = v___x_781_;
v_isShared_814_ = v_isSharedCheck_818_;
goto v_resetjp_812_;
}
else
{
lean_inc(v_a_811_);
lean_dec(v___x_781_);
v___x_813_ = lean_box(0);
v_isShared_814_ = v_isSharedCheck_818_;
goto v_resetjp_812_;
}
v_resetjp_812_:
{
lean_object* v___x_816_; 
if (v_isShared_814_ == 0)
{
v___x_816_ = v___x_813_;
goto v_reusejp_815_;
}
else
{
lean_object* v_reuseFailAlloc_817_; 
v_reuseFailAlloc_817_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_817_, 0, v_a_811_);
v___x_816_ = v_reuseFailAlloc_817_;
goto v_reusejp_815_;
}
v_reusejp_815_:
{
return v___x_816_;
}
}
}
}
v___jp_820_:
{
lean_object* v___x_821_; lean_object* v___x_822_; 
v___x_821_ = lean_box(0);
v___x_822_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_822_, 0, v___x_821_);
return v___x_822_;
}
v___jp_824_:
{
if (v_allocs_823_ == 0)
{
lean_object* v___x_826_; lean_object* v___x_827_; 
lean_dec_ref(v___y_825_);
lean_dec_ref(v_args_753_);
lean_dec_ref(v_decl_711_);
v___x_826_ = lean_box(0);
v___x_827_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_827_, 0, v___x_826_);
return v___x_827_;
}
else
{
lean_object* v___x_828_; 
v___x_828_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc___redArg(v_decl_711_, v___y_825_, v_args_753_, v_a_713_);
lean_dec_ref(v_args_753_);
lean_dec_ref(v___y_825_);
return v___x_828_;
}
}
v___jp_829_:
{
uint8_t v___x_830_; lean_object* v___x_831_; lean_object* v_env_832_; uint8_t v___x_833_; lean_object* v___x_834_; 
v___x_830_ = 1;
v___x_831_ = lean_st_ref_get(v_a_717_);
v_env_832_ = lean_ctor_get(v___x_831_, 0);
lean_inc_ref(v_env_832_);
lean_dec(v___x_831_);
v___x_833_ = 0;
lean_inc(v_declName_752_);
v___x_834_ = l_Lean_Environment_find_x3f(v_env_832_, v_declName_752_, v___x_833_);
if (lean_obj_tag(v___x_834_) == 1)
{
lean_object* v_val_835_; 
v_val_835_ = lean_ctor_get(v___x_834_, 0);
lean_inc(v_val_835_);
lean_dec_ref_known(v___x_834_, 1);
if (lean_obj_tag(v_val_835_) == 6)
{
lean_object* v_val_836_; lean_object* v___x_837_; lean_object* v___x_838_; uint8_t v___x_839_; 
lean_dec(v_declName_752_);
v_val_836_ = lean_ctor_get(v_val_835_, 0);
lean_inc_ref(v_val_836_);
lean_dec_ref_known(v_val_835_, 1);
v___x_837_ = lean_unsigned_to_nat(0u);
v___x_838_ = lean_array_get_size(v_args_753_);
v___x_839_ = lean_nat_dec_lt(v___x_837_, v___x_838_);
if (v___x_839_ == 0)
{
v___y_825_ = v_val_836_;
goto v___jp_824_;
}
else
{
lean_object* v___x_840_; size_t v___x_841_; size_t v___x_842_; lean_object* v___x_843_; 
v___x_840_ = lean_box(0);
v___x_841_ = ((size_t)0ULL);
v___x_842_ = lean_usize_of_nat(v___x_838_);
v___x_843_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(v_args_753_, v___x_841_, v___x_842_, v___x_840_, v_a_713_);
if (lean_obj_tag(v___x_843_) == 0)
{
lean_dec_ref_known(v___x_843_, 1);
v___y_825_ = v_val_836_;
goto v___jp_824_;
}
else
{
lean_dec_ref(v_val_836_);
lean_dec_ref(v_args_753_);
lean_dec_ref(v_decl_711_);
return v___x_843_;
}
}
}
else
{
lean_dec(v_val_835_);
v___y_774_ = v___x_830_;
v___y_775_ = v_a_712_;
v___y_776_ = v_a_713_;
v___y_777_ = v_a_714_;
v___y_778_ = v_a_715_;
v___y_779_ = v_a_716_;
v___y_780_ = v_a_717_;
goto v___jp_773_;
}
}
else
{
lean_dec(v___x_834_);
v___y_774_ = v___x_830_;
v___y_775_ = v_a_712_;
v___y_776_ = v_a_713_;
v___y_777_ = v_a_714_;
v___y_778_ = v_a_715_;
v___y_779_ = v_a_716_;
v___y_780_ = v_a_717_;
goto v___jp_773_;
}
}
}
default: 
{
lean_object* v_args_850_; lean_object* v___x_851_; lean_object* v___x_852_; lean_object* v___x_853_; uint8_t v___x_854_; 
lean_dec_ref(v_decl_711_);
v_args_850_ = lean_ctor_get(v_value_719_, 1);
lean_inc_ref(v_args_850_);
lean_dec_ref_known(v_value_719_, 2);
v___x_851_ = lean_unsigned_to_nat(0u);
v___x_852_ = lean_array_get_size(v_args_850_);
v___x_853_ = lean_box(0);
v___x_854_ = lean_nat_dec_lt(v___x_851_, v___x_852_);
if (v___x_854_ == 0)
{
lean_object* v___x_855_; 
lean_dec_ref(v_args_850_);
v___x_855_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_855_, 0, v___x_853_);
return v___x_855_;
}
else
{
size_t v___x_856_; size_t v___x_857_; lean_object* v___x_858_; 
v___x_856_ = ((size_t)0ULL);
v___x_857_ = lean_usize_of_nat(v___x_852_);
v___x_858_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(v_args_850_, v___x_856_, v___x_857_, v___x_853_, v_a_713_);
lean_dec_ref(v_args_850_);
return v___x_858_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet___boxed(lean_object* v_decl_859_, lean_object* v_a_860_, lean_object* v_a_861_, lean_object* v_a_862_, lean_object* v_a_863_, lean_object* v_a_864_, lean_object* v_a_865_, lean_object* v_a_866_){
_start:
{
lean_object* v_res_867_; 
v_res_867_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet(v_decl_859_, v_a_860_, v_a_861_, v_a_862_, v_a_863_, v_a_864_, v_a_865_);
lean_dec(v_a_865_);
lean_dec_ref(v_a_864_);
lean_dec(v_a_863_);
lean_dec_ref(v_a_862_);
lean_dec(v_a_861_);
lean_dec(v_a_860_);
return v_res_867_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0(lean_object* v_upperBound_868_, lean_object* v_args_869_, lean_object* v_declName_870_, lean_object* v_inst_871_, lean_object* v_R_872_, lean_object* v_a_873_, lean_object* v_b_874_, lean_object* v_c_875_, lean_object* v___y_876_, lean_object* v___y_877_, lean_object* v___y_878_, lean_object* v___y_879_, lean_object* v___y_880_, lean_object* v___y_881_){
_start:
{
lean_object* v___x_883_; 
v___x_883_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___redArg(v_upperBound_868_, v_args_869_, v_declName_870_, v_a_873_, v_b_874_, v___y_876_, v___y_877_, v___y_880_, v___y_881_);
return v___x_883_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0___boxed(lean_object* v_upperBound_884_, lean_object* v_args_885_, lean_object* v_declName_886_, lean_object* v_inst_887_, lean_object* v_R_888_, lean_object* v_a_889_, lean_object* v_b_890_, lean_object* v_c_891_, lean_object* v___y_892_, lean_object* v___y_893_, lean_object* v___y_894_, lean_object* v___y_895_, lean_object* v___y_896_, lean_object* v___y_897_, lean_object* v___y_898_){
_start:
{
lean_object* v_res_899_; 
v_res_899_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__0(v_upperBound_884_, v_args_885_, v_declName_886_, v_inst_887_, v_R_888_, v_a_889_, v_b_890_, v_c_891_, v___y_892_, v___y_893_, v___y_894_, v___y_895_, v___y_896_, v___y_897_);
lean_dec(v___y_897_);
lean_dec_ref(v___y_896_);
lean_dec(v___y_895_);
lean_dec_ref(v___y_894_);
lean_dec(v___y_893_);
lean_dec(v___y_892_);
lean_dec_ref(v_args_885_);
lean_dec(v_upperBound_884_);
return v_res_899_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1(lean_object* v_upperBound_900_, lean_object* v_args_901_, lean_object* v_val_902_, lean_object* v_decl_903_, lean_object* v_inst_904_, lean_object* v_R_905_, lean_object* v_a_906_, lean_object* v_b_907_, lean_object* v_c_908_, lean_object* v___y_909_, lean_object* v___y_910_, lean_object* v___y_911_, lean_object* v___y_912_, lean_object* v___y_913_, lean_object* v___y_914_){
_start:
{
lean_object* v___x_916_; 
v___x_916_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___redArg(v_upperBound_900_, v_args_901_, v_val_902_, v_decl_903_, v_a_906_, v_b_907_, v___y_910_);
return v___x_916_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1___boxed(lean_object* v_upperBound_917_, lean_object* v_args_918_, lean_object* v_val_919_, lean_object* v_decl_920_, lean_object* v_inst_921_, lean_object* v_R_922_, lean_object* v_a_923_, lean_object* v_b_924_, lean_object* v_c_925_, lean_object* v___y_926_, lean_object* v___y_927_, lean_object* v___y_928_, lean_object* v___y_929_, lean_object* v___y_930_, lean_object* v___y_931_, lean_object* v___y_932_){
_start:
{
lean_object* v_res_933_; 
v_res_933_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__1(v_upperBound_917_, v_args_918_, v_val_919_, v_decl_920_, v_inst_921_, v_R_922_, v_a_923_, v_b_924_, v_c_925_, v___y_926_, v___y_927_, v___y_928_, v___y_929_, v___y_930_, v___y_931_);
lean_dec(v___y_931_);
lean_dec_ref(v___y_930_);
lean_dec(v___y_929_);
lean_dec_ref(v___y_928_);
lean_dec(v___y_927_);
lean_dec(v___y_926_);
lean_dec_ref(v_val_919_);
lean_dec_ref(v_args_918_);
lean_dec(v_upperBound_917_);
return v_res_933_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2(lean_object* v_as_934_, size_t v_i_935_, size_t v_stop_936_, lean_object* v_b_937_, lean_object* v___y_938_, lean_object* v___y_939_, lean_object* v___y_940_, lean_object* v___y_941_, lean_object* v___y_942_, lean_object* v___y_943_){
_start:
{
lean_object* v___x_945_; 
v___x_945_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(v_as_934_, v_i_935_, v_stop_936_, v_b_937_, v___y_939_);
return v___x_945_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___boxed(lean_object* v_as_946_, lean_object* v_i_947_, lean_object* v_stop_948_, lean_object* v_b_949_, lean_object* v___y_950_, lean_object* v___y_951_, lean_object* v___y_952_, lean_object* v___y_953_, lean_object* v___y_954_, lean_object* v___y_955_, lean_object* v___y_956_){
_start:
{
size_t v_i_boxed_957_; size_t v_stop_boxed_958_; lean_object* v_res_959_; 
v_i_boxed_957_ = lean_unbox_usize(v_i_947_);
lean_dec(v_i_947_);
v_stop_boxed_958_ = lean_unbox_usize(v_stop_948_);
lean_dec(v_stop_948_);
v_res_959_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2(v_as_946_, v_i_boxed_957_, v_stop_boxed_958_, v_b_949_, v___y_950_, v___y_951_, v___y_952_, v___y_953_, v___y_954_, v___y_955_);
lean_dec(v___y_955_);
lean_dec_ref(v___y_954_);
lean_dec(v___y_953_);
lean_dec_ref(v___y_952_);
lean_dec(v___y_951_);
lean_dec(v___y_950_);
lean_dec_ref(v_as_946_);
return v_res_959_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg(lean_object* v_params_960_, lean_object* v_discr_961_, lean_object* v_upperBound_962_, lean_object* v___y_963_, lean_object* v_a_964_, lean_object* v_b_965_, lean_object* v___y_966_){
_start:
{
lean_object* v_a_969_; uint8_t v___x_973_; 
v___x_973_ = lean_nat_dec_lt(v_a_964_, v_upperBound_962_);
if (v___x_973_ == 0)
{
lean_object* v___x_974_; 
lean_dec(v_a_964_);
v___x_974_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_974_, 0, v_b_965_);
return v___x_974_;
}
else
{
lean_object* v___x_975_; 
v___x_975_ = lean_box(0);
if (lean_obj_tag(v___y_963_) == 0)
{
goto v___jp_976_;
}
else
{
lean_object* v_val_981_; lean_object* v___x_982_; uint8_t v___x_983_; 
v_val_981_ = lean_ctor_get(v___y_963_, 0);
v___x_982_ = lean_array_get_size(v_val_981_);
v___x_983_ = lean_nat_dec_lt(v_a_964_, v___x_982_);
if (v___x_983_ == 0)
{
goto v___jp_976_;
}
else
{
lean_object* v___x_984_; 
v___x_984_ = lean_array_fget_borrowed(v_val_981_, v_a_964_);
if (lean_obj_tag(v___x_984_) == 2)
{
v_a_969_ = v___x_975_;
goto v___jp_968_;
}
else
{
goto v___jp_976_;
}
}
}
v___jp_976_:
{
lean_object* v___x_977_; lean_object* v_fvarId_978_; lean_object* v_type_979_; lean_object* v___x_980_; 
v___x_977_ = lean_array_fget_borrowed(v_params_960_, v_a_964_);
v_fvarId_978_ = lean_ctor_get(v___x_977_, 0);
v_type_979_ = lean_ctor_get(v___x_977_, 2);
lean_inc_ref(v_type_979_);
lean_inc(v_fvarId_978_);
v___x_980_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_derive___redArg(v_fvarId_978_, v_type_979_, v_discr_961_, v___y_966_);
if (lean_obj_tag(v___x_980_) == 0)
{
lean_dec_ref_known(v___x_980_, 1);
v_a_969_ = v___x_975_;
goto v___jp_968_;
}
else
{
lean_dec(v_a_964_);
return v___x_980_;
}
}
}
v___jp_968_:
{
lean_object* v___x_970_; lean_object* v___x_971_; 
v___x_970_ = lean_unsigned_to_nat(1u);
v___x_971_ = lean_nat_add(v_a_964_, v___x_970_);
lean_dec(v_a_964_);
v_a_964_ = v___x_971_;
v_b_965_ = v_a_969_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg___boxed(lean_object* v_params_985_, lean_object* v_discr_986_, lean_object* v_upperBound_987_, lean_object* v___y_988_, lean_object* v_a_989_, lean_object* v_b_990_, lean_object* v___y_991_, lean_object* v___y_992_){
_start:
{
lean_object* v_res_993_; 
v_res_993_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg(v_params_985_, v_discr_986_, v_upperBound_987_, v___y_988_, v_a_989_, v_b_990_, v___y_991_);
lean_dec(v___y_991_);
lean_dec(v___y_988_);
lean_dec(v_upperBound_987_);
lean_dec(v_discr_986_);
lean_dec_ref(v_params_985_);
return v_res_993_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0(size_t v_sz_994_, size_t v_i_995_, lean_object* v_bs_996_){
_start:
{
uint8_t v___x_997_; 
v___x_997_ = lean_usize_dec_lt(v_i_995_, v_sz_994_);
if (v___x_997_ == 0)
{
return v_bs_996_;
}
else
{
lean_object* v___x_998_; lean_object* v_bs_x27_999_; size_t v___x_1000_; size_t v___x_1001_; lean_object* v___x_1002_; lean_object* v___x_1003_; 
v___x_998_ = lean_unsigned_to_nat(0u);
v_bs_x27_999_ = lean_array_uset(v_bs_996_, v_i_995_, v___x_998_);
v___x_1000_ = ((size_t)1ULL);
v___x_1001_ = lean_usize_add(v_i_995_, v___x_1000_);
v___x_1002_ = lean_box(v___x_997_);
v___x_1003_ = lean_array_uset(v_bs_x27_999_, v_i_995_, v___x_1002_);
v_i_995_ = v___x_1001_;
v_bs_996_ = v___x_1003_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0___boxed(lean_object* v_sz_1005_, lean_object* v_i_1006_, lean_object* v_bs_1007_){
_start:
{
size_t v_sz_boxed_1008_; size_t v_i_boxed_1009_; lean_object* v_res_1010_; 
v_sz_boxed_1008_ = lean_unbox_usize(v_sz_1005_);
lean_dec(v_sz_1005_);
v_i_boxed_1009_ = lean_unbox_usize(v_i_1006_);
lean_dec(v_i_1006_);
v_res_1010_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0(v_sz_boxed_1008_, v_i_boxed_1009_, v_bs_1007_);
return v_res_1010_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(lean_object* v_code_1011_, lean_object* v_a_1012_, lean_object* v_a_1013_, lean_object* v_a_1014_, lean_object* v_a_1015_, lean_object* v_a_1016_, lean_object* v_a_1017_){
_start:
{
switch(lean_obj_tag(v_code_1011_))
{
case 0:
{
lean_object* v_decl_1019_; lean_object* v_k_1020_; lean_object* v___x_1021_; lean_object* v_left_1025_; uint8_t v_allocs_1026_; lean_object* v___x_1027_; uint8_t v___x_1028_; 
v_decl_1019_ = lean_ctor_get(v_code_1011_, 0);
lean_inc_ref(v_decl_1019_);
v_k_1020_ = lean_ctor_get(v_code_1011_, 1);
lean_inc_ref(v_k_1020_);
lean_dec_ref_known(v_code_1011_, 2);
v___x_1021_ = lean_st_ref_get(v_a_1013_);
v_left_1025_ = lean_ctor_get(v___x_1021_, 2);
lean_inc(v_left_1025_);
v_allocs_1026_ = lean_ctor_get_uint8(v___x_1021_, sizeof(void*)*4 + 1);
lean_dec(v___x_1021_);
v___x_1027_ = lean_unsigned_to_nat(0u);
v___x_1028_ = lean_nat_dec_eq(v_left_1025_, v___x_1027_);
lean_dec(v_left_1025_);
if (v___x_1028_ == 0)
{
goto v___jp_1022_;
}
else
{
if (v_allocs_1026_ == 0)
{
lean_object* v___x_1029_; lean_object* v___x_1030_; 
lean_dec_ref(v_k_1020_);
lean_dec_ref(v_decl_1019_);
v___x_1029_ = lean_box(0);
v___x_1030_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1030_, 0, v___x_1029_);
return v___x_1030_;
}
else
{
goto v___jp_1022_;
}
}
v___jp_1022_:
{
lean_object* v___x_1023_; 
v___x_1023_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet(v_decl_1019_, v_a_1012_, v_a_1013_, v_a_1014_, v_a_1015_, v_a_1016_, v_a_1017_);
if (lean_obj_tag(v___x_1023_) == 0)
{
lean_dec_ref_known(v___x_1023_, 1);
v_code_1011_ = v_k_1020_;
goto _start;
}
else
{
lean_dec_ref(v_k_1020_);
return v___x_1023_;
}
}
}
case 1:
{
lean_object* v_decl_1031_; lean_object* v_k_1032_; lean_object* v___x_1033_; lean_object* v_derived_1034_; lean_object* v_kept_1035_; uint8_t v_guessed_1036_; uint8_t v_allocs_1037_; lean_object* v_closed_1038_; lean_object* v___x_1040_; uint8_t v_isShared_1041_; uint8_t v_isSharedCheck_1053_; 
v_decl_1031_ = lean_ctor_get(v_code_1011_, 0);
lean_inc_ref(v_decl_1031_);
v_k_1032_ = lean_ctor_get(v_code_1011_, 1);
lean_inc_ref(v_k_1032_);
lean_dec_ref_known(v_code_1011_, 2);
v___x_1033_ = lean_st_ref_take(v_a_1013_);
v_derived_1034_ = lean_ctor_get(v___x_1033_, 0);
v_kept_1035_ = lean_ctor_get(v___x_1033_, 1);
v_guessed_1036_ = lean_ctor_get_uint8(v___x_1033_, sizeof(void*)*4);
v_allocs_1037_ = lean_ctor_get_uint8(v___x_1033_, sizeof(void*)*4 + 1);
v_closed_1038_ = lean_ctor_get(v___x_1033_, 3);
v_isSharedCheck_1053_ = !lean_is_exclusive(v___x_1033_);
if (v_isSharedCheck_1053_ == 0)
{
lean_object* v_unused_1054_; 
v_unused_1054_ = lean_ctor_get(v___x_1033_, 2);
lean_dec(v_unused_1054_);
v___x_1040_ = v___x_1033_;
v_isShared_1041_ = v_isSharedCheck_1053_;
goto v_resetjp_1039_;
}
else
{
lean_inc(v_closed_1038_);
lean_inc(v_kept_1035_);
lean_inc(v_derived_1034_);
lean_dec(v___x_1033_);
v___x_1040_ = lean_box(0);
v_isShared_1041_ = v_isSharedCheck_1053_;
goto v_resetjp_1039_;
}
v_resetjp_1039_:
{
size_t v_sz_1042_; size_t v___x_1043_; lean_object* v___x_1044_; lean_object* v___x_1045_; lean_object* v___x_1047_; 
v_sz_1042_ = lean_array_size(v_kept_1035_);
v___x_1043_ = ((size_t)0ULL);
v___x_1044_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__0(v_sz_1042_, v___x_1043_, v_kept_1035_);
v___x_1045_ = lean_unsigned_to_nat(0u);
if (v_isShared_1041_ == 0)
{
lean_ctor_set(v___x_1040_, 2, v___x_1045_);
lean_ctor_set(v___x_1040_, 1, v___x_1044_);
v___x_1047_ = v___x_1040_;
goto v_reusejp_1046_;
}
else
{
lean_object* v_reuseFailAlloc_1052_; 
v_reuseFailAlloc_1052_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v_reuseFailAlloc_1052_, 0, v_derived_1034_);
lean_ctor_set(v_reuseFailAlloc_1052_, 1, v___x_1044_);
lean_ctor_set(v_reuseFailAlloc_1052_, 2, v___x_1045_);
lean_ctor_set(v_reuseFailAlloc_1052_, 3, v_closed_1038_);
lean_ctor_set_uint8(v_reuseFailAlloc_1052_, sizeof(void*)*4, v_guessed_1036_);
lean_ctor_set_uint8(v_reuseFailAlloc_1052_, sizeof(void*)*4 + 1, v_allocs_1037_);
v___x_1047_ = v_reuseFailAlloc_1052_;
goto v_reusejp_1046_;
}
v_reusejp_1046_:
{
lean_object* v___x_1048_; lean_object* v_value_1049_; lean_object* v___x_1050_; 
v___x_1048_ = lean_st_ref_put(v_a_1013_, v___x_1047_);
v_value_1049_ = lean_ctor_get(v_decl_1031_, 4);
lean_inc_ref(v_value_1049_);
lean_dec_ref(v_decl_1031_);
v___x_1050_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_value_1049_, v_a_1012_, v_a_1013_, v_a_1014_, v_a_1015_, v_a_1016_, v_a_1017_);
if (lean_obj_tag(v___x_1050_) == 0)
{
lean_dec_ref_known(v___x_1050_, 1);
v_code_1011_ = v_k_1032_;
goto _start;
}
else
{
lean_dec_ref(v_k_1032_);
return v___x_1050_;
}
}
}
}
case 2:
{
lean_object* v_decl_1055_; lean_object* v_k_1056_; lean_object* v_value_1057_; lean_object* v___x_1058_; 
v_decl_1055_ = lean_ctor_get(v_code_1011_, 0);
lean_inc_ref(v_decl_1055_);
v_k_1056_ = lean_ctor_get(v_code_1011_, 1);
lean_inc_ref(v_k_1056_);
lean_dec_ref_known(v_code_1011_, 2);
v_value_1057_ = lean_ctor_get(v_decl_1055_, 4);
lean_inc_ref(v_value_1057_);
lean_dec_ref(v_decl_1055_);
v___x_1058_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_value_1057_, v_a_1012_, v_a_1013_, v_a_1014_, v_a_1015_, v_a_1016_, v_a_1017_);
if (lean_obj_tag(v___x_1058_) == 0)
{
lean_dec_ref_known(v___x_1058_, 1);
v_code_1011_ = v_k_1056_;
goto _start;
}
else
{
lean_dec_ref(v_k_1056_);
return v___x_1058_;
}
}
case 3:
{
lean_object* v_args_1060_; lean_object* v___x_1061_; lean_object* v___x_1062_; lean_object* v___x_1063_; uint8_t v___x_1064_; 
v_args_1060_ = lean_ctor_get(v_code_1011_, 1);
lean_inc_ref(v_args_1060_);
lean_dec_ref_known(v_code_1011_, 2);
v___x_1061_ = lean_unsigned_to_nat(0u);
v___x_1062_ = lean_array_get_size(v_args_1060_);
v___x_1063_ = lean_box(0);
v___x_1064_ = lean_nat_dec_lt(v___x_1061_, v___x_1062_);
if (v___x_1064_ == 0)
{
lean_object* v___x_1065_; 
lean_dec_ref(v_args_1060_);
v___x_1065_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1065_, 0, v___x_1063_);
return v___x_1065_;
}
else
{
size_t v___x_1066_; size_t v___x_1067_; lean_object* v___x_1068_; 
v___x_1066_ = ((size_t)0ULL);
v___x_1067_ = lean_usize_of_nat(v___x_1062_);
v___x_1068_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visitLet_spec__2___redArg(v_args_1060_, v___x_1066_, v___x_1067_, v___x_1063_, v_a_1013_);
lean_dec_ref(v_args_1060_);
return v___x_1068_;
}
}
case 4:
{
lean_object* v_cases_1069_; lean_object* v_layout_x3f_1071_; lean_object* v___y_1072_; lean_object* v___y_1073_; lean_object* v___y_1074_; lean_object* v___y_1075_; lean_object* v___y_1076_; lean_object* v___y_1077_; lean_object* v___x_1092_; lean_object* v_typeName_1093_; lean_object* v_discr_1094_; lean_object* v_derived_1095_; uint8_t v___x_1096_; 
v_cases_1069_ = lean_ctor_get(v_code_1011_, 0);
lean_inc_ref(v_cases_1069_);
lean_dec_ref_known(v_code_1011_, 1);
v___x_1092_ = lean_st_ref_get(v_a_1013_);
v_typeName_1093_ = lean_ctor_get(v_cases_1069_, 0);
v_discr_1094_ = lean_ctor_get(v_cases_1069_, 2);
v_derived_1095_ = lean_ctor_get(v___x_1092_, 0);
lean_inc(v_derived_1095_);
lean_dec(v___x_1092_);
v___x_1096_ = l_Std_DTreeMap_Internal_Impl_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_trackAlloc_spec__0___redArg(v_discr_1094_, v_derived_1095_);
lean_dec(v_derived_1095_);
if (v___x_1096_ == 0)
{
lean_object* v___x_1097_; 
v___x_1097_ = lean_box(0);
v_layout_x3f_1071_ = v___x_1097_;
v___y_1072_ = v_a_1012_;
v___y_1073_ = v_a_1013_;
v___y_1074_ = v_a_1014_;
v___y_1075_ = v_a_1015_;
v___y_1076_ = v_a_1016_;
v___y_1077_ = v_a_1017_;
goto v___jp_1070_;
}
else
{
lean_object* v___x_1098_; 
lean_inc(v_typeName_1093_);
v___x_1098_ = l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(v_typeName_1093_, v_a_1016_, v_a_1017_);
if (lean_obj_tag(v___x_1098_) == 0)
{
lean_object* v_a_1099_; 
v_a_1099_ = lean_ctor_get(v___x_1098_, 0);
lean_inc(v_a_1099_);
lean_dec_ref_known(v___x_1098_, 1);
v_layout_x3f_1071_ = v_a_1099_;
v___y_1072_ = v_a_1012_;
v___y_1073_ = v_a_1013_;
v___y_1074_ = v_a_1014_;
v___y_1075_ = v_a_1015_;
v___y_1076_ = v_a_1016_;
v___y_1077_ = v_a_1017_;
goto v___jp_1070_;
}
else
{
lean_object* v_a_1100_; lean_object* v___x_1102_; uint8_t v_isShared_1103_; uint8_t v_isSharedCheck_1107_; 
lean_dec_ref(v_cases_1069_);
v_a_1100_ = lean_ctor_get(v___x_1098_, 0);
v_isSharedCheck_1107_ = !lean_is_exclusive(v___x_1098_);
if (v_isSharedCheck_1107_ == 0)
{
v___x_1102_ = v___x_1098_;
v_isShared_1103_ = v_isSharedCheck_1107_;
goto v_resetjp_1101_;
}
else
{
lean_inc(v_a_1100_);
lean_dec(v___x_1098_);
v___x_1102_ = lean_box(0);
v_isShared_1103_ = v_isSharedCheck_1107_;
goto v_resetjp_1101_;
}
v_resetjp_1101_:
{
lean_object* v___x_1105_; 
if (v_isShared_1103_ == 0)
{
v___x_1105_ = v___x_1102_;
goto v_reusejp_1104_;
}
else
{
lean_object* v_reuseFailAlloc_1106_; 
v_reuseFailAlloc_1106_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1106_, 0, v_a_1100_);
v___x_1105_ = v_reuseFailAlloc_1106_;
goto v_reusejp_1104_;
}
v_reusejp_1104_:
{
return v___x_1105_;
}
}
}
}
v___jp_1070_:
{
lean_object* v_discr_1078_; lean_object* v_alts_1079_; lean_object* v___x_1080_; size_t v_sz_1081_; size_t v___x_1082_; lean_object* v___x_1083_; 
v_discr_1078_ = lean_ctor_get(v_cases_1069_, 2);
lean_inc(v_discr_1078_);
v_alts_1079_ = lean_ctor_get(v_cases_1069_, 3);
lean_inc_ref(v_alts_1079_);
lean_dec_ref(v_cases_1069_);
v___x_1080_ = lean_box(0);
v_sz_1081_ = lean_array_size(v_alts_1079_);
v___x_1082_ = ((size_t)0ULL);
v___x_1083_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2(v_discr_1078_, v_layout_x3f_1071_, v_alts_1079_, v_sz_1081_, v___x_1082_, v___x_1080_, v___y_1072_, v___y_1073_, v___y_1074_, v___y_1075_, v___y_1076_, v___y_1077_);
lean_dec_ref(v_alts_1079_);
lean_dec(v_layout_x3f_1071_);
lean_dec(v_discr_1078_);
if (lean_obj_tag(v___x_1083_) == 0)
{
lean_object* v___x_1085_; uint8_t v_isShared_1086_; uint8_t v_isSharedCheck_1090_; 
v_isSharedCheck_1090_ = !lean_is_exclusive(v___x_1083_);
if (v_isSharedCheck_1090_ == 0)
{
lean_object* v_unused_1091_; 
v_unused_1091_ = lean_ctor_get(v___x_1083_, 0);
lean_dec(v_unused_1091_);
v___x_1085_ = v___x_1083_;
v_isShared_1086_ = v_isSharedCheck_1090_;
goto v_resetjp_1084_;
}
else
{
lean_dec(v___x_1083_);
v___x_1085_ = lean_box(0);
v_isShared_1086_ = v_isSharedCheck_1090_;
goto v_resetjp_1084_;
}
v_resetjp_1084_:
{
lean_object* v___x_1088_; 
if (v_isShared_1086_ == 0)
{
lean_ctor_set(v___x_1085_, 0, v___x_1080_);
v___x_1088_ = v___x_1085_;
goto v_reusejp_1087_;
}
else
{
lean_object* v_reuseFailAlloc_1089_; 
v_reuseFailAlloc_1089_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1089_, 0, v___x_1080_);
v___x_1088_ = v_reuseFailAlloc_1089_;
goto v_reusejp_1087_;
}
v_reusejp_1087_:
{
return v___x_1088_;
}
}
}
else
{
return v___x_1083_;
}
}
}
case 5:
{
lean_object* v_fvarId_1108_; lean_object* v___x_1109_; 
v_fvarId_1108_ = lean_ctor_get(v_code_1011_, 0);
lean_inc(v_fvarId_1108_);
lean_dec_ref_known(v_code_1011_, 1);
v___x_1109_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_keep___redArg(v_fvarId_1108_, v_a_1013_);
lean_dec(v_fvarId_1108_);
return v___x_1109_;
}
default: 
{
lean_object* v___x_1111_; uint8_t v_isShared_1112_; uint8_t v_isSharedCheck_1117_; 
v_isSharedCheck_1117_ = !lean_is_exclusive(v_code_1011_);
if (v_isSharedCheck_1117_ == 0)
{
lean_object* v_unused_1118_; 
v_unused_1118_ = lean_ctor_get(v_code_1011_, 0);
lean_dec(v_unused_1118_);
v___x_1111_ = v_code_1011_;
v_isShared_1112_ = v_isSharedCheck_1117_;
goto v_resetjp_1110_;
}
else
{
lean_dec(v_code_1011_);
v___x_1111_ = lean_box(0);
v_isShared_1112_ = v_isSharedCheck_1117_;
goto v_resetjp_1110_;
}
v_resetjp_1110_:
{
lean_object* v___x_1113_; lean_object* v___x_1115_; 
v___x_1113_ = lean_box(0);
if (v_isShared_1112_ == 0)
{
lean_ctor_set_tag(v___x_1111_, 0);
lean_ctor_set(v___x_1111_, 0, v___x_1113_);
v___x_1115_ = v___x_1111_;
goto v_reusejp_1114_;
}
else
{
lean_object* v_reuseFailAlloc_1116_; 
v_reuseFailAlloc_1116_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1116_, 0, v___x_1113_);
v___x_1115_ = v_reuseFailAlloc_1116_;
goto v_reusejp_1114_;
}
v_reusejp_1114_:
{
return v___x_1115_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2(lean_object* v_discr_1119_, lean_object* v_layout_x3f_1120_, lean_object* v_as_1121_, size_t v_sz_1122_, size_t v_i_1123_, lean_object* v_b_1124_, lean_object* v___y_1125_, lean_object* v___y_1126_, lean_object* v___y_1127_, lean_object* v___y_1128_, lean_object* v___y_1129_, lean_object* v___y_1130_){
_start:
{
lean_object* v_a_1133_; uint8_t v___x_1137_; 
v___x_1137_ = lean_usize_dec_lt(v_i_1123_, v_sz_1122_);
if (v___x_1137_ == 0)
{
lean_object* v___x_1138_; 
v___x_1138_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1138_, 0, v_b_1124_);
return v___x_1138_;
}
else
{
lean_object* v___x_1139_; lean_object* v_a_1140_; 
v___x_1139_ = lean_box(0);
v_a_1140_ = lean_array_uget_borrowed(v_as_1121_, v_i_1123_);
if (lean_obj_tag(v_a_1140_) == 0)
{
lean_object* v_ctorName_1141_; lean_object* v_params_1142_; lean_object* v_code_1143_; lean_object* v___y_1145_; 
v_ctorName_1141_ = lean_ctor_get(v_a_1140_, 0);
v_params_1142_ = lean_ctor_get(v_a_1140_, 1);
v_code_1143_ = lean_ctor_get(v_a_1140_, 2);
if (lean_obj_tag(v_layout_x3f_1120_) == 0)
{
lean_object* v___x_1150_; 
v___x_1150_ = lean_box(0);
v___y_1145_ = v___x_1150_;
goto v___jp_1144_;
}
else
{
lean_object* v_val_1151_; lean_object* v___x_1152_; 
v_val_1151_ = lean_ctor_get(v_layout_x3f_1120_, 0);
v___x_1152_ = l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(v_val_1151_, v_ctorName_1141_);
v___y_1145_ = v___x_1152_;
goto v___jp_1144_;
}
v___jp_1144_:
{
lean_object* v___x_1146_; lean_object* v___x_1147_; lean_object* v___x_1148_; 
v___x_1146_ = lean_array_get_size(v_params_1142_);
v___x_1147_ = lean_unsigned_to_nat(0u);
v___x_1148_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg(v_params_1142_, v_discr_1119_, v___x_1146_, v___y_1145_, v___x_1147_, v___x_1139_, v___y_1126_);
lean_dec(v___y_1145_);
if (lean_obj_tag(v___x_1148_) == 0)
{
lean_object* v___x_1149_; 
lean_dec_ref_known(v___x_1148_, 1);
lean_inc_ref(v_code_1143_);
v___x_1149_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_code_1143_, v___y_1125_, v___y_1126_, v___y_1127_, v___y_1128_, v___y_1129_, v___y_1130_);
if (lean_obj_tag(v___x_1149_) == 0)
{
lean_dec_ref_known(v___x_1149_, 1);
v_a_1133_ = v___x_1139_;
goto v___jp_1132_;
}
else
{
return v___x_1149_;
}
}
else
{
return v___x_1148_;
}
}
}
else
{
lean_object* v_code_1153_; lean_object* v___x_1154_; 
v_code_1153_ = lean_ctor_get(v_a_1140_, 0);
lean_inc_ref(v_code_1153_);
v___x_1154_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_code_1153_, v___y_1125_, v___y_1126_, v___y_1127_, v___y_1128_, v___y_1129_, v___y_1130_);
if (lean_obj_tag(v___x_1154_) == 0)
{
lean_dec_ref_known(v___x_1154_, 1);
v_a_1133_ = v___x_1139_;
goto v___jp_1132_;
}
else
{
return v___x_1154_;
}
}
}
v___jp_1132_:
{
size_t v___x_1134_; size_t v___x_1135_; 
v___x_1134_ = ((size_t)1ULL);
v___x_1135_ = lean_usize_add(v_i_1123_, v___x_1134_);
v_i_1123_ = v___x_1135_;
v_b_1124_ = v_a_1133_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2___boxed(lean_object* v_discr_1155_, lean_object* v_layout_x3f_1156_, lean_object* v_as_1157_, lean_object* v_sz_1158_, lean_object* v_i_1159_, lean_object* v_b_1160_, lean_object* v___y_1161_, lean_object* v___y_1162_, lean_object* v___y_1163_, lean_object* v___y_1164_, lean_object* v___y_1165_, lean_object* v___y_1166_, lean_object* v___y_1167_){
_start:
{
size_t v_sz_boxed_1168_; size_t v_i_boxed_1169_; lean_object* v_res_1170_; 
v_sz_boxed_1168_ = lean_unbox_usize(v_sz_1158_);
lean_dec(v_sz_1158_);
v_i_boxed_1169_ = lean_unbox_usize(v_i_1159_);
lean_dec(v_i_1159_);
v_res_1170_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__2(v_discr_1155_, v_layout_x3f_1156_, v_as_1157_, v_sz_boxed_1168_, v_i_boxed_1169_, v_b_1160_, v___y_1161_, v___y_1162_, v___y_1163_, v___y_1164_, v___y_1165_, v___y_1166_);
lean_dec(v___y_1166_);
lean_dec_ref(v___y_1165_);
lean_dec(v___y_1164_);
lean_dec_ref(v___y_1163_);
lean_dec(v___y_1162_);
lean_dec(v___y_1161_);
lean_dec_ref(v_as_1157_);
lean_dec(v_layout_x3f_1156_);
lean_dec(v_discr_1155_);
return v_res_1170_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit___boxed(lean_object* v_code_1171_, lean_object* v_a_1172_, lean_object* v_a_1173_, lean_object* v_a_1174_, lean_object* v_a_1175_, lean_object* v_a_1176_, lean_object* v_a_1177_, lean_object* v_a_1178_){
_start:
{
lean_object* v_res_1179_; 
v_res_1179_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_code_1171_, v_a_1172_, v_a_1173_, v_a_1174_, v_a_1175_, v_a_1176_, v_a_1177_);
lean_dec(v_a_1177_);
lean_dec_ref(v_a_1176_);
lean_dec(v_a_1175_);
lean_dec_ref(v_a_1174_);
lean_dec(v_a_1173_);
lean_dec(v_a_1172_);
return v_res_1179_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1(lean_object* v_params_1180_, lean_object* v_discr_1181_, lean_object* v_upperBound_1182_, lean_object* v___y_1183_, lean_object* v_inst_1184_, lean_object* v_R_1185_, lean_object* v_a_1186_, lean_object* v_b_1187_, lean_object* v_c_1188_, lean_object* v___y_1189_, lean_object* v___y_1190_, lean_object* v___y_1191_, lean_object* v___y_1192_, lean_object* v___y_1193_, lean_object* v___y_1194_){
_start:
{
lean_object* v___x_1196_; 
v___x_1196_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___redArg(v_params_1180_, v_discr_1181_, v_upperBound_1182_, v___y_1183_, v_a_1186_, v_b_1187_, v___y_1190_);
return v___x_1196_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1___boxed(lean_object* v_params_1197_, lean_object* v_discr_1198_, lean_object* v_upperBound_1199_, lean_object* v___y_1200_, lean_object* v_inst_1201_, lean_object* v_R_1202_, lean_object* v_a_1203_, lean_object* v_b_1204_, lean_object* v_c_1205_, lean_object* v___y_1206_, lean_object* v___y_1207_, lean_object* v___y_1208_, lean_object* v___y_1209_, lean_object* v___y_1210_, lean_object* v___y_1211_, lean_object* v___y_1212_){
_start:
{
lean_object* v_res_1213_; 
v_res_1213_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit_spec__1(v_params_1197_, v_discr_1198_, v_upperBound_1199_, v___y_1200_, v_inst_1201_, v_R_1202_, v_a_1203_, v_b_1204_, v_c_1205_, v___y_1206_, v___y_1207_, v___y_1208_, v___y_1209_, v___y_1210_, v___y_1211_);
lean_dec(v___y_1211_);
lean_dec_ref(v___y_1210_);
lean_dec(v___y_1209_);
lean_dec_ref(v___y_1208_);
lean_dec(v___y_1207_);
lean_dec(v___y_1206_);
lean_dec(v___y_1200_);
lean_dec(v_upperBound_1199_);
lean_dec(v_discr_1198_);
lean_dec_ref(v_params_1197_);
return v_res_1213_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(size_t v_sz_1214_, size_t v_i_1215_, lean_object* v_bs_1216_){
_start:
{
uint8_t v___x_1217_; 
v___x_1217_ = lean_usize_dec_lt(v_i_1215_, v_sz_1214_);
if (v___x_1217_ == 0)
{
return v_bs_1216_;
}
else
{
lean_object* v___x_1218_; lean_object* v_bs_x27_1219_; uint8_t v___x_1220_; size_t v___x_1221_; size_t v___x_1222_; lean_object* v___x_1223_; lean_object* v___x_1224_; 
v___x_1218_ = lean_unsigned_to_nat(0u);
v_bs_x27_1219_ = lean_array_uset(v_bs_1216_, v_i_1215_, v___x_1218_);
v___x_1220_ = 0;
v___x_1221_ = ((size_t)1ULL);
v___x_1222_ = lean_usize_add(v_i_1215_, v___x_1221_);
v___x_1223_ = lean_box(v___x_1220_);
v___x_1224_ = lean_array_uset(v_bs_x27_1219_, v_i_1215_, v___x_1223_);
v_i_1215_ = v___x_1222_;
v_bs_1216_ = v___x_1224_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1___boxed(lean_object* v_sz_1226_, lean_object* v_i_1227_, lean_object* v_bs_1228_){
_start:
{
size_t v_sz_boxed_1229_; size_t v_i_boxed_1230_; lean_object* v_res_1231_; 
v_sz_boxed_1229_ = lean_unbox_usize(v_sz_1226_);
lean_dec(v_sz_1226_);
v_i_boxed_1230_ = lean_unbox_usize(v_i_1227_);
lean_dec(v_i_1227_);
v_res_1231_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(v_sz_boxed_1229_, v_i_boxed_1230_, v_bs_1228_);
return v_res_1231_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(lean_object* v___x_1232_, lean_object* v_n_1233_, lean_object* v_j_1234_, lean_object* v_a_1235_){
_start:
{
lean_object* v_zero_1236_; uint8_t v_isZero_1237_; 
v_zero_1236_ = lean_unsigned_to_nat(0u);
v_isZero_1237_ = lean_nat_dec_eq(v_j_1234_, v_zero_1236_);
if (v_isZero_1237_ == 1)
{
lean_dec(v_j_1234_);
return v_a_1235_;
}
else
{
lean_object* v___x_1238_; lean_object* v___x_1239_; lean_object* v_fvarId_1240_; lean_object* v_one_1241_; lean_object* v_n_1242_; lean_object* v___x_1243_; 
v___x_1238_ = lean_nat_sub(v_n_1233_, v_j_1234_);
v___x_1239_ = lean_array_fget_borrowed(v___x_1232_, v___x_1238_);
v_fvarId_1240_ = lean_ctor_get(v___x_1239_, 0);
v_one_1241_ = lean_unsigned_to_nat(1u);
v_n_1242_ = lean_nat_sub(v_j_1234_, v_one_1241_);
lean_dec(v_j_1234_);
lean_inc(v_fvarId_1240_);
v___x_1243_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(v_fvarId_1240_, v___x_1238_, v_a_1235_);
v_j_1234_ = v_n_1242_;
v_a_1235_ = v___x_1243_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg___boxed(lean_object* v___x_1245_, lean_object* v_n_1246_, lean_object* v_j_1247_, lean_object* v_a_1248_){
_start:
{
lean_object* v_res_1249_; 
v_res_1249_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(v___x_1245_, v_n_1246_, v_j_1247_, v_a_1248_);
lean_dec(v_n_1246_);
lean_dec_ref(v___x_1245_);
return v_res_1249_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2(size_t v_sz_1250_, size_t v_i_1251_, lean_object* v_bs_1252_){
_start:
{
uint8_t v___x_1253_; 
v___x_1253_ = lean_usize_dec_lt(v_i_1251_, v_sz_1250_);
if (v___x_1253_ == 0)
{
return v_bs_1252_;
}
else
{
lean_object* v_v_1254_; lean_object* v___x_1255_; lean_object* v_bs_x27_1256_; uint8_t v___y_1258_; uint8_t v___x_1264_; 
v_v_1254_ = lean_array_uget(v_bs_1252_, v_i_1251_);
v___x_1255_ = lean_unsigned_to_nat(0u);
v_bs_x27_1256_ = lean_array_uset(v_bs_1252_, v_i_1251_, v___x_1255_);
v___x_1264_ = lean_unbox(v_v_1254_);
lean_dec(v_v_1254_);
if (v___x_1264_ == 0)
{
v___y_1258_ = v___x_1253_;
goto v___jp_1257_;
}
else
{
uint8_t v___x_1265_; 
v___x_1265_ = 0;
v___y_1258_ = v___x_1265_;
goto v___jp_1257_;
}
v___jp_1257_:
{
size_t v___x_1259_; size_t v___x_1260_; lean_object* v___x_1261_; lean_object* v___x_1262_; 
v___x_1259_ = ((size_t)1ULL);
v___x_1260_ = lean_usize_add(v_i_1251_, v___x_1259_);
v___x_1261_ = lean_box(v___y_1258_);
v___x_1262_ = lean_array_uset(v_bs_x27_1256_, v_i_1251_, v___x_1261_);
v_i_1251_ = v___x_1260_;
v_bs_1252_ = v___x_1262_;
goto _start;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2___boxed(lean_object* v_sz_1266_, lean_object* v_i_1267_, lean_object* v_bs_1268_){
_start:
{
size_t v_sz_boxed_1269_; size_t v_i_boxed_1270_; lean_object* v_res_1271_; 
v_sz_boxed_1269_ = lean_unbox_usize(v_sz_1266_);
lean_dec(v_sz_1266_);
v_i_boxed_1270_ = lean_unbox_usize(v_i_1267_);
lean_dec(v_i_1267_);
v_res_1271_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2(v_sz_boxed_1269_, v_i_boxed_1270_, v_bs_1268_);
return v_res_1271_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse(lean_object* v_decl_1272_, lean_object* v_assumed_1273_, lean_object* v_a_1274_, lean_object* v_a_1275_, lean_object* v_a_1276_, lean_object* v_a_1277_){
_start:
{
lean_object* v_value_1279_; 
v_value_1279_ = lean_ctor_get(v_decl_1272_, 1);
if (lean_obj_tag(v_value_1279_) == 0)
{
lean_object* v_toSignature_1280_; lean_object* v_code_1281_; lean_object* v_params_1282_; lean_object* v___x_1283_; lean_object* v___x_1284_; lean_object* v_derived_1285_; size_t v_sz_1286_; size_t v___x_1287_; lean_object* v___x_1288_; uint8_t v___x_1289_; lean_object* v___x_1290_; lean_object* v___x_1291_; lean_object* v___x_1292_; 
lean_inc_ref(v_value_1279_);
v_toSignature_1280_ = lean_ctor_get(v_decl_1272_, 0);
lean_inc_ref(v_toSignature_1280_);
lean_dec_ref(v_decl_1272_);
v_code_1281_ = lean_ctor_get(v_value_1279_, 0);
lean_inc_ref(v_code_1281_);
lean_dec_ref_known(v_value_1279_, 1);
v_params_1282_ = lean_ctor_get(v_toSignature_1280_, 3);
lean_inc_ref(v_params_1282_);
lean_dec_ref(v_toSignature_1280_);
v___x_1283_ = lean_box(1);
v___x_1284_ = lean_array_get_size(v_params_1282_);
v_derived_1285_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(v_params_1282_, v___x_1284_, v___x_1284_, v___x_1283_);
v_sz_1286_ = lean_array_size(v_params_1282_);
v___x_1287_ = ((size_t)0ULL);
v___x_1288_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(v_sz_1286_, v___x_1287_, v_params_1282_);
v___x_1289_ = 0;
v___x_1290_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v___x_1290_, 0, v_derived_1285_);
lean_ctor_set(v___x_1290_, 1, v___x_1288_);
lean_ctor_set(v___x_1290_, 2, v___x_1284_);
lean_ctor_set(v___x_1290_, 3, v___x_1283_);
lean_ctor_set_uint8(v___x_1290_, sizeof(void*)*4, v___x_1289_);
lean_ctor_set_uint8(v___x_1290_, sizeof(void*)*4 + 1, v___x_1289_);
v___x_1291_ = lean_st_mk_ref(v___x_1290_);
v___x_1292_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_code_1281_, v_assumed_1273_, v___x_1291_, v_a_1274_, v_a_1275_, v_a_1276_, v_a_1277_);
if (lean_obj_tag(v___x_1292_) == 0)
{
lean_object* v___x_1294_; uint8_t v_isShared_1295_; uint8_t v_isSharedCheck_1306_; 
v_isSharedCheck_1306_ = !lean_is_exclusive(v___x_1292_);
if (v_isSharedCheck_1306_ == 0)
{
lean_object* v_unused_1307_; 
v_unused_1307_ = lean_ctor_get(v___x_1292_, 0);
lean_dec(v_unused_1307_);
v___x_1294_ = v___x_1292_;
v_isShared_1295_ = v_isSharedCheck_1306_;
goto v_resetjp_1293_;
}
else
{
lean_dec(v___x_1292_);
v___x_1294_ = lean_box(0);
v_isShared_1295_ = v_isSharedCheck_1306_;
goto v_resetjp_1293_;
}
v_resetjp_1293_:
{
lean_object* v___x_1296_; lean_object* v_kept_1297_; uint8_t v_guessed_1298_; size_t v_sz_1299_; lean_object* v___x_1300_; lean_object* v___x_1301_; lean_object* v___x_1302_; lean_object* v___x_1304_; 
v___x_1296_ = lean_st_ref_get(v___x_1291_);
lean_dec(v___x_1291_);
v_kept_1297_ = lean_ctor_get(v___x_1296_, 1);
lean_inc_ref(v_kept_1297_);
v_guessed_1298_ = lean_ctor_get_uint8(v___x_1296_, sizeof(void*)*4);
lean_dec(v___x_1296_);
v_sz_1299_ = lean_array_size(v_kept_1297_);
v___x_1300_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__2(v_sz_1299_, v___x_1287_, v_kept_1297_);
v___x_1301_ = lean_box(v_guessed_1298_);
v___x_1302_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1302_, 0, v___x_1300_);
lean_ctor_set(v___x_1302_, 1, v___x_1301_);
if (v_isShared_1295_ == 0)
{
lean_ctor_set(v___x_1294_, 0, v___x_1302_);
v___x_1304_ = v___x_1294_;
goto v_reusejp_1303_;
}
else
{
lean_object* v_reuseFailAlloc_1305_; 
v_reuseFailAlloc_1305_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1305_, 0, v___x_1302_);
v___x_1304_ = v_reuseFailAlloc_1305_;
goto v_reusejp_1303_;
}
v_reusejp_1303_:
{
return v___x_1304_;
}
}
}
else
{
lean_object* v_a_1308_; lean_object* v___x_1310_; uint8_t v_isShared_1311_; uint8_t v_isSharedCheck_1315_; 
lean_dec(v___x_1291_);
v_a_1308_ = lean_ctor_get(v___x_1292_, 0);
v_isSharedCheck_1315_ = !lean_is_exclusive(v___x_1292_);
if (v_isSharedCheck_1315_ == 0)
{
v___x_1310_ = v___x_1292_;
v_isShared_1311_ = v_isSharedCheck_1315_;
goto v_resetjp_1309_;
}
else
{
lean_inc(v_a_1308_);
lean_dec(v___x_1292_);
v___x_1310_ = lean_box(0);
v_isShared_1311_ = v_isSharedCheck_1315_;
goto v_resetjp_1309_;
}
v_resetjp_1309_:
{
lean_object* v___x_1313_; 
if (v_isShared_1311_ == 0)
{
v___x_1313_ = v___x_1310_;
goto v_reusejp_1312_;
}
else
{
lean_object* v_reuseFailAlloc_1314_; 
v_reuseFailAlloc_1314_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1314_, 0, v_a_1308_);
v___x_1313_ = v_reuseFailAlloc_1314_;
goto v_reusejp_1312_;
}
v_reusejp_1312_:
{
return v___x_1313_;
}
}
}
}
else
{
lean_object* v_toSignature_1316_; lean_object* v_params_1317_; size_t v_sz_1318_; size_t v___x_1319_; lean_object* v___x_1320_; uint8_t v___x_1321_; lean_object* v___x_1322_; lean_object* v___x_1323_; lean_object* v___x_1324_; 
v_toSignature_1316_ = lean_ctor_get(v_decl_1272_, 0);
lean_inc_ref(v_toSignature_1316_);
lean_dec_ref(v_decl_1272_);
v_params_1317_ = lean_ctor_get(v_toSignature_1316_, 3);
lean_inc_ref(v_params_1317_);
lean_dec_ref(v_toSignature_1316_);
v_sz_1318_ = lean_array_size(v_params_1317_);
v___x_1319_ = ((size_t)0ULL);
v___x_1320_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(v_sz_1318_, v___x_1319_, v_params_1317_);
v___x_1321_ = 0;
v___x_1322_ = lean_box(v___x_1321_);
v___x_1323_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1323_, 0, v___x_1320_);
lean_ctor_set(v___x_1323_, 1, v___x_1322_);
v___x_1324_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1324_, 0, v___x_1323_);
return v___x_1324_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse___boxed(lean_object* v_decl_1325_, lean_object* v_assumed_1326_, lean_object* v_a_1327_, lean_object* v_a_1328_, lean_object* v_a_1329_, lean_object* v_a_1330_, lean_object* v_a_1331_){
_start:
{
lean_object* v_res_1332_; 
v_res_1332_ = l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse(v_decl_1325_, v_assumed_1326_, v_a_1327_, v_a_1328_, v_a_1329_, v_a_1330_);
lean_dec(v_a_1330_);
lean_dec_ref(v_a_1329_);
lean_dec(v_a_1328_);
lean_dec_ref(v_a_1327_);
lean_dec(v_assumed_1326_);
return v_res_1332_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0(lean_object* v___x_1333_, lean_object* v_n_1334_, lean_object* v_j_1335_, lean_object* v_a_1336_, lean_object* v_a_1337_){
_start:
{
lean_object* v___x_1338_; 
v___x_1338_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(v___x_1333_, v_n_1334_, v_j_1335_, v_a_1337_);
return v___x_1338_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___boxed(lean_object* v___x_1339_, lean_object* v_n_1340_, lean_object* v_j_1341_, lean_object* v_a_1342_, lean_object* v_a_1343_){
_start:
{
lean_object* v_res_1344_; 
v_res_1344_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0(v___x_1339_, v_n_1340_, v_j_1341_, v_a_1342_, v_a_1343_);
lean_dec(v_n_1340_);
lean_dec_ref(v___x_1339_);
return v_res_1344_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0(lean_object* v_as_1345_, size_t v_i_1346_, size_t v_stop_1347_, lean_object* v_b_1348_){
_start:
{
lean_object* v___y_1350_; uint8_t v___x_1354_; 
v___x_1354_ = lean_usize_dec_eq(v_i_1346_, v_stop_1347_);
if (v___x_1354_ == 0)
{
lean_object* v___x_1355_; uint8_t v___x_1356_; 
v___x_1355_ = lean_array_uget_borrowed(v_as_1345_, v_i_1346_);
v___x_1356_ = lean_unbox(v___x_1355_);
if (v___x_1356_ == 0)
{
lean_object* v___x_1357_; 
lean_inc(v___x_1355_);
v___x_1357_ = lean_array_push(v_b_1348_, v___x_1355_);
v___y_1350_ = v___x_1357_;
goto v___jp_1349_;
}
else
{
v___y_1350_ = v_b_1348_;
goto v___jp_1349_;
}
}
else
{
return v_b_1348_;
}
v___jp_1349_:
{
size_t v___x_1351_; size_t v___x_1352_; 
v___x_1351_ = ((size_t)1ULL);
v___x_1352_ = lean_usize_add(v_i_1346_, v___x_1351_);
v_i_1346_ = v___x_1352_;
v_b_1348_ = v___y_1350_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0___boxed(lean_object* v_as_1358_, lean_object* v_i_1359_, lean_object* v_stop_1360_, lean_object* v_b_1361_){
_start:
{
size_t v_i_boxed_1362_; size_t v_stop_boxed_1363_; lean_object* v_res_1364_; 
v_i_boxed_1362_ = lean_unbox_usize(v_i_1359_);
lean_dec(v_i_1359_);
v_stop_boxed_1363_ = lean_unbox_usize(v_stop_1360_);
lean_dec(v_stop_1360_);
v_res_1364_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0(v_as_1358_, v_i_boxed_1362_, v_stop_boxed_1363_, v_b_1361_);
lean_dec_ref(v_as_1358_);
return v_res_1364_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats(lean_object* v_decl_1369_, lean_object* v_a_1370_, lean_object* v_a_1371_, lean_object* v_a_1372_, lean_object* v_a_1373_){
_start:
{
lean_object* v_value_1375_; 
v_value_1375_ = lean_ctor_get(v_decl_1369_, 1);
lean_inc_ref(v_value_1375_);
if (lean_obj_tag(v_value_1375_) == 0)
{
lean_object* v_toSignature_1376_; lean_object* v_code_1377_; lean_object* v_params_1378_; lean_object* v___x_1379_; lean_object* v_n_1380_; lean_object* v_derived_1381_; size_t v_sz_1382_; size_t v___x_1383_; lean_object* v___x_1384_; uint8_t v___x_1385_; uint8_t v___x_1386_; lean_object* v___x_1387_; lean_object* v___x_1388_; lean_object* v___x_1389_; 
v_toSignature_1376_ = lean_ctor_get(v_decl_1369_, 0);
lean_inc_ref(v_toSignature_1376_);
lean_dec_ref(v_decl_1369_);
v_code_1377_ = lean_ctor_get(v_value_1375_, 0);
lean_inc_ref(v_code_1377_);
lean_dec_ref_known(v_value_1375_, 1);
v_params_1378_ = lean_ctor_get(v_toSignature_1376_, 3);
lean_inc_ref(v_params_1378_);
lean_dec_ref(v_toSignature_1376_);
v___x_1379_ = lean_box(1);
v_n_1380_ = lean_array_get_size(v_params_1378_);
v_derived_1381_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__0___redArg(v_params_1378_, v_n_1380_, v_n_1380_, v___x_1379_);
v_sz_1382_ = lean_array_size(v_params_1378_);
v___x_1383_ = ((size_t)0ULL);
v___x_1384_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_Lend_analyse_spec__1(v_sz_1382_, v___x_1383_, v_params_1378_);
v___x_1385_ = 0;
v___x_1386_ = 1;
v___x_1387_ = lean_alloc_ctor(0, 4, 2);
lean_ctor_set(v___x_1387_, 0, v_derived_1381_);
lean_ctor_set(v___x_1387_, 1, v___x_1384_);
lean_ctor_set(v___x_1387_, 2, v_n_1380_);
lean_ctor_set(v___x_1387_, 3, v___x_1379_);
lean_ctor_set_uint8(v___x_1387_, sizeof(void*)*4, v___x_1385_);
lean_ctor_set_uint8(v___x_1387_, sizeof(void*)*4 + 1, v___x_1386_);
v___x_1388_ = lean_st_mk_ref(v___x_1387_);
v___x_1389_ = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_Lend_visit(v_code_1377_, v___x_1379_, v___x_1388_, v_a_1370_, v_a_1371_, v_a_1372_, v_a_1373_);
if (lean_obj_tag(v___x_1389_) == 0)
{
lean_object* v___x_1391_; uint8_t v_isShared_1392_; uint8_t v_isSharedCheck_1410_; 
v_isSharedCheck_1410_ = !lean_is_exclusive(v___x_1389_);
if (v_isSharedCheck_1410_ == 0)
{
lean_object* v_unused_1411_; 
v_unused_1411_ = lean_ctor_get(v___x_1389_, 0);
lean_dec(v_unused_1411_);
v___x_1391_ = v___x_1389_;
v_isShared_1392_ = v_isSharedCheck_1410_;
goto v_resetjp_1390_;
}
else
{
lean_dec(v___x_1389_);
v___x_1391_ = lean_box(0);
v_isShared_1392_ = v_isSharedCheck_1410_;
goto v_resetjp_1390_;
}
v_resetjp_1390_:
{
lean_object* v___x_1393_; lean_object* v_kept_1394_; lean_object* v___x_1395_; lean_object* v___x_1396_; lean_object* v___x_1397_; lean_object* v___y_1399_; lean_object* v___x_1405_; lean_object* v___x_1406_; uint8_t v___x_1407_; 
v___x_1393_ = lean_st_ref_get(v___x_1388_);
lean_dec(v___x_1388_);
v_kept_1394_ = lean_ctor_get(v___x_1393_, 1);
lean_inc_ref(v_kept_1394_);
lean_dec(v___x_1393_);
v___x_1395_ = lean_array_get_size(v_kept_1394_);
v___x_1396_ = l_Array_extract___redArg(v_kept_1394_, v_n_1380_, v___x_1395_);
lean_dec_ref(v_kept_1394_);
v___x_1397_ = lean_array_get_size(v___x_1396_);
v___x_1405_ = lean_unsigned_to_nat(0u);
v___x_1406_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__0));
v___x_1407_ = lean_nat_dec_lt(v___x_1405_, v___x_1397_);
if (v___x_1407_ == 0)
{
lean_dec_ref(v___x_1396_);
v___y_1399_ = v___x_1406_;
goto v___jp_1398_;
}
else
{
size_t v___x_1408_; lean_object* v___x_1409_; 
v___x_1408_ = lean_usize_of_nat(v___x_1397_);
v___x_1409_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Lend_allocStats_spec__0(v___x_1396_, v___x_1383_, v___x_1408_, v___x_1406_);
lean_dec_ref(v___x_1396_);
v___y_1399_ = v___x_1409_;
goto v___jp_1398_;
}
v___jp_1398_:
{
lean_object* v___x_1400_; lean_object* v___x_1401_; lean_object* v___x_1403_; 
v___x_1400_ = lean_array_get_size(v___y_1399_);
lean_dec_ref(v___y_1399_);
v___x_1401_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1401_, 0, v___x_1397_);
lean_ctor_set(v___x_1401_, 1, v___x_1400_);
if (v_isShared_1392_ == 0)
{
lean_ctor_set(v___x_1391_, 0, v___x_1401_);
v___x_1403_ = v___x_1391_;
goto v_reusejp_1402_;
}
else
{
lean_object* v_reuseFailAlloc_1404_; 
v_reuseFailAlloc_1404_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1404_, 0, v___x_1401_);
v___x_1403_ = v_reuseFailAlloc_1404_;
goto v_reusejp_1402_;
}
v_reusejp_1402_:
{
return v___x_1403_;
}
}
}
}
else
{
lean_object* v_a_1412_; lean_object* v___x_1414_; uint8_t v_isShared_1415_; uint8_t v_isSharedCheck_1419_; 
lean_dec(v___x_1388_);
v_a_1412_ = lean_ctor_get(v___x_1389_, 0);
v_isSharedCheck_1419_ = !lean_is_exclusive(v___x_1389_);
if (v_isSharedCheck_1419_ == 0)
{
v___x_1414_ = v___x_1389_;
v_isShared_1415_ = v_isSharedCheck_1419_;
goto v_resetjp_1413_;
}
else
{
lean_inc(v_a_1412_);
lean_dec(v___x_1389_);
v___x_1414_ = lean_box(0);
v_isShared_1415_ = v_isSharedCheck_1419_;
goto v_resetjp_1413_;
}
v_resetjp_1413_:
{
lean_object* v___x_1417_; 
if (v_isShared_1415_ == 0)
{
v___x_1417_ = v___x_1414_;
goto v_reusejp_1416_;
}
else
{
lean_object* v_reuseFailAlloc_1418_; 
v_reuseFailAlloc_1418_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1418_, 0, v_a_1412_);
v___x_1417_ = v_reuseFailAlloc_1418_;
goto v_reusejp_1416_;
}
v_reusejp_1416_:
{
return v___x_1417_;
}
}
}
}
else
{
lean_object* v___x_1420_; lean_object* v___x_1421_; 
lean_dec_ref(v_value_1375_);
lean_dec_ref(v_decl_1369_);
v___x_1420_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___closed__1));
v___x_1421_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1421_, 0, v___x_1420_);
return v___x_1421_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats___boxed(lean_object* v_decl_1422_, lean_object* v_a_1423_, lean_object* v_a_1424_, lean_object* v_a_1425_, lean_object* v_a_1426_, lean_object* v_a_1427_){
_start:
{
lean_object* v_res_1428_; 
v_res_1428_ = l_Lean_Compiler_LCNF_Uniqueness_Lend_allocStats(v_decl_1422_, v_a_1423_, v_a_1424_, v_a_1425_, v_a_1426_);
lean_dec(v_a_1426_);
lean_dec_ref(v_a_1425_);
lean_dec(v_a_1424_);
lean_dec_ref(v_a_1423_);
return v_res_1428_;
}
}
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg(lean_object* v_xs_1429_, lean_object* v_ys_1430_, lean_object* v_x_1431_){
_start:
{
lean_object* v_zero_1432_; uint8_t v_isZero_1433_; 
v_zero_1432_ = lean_unsigned_to_nat(0u);
v_isZero_1433_ = lean_nat_dec_eq(v_x_1431_, v_zero_1432_);
if (v_isZero_1433_ == 1)
{
lean_dec(v_x_1431_);
return v_isZero_1433_;
}
else
{
lean_object* v_one_1434_; lean_object* v_n_1435_; lean_object* v___x_1436_; lean_object* v___x_1437_; uint8_t v___x_1438_; 
v_one_1434_ = lean_unsigned_to_nat(1u);
v_n_1435_ = lean_nat_sub(v_x_1431_, v_one_1434_);
lean_dec(v_x_1431_);
v___x_1436_ = lean_array_fget_borrowed(v_xs_1429_, v_n_1435_);
v___x_1437_ = lean_array_fget_borrowed(v_ys_1430_, v_n_1435_);
v___x_1438_ = lean_unbox(v___x_1437_);
if (v___x_1438_ == 0)
{
uint8_t v___x_1439_; 
v___x_1439_ = lean_unbox(v___x_1436_);
if (v___x_1439_ == 0)
{
v_x_1431_ = v_n_1435_;
goto _start;
}
else
{
uint8_t v___x_1441_; 
lean_dec(v_n_1435_);
v___x_1441_ = lean_unbox(v___x_1437_);
return v___x_1441_;
}
}
else
{
uint8_t v___x_1442_; 
v___x_1442_ = lean_unbox(v___x_1436_);
if (v___x_1442_ == 0)
{
uint8_t v___x_1443_; 
lean_dec(v_n_1435_);
v___x_1443_ = lean_unbox(v___x_1436_);
return v___x_1443_;
}
else
{
v_x_1431_ = v_n_1435_;
goto _start;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg___boxed(lean_object* v_xs_1445_, lean_object* v_ys_1446_, lean_object* v_x_1447_){
_start:
{
uint8_t v_res_1448_; lean_object* v_r_1449_; 
v_res_1448_ = l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg(v_xs_1445_, v_ys_1446_, v_x_1447_);
lean_dec_ref(v_ys_1446_);
lean_dec_ref(v_xs_1445_);
v_r_1449_ = lean_box(v_res_1448_);
return v_r_1449_;
}
}
LEAN_EXPORT uint8_t l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2(lean_object* v_x_1450_, lean_object* v_x_1451_){
_start:
{
if (lean_obj_tag(v_x_1450_) == 0)
{
if (lean_obj_tag(v_x_1451_) == 0)
{
uint8_t v___x_1452_; 
v___x_1452_ = 1;
return v___x_1452_;
}
else
{
uint8_t v___x_1453_; 
v___x_1453_ = 0;
return v___x_1453_;
}
}
else
{
if (lean_obj_tag(v_x_1451_) == 0)
{
uint8_t v___x_1454_; 
v___x_1454_ = 0;
return v___x_1454_;
}
else
{
lean_object* v_val_1455_; lean_object* v_val_1456_; lean_object* v___x_1457_; lean_object* v___x_1458_; uint8_t v___x_1459_; 
v_val_1455_ = lean_ctor_get(v_x_1450_, 0);
v_val_1456_ = lean_ctor_get(v_x_1451_, 0);
v___x_1457_ = lean_array_get_size(v_val_1455_);
v___x_1458_ = lean_array_get_size(v_val_1456_);
v___x_1459_ = lean_nat_dec_eq(v___x_1457_, v___x_1458_);
if (v___x_1459_ == 0)
{
return v___x_1459_;
}
else
{
uint8_t v___x_1460_; 
v___x_1460_ = l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg(v_val_1455_, v_val_1456_, v___x_1457_);
return v___x_1460_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2___boxed(lean_object* v_x_1461_, lean_object* v_x_1462_){
_start:
{
uint8_t v_res_1463_; lean_object* v_r_1464_; 
v_res_1463_ = l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2(v_x_1461_, v_x_1462_);
lean_dec(v_x_1462_);
lean_dec(v_x_1461_);
v_r_1464_ = lean_box(v_res_1463_);
return v_r_1464_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3(lean_object* v_as_1465_, size_t v_sz_1466_, size_t v_i_1467_, lean_object* v_b_1468_, lean_object* v___y_1469_, lean_object* v___y_1470_, lean_object* v___y_1471_, lean_object* v___y_1472_){
_start:
{
lean_object* v_a_1475_; uint8_t v___x_1479_; 
v___x_1479_ = lean_usize_dec_lt(v_i_1467_, v_sz_1466_);
if (v___x_1479_ == 0)
{
lean_object* v___x_1480_; 
v___x_1480_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1480_, 0, v_b_1468_);
return v___x_1480_;
}
else
{
lean_object* v_snd_1481_; lean_object* v_fst_1482_; lean_object* v_fst_1483_; lean_object* v_snd_1484_; lean_object* v___x_1486_; uint8_t v_isShared_1487_; uint8_t v_isSharedCheck_1530_; 
v_snd_1481_ = lean_ctor_get(v_b_1468_, 1);
lean_inc(v_snd_1481_);
v_fst_1482_ = lean_ctor_get(v_b_1468_, 0);
lean_inc(v_fst_1482_);
lean_dec_ref(v_b_1468_);
v_fst_1483_ = lean_ctor_get(v_snd_1481_, 0);
v_snd_1484_ = lean_ctor_get(v_snd_1481_, 1);
v_isSharedCheck_1530_ = !lean_is_exclusive(v_snd_1481_);
if (v_isSharedCheck_1530_ == 0)
{
v___x_1486_ = v_snd_1481_;
v_isShared_1487_ = v_isSharedCheck_1530_;
goto v_resetjp_1485_;
}
else
{
lean_inc(v_snd_1484_);
lean_inc(v_fst_1483_);
lean_dec(v_snd_1481_);
v___x_1486_ = lean_box(0);
v_isShared_1487_ = v_isSharedCheck_1530_;
goto v_resetjp_1485_;
}
v_resetjp_1485_:
{
lean_object* v_a_1488_; lean_object* v___x_1489_; 
v_a_1488_ = lean_array_uget_borrowed(v_as_1465_, v_i_1467_);
lean_inc(v_a_1488_);
v___x_1489_ = l_Lean_Compiler_LCNF_Uniqueness_Lend_analyse(v_a_1488_, v_fst_1482_, v___y_1469_, v___y_1470_, v___y_1471_, v___y_1472_);
if (lean_obj_tag(v___x_1489_) == 0)
{
lean_object* v_a_1490_; lean_object* v_fst_1491_; lean_object* v_snd_1492_; lean_object* v___x_1494_; uint8_t v_isShared_1495_; uint8_t v_isSharedCheck_1521_; 
v_a_1490_ = lean_ctor_get(v___x_1489_, 0);
lean_inc(v_a_1490_);
lean_dec_ref_known(v___x_1489_, 1);
v_fst_1491_ = lean_ctor_get(v_a_1490_, 0);
v_snd_1492_ = lean_ctor_get(v_a_1490_, 1);
v_isSharedCheck_1521_ = !lean_is_exclusive(v_a_1490_);
if (v_isSharedCheck_1521_ == 0)
{
v___x_1494_ = v_a_1490_;
v_isShared_1495_ = v_isSharedCheck_1521_;
goto v_resetjp_1493_;
}
else
{
lean_inc(v_snd_1492_);
lean_inc(v_fst_1491_);
lean_dec(v_a_1490_);
v___x_1494_ = lean_box(0);
v_isShared_1495_ = v_isSharedCheck_1521_;
goto v_resetjp_1493_;
}
v_resetjp_1493_:
{
uint8_t v___y_1497_; uint8_t v___x_1519_; 
v___x_1519_ = lean_unbox(v_snd_1484_);
lean_dec(v_snd_1484_);
if (v___x_1519_ == 0)
{
uint8_t v___x_1520_; 
v___x_1520_ = lean_unbox(v_snd_1492_);
lean_dec(v_snd_1492_);
v___y_1497_ = v___x_1520_;
goto v___jp_1496_;
}
else
{
lean_dec(v_snd_1492_);
v___y_1497_ = v___x_1479_;
goto v___jp_1496_;
}
v___jp_1496_:
{
lean_object* v_toSignature_1498_; lean_object* v_name_1499_; lean_object* v___x_1500_; lean_object* v___x_1501_; uint8_t v___x_1502_; 
v_toSignature_1498_ = lean_ctor_get(v_a_1488_, 0);
v_name_1499_ = lean_ctor_get(v_toSignature_1498_, 0);
v___x_1500_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v_fst_1482_, v_name_1499_);
lean_inc(v_fst_1491_);
v___x_1501_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1501_, 0, v_fst_1491_);
v___x_1502_ = l_instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2(v___x_1500_, v___x_1501_);
lean_dec_ref_known(v___x_1501_, 1);
lean_dec(v___x_1500_);
if (v___x_1502_ == 0)
{
lean_object* v___x_1503_; lean_object* v___x_1504_; lean_object* v___x_1505_; lean_object* v___x_1507_; 
lean_dec(v_fst_1483_);
lean_inc(v_name_1499_);
v___x_1503_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_NameMap_insert_spec__0___redArg(v_name_1499_, v_fst_1491_, v_fst_1482_);
v___x_1504_ = lean_box(v___x_1479_);
v___x_1505_ = lean_box(v___y_1497_);
if (v_isShared_1495_ == 0)
{
lean_ctor_set(v___x_1494_, 1, v___x_1505_);
lean_ctor_set(v___x_1494_, 0, v___x_1504_);
v___x_1507_ = v___x_1494_;
goto v_reusejp_1506_;
}
else
{
lean_object* v_reuseFailAlloc_1511_; 
v_reuseFailAlloc_1511_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1511_, 0, v___x_1504_);
lean_ctor_set(v_reuseFailAlloc_1511_, 1, v___x_1505_);
v___x_1507_ = v_reuseFailAlloc_1511_;
goto v_reusejp_1506_;
}
v_reusejp_1506_:
{
lean_object* v___x_1509_; 
if (v_isShared_1487_ == 0)
{
lean_ctor_set(v___x_1486_, 1, v___x_1507_);
lean_ctor_set(v___x_1486_, 0, v___x_1503_);
v___x_1509_ = v___x_1486_;
goto v_reusejp_1508_;
}
else
{
lean_object* v_reuseFailAlloc_1510_; 
v_reuseFailAlloc_1510_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1510_, 0, v___x_1503_);
lean_ctor_set(v_reuseFailAlloc_1510_, 1, v___x_1507_);
v___x_1509_ = v_reuseFailAlloc_1510_;
goto v_reusejp_1508_;
}
v_reusejp_1508_:
{
v_a_1475_ = v___x_1509_;
goto v___jp_1474_;
}
}
}
else
{
lean_object* v___x_1512_; lean_object* v___x_1514_; 
lean_dec(v_fst_1491_);
v___x_1512_ = lean_box(v___y_1497_);
if (v_isShared_1495_ == 0)
{
lean_ctor_set(v___x_1494_, 1, v___x_1512_);
lean_ctor_set(v___x_1494_, 0, v_fst_1483_);
v___x_1514_ = v___x_1494_;
goto v_reusejp_1513_;
}
else
{
lean_object* v_reuseFailAlloc_1518_; 
v_reuseFailAlloc_1518_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1518_, 0, v_fst_1483_);
lean_ctor_set(v_reuseFailAlloc_1518_, 1, v___x_1512_);
v___x_1514_ = v_reuseFailAlloc_1518_;
goto v_reusejp_1513_;
}
v_reusejp_1513_:
{
lean_object* v___x_1516_; 
if (v_isShared_1487_ == 0)
{
lean_ctor_set(v___x_1486_, 1, v___x_1514_);
lean_ctor_set(v___x_1486_, 0, v_fst_1482_);
v___x_1516_ = v___x_1486_;
goto v_reusejp_1515_;
}
else
{
lean_object* v_reuseFailAlloc_1517_; 
v_reuseFailAlloc_1517_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1517_, 0, v_fst_1482_);
lean_ctor_set(v_reuseFailAlloc_1517_, 1, v___x_1514_);
v___x_1516_ = v_reuseFailAlloc_1517_;
goto v_reusejp_1515_;
}
v_reusejp_1515_:
{
v_a_1475_ = v___x_1516_;
goto v___jp_1474_;
}
}
}
}
}
}
else
{
lean_object* v_a_1522_; lean_object* v___x_1524_; uint8_t v_isShared_1525_; uint8_t v_isSharedCheck_1529_; 
lean_del_object(v___x_1486_);
lean_dec(v_snd_1484_);
lean_dec(v_fst_1483_);
lean_dec(v_fst_1482_);
v_a_1522_ = lean_ctor_get(v___x_1489_, 0);
v_isSharedCheck_1529_ = !lean_is_exclusive(v___x_1489_);
if (v_isSharedCheck_1529_ == 0)
{
v___x_1524_ = v___x_1489_;
v_isShared_1525_ = v_isSharedCheck_1529_;
goto v_resetjp_1523_;
}
else
{
lean_inc(v_a_1522_);
lean_dec(v___x_1489_);
v___x_1524_ = lean_box(0);
v_isShared_1525_ = v_isSharedCheck_1529_;
goto v_resetjp_1523_;
}
v_resetjp_1523_:
{
lean_object* v___x_1527_; 
if (v_isShared_1525_ == 0)
{
v___x_1527_ = v___x_1524_;
goto v_reusejp_1526_;
}
else
{
lean_object* v_reuseFailAlloc_1528_; 
v_reuseFailAlloc_1528_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1528_, 0, v_a_1522_);
v___x_1527_ = v_reuseFailAlloc_1528_;
goto v_reusejp_1526_;
}
v_reusejp_1526_:
{
return v___x_1527_;
}
}
}
}
}
v___jp_1474_:
{
size_t v___x_1476_; size_t v___x_1477_; 
v___x_1476_ = ((size_t)1ULL);
v___x_1477_ = lean_usize_add(v_i_1467_, v___x_1476_);
v_i_1467_ = v___x_1477_;
v_b_1468_ = v_a_1475_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3___boxed(lean_object* v_as_1531_, lean_object* v_sz_1532_, lean_object* v_i_1533_, lean_object* v_b_1534_, lean_object* v___y_1535_, lean_object* v___y_1536_, lean_object* v___y_1537_, lean_object* v___y_1538_, lean_object* v___y_1539_){
_start:
{
size_t v_sz_boxed_1540_; size_t v_i_boxed_1541_; lean_object* v_res_1542_; 
v_sz_boxed_1540_ = lean_unbox_usize(v_sz_1532_);
lean_dec(v_sz_1532_);
v_i_boxed_1541_ = lean_unbox_usize(v_i_1533_);
lean_dec(v_i_1533_);
v_res_1542_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3(v_as_1531_, v_sz_boxed_1540_, v_i_boxed_1541_, v_b_1534_, v___y_1535_, v___y_1536_, v___y_1537_, v___y_1538_);
lean_dec(v___y_1538_);
lean_dec_ref(v___y_1537_);
lean_dec(v___y_1536_);
lean_dec_ref(v___y_1535_);
lean_dec_ref(v_as_1531_);
return v_res_1542_;
}
}
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg(lean_object* v_decls_1547_, lean_object* v_a_1548_, lean_object* v___y_1549_, lean_object* v___y_1550_, lean_object* v___y_1551_, lean_object* v___y_1552_){
_start:
{
lean_object* v_snd_1554_; uint8_t v___x_1555_; 
v_snd_1554_ = lean_ctor_get(v_a_1548_, 1);
v___x_1555_ = lean_unbox(v_snd_1554_);
if (v___x_1555_ == 0)
{
lean_object* v_fst_1556_; lean_object* v___x_1558_; uint8_t v_isShared_1559_; uint8_t v_isSharedCheck_1564_; 
lean_inc(v_snd_1554_);
v_fst_1556_ = lean_ctor_get(v_a_1548_, 0);
v_isSharedCheck_1564_ = !lean_is_exclusive(v_a_1548_);
if (v_isSharedCheck_1564_ == 0)
{
lean_object* v_unused_1565_; 
v_unused_1565_ = lean_ctor_get(v_a_1548_, 1);
lean_dec(v_unused_1565_);
v___x_1558_ = v_a_1548_;
v_isShared_1559_ = v_isSharedCheck_1564_;
goto v_resetjp_1557_;
}
else
{
lean_inc(v_fst_1556_);
lean_dec(v_a_1548_);
v___x_1558_ = lean_box(0);
v_isShared_1559_ = v_isSharedCheck_1564_;
goto v_resetjp_1557_;
}
v_resetjp_1557_:
{
lean_object* v___x_1561_; 
if (v_isShared_1559_ == 0)
{
v___x_1561_ = v___x_1558_;
goto v_reusejp_1560_;
}
else
{
lean_object* v_reuseFailAlloc_1563_; 
v_reuseFailAlloc_1563_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1563_, 0, v_fst_1556_);
lean_ctor_set(v_reuseFailAlloc_1563_, 1, v_snd_1554_);
v___x_1561_ = v_reuseFailAlloc_1563_;
goto v_reusejp_1560_;
}
v_reusejp_1560_:
{
lean_object* v___x_1562_; 
v___x_1562_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1562_, 0, v___x_1561_);
return v___x_1562_;
}
}
}
else
{
lean_object* v_fst_1566_; lean_object* v___x_1568_; uint8_t v_isShared_1569_; uint8_t v_isSharedCheck_1604_; 
v_fst_1566_ = lean_ctor_get(v_a_1548_, 0);
v_isSharedCheck_1604_ = !lean_is_exclusive(v_a_1548_);
if (v_isSharedCheck_1604_ == 0)
{
lean_object* v_unused_1605_; 
v_unused_1605_ = lean_ctor_get(v_a_1548_, 1);
lean_dec(v_unused_1605_);
v___x_1568_ = v_a_1548_;
v_isShared_1569_ = v_isSharedCheck_1604_;
goto v_resetjp_1567_;
}
else
{
lean_inc(v_fst_1566_);
lean_dec(v_a_1548_);
v___x_1568_ = lean_box(0);
v_isShared_1569_ = v_isSharedCheck_1604_;
goto v_resetjp_1567_;
}
v_resetjp_1567_:
{
uint8_t v___x_1570_; lean_object* v___x_1571_; lean_object* v___x_1573_; 
v___x_1570_ = 0;
v___x_1571_ = ((lean_object*)(l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___closed__0));
if (v_isShared_1569_ == 0)
{
lean_ctor_set(v___x_1568_, 1, v___x_1571_);
v___x_1573_ = v___x_1568_;
goto v_reusejp_1572_;
}
else
{
lean_object* v_reuseFailAlloc_1603_; 
v_reuseFailAlloc_1603_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1603_, 0, v_fst_1566_);
lean_ctor_set(v_reuseFailAlloc_1603_, 1, v___x_1571_);
v___x_1573_ = v_reuseFailAlloc_1603_;
goto v_reusejp_1572_;
}
v_reusejp_1572_:
{
size_t v_sz_1574_; size_t v___x_1575_; lean_object* v___x_1576_; 
v_sz_1574_ = lean_array_size(v_decls_1547_);
v___x_1575_ = ((size_t)0ULL);
v___x_1576_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__3(v_decls_1547_, v_sz_1574_, v___x_1575_, v___x_1573_, v___y_1549_, v___y_1550_, v___y_1551_, v___y_1552_);
if (lean_obj_tag(v___x_1576_) == 0)
{
lean_object* v_a_1577_; lean_object* v_fst_1578_; lean_object* v_snd_1579_; lean_object* v___x_1581_; uint8_t v_isShared_1582_; uint8_t v_isSharedCheck_1594_; 
v_a_1577_ = lean_ctor_get(v___x_1576_, 0);
lean_inc(v_a_1577_);
lean_dec_ref_known(v___x_1576_, 1);
v_fst_1578_ = lean_ctor_get(v_a_1577_, 0);
v_snd_1579_ = lean_ctor_get(v_a_1577_, 1);
v_isSharedCheck_1594_ = !lean_is_exclusive(v_a_1577_);
if (v_isSharedCheck_1594_ == 0)
{
v___x_1581_ = v_a_1577_;
v_isShared_1582_ = v_isSharedCheck_1594_;
goto v_resetjp_1580_;
}
else
{
lean_inc(v_snd_1579_);
lean_inc(v_fst_1578_);
lean_dec(v_a_1577_);
v___x_1581_ = lean_box(0);
v_isShared_1582_ = v_isSharedCheck_1594_;
goto v_resetjp_1580_;
}
v_resetjp_1580_:
{
uint8_t v___y_1584_; lean_object* v_fst_1590_; uint8_t v___x_1591_; 
v_fst_1590_ = lean_ctor_get(v_snd_1579_, 0);
v___x_1591_ = lean_unbox(v_fst_1590_);
if (v___x_1591_ == 0)
{
lean_dec(v_snd_1579_);
v___y_1584_ = v___x_1570_;
goto v___jp_1583_;
}
else
{
lean_object* v_snd_1592_; uint8_t v___x_1593_; 
v_snd_1592_ = lean_ctor_get(v_snd_1579_, 1);
lean_inc(v_snd_1592_);
lean_dec(v_snd_1579_);
v___x_1593_ = lean_unbox(v_snd_1592_);
lean_dec(v_snd_1592_);
v___y_1584_ = v___x_1593_;
goto v___jp_1583_;
}
v___jp_1583_:
{
lean_object* v___x_1585_; lean_object* v___x_1587_; 
v___x_1585_ = lean_box(v___y_1584_);
if (v_isShared_1582_ == 0)
{
lean_ctor_set(v___x_1581_, 1, v___x_1585_);
v___x_1587_ = v___x_1581_;
goto v_reusejp_1586_;
}
else
{
lean_object* v_reuseFailAlloc_1589_; 
v_reuseFailAlloc_1589_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1589_, 0, v_fst_1578_);
lean_ctor_set(v_reuseFailAlloc_1589_, 1, v___x_1585_);
v___x_1587_ = v_reuseFailAlloc_1589_;
goto v_reusejp_1586_;
}
v_reusejp_1586_:
{
v_a_1548_ = v___x_1587_;
goto _start;
}
}
}
}
else
{
lean_object* v_a_1595_; lean_object* v___x_1597_; uint8_t v_isShared_1598_; uint8_t v_isSharedCheck_1602_; 
v_a_1595_ = lean_ctor_get(v___x_1576_, 0);
v_isSharedCheck_1602_ = !lean_is_exclusive(v___x_1576_);
if (v_isSharedCheck_1602_ == 0)
{
v___x_1597_ = v___x_1576_;
v_isShared_1598_ = v_isSharedCheck_1602_;
goto v_resetjp_1596_;
}
else
{
lean_inc(v_a_1595_);
lean_dec(v___x_1576_);
v___x_1597_ = lean_box(0);
v_isShared_1598_ = v_isSharedCheck_1602_;
goto v_resetjp_1596_;
}
v_resetjp_1596_:
{
lean_object* v___x_1600_; 
if (v_isShared_1598_ == 0)
{
v___x_1600_ = v___x_1597_;
goto v_reusejp_1599_;
}
else
{
lean_object* v_reuseFailAlloc_1601_; 
v_reuseFailAlloc_1601_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1601_, 0, v_a_1595_);
v___x_1600_ = v_reuseFailAlloc_1601_;
goto v_reusejp_1599_;
}
v_reusejp_1599_:
{
return v___x_1600_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg___boxed(lean_object* v_decls_1606_, lean_object* v_a_1607_, lean_object* v___y_1608_, lean_object* v___y_1609_, lean_object* v___y_1610_, lean_object* v___y_1611_, lean_object* v___y_1612_){
_start:
{
lean_object* v_res_1613_; 
v_res_1613_ = l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg(v_decls_1606_, v_a_1607_, v___y_1608_, v___y_1609_, v___y_1610_, v___y_1611_);
lean_dec(v___y_1611_);
lean_dec_ref(v___y_1610_);
lean_dec(v___y_1609_);
lean_dec_ref(v___y_1608_);
lean_dec_ref(v_decls_1606_);
return v_res_1613_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0(size_t v_sz_1614_, size_t v_i_1615_, lean_object* v_bs_1616_){
_start:
{
uint8_t v___x_1617_; 
v___x_1617_ = lean_usize_dec_lt(v_i_1615_, v_sz_1614_);
if (v___x_1617_ == 0)
{
return v_bs_1616_;
}
else
{
lean_object* v___x_1618_; lean_object* v_bs_x27_1619_; size_t v___x_1620_; size_t v___x_1621_; lean_object* v___x_1622_; lean_object* v___x_1623_; 
v___x_1618_ = lean_unsigned_to_nat(0u);
v_bs_x27_1619_ = lean_array_uset(v_bs_1616_, v_i_1615_, v___x_1618_);
v___x_1620_ = ((size_t)1ULL);
v___x_1621_ = lean_usize_add(v_i_1615_, v___x_1620_);
v___x_1622_ = lean_box(v___x_1617_);
v___x_1623_ = lean_array_uset(v_bs_x27_1619_, v_i_1615_, v___x_1622_);
v_i_1615_ = v___x_1621_;
v_bs_1616_ = v___x_1623_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0___boxed(lean_object* v_sz_1625_, lean_object* v_i_1626_, lean_object* v_bs_1627_){
_start:
{
size_t v_sz_boxed_1628_; size_t v_i_boxed_1629_; lean_object* v_res_1630_; 
v_sz_boxed_1628_ = lean_unbox_usize(v_sz_1625_);
lean_dec(v_sz_1625_);
v_i_boxed_1629_ = lean_unbox_usize(v_i_1626_);
lean_dec(v_i_1626_);
v_res_1630_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0(v_sz_boxed_1628_, v_i_boxed_1629_, v_bs_1627_);
return v_res_1630_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg(lean_object* v_as_1631_, size_t v_sz_1632_, size_t v_i_1633_, lean_object* v_b_1634_){
_start:
{
uint8_t v___x_1636_; 
v___x_1636_ = lean_usize_dec_lt(v_i_1633_, v_sz_1632_);
if (v___x_1636_ == 0)
{
lean_object* v___x_1637_; 
v___x_1637_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1637_, 0, v_b_1634_);
return v___x_1637_;
}
else
{
lean_object* v_a_1638_; lean_object* v_toSignature_1639_; lean_object* v_name_1640_; lean_object* v_params_1641_; size_t v_sz_1642_; size_t v___x_1643_; lean_object* v___x_1644_; lean_object* v___x_1645_; size_t v___x_1646_; size_t v___x_1647_; 
v_a_1638_ = lean_array_uget_borrowed(v_as_1631_, v_i_1633_);
v_toSignature_1639_ = lean_ctor_get(v_a_1638_, 0);
v_name_1640_ = lean_ctor_get(v_toSignature_1639_, 0);
v_params_1641_ = lean_ctor_get(v_toSignature_1639_, 3);
v_sz_1642_ = lean_array_size(v_params_1641_);
v___x_1643_ = ((size_t)0ULL);
lean_inc_ref(v_params_1641_);
v___x_1644_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__0(v_sz_1642_, v___x_1643_, v_params_1641_);
lean_inc(v_name_1640_);
v___x_1645_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_NameMap_insert_spec__0___redArg(v_name_1640_, v___x_1644_, v_b_1634_);
v___x_1646_ = ((size_t)1ULL);
v___x_1647_ = lean_usize_add(v_i_1633_, v___x_1646_);
v_i_1633_ = v___x_1647_;
v_b_1634_ = v___x_1645_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg___boxed(lean_object* v_as_1649_, lean_object* v_sz_1650_, lean_object* v_i_1651_, lean_object* v_b_1652_, lean_object* v___y_1653_){
_start:
{
size_t v_sz_boxed_1654_; size_t v_i_boxed_1655_; lean_object* v_res_1656_; 
v_sz_boxed_1654_ = lean_unbox_usize(v_sz_1650_);
lean_dec(v_sz_1650_);
v_i_boxed_1655_ = lean_unbox_usize(v_i_1651_);
lean_dec(v_i_1651_);
v_res_1656_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg(v_as_1649_, v_sz_boxed_1654_, v_i_boxed_1655_, v_b_1652_);
lean_dec_ref(v_as_1649_);
return v_res_1656_;
}
}
static lean_object* _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0(void){
_start:
{
lean_object* v___x_1657_; 
v___x_1657_ = l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
return v___x_1657_;
}
}
static lean_object* _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1(void){
_start:
{
lean_object* v___x_1658_; lean_object* v___x_1659_; 
v___x_1658_ = lean_obj_once(&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0, &l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0_once, _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__0);
v___x_1659_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1659_, 0, v___x_1658_);
return v___x_1659_;
}
}
static lean_object* _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2(void){
_start:
{
lean_object* v___x_1660_; lean_object* v___x_1661_; 
v___x_1660_ = lean_obj_once(&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1, &l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1_once, _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__1);
v___x_1661_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1661_, 0, v___x_1660_);
lean_ctor_set(v___x_1661_, 1, v___x_1660_);
return v___x_1661_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg(lean_object* v___x_1662_, lean_object* v_as_1663_, size_t v_sz_1664_, size_t v_i_1665_, lean_object* v_b_1666_, lean_object* v___y_1667_){
_start:
{
lean_object* v_a_1670_; uint8_t v___x_1674_; 
v___x_1674_ = lean_usize_dec_lt(v_i_1665_, v_sz_1664_);
if (v___x_1674_ == 0)
{
lean_object* v___x_1675_; 
v___x_1675_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1675_, 0, v_b_1666_);
return v___x_1675_;
}
else
{
lean_object* v_a_1676_; lean_object* v_toSignature_1677_; lean_object* v_value_1678_; lean_object* v___x_1679_; 
v_a_1676_ = lean_array_uget_borrowed(v_as_1663_, v_i_1665_);
v_toSignature_1677_ = lean_ctor_get(v_a_1676_, 0);
v_value_1678_ = lean_ctor_get(v_a_1676_, 1);
v___x_1679_ = lean_box(0);
if (lean_obj_tag(v_value_1678_) == 0)
{
lean_object* v_name_1680_; lean_object* v___x_1681_; 
v_name_1680_ = lean_ctor_get(v_toSignature_1677_, 0);
v___x_1681_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v___x_1662_, v_name_1680_);
if (lean_obj_tag(v___x_1681_) == 1)
{
lean_object* v_val_1682_; lean_object* v___x_1683_; lean_object* v_env_1684_; lean_object* v___x_1685_; lean_object* v_toEnvExtension_1686_; lean_object* v_asyncMode_1687_; uint8_t v___x_1688_; lean_object* v___x_1689_; 
v_val_1682_ = lean_ctor_get(v___x_1681_, 0);
lean_inc(v_val_1682_);
lean_dec_ref_known(v___x_1681_, 1);
v___x_1683_ = lean_st_ref_get(v___y_1667_);
v_env_1684_ = lean_ctor_get(v___x_1683_, 0);
lean_inc_ref(v_env_1684_);
lean_dec(v___x_1683_);
v___x_1685_ = l_Lean_Compiler_LCNF_Uniqueness_lendExt;
v_toEnvExtension_1686_ = lean_ctor_get(v___x_1685_, 0);
v_asyncMode_1687_ = lean_ctor_get(v_toEnvExtension_1686_, 2);
v___x_1688_ = 0;
lean_inc(v_name_1680_);
v___x_1689_ = l_Lean_MapDeclarationExtension_find_x3f___redArg(v___x_1685_, v_env_1684_, v_name_1680_, v_asyncMode_1687_, v___x_1688_);
if (lean_obj_tag(v___x_1689_) == 0)
{
uint8_t v___x_1690_; lean_object* v___x_1691_; lean_object* v_env_1692_; lean_object* v_nextMacroScope_1693_; lean_object* v_ngen_1694_; lean_object* v_auxDeclNGen_1695_; lean_object* v_traceState_1696_; lean_object* v_recordedDeps_1697_; lean_object* v_messages_1698_; lean_object* v_infoState_1699_; lean_object* v_snapshotTasks_1700_; lean_object* v___x_1702_; uint8_t v_isShared_1703_; uint8_t v_isSharedCheck_1710_; 
v___x_1690_ = 0;
v___x_1691_ = lean_st_ref_take(v___y_1667_);
v_env_1692_ = lean_ctor_get(v___x_1691_, 0);
v_nextMacroScope_1693_ = lean_ctor_get(v___x_1691_, 1);
v_ngen_1694_ = lean_ctor_get(v___x_1691_, 2);
v_auxDeclNGen_1695_ = lean_ctor_get(v___x_1691_, 3);
v_traceState_1696_ = lean_ctor_get(v___x_1691_, 4);
v_recordedDeps_1697_ = lean_ctor_get(v___x_1691_, 6);
v_messages_1698_ = lean_ctor_get(v___x_1691_, 7);
v_infoState_1699_ = lean_ctor_get(v___x_1691_, 8);
v_snapshotTasks_1700_ = lean_ctor_get(v___x_1691_, 9);
v_isSharedCheck_1710_ = !lean_is_exclusive(v___x_1691_);
if (v_isSharedCheck_1710_ == 0)
{
lean_object* v_unused_1711_; 
v_unused_1711_ = lean_ctor_get(v___x_1691_, 5);
lean_dec(v_unused_1711_);
v___x_1702_ = v___x_1691_;
v_isShared_1703_ = v_isSharedCheck_1710_;
goto v_resetjp_1701_;
}
else
{
lean_inc(v_snapshotTasks_1700_);
lean_inc(v_infoState_1699_);
lean_inc(v_messages_1698_);
lean_inc(v_recordedDeps_1697_);
lean_inc(v_traceState_1696_);
lean_inc(v_auxDeclNGen_1695_);
lean_inc(v_ngen_1694_);
lean_inc(v_nextMacroScope_1693_);
lean_inc(v_env_1692_);
lean_dec(v___x_1691_);
v___x_1702_ = lean_box(0);
v_isShared_1703_ = v_isSharedCheck_1710_;
goto v_resetjp_1701_;
}
v_resetjp_1701_:
{
lean_object* v___x_1704_; lean_object* v___x_1705_; lean_object* v___x_1707_; 
lean_inc(v_name_1680_);
v___x_1704_ = l_Lean_MapDeclarationExtension_insert___redArg(v___x_1685_, v_env_1692_, v_name_1680_, v_val_1682_, v___x_1690_);
v___x_1705_ = lean_obj_once(&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2, &l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2_once, _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___closed__2);
if (v_isShared_1703_ == 0)
{
lean_ctor_set(v___x_1702_, 5, v___x_1705_);
lean_ctor_set(v___x_1702_, 0, v___x_1704_);
v___x_1707_ = v___x_1702_;
goto v_reusejp_1706_;
}
else
{
lean_object* v_reuseFailAlloc_1709_; 
v_reuseFailAlloc_1709_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_1709_, 0, v___x_1704_);
lean_ctor_set(v_reuseFailAlloc_1709_, 1, v_nextMacroScope_1693_);
lean_ctor_set(v_reuseFailAlloc_1709_, 2, v_ngen_1694_);
lean_ctor_set(v_reuseFailAlloc_1709_, 3, v_auxDeclNGen_1695_);
lean_ctor_set(v_reuseFailAlloc_1709_, 4, v_traceState_1696_);
lean_ctor_set(v_reuseFailAlloc_1709_, 5, v___x_1705_);
lean_ctor_set(v_reuseFailAlloc_1709_, 6, v_recordedDeps_1697_);
lean_ctor_set(v_reuseFailAlloc_1709_, 7, v_messages_1698_);
lean_ctor_set(v_reuseFailAlloc_1709_, 8, v_infoState_1699_);
lean_ctor_set(v_reuseFailAlloc_1709_, 9, v_snapshotTasks_1700_);
v___x_1707_ = v_reuseFailAlloc_1709_;
goto v_reusejp_1706_;
}
v_reusejp_1706_:
{
lean_object* v___x_1708_; 
v___x_1708_ = lean_st_ref_put(v___y_1667_, v___x_1707_);
v_a_1670_ = v___x_1679_;
goto v___jp_1669_;
}
}
}
else
{
lean_dec_ref_known(v___x_1689_, 1);
lean_dec(v_val_1682_);
v_a_1670_ = v___x_1679_;
goto v___jp_1669_;
}
}
else
{
lean_dec(v___x_1681_);
v_a_1670_ = v___x_1679_;
goto v___jp_1669_;
}
}
else
{
v_a_1670_ = v___x_1679_;
goto v___jp_1669_;
}
}
v___jp_1669_:
{
size_t v___x_1671_; size_t v___x_1672_; 
v___x_1671_ = ((size_t)1ULL);
v___x_1672_ = lean_usize_add(v_i_1665_, v___x_1671_);
v_i_1665_ = v___x_1672_;
v_b_1666_ = v_a_1670_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg___boxed(lean_object* v___x_1712_, lean_object* v_as_1713_, lean_object* v_sz_1714_, lean_object* v_i_1715_, lean_object* v_b_1716_, lean_object* v___y_1717_, lean_object* v___y_1718_){
_start:
{
size_t v_sz_boxed_1719_; size_t v_i_boxed_1720_; lean_object* v_res_1721_; 
v_sz_boxed_1719_ = lean_unbox_usize(v_sz_1714_);
lean_dec(v_sz_1714_);
v_i_boxed_1720_ = lean_unbox_usize(v_i_1715_);
lean_dec(v_i_1715_);
v_res_1721_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg(v___x_1712_, v_as_1713_, v_sz_boxed_1719_, v_i_boxed_1720_, v_b_1716_, v___y_1717_);
lean_dec(v___y_1717_);
lean_dec_ref(v_as_1713_);
lean_dec(v___x_1712_);
return v_res_1721_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_computeLends(lean_object* v_decls_1722_, lean_object* v_a_1723_, lean_object* v_a_1724_, lean_object* v_a_1725_, lean_object* v_a_1726_){
_start:
{
lean_object* v_assumed_1728_; size_t v_sz_1729_; size_t v___x_1730_; lean_object* v___x_1731_; 
v_assumed_1728_ = lean_box(1);
v_sz_1729_ = lean_array_size(v_decls_1722_);
v___x_1730_ = ((size_t)0ULL);
v___x_1731_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg(v_decls_1722_, v_sz_1729_, v___x_1730_, v_assumed_1728_);
if (lean_obj_tag(v___x_1731_) == 0)
{
lean_object* v_a_1732_; uint8_t v___x_1733_; lean_object* v___x_1734_; lean_object* v___x_1735_; lean_object* v___x_1736_; 
v_a_1732_ = lean_ctor_get(v___x_1731_, 0);
lean_inc(v_a_1732_);
lean_dec_ref_known(v___x_1731_, 1);
v___x_1733_ = 1;
v___x_1734_ = lean_box(v___x_1733_);
v___x_1735_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1735_, 0, v_a_1732_);
lean_ctor_set(v___x_1735_, 1, v___x_1734_);
v___x_1736_ = l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg(v_decls_1722_, v___x_1735_, v_a_1723_, v_a_1724_, v_a_1725_, v_a_1726_);
if (lean_obj_tag(v___x_1736_) == 0)
{
lean_object* v_a_1737_; lean_object* v_fst_1738_; lean_object* v___x_1739_; lean_object* v___x_1740_; 
v_a_1737_ = lean_ctor_get(v___x_1736_, 0);
lean_inc(v_a_1737_);
lean_dec_ref_known(v___x_1736_, 1);
v_fst_1738_ = lean_ctor_get(v_a_1737_, 0);
lean_inc(v_fst_1738_);
lean_dec(v_a_1737_);
v___x_1739_ = lean_box(0);
v___x_1740_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg(v_fst_1738_, v_decls_1722_, v_sz_1729_, v___x_1730_, v___x_1739_, v_a_1726_);
lean_dec(v_fst_1738_);
if (lean_obj_tag(v___x_1740_) == 0)
{
lean_object* v___x_1742_; uint8_t v_isShared_1743_; uint8_t v_isSharedCheck_1747_; 
v_isSharedCheck_1747_ = !lean_is_exclusive(v___x_1740_);
if (v_isSharedCheck_1747_ == 0)
{
lean_object* v_unused_1748_; 
v_unused_1748_ = lean_ctor_get(v___x_1740_, 0);
lean_dec(v_unused_1748_);
v___x_1742_ = v___x_1740_;
v_isShared_1743_ = v_isSharedCheck_1747_;
goto v_resetjp_1741_;
}
else
{
lean_dec(v___x_1740_);
v___x_1742_ = lean_box(0);
v_isShared_1743_ = v_isSharedCheck_1747_;
goto v_resetjp_1741_;
}
v_resetjp_1741_:
{
lean_object* v___x_1745_; 
if (v_isShared_1743_ == 0)
{
lean_ctor_set(v___x_1742_, 0, v___x_1739_);
v___x_1745_ = v___x_1742_;
goto v_reusejp_1744_;
}
else
{
lean_object* v_reuseFailAlloc_1746_; 
v_reuseFailAlloc_1746_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1746_, 0, v___x_1739_);
v___x_1745_ = v_reuseFailAlloc_1746_;
goto v_reusejp_1744_;
}
v_reusejp_1744_:
{
return v___x_1745_;
}
}
}
else
{
return v___x_1740_;
}
}
else
{
lean_object* v_a_1749_; lean_object* v___x_1751_; uint8_t v_isShared_1752_; uint8_t v_isSharedCheck_1756_; 
v_a_1749_ = lean_ctor_get(v___x_1736_, 0);
v_isSharedCheck_1756_ = !lean_is_exclusive(v___x_1736_);
if (v_isSharedCheck_1756_ == 0)
{
v___x_1751_ = v___x_1736_;
v_isShared_1752_ = v_isSharedCheck_1756_;
goto v_resetjp_1750_;
}
else
{
lean_inc(v_a_1749_);
lean_dec(v___x_1736_);
v___x_1751_ = lean_box(0);
v_isShared_1752_ = v_isSharedCheck_1756_;
goto v_resetjp_1750_;
}
v_resetjp_1750_:
{
lean_object* v___x_1754_; 
if (v_isShared_1752_ == 0)
{
v___x_1754_ = v___x_1751_;
goto v_reusejp_1753_;
}
else
{
lean_object* v_reuseFailAlloc_1755_; 
v_reuseFailAlloc_1755_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1755_, 0, v_a_1749_);
v___x_1754_ = v_reuseFailAlloc_1755_;
goto v_reusejp_1753_;
}
v_reusejp_1753_:
{
return v___x_1754_;
}
}
}
}
else
{
lean_object* v_a_1757_; lean_object* v___x_1759_; uint8_t v_isShared_1760_; uint8_t v_isSharedCheck_1764_; 
v_a_1757_ = lean_ctor_get(v___x_1731_, 0);
v_isSharedCheck_1764_ = !lean_is_exclusive(v___x_1731_);
if (v_isSharedCheck_1764_ == 0)
{
v___x_1759_ = v___x_1731_;
v_isShared_1760_ = v_isSharedCheck_1764_;
goto v_resetjp_1758_;
}
else
{
lean_inc(v_a_1757_);
lean_dec(v___x_1731_);
v___x_1759_ = lean_box(0);
v_isShared_1760_ = v_isSharedCheck_1764_;
goto v_resetjp_1758_;
}
v_resetjp_1758_:
{
lean_object* v___x_1762_; 
if (v_isShared_1760_ == 0)
{
v___x_1762_ = v___x_1759_;
goto v_reusejp_1761_;
}
else
{
lean_object* v_reuseFailAlloc_1763_; 
v_reuseFailAlloc_1763_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1763_, 0, v_a_1757_);
v___x_1762_ = v_reuseFailAlloc_1763_;
goto v_reusejp_1761_;
}
v_reusejp_1761_:
{
return v___x_1762_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_computeLends___boxed(lean_object* v_decls_1765_, lean_object* v_a_1766_, lean_object* v_a_1767_, lean_object* v_a_1768_, lean_object* v_a_1769_, lean_object* v_a_1770_){
_start:
{
lean_object* v_res_1771_; 
v_res_1771_ = l_Lean_Compiler_LCNF_Uniqueness_computeLends(v_decls_1765_, v_a_1766_, v_a_1767_, v_a_1768_, v_a_1769_);
lean_dec(v_a_1769_);
lean_dec_ref(v_a_1768_);
lean_dec(v_a_1767_);
lean_dec_ref(v_a_1766_);
lean_dec_ref(v_decls_1765_);
return v_res_1771_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1(lean_object* v_as_1772_, size_t v_sz_1773_, size_t v_i_1774_, lean_object* v_b_1775_, lean_object* v___y_1776_, lean_object* v___y_1777_, lean_object* v___y_1778_, lean_object* v___y_1779_){
_start:
{
lean_object* v___x_1781_; 
v___x_1781_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___redArg(v_as_1772_, v_sz_1773_, v_i_1774_, v_b_1775_);
return v___x_1781_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1___boxed(lean_object* v_as_1782_, lean_object* v_sz_1783_, lean_object* v_i_1784_, lean_object* v_b_1785_, lean_object* v___y_1786_, lean_object* v___y_1787_, lean_object* v___y_1788_, lean_object* v___y_1789_, lean_object* v___y_1790_){
_start:
{
size_t v_sz_boxed_1791_; size_t v_i_boxed_1792_; lean_object* v_res_1793_; 
v_sz_boxed_1791_ = lean_unbox_usize(v_sz_1783_);
lean_dec(v_sz_1783_);
v_i_boxed_1792_ = lean_unbox_usize(v_i_1784_);
lean_dec(v_i_1784_);
v_res_1793_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__1(v_as_1782_, v_sz_boxed_1791_, v_i_boxed_1792_, v_b_1785_, v___y_1786_, v___y_1787_, v___y_1788_, v___y_1789_);
lean_dec(v___y_1789_);
lean_dec_ref(v___y_1788_);
lean_dec(v___y_1787_);
lean_dec_ref(v___y_1786_);
lean_dec_ref(v_as_1782_);
return v_res_1793_;
}
}
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4(lean_object* v_decls_1794_, lean_object* v_inst_1795_, lean_object* v_a_1796_, lean_object* v___y_1797_, lean_object* v___y_1798_, lean_object* v___y_1799_, lean_object* v___y_1800_){
_start:
{
lean_object* v___x_1802_; 
v___x_1802_ = l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___redArg(v_decls_1794_, v_a_1796_, v___y_1797_, v___y_1798_, v___y_1799_, v___y_1800_);
return v___x_1802_;
}
}
LEAN_EXPORT lean_object* l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4___boxed(lean_object* v_decls_1803_, lean_object* v_inst_1804_, lean_object* v_a_1805_, lean_object* v___y_1806_, lean_object* v___y_1807_, lean_object* v___y_1808_, lean_object* v___y_1809_, lean_object* v___y_1810_){
_start:
{
lean_object* v_res_1811_; 
v_res_1811_ = l___private_Init_While_0__repeatM_erased___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__4(v_decls_1803_, v_inst_1804_, v_a_1805_, v___y_1806_, v___y_1807_, v___y_1808_, v___y_1809_);
lean_dec(v___y_1809_);
lean_dec_ref(v___y_1808_);
lean_dec(v___y_1807_);
lean_dec_ref(v___y_1806_);
lean_dec_ref(v_decls_1803_);
return v_res_1811_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5(lean_object* v___x_1812_, lean_object* v_as_1813_, size_t v_sz_1814_, size_t v_i_1815_, lean_object* v_b_1816_, lean_object* v___y_1817_, lean_object* v___y_1818_, lean_object* v___y_1819_, lean_object* v___y_1820_){
_start:
{
lean_object* v___x_1822_; 
v___x_1822_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___redArg(v___x_1812_, v_as_1813_, v_sz_1814_, v_i_1815_, v_b_1816_, v___y_1820_);
return v___x_1822_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5___boxed(lean_object* v___x_1823_, lean_object* v_as_1824_, lean_object* v_sz_1825_, lean_object* v_i_1826_, lean_object* v_b_1827_, lean_object* v___y_1828_, lean_object* v___y_1829_, lean_object* v___y_1830_, lean_object* v___y_1831_, lean_object* v___y_1832_){
_start:
{
size_t v_sz_boxed_1833_; size_t v_i_boxed_1834_; lean_object* v_res_1835_; 
v_sz_boxed_1833_ = lean_unbox_usize(v_sz_1825_);
lean_dec(v_sz_1825_);
v_i_boxed_1834_ = lean_unbox_usize(v_i_1826_);
lean_dec(v_i_1826_);
v_res_1835_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__5(v___x_1823_, v_as_1824_, v_sz_boxed_1833_, v_i_boxed_1834_, v_b_1827_, v___y_1828_, v___y_1829_, v___y_1830_, v___y_1831_);
lean_dec(v___y_1831_);
lean_dec_ref(v___y_1830_);
lean_dec(v___y_1829_);
lean_dec_ref(v___y_1828_);
lean_dec_ref(v_as_1824_);
lean_dec(v___x_1823_);
return v_res_1835_;
}
}
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2(lean_object* v_xs_1836_, lean_object* v_ys_1837_, lean_object* v_hsz_1838_, lean_object* v_x_1839_, lean_object* v_x_1840_){
_start:
{
uint8_t v___x_1841_; 
v___x_1841_ = l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___redArg(v_xs_1836_, v_ys_1837_, v_x_1839_);
return v___x_1841_;
}
}
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2___boxed(lean_object* v_xs_1842_, lean_object* v_ys_1843_, lean_object* v_hsz_1844_, lean_object* v_x_1845_, lean_object* v_x_1846_){
_start:
{
uint8_t v_res_1847_; lean_object* v_r_1848_; 
v_res_1847_ = l_Array_isEqvAux___at___00instBEqOption_beq___at___00Lean_Compiler_LCNF_Uniqueness_computeLends_spec__2_spec__2(v_xs_1842_, v_ys_1843_, v_hsz_1844_, v_x_1845_, v_x_1846_);
lean_dec_ref(v_ys_1843_);
lean_dec_ref(v_xs_1842_);
v_r_1848_ = lean_box(v_res_1847_);
return v_r_1848_;
}
}
lean_object* runtime_initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_ExternAttr(uint8_t builtin);
lean_object* runtime_initialize_Init_While(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Lend(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Compiler_LCNF_CompilerM(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_ExternAttr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Init_While(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Lend_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Lend_2769434516____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_lendExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_lendExt);
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_LCNF_Uniqueness_Lend(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin);
lean_object* initialize_Lean_Compiler_ExternAttr(uint8_t builtin);
lean_object* initialize_Init_While(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Lend(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Compiler_LCNF_CompilerM(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_ExternAttr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init_While(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Lend(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_LCNF_Uniqueness_Lend(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_LCNF_Uniqueness_Lend(builtin);
}
#ifdef __cplusplus
}
#endif
