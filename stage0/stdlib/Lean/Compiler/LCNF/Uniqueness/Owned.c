// Lean compiler output
// Module: Lean.Compiler.LCNF.Uniqueness.Owned
// Imports: public import Lean.Environment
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
lean_object* l_Lean_Name_mkStr5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_registerEnvExtension___redArg(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*1, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2____boxed, .m_arity = 2, .m_num_fixed = 1, .m_objs = {((lean_object*)(((size_t)(1) << 1) | 1))} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Lean"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "Compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "LCNF"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "Uniqueness"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "ownedExt"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(106, 66, 201, 29, 131, 196, 8, 80)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedExt;
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_ownedParams___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedParams___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_ownedParams___closed__0_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedParams(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedParams___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_(lean_object* v___x_1_){
_start:
{
lean_object* v___x_3_; 
v___x_3_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3_, 0, v___x_1_);
return v___x_3_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2____boxed(lean_object* v___x_4_, lean_object* v___y_5_){
_start:
{
lean_object* v_res_6_; 
v_res_6_ = l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_(v___x_4_);
return v_res_6_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_(){
_start:
{
lean_object* v___f_21_; lean_object* v___x_22_; lean_object* v___x_23_; lean_object* v___x_24_; uint8_t v___x_25_; lean_object* v___x_26_; 
v___f_21_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_));
v___x_22_ = lean_box(0);
v___x_23_ = lean_box(1);
v___x_24_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_));
v___x_25_ = 0;
v___x_26_ = l_Lean_registerEnvExtension___redArg(v___f_21_, v___x_22_, v___x_23_, v___x_24_, v___x_25_, v___x_25_);
return v___x_26_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2____boxed(lean_object* v_a_27_){
_start:
{
lean_object* v_res_28_; 
v_res_28_ = l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_();
return v_res_28_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedParams(lean_object* v_env_31_, lean_object* v_declName_32_){
_start:
{
lean_object* v___x_33_; lean_object* v_asyncMode_34_; lean_object* v___x_35_; lean_object* v___x_36_; uint8_t v___x_37_; lean_object* v___x_38_; lean_object* v___x_39_; 
v___x_33_ = l_Lean_Compiler_LCNF_Uniqueness_ownedExt;
v_asyncMode_34_ = lean_ctor_get(v___x_33_, 2);
v___x_35_ = lean_box(1);
v___x_36_ = lean_box(0);
v___x_37_ = 0;
v___x_38_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_35_, v___x_33_, v_env_31_, v_asyncMode_34_, v___x_36_, v___x_37_);
v___x_39_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v___x_38_, v_declName_32_);
lean_dec(v___x_38_);
if (lean_obj_tag(v___x_39_) == 0)
{
lean_object* v___x_40_; 
v___x_40_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_ownedParams___closed__0));
return v___x_40_;
}
else
{
lean_object* v_val_41_; 
v_val_41_ = lean_ctor_get(v___x_39_, 0);
lean_inc(v_val_41_);
lean_dec_ref_known(v___x_39_, 1);
return v_val_41_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_ownedParams___boxed(lean_object* v_env_42_, lean_object* v_declName_43_){
_start:
{
lean_object* v_res_44_; 
v_res_44_ = l_Lean_Compiler_LCNF_Uniqueness_ownedParams(v_env_42_, v_declName_43_);
lean_dec(v_declName_43_);
return v_res_44_;
}
}
lean_object* runtime_initialize_Lean_Environment(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Owned(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Environment(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Owned_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Owned_3409091823____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_ownedExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_ownedExt);
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_LCNF_Uniqueness_Owned(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Environment(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Owned(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Environment(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Owned(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_LCNF_Uniqueness_Owned(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_LCNF_Uniqueness_Owned(builtin);
}
#ifdef __cplusplus
}
#endif
