// Lean compiler output
// Module: Lean.Compiler.LCNF.Uniqueness.Instrument
// Imports: public import Lean.Compiler.LCNF.PassManager public import Lean.Compiler.LCNF.Uniqueness.Check import Lean.Compiler.LCNF.InferType import Lean.Compiler.LCNF.ElimDead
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
lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(lean_object*, lean_object*);
lean_object* l___private_Lean_Compiler_LCNF_CompilerM_0__Lean_Compiler_LCNF_updateFunDeclImp___redArg(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
size_t lean_ptr_addr(lean_object*);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* l_mkPanicMessageWithDecl(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_instInhabitedCode_default__1___redArg();
lean_object* lean_panic_fn_borrowed(lean_object*, lean_object*);
lean_object* lean_array_get_size(lean_object*);
uint64_t l_Lean_instHashableFVarId_hash(lean_object*);
uint64_t lean_uint64_shift_right(uint64_t, uint64_t);
uint64_t lean_uint64_xor(uint64_t, uint64_t);
size_t lean_uint64_to_usize(uint64_t);
size_t lean_usize_of_nat(lean_object*);
size_t lean_usize_sub(size_t, size_t);
size_t lean_usize_land(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
uint8_t l_Lean_instBEqFVarId_beq(lean_object*, lean_object*);
lean_object* lean_nat_add(lean_object*, lean_object*);
lean_object* lean_array_uset(lean_object*, size_t, lean_object*);
lean_object* lean_nat_mul(lean_object*, lean_object*);
lean_object* lean_nat_div(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
lean_object* lean_mk_array(lean_object*, lean_object*);
lean_object* lean_array_propagate_mark(lean_object*, lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_array_fget(lean_object*, lean_object*);
lean_object* lean_array_fset(lean_object*, lean_object*, lean_object*);
lean_object* lean_st_ref_put(lean_object*, lean_object*);
uint8_t lean_string_dec_eq(lean_object*, lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
lean_object* lean_st_ref_get(lean_object*);
uint8_t l___private_Lean_Data_Name_0__Lean_Name_quickCmpImpl(lean_object*, lean_object*);
lean_object* lean_string_utf8_byte_size(lean_object*);
uint8_t lean_string_memcmp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_eraseLetDecl___redArg(uint8_t, lean_object*, lean_object*);
lean_object* lean_st_ref_take(lean_object*);
lean_object* l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(lean_object*, lean_object*, lean_object*);
size_t lean_array_size(lean_object*);
uint8_t lean_usize_dec_lt(size_t, size_t);
lean_object* lean_array_uget(lean_object*, size_t);
lean_object* l___private_Lean_Compiler_LCNF_Basic_0__Lean_Compiler_LCNF_updateAltCodeImp___redArg(lean_object*, lean_object*);
size_t lean_usize_add(size_t, size_t);
lean_object* l_Lean_Compiler_LCNF_getType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr1(lean_object*);
lean_object* l_Lean_Compiler_LCNF_mkFreshBinderName___redArg(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_mkLetDecl(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
lean_object* l_Lean_MessageLog_add(lean_object*, lean_object*);
lean_object* l___private_Lean_Log_0__Lean_MessageData_appendDescriptionWidgetIfNamed(lean_object*);
lean_object* l_Lean_Compiler_LCNF_getPurity___redArg(lean_object*);
lean_object* l_Lean_Compiler_LCNF_LCtx_toLocalContext(lean_object*, uint8_t);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
lean_object* l_Lean_FileMap_toPosition(lean_object*, lean_object*);
uint8_t l_Lean_MessageData_hasTag(lean_object*, lean_object*);
lean_object* l_Lean_Syntax_getTailPos_x3f(lean_object*, uint8_t);
lean_object* l_Lean_replaceRef(lean_object*, lean_object*);
lean_object* l_Lean_Syntax_getPos_x3f(lean_object*, uint8_t);
lean_object* l_Lean_Core_instMonadOptionsCoreM_checkedOptions(lean_object*);
uint8_t l_Lean_instBEqMessageSeverity_beq(uint8_t, uint8_t);
extern lean_object* l_Lean_warningAsError;
uint8_t l_Lean_MessageData_hasSyntheticSorry(lean_object*);
lean_object* l_Lean_Compiler_LCNF_mkParam(uint8_t, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_LCtx_eraseParam(uint8_t, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_LCtx_addLetDecl(uint8_t, lean_object*, lean_object*);
lean_object* lean_st_mk_ref(lean_object*);
lean_object* l_Lean_Compiler_LCNF_replaceFVars(uint8_t, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Decl_elimDeadVars(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_eraseFunDecl___redArg(uint8_t, lean_object*, uint8_t, lean_object*);
lean_object* lean_array_get_borrowed(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(uint8_t, uint8_t);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofParam(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_instInhabitedParam_default___redArg();
lean_object* lean_array_set(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_checkBatch(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr3(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr7(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lean_register_option(lean_object*, lean_object*);
lean_object* l_Lean_Environment_find_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_markedType(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult(lean_object*);
lean_object* l_Lean_stringToMessageData(lean_object*);
lean_object* l_Lean_MessageData_ofConstName(lean_object*, uint8_t);
lean_object* l_Lean_Compiler_LCNF_Pass_mkPerDeclaration(lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "unique"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "debug"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(25, 100, 103, 244, 164, 70, 204, 201)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(19, 154, 147, 150, 192, 21, 34, 89)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(160, 190, 202, 233, 36, 157, 81, 93)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 154, .m_capacity = 154, .m_length = 153, .m_data = "(compiler) keep the run-time markers of `@*` contracts, so that a value wrongly taken to be unique is reported as `shared RC uniq:<declaration>/<binder>`"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*3 + 0, .m_other = 3, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Lean"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "Compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "LCNF"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "Uniqueness"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_4 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(208, 253, 201, 0, 54, 140, 97, 43)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_5 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_4),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(230, 31, 196, 159, 189, 89, 199, 45)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value_aux_5),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(249, 165, 61, 166, 142, 8, 65, 103)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_debug;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "_r"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__0_value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__0_value),LEAN_SCALAR_PTR_LITERAL(131, 2, 110, 147, 27, 124, 236, 92)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__1 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__1_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0;
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Elab"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__0 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__0_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "Tactic"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__1 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__1_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 14, .m_capacity = 14, .m_length = 13, .m_data = "unsolvedGoals"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__2 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__2_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "synthPlaceholder"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__3 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__3_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "lean"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__4 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__4_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 20, .m_capacity = 20, .m_length = 19, .m_data = "inductionWithNoAlts"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__5 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__5_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = "_namedError"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__6 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__6_value;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "trace"};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__7 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__7_value;
LEAN_EXPORT uint8_t l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0(uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3___boxed(lean_object*, lean_object*);
static lean_once_cell_t l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0;
static lean_once_cell_t l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1;
static lean_once_cell_t l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2;
static const lean_string_object l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 1, .m_capacity = 1, .m_length = 0, .m_data = ""};
static const lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__3 = (const lean_object*)&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__3_value;
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2(lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1(lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "`"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__0_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 80, .m_capacity = 80, .m_length = 79, .m_data = "` is a constant, which is created once and shared, so its result cannot be `@*`"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__2_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "uniqueInstrument"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__0_value),LEAN_SCALAR_PTR_LITERAL(0, 80, 29, 50, 1, 145, 163, 36)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__1_value;
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___boxed, .m_arity = 6, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__2_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrument;
static lean_once_cell_t l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0;
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0(lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg___boxed(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 34, .m_capacity = 34, .m_length = 33, .m_data = "unreachable code has been reached"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__2 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__2_value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 68, .m_capacity = 68, .m_length = 67, .m_data = "_private.Lean.Compiler.LCNF.Basic.0.Lean.Compiler.LCNF.updateFunImp"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__1 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__1_value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 25, .m_capacity = 25, .m_length = 24, .m_data = "Lean.Compiler.LCNF.Basic"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__0_value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "dbgTraceIfShared"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__4 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__4_value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "uniq:"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__5 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__5_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4(size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0(size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1(size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_checkAndStrip(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_checkAndStrip___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0(lean_object* v_name_1_, lean_object* v_decl_2_, lean_object* v_ref_3_){
_start:
{
lean_object* v_defValue_5_; lean_object* v_descr_6_; lean_object* v_deprecation_x3f_7_; lean_object* v___x_8_; uint8_t v___x_9_; lean_object* v___x_10_; lean_object* v___x_11_; 
v_defValue_5_ = lean_ctor_get(v_decl_2_, 0);
v_descr_6_ = lean_ctor_get(v_decl_2_, 1);
v_deprecation_x3f_7_ = lean_ctor_get(v_decl_2_, 2);
v___x_8_ = lean_alloc_ctor(1, 0, 1);
v___x_9_ = lean_unbox(v_defValue_5_);
lean_ctor_set_uint8(v___x_8_, 0, v___x_9_);
lean_inc(v_deprecation_x3f_7_);
lean_inc_ref(v_descr_6_);
lean_inc_n(v_name_1_, 2);
v___x_10_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_10_, 0, v_name_1_);
lean_ctor_set(v___x_10_, 1, v_ref_3_);
lean_ctor_set(v___x_10_, 2, v___x_8_);
lean_ctor_set(v___x_10_, 3, v_descr_6_);
lean_ctor_set(v___x_10_, 4, v_deprecation_x3f_7_);
v___x_11_ = lean_register_option(v_name_1_, v___x_10_);
if (lean_obj_tag(v___x_11_) == 0)
{
lean_object* v___x_13_; uint8_t v_isShared_14_; uint8_t v_isSharedCheck_19_; 
v_isSharedCheck_19_ = !lean_is_exclusive(v___x_11_);
if (v_isSharedCheck_19_ == 0)
{
lean_object* v_unused_20_; 
v_unused_20_ = lean_ctor_get(v___x_11_, 0);
lean_dec(v_unused_20_);
v___x_13_ = v___x_11_;
v_isShared_14_ = v_isSharedCheck_19_;
goto v_resetjp_12_;
}
else
{
lean_dec(v___x_11_);
v___x_13_ = lean_box(0);
v_isShared_14_ = v_isSharedCheck_19_;
goto v_resetjp_12_;
}
v_resetjp_12_:
{
lean_object* v___x_15_; lean_object* v___x_17_; 
lean_inc(v_defValue_5_);
v___x_15_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_15_, 0, v_name_1_);
lean_ctor_set(v___x_15_, 1, v_defValue_5_);
if (v_isShared_14_ == 0)
{
lean_ctor_set(v___x_13_, 0, v___x_15_);
v___x_17_ = v___x_13_;
goto v_reusejp_16_;
}
else
{
lean_object* v_reuseFailAlloc_18_; 
v_reuseFailAlloc_18_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_18_, 0, v___x_15_);
v___x_17_ = v_reuseFailAlloc_18_;
goto v_reusejp_16_;
}
v_reusejp_16_:
{
return v___x_17_;
}
}
}
else
{
lean_object* v_a_21_; lean_object* v___x_23_; uint8_t v_isShared_24_; uint8_t v_isSharedCheck_28_; 
lean_dec(v_name_1_);
v_a_21_ = lean_ctor_get(v___x_11_, 0);
v_isSharedCheck_28_ = !lean_is_exclusive(v___x_11_);
if (v_isSharedCheck_28_ == 0)
{
v___x_23_ = v___x_11_;
v_isShared_24_ = v_isSharedCheck_28_;
goto v_resetjp_22_;
}
else
{
lean_inc(v_a_21_);
lean_dec(v___x_11_);
v___x_23_ = lean_box(0);
v_isShared_24_ = v_isSharedCheck_28_;
goto v_resetjp_22_;
}
v_resetjp_22_:
{
lean_object* v___x_26_; 
if (v_isShared_24_ == 0)
{
v___x_26_ = v___x_23_;
goto v_reusejp_25_;
}
else
{
lean_object* v_reuseFailAlloc_27_; 
v_reuseFailAlloc_27_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_27_, 0, v_a_21_);
v___x_26_ = v_reuseFailAlloc_27_;
goto v_reusejp_25_;
}
v_reusejp_25_:
{
return v___x_26_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0___boxed(lean_object* v_name_29_, lean_object* v_decl_30_, lean_object* v_ref_31_, lean_object* v_a_32_){
_start:
{
lean_object* v_res_33_; 
v_res_33_ = l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0(v_name_29_, v_decl_30_, v_ref_31_);
lean_dec_ref(v_decl_30_);
return v_res_33_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_(){
_start:
{
lean_object* v___x_60_; lean_object* v___x_61_; lean_object* v___x_62_; lean_object* v___x_63_; 
v___x_60_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_));
v___x_61_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_));
v___x_62_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_));
v___x_63_ = l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4__spec__0(v___x_60_, v___x_61_, v___x_62_);
return v___x_63_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4____boxed(lean_object* v_a_64_){
_start:
{
lean_object* v_res_65_; 
v_res_65_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_();
return v_res_65_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(lean_object* v_tag_69_, lean_object* v_code_70_, lean_object* v_a_71_, lean_object* v_a_72_, lean_object* v_a_73_, lean_object* v_a_74_){
_start:
{
switch(lean_obj_tag(v_code_70_))
{
case 0:
{
lean_object* v_decl_76_; lean_object* v_k_77_; lean_object* v___x_78_; 
v_decl_76_ = lean_ctor_get(v_code_70_, 0);
v_k_77_ = lean_ctor_get(v_code_70_, 1);
lean_inc_ref(v_k_77_);
v___x_78_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_69_, v_k_77_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_78_) == 0)
{
lean_object* v_a_79_; lean_object* v___x_81_; uint8_t v_isShared_82_; uint8_t v_isSharedCheck_116_; 
v_a_79_ = lean_ctor_get(v___x_78_, 0);
v_isSharedCheck_116_ = !lean_is_exclusive(v___x_78_);
if (v_isSharedCheck_116_ == 0)
{
v___x_81_ = v___x_78_;
v_isShared_82_ = v_isSharedCheck_116_;
goto v_resetjp_80_;
}
else
{
lean_inc(v_a_79_);
lean_dec(v___x_78_);
v___x_81_ = lean_box(0);
v_isShared_82_ = v_isSharedCheck_116_;
goto v_resetjp_80_;
}
v_resetjp_80_:
{
size_t v___x_83_; size_t v___x_84_; uint8_t v___x_85_; 
v___x_83_ = lean_ptr_addr(v_k_77_);
v___x_84_ = lean_ptr_addr(v_a_79_);
v___x_85_ = lean_usize_dec_eq(v___x_83_, v___x_84_);
if (v___x_85_ == 0)
{
lean_object* v___x_87_; uint8_t v_isShared_88_; uint8_t v_isSharedCheck_95_; 
lean_inc_ref(v_decl_76_);
v_isSharedCheck_95_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_95_ == 0)
{
lean_object* v_unused_96_; lean_object* v_unused_97_; 
v_unused_96_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_96_);
v_unused_97_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_97_);
v___x_87_ = v_code_70_;
v_isShared_88_ = v_isSharedCheck_95_;
goto v_resetjp_86_;
}
else
{
lean_dec(v_code_70_);
v___x_87_ = lean_box(0);
v_isShared_88_ = v_isSharedCheck_95_;
goto v_resetjp_86_;
}
v_resetjp_86_:
{
lean_object* v___x_90_; 
if (v_isShared_88_ == 0)
{
lean_ctor_set(v___x_87_, 1, v_a_79_);
v___x_90_ = v___x_87_;
goto v_reusejp_89_;
}
else
{
lean_object* v_reuseFailAlloc_94_; 
v_reuseFailAlloc_94_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_94_, 0, v_decl_76_);
lean_ctor_set(v_reuseFailAlloc_94_, 1, v_a_79_);
v___x_90_ = v_reuseFailAlloc_94_;
goto v_reusejp_89_;
}
v_reusejp_89_:
{
lean_object* v___x_92_; 
if (v_isShared_82_ == 0)
{
lean_ctor_set(v___x_81_, 0, v___x_90_);
v___x_92_ = v___x_81_;
goto v_reusejp_91_;
}
else
{
lean_object* v_reuseFailAlloc_93_; 
v_reuseFailAlloc_93_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_93_, 0, v___x_90_);
v___x_92_ = v_reuseFailAlloc_93_;
goto v_reusejp_91_;
}
v_reusejp_91_:
{
return v___x_92_;
}
}
}
}
else
{
size_t v___x_98_; size_t v___x_99_; uint8_t v___x_100_; 
v___x_98_ = lean_ptr_addr(v_decl_76_);
v___x_99_ = lean_ptr_addr(v_decl_76_);
v___x_100_ = lean_usize_dec_eq(v___x_98_, v___x_99_);
if (v___x_100_ == 0)
{
lean_object* v___x_102_; uint8_t v_isShared_103_; uint8_t v_isSharedCheck_110_; 
lean_inc_ref(v_decl_76_);
v_isSharedCheck_110_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_110_ == 0)
{
lean_object* v_unused_111_; lean_object* v_unused_112_; 
v_unused_111_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_111_);
v_unused_112_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_112_);
v___x_102_ = v_code_70_;
v_isShared_103_ = v_isSharedCheck_110_;
goto v_resetjp_101_;
}
else
{
lean_dec(v_code_70_);
v___x_102_ = lean_box(0);
v_isShared_103_ = v_isSharedCheck_110_;
goto v_resetjp_101_;
}
v_resetjp_101_:
{
lean_object* v___x_105_; 
if (v_isShared_103_ == 0)
{
lean_ctor_set(v___x_102_, 1, v_a_79_);
v___x_105_ = v___x_102_;
goto v_reusejp_104_;
}
else
{
lean_object* v_reuseFailAlloc_109_; 
v_reuseFailAlloc_109_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_109_, 0, v_decl_76_);
lean_ctor_set(v_reuseFailAlloc_109_, 1, v_a_79_);
v___x_105_ = v_reuseFailAlloc_109_;
goto v_reusejp_104_;
}
v_reusejp_104_:
{
lean_object* v___x_107_; 
if (v_isShared_82_ == 0)
{
lean_ctor_set(v___x_81_, 0, v___x_105_);
v___x_107_ = v___x_81_;
goto v_reusejp_106_;
}
else
{
lean_object* v_reuseFailAlloc_108_; 
v_reuseFailAlloc_108_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_108_, 0, v___x_105_);
v___x_107_ = v_reuseFailAlloc_108_;
goto v_reusejp_106_;
}
v_reusejp_106_:
{
return v___x_107_;
}
}
}
}
else
{
lean_object* v___x_114_; 
lean_dec(v_a_79_);
if (v_isShared_82_ == 0)
{
lean_ctor_set(v___x_81_, 0, v_code_70_);
v___x_114_ = v___x_81_;
goto v_reusejp_113_;
}
else
{
lean_object* v_reuseFailAlloc_115_; 
v_reuseFailAlloc_115_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_115_, 0, v_code_70_);
v___x_114_ = v_reuseFailAlloc_115_;
goto v_reusejp_113_;
}
v_reusejp_113_:
{
return v___x_114_;
}
}
}
}
}
else
{
lean_dec_ref_known(v_code_70_, 2);
return v___x_78_;
}
}
case 1:
{
lean_object* v_decl_117_; lean_object* v_k_118_; lean_object* v___x_119_; 
v_decl_117_ = lean_ctor_get(v_code_70_, 0);
v_k_118_ = lean_ctor_get(v_code_70_, 1);
lean_inc_ref(v_k_118_);
v___x_119_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_69_, v_k_118_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_119_) == 0)
{
lean_object* v_a_120_; lean_object* v___x_122_; uint8_t v_isShared_123_; uint8_t v_isSharedCheck_157_; 
v_a_120_ = lean_ctor_get(v___x_119_, 0);
v_isSharedCheck_157_ = !lean_is_exclusive(v___x_119_);
if (v_isSharedCheck_157_ == 0)
{
v___x_122_ = v___x_119_;
v_isShared_123_ = v_isSharedCheck_157_;
goto v_resetjp_121_;
}
else
{
lean_inc(v_a_120_);
lean_dec(v___x_119_);
v___x_122_ = lean_box(0);
v_isShared_123_ = v_isSharedCheck_157_;
goto v_resetjp_121_;
}
v_resetjp_121_:
{
size_t v___x_124_; size_t v___x_125_; uint8_t v___x_126_; 
v___x_124_ = lean_ptr_addr(v_k_118_);
v___x_125_ = lean_ptr_addr(v_a_120_);
v___x_126_ = lean_usize_dec_eq(v___x_124_, v___x_125_);
if (v___x_126_ == 0)
{
lean_object* v___x_128_; uint8_t v_isShared_129_; uint8_t v_isSharedCheck_136_; 
lean_inc_ref(v_decl_117_);
v_isSharedCheck_136_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_136_ == 0)
{
lean_object* v_unused_137_; lean_object* v_unused_138_; 
v_unused_137_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_137_);
v_unused_138_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_138_);
v___x_128_ = v_code_70_;
v_isShared_129_ = v_isSharedCheck_136_;
goto v_resetjp_127_;
}
else
{
lean_dec(v_code_70_);
v___x_128_ = lean_box(0);
v_isShared_129_ = v_isSharedCheck_136_;
goto v_resetjp_127_;
}
v_resetjp_127_:
{
lean_object* v___x_131_; 
if (v_isShared_129_ == 0)
{
lean_ctor_set(v___x_128_, 1, v_a_120_);
v___x_131_ = v___x_128_;
goto v_reusejp_130_;
}
else
{
lean_object* v_reuseFailAlloc_135_; 
v_reuseFailAlloc_135_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_135_, 0, v_decl_117_);
lean_ctor_set(v_reuseFailAlloc_135_, 1, v_a_120_);
v___x_131_ = v_reuseFailAlloc_135_;
goto v_reusejp_130_;
}
v_reusejp_130_:
{
lean_object* v___x_133_; 
if (v_isShared_123_ == 0)
{
lean_ctor_set(v___x_122_, 0, v___x_131_);
v___x_133_ = v___x_122_;
goto v_reusejp_132_;
}
else
{
lean_object* v_reuseFailAlloc_134_; 
v_reuseFailAlloc_134_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_134_, 0, v___x_131_);
v___x_133_ = v_reuseFailAlloc_134_;
goto v_reusejp_132_;
}
v_reusejp_132_:
{
return v___x_133_;
}
}
}
}
else
{
size_t v___x_139_; size_t v___x_140_; uint8_t v___x_141_; 
v___x_139_ = lean_ptr_addr(v_decl_117_);
v___x_140_ = lean_ptr_addr(v_decl_117_);
v___x_141_ = lean_usize_dec_eq(v___x_139_, v___x_140_);
if (v___x_141_ == 0)
{
lean_object* v___x_143_; uint8_t v_isShared_144_; uint8_t v_isSharedCheck_151_; 
lean_inc_ref(v_decl_117_);
v_isSharedCheck_151_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_151_ == 0)
{
lean_object* v_unused_152_; lean_object* v_unused_153_; 
v_unused_152_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_152_);
v_unused_153_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_153_);
v___x_143_ = v_code_70_;
v_isShared_144_ = v_isSharedCheck_151_;
goto v_resetjp_142_;
}
else
{
lean_dec(v_code_70_);
v___x_143_ = lean_box(0);
v_isShared_144_ = v_isSharedCheck_151_;
goto v_resetjp_142_;
}
v_resetjp_142_:
{
lean_object* v___x_146_; 
if (v_isShared_144_ == 0)
{
lean_ctor_set(v___x_143_, 1, v_a_120_);
v___x_146_ = v___x_143_;
goto v_reusejp_145_;
}
else
{
lean_object* v_reuseFailAlloc_150_; 
v_reuseFailAlloc_150_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_150_, 0, v_decl_117_);
lean_ctor_set(v_reuseFailAlloc_150_, 1, v_a_120_);
v___x_146_ = v_reuseFailAlloc_150_;
goto v_reusejp_145_;
}
v_reusejp_145_:
{
lean_object* v___x_148_; 
if (v_isShared_123_ == 0)
{
lean_ctor_set(v___x_122_, 0, v___x_146_);
v___x_148_ = v___x_122_;
goto v_reusejp_147_;
}
else
{
lean_object* v_reuseFailAlloc_149_; 
v_reuseFailAlloc_149_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_149_, 0, v___x_146_);
v___x_148_ = v_reuseFailAlloc_149_;
goto v_reusejp_147_;
}
v_reusejp_147_:
{
return v___x_148_;
}
}
}
}
else
{
lean_object* v___x_155_; 
lean_dec(v_a_120_);
if (v_isShared_123_ == 0)
{
lean_ctor_set(v___x_122_, 0, v_code_70_);
v___x_155_ = v___x_122_;
goto v_reusejp_154_;
}
else
{
lean_object* v_reuseFailAlloc_156_; 
v_reuseFailAlloc_156_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_156_, 0, v_code_70_);
v___x_155_ = v_reuseFailAlloc_156_;
goto v_reusejp_154_;
}
v_reusejp_154_:
{
return v___x_155_;
}
}
}
}
}
else
{
lean_dec_ref_known(v_code_70_, 2);
return v___x_119_;
}
}
case 2:
{
lean_object* v_decl_158_; lean_object* v_k_159_; lean_object* v_params_160_; lean_object* v_type_161_; lean_object* v_value_162_; uint8_t v___x_163_; lean_object* v___x_164_; 
v_decl_158_ = lean_ctor_get(v_code_70_, 0);
v_k_159_ = lean_ctor_get(v_code_70_, 1);
v_params_160_ = lean_ctor_get(v_decl_158_, 2);
v_type_161_ = lean_ctor_get(v_decl_158_, 3);
v_value_162_ = lean_ctor_get(v_decl_158_, 4);
v___x_163_ = 0;
lean_inc_ref(v_value_162_);
lean_inc_ref(v_tag_69_);
v___x_164_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_69_, v_value_162_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_164_) == 0)
{
lean_object* v_a_165_; lean_object* v___x_166_; 
v_a_165_ = lean_ctor_get(v___x_164_, 0);
lean_inc(v_a_165_);
lean_dec_ref_known(v___x_164_, 1);
lean_inc_ref(v_params_160_);
lean_inc_ref(v_type_161_);
lean_inc_ref(v_decl_158_);
v___x_166_ = l___private_Lean_Compiler_LCNF_CompilerM_0__Lean_Compiler_LCNF_updateFunDeclImp___redArg(v___x_163_, v_decl_158_, v_type_161_, v_params_160_, v_a_165_, v_a_72_);
if (lean_obj_tag(v___x_166_) == 0)
{
lean_object* v_a_167_; lean_object* v___x_168_; 
v_a_167_ = lean_ctor_get(v___x_166_, 0);
lean_inc(v_a_167_);
lean_dec_ref_known(v___x_166_, 1);
lean_inc_ref(v_k_159_);
v___x_168_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_69_, v_k_159_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_168_) == 0)
{
lean_object* v_a_169_; lean_object* v___x_171_; uint8_t v_isShared_172_; uint8_t v_isSharedCheck_206_; 
v_a_169_ = lean_ctor_get(v___x_168_, 0);
v_isSharedCheck_206_ = !lean_is_exclusive(v___x_168_);
if (v_isSharedCheck_206_ == 0)
{
v___x_171_ = v___x_168_;
v_isShared_172_ = v_isSharedCheck_206_;
goto v_resetjp_170_;
}
else
{
lean_inc(v_a_169_);
lean_dec(v___x_168_);
v___x_171_ = lean_box(0);
v_isShared_172_ = v_isSharedCheck_206_;
goto v_resetjp_170_;
}
v_resetjp_170_:
{
size_t v___x_173_; size_t v___x_174_; uint8_t v___x_175_; 
v___x_173_ = lean_ptr_addr(v_k_159_);
v___x_174_ = lean_ptr_addr(v_a_169_);
v___x_175_ = lean_usize_dec_eq(v___x_173_, v___x_174_);
if (v___x_175_ == 0)
{
lean_object* v___x_177_; uint8_t v_isShared_178_; uint8_t v_isSharedCheck_185_; 
v_isSharedCheck_185_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_185_ == 0)
{
lean_object* v_unused_186_; lean_object* v_unused_187_; 
v_unused_186_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_186_);
v_unused_187_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_187_);
v___x_177_ = v_code_70_;
v_isShared_178_ = v_isSharedCheck_185_;
goto v_resetjp_176_;
}
else
{
lean_dec(v_code_70_);
v___x_177_ = lean_box(0);
v_isShared_178_ = v_isSharedCheck_185_;
goto v_resetjp_176_;
}
v_resetjp_176_:
{
lean_object* v___x_180_; 
if (v_isShared_178_ == 0)
{
lean_ctor_set(v___x_177_, 1, v_a_169_);
lean_ctor_set(v___x_177_, 0, v_a_167_);
v___x_180_ = v___x_177_;
goto v_reusejp_179_;
}
else
{
lean_object* v_reuseFailAlloc_184_; 
v_reuseFailAlloc_184_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_184_, 0, v_a_167_);
lean_ctor_set(v_reuseFailAlloc_184_, 1, v_a_169_);
v___x_180_ = v_reuseFailAlloc_184_;
goto v_reusejp_179_;
}
v_reusejp_179_:
{
lean_object* v___x_182_; 
if (v_isShared_172_ == 0)
{
lean_ctor_set(v___x_171_, 0, v___x_180_);
v___x_182_ = v___x_171_;
goto v_reusejp_181_;
}
else
{
lean_object* v_reuseFailAlloc_183_; 
v_reuseFailAlloc_183_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_183_, 0, v___x_180_);
v___x_182_ = v_reuseFailAlloc_183_;
goto v_reusejp_181_;
}
v_reusejp_181_:
{
return v___x_182_;
}
}
}
}
else
{
size_t v___x_188_; size_t v___x_189_; uint8_t v___x_190_; 
v___x_188_ = lean_ptr_addr(v_decl_158_);
v___x_189_ = lean_ptr_addr(v_a_167_);
v___x_190_ = lean_usize_dec_eq(v___x_188_, v___x_189_);
if (v___x_190_ == 0)
{
lean_object* v___x_192_; uint8_t v_isShared_193_; uint8_t v_isSharedCheck_200_; 
v_isSharedCheck_200_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_200_ == 0)
{
lean_object* v_unused_201_; lean_object* v_unused_202_; 
v_unused_201_ = lean_ctor_get(v_code_70_, 1);
lean_dec(v_unused_201_);
v_unused_202_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_202_);
v___x_192_ = v_code_70_;
v_isShared_193_ = v_isSharedCheck_200_;
goto v_resetjp_191_;
}
else
{
lean_dec(v_code_70_);
v___x_192_ = lean_box(0);
v_isShared_193_ = v_isSharedCheck_200_;
goto v_resetjp_191_;
}
v_resetjp_191_:
{
lean_object* v___x_195_; 
if (v_isShared_193_ == 0)
{
lean_ctor_set(v___x_192_, 1, v_a_169_);
lean_ctor_set(v___x_192_, 0, v_a_167_);
v___x_195_ = v___x_192_;
goto v_reusejp_194_;
}
else
{
lean_object* v_reuseFailAlloc_199_; 
v_reuseFailAlloc_199_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_199_, 0, v_a_167_);
lean_ctor_set(v_reuseFailAlloc_199_, 1, v_a_169_);
v___x_195_ = v_reuseFailAlloc_199_;
goto v_reusejp_194_;
}
v_reusejp_194_:
{
lean_object* v___x_197_; 
if (v_isShared_172_ == 0)
{
lean_ctor_set(v___x_171_, 0, v___x_195_);
v___x_197_ = v___x_171_;
goto v_reusejp_196_;
}
else
{
lean_object* v_reuseFailAlloc_198_; 
v_reuseFailAlloc_198_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_198_, 0, v___x_195_);
v___x_197_ = v_reuseFailAlloc_198_;
goto v_reusejp_196_;
}
v_reusejp_196_:
{
return v___x_197_;
}
}
}
}
else
{
lean_object* v___x_204_; 
lean_dec(v_a_169_);
lean_dec(v_a_167_);
if (v_isShared_172_ == 0)
{
lean_ctor_set(v___x_171_, 0, v_code_70_);
v___x_204_ = v___x_171_;
goto v_reusejp_203_;
}
else
{
lean_object* v_reuseFailAlloc_205_; 
v_reuseFailAlloc_205_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_205_, 0, v_code_70_);
v___x_204_ = v_reuseFailAlloc_205_;
goto v_reusejp_203_;
}
v_reusejp_203_:
{
return v___x_204_;
}
}
}
}
}
else
{
lean_dec(v_a_167_);
lean_dec_ref_known(v_code_70_, 2);
return v___x_168_;
}
}
else
{
lean_object* v_a_207_; lean_object* v___x_209_; uint8_t v_isShared_210_; uint8_t v_isSharedCheck_214_; 
lean_dec_ref_known(v_code_70_, 2);
lean_dec_ref(v_tag_69_);
v_a_207_ = lean_ctor_get(v___x_166_, 0);
v_isSharedCheck_214_ = !lean_is_exclusive(v___x_166_);
if (v_isSharedCheck_214_ == 0)
{
v___x_209_ = v___x_166_;
v_isShared_210_ = v_isSharedCheck_214_;
goto v_resetjp_208_;
}
else
{
lean_inc(v_a_207_);
lean_dec(v___x_166_);
v___x_209_ = lean_box(0);
v_isShared_210_ = v_isSharedCheck_214_;
goto v_resetjp_208_;
}
v_resetjp_208_:
{
lean_object* v___x_212_; 
if (v_isShared_210_ == 0)
{
v___x_212_ = v___x_209_;
goto v_reusejp_211_;
}
else
{
lean_object* v_reuseFailAlloc_213_; 
v_reuseFailAlloc_213_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_213_, 0, v_a_207_);
v___x_212_ = v_reuseFailAlloc_213_;
goto v_reusejp_211_;
}
v_reusejp_211_:
{
return v___x_212_;
}
}
}
}
else
{
lean_dec_ref_known(v_code_70_, 2);
lean_dec_ref(v_tag_69_);
return v___x_164_;
}
}
case 4:
{
lean_object* v_cases_215_; lean_object* v_typeName_216_; lean_object* v_resultType_217_; lean_object* v_discr_218_; lean_object* v_alts_219_; lean_object* v___x_221_; uint8_t v_isShared_222_; uint8_t v_isSharedCheck_259_; 
v_cases_215_ = lean_ctor_get(v_code_70_, 0);
lean_inc_ref(v_cases_215_);
v_typeName_216_ = lean_ctor_get(v_cases_215_, 0);
v_resultType_217_ = lean_ctor_get(v_cases_215_, 1);
v_discr_218_ = lean_ctor_get(v_cases_215_, 2);
v_alts_219_ = lean_ctor_get(v_cases_215_, 3);
v_isSharedCheck_259_ = !lean_is_exclusive(v_cases_215_);
if (v_isSharedCheck_259_ == 0)
{
v___x_221_ = v_cases_215_;
v_isShared_222_ = v_isSharedCheck_259_;
goto v_resetjp_220_;
}
else
{
lean_inc(v_alts_219_);
lean_inc(v_discr_218_);
lean_inc(v_resultType_217_);
lean_inc(v_typeName_216_);
lean_dec(v_cases_215_);
v___x_221_ = lean_box(0);
v_isShared_222_ = v_isSharedCheck_259_;
goto v_resetjp_220_;
}
v_resetjp_220_:
{
size_t v_sz_223_; size_t v___x_224_; lean_object* v___x_225_; 
v_sz_223_ = lean_array_size(v_alts_219_);
v___x_224_ = ((size_t)0ULL);
lean_inc_ref(v_alts_219_);
v___x_225_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0(v_tag_69_, v_sz_223_, v___x_224_, v_alts_219_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_225_) == 0)
{
lean_object* v_a_226_; lean_object* v___x_228_; uint8_t v_isShared_229_; uint8_t v_isSharedCheck_250_; 
v_a_226_ = lean_ctor_get(v___x_225_, 0);
v_isSharedCheck_250_ = !lean_is_exclusive(v___x_225_);
if (v_isSharedCheck_250_ == 0)
{
v___x_228_ = v___x_225_;
v_isShared_229_ = v_isSharedCheck_250_;
goto v_resetjp_227_;
}
else
{
lean_inc(v_a_226_);
lean_dec(v___x_225_);
v___x_228_ = lean_box(0);
v_isShared_229_ = v_isSharedCheck_250_;
goto v_resetjp_227_;
}
v_resetjp_227_:
{
size_t v___x_230_; size_t v___x_231_; uint8_t v___x_232_; 
v___x_230_ = lean_ptr_addr(v_alts_219_);
lean_dec_ref(v_alts_219_);
v___x_231_ = lean_ptr_addr(v_a_226_);
v___x_232_ = lean_usize_dec_eq(v___x_230_, v___x_231_);
if (v___x_232_ == 0)
{
lean_object* v___x_234_; uint8_t v_isShared_235_; uint8_t v_isSharedCheck_245_; 
v_isSharedCheck_245_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_245_ == 0)
{
lean_object* v_unused_246_; 
v_unused_246_ = lean_ctor_get(v_code_70_, 0);
lean_dec(v_unused_246_);
v___x_234_ = v_code_70_;
v_isShared_235_ = v_isSharedCheck_245_;
goto v_resetjp_233_;
}
else
{
lean_dec(v_code_70_);
v___x_234_ = lean_box(0);
v_isShared_235_ = v_isSharedCheck_245_;
goto v_resetjp_233_;
}
v_resetjp_233_:
{
lean_object* v___x_237_; 
if (v_isShared_222_ == 0)
{
lean_ctor_set(v___x_221_, 3, v_a_226_);
v___x_237_ = v___x_221_;
goto v_reusejp_236_;
}
else
{
lean_object* v_reuseFailAlloc_244_; 
v_reuseFailAlloc_244_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v_reuseFailAlloc_244_, 0, v_typeName_216_);
lean_ctor_set(v_reuseFailAlloc_244_, 1, v_resultType_217_);
lean_ctor_set(v_reuseFailAlloc_244_, 2, v_discr_218_);
lean_ctor_set(v_reuseFailAlloc_244_, 3, v_a_226_);
v___x_237_ = v_reuseFailAlloc_244_;
goto v_reusejp_236_;
}
v_reusejp_236_:
{
lean_object* v___x_239_; 
if (v_isShared_235_ == 0)
{
lean_ctor_set(v___x_234_, 0, v___x_237_);
v___x_239_ = v___x_234_;
goto v_reusejp_238_;
}
else
{
lean_object* v_reuseFailAlloc_243_; 
v_reuseFailAlloc_243_ = lean_alloc_ctor(4, 1, 0);
lean_ctor_set(v_reuseFailAlloc_243_, 0, v___x_237_);
v___x_239_ = v_reuseFailAlloc_243_;
goto v_reusejp_238_;
}
v_reusejp_238_:
{
lean_object* v___x_241_; 
if (v_isShared_229_ == 0)
{
lean_ctor_set(v___x_228_, 0, v___x_239_);
v___x_241_ = v___x_228_;
goto v_reusejp_240_;
}
else
{
lean_object* v_reuseFailAlloc_242_; 
v_reuseFailAlloc_242_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_242_, 0, v___x_239_);
v___x_241_ = v_reuseFailAlloc_242_;
goto v_reusejp_240_;
}
v_reusejp_240_:
{
return v___x_241_;
}
}
}
}
}
else
{
lean_object* v___x_248_; 
lean_dec(v_a_226_);
lean_del_object(v___x_221_);
lean_dec(v_discr_218_);
lean_dec_ref(v_resultType_217_);
lean_dec(v_typeName_216_);
if (v_isShared_229_ == 0)
{
lean_ctor_set(v___x_228_, 0, v_code_70_);
v___x_248_ = v___x_228_;
goto v_reusejp_247_;
}
else
{
lean_object* v_reuseFailAlloc_249_; 
v_reuseFailAlloc_249_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_249_, 0, v_code_70_);
v___x_248_ = v_reuseFailAlloc_249_;
goto v_reusejp_247_;
}
v_reusejp_247_:
{
return v___x_248_;
}
}
}
}
else
{
lean_object* v_a_251_; lean_object* v___x_253_; uint8_t v_isShared_254_; uint8_t v_isSharedCheck_258_; 
lean_del_object(v___x_221_);
lean_dec_ref(v_alts_219_);
lean_dec(v_discr_218_);
lean_dec_ref(v_resultType_217_);
lean_dec(v_typeName_216_);
lean_dec_ref_known(v_code_70_, 1);
v_a_251_ = lean_ctor_get(v___x_225_, 0);
v_isSharedCheck_258_ = !lean_is_exclusive(v___x_225_);
if (v_isSharedCheck_258_ == 0)
{
v___x_253_ = v___x_225_;
v_isShared_254_ = v_isSharedCheck_258_;
goto v_resetjp_252_;
}
else
{
lean_inc(v_a_251_);
lean_dec(v___x_225_);
v___x_253_ = lean_box(0);
v_isShared_254_ = v_isSharedCheck_258_;
goto v_resetjp_252_;
}
v_resetjp_252_:
{
lean_object* v___x_256_; 
if (v_isShared_254_ == 0)
{
v___x_256_ = v___x_253_;
goto v_reusejp_255_;
}
else
{
lean_object* v_reuseFailAlloc_257_; 
v_reuseFailAlloc_257_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_257_, 0, v_a_251_);
v___x_256_ = v_reuseFailAlloc_257_;
goto v_reusejp_255_;
}
v_reusejp_255_:
{
return v___x_256_;
}
}
}
}
}
case 5:
{
lean_object* v_fvarId_260_; lean_object* v___x_262_; uint8_t v_isShared_263_; uint8_t v_isSharedCheck_327_; 
v_fvarId_260_ = lean_ctor_get(v_code_70_, 0);
v_isSharedCheck_327_ = !lean_is_exclusive(v_code_70_);
if (v_isSharedCheck_327_ == 0)
{
v___x_262_ = v_code_70_;
v_isShared_263_ = v_isSharedCheck_327_;
goto v_resetjp_261_;
}
else
{
lean_inc(v_fvarId_260_);
lean_dec(v_code_70_);
v___x_262_ = lean_box(0);
v_isShared_263_ = v_isSharedCheck_327_;
goto v_resetjp_261_;
}
v_resetjp_261_:
{
lean_object* v___x_264_; 
lean_inc(v_fvarId_260_);
v___x_264_ = l_Lean_Compiler_LCNF_getType(v_fvarId_260_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_264_) == 0)
{
lean_object* v_a_265_; lean_object* v___x_266_; 
v_a_265_ = lean_ctor_get(v___x_264_, 0);
lean_inc_n(v_a_265_, 2);
lean_dec_ref_known(v___x_264_, 1);
v___x_266_ = l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(v_tag_69_, v_fvarId_260_, v_a_265_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_266_) == 0)
{
lean_object* v_a_267_; lean_object* v_fst_268_; lean_object* v_snd_269_; lean_object* v___x_271_; uint8_t v_isShared_272_; uint8_t v_isSharedCheck_310_; 
v_a_267_ = lean_ctor_get(v___x_266_, 0);
lean_inc(v_a_267_);
lean_dec_ref_known(v___x_266_, 1);
v_fst_268_ = lean_ctor_get(v_a_267_, 0);
v_snd_269_ = lean_ctor_get(v_a_267_, 1);
v_isSharedCheck_310_ = !lean_is_exclusive(v_a_267_);
if (v_isSharedCheck_310_ == 0)
{
v___x_271_ = v_a_267_;
v_isShared_272_ = v_isSharedCheck_310_;
goto v_resetjp_270_;
}
else
{
lean_inc(v_snd_269_);
lean_inc(v_fst_268_);
lean_dec(v_a_267_);
v___x_271_ = lean_box(0);
v_isShared_272_ = v_isSharedCheck_310_;
goto v_resetjp_270_;
}
v_resetjp_270_:
{
lean_object* v___x_273_; lean_object* v___x_274_; 
v___x_273_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___closed__1));
v___x_274_ = l_Lean_Compiler_LCNF_mkFreshBinderName___redArg(v___x_273_, v_a_72_);
if (lean_obj_tag(v___x_274_) == 0)
{
lean_object* v_a_275_; uint8_t v___x_276_; lean_object* v___x_277_; 
v_a_275_ = lean_ctor_get(v___x_274_, 0);
lean_inc(v_a_275_);
lean_dec_ref_known(v___x_274_, 1);
v___x_276_ = 0;
v___x_277_ = l_Lean_Compiler_LCNF_mkLetDecl(v___x_276_, v_a_275_, v_a_265_, v_snd_269_, v_a_71_, v_a_72_, v_a_73_, v_a_74_);
if (lean_obj_tag(v___x_277_) == 0)
{
lean_object* v_a_278_; lean_object* v___x_280_; uint8_t v_isShared_281_; uint8_t v_isSharedCheck_293_; 
v_a_278_ = lean_ctor_get(v___x_277_, 0);
v_isSharedCheck_293_ = !lean_is_exclusive(v___x_277_);
if (v_isSharedCheck_293_ == 0)
{
v___x_280_ = v___x_277_;
v_isShared_281_ = v_isSharedCheck_293_;
goto v_resetjp_279_;
}
else
{
lean_inc(v_a_278_);
lean_dec(v___x_277_);
v___x_280_ = lean_box(0);
v_isShared_281_ = v_isSharedCheck_293_;
goto v_resetjp_279_;
}
v_resetjp_279_:
{
lean_object* v_fvarId_282_; lean_object* v___x_284_; 
v_fvarId_282_ = lean_ctor_get(v_a_278_, 0);
lean_inc(v_fvarId_282_);
if (v_isShared_263_ == 0)
{
lean_ctor_set(v___x_262_, 0, v_fvarId_282_);
v___x_284_ = v___x_262_;
goto v_reusejp_283_;
}
else
{
lean_object* v_reuseFailAlloc_292_; 
v_reuseFailAlloc_292_ = lean_alloc_ctor(5, 1, 0);
lean_ctor_set(v_reuseFailAlloc_292_, 0, v_fvarId_282_);
v___x_284_ = v_reuseFailAlloc_292_;
goto v_reusejp_283_;
}
v_reusejp_283_:
{
lean_object* v___x_286_; 
if (v_isShared_272_ == 0)
{
lean_ctor_set(v___x_271_, 1, v___x_284_);
lean_ctor_set(v___x_271_, 0, v_a_278_);
v___x_286_ = v___x_271_;
goto v_reusejp_285_;
}
else
{
lean_object* v_reuseFailAlloc_291_; 
v_reuseFailAlloc_291_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_291_, 0, v_a_278_);
lean_ctor_set(v_reuseFailAlloc_291_, 1, v___x_284_);
v___x_286_ = v_reuseFailAlloc_291_;
goto v_reusejp_285_;
}
v_reusejp_285_:
{
lean_object* v___x_287_; lean_object* v___x_289_; 
v___x_287_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_287_, 0, v_fst_268_);
lean_ctor_set(v___x_287_, 1, v___x_286_);
if (v_isShared_281_ == 0)
{
lean_ctor_set(v___x_280_, 0, v___x_287_);
v___x_289_ = v___x_280_;
goto v_reusejp_288_;
}
else
{
lean_object* v_reuseFailAlloc_290_; 
v_reuseFailAlloc_290_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_290_, 0, v___x_287_);
v___x_289_ = v_reuseFailAlloc_290_;
goto v_reusejp_288_;
}
v_reusejp_288_:
{
return v___x_289_;
}
}
}
}
}
else
{
lean_object* v_a_294_; lean_object* v___x_296_; uint8_t v_isShared_297_; uint8_t v_isSharedCheck_301_; 
lean_del_object(v___x_271_);
lean_dec(v_fst_268_);
lean_del_object(v___x_262_);
v_a_294_ = lean_ctor_get(v___x_277_, 0);
v_isSharedCheck_301_ = !lean_is_exclusive(v___x_277_);
if (v_isSharedCheck_301_ == 0)
{
v___x_296_ = v___x_277_;
v_isShared_297_ = v_isSharedCheck_301_;
goto v_resetjp_295_;
}
else
{
lean_inc(v_a_294_);
lean_dec(v___x_277_);
v___x_296_ = lean_box(0);
v_isShared_297_ = v_isSharedCheck_301_;
goto v_resetjp_295_;
}
v_resetjp_295_:
{
lean_object* v___x_299_; 
if (v_isShared_297_ == 0)
{
v___x_299_ = v___x_296_;
goto v_reusejp_298_;
}
else
{
lean_object* v_reuseFailAlloc_300_; 
v_reuseFailAlloc_300_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_300_, 0, v_a_294_);
v___x_299_ = v_reuseFailAlloc_300_;
goto v_reusejp_298_;
}
v_reusejp_298_:
{
return v___x_299_;
}
}
}
}
else
{
lean_object* v_a_302_; lean_object* v___x_304_; uint8_t v_isShared_305_; uint8_t v_isSharedCheck_309_; 
lean_del_object(v___x_271_);
lean_dec(v_snd_269_);
lean_dec(v_fst_268_);
lean_dec(v_a_265_);
lean_del_object(v___x_262_);
v_a_302_ = lean_ctor_get(v___x_274_, 0);
v_isSharedCheck_309_ = !lean_is_exclusive(v___x_274_);
if (v_isSharedCheck_309_ == 0)
{
v___x_304_ = v___x_274_;
v_isShared_305_ = v_isSharedCheck_309_;
goto v_resetjp_303_;
}
else
{
lean_inc(v_a_302_);
lean_dec(v___x_274_);
v___x_304_ = lean_box(0);
v_isShared_305_ = v_isSharedCheck_309_;
goto v_resetjp_303_;
}
v_resetjp_303_:
{
lean_object* v___x_307_; 
if (v_isShared_305_ == 0)
{
v___x_307_ = v___x_304_;
goto v_reusejp_306_;
}
else
{
lean_object* v_reuseFailAlloc_308_; 
v_reuseFailAlloc_308_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_308_, 0, v_a_302_);
v___x_307_ = v_reuseFailAlloc_308_;
goto v_reusejp_306_;
}
v_reusejp_306_:
{
return v___x_307_;
}
}
}
}
}
else
{
lean_object* v_a_311_; lean_object* v___x_313_; uint8_t v_isShared_314_; uint8_t v_isSharedCheck_318_; 
lean_dec(v_a_265_);
lean_del_object(v___x_262_);
v_a_311_ = lean_ctor_get(v___x_266_, 0);
v_isSharedCheck_318_ = !lean_is_exclusive(v___x_266_);
if (v_isSharedCheck_318_ == 0)
{
v___x_313_ = v___x_266_;
v_isShared_314_ = v_isSharedCheck_318_;
goto v_resetjp_312_;
}
else
{
lean_inc(v_a_311_);
lean_dec(v___x_266_);
v___x_313_ = lean_box(0);
v_isShared_314_ = v_isSharedCheck_318_;
goto v_resetjp_312_;
}
v_resetjp_312_:
{
lean_object* v___x_316_; 
if (v_isShared_314_ == 0)
{
v___x_316_ = v___x_313_;
goto v_reusejp_315_;
}
else
{
lean_object* v_reuseFailAlloc_317_; 
v_reuseFailAlloc_317_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_317_, 0, v_a_311_);
v___x_316_ = v_reuseFailAlloc_317_;
goto v_reusejp_315_;
}
v_reusejp_315_:
{
return v___x_316_;
}
}
}
}
else
{
lean_object* v_a_319_; lean_object* v___x_321_; uint8_t v_isShared_322_; uint8_t v_isSharedCheck_326_; 
lean_del_object(v___x_262_);
lean_dec(v_fvarId_260_);
lean_dec_ref(v_tag_69_);
v_a_319_ = lean_ctor_get(v___x_264_, 0);
v_isSharedCheck_326_ = !lean_is_exclusive(v___x_264_);
if (v_isSharedCheck_326_ == 0)
{
v___x_321_ = v___x_264_;
v_isShared_322_ = v_isSharedCheck_326_;
goto v_resetjp_320_;
}
else
{
lean_inc(v_a_319_);
lean_dec(v___x_264_);
v___x_321_ = lean_box(0);
v_isShared_322_ = v_isSharedCheck_326_;
goto v_resetjp_320_;
}
v_resetjp_320_:
{
lean_object* v___x_324_; 
if (v_isShared_322_ == 0)
{
v___x_324_ = v___x_321_;
goto v_reusejp_323_;
}
else
{
lean_object* v_reuseFailAlloc_325_; 
v_reuseFailAlloc_325_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_325_, 0, v_a_319_);
v___x_324_ = v_reuseFailAlloc_325_;
goto v_reusejp_323_;
}
v_reusejp_323_:
{
return v___x_324_;
}
}
}
}
}
default: 
{
lean_object* v___x_328_; 
lean_dec_ref(v_tag_69_);
v___x_328_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_328_, 0, v_code_70_);
return v___x_328_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0(lean_object* v_tag_329_, size_t v_sz_330_, size_t v_i_331_, lean_object* v_bs_332_, lean_object* v___y_333_, lean_object* v___y_334_, lean_object* v___y_335_, lean_object* v___y_336_){
_start:
{
uint8_t v___x_338_; 
v___x_338_ = lean_usize_dec_lt(v_i_331_, v_sz_330_);
if (v___x_338_ == 0)
{
lean_object* v___x_339_; 
lean_dec_ref(v_tag_329_);
v___x_339_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_339_, 0, v_bs_332_);
return v___x_339_;
}
else
{
lean_object* v_v_340_; lean_object* v___x_341_; lean_object* v_bs_x27_342_; lean_object* v___y_344_; 
v_v_340_ = lean_array_uget(v_bs_332_, v_i_331_);
v___x_341_ = lean_unsigned_to_nat(0u);
v_bs_x27_342_ = lean_array_uset(v_bs_332_, v_i_331_, v___x_341_);
switch(lean_obj_tag(v_v_340_))
{
case 0:
{
lean_object* v_code_360_; 
v_code_360_ = lean_ctor_get(v_v_340_, 2);
lean_inc_ref(v_code_360_);
v___y_344_ = v_code_360_;
goto v___jp_343_;
}
case 1:
{
lean_object* v_code_361_; 
v_code_361_ = lean_ctor_get(v_v_340_, 1);
lean_inc_ref(v_code_361_);
v___y_344_ = v_code_361_;
goto v___jp_343_;
}
default: 
{
lean_object* v_code_362_; 
v_code_362_ = lean_ctor_get(v_v_340_, 0);
lean_inc_ref(v_code_362_);
v___y_344_ = v_code_362_;
goto v___jp_343_;
}
}
v___jp_343_:
{
lean_object* v___x_345_; 
lean_inc_ref(v_tag_329_);
v___x_345_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_329_, v___y_344_, v___y_333_, v___y_334_, v___y_335_, v___y_336_);
if (lean_obj_tag(v___x_345_) == 0)
{
lean_object* v_a_346_; lean_object* v___x_347_; size_t v___x_348_; size_t v___x_349_; lean_object* v___x_350_; 
v_a_346_ = lean_ctor_get(v___x_345_, 0);
lean_inc(v_a_346_);
lean_dec_ref_known(v___x_345_, 1);
v___x_347_ = l___private_Lean_Compiler_LCNF_Basic_0__Lean_Compiler_LCNF_updateAltCodeImp___redArg(v_v_340_, v_a_346_);
v___x_348_ = ((size_t)1ULL);
v___x_349_ = lean_usize_add(v_i_331_, v___x_348_);
v___x_350_ = lean_array_uset(v_bs_x27_342_, v_i_331_, v___x_347_);
v_i_331_ = v___x_349_;
v_bs_332_ = v___x_350_;
goto _start;
}
else
{
lean_object* v_a_352_; lean_object* v___x_354_; uint8_t v_isShared_355_; uint8_t v_isSharedCheck_359_; 
lean_dec_ref(v_bs_x27_342_);
lean_dec(v_v_340_);
lean_dec_ref(v_tag_329_);
v_a_352_ = lean_ctor_get(v___x_345_, 0);
v_isSharedCheck_359_ = !lean_is_exclusive(v___x_345_);
if (v_isSharedCheck_359_ == 0)
{
v___x_354_ = v___x_345_;
v_isShared_355_ = v_isSharedCheck_359_;
goto v_resetjp_353_;
}
else
{
lean_inc(v_a_352_);
lean_dec(v___x_345_);
v___x_354_ = lean_box(0);
v_isShared_355_ = v_isSharedCheck_359_;
goto v_resetjp_353_;
}
v_resetjp_353_:
{
lean_object* v___x_357_; 
if (v_isShared_355_ == 0)
{
v___x_357_ = v___x_354_;
goto v_reusejp_356_;
}
else
{
lean_object* v_reuseFailAlloc_358_; 
v_reuseFailAlloc_358_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_358_, 0, v_a_352_);
v___x_357_ = v_reuseFailAlloc_358_;
goto v_reusejp_356_;
}
v_reusejp_356_:
{
return v___x_357_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0___boxed(lean_object* v_tag_363_, lean_object* v_sz_364_, lean_object* v_i_365_, lean_object* v_bs_366_, lean_object* v___y_367_, lean_object* v___y_368_, lean_object* v___y_369_, lean_object* v___y_370_, lean_object* v___y_371_){
_start:
{
size_t v_sz_boxed_372_; size_t v_i_boxed_373_; lean_object* v_res_374_; 
v_sz_boxed_372_ = lean_unbox_usize(v_sz_364_);
lean_dec(v_sz_364_);
v_i_boxed_373_ = lean_unbox_usize(v_i_365_);
lean_dec(v_i_365_);
v_res_374_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns_spec__0(v_tag_363_, v_sz_boxed_372_, v_i_boxed_373_, v_bs_366_, v___y_367_, v___y_368_, v___y_369_, v___y_370_);
lean_dec(v___y_370_);
lean_dec_ref(v___y_369_);
lean_dec(v___y_368_);
lean_dec_ref(v___y_367_);
return v_res_374_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns___boxed(lean_object* v_tag_375_, lean_object* v_code_376_, lean_object* v_a_377_, lean_object* v_a_378_, lean_object* v_a_379_, lean_object* v_a_380_, lean_object* v_a_381_){
_start:
{
lean_object* v_res_382_; 
v_res_382_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v_tag_375_, v_code_376_, v_a_377_, v_a_378_, v_a_379_, v_a_380_);
lean_dec(v_a_380_);
lean_dec_ref(v_a_379_);
lean_dec(v_a_378_);
lean_dec_ref(v_a_377_);
return v_res_382_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam(lean_object* v_tag_383_, lean_object* v_p_384_, lean_object* v_body_385_, lean_object* v_a_386_, lean_object* v_a_387_, lean_object* v_a_388_, lean_object* v_a_389_){
_start:
{
lean_object* v_fvarId_391_; lean_object* v_binderName_392_; lean_object* v_type_393_; uint8_t v___x_394_; uint8_t v___x_395_; lean_object* v___x_396_; 
v_fvarId_391_ = lean_ctor_get(v_p_384_, 0);
v_binderName_392_ = lean_ctor_get(v_p_384_, 1);
v_type_393_ = lean_ctor_get(v_p_384_, 2);
v___x_394_ = 0;
v___x_395_ = 0;
lean_inc_ref(v_type_393_);
lean_inc(v_binderName_392_);
v___x_396_ = l_Lean_Compiler_LCNF_mkParam(v___x_394_, v_binderName_392_, v_type_393_, v___x_395_, v_a_386_, v_a_387_, v_a_388_, v_a_389_);
if (lean_obj_tag(v___x_396_) == 0)
{
lean_object* v_a_397_; lean_object* v_fvarId_398_; lean_object* v___x_399_; 
v_a_397_ = lean_ctor_get(v___x_396_, 0);
lean_inc(v_a_397_);
lean_dec_ref_known(v___x_396_, 1);
v_fvarId_398_ = lean_ctor_get(v_a_397_, 0);
lean_inc_ref(v_type_393_);
lean_inc(v_fvarId_398_);
v___x_399_ = l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(v_tag_383_, v_fvarId_398_, v_type_393_, v_a_386_, v_a_387_, v_a_388_, v_a_389_);
if (lean_obj_tag(v___x_399_) == 0)
{
lean_object* v_a_400_; lean_object* v___x_402_; uint8_t v_isShared_403_; uint8_t v_isSharedCheck_432_; 
v_a_400_ = lean_ctor_get(v___x_399_, 0);
v_isSharedCheck_432_ = !lean_is_exclusive(v___x_399_);
if (v_isSharedCheck_432_ == 0)
{
v___x_402_ = v___x_399_;
v_isShared_403_ = v_isSharedCheck_432_;
goto v_resetjp_401_;
}
else
{
lean_inc(v_a_400_);
lean_dec(v___x_399_);
v___x_402_ = lean_box(0);
v_isShared_403_ = v_isSharedCheck_432_;
goto v_resetjp_401_;
}
v_resetjp_401_:
{
lean_object* v_fst_404_; lean_object* v_snd_405_; lean_object* v___x_407_; uint8_t v_isShared_408_; uint8_t v_isSharedCheck_431_; 
v_fst_404_ = lean_ctor_get(v_a_400_, 0);
v_snd_405_ = lean_ctor_get(v_a_400_, 1);
v_isSharedCheck_431_ = !lean_is_exclusive(v_a_400_);
if (v_isSharedCheck_431_ == 0)
{
v___x_407_ = v_a_400_;
v_isShared_408_ = v_isSharedCheck_431_;
goto v_resetjp_406_;
}
else
{
lean_inc(v_snd_405_);
lean_inc(v_fst_404_);
lean_dec(v_a_400_);
v___x_407_ = lean_box(0);
v_isShared_408_ = v_isSharedCheck_431_;
goto v_resetjp_406_;
}
v_resetjp_406_:
{
lean_object* v___x_409_; lean_object* v___x_410_; lean_object* v_lctx_411_; lean_object* v_nextIdx_412_; lean_object* v___x_414_; uint8_t v_isShared_415_; uint8_t v_isSharedCheck_430_; 
lean_inc_ref(v_type_393_);
lean_inc(v_binderName_392_);
lean_inc(v_fvarId_391_);
v___x_409_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v___x_409_, 0, v_fvarId_391_);
lean_ctor_set(v___x_409_, 1, v_binderName_392_);
lean_ctor_set(v___x_409_, 2, v_type_393_);
lean_ctor_set(v___x_409_, 3, v_snd_405_);
v___x_410_ = lean_st_ref_take(v_a_387_);
v_lctx_411_ = lean_ctor_get(v___x_410_, 0);
v_nextIdx_412_ = lean_ctor_get(v___x_410_, 1);
v_isSharedCheck_430_ = !lean_is_exclusive(v___x_410_);
if (v_isSharedCheck_430_ == 0)
{
v___x_414_ = v___x_410_;
v_isShared_415_ = v_isSharedCheck_430_;
goto v_resetjp_413_;
}
else
{
lean_inc(v_nextIdx_412_);
lean_inc(v_lctx_411_);
lean_dec(v___x_410_);
v___x_414_ = lean_box(0);
v_isShared_415_ = v_isSharedCheck_430_;
goto v_resetjp_413_;
}
v_resetjp_413_:
{
lean_object* v___x_416_; lean_object* v___x_417_; lean_object* v___x_419_; 
v___x_416_ = l_Lean_Compiler_LCNF_LCtx_eraseParam(v___x_394_, v_lctx_411_, v_p_384_);
lean_dec_ref(v_p_384_);
lean_inc_ref(v___x_409_);
v___x_417_ = l_Lean_Compiler_LCNF_LCtx_addLetDecl(v___x_394_, v___x_416_, v___x_409_);
if (v_isShared_415_ == 0)
{
lean_ctor_set(v___x_414_, 0, v___x_417_);
v___x_419_ = v___x_414_;
goto v_reusejp_418_;
}
else
{
lean_object* v_reuseFailAlloc_429_; 
v_reuseFailAlloc_429_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_429_, 0, v___x_417_);
lean_ctor_set(v_reuseFailAlloc_429_, 1, v_nextIdx_412_);
v___x_419_ = v_reuseFailAlloc_429_;
goto v_reusejp_418_;
}
v_reusejp_418_:
{
lean_object* v___x_420_; lean_object* v___x_421_; lean_object* v___x_422_; lean_object* v___x_424_; 
v___x_420_ = lean_st_ref_put(v_a_387_, v___x_419_);
v___x_421_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_421_, 0, v___x_409_);
lean_ctor_set(v___x_421_, 1, v_body_385_);
v___x_422_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_422_, 0, v_fst_404_);
lean_ctor_set(v___x_422_, 1, v___x_421_);
if (v_isShared_408_ == 0)
{
lean_ctor_set(v___x_407_, 1, v___x_422_);
lean_ctor_set(v___x_407_, 0, v_a_397_);
v___x_424_ = v___x_407_;
goto v_reusejp_423_;
}
else
{
lean_object* v_reuseFailAlloc_428_; 
v_reuseFailAlloc_428_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_428_, 0, v_a_397_);
lean_ctor_set(v_reuseFailAlloc_428_, 1, v___x_422_);
v___x_424_ = v_reuseFailAlloc_428_;
goto v_reusejp_423_;
}
v_reusejp_423_:
{
lean_object* v___x_426_; 
if (v_isShared_403_ == 0)
{
lean_ctor_set(v___x_402_, 0, v___x_424_);
v___x_426_ = v___x_402_;
goto v_reusejp_425_;
}
else
{
lean_object* v_reuseFailAlloc_427_; 
v_reuseFailAlloc_427_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_427_, 0, v___x_424_);
v___x_426_ = v_reuseFailAlloc_427_;
goto v_reusejp_425_;
}
v_reusejp_425_:
{
return v___x_426_;
}
}
}
}
}
}
}
else
{
lean_object* v_a_433_; lean_object* v___x_435_; uint8_t v_isShared_436_; uint8_t v_isSharedCheck_440_; 
lean_dec(v_a_397_);
lean_dec_ref(v_body_385_);
lean_dec_ref(v_p_384_);
v_a_433_ = lean_ctor_get(v___x_399_, 0);
v_isSharedCheck_440_ = !lean_is_exclusive(v___x_399_);
if (v_isSharedCheck_440_ == 0)
{
v___x_435_ = v___x_399_;
v_isShared_436_ = v_isSharedCheck_440_;
goto v_resetjp_434_;
}
else
{
lean_inc(v_a_433_);
lean_dec(v___x_399_);
v___x_435_ = lean_box(0);
v_isShared_436_ = v_isSharedCheck_440_;
goto v_resetjp_434_;
}
v_resetjp_434_:
{
lean_object* v___x_438_; 
if (v_isShared_436_ == 0)
{
v___x_438_ = v___x_435_;
goto v_reusejp_437_;
}
else
{
lean_object* v_reuseFailAlloc_439_; 
v_reuseFailAlloc_439_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_439_, 0, v_a_433_);
v___x_438_ = v_reuseFailAlloc_439_;
goto v_reusejp_437_;
}
v_reusejp_437_:
{
return v___x_438_;
}
}
}
}
else
{
lean_object* v_a_441_; lean_object* v___x_443_; uint8_t v_isShared_444_; uint8_t v_isSharedCheck_448_; 
lean_dec_ref(v_body_385_);
lean_dec_ref(v_p_384_);
lean_dec_ref(v_tag_383_);
v_a_441_ = lean_ctor_get(v___x_396_, 0);
v_isSharedCheck_448_ = !lean_is_exclusive(v___x_396_);
if (v_isSharedCheck_448_ == 0)
{
v___x_443_ = v___x_396_;
v_isShared_444_ = v_isSharedCheck_448_;
goto v_resetjp_442_;
}
else
{
lean_inc(v_a_441_);
lean_dec(v___x_396_);
v___x_443_ = lean_box(0);
v_isShared_444_ = v_isSharedCheck_448_;
goto v_resetjp_442_;
}
v_resetjp_442_:
{
lean_object* v___x_446_; 
if (v_isShared_444_ == 0)
{
v___x_446_ = v___x_443_;
goto v_reusejp_445_;
}
else
{
lean_object* v_reuseFailAlloc_447_; 
v_reuseFailAlloc_447_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_447_, 0, v_a_441_);
v___x_446_ = v_reuseFailAlloc_447_;
goto v_reusejp_445_;
}
v_reusejp_445_:
{
return v___x_446_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam___boxed(lean_object* v_tag_449_, lean_object* v_p_450_, lean_object* v_body_451_, lean_object* v_a_452_, lean_object* v_a_453_, lean_object* v_a_454_, lean_object* v_a_455_, lean_object* v_a_456_){
_start:
{
lean_object* v_res_457_; 
v_res_457_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam(v_tag_449_, v_p_450_, v_body_451_, v_a_452_, v_a_453_, v_a_454_, v_a_455_);
lean_dec(v_a_455_);
lean_dec_ref(v_a_454_);
lean_dec(v_a_453_);
lean_dec_ref(v_a_452_);
return v_res_457_;
}
}
static lean_object* _init_l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0(void){
_start:
{
lean_object* v___x_458_; 
v___x_458_ = l_Lean_Compiler_LCNF_instInhabitedParam_default___redArg();
return v___x_458_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg(lean_object* v_upperBound_459_, lean_object* v___x_460_, lean_object* v_val_461_, lean_object* v___x_462_, lean_object* v_a_463_, lean_object* v_b_464_, lean_object* v___y_465_, lean_object* v___y_466_, lean_object* v___y_467_, lean_object* v___y_468_){
_start:
{
lean_object* v_a_471_; uint8_t v___x_475_; 
v___x_475_ = lean_nat_dec_lt(v_a_463_, v_upperBound_459_);
if (v___x_475_ == 0)
{
lean_object* v___x_476_; 
lean_dec(v_a_463_);
lean_dec(v___x_462_);
v___x_476_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_476_, 0, v_b_464_);
return v___x_476_;
}
else
{
lean_object* v_fst_477_; lean_object* v_snd_478_; lean_object* v___x_480_; uint8_t v_isShared_481_; uint8_t v_isSharedCheck_517_; 
v_fst_477_ = lean_ctor_get(v_b_464_, 0);
v_snd_478_ = lean_ctor_get(v_b_464_, 1);
v_isSharedCheck_517_ = !lean_is_exclusive(v_b_464_);
if (v_isSharedCheck_517_ == 0)
{
v___x_480_ = v_b_464_;
v_isShared_481_ = v_isSharedCheck_517_;
goto v_resetjp_479_;
}
else
{
lean_inc(v_snd_478_);
lean_inc(v_fst_477_);
lean_dec(v_b_464_);
v___x_480_ = lean_box(0);
v_isShared_481_ = v_isSharedCheck_517_;
goto v_resetjp_479_;
}
v_resetjp_479_:
{
lean_object* v___x_482_; uint8_t v___x_483_; lean_object* v___x_484_; uint8_t v___x_485_; uint8_t v___x_486_; 
v___x_482_ = lean_box(0);
v___x_483_ = 2;
v___x_484_ = lean_array_get_borrowed(v___x_482_, v___x_460_, v_a_463_);
v___x_485_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(v___x_484_);
v___x_486_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v___x_485_, v___x_483_);
if (v___x_486_ == 0)
{
lean_object* v___x_488_; 
if (v_isShared_481_ == 0)
{
v___x_488_ = v___x_480_;
goto v_reusejp_487_;
}
else
{
lean_object* v_reuseFailAlloc_489_; 
v_reuseFailAlloc_489_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_489_, 0, v_fst_477_);
lean_ctor_set(v_reuseFailAlloc_489_, 1, v_snd_478_);
v___x_488_ = v_reuseFailAlloc_489_;
goto v_reusejp_487_;
}
v_reusejp_487_:
{
v_a_471_ = v___x_488_;
goto v___jp_470_;
}
}
else
{
lean_object* v_binderNames_490_; lean_object* v___x_491_; lean_object* v___x_492_; lean_object* v___x_493_; lean_object* v___x_494_; lean_object* v___x_495_; lean_object* v___x_496_; lean_object* v___x_497_; 
lean_del_object(v___x_480_);
v_binderNames_490_ = lean_ctor_get(v_val_461_, 1);
v___x_491_ = lean_box(0);
v___x_492_ = lean_array_get_borrowed(v___x_491_, v_binderNames_490_, v_a_463_);
lean_inc(v___x_492_);
v___x_493_ = l_Lean_Compiler_LCNF_Uniqueness_binderLabel(v___x_492_, v_a_463_);
lean_inc(v___x_462_);
v___x_494_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_ofParam(v___x_462_, v___x_493_);
v___x_495_ = lean_obj_once(&l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0, &l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0_once, _init_l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___closed__0);
v___x_496_ = lean_array_get_borrowed(v___x_495_, v_snd_478_, v_a_463_);
lean_inc(v___x_496_);
v___x_497_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markParam(v___x_494_, v___x_496_, v_fst_477_, v___y_465_, v___y_466_, v___y_467_, v___y_468_);
if (lean_obj_tag(v___x_497_) == 0)
{
lean_object* v_a_498_; lean_object* v_fst_499_; lean_object* v_snd_500_; lean_object* v___x_502_; uint8_t v_isShared_503_; uint8_t v_isSharedCheck_508_; 
v_a_498_ = lean_ctor_get(v___x_497_, 0);
lean_inc(v_a_498_);
lean_dec_ref_known(v___x_497_, 1);
v_fst_499_ = lean_ctor_get(v_a_498_, 0);
v_snd_500_ = lean_ctor_get(v_a_498_, 1);
v_isSharedCheck_508_ = !lean_is_exclusive(v_a_498_);
if (v_isSharedCheck_508_ == 0)
{
v___x_502_ = v_a_498_;
v_isShared_503_ = v_isSharedCheck_508_;
goto v_resetjp_501_;
}
else
{
lean_inc(v_snd_500_);
lean_inc(v_fst_499_);
lean_dec(v_a_498_);
v___x_502_ = lean_box(0);
v_isShared_503_ = v_isSharedCheck_508_;
goto v_resetjp_501_;
}
v_resetjp_501_:
{
lean_object* v___x_504_; lean_object* v___x_506_; 
v___x_504_ = lean_array_set(v_snd_478_, v_a_463_, v_fst_499_);
if (v_isShared_503_ == 0)
{
lean_ctor_set(v___x_502_, 1, v___x_504_);
lean_ctor_set(v___x_502_, 0, v_snd_500_);
v___x_506_ = v___x_502_;
goto v_reusejp_505_;
}
else
{
lean_object* v_reuseFailAlloc_507_; 
v_reuseFailAlloc_507_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_507_, 0, v_snd_500_);
lean_ctor_set(v_reuseFailAlloc_507_, 1, v___x_504_);
v___x_506_ = v_reuseFailAlloc_507_;
goto v_reusejp_505_;
}
v_reusejp_505_:
{
v_a_471_ = v___x_506_;
goto v___jp_470_;
}
}
}
else
{
lean_object* v_a_509_; lean_object* v___x_511_; uint8_t v_isShared_512_; uint8_t v_isSharedCheck_516_; 
lean_dec(v_snd_478_);
lean_dec(v_a_463_);
lean_dec(v___x_462_);
v_a_509_ = lean_ctor_get(v___x_497_, 0);
v_isSharedCheck_516_ = !lean_is_exclusive(v___x_497_);
if (v_isSharedCheck_516_ == 0)
{
v___x_511_ = v___x_497_;
v_isShared_512_ = v_isSharedCheck_516_;
goto v_resetjp_510_;
}
else
{
lean_inc(v_a_509_);
lean_dec(v___x_497_);
v___x_511_ = lean_box(0);
v_isShared_512_ = v_isSharedCheck_516_;
goto v_resetjp_510_;
}
v_resetjp_510_:
{
lean_object* v___x_514_; 
if (v_isShared_512_ == 0)
{
v___x_514_ = v___x_511_;
goto v_reusejp_513_;
}
else
{
lean_object* v_reuseFailAlloc_515_; 
v_reuseFailAlloc_515_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_515_, 0, v_a_509_);
v___x_514_ = v_reuseFailAlloc_515_;
goto v_reusejp_513_;
}
v_reusejp_513_:
{
return v___x_514_;
}
}
}
}
}
}
v___jp_470_:
{
lean_object* v___x_472_; lean_object* v___x_473_; 
v___x_472_ = lean_unsigned_to_nat(1u);
v___x_473_ = lean_nat_add(v_a_463_, v___x_472_);
lean_dec(v_a_463_);
v_a_463_ = v___x_473_;
v_b_464_ = v_a_471_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg___boxed(lean_object* v_upperBound_518_, lean_object* v___x_519_, lean_object* v_val_520_, lean_object* v___x_521_, lean_object* v_a_522_, lean_object* v_b_523_, lean_object* v___y_524_, lean_object* v___y_525_, lean_object* v___y_526_, lean_object* v___y_527_, lean_object* v___y_528_){
_start:
{
lean_object* v_res_529_; 
v_res_529_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg(v_upperBound_518_, v___x_519_, v_val_520_, v___x_521_, v_a_522_, v_b_523_, v___y_524_, v___y_525_, v___y_526_, v___y_527_);
lean_dec(v___y_527_);
lean_dec_ref(v___y_526_);
lean_dec(v___y_525_);
lean_dec_ref(v___y_524_);
lean_dec_ref(v_val_520_);
lean_dec_ref(v___x_519_);
lean_dec(v_upperBound_518_);
return v_res_529_;
}
}
LEAN_EXPORT uint8_t l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0(uint8_t v_suppressElabErrors_538_, lean_object* v_x_539_){
_start:
{
if (lean_obj_tag(v_x_539_) == 1)
{
lean_object* v_pre_540_; 
v_pre_540_ = lean_ctor_get(v_x_539_, 0);
switch(lean_obj_tag(v_pre_540_))
{
case 1:
{
lean_object* v_pre_541_; 
v_pre_541_ = lean_ctor_get(v_pre_540_, 0);
switch(lean_obj_tag(v_pre_541_))
{
case 0:
{
lean_object* v_str_542_; lean_object* v_str_543_; lean_object* v___x_544_; uint8_t v___x_545_; 
v_str_542_ = lean_ctor_get(v_x_539_, 1);
v_str_543_ = lean_ctor_get(v_pre_540_, 1);
v___x_544_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__0));
v___x_545_ = lean_string_dec_eq(v_str_543_, v___x_544_);
if (v___x_545_ == 0)
{
lean_object* v___x_546_; uint8_t v___x_547_; 
v___x_546_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__1));
v___x_547_ = lean_string_dec_eq(v_str_543_, v___x_546_);
if (v___x_547_ == 0)
{
return v___x_547_;
}
else
{
lean_object* v___x_548_; uint8_t v___x_549_; 
v___x_548_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__2));
v___x_549_ = lean_string_dec_eq(v_str_542_, v___x_548_);
if (v___x_549_ == 0)
{
return v___x_549_;
}
else
{
return v_suppressElabErrors_538_;
}
}
}
else
{
lean_object* v___x_550_; uint8_t v___x_551_; 
v___x_550_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__3));
v___x_551_ = lean_string_dec_eq(v_str_542_, v___x_550_);
if (v___x_551_ == 0)
{
return v___x_551_;
}
else
{
return v_suppressElabErrors_538_;
}
}
}
case 1:
{
lean_object* v_pre_552_; 
v_pre_552_ = lean_ctor_get(v_pre_541_, 0);
if (lean_obj_tag(v_pre_552_) == 0)
{
lean_object* v_str_553_; lean_object* v_str_554_; lean_object* v_str_555_; lean_object* v___x_556_; uint8_t v___x_557_; 
v_str_553_ = lean_ctor_get(v_x_539_, 1);
v_str_554_ = lean_ctor_get(v_pre_540_, 1);
v_str_555_ = lean_ctor_get(v_pre_541_, 1);
v___x_556_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__4));
v___x_557_ = lean_string_dec_eq(v_str_555_, v___x_556_);
if (v___x_557_ == 0)
{
return v___x_557_;
}
else
{
lean_object* v___x_558_; uint8_t v___x_559_; 
v___x_558_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__5));
v___x_559_ = lean_string_dec_eq(v_str_554_, v___x_558_);
if (v___x_559_ == 0)
{
return v___x_559_;
}
else
{
lean_object* v___x_560_; uint8_t v___x_561_; 
v___x_560_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__6));
v___x_561_ = lean_string_dec_eq(v_str_553_, v___x_560_);
if (v___x_561_ == 0)
{
return v___x_561_;
}
else
{
return v_suppressElabErrors_538_;
}
}
}
}
else
{
uint8_t v___x_562_; 
v___x_562_ = 0;
return v___x_562_;
}
}
default: 
{
uint8_t v___x_563_; 
v___x_563_ = 0;
return v___x_563_;
}
}
}
case 0:
{
lean_object* v_str_564_; lean_object* v___x_565_; uint8_t v___x_566_; 
v_str_564_ = lean_ctor_get(v_x_539_, 1);
v___x_565_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___closed__7));
v___x_566_ = lean_string_dec_eq(v_str_564_, v___x_565_);
if (v___x_566_ == 0)
{
return v___x_566_;
}
else
{
return v_suppressElabErrors_538_;
}
}
default: 
{
uint8_t v___x_567_; 
v___x_567_ = 0;
return v___x_567_;
}
}
}
else
{
uint8_t v___x_568_; 
v___x_568_ = 0;
return v___x_568_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___boxed(lean_object* v_suppressElabErrors_569_, lean_object* v_x_570_){
_start:
{
uint8_t v_suppressElabErrors_boxed_571_; uint8_t v_res_572_; lean_object* v_r_573_; 
v_suppressElabErrors_boxed_571_ = lean_unbox(v_suppressElabErrors_569_);
v_res_572_ = l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0(v_suppressElabErrors_boxed_571_, v_x_570_);
lean_dec(v_x_570_);
v_r_573_ = lean_box(v_res_572_);
return v_r_573_;
}
}
LEAN_EXPORT uint8_t l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3(lean_object* v_opts_574_, lean_object* v_opt_575_){
_start:
{
lean_object* v_name_576_; lean_object* v_defValue_577_; lean_object* v_map_578_; lean_object* v___x_579_; 
v_name_576_ = lean_ctor_get(v_opt_575_, 0);
v_defValue_577_ = lean_ctor_get(v_opt_575_, 1);
v_map_578_ = lean_ctor_get(v_opts_574_, 0);
v___x_579_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v_map_578_, v_name_576_);
if (lean_obj_tag(v___x_579_) == 0)
{
uint8_t v___x_580_; 
v___x_580_ = lean_unbox(v_defValue_577_);
return v___x_580_;
}
else
{
lean_object* v_val_581_; 
v_val_581_ = lean_ctor_get(v___x_579_, 0);
lean_inc(v_val_581_);
lean_dec_ref_known(v___x_579_, 1);
if (lean_obj_tag(v_val_581_) == 1)
{
uint8_t v_v_582_; 
v_v_582_ = lean_ctor_get_uint8(v_val_581_, 0);
lean_dec_ref_known(v_val_581_, 0);
return v_v_582_;
}
else
{
uint8_t v___x_583_; 
lean_dec(v_val_581_);
v___x_583_ = lean_unbox(v_defValue_577_);
return v___x_583_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3___boxed(lean_object* v_opts_584_, lean_object* v_opt_585_){
_start:
{
uint8_t v_res_586_; lean_object* v_r_587_; 
v_res_586_ = l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3(v_opts_584_, v_opt_585_);
lean_dec_ref(v_opt_585_);
lean_dec_ref(v_opts_584_);
v_r_587_ = lean_box(v_res_586_);
return v_r_587_;
}
}
static lean_object* _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0(void){
_start:
{
lean_object* v___x_588_; 
v___x_588_ = l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
return v___x_588_;
}
}
static lean_object* _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1(void){
_start:
{
lean_object* v___x_589_; lean_object* v___x_590_; 
v___x_589_ = lean_obj_once(&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0, &l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0_once, _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__0);
v___x_590_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_590_, 0, v___x_589_);
return v___x_590_;
}
}
static lean_object* _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2(void){
_start:
{
lean_object* v___x_591_; lean_object* v___x_592_; lean_object* v___x_593_; 
v___x_591_ = lean_obj_once(&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1, &l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1_once, _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__1);
v___x_592_ = lean_unsigned_to_nat(0u);
v___x_593_ = lean_alloc_ctor(0, 11, 0);
lean_ctor_set(v___x_593_, 0, v___x_592_);
lean_ctor_set(v___x_593_, 1, v___x_592_);
lean_ctor_set(v___x_593_, 2, v___x_592_);
lean_ctor_set(v___x_593_, 3, v___x_592_);
lean_ctor_set(v___x_593_, 4, v___x_591_);
lean_ctor_set(v___x_593_, 5, v___x_591_);
lean_ctor_set(v___x_593_, 6, v___x_591_);
lean_ctor_set(v___x_593_, 7, v___x_591_);
lean_ctor_set(v___x_593_, 8, v___x_591_);
lean_ctor_set(v___x_593_, 9, v___x_591_);
lean_ctor_set(v___x_593_, 10, v___x_591_);
return v___x_593_;
}
}
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2(lean_object* v_ref_595_, lean_object* v_msgData_596_, uint8_t v_severity_597_, uint8_t v_isSilent_598_, lean_object* v___y_599_, lean_object* v___y_600_, lean_object* v___y_601_, lean_object* v___y_602_){
_start:
{
uint8_t v___y_605_; lean_object* v___y_606_; lean_object* v___y_607_; lean_object* v___y_608_; lean_object* v___y_609_; lean_object* v___y_610_; uint8_t v___y_611_; lean_object* v_toCold_612_; lean_object* v___y_613_; lean_object* v___y_642_; lean_object* v___y_643_; uint8_t v___y_644_; lean_object* v___y_645_; lean_object* v___y_646_; uint8_t v___y_647_; lean_object* v___y_648_; uint8_t v___y_649_; lean_object* v___y_650_; lean_object* v___y_694_; uint8_t v___y_695_; lean_object* v___y_696_; uint8_t v___y_697_; lean_object* v___y_698_; lean_object* v___y_699_; uint8_t v___y_700_; lean_object* v___y_701_; lean_object* v___y_705_; uint8_t v___y_706_; uint8_t v___y_707_; uint8_t v___x_717_; uint8_t v___y_719_; uint8_t v___x_725_; 
v___x_717_ = 2;
v___x_725_ = l_Lean_instBEqMessageSeverity_beq(v_severity_597_, v___x_717_);
if (v___x_725_ == 0)
{
v___y_719_ = v___x_725_;
goto v___jp_718_;
}
else
{
uint8_t v___x_726_; 
lean_inc_ref(v_msgData_596_);
v___x_726_ = l_Lean_MessageData_hasSyntheticSorry(v_msgData_596_);
if (v___x_726_ == 0)
{
v___y_719_ = v___x_726_;
goto v___jp_718_;
}
else
{
lean_object* v___x_727_; lean_object* v___x_728_; 
lean_dec_ref(v_msgData_596_);
v___x_727_ = lean_box(0);
v___x_728_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_728_, 0, v___x_727_);
return v___x_728_;
}
}
v___jp_604_:
{
lean_object* v_currNamespace_614_; lean_object* v_openDecls_615_; lean_object* v___x_616_; lean_object* v___x_617_; lean_object* v___x_618_; lean_object* v___x_619_; lean_object* v_env_620_; lean_object* v_nextMacroScope_621_; lean_object* v_ngen_622_; lean_object* v_auxDeclNGen_623_; lean_object* v_traceState_624_; lean_object* v_cache_625_; lean_object* v_recordedDeps_626_; lean_object* v_messages_627_; lean_object* v_infoState_628_; lean_object* v_snapshotTasks_629_; lean_object* v___x_631_; uint8_t v_isShared_632_; uint8_t v_isSharedCheck_640_; 
v_currNamespace_614_ = lean_ctor_get(v_toCold_612_, 4);
v_openDecls_615_ = lean_ctor_get(v_toCold_612_, 5);
lean_inc(v_openDecls_615_);
lean_inc(v_currNamespace_614_);
v___x_616_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_616_, 0, v_currNamespace_614_);
lean_ctor_set(v___x_616_, 1, v_openDecls_615_);
v___x_617_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_617_, 0, v___x_616_);
lean_ctor_set(v___x_617_, 1, v___y_606_);
lean_inc_ref(v___y_609_);
lean_inc_ref(v___y_610_);
v___x_618_ = lean_alloc_ctor(0, 5, 3);
lean_ctor_set(v___x_618_, 0, v___y_610_);
lean_ctor_set(v___x_618_, 1, v___y_607_);
lean_ctor_set(v___x_618_, 2, v___y_608_);
lean_ctor_set(v___x_618_, 3, v___y_609_);
lean_ctor_set(v___x_618_, 4, v___x_617_);
lean_ctor_set_uint8(v___x_618_, sizeof(void*)*5, v___y_611_);
lean_ctor_set_uint8(v___x_618_, sizeof(void*)*5 + 1, v___y_605_);
lean_ctor_set_uint8(v___x_618_, sizeof(void*)*5 + 2, v_isSilent_598_);
v___x_619_ = lean_st_ref_take(v___y_613_);
v_env_620_ = lean_ctor_get(v___x_619_, 0);
v_nextMacroScope_621_ = lean_ctor_get(v___x_619_, 1);
v_ngen_622_ = lean_ctor_get(v___x_619_, 2);
v_auxDeclNGen_623_ = lean_ctor_get(v___x_619_, 3);
v_traceState_624_ = lean_ctor_get(v___x_619_, 4);
v_cache_625_ = lean_ctor_get(v___x_619_, 5);
v_recordedDeps_626_ = lean_ctor_get(v___x_619_, 6);
v_messages_627_ = lean_ctor_get(v___x_619_, 7);
v_infoState_628_ = lean_ctor_get(v___x_619_, 8);
v_snapshotTasks_629_ = lean_ctor_get(v___x_619_, 9);
v_isSharedCheck_640_ = !lean_is_exclusive(v___x_619_);
if (v_isSharedCheck_640_ == 0)
{
v___x_631_ = v___x_619_;
v_isShared_632_ = v_isSharedCheck_640_;
goto v_resetjp_630_;
}
else
{
lean_inc(v_snapshotTasks_629_);
lean_inc(v_infoState_628_);
lean_inc(v_messages_627_);
lean_inc(v_recordedDeps_626_);
lean_inc(v_cache_625_);
lean_inc(v_traceState_624_);
lean_inc(v_auxDeclNGen_623_);
lean_inc(v_ngen_622_);
lean_inc(v_nextMacroScope_621_);
lean_inc(v_env_620_);
lean_dec(v___x_619_);
v___x_631_ = lean_box(0);
v_isShared_632_ = v_isSharedCheck_640_;
goto v_resetjp_630_;
}
v_resetjp_630_:
{
lean_object* v___x_633_; lean_object* v___x_634_; lean_object* v___x_636_; 
v___x_633_ = lean_box(0);
v___x_634_ = l_Lean_MessageLog_add(v___x_618_, v_messages_627_);
if (v_isShared_632_ == 0)
{
lean_ctor_set(v___x_631_, 7, v___x_634_);
v___x_636_ = v___x_631_;
goto v_reusejp_635_;
}
else
{
lean_object* v_reuseFailAlloc_639_; 
v_reuseFailAlloc_639_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_639_, 0, v_env_620_);
lean_ctor_set(v_reuseFailAlloc_639_, 1, v_nextMacroScope_621_);
lean_ctor_set(v_reuseFailAlloc_639_, 2, v_ngen_622_);
lean_ctor_set(v_reuseFailAlloc_639_, 3, v_auxDeclNGen_623_);
lean_ctor_set(v_reuseFailAlloc_639_, 4, v_traceState_624_);
lean_ctor_set(v_reuseFailAlloc_639_, 5, v_cache_625_);
lean_ctor_set(v_reuseFailAlloc_639_, 6, v_recordedDeps_626_);
lean_ctor_set(v_reuseFailAlloc_639_, 7, v___x_634_);
lean_ctor_set(v_reuseFailAlloc_639_, 8, v_infoState_628_);
lean_ctor_set(v_reuseFailAlloc_639_, 9, v_snapshotTasks_629_);
v___x_636_ = v_reuseFailAlloc_639_;
goto v_reusejp_635_;
}
v_reusejp_635_:
{
lean_object* v___x_637_; lean_object* v___x_638_; 
v___x_637_ = lean_st_ref_put(v___y_613_, v___x_636_);
v___x_638_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_638_, 0, v___x_633_);
return v___x_638_;
}
}
}
v___jp_641_:
{
lean_object* v_fileName_651_; lean_object* v_fileMap_652_; lean_object* v___x_653_; lean_object* v___x_654_; lean_object* v_env_655_; lean_object* v___x_656_; lean_object* v___x_657_; 
v_fileName_651_ = lean_ctor_get(v___y_648_, 0);
v_fileMap_652_ = lean_ctor_get(v___y_648_, 1);
v___x_653_ = l___private_Lean_Log_0__Lean_MessageData_appendDescriptionWidgetIfNamed(v_msgData_596_);
v___x_654_ = lean_st_ref_get(v___y_602_);
v_env_655_ = lean_ctor_get(v___x_654_, 0);
lean_inc_ref(v_env_655_);
lean_dec(v___x_654_);
v___x_656_ = lean_st_ref_get(v___y_600_);
v___x_657_ = l_Lean_Compiler_LCNF_getPurity___redArg(v___y_599_);
if (lean_obj_tag(v___x_657_) == 0)
{
lean_object* v_a_658_; lean_object* v___x_660_; uint8_t v_isShared_661_; uint8_t v_isSharedCheck_684_; 
v_a_658_ = lean_ctor_get(v___x_657_, 0);
v_isSharedCheck_684_ = !lean_is_exclusive(v___x_657_);
if (v_isSharedCheck_684_ == 0)
{
v___x_660_ = v___x_657_;
v_isShared_661_ = v_isSharedCheck_684_;
goto v_resetjp_659_;
}
else
{
lean_inc(v_a_658_);
lean_dec(v___x_657_);
v___x_660_ = lean_box(0);
v_isShared_661_ = v_isSharedCheck_684_;
goto v_resetjp_659_;
}
v_resetjp_659_:
{
lean_object* v_lctx_662_; lean_object* v___x_664_; uint8_t v_isShared_665_; uint8_t v_isSharedCheck_682_; 
v_lctx_662_ = lean_ctor_get(v___x_656_, 0);
v_isSharedCheck_682_ = !lean_is_exclusive(v___x_656_);
if (v_isSharedCheck_682_ == 0)
{
lean_object* v_unused_683_; 
v_unused_683_ = lean_ctor_get(v___x_656_, 1);
lean_dec(v_unused_683_);
v___x_664_ = v___x_656_;
v_isShared_665_ = v_isSharedCheck_682_;
goto v_resetjp_663_;
}
else
{
lean_inc(v_lctx_662_);
lean_dec(v___x_656_);
v___x_664_ = lean_box(0);
v_isShared_665_ = v_isSharedCheck_682_;
goto v_resetjp_663_;
}
v_resetjp_663_:
{
uint8_t v___x_666_; lean_object* v___x_667_; lean_object* v___x_668_; lean_object* v___x_669_; lean_object* v___x_671_; 
v___x_666_ = lean_unbox(v_a_658_);
lean_dec(v_a_658_);
v___x_667_ = l_Lean_Compiler_LCNF_LCtx_toLocalContext(v_lctx_662_, v___x_666_);
lean_dec_ref(v_lctx_662_);
v___x_668_ = lean_obj_once(&l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2, &l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2_once, _init_l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__2);
v___x_669_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v___x_669_, 0, v_env_655_);
lean_ctor_set(v___x_669_, 1, v___x_668_);
lean_ctor_set(v___x_669_, 2, v___x_667_);
lean_ctor_set(v___x_669_, 3, v___y_646_);
if (v_isShared_665_ == 0)
{
lean_ctor_set_tag(v___x_664_, 3);
lean_ctor_set(v___x_664_, 1, v___x_653_);
lean_ctor_set(v___x_664_, 0, v___x_669_);
v___x_671_ = v___x_664_;
goto v_reusejp_670_;
}
else
{
lean_object* v_reuseFailAlloc_681_; 
v_reuseFailAlloc_681_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v_reuseFailAlloc_681_, 0, v___x_669_);
lean_ctor_set(v_reuseFailAlloc_681_, 1, v___x_653_);
v___x_671_ = v_reuseFailAlloc_681_;
goto v_reusejp_670_;
}
v_reusejp_670_:
{
lean_object* v___x_672_; lean_object* v___x_673_; lean_object* v___x_674_; lean_object* v___x_675_; 
lean_inc_ref_n(v_fileMap_652_, 2);
v___x_672_ = l_Lean_FileMap_toPosition(v_fileMap_652_, v___y_645_);
lean_dec(v___y_645_);
v___x_673_ = l_Lean_FileMap_toPosition(v_fileMap_652_, v___y_650_);
lean_dec(v___y_650_);
v___x_674_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_674_, 0, v___x_673_);
v___x_675_ = ((lean_object*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___closed__3));
if (v___y_647_ == 0)
{
lean_del_object(v___x_660_);
lean_dec_ref(v___y_642_);
v___y_605_ = v___y_644_;
v___y_606_ = v___x_671_;
v___y_607_ = v___x_672_;
v___y_608_ = v___x_674_;
v___y_609_ = v___x_675_;
v___y_610_ = v_fileName_651_;
v___y_611_ = v___y_649_;
v_toCold_612_ = v___y_643_;
v___y_613_ = v___y_602_;
goto v___jp_604_;
}
else
{
uint8_t v___x_676_; 
lean_inc_ref(v___x_671_);
v___x_676_ = l_Lean_MessageData_hasTag(v___y_642_, v___x_671_);
if (v___x_676_ == 0)
{
lean_object* v___x_677_; lean_object* v___x_679_; 
lean_dec_ref_known(v___x_674_, 1);
lean_dec_ref(v___x_672_);
lean_dec_ref(v___x_671_);
v___x_677_ = lean_box(0);
if (v_isShared_661_ == 0)
{
lean_ctor_set(v___x_660_, 0, v___x_677_);
v___x_679_ = v___x_660_;
goto v_reusejp_678_;
}
else
{
lean_object* v_reuseFailAlloc_680_; 
v_reuseFailAlloc_680_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_680_, 0, v___x_677_);
v___x_679_ = v_reuseFailAlloc_680_;
goto v_reusejp_678_;
}
v_reusejp_678_:
{
return v___x_679_;
}
}
else
{
lean_del_object(v___x_660_);
v___y_605_ = v___y_644_;
v___y_606_ = v___x_671_;
v___y_607_ = v___x_672_;
v___y_608_ = v___x_674_;
v___y_609_ = v___x_675_;
v___y_610_ = v_fileName_651_;
v___y_611_ = v___y_649_;
v_toCold_612_ = v___y_643_;
v___y_613_ = v___y_602_;
goto v___jp_604_;
}
}
}
}
}
}
else
{
lean_object* v_a_685_; lean_object* v___x_687_; uint8_t v_isShared_688_; uint8_t v_isSharedCheck_692_; 
lean_dec(v___x_656_);
lean_dec_ref(v_env_655_);
lean_dec_ref(v___x_653_);
lean_dec(v___y_650_);
lean_dec_ref(v___y_646_);
lean_dec(v___y_645_);
lean_dec_ref(v___y_642_);
v_a_685_ = lean_ctor_get(v___x_657_, 0);
v_isSharedCheck_692_ = !lean_is_exclusive(v___x_657_);
if (v_isSharedCheck_692_ == 0)
{
v___x_687_ = v___x_657_;
v_isShared_688_ = v_isSharedCheck_692_;
goto v_resetjp_686_;
}
else
{
lean_inc(v_a_685_);
lean_dec(v___x_657_);
v___x_687_ = lean_box(0);
v_isShared_688_ = v_isSharedCheck_692_;
goto v_resetjp_686_;
}
v_resetjp_686_:
{
lean_object* v___x_690_; 
if (v_isShared_688_ == 0)
{
v___x_690_ = v___x_687_;
goto v_reusejp_689_;
}
else
{
lean_object* v_reuseFailAlloc_691_; 
v_reuseFailAlloc_691_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_691_, 0, v_a_685_);
v___x_690_ = v_reuseFailAlloc_691_;
goto v_reusejp_689_;
}
v_reusejp_689_:
{
return v___x_690_;
}
}
}
}
v___jp_693_:
{
lean_object* v___x_702_; 
v___x_702_ = l_Lean_Syntax_getTailPos_x3f(v___y_699_, v___y_700_);
lean_dec(v___y_699_);
if (lean_obj_tag(v___x_702_) == 0)
{
lean_inc(v___y_701_);
v___y_642_ = v___y_694_;
v___y_643_ = v___y_696_;
v___y_644_ = v___y_697_;
v___y_645_ = v___y_701_;
v___y_646_ = v___y_698_;
v___y_647_ = v___y_695_;
v___y_648_ = v___y_696_;
v___y_649_ = v___y_700_;
v___y_650_ = v___y_701_;
goto v___jp_641_;
}
else
{
lean_object* v_val_703_; 
v_val_703_ = lean_ctor_get(v___x_702_, 0);
lean_inc(v_val_703_);
lean_dec_ref_known(v___x_702_, 1);
v___y_642_ = v___y_694_;
v___y_643_ = v___y_696_;
v___y_644_ = v___y_697_;
v___y_645_ = v___y_701_;
v___y_646_ = v___y_698_;
v___y_647_ = v___y_695_;
v___y_648_ = v___y_696_;
v___y_649_ = v___y_700_;
v___y_650_ = v_val_703_;
goto v___jp_641_;
}
}
v___jp_704_:
{
lean_object* v_toCold_708_; lean_object* v_ref_709_; uint8_t v_suppressElabErrors_710_; lean_object* v___x_711_; lean_object* v___f_712_; lean_object* v_ref_713_; lean_object* v___x_714_; 
v_toCold_708_ = lean_ctor_get(v___y_601_, 0);
v_ref_709_ = lean_ctor_get(v___y_601_, 2);
v_suppressElabErrors_710_ = lean_ctor_get_uint8(v___y_601_, sizeof(void*)*3 + 2);
v___x_711_ = lean_box(v_suppressElabErrors_710_);
v___f_712_ = lean_alloc_closure((void*)(l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___lam__0___boxed), 2, 1);
lean_closure_set(v___f_712_, 0, v___x_711_);
v_ref_713_ = l_Lean_replaceRef(v_ref_595_, v_ref_709_);
v___x_714_ = l_Lean_Syntax_getPos_x3f(v_ref_713_, v___y_706_);
if (lean_obj_tag(v___x_714_) == 0)
{
lean_object* v___x_715_; 
v___x_715_ = lean_unsigned_to_nat(0u);
v___y_694_ = v___f_712_;
v___y_695_ = v_suppressElabErrors_710_;
v___y_696_ = v_toCold_708_;
v___y_697_ = v___y_707_;
v___y_698_ = v___y_705_;
v___y_699_ = v_ref_713_;
v___y_700_ = v___y_706_;
v___y_701_ = v___x_715_;
goto v___jp_693_;
}
else
{
lean_object* v_val_716_; 
v_val_716_ = lean_ctor_get(v___x_714_, 0);
lean_inc(v_val_716_);
lean_dec_ref_known(v___x_714_, 1);
v___y_694_ = v___f_712_;
v___y_695_ = v_suppressElabErrors_710_;
v___y_696_ = v_toCold_708_;
v___y_697_ = v___y_707_;
v___y_698_ = v___y_705_;
v___y_699_ = v_ref_713_;
v___y_700_ = v___y_706_;
v___y_701_ = v_val_716_;
goto v___jp_693_;
}
}
v___jp_718_:
{
lean_object* v___x_720_; uint8_t v___x_721_; uint8_t v___x_722_; 
v___x_720_ = l_Lean_Core_instMonadOptionsCoreM_checkedOptions(v___y_601_);
v___x_721_ = 1;
v___x_722_ = l_Lean_instBEqMessageSeverity_beq(v_severity_597_, v___x_721_);
if (v___x_722_ == 0)
{
v___y_705_ = v___x_720_;
v___y_706_ = v___y_719_;
v___y_707_ = v_severity_597_;
goto v___jp_704_;
}
else
{
lean_object* v___x_723_; uint8_t v___x_724_; 
v___x_723_ = l_Lean_warningAsError;
v___x_724_ = l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3(v___x_720_, v___x_723_);
if (v___x_724_ == 0)
{
v___y_705_ = v___x_720_;
v___y_706_ = v___y_719_;
v___y_707_ = v_severity_597_;
goto v___jp_704_;
}
else
{
v___y_705_ = v___x_720_;
v___y_706_ = v___y_719_;
v___y_707_ = v___x_717_;
goto v___jp_704_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2___boxed(lean_object* v_ref_729_, lean_object* v_msgData_730_, lean_object* v_severity_731_, lean_object* v_isSilent_732_, lean_object* v___y_733_, lean_object* v___y_734_, lean_object* v___y_735_, lean_object* v___y_736_, lean_object* v___y_737_){
_start:
{
uint8_t v_severity_boxed_738_; uint8_t v_isSilent_boxed_739_; lean_object* v_res_740_; 
v_severity_boxed_738_ = lean_unbox(v_severity_731_);
v_isSilent_boxed_739_ = lean_unbox(v_isSilent_732_);
v_res_740_ = l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2(v_ref_729_, v_msgData_730_, v_severity_boxed_738_, v_isSilent_boxed_739_, v___y_733_, v___y_734_, v___y_735_, v___y_736_);
lean_dec(v___y_736_);
lean_dec_ref(v___y_735_);
lean_dec(v___y_734_);
lean_dec_ref(v___y_733_);
lean_dec(v_ref_729_);
return v_res_740_;
}
}
LEAN_EXPORT lean_object* l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1(lean_object* v_msgData_741_, uint8_t v_severity_742_, uint8_t v_isSilent_743_, lean_object* v___y_744_, lean_object* v___y_745_, lean_object* v___y_746_, lean_object* v___y_747_){
_start:
{
lean_object* v_ref_749_; lean_object* v___x_750_; 
v_ref_749_ = lean_ctor_get(v___y_746_, 2);
v___x_750_ = l_Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2(v_ref_749_, v_msgData_741_, v_severity_742_, v_isSilent_743_, v___y_744_, v___y_745_, v___y_746_, v___y_747_);
return v___x_750_;
}
}
LEAN_EXPORT lean_object* l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1___boxed(lean_object* v_msgData_751_, lean_object* v_severity_752_, lean_object* v_isSilent_753_, lean_object* v___y_754_, lean_object* v___y_755_, lean_object* v___y_756_, lean_object* v___y_757_, lean_object* v___y_758_){
_start:
{
uint8_t v_severity_boxed_759_; uint8_t v_isSilent_boxed_760_; lean_object* v_res_761_; 
v_severity_boxed_759_ = lean_unbox(v_severity_752_);
v_isSilent_boxed_760_ = lean_unbox(v_isSilent_753_);
v_res_761_ = l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1(v_msgData_751_, v_severity_boxed_759_, v_isSilent_boxed_760_, v___y_754_, v___y_755_, v___y_756_, v___y_757_);
lean_dec(v___y_757_);
lean_dec_ref(v___y_756_);
lean_dec(v___y_755_);
lean_dec_ref(v___y_754_);
return v_res_761_;
}
}
LEAN_EXPORT lean_object* l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1(lean_object* v_msgData_762_, lean_object* v___y_763_, lean_object* v___y_764_, lean_object* v___y_765_, lean_object* v___y_766_){
_start:
{
uint8_t v___x_768_; uint8_t v___x_769_; lean_object* v___x_770_; 
v___x_768_ = 2;
v___x_769_ = 0;
v___x_770_ = l_Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1(v_msgData_762_, v___x_768_, v___x_769_, v___y_763_, v___y_764_, v___y_765_, v___y_766_);
return v___x_770_;
}
}
LEAN_EXPORT lean_object* l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1___boxed(lean_object* v_msgData_771_, lean_object* v___y_772_, lean_object* v___y_773_, lean_object* v___y_774_, lean_object* v___y_775_, lean_object* v___y_776_){
_start:
{
lean_object* v_res_777_; 
v_res_777_ = l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1(v_msgData_771_, v___y_772_, v___y_773_, v___y_774_, v___y_775_);
lean_dec(v___y_775_);
lean_dec_ref(v___y_774_);
lean_dec(v___y_773_);
lean_dec_ref(v___y_772_);
return v_res_777_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1(void){
_start:
{
lean_object* v___x_779_; lean_object* v___x_780_; 
v___x_779_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__0));
v___x_780_ = l_Lean_stringToMessageData(v___x_779_);
return v___x_780_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3(void){
_start:
{
lean_object* v___x_782_; lean_object* v___x_783_; 
v___x_782_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__2));
v___x_783_ = l_Lean_stringToMessageData(v___x_782_);
return v___x_783_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl(lean_object* v_decl_784_, lean_object* v_a_785_, lean_object* v_a_786_, lean_object* v_a_787_, lean_object* v_a_788_){
_start:
{
lean_object* v_value_790_; 
v_value_790_ = lean_ctor_get(v_decl_784_, 1);
lean_inc_ref(v_value_790_);
if (lean_obj_tag(v_value_790_) == 0)
{
lean_object* v_toSignature_791_; uint8_t v_recursive_792_; lean_object* v_inlineAttr_x3f_793_; lean_object* v_code_794_; lean_object* v___x_796_; uint8_t v_isShared_797_; uint8_t v_isSharedCheck_935_; 
v_toSignature_791_ = lean_ctor_get(v_decl_784_, 0);
lean_inc_ref(v_toSignature_791_);
v_recursive_792_ = lean_ctor_get_uint8(v_decl_784_, sizeof(void*)*3);
v_inlineAttr_x3f_793_ = lean_ctor_get(v_decl_784_, 2);
v_code_794_ = lean_ctor_get(v_value_790_, 0);
v_isSharedCheck_935_ = !lean_is_exclusive(v_value_790_);
if (v_isSharedCheck_935_ == 0)
{
v___x_796_ = v_value_790_;
v_isShared_797_ = v_isSharedCheck_935_;
goto v_resetjp_795_;
}
else
{
lean_inc(v_code_794_);
lean_dec(v_value_790_);
v___x_796_ = lean_box(0);
v_isShared_797_ = v_isSharedCheck_935_;
goto v_resetjp_795_;
}
v_resetjp_795_:
{
lean_object* v___x_798_; lean_object* v_env_799_; lean_object* v_name_800_; lean_object* v_levelParams_801_; lean_object* v_type_802_; lean_object* v_params_803_; uint8_t v_safe_804_; lean_object* v___x_806_; uint8_t v_isShared_807_; uint8_t v_isSharedCheck_934_; 
v___x_798_ = lean_st_ref_get(v_a_788_);
v_env_799_ = lean_ctor_get(v___x_798_, 0);
lean_inc_ref(v_env_799_);
lean_dec(v___x_798_);
v_name_800_ = lean_ctor_get(v_toSignature_791_, 0);
v_levelParams_801_ = lean_ctor_get(v_toSignature_791_, 1);
v_type_802_ = lean_ctor_get(v_toSignature_791_, 2);
v_params_803_ = lean_ctor_get(v_toSignature_791_, 3);
v_safe_804_ = lean_ctor_get_uint8(v_toSignature_791_, sizeof(void*)*4);
v_isSharedCheck_934_ = !lean_is_exclusive(v_toSignature_791_);
if (v_isSharedCheck_934_ == 0)
{
v___x_806_ = v_toSignature_791_;
v_isShared_807_ = v_isSharedCheck_934_;
goto v_resetjp_805_;
}
else
{
lean_inc(v_params_803_);
lean_inc(v_type_802_);
lean_inc(v_levelParams_801_);
lean_inc(v_name_800_);
lean_dec(v_toSignature_791_);
v___x_806_ = lean_box(0);
v_isShared_807_ = v_isSharedCheck_934_;
goto v_resetjp_805_;
}
v_resetjp_805_:
{
uint8_t v___x_808_; lean_object* v___x_809_; 
v___x_808_ = 0;
lean_inc(v_name_800_);
v___x_809_ = l_Lean_Environment_find_x3f(v_env_799_, v_name_800_, v___x_808_);
if (lean_obj_tag(v___x_809_) == 1)
{
lean_object* v_val_810_; lean_object* v___x_811_; lean_object* v_env_812_; lean_object* v___x_813_; lean_object* v___x_814_; 
v_val_810_ = lean_ctor_get(v___x_809_, 0);
lean_inc(v_val_810_);
lean_dec_ref_known(v___x_809_, 1);
v___x_811_ = lean_st_ref_get(v_a_788_);
v_env_812_ = lean_ctor_get(v___x_811_, 0);
lean_inc_ref(v_env_812_);
lean_dec(v___x_811_);
v___x_813_ = l_Lean_markedType(v_env_812_, v_val_810_);
lean_dec(v_val_810_);
v___x_814_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v___x_813_, v_a_787_, v_a_788_);
if (lean_obj_tag(v___x_814_) == 0)
{
lean_object* v_a_815_; lean_object* v___x_817_; uint8_t v_isShared_818_; uint8_t v_isSharedCheck_924_; 
v_a_815_ = lean_ctor_get(v___x_814_, 0);
v_isSharedCheck_924_ = !lean_is_exclusive(v___x_814_);
if (v_isSharedCheck_924_ == 0)
{
v___x_817_ = v___x_814_;
v_isShared_818_ = v_isSharedCheck_924_;
goto v_resetjp_816_;
}
else
{
lean_inc(v_a_815_);
lean_dec(v___x_814_);
v___x_817_ = lean_box(0);
v_isShared_818_ = v_isSharedCheck_924_;
goto v_resetjp_816_;
}
v_resetjp_816_:
{
uint8_t v___x_819_; 
v___x_819_ = lean_unbox(v_a_815_);
lean_dec(v_a_815_);
if (v___x_819_ == 0)
{
lean_object* v___x_821_; 
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
if (v_isShared_818_ == 0)
{
lean_ctor_set(v___x_817_, 0, v_decl_784_);
v___x_821_ = v___x_817_;
goto v_reusejp_820_;
}
else
{
lean_object* v_reuseFailAlloc_822_; 
v_reuseFailAlloc_822_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_822_, 0, v_decl_784_);
v___x_821_ = v_reuseFailAlloc_822_;
goto v_reusejp_820_;
}
v_reusejp_820_:
{
return v___x_821_;
}
}
else
{
lean_object* v___x_823_; 
lean_del_object(v___x_817_);
lean_inc(v_name_800_);
v___x_823_ = l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(v_name_800_, v_a_787_, v_a_788_);
if (lean_obj_tag(v___x_823_) == 0)
{
lean_object* v_a_824_; lean_object* v___x_826_; uint8_t v_isShared_827_; uint8_t v_isSharedCheck_915_; 
v_a_824_ = lean_ctor_get(v___x_823_, 0);
v_isSharedCheck_915_ = !lean_is_exclusive(v___x_823_);
if (v_isSharedCheck_915_ == 0)
{
v___x_826_ = v___x_823_;
v_isShared_827_ = v_isSharedCheck_915_;
goto v_resetjp_825_;
}
else
{
lean_inc(v_a_824_);
lean_dec(v___x_823_);
v___x_826_ = lean_box(0);
v_isShared_827_ = v_isSharedCheck_915_;
goto v_resetjp_825_;
}
v_resetjp_825_:
{
if (lean_obj_tag(v_a_824_) == 1)
{
lean_object* v_val_828_; lean_object* v_params_829_; lean_object* v_result_830_; lean_object* v_body_832_; lean_object* v___y_833_; lean_object* v___y_834_; lean_object* v___y_835_; lean_object* v___y_836_; uint8_t v___x_866_; uint8_t v___x_867_; uint8_t v___x_868_; 
v_val_828_ = lean_ctor_get(v_a_824_, 0);
lean_inc(v_val_828_);
lean_dec_ref_known(v_a_824_, 1);
v_params_829_ = lean_ctor_get(v_val_828_, 0);
lean_inc_ref(v_params_829_);
v_result_830_ = lean_ctor_get(v_val_828_, 3);
v___x_866_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(v_result_830_);
v___x_867_ = 2;
v___x_868_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v___x_866_, v___x_867_);
if (v___x_868_ == 0)
{
goto v___jp_869_;
}
else
{
lean_object* v___x_887_; lean_object* v___x_888_; uint8_t v___x_889_; 
v___x_887_ = lean_array_get_size(v_params_803_);
v___x_888_ = lean_unsigned_to_nat(0u);
v___x_889_ = lean_nat_dec_eq(v___x_887_, v___x_888_);
if (v___x_889_ == 0)
{
goto v___jp_869_;
}
else
{
lean_object* v___x_890_; lean_object* v___x_891_; lean_object* v___x_892_; lean_object* v___x_893_; lean_object* v___x_894_; lean_object* v___x_895_; 
lean_dec_ref(v_params_829_);
lean_dec(v_val_828_);
lean_del_object(v___x_826_);
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
v___x_890_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__1);
v___x_891_ = l_Lean_MessageData_ofConstName(v_name_800_, v___x_808_);
v___x_892_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_892_, 0, v___x_890_);
lean_ctor_set(v___x_892_, 1, v___x_891_);
v___x_893_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___closed__3);
v___x_894_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_894_, 0, v___x_892_);
lean_ctor_set(v___x_894_, 1, v___x_893_);
v___x_895_ = l_Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1(v___x_894_, v_a_785_, v_a_786_, v_a_787_, v_a_788_);
if (lean_obj_tag(v___x_895_) == 0)
{
lean_object* v___x_897_; uint8_t v_isShared_898_; uint8_t v_isSharedCheck_902_; 
v_isSharedCheck_902_ = !lean_is_exclusive(v___x_895_);
if (v_isSharedCheck_902_ == 0)
{
lean_object* v_unused_903_; 
v_unused_903_ = lean_ctor_get(v___x_895_, 0);
lean_dec(v_unused_903_);
v___x_897_ = v___x_895_;
v_isShared_898_ = v_isSharedCheck_902_;
goto v_resetjp_896_;
}
else
{
lean_dec(v___x_895_);
v___x_897_ = lean_box(0);
v_isShared_898_ = v_isSharedCheck_902_;
goto v_resetjp_896_;
}
v_resetjp_896_:
{
lean_object* v___x_900_; 
if (v_isShared_898_ == 0)
{
lean_ctor_set(v___x_897_, 0, v_decl_784_);
v___x_900_ = v___x_897_;
goto v_reusejp_899_;
}
else
{
lean_object* v_reuseFailAlloc_901_; 
v_reuseFailAlloc_901_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_901_, 0, v_decl_784_);
v___x_900_ = v_reuseFailAlloc_901_;
goto v_reusejp_899_;
}
v_reusejp_899_:
{
return v___x_900_;
}
}
}
else
{
lean_object* v_a_904_; lean_object* v___x_906_; uint8_t v_isShared_907_; uint8_t v_isSharedCheck_911_; 
lean_dec_ref(v_decl_784_);
v_a_904_ = lean_ctor_get(v___x_895_, 0);
v_isSharedCheck_911_ = !lean_is_exclusive(v___x_895_);
if (v_isSharedCheck_911_ == 0)
{
v___x_906_ = v___x_895_;
v_isShared_907_ = v_isSharedCheck_911_;
goto v_resetjp_905_;
}
else
{
lean_inc(v_a_904_);
lean_dec(v___x_895_);
v___x_906_ = lean_box(0);
v_isShared_907_ = v_isSharedCheck_911_;
goto v_resetjp_905_;
}
v_resetjp_905_:
{
lean_object* v___x_909_; 
if (v_isShared_907_ == 0)
{
v___x_909_ = v___x_906_;
goto v_reusejp_908_;
}
else
{
lean_object* v_reuseFailAlloc_910_; 
v_reuseFailAlloc_910_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_910_, 0, v_a_904_);
v___x_909_ = v_reuseFailAlloc_910_;
goto v_reusejp_908_;
}
v_reusejp_908_:
{
return v___x_909_;
}
}
}
}
}
v___jp_831_:
{
lean_object* v___x_837_; lean_object* v___x_838_; lean_object* v___x_839_; lean_object* v___x_840_; 
v___x_837_ = lean_array_get_size(v_params_803_);
v___x_838_ = lean_unsigned_to_nat(0u);
v___x_839_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_839_, 0, v_body_832_);
lean_ctor_set(v___x_839_, 1, v_params_803_);
lean_inc(v_name_800_);
v___x_840_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg(v___x_837_, v_params_829_, v_val_828_, v_name_800_, v___x_838_, v___x_839_, v___y_833_, v___y_834_, v___y_835_, v___y_836_);
lean_dec(v_val_828_);
lean_dec_ref(v_params_829_);
if (lean_obj_tag(v___x_840_) == 0)
{
lean_object* v_a_841_; lean_object* v___x_843_; uint8_t v_isShared_844_; uint8_t v_isSharedCheck_857_; 
v_a_841_ = lean_ctor_get(v___x_840_, 0);
v_isSharedCheck_857_ = !lean_is_exclusive(v___x_840_);
if (v_isSharedCheck_857_ == 0)
{
v___x_843_ = v___x_840_;
v_isShared_844_ = v_isSharedCheck_857_;
goto v_resetjp_842_;
}
else
{
lean_inc(v_a_841_);
lean_dec(v___x_840_);
v___x_843_ = lean_box(0);
v_isShared_844_ = v_isSharedCheck_857_;
goto v_resetjp_842_;
}
v_resetjp_842_:
{
lean_object* v_fst_845_; lean_object* v_snd_846_; lean_object* v___x_848_; 
v_fst_845_ = lean_ctor_get(v_a_841_, 0);
lean_inc(v_fst_845_);
v_snd_846_ = lean_ctor_get(v_a_841_, 1);
lean_inc(v_snd_846_);
lean_dec(v_a_841_);
if (v_isShared_807_ == 0)
{
lean_ctor_set(v___x_806_, 3, v_snd_846_);
v___x_848_ = v___x_806_;
goto v_reusejp_847_;
}
else
{
lean_object* v_reuseFailAlloc_856_; 
v_reuseFailAlloc_856_ = lean_alloc_ctor(0, 4, 1);
lean_ctor_set(v_reuseFailAlloc_856_, 0, v_name_800_);
lean_ctor_set(v_reuseFailAlloc_856_, 1, v_levelParams_801_);
lean_ctor_set(v_reuseFailAlloc_856_, 2, v_type_802_);
lean_ctor_set(v_reuseFailAlloc_856_, 3, v_snd_846_);
lean_ctor_set_uint8(v_reuseFailAlloc_856_, sizeof(void*)*4, v_safe_804_);
v___x_848_ = v_reuseFailAlloc_856_;
goto v_reusejp_847_;
}
v_reusejp_847_:
{
lean_object* v___x_850_; 
if (v_isShared_797_ == 0)
{
lean_ctor_set(v___x_796_, 0, v_fst_845_);
v___x_850_ = v___x_796_;
goto v_reusejp_849_;
}
else
{
lean_object* v_reuseFailAlloc_855_; 
v_reuseFailAlloc_855_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_855_, 0, v_fst_845_);
v___x_850_ = v_reuseFailAlloc_855_;
goto v_reusejp_849_;
}
v_reusejp_849_:
{
lean_object* v___x_851_; lean_object* v___x_853_; 
v___x_851_ = lean_alloc_ctor(0, 3, 1);
lean_ctor_set(v___x_851_, 0, v___x_848_);
lean_ctor_set(v___x_851_, 1, v___x_850_);
lean_ctor_set(v___x_851_, 2, v_inlineAttr_x3f_793_);
lean_ctor_set_uint8(v___x_851_, sizeof(void*)*3, v_recursive_792_);
if (v_isShared_844_ == 0)
{
lean_ctor_set(v___x_843_, 0, v___x_851_);
v___x_853_ = v___x_843_;
goto v_reusejp_852_;
}
else
{
lean_object* v_reuseFailAlloc_854_; 
v_reuseFailAlloc_854_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_854_, 0, v___x_851_);
v___x_853_ = v_reuseFailAlloc_854_;
goto v_reusejp_852_;
}
v_reusejp_852_:
{
return v___x_853_;
}
}
}
}
}
else
{
lean_object* v_a_858_; lean_object* v___x_860_; uint8_t v_isShared_861_; uint8_t v_isSharedCheck_865_; 
lean_del_object(v___x_806_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec(v_inlineAttr_x3f_793_);
v_a_858_ = lean_ctor_get(v___x_840_, 0);
v_isSharedCheck_865_ = !lean_is_exclusive(v___x_840_);
if (v_isSharedCheck_865_ == 0)
{
v___x_860_ = v___x_840_;
v_isShared_861_ = v_isSharedCheck_865_;
goto v_resetjp_859_;
}
else
{
lean_inc(v_a_858_);
lean_dec(v___x_840_);
v___x_860_ = lean_box(0);
v_isShared_861_ = v_isSharedCheck_865_;
goto v_resetjp_859_;
}
v_resetjp_859_:
{
lean_object* v___x_863_; 
if (v_isShared_861_ == 0)
{
v___x_863_ = v___x_860_;
goto v_reusejp_862_;
}
else
{
lean_object* v_reuseFailAlloc_864_; 
v_reuseFailAlloc_864_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_864_, 0, v_a_858_);
v___x_863_ = v_reuseFailAlloc_864_;
goto v_reusejp_862_;
}
v_reusejp_862_:
{
return v___x_863_;
}
}
}
}
v___jp_869_:
{
lean_object* v___x_870_; lean_object* v___x_871_; uint8_t v___x_872_; 
v___x_870_ = lean_array_get_size(v_params_829_);
v___x_871_ = lean_array_get_size(v_params_803_);
v___x_872_ = lean_nat_dec_eq(v___x_870_, v___x_871_);
if (v___x_872_ == 0)
{
lean_object* v___x_874_; 
lean_dec_ref(v_params_829_);
lean_dec(v_val_828_);
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
if (v_isShared_827_ == 0)
{
lean_ctor_set(v___x_826_, 0, v_decl_784_);
v___x_874_ = v___x_826_;
goto v_reusejp_873_;
}
else
{
lean_object* v_reuseFailAlloc_875_; 
v_reuseFailAlloc_875_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_875_, 0, v_decl_784_);
v___x_874_ = v_reuseFailAlloc_875_;
goto v_reusejp_873_;
}
v_reusejp_873_:
{
return v___x_874_;
}
}
else
{
lean_inc(v_inlineAttr_x3f_793_);
lean_del_object(v___x_826_);
lean_dec_ref(v_decl_784_);
if (v___x_868_ == 0)
{
v_body_832_ = v_code_794_;
v___y_833_ = v_a_785_;
v___y_834_ = v_a_786_;
v___y_835_ = v_a_787_;
v___y_836_ = v_a_788_;
goto v___jp_831_;
}
else
{
lean_object* v___x_876_; lean_object* v___x_877_; 
lean_inc(v_name_800_);
v___x_876_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult(v_name_800_);
v___x_877_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_markReturns(v___x_876_, v_code_794_, v_a_785_, v_a_786_, v_a_787_, v_a_788_);
if (lean_obj_tag(v___x_877_) == 0)
{
lean_object* v_a_878_; 
v_a_878_ = lean_ctor_get(v___x_877_, 0);
lean_inc(v_a_878_);
lean_dec_ref_known(v___x_877_, 1);
v_body_832_ = v_a_878_;
v___y_833_ = v_a_785_;
v___y_834_ = v_a_786_;
v___y_835_ = v_a_787_;
v___y_836_ = v_a_788_;
goto v___jp_831_;
}
else
{
lean_object* v_a_879_; lean_object* v___x_881_; uint8_t v_isShared_882_; uint8_t v_isSharedCheck_886_; 
lean_dec_ref(v_params_829_);
lean_dec(v_val_828_);
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec(v_inlineAttr_x3f_793_);
v_a_879_ = lean_ctor_get(v___x_877_, 0);
v_isSharedCheck_886_ = !lean_is_exclusive(v___x_877_);
if (v_isSharedCheck_886_ == 0)
{
v___x_881_ = v___x_877_;
v_isShared_882_ = v_isSharedCheck_886_;
goto v_resetjp_880_;
}
else
{
lean_inc(v_a_879_);
lean_dec(v___x_877_);
v___x_881_ = lean_box(0);
v_isShared_882_ = v_isSharedCheck_886_;
goto v_resetjp_880_;
}
v_resetjp_880_:
{
lean_object* v___x_884_; 
if (v_isShared_882_ == 0)
{
v___x_884_ = v___x_881_;
goto v_reusejp_883_;
}
else
{
lean_object* v_reuseFailAlloc_885_; 
v_reuseFailAlloc_885_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_885_, 0, v_a_879_);
v___x_884_ = v_reuseFailAlloc_885_;
goto v_reusejp_883_;
}
v_reusejp_883_:
{
return v___x_884_;
}
}
}
}
}
}
}
else
{
lean_object* v___x_913_; 
lean_dec(v_a_824_);
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
if (v_isShared_827_ == 0)
{
lean_ctor_set(v___x_826_, 0, v_decl_784_);
v___x_913_ = v___x_826_;
goto v_reusejp_912_;
}
else
{
lean_object* v_reuseFailAlloc_914_; 
v_reuseFailAlloc_914_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_914_, 0, v_decl_784_);
v___x_913_ = v_reuseFailAlloc_914_;
goto v_reusejp_912_;
}
v_reusejp_912_:
{
return v___x_913_;
}
}
}
}
else
{
lean_object* v_a_916_; lean_object* v___x_918_; uint8_t v_isShared_919_; uint8_t v_isSharedCheck_923_; 
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
lean_dec_ref(v_decl_784_);
v_a_916_ = lean_ctor_get(v___x_823_, 0);
v_isSharedCheck_923_ = !lean_is_exclusive(v___x_823_);
if (v_isSharedCheck_923_ == 0)
{
v___x_918_ = v___x_823_;
v_isShared_919_ = v_isSharedCheck_923_;
goto v_resetjp_917_;
}
else
{
lean_inc(v_a_916_);
lean_dec(v___x_823_);
v___x_918_ = lean_box(0);
v_isShared_919_ = v_isSharedCheck_923_;
goto v_resetjp_917_;
}
v_resetjp_917_:
{
lean_object* v___x_921_; 
if (v_isShared_919_ == 0)
{
v___x_921_ = v___x_918_;
goto v_reusejp_920_;
}
else
{
lean_object* v_reuseFailAlloc_922_; 
v_reuseFailAlloc_922_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_922_, 0, v_a_916_);
v___x_921_ = v_reuseFailAlloc_922_;
goto v_reusejp_920_;
}
v_reusejp_920_:
{
return v___x_921_;
}
}
}
}
}
}
else
{
lean_object* v_a_925_; lean_object* v___x_927_; uint8_t v_isShared_928_; uint8_t v_isSharedCheck_932_; 
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
lean_dec_ref(v_decl_784_);
v_a_925_ = lean_ctor_get(v___x_814_, 0);
v_isSharedCheck_932_ = !lean_is_exclusive(v___x_814_);
if (v_isSharedCheck_932_ == 0)
{
v___x_927_ = v___x_814_;
v_isShared_928_ = v_isSharedCheck_932_;
goto v_resetjp_926_;
}
else
{
lean_inc(v_a_925_);
lean_dec(v___x_814_);
v___x_927_ = lean_box(0);
v_isShared_928_ = v_isSharedCheck_932_;
goto v_resetjp_926_;
}
v_resetjp_926_:
{
lean_object* v___x_930_; 
if (v_isShared_928_ == 0)
{
v___x_930_ = v___x_927_;
goto v_reusejp_929_;
}
else
{
lean_object* v_reuseFailAlloc_931_; 
v_reuseFailAlloc_931_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_931_, 0, v_a_925_);
v___x_930_ = v_reuseFailAlloc_931_;
goto v_reusejp_929_;
}
v_reusejp_929_:
{
return v___x_930_;
}
}
}
}
else
{
lean_object* v___x_933_; 
lean_dec(v___x_809_);
lean_del_object(v___x_806_);
lean_dec_ref(v_params_803_);
lean_dec_ref(v_type_802_);
lean_dec(v_levelParams_801_);
lean_dec(v_name_800_);
lean_del_object(v___x_796_);
lean_dec_ref(v_code_794_);
v___x_933_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_933_, 0, v_decl_784_);
return v___x_933_;
}
}
}
}
else
{
lean_object* v___x_936_; 
lean_dec_ref(v_value_790_);
v___x_936_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_936_, 0, v_decl_784_);
return v___x_936_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl___boxed(lean_object* v_decl_937_, lean_object* v_a_938_, lean_object* v_a_939_, lean_object* v_a_940_, lean_object* v_a_941_, lean_object* v_a_942_){
_start:
{
lean_object* v_res_943_; 
v_res_943_ = l_Lean_Compiler_LCNF_Uniqueness_instrumentDecl(v_decl_937_, v_a_938_, v_a_939_, v_a_940_, v_a_941_);
lean_dec(v_a_941_);
lean_dec_ref(v_a_940_);
lean_dec(v_a_939_);
lean_dec_ref(v_a_938_);
return v_res_943_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0(lean_object* v_upperBound_944_, lean_object* v___x_945_, lean_object* v_val_946_, lean_object* v___x_947_, lean_object* v_inst_948_, lean_object* v_R_949_, lean_object* v_a_950_, lean_object* v_b_951_, lean_object* v_c_952_, lean_object* v___y_953_, lean_object* v___y_954_, lean_object* v___y_955_, lean_object* v___y_956_){
_start:
{
lean_object* v___x_958_; 
v___x_958_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___redArg(v_upperBound_944_, v___x_945_, v_val_946_, v___x_947_, v_a_950_, v_b_951_, v___y_953_, v___y_954_, v___y_955_, v___y_956_);
return v___x_958_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0___boxed(lean_object* v_upperBound_959_, lean_object* v___x_960_, lean_object* v_val_961_, lean_object* v___x_962_, lean_object* v_inst_963_, lean_object* v_R_964_, lean_object* v_a_965_, lean_object* v_b_966_, lean_object* v_c_967_, lean_object* v___y_968_, lean_object* v___y_969_, lean_object* v___y_970_, lean_object* v___y_971_, lean_object* v___y_972_){
_start:
{
lean_object* v_res_973_; 
v_res_973_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__0(v_upperBound_959_, v___x_960_, v_val_961_, v___x_962_, v_inst_963_, v_R_964_, v_a_965_, v_b_966_, v_c_967_, v___y_968_, v___y_969_, v___y_970_, v___y_971_);
lean_dec(v___y_971_);
lean_dec_ref(v___y_970_);
lean_dec(v___y_969_);
lean_dec_ref(v___y_968_);
lean_dec_ref(v_val_961_);
lean_dec_ref(v___x_960_);
lean_dec(v_upperBound_959_);
return v_res_973_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3(void){
_start:
{
lean_object* v___x_978_; lean_object* v___x_979_; uint8_t v___x_980_; lean_object* v___x_981_; lean_object* v___x_982_; 
v___x_978_ = lean_unsigned_to_nat(0u);
v___x_979_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__2));
v___x_980_ = 0;
v___x_981_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__1));
v___x_982_ = l_Lean_Compiler_LCNF_Pass_mkPerDeclaration(v___x_981_, v___x_980_, v___x_979_, v___x_978_);
return v___x_982_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instrument(void){
_start:
{
lean_object* v___x_983_; 
v___x_983_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instrument___closed__3);
return v___x_983_;
}
}
static lean_object* _init_l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0(void){
_start:
{
lean_object* v___x_984_; 
v___x_984_ = l_Lean_Compiler_LCNF_instInhabitedCode_default__1___redArg();
return v___x_984_;
}
}
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0(lean_object* v_msg_985_){
_start:
{
lean_object* v___x_986_; lean_object* v___x_987_; 
v___x_986_ = lean_obj_once(&l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0, &l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0_once, _init_l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0___closed__0);
v___x_987_ = lean_panic_fn_borrowed(v___x_986_, v_msg_985_);
return v___x_987_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg(lean_object* v_a_988_, lean_object* v_x_989_){
_start:
{
if (lean_obj_tag(v_x_989_) == 0)
{
lean_object* v___x_990_; 
v___x_990_ = lean_box(0);
return v___x_990_;
}
else
{
lean_object* v_key_991_; lean_object* v_value_992_; lean_object* v_tail_993_; uint8_t v___x_994_; 
v_key_991_ = lean_ctor_get(v_x_989_, 0);
v_value_992_ = lean_ctor_get(v_x_989_, 1);
v_tail_993_ = lean_ctor_get(v_x_989_, 2);
v___x_994_ = l_Lean_instBEqFVarId_beq(v_key_991_, v_a_988_);
if (v___x_994_ == 0)
{
v_x_989_ = v_tail_993_;
goto _start;
}
else
{
lean_object* v___x_996_; 
lean_inc(v_value_992_);
v___x_996_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_996_, 0, v_value_992_);
return v___x_996_;
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg___boxed(lean_object* v_a_997_, lean_object* v_x_998_){
_start:
{
lean_object* v_res_999_; 
v_res_999_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg(v_a_997_, v_x_998_);
lean_dec(v_x_998_);
lean_dec(v_a_997_);
return v_res_999_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg(lean_object* v_m_1000_, lean_object* v_a_1001_){
_start:
{
lean_object* v_buckets_1002_; lean_object* v___x_1003_; uint64_t v___x_1004_; uint64_t v___x_1005_; uint64_t v___x_1006_; uint64_t v_fold_1007_; uint64_t v___x_1008_; uint64_t v___x_1009_; uint64_t v___x_1010_; size_t v___x_1011_; size_t v___x_1012_; size_t v___x_1013_; size_t v___x_1014_; size_t v___x_1015_; lean_object* v___x_1016_; lean_object* v___x_1017_; 
v_buckets_1002_ = lean_ctor_get(v_m_1000_, 1);
v___x_1003_ = lean_array_get_size(v_buckets_1002_);
v___x_1004_ = l_Lean_instHashableFVarId_hash(v_a_1001_);
v___x_1005_ = 32ULL;
v___x_1006_ = lean_uint64_shift_right(v___x_1004_, v___x_1005_);
v_fold_1007_ = lean_uint64_xor(v___x_1004_, v___x_1006_);
v___x_1008_ = 16ULL;
v___x_1009_ = lean_uint64_shift_right(v_fold_1007_, v___x_1008_);
v___x_1010_ = lean_uint64_xor(v_fold_1007_, v___x_1009_);
v___x_1011_ = lean_uint64_to_usize(v___x_1010_);
v___x_1012_ = lean_usize_of_nat(v___x_1003_);
v___x_1013_ = ((size_t)1ULL);
v___x_1014_ = lean_usize_sub(v___x_1012_, v___x_1013_);
v___x_1015_ = lean_usize_land(v___x_1011_, v___x_1014_);
v___x_1016_ = lean_array_uget_borrowed(v_buckets_1002_, v___x_1015_);
v___x_1017_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg(v_a_1001_, v___x_1016_);
return v___x_1017_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg___boxed(lean_object* v_m_1018_, lean_object* v_a_1019_){
_start:
{
lean_object* v_res_1020_; 
v_res_1020_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg(v_m_1018_, v_a_1019_);
lean_dec(v_a_1019_);
lean_dec_ref(v_m_1018_);
return v_res_1020_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4___redArg(lean_object* v_a_1021_, lean_object* v_b_1022_, lean_object* v_x_1023_){
_start:
{
if (lean_obj_tag(v_x_1023_) == 0)
{
lean_dec(v_b_1022_);
lean_dec(v_a_1021_);
return v_x_1023_;
}
else
{
lean_object* v_key_1024_; lean_object* v_value_1025_; lean_object* v_tail_1026_; lean_object* v___x_1028_; uint8_t v_isShared_1029_; uint8_t v_isSharedCheck_1038_; 
v_key_1024_ = lean_ctor_get(v_x_1023_, 0);
v_value_1025_ = lean_ctor_get(v_x_1023_, 1);
v_tail_1026_ = lean_ctor_get(v_x_1023_, 2);
v_isSharedCheck_1038_ = !lean_is_exclusive(v_x_1023_);
if (v_isSharedCheck_1038_ == 0)
{
v___x_1028_ = v_x_1023_;
v_isShared_1029_ = v_isSharedCheck_1038_;
goto v_resetjp_1027_;
}
else
{
lean_inc(v_tail_1026_);
lean_inc(v_value_1025_);
lean_inc(v_key_1024_);
lean_dec(v_x_1023_);
v___x_1028_ = lean_box(0);
v_isShared_1029_ = v_isSharedCheck_1038_;
goto v_resetjp_1027_;
}
v_resetjp_1027_:
{
uint8_t v___x_1030_; 
v___x_1030_ = l_Lean_instBEqFVarId_beq(v_key_1024_, v_a_1021_);
if (v___x_1030_ == 0)
{
lean_object* v___x_1031_; lean_object* v___x_1033_; 
v___x_1031_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4___redArg(v_a_1021_, v_b_1022_, v_tail_1026_);
if (v_isShared_1029_ == 0)
{
lean_ctor_set(v___x_1028_, 2, v___x_1031_);
v___x_1033_ = v___x_1028_;
goto v_reusejp_1032_;
}
else
{
lean_object* v_reuseFailAlloc_1034_; 
v_reuseFailAlloc_1034_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_1034_, 0, v_key_1024_);
lean_ctor_set(v_reuseFailAlloc_1034_, 1, v_value_1025_);
lean_ctor_set(v_reuseFailAlloc_1034_, 2, v___x_1031_);
v___x_1033_ = v_reuseFailAlloc_1034_;
goto v_reusejp_1032_;
}
v_reusejp_1032_:
{
return v___x_1033_;
}
}
else
{
lean_object* v___x_1036_; 
lean_dec(v_value_1025_);
lean_dec(v_key_1024_);
if (v_isShared_1029_ == 0)
{
lean_ctor_set(v___x_1028_, 1, v_b_1022_);
lean_ctor_set(v___x_1028_, 0, v_a_1021_);
v___x_1036_ = v___x_1028_;
goto v_reusejp_1035_;
}
else
{
lean_object* v_reuseFailAlloc_1037_; 
v_reuseFailAlloc_1037_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_1037_, 0, v_a_1021_);
lean_ctor_set(v_reuseFailAlloc_1037_, 1, v_b_1022_);
lean_ctor_set(v_reuseFailAlloc_1037_, 2, v_tail_1026_);
v___x_1036_ = v_reuseFailAlloc_1037_;
goto v_reusejp_1035_;
}
v_reusejp_1035_:
{
return v___x_1036_;
}
}
}
}
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(lean_object* v_a_1039_, lean_object* v_x_1040_){
_start:
{
if (lean_obj_tag(v_x_1040_) == 0)
{
uint8_t v___x_1041_; 
v___x_1041_ = 0;
return v___x_1041_;
}
else
{
lean_object* v_key_1042_; lean_object* v_tail_1043_; uint8_t v___x_1044_; 
v_key_1042_ = lean_ctor_get(v_x_1040_, 0);
v_tail_1043_ = lean_ctor_get(v_x_1040_, 2);
v___x_1044_ = l_Lean_instBEqFVarId_beq(v_key_1042_, v_a_1039_);
if (v___x_1044_ == 0)
{
v_x_1040_ = v_tail_1043_;
goto _start;
}
else
{
return v___x_1044_;
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg___boxed(lean_object* v_a_1046_, lean_object* v_x_1047_){
_start:
{
uint8_t v_res_1048_; lean_object* v_r_1049_; 
v_res_1048_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_1046_, v_x_1047_);
lean_dec(v_x_1047_);
lean_dec(v_a_1046_);
v_r_1049_ = lean_box(v_res_1048_);
return v_r_1049_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7___redArg(lean_object* v_x_1050_, lean_object* v_x_1051_){
_start:
{
if (lean_obj_tag(v_x_1051_) == 0)
{
return v_x_1050_;
}
else
{
lean_object* v_key_1052_; lean_object* v_value_1053_; lean_object* v_tail_1054_; lean_object* v___x_1056_; uint8_t v_isShared_1057_; uint8_t v_isSharedCheck_1077_; 
v_key_1052_ = lean_ctor_get(v_x_1051_, 0);
v_value_1053_ = lean_ctor_get(v_x_1051_, 1);
v_tail_1054_ = lean_ctor_get(v_x_1051_, 2);
v_isSharedCheck_1077_ = !lean_is_exclusive(v_x_1051_);
if (v_isSharedCheck_1077_ == 0)
{
v___x_1056_ = v_x_1051_;
v_isShared_1057_ = v_isSharedCheck_1077_;
goto v_resetjp_1055_;
}
else
{
lean_inc(v_tail_1054_);
lean_inc(v_value_1053_);
lean_inc(v_key_1052_);
lean_dec(v_x_1051_);
v___x_1056_ = lean_box(0);
v_isShared_1057_ = v_isSharedCheck_1077_;
goto v_resetjp_1055_;
}
v_resetjp_1055_:
{
lean_object* v___x_1058_; uint64_t v___x_1059_; uint64_t v___x_1060_; uint64_t v___x_1061_; uint64_t v_fold_1062_; uint64_t v___x_1063_; uint64_t v___x_1064_; uint64_t v___x_1065_; size_t v___x_1066_; size_t v___x_1067_; size_t v___x_1068_; size_t v___x_1069_; size_t v___x_1070_; lean_object* v___x_1071_; lean_object* v___x_1073_; 
v___x_1058_ = lean_array_get_size(v_x_1050_);
v___x_1059_ = l_Lean_instHashableFVarId_hash(v_key_1052_);
v___x_1060_ = 32ULL;
v___x_1061_ = lean_uint64_shift_right(v___x_1059_, v___x_1060_);
v_fold_1062_ = lean_uint64_xor(v___x_1059_, v___x_1061_);
v___x_1063_ = 16ULL;
v___x_1064_ = lean_uint64_shift_right(v_fold_1062_, v___x_1063_);
v___x_1065_ = lean_uint64_xor(v_fold_1062_, v___x_1064_);
v___x_1066_ = lean_uint64_to_usize(v___x_1065_);
v___x_1067_ = lean_usize_of_nat(v___x_1058_);
v___x_1068_ = ((size_t)1ULL);
v___x_1069_ = lean_usize_sub(v___x_1067_, v___x_1068_);
v___x_1070_ = lean_usize_land(v___x_1066_, v___x_1069_);
v___x_1071_ = lean_array_uget_borrowed(v_x_1050_, v___x_1070_);
lean_inc(v___x_1071_);
if (v_isShared_1057_ == 0)
{
lean_ctor_set(v___x_1056_, 2, v___x_1071_);
v___x_1073_ = v___x_1056_;
goto v_reusejp_1072_;
}
else
{
lean_object* v_reuseFailAlloc_1076_; 
v_reuseFailAlloc_1076_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_1076_, 0, v_key_1052_);
lean_ctor_set(v_reuseFailAlloc_1076_, 1, v_value_1053_);
lean_ctor_set(v_reuseFailAlloc_1076_, 2, v___x_1071_);
v___x_1073_ = v_reuseFailAlloc_1076_;
goto v_reusejp_1072_;
}
v_reusejp_1072_:
{
lean_object* v___x_1074_; 
v___x_1074_ = lean_array_uset(v_x_1050_, v___x_1070_, v___x_1073_);
v_x_1050_ = v___x_1074_;
v_x_1051_ = v_tail_1054_;
goto _start;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4___redArg(lean_object* v_i_1078_, lean_object* v_source_1079_, lean_object* v_target_1080_){
_start:
{
lean_object* v___x_1081_; uint8_t v___x_1082_; 
v___x_1081_ = lean_array_get_size(v_source_1079_);
v___x_1082_ = lean_nat_dec_lt(v_i_1078_, v___x_1081_);
if (v___x_1082_ == 0)
{
lean_dec_ref(v_source_1079_);
lean_dec(v_i_1078_);
return v_target_1080_;
}
else
{
lean_object* v_es_1083_; lean_object* v___x_1084_; lean_object* v_source_1085_; lean_object* v_target_1086_; lean_object* v___x_1087_; lean_object* v___x_1088_; 
v_es_1083_ = lean_array_fget(v_source_1079_, v_i_1078_);
v___x_1084_ = lean_box(0);
v_source_1085_ = lean_array_fset(v_source_1079_, v_i_1078_, v___x_1084_);
v_target_1086_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7___redArg(v_target_1080_, v_es_1083_);
v___x_1087_ = lean_unsigned_to_nat(1u);
v___x_1088_ = lean_nat_add(v_i_1078_, v___x_1087_);
lean_dec(v_i_1078_);
v_i_1078_ = v___x_1088_;
v_source_1079_ = v_source_1085_;
v_target_1080_ = v_target_1086_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3___redArg(lean_object* v_data_1090_){
_start:
{
lean_object* v___x_1091_; lean_object* v___x_1092_; lean_object* v_nbuckets_1093_; lean_object* v___x_1094_; lean_object* v___x_1095_; lean_object* v___x_1096_; lean_object* v___x_1097_; lean_object* v___x_1098_; 
v___x_1091_ = lean_array_get_size(v_data_1090_);
v___x_1092_ = lean_unsigned_to_nat(2u);
v_nbuckets_1093_ = lean_nat_mul(v___x_1091_, v___x_1092_);
v___x_1094_ = lean_unsigned_to_nat(0u);
v___x_1095_ = lean_box(0);
v___x_1096_ = lean_mk_array(v_nbuckets_1093_, v___x_1095_);
v___x_1097_ = lean_array_propagate_mark(v_data_1090_, v___x_1096_);
v___x_1098_ = l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4___redArg(v___x_1094_, v_data_1090_, v___x_1097_);
return v___x_1098_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2___redArg(lean_object* v_m_1099_, lean_object* v_a_1100_, lean_object* v_b_1101_){
_start:
{
lean_object* v_size_1102_; lean_object* v_buckets_1103_; lean_object* v___x_1105_; uint8_t v_isShared_1106_; uint8_t v_isSharedCheck_1146_; 
v_size_1102_ = lean_ctor_get(v_m_1099_, 0);
v_buckets_1103_ = lean_ctor_get(v_m_1099_, 1);
v_isSharedCheck_1146_ = !lean_is_exclusive(v_m_1099_);
if (v_isSharedCheck_1146_ == 0)
{
v___x_1105_ = v_m_1099_;
v_isShared_1106_ = v_isSharedCheck_1146_;
goto v_resetjp_1104_;
}
else
{
lean_inc(v_buckets_1103_);
lean_inc(v_size_1102_);
lean_dec(v_m_1099_);
v___x_1105_ = lean_box(0);
v_isShared_1106_ = v_isSharedCheck_1146_;
goto v_resetjp_1104_;
}
v_resetjp_1104_:
{
lean_object* v___x_1107_; uint64_t v___x_1108_; uint64_t v___x_1109_; uint64_t v___x_1110_; uint64_t v_fold_1111_; uint64_t v___x_1112_; uint64_t v___x_1113_; uint64_t v___x_1114_; size_t v___x_1115_; size_t v___x_1116_; size_t v___x_1117_; size_t v___x_1118_; size_t v___x_1119_; lean_object* v_bkt_1120_; uint8_t v___x_1121_; 
v___x_1107_ = lean_array_get_size(v_buckets_1103_);
v___x_1108_ = l_Lean_instHashableFVarId_hash(v_a_1100_);
v___x_1109_ = 32ULL;
v___x_1110_ = lean_uint64_shift_right(v___x_1108_, v___x_1109_);
v_fold_1111_ = lean_uint64_xor(v___x_1108_, v___x_1110_);
v___x_1112_ = 16ULL;
v___x_1113_ = lean_uint64_shift_right(v_fold_1111_, v___x_1112_);
v___x_1114_ = lean_uint64_xor(v_fold_1111_, v___x_1113_);
v___x_1115_ = lean_uint64_to_usize(v___x_1114_);
v___x_1116_ = lean_usize_of_nat(v___x_1107_);
v___x_1117_ = ((size_t)1ULL);
v___x_1118_ = lean_usize_sub(v___x_1116_, v___x_1117_);
v___x_1119_ = lean_usize_land(v___x_1115_, v___x_1118_);
v_bkt_1120_ = lean_array_uget_borrowed(v_buckets_1103_, v___x_1119_);
v___x_1121_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_1100_, v_bkt_1120_);
if (v___x_1121_ == 0)
{
lean_object* v___x_1122_; lean_object* v_size_x27_1123_; lean_object* v___x_1124_; lean_object* v_buckets_x27_1125_; lean_object* v___x_1126_; lean_object* v___x_1127_; lean_object* v___x_1128_; lean_object* v___x_1129_; lean_object* v___x_1130_; uint8_t v___x_1131_; 
v___x_1122_ = lean_unsigned_to_nat(1u);
v_size_x27_1123_ = lean_nat_add(v_size_1102_, v___x_1122_);
lean_dec(v_size_1102_);
lean_inc(v_bkt_1120_);
v___x_1124_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v___x_1124_, 0, v_a_1100_);
lean_ctor_set(v___x_1124_, 1, v_b_1101_);
lean_ctor_set(v___x_1124_, 2, v_bkt_1120_);
v_buckets_x27_1125_ = lean_array_uset(v_buckets_1103_, v___x_1119_, v___x_1124_);
v___x_1126_ = lean_unsigned_to_nat(4u);
v___x_1127_ = lean_nat_mul(v_size_x27_1123_, v___x_1126_);
v___x_1128_ = lean_unsigned_to_nat(3u);
v___x_1129_ = lean_nat_div(v___x_1127_, v___x_1128_);
lean_dec(v___x_1127_);
v___x_1130_ = lean_array_get_size(v_buckets_x27_1125_);
v___x_1131_ = lean_nat_dec_le(v___x_1129_, v___x_1130_);
lean_dec(v___x_1129_);
if (v___x_1131_ == 0)
{
lean_object* v_val_1132_; lean_object* v___x_1134_; 
v_val_1132_ = l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3___redArg(v_buckets_x27_1125_);
if (v_isShared_1106_ == 0)
{
lean_ctor_set(v___x_1105_, 1, v_val_1132_);
lean_ctor_set(v___x_1105_, 0, v_size_x27_1123_);
v___x_1134_ = v___x_1105_;
goto v_reusejp_1133_;
}
else
{
lean_object* v_reuseFailAlloc_1135_; 
v_reuseFailAlloc_1135_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1135_, 0, v_size_x27_1123_);
lean_ctor_set(v_reuseFailAlloc_1135_, 1, v_val_1132_);
v___x_1134_ = v_reuseFailAlloc_1135_;
goto v_reusejp_1133_;
}
v_reusejp_1133_:
{
return v___x_1134_;
}
}
else
{
lean_object* v___x_1137_; 
if (v_isShared_1106_ == 0)
{
lean_ctor_set(v___x_1105_, 1, v_buckets_x27_1125_);
lean_ctor_set(v___x_1105_, 0, v_size_x27_1123_);
v___x_1137_ = v___x_1105_;
goto v_reusejp_1136_;
}
else
{
lean_object* v_reuseFailAlloc_1138_; 
v_reuseFailAlloc_1138_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1138_, 0, v_size_x27_1123_);
lean_ctor_set(v_reuseFailAlloc_1138_, 1, v_buckets_x27_1125_);
v___x_1137_ = v_reuseFailAlloc_1138_;
goto v_reusejp_1136_;
}
v_reusejp_1136_:
{
return v___x_1137_;
}
}
}
else
{
lean_object* v___x_1139_; lean_object* v_buckets_x27_1140_; lean_object* v___x_1141_; lean_object* v___x_1142_; lean_object* v___x_1144_; 
lean_inc(v_bkt_1120_);
v___x_1139_ = lean_box(0);
v_buckets_x27_1140_ = lean_array_uset(v_buckets_1103_, v___x_1119_, v___x_1139_);
v___x_1141_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4___redArg(v_a_1100_, v_b_1101_, v_bkt_1120_);
v___x_1142_ = lean_array_uset(v_buckets_x27_1140_, v___x_1119_, v___x_1141_);
if (v_isShared_1106_ == 0)
{
lean_ctor_set(v___x_1105_, 1, v___x_1142_);
v___x_1144_ = v___x_1105_;
goto v_reusejp_1143_;
}
else
{
lean_object* v_reuseFailAlloc_1145_; 
v_reuseFailAlloc_1145_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1145_, 0, v_size_1102_);
lean_ctor_set(v_reuseFailAlloc_1145_, 1, v___x_1142_);
v___x_1144_ = v_reuseFailAlloc_1145_;
goto v_reusejp_1143_;
}
v_reusejp_1143_:
{
return v___x_1144_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg(lean_object* v_t_1147_, lean_object* v_k_1148_){
_start:
{
if (lean_obj_tag(v_t_1147_) == 0)
{
lean_object* v_k_1149_; lean_object* v_v_1150_; lean_object* v_l_1151_; lean_object* v_r_1152_; uint8_t v___x_1153_; 
v_k_1149_ = lean_ctor_get(v_t_1147_, 1);
v_v_1150_ = lean_ctor_get(v_t_1147_, 2);
v_l_1151_ = lean_ctor_get(v_t_1147_, 3);
v_r_1152_ = lean_ctor_get(v_t_1147_, 4);
v___x_1153_ = l___private_Lean_Data_Name_0__Lean_Name_quickCmpImpl(v_k_1148_, v_k_1149_);
switch(v___x_1153_)
{
case 0:
{
v_t_1147_ = v_l_1151_;
goto _start;
}
case 1:
{
lean_object* v___x_1155_; 
lean_inc(v_v_1150_);
v___x_1155_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1155_, 0, v_v_1150_);
return v___x_1155_;
}
default: 
{
v_t_1147_ = v_r_1152_;
goto _start;
}
}
}
else
{
lean_object* v___x_1157_; 
v___x_1157_ = lean_box(0);
return v___x_1157_;
}
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg___boxed(lean_object* v_t_1158_, lean_object* v_k_1159_){
_start:
{
lean_object* v_res_1160_; 
v_res_1160_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg(v_t_1158_, v_k_1159_);
lean_dec(v_k_1159_);
lean_dec(v_t_1158_);
return v_res_1160_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3(void){
_start:
{
lean_object* v___x_1164_; lean_object* v___x_1165_; lean_object* v___x_1166_; lean_object* v___x_1167_; lean_object* v___x_1168_; lean_object* v___x_1169_; 
v___x_1164_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__2));
v___x_1165_ = lean_unsigned_to_nat(9u);
v___x_1166_ = lean_unsigned_to_nat(658u);
v___x_1167_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__1));
v___x_1168_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__0));
v___x_1169_ = l_mkPanicMessageWithDecl(v___x_1168_, v___x_1167_, v___x_1166_, v___x_1165_, v___x_1164_);
return v___x_1169_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(lean_object* v_code_1172_, lean_object* v_a_1173_, lean_object* v_a_1174_, lean_object* v_a_1175_, lean_object* v_a_1176_, lean_object* v_a_1177_){
_start:
{
lean_object* v_decl_1180_; lean_object* v_k_1181_; lean_object* v___y_1182_; lean_object* v___y_1183_; lean_object* v___y_1184_; lean_object* v___y_1185_; lean_object* v___y_1186_; 
switch(lean_obj_tag(v_code_1172_))
{
case 0:
{
lean_object* v_decl_1294_; lean_object* v_k_1295_; lean_object* v___y_1297_; lean_object* v___y_1298_; lean_object* v___y_1299_; lean_object* v___y_1300_; lean_object* v___y_1301_; lean_object* v___y_1302_; lean_object* v___y_1303_; lean_object* v___y_1304_; lean_object* v___y_1305_; lean_object* v___y_1311_; lean_object* v___y_1312_; lean_object* v___y_1313_; lean_object* v___y_1314_; lean_object* v___y_1315_; lean_object* v_fvarId_1355_; lean_object* v_value_1356_; lean_object* v___y_1358_; lean_object* v___y_1359_; lean_object* v___y_1360_; lean_object* v___y_1361_; lean_object* v___y_1362_; 
v_decl_1294_ = lean_ctor_get(v_code_1172_, 0);
v_k_1295_ = lean_ctor_get(v_code_1172_, 1);
v_fvarId_1355_ = lean_ctor_get(v_decl_1294_, 0);
v_value_1356_ = lean_ctor_get(v_decl_1294_, 3);
if (lean_obj_tag(v_value_1356_) == 0)
{
lean_object* v_value_1410_; 
v_value_1410_ = lean_ctor_get(v_value_1356_, 0);
if (lean_obj_tag(v_value_1410_) == 1)
{
lean_object* v_val_1411_; lean_object* v___x_1412_; lean_object* v_strs_1413_; lean_object* v_subst_1414_; lean_object* v___x_1416_; uint8_t v_isShared_1417_; uint8_t v_isSharedCheck_1423_; 
v_val_1411_ = lean_ctor_get(v_value_1410_, 0);
v___x_1412_ = lean_st_ref_take(v_a_1173_);
v_strs_1413_ = lean_ctor_get(v___x_1412_, 0);
v_subst_1414_ = lean_ctor_get(v___x_1412_, 1);
v_isSharedCheck_1423_ = !lean_is_exclusive(v___x_1412_);
if (v_isSharedCheck_1423_ == 0)
{
v___x_1416_ = v___x_1412_;
v_isShared_1417_ = v_isSharedCheck_1423_;
goto v_resetjp_1415_;
}
else
{
lean_inc(v_subst_1414_);
lean_inc(v_strs_1413_);
lean_dec(v___x_1412_);
v___x_1416_ = lean_box(0);
v_isShared_1417_ = v_isSharedCheck_1423_;
goto v_resetjp_1415_;
}
v_resetjp_1415_:
{
lean_object* v___x_1418_; lean_object* v___x_1420_; 
lean_inc_ref(v_val_1411_);
lean_inc(v_fvarId_1355_);
v___x_1418_ = l_Std_DTreeMap_Internal_Impl_insert___at___00Lean_instSingletonFVarIdFVarIdSet_spec__1___redArg(v_fvarId_1355_, v_val_1411_, v_strs_1413_);
if (v_isShared_1417_ == 0)
{
lean_ctor_set(v___x_1416_, 0, v___x_1418_);
v___x_1420_ = v___x_1416_;
goto v_reusejp_1419_;
}
else
{
lean_object* v_reuseFailAlloc_1422_; 
v_reuseFailAlloc_1422_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1422_, 0, v___x_1418_);
lean_ctor_set(v_reuseFailAlloc_1422_, 1, v_subst_1414_);
v___x_1420_ = v_reuseFailAlloc_1422_;
goto v_reusejp_1419_;
}
v_reusejp_1419_:
{
lean_object* v___x_1421_; 
v___x_1421_ = lean_st_ref_put(v_a_1173_, v___x_1420_);
v___y_1358_ = v_a_1173_;
v___y_1359_ = v_a_1174_;
v___y_1360_ = v_a_1175_;
v___y_1361_ = v_a_1176_;
v___y_1362_ = v_a_1177_;
goto v___jp_1357_;
}
}
}
else
{
v___y_1358_ = v_a_1173_;
v___y_1359_ = v_a_1174_;
v___y_1360_ = v_a_1175_;
v___y_1361_ = v_a_1176_;
v___y_1362_ = v_a_1177_;
goto v___jp_1357_;
}
}
else
{
v___y_1358_ = v_a_1173_;
v___y_1359_ = v_a_1174_;
v___y_1360_ = v_a_1175_;
v___y_1361_ = v_a_1176_;
v___y_1362_ = v_a_1177_;
goto v___jp_1357_;
}
v___jp_1296_:
{
lean_object* v___x_1306_; lean_object* v___x_1307_; lean_object* v___x_1308_; 
v___x_1306_ = l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2___redArg(v___y_1299_, v___y_1298_, v___y_1305_);
v___x_1307_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1307_, 0, v___y_1303_);
lean_ctor_set(v___x_1307_, 1, v___x_1306_);
v___x_1308_ = lean_st_ref_put(v___y_1300_, v___x_1307_);
v_code_1172_ = v_k_1295_;
v_a_1173_ = v___y_1300_;
v_a_1174_ = v___y_1304_;
v_a_1175_ = v___y_1301_;
v_a_1176_ = v___y_1297_;
v_a_1177_ = v___y_1302_;
goto _start;
}
v___jp_1310_:
{
lean_object* v___x_1316_; 
lean_inc_ref(v_k_1295_);
v___x_1316_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v_k_1295_, v___y_1311_, v___y_1312_, v___y_1313_, v___y_1314_, v___y_1315_);
if (lean_obj_tag(v___x_1316_) == 0)
{
lean_object* v_a_1317_; lean_object* v___x_1319_; uint8_t v_isShared_1320_; uint8_t v_isSharedCheck_1354_; 
v_a_1317_ = lean_ctor_get(v___x_1316_, 0);
v_isSharedCheck_1354_ = !lean_is_exclusive(v___x_1316_);
if (v_isSharedCheck_1354_ == 0)
{
v___x_1319_ = v___x_1316_;
v_isShared_1320_ = v_isSharedCheck_1354_;
goto v_resetjp_1318_;
}
else
{
lean_inc(v_a_1317_);
lean_dec(v___x_1316_);
v___x_1319_ = lean_box(0);
v_isShared_1320_ = v_isSharedCheck_1354_;
goto v_resetjp_1318_;
}
v_resetjp_1318_:
{
size_t v___x_1321_; size_t v___x_1322_; uint8_t v___x_1323_; 
v___x_1321_ = lean_ptr_addr(v_k_1295_);
v___x_1322_ = lean_ptr_addr(v_a_1317_);
v___x_1323_ = lean_usize_dec_eq(v___x_1321_, v___x_1322_);
if (v___x_1323_ == 0)
{
lean_object* v___x_1325_; uint8_t v_isShared_1326_; uint8_t v_isSharedCheck_1333_; 
lean_inc_ref(v_decl_1294_);
v_isSharedCheck_1333_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1333_ == 0)
{
lean_object* v_unused_1334_; lean_object* v_unused_1335_; 
v_unused_1334_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1334_);
v_unused_1335_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1335_);
v___x_1325_ = v_code_1172_;
v_isShared_1326_ = v_isSharedCheck_1333_;
goto v_resetjp_1324_;
}
else
{
lean_dec(v_code_1172_);
v___x_1325_ = lean_box(0);
v_isShared_1326_ = v_isSharedCheck_1333_;
goto v_resetjp_1324_;
}
v_resetjp_1324_:
{
lean_object* v___x_1328_; 
if (v_isShared_1326_ == 0)
{
lean_ctor_set(v___x_1325_, 1, v_a_1317_);
v___x_1328_ = v___x_1325_;
goto v_reusejp_1327_;
}
else
{
lean_object* v_reuseFailAlloc_1332_; 
v_reuseFailAlloc_1332_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1332_, 0, v_decl_1294_);
lean_ctor_set(v_reuseFailAlloc_1332_, 1, v_a_1317_);
v___x_1328_ = v_reuseFailAlloc_1332_;
goto v_reusejp_1327_;
}
v_reusejp_1327_:
{
lean_object* v___x_1330_; 
if (v_isShared_1320_ == 0)
{
lean_ctor_set(v___x_1319_, 0, v___x_1328_);
v___x_1330_ = v___x_1319_;
goto v_reusejp_1329_;
}
else
{
lean_object* v_reuseFailAlloc_1331_; 
v_reuseFailAlloc_1331_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1331_, 0, v___x_1328_);
v___x_1330_ = v_reuseFailAlloc_1331_;
goto v_reusejp_1329_;
}
v_reusejp_1329_:
{
return v___x_1330_;
}
}
}
}
else
{
size_t v___x_1336_; size_t v___x_1337_; uint8_t v___x_1338_; 
v___x_1336_ = lean_ptr_addr(v_decl_1294_);
v___x_1337_ = lean_ptr_addr(v_decl_1294_);
v___x_1338_ = lean_usize_dec_eq(v___x_1336_, v___x_1337_);
if (v___x_1338_ == 0)
{
lean_object* v___x_1340_; uint8_t v_isShared_1341_; uint8_t v_isSharedCheck_1348_; 
lean_inc_ref(v_decl_1294_);
v_isSharedCheck_1348_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1348_ == 0)
{
lean_object* v_unused_1349_; lean_object* v_unused_1350_; 
v_unused_1349_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1349_);
v_unused_1350_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1350_);
v___x_1340_ = v_code_1172_;
v_isShared_1341_ = v_isSharedCheck_1348_;
goto v_resetjp_1339_;
}
else
{
lean_dec(v_code_1172_);
v___x_1340_ = lean_box(0);
v_isShared_1341_ = v_isSharedCheck_1348_;
goto v_resetjp_1339_;
}
v_resetjp_1339_:
{
lean_object* v___x_1343_; 
if (v_isShared_1341_ == 0)
{
lean_ctor_set(v___x_1340_, 1, v_a_1317_);
v___x_1343_ = v___x_1340_;
goto v_reusejp_1342_;
}
else
{
lean_object* v_reuseFailAlloc_1347_; 
v_reuseFailAlloc_1347_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1347_, 0, v_decl_1294_);
lean_ctor_set(v_reuseFailAlloc_1347_, 1, v_a_1317_);
v___x_1343_ = v_reuseFailAlloc_1347_;
goto v_reusejp_1342_;
}
v_reusejp_1342_:
{
lean_object* v___x_1345_; 
if (v_isShared_1320_ == 0)
{
lean_ctor_set(v___x_1319_, 0, v___x_1343_);
v___x_1345_ = v___x_1319_;
goto v_reusejp_1344_;
}
else
{
lean_object* v_reuseFailAlloc_1346_; 
v_reuseFailAlloc_1346_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1346_, 0, v___x_1343_);
v___x_1345_ = v_reuseFailAlloc_1346_;
goto v_reusejp_1344_;
}
v_reusejp_1344_:
{
return v___x_1345_;
}
}
}
}
else
{
lean_object* v___x_1352_; 
lean_dec(v_a_1317_);
if (v_isShared_1320_ == 0)
{
lean_ctor_set(v___x_1319_, 0, v_code_1172_);
v___x_1352_ = v___x_1319_;
goto v_reusejp_1351_;
}
else
{
lean_object* v_reuseFailAlloc_1353_; 
v_reuseFailAlloc_1353_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1353_, 0, v_code_1172_);
v___x_1352_ = v_reuseFailAlloc_1353_;
goto v_reusejp_1351_;
}
v_reusejp_1351_:
{
return v___x_1352_;
}
}
}
}
}
else
{
lean_dec_ref_known(v_code_1172_, 2);
return v___x_1316_;
}
}
v___jp_1357_:
{
if (lean_obj_tag(v_value_1356_) == 3)
{
lean_object* v_declName_1363_; 
v_declName_1363_ = lean_ctor_get(v_value_1356_, 0);
if (lean_obj_tag(v_declName_1363_) == 1)
{
lean_object* v_pre_1364_; 
v_pre_1364_ = lean_ctor_get(v_declName_1363_, 0);
if (lean_obj_tag(v_pre_1364_) == 0)
{
lean_object* v_args_1365_; lean_object* v_str_1366_; lean_object* v___x_1367_; uint8_t v___x_1368_; 
v_args_1365_ = lean_ctor_get(v_value_1356_, 2);
v_str_1366_ = lean_ctor_get(v_declName_1363_, 1);
v___x_1367_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__4));
v___x_1368_ = lean_string_dec_eq(v_str_1366_, v___x_1367_);
if (v___x_1368_ == 0)
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
else
{
lean_object* v___x_1369_; lean_object* v___x_1370_; uint8_t v___x_1371_; 
v___x_1369_ = lean_array_get_size(v_args_1365_);
v___x_1370_ = lean_unsigned_to_nat(3u);
v___x_1371_ = lean_nat_dec_eq(v___x_1369_, v___x_1370_);
if (v___x_1371_ == 0)
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
else
{
lean_object* v___x_1372_; lean_object* v___x_1373_; 
v___x_1372_ = lean_unsigned_to_nat(1u);
v___x_1373_ = lean_array_fget_borrowed(v_args_1365_, v___x_1372_);
if (lean_obj_tag(v___x_1373_) == 1)
{
lean_object* v_fvarId_1374_; lean_object* v___x_1375_; lean_object* v___x_1376_; 
v_fvarId_1374_ = lean_ctor_get(v___x_1373_, 0);
v___x_1375_ = lean_unsigned_to_nat(2u);
v___x_1376_ = lean_array_fget(v_args_1365_, v___x_1375_);
if (lean_obj_tag(v___x_1376_) == 1)
{
lean_object* v_fvarId_1377_; lean_object* v___x_1379_; uint8_t v_isShared_1380_; uint8_t v_isSharedCheck_1409_; 
v_fvarId_1377_ = lean_ctor_get(v___x_1376_, 0);
v_isSharedCheck_1409_ = !lean_is_exclusive(v___x_1376_);
if (v_isSharedCheck_1409_ == 0)
{
v___x_1379_ = v___x_1376_;
v_isShared_1380_ = v_isSharedCheck_1409_;
goto v_resetjp_1378_;
}
else
{
lean_inc(v_fvarId_1377_);
lean_dec(v___x_1376_);
v___x_1379_ = lean_box(0);
v_isShared_1380_ = v_isSharedCheck_1409_;
goto v_resetjp_1378_;
}
v_resetjp_1378_:
{
lean_object* v___x_1381_; lean_object* v_strs_1382_; lean_object* v___x_1383_; 
v___x_1381_ = lean_st_ref_get(v___y_1358_);
v_strs_1382_ = lean_ctor_get(v___x_1381_, 0);
lean_inc(v_strs_1382_);
lean_dec(v___x_1381_);
v___x_1383_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg(v_strs_1382_, v_fvarId_1374_);
lean_dec(v_strs_1382_);
if (lean_obj_tag(v___x_1383_) == 1)
{
lean_object* v_val_1384_; lean_object* v___x_1385_; lean_object* v___x_1386_; uint8_t v___x_1387_; 
v_val_1384_ = lean_ctor_get(v___x_1383_, 0);
lean_inc(v_val_1384_);
lean_dec_ref_known(v___x_1383_, 1);
v___x_1385_ = lean_string_utf8_byte_size(v_val_1384_);
v___x_1386_ = lean_unsigned_to_nat(5u);
v___x_1387_ = lean_nat_dec_le(v___x_1386_, v___x_1385_);
if (v___x_1387_ == 0)
{
lean_dec(v_val_1384_);
lean_del_object(v___x_1379_);
lean_dec(v_fvarId_1377_);
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
else
{
lean_object* v___x_1388_; lean_object* v___x_1389_; uint8_t v___x_1390_; 
v___x_1388_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__5));
v___x_1389_ = lean_unsigned_to_nat(0u);
v___x_1390_ = lean_string_memcmp(v_val_1384_, v___x_1388_, v___x_1389_, v___x_1389_, v___x_1386_);
lean_dec(v_val_1384_);
if (v___x_1390_ == 0)
{
lean_del_object(v___x_1379_);
lean_dec(v_fvarId_1377_);
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
else
{
uint8_t v___x_1391_; lean_object* v___x_1392_; 
lean_inc(v_fvarId_1355_);
lean_inc_ref(v_k_1295_);
lean_inc_ref(v_decl_1294_);
lean_dec_ref_known(v_code_1172_, 2);
v___x_1391_ = 0;
v___x_1392_ = l_Lean_Compiler_LCNF_eraseLetDecl___redArg(v___x_1391_, v_decl_1294_, v___y_1360_);
lean_dec_ref(v_decl_1294_);
if (lean_obj_tag(v___x_1392_) == 0)
{
lean_object* v___x_1393_; lean_object* v_strs_1394_; lean_object* v_subst_1395_; lean_object* v___x_1396_; 
lean_dec_ref_known(v___x_1392_, 1);
v___x_1393_ = lean_st_ref_take(v___y_1358_);
v_strs_1394_ = lean_ctor_get(v___x_1393_, 0);
lean_inc(v_strs_1394_);
v_subst_1395_ = lean_ctor_get(v___x_1393_, 1);
lean_inc_ref(v_subst_1395_);
lean_dec(v___x_1393_);
v___x_1396_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg(v_subst_1395_, v_fvarId_1377_);
if (lean_obj_tag(v___x_1396_) == 0)
{
lean_object* v___x_1398_; 
if (v_isShared_1380_ == 0)
{
v___x_1398_ = v___x_1379_;
goto v_reusejp_1397_;
}
else
{
lean_object* v_reuseFailAlloc_1399_; 
v_reuseFailAlloc_1399_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1399_, 0, v_fvarId_1377_);
v___x_1398_ = v_reuseFailAlloc_1399_;
goto v_reusejp_1397_;
}
v_reusejp_1397_:
{
v___y_1297_ = v___y_1361_;
v___y_1298_ = v_fvarId_1355_;
v___y_1299_ = v_subst_1395_;
v___y_1300_ = v___y_1358_;
v___y_1301_ = v___y_1360_;
v___y_1302_ = v___y_1362_;
v___y_1303_ = v_strs_1394_;
v___y_1304_ = v___y_1359_;
v___y_1305_ = v___x_1398_;
goto v___jp_1296_;
}
}
else
{
lean_object* v_val_1400_; 
lean_del_object(v___x_1379_);
lean_dec(v_fvarId_1377_);
v_val_1400_ = lean_ctor_get(v___x_1396_, 0);
lean_inc(v_val_1400_);
lean_dec_ref_known(v___x_1396_, 1);
v___y_1297_ = v___y_1361_;
v___y_1298_ = v_fvarId_1355_;
v___y_1299_ = v_subst_1395_;
v___y_1300_ = v___y_1358_;
v___y_1301_ = v___y_1360_;
v___y_1302_ = v___y_1362_;
v___y_1303_ = v_strs_1394_;
v___y_1304_ = v___y_1359_;
v___y_1305_ = v_val_1400_;
goto v___jp_1296_;
}
}
else
{
lean_object* v_a_1401_; lean_object* v___x_1403_; uint8_t v_isShared_1404_; uint8_t v_isSharedCheck_1408_; 
lean_del_object(v___x_1379_);
lean_dec(v_fvarId_1377_);
lean_dec(v_fvarId_1355_);
lean_dec_ref(v_k_1295_);
v_a_1401_ = lean_ctor_get(v___x_1392_, 0);
v_isSharedCheck_1408_ = !lean_is_exclusive(v___x_1392_);
if (v_isSharedCheck_1408_ == 0)
{
v___x_1403_ = v___x_1392_;
v_isShared_1404_ = v_isSharedCheck_1408_;
goto v_resetjp_1402_;
}
else
{
lean_inc(v_a_1401_);
lean_dec(v___x_1392_);
v___x_1403_ = lean_box(0);
v_isShared_1404_ = v_isSharedCheck_1408_;
goto v_resetjp_1402_;
}
v_resetjp_1402_:
{
lean_object* v___x_1406_; 
if (v_isShared_1404_ == 0)
{
v___x_1406_ = v___x_1403_;
goto v_reusejp_1405_;
}
else
{
lean_object* v_reuseFailAlloc_1407_; 
v_reuseFailAlloc_1407_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1407_, 0, v_a_1401_);
v___x_1406_ = v_reuseFailAlloc_1407_;
goto v_reusejp_1405_;
}
v_reusejp_1405_:
{
return v___x_1406_;
}
}
}
}
}
}
else
{
lean_dec(v___x_1383_);
lean_del_object(v___x_1379_);
lean_dec(v_fvarId_1377_);
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
}
else
{
lean_dec(v___x_1376_);
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
else
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
}
}
else
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
else
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
else
{
v___y_1311_ = v___y_1358_;
v___y_1312_ = v___y_1359_;
v___y_1313_ = v___y_1360_;
v___y_1314_ = v___y_1361_;
v___y_1315_ = v___y_1362_;
goto v___jp_1310_;
}
}
}
case 1:
{
lean_object* v_decl_1424_; lean_object* v_k_1425_; 
v_decl_1424_ = lean_ctor_get(v_code_1172_, 0);
v_k_1425_ = lean_ctor_get(v_code_1172_, 1);
lean_inc_ref(v_k_1425_);
lean_inc_ref(v_decl_1424_);
v_decl_1180_ = v_decl_1424_;
v_k_1181_ = v_k_1425_;
v___y_1182_ = v_a_1173_;
v___y_1183_ = v_a_1174_;
v___y_1184_ = v_a_1175_;
v___y_1185_ = v_a_1176_;
v___y_1186_ = v_a_1177_;
goto v___jp_1179_;
}
case 2:
{
lean_object* v_decl_1426_; lean_object* v_k_1427_; 
v_decl_1426_ = lean_ctor_get(v_code_1172_, 0);
v_k_1427_ = lean_ctor_get(v_code_1172_, 1);
lean_inc_ref(v_k_1427_);
lean_inc_ref(v_decl_1426_);
v_decl_1180_ = v_decl_1426_;
v_k_1181_ = v_k_1427_;
v___y_1182_ = v_a_1173_;
v___y_1183_ = v_a_1174_;
v___y_1184_ = v_a_1175_;
v___y_1185_ = v_a_1176_;
v___y_1186_ = v_a_1177_;
goto v___jp_1179_;
}
case 4:
{
lean_object* v_cases_1428_; lean_object* v_typeName_1429_; lean_object* v_resultType_1430_; lean_object* v_discr_1431_; lean_object* v_alts_1432_; lean_object* v___x_1434_; uint8_t v_isShared_1435_; uint8_t v_isSharedCheck_1472_; 
v_cases_1428_ = lean_ctor_get(v_code_1172_, 0);
lean_inc_ref(v_cases_1428_);
v_typeName_1429_ = lean_ctor_get(v_cases_1428_, 0);
v_resultType_1430_ = lean_ctor_get(v_cases_1428_, 1);
v_discr_1431_ = lean_ctor_get(v_cases_1428_, 2);
v_alts_1432_ = lean_ctor_get(v_cases_1428_, 3);
v_isSharedCheck_1472_ = !lean_is_exclusive(v_cases_1428_);
if (v_isSharedCheck_1472_ == 0)
{
v___x_1434_ = v_cases_1428_;
v_isShared_1435_ = v_isSharedCheck_1472_;
goto v_resetjp_1433_;
}
else
{
lean_inc(v_alts_1432_);
lean_inc(v_discr_1431_);
lean_inc(v_resultType_1430_);
lean_inc(v_typeName_1429_);
lean_dec(v_cases_1428_);
v___x_1434_ = lean_box(0);
v_isShared_1435_ = v_isSharedCheck_1472_;
goto v_resetjp_1433_;
}
v_resetjp_1433_:
{
size_t v_sz_1436_; size_t v___x_1437_; lean_object* v___x_1438_; 
v_sz_1436_ = lean_array_size(v_alts_1432_);
v___x_1437_ = ((size_t)0ULL);
lean_inc_ref(v_alts_1432_);
v___x_1438_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4(v_sz_1436_, v___x_1437_, v_alts_1432_, v_a_1173_, v_a_1174_, v_a_1175_, v_a_1176_, v_a_1177_);
if (lean_obj_tag(v___x_1438_) == 0)
{
lean_object* v_a_1439_; lean_object* v___x_1441_; uint8_t v_isShared_1442_; uint8_t v_isSharedCheck_1463_; 
v_a_1439_ = lean_ctor_get(v___x_1438_, 0);
v_isSharedCheck_1463_ = !lean_is_exclusive(v___x_1438_);
if (v_isSharedCheck_1463_ == 0)
{
v___x_1441_ = v___x_1438_;
v_isShared_1442_ = v_isSharedCheck_1463_;
goto v_resetjp_1440_;
}
else
{
lean_inc(v_a_1439_);
lean_dec(v___x_1438_);
v___x_1441_ = lean_box(0);
v_isShared_1442_ = v_isSharedCheck_1463_;
goto v_resetjp_1440_;
}
v_resetjp_1440_:
{
size_t v___x_1443_; size_t v___x_1444_; uint8_t v___x_1445_; 
v___x_1443_ = lean_ptr_addr(v_alts_1432_);
lean_dec_ref(v_alts_1432_);
v___x_1444_ = lean_ptr_addr(v_a_1439_);
v___x_1445_ = lean_usize_dec_eq(v___x_1443_, v___x_1444_);
if (v___x_1445_ == 0)
{
lean_object* v___x_1447_; uint8_t v_isShared_1448_; uint8_t v_isSharedCheck_1458_; 
v_isSharedCheck_1458_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1458_ == 0)
{
lean_object* v_unused_1459_; 
v_unused_1459_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1459_);
v___x_1447_ = v_code_1172_;
v_isShared_1448_ = v_isSharedCheck_1458_;
goto v_resetjp_1446_;
}
else
{
lean_dec(v_code_1172_);
v___x_1447_ = lean_box(0);
v_isShared_1448_ = v_isSharedCheck_1458_;
goto v_resetjp_1446_;
}
v_resetjp_1446_:
{
lean_object* v___x_1450_; 
if (v_isShared_1435_ == 0)
{
lean_ctor_set(v___x_1434_, 3, v_a_1439_);
v___x_1450_ = v___x_1434_;
goto v_reusejp_1449_;
}
else
{
lean_object* v_reuseFailAlloc_1457_; 
v_reuseFailAlloc_1457_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v_reuseFailAlloc_1457_, 0, v_typeName_1429_);
lean_ctor_set(v_reuseFailAlloc_1457_, 1, v_resultType_1430_);
lean_ctor_set(v_reuseFailAlloc_1457_, 2, v_discr_1431_);
lean_ctor_set(v_reuseFailAlloc_1457_, 3, v_a_1439_);
v___x_1450_ = v_reuseFailAlloc_1457_;
goto v_reusejp_1449_;
}
v_reusejp_1449_:
{
lean_object* v___x_1452_; 
if (v_isShared_1448_ == 0)
{
lean_ctor_set(v___x_1447_, 0, v___x_1450_);
v___x_1452_ = v___x_1447_;
goto v_reusejp_1451_;
}
else
{
lean_object* v_reuseFailAlloc_1456_; 
v_reuseFailAlloc_1456_ = lean_alloc_ctor(4, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1456_, 0, v___x_1450_);
v___x_1452_ = v_reuseFailAlloc_1456_;
goto v_reusejp_1451_;
}
v_reusejp_1451_:
{
lean_object* v___x_1454_; 
if (v_isShared_1442_ == 0)
{
lean_ctor_set(v___x_1441_, 0, v___x_1452_);
v___x_1454_ = v___x_1441_;
goto v_reusejp_1453_;
}
else
{
lean_object* v_reuseFailAlloc_1455_; 
v_reuseFailAlloc_1455_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1455_, 0, v___x_1452_);
v___x_1454_ = v_reuseFailAlloc_1455_;
goto v_reusejp_1453_;
}
v_reusejp_1453_:
{
return v___x_1454_;
}
}
}
}
}
else
{
lean_object* v___x_1461_; 
lean_dec(v_a_1439_);
lean_del_object(v___x_1434_);
lean_dec(v_discr_1431_);
lean_dec_ref(v_resultType_1430_);
lean_dec(v_typeName_1429_);
if (v_isShared_1442_ == 0)
{
lean_ctor_set(v___x_1441_, 0, v_code_1172_);
v___x_1461_ = v___x_1441_;
goto v_reusejp_1460_;
}
else
{
lean_object* v_reuseFailAlloc_1462_; 
v_reuseFailAlloc_1462_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1462_, 0, v_code_1172_);
v___x_1461_ = v_reuseFailAlloc_1462_;
goto v_reusejp_1460_;
}
v_reusejp_1460_:
{
return v___x_1461_;
}
}
}
}
else
{
lean_object* v_a_1464_; lean_object* v___x_1466_; uint8_t v_isShared_1467_; uint8_t v_isSharedCheck_1471_; 
lean_del_object(v___x_1434_);
lean_dec_ref(v_alts_1432_);
lean_dec(v_discr_1431_);
lean_dec_ref(v_resultType_1430_);
lean_dec(v_typeName_1429_);
lean_dec_ref_known(v_code_1172_, 1);
v_a_1464_ = lean_ctor_get(v___x_1438_, 0);
v_isSharedCheck_1471_ = !lean_is_exclusive(v___x_1438_);
if (v_isSharedCheck_1471_ == 0)
{
v___x_1466_ = v___x_1438_;
v_isShared_1467_ = v_isSharedCheck_1471_;
goto v_resetjp_1465_;
}
else
{
lean_inc(v_a_1464_);
lean_dec(v___x_1438_);
v___x_1466_ = lean_box(0);
v_isShared_1467_ = v_isSharedCheck_1471_;
goto v_resetjp_1465_;
}
v_resetjp_1465_:
{
lean_object* v___x_1469_; 
if (v_isShared_1467_ == 0)
{
v___x_1469_ = v___x_1466_;
goto v_reusejp_1468_;
}
else
{
lean_object* v_reuseFailAlloc_1470_; 
v_reuseFailAlloc_1470_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1470_, 0, v_a_1464_);
v___x_1469_ = v_reuseFailAlloc_1470_;
goto v_reusejp_1468_;
}
v_reusejp_1468_:
{
return v___x_1469_;
}
}
}
}
}
default: 
{
lean_object* v___x_1473_; 
v___x_1473_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1473_, 0, v_code_1172_);
return v___x_1473_;
}
}
v___jp_1179_:
{
lean_object* v_params_1187_; lean_object* v_type_1188_; lean_object* v_value_1189_; uint8_t v___x_1190_; lean_object* v___x_1191_; 
v_params_1187_ = lean_ctor_get(v_decl_1180_, 2);
lean_inc_ref(v_params_1187_);
v_type_1188_ = lean_ctor_get(v_decl_1180_, 3);
lean_inc_ref(v_type_1188_);
v_value_1189_ = lean_ctor_get(v_decl_1180_, 4);
v___x_1190_ = 0;
lean_inc_ref(v_value_1189_);
v___x_1191_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v_value_1189_, v___y_1182_, v___y_1183_, v___y_1184_, v___y_1185_, v___y_1186_);
if (lean_obj_tag(v___x_1191_) == 0)
{
lean_object* v_a_1192_; lean_object* v___x_1193_; 
v_a_1192_ = lean_ctor_get(v___x_1191_, 0);
lean_inc(v_a_1192_);
lean_dec_ref_known(v___x_1191_, 1);
v___x_1193_ = l___private_Lean_Compiler_LCNF_CompilerM_0__Lean_Compiler_LCNF_updateFunDeclImp___redArg(v___x_1190_, v_decl_1180_, v_type_1188_, v_params_1187_, v_a_1192_, v___y_1184_);
if (lean_obj_tag(v___x_1193_) == 0)
{
lean_object* v_a_1194_; lean_object* v___x_1195_; 
v_a_1194_ = lean_ctor_get(v___x_1193_, 0);
lean_inc(v_a_1194_);
lean_dec_ref_known(v___x_1193_, 1);
v___x_1195_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v_k_1181_, v___y_1182_, v___y_1183_, v___y_1184_, v___y_1185_, v___y_1186_);
if (lean_obj_tag(v___x_1195_) == 0)
{
switch(lean_obj_tag(v_code_1172_))
{
case 1:
{
lean_object* v_a_1196_; lean_object* v___x_1198_; uint8_t v_isShared_1199_; uint8_t v_isSharedCheck_1235_; 
v_a_1196_ = lean_ctor_get(v___x_1195_, 0);
v_isSharedCheck_1235_ = !lean_is_exclusive(v___x_1195_);
if (v_isSharedCheck_1235_ == 0)
{
v___x_1198_ = v___x_1195_;
v_isShared_1199_ = v_isSharedCheck_1235_;
goto v_resetjp_1197_;
}
else
{
lean_inc(v_a_1196_);
lean_dec(v___x_1195_);
v___x_1198_ = lean_box(0);
v_isShared_1199_ = v_isSharedCheck_1235_;
goto v_resetjp_1197_;
}
v_resetjp_1197_:
{
lean_object* v_decl_1200_; lean_object* v_k_1201_; size_t v___x_1202_; size_t v___x_1203_; uint8_t v___x_1204_; 
v_decl_1200_ = lean_ctor_get(v_code_1172_, 0);
v_k_1201_ = lean_ctor_get(v_code_1172_, 1);
v___x_1202_ = lean_ptr_addr(v_k_1201_);
v___x_1203_ = lean_ptr_addr(v_a_1196_);
v___x_1204_ = lean_usize_dec_eq(v___x_1202_, v___x_1203_);
if (v___x_1204_ == 0)
{
lean_object* v___x_1206_; uint8_t v_isShared_1207_; uint8_t v_isSharedCheck_1214_; 
v_isSharedCheck_1214_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1214_ == 0)
{
lean_object* v_unused_1215_; lean_object* v_unused_1216_; 
v_unused_1215_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1215_);
v_unused_1216_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1216_);
v___x_1206_ = v_code_1172_;
v_isShared_1207_ = v_isSharedCheck_1214_;
goto v_resetjp_1205_;
}
else
{
lean_dec(v_code_1172_);
v___x_1206_ = lean_box(0);
v_isShared_1207_ = v_isSharedCheck_1214_;
goto v_resetjp_1205_;
}
v_resetjp_1205_:
{
lean_object* v___x_1209_; 
if (v_isShared_1207_ == 0)
{
lean_ctor_set(v___x_1206_, 1, v_a_1196_);
lean_ctor_set(v___x_1206_, 0, v_a_1194_);
v___x_1209_ = v___x_1206_;
goto v_reusejp_1208_;
}
else
{
lean_object* v_reuseFailAlloc_1213_; 
v_reuseFailAlloc_1213_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1213_, 0, v_a_1194_);
lean_ctor_set(v_reuseFailAlloc_1213_, 1, v_a_1196_);
v___x_1209_ = v_reuseFailAlloc_1213_;
goto v_reusejp_1208_;
}
v_reusejp_1208_:
{
lean_object* v___x_1211_; 
if (v_isShared_1199_ == 0)
{
lean_ctor_set(v___x_1198_, 0, v___x_1209_);
v___x_1211_ = v___x_1198_;
goto v_reusejp_1210_;
}
else
{
lean_object* v_reuseFailAlloc_1212_; 
v_reuseFailAlloc_1212_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1212_, 0, v___x_1209_);
v___x_1211_ = v_reuseFailAlloc_1212_;
goto v_reusejp_1210_;
}
v_reusejp_1210_:
{
return v___x_1211_;
}
}
}
}
else
{
size_t v___x_1217_; size_t v___x_1218_; uint8_t v___x_1219_; 
v___x_1217_ = lean_ptr_addr(v_decl_1200_);
v___x_1218_ = lean_ptr_addr(v_a_1194_);
v___x_1219_ = lean_usize_dec_eq(v___x_1217_, v___x_1218_);
if (v___x_1219_ == 0)
{
lean_object* v___x_1221_; uint8_t v_isShared_1222_; uint8_t v_isSharedCheck_1229_; 
v_isSharedCheck_1229_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1229_ == 0)
{
lean_object* v_unused_1230_; lean_object* v_unused_1231_; 
v_unused_1230_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1230_);
v_unused_1231_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1231_);
v___x_1221_ = v_code_1172_;
v_isShared_1222_ = v_isSharedCheck_1229_;
goto v_resetjp_1220_;
}
else
{
lean_dec(v_code_1172_);
v___x_1221_ = lean_box(0);
v_isShared_1222_ = v_isSharedCheck_1229_;
goto v_resetjp_1220_;
}
v_resetjp_1220_:
{
lean_object* v___x_1224_; 
if (v_isShared_1222_ == 0)
{
lean_ctor_set(v___x_1221_, 1, v_a_1196_);
lean_ctor_set(v___x_1221_, 0, v_a_1194_);
v___x_1224_ = v___x_1221_;
goto v_reusejp_1223_;
}
else
{
lean_object* v_reuseFailAlloc_1228_; 
v_reuseFailAlloc_1228_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1228_, 0, v_a_1194_);
lean_ctor_set(v_reuseFailAlloc_1228_, 1, v_a_1196_);
v___x_1224_ = v_reuseFailAlloc_1228_;
goto v_reusejp_1223_;
}
v_reusejp_1223_:
{
lean_object* v___x_1226_; 
if (v_isShared_1199_ == 0)
{
lean_ctor_set(v___x_1198_, 0, v___x_1224_);
v___x_1226_ = v___x_1198_;
goto v_reusejp_1225_;
}
else
{
lean_object* v_reuseFailAlloc_1227_; 
v_reuseFailAlloc_1227_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1227_, 0, v___x_1224_);
v___x_1226_ = v_reuseFailAlloc_1227_;
goto v_reusejp_1225_;
}
v_reusejp_1225_:
{
return v___x_1226_;
}
}
}
}
else
{
lean_object* v___x_1233_; 
lean_dec(v_a_1196_);
lean_dec(v_a_1194_);
if (v_isShared_1199_ == 0)
{
lean_ctor_set(v___x_1198_, 0, v_code_1172_);
v___x_1233_ = v___x_1198_;
goto v_reusejp_1232_;
}
else
{
lean_object* v_reuseFailAlloc_1234_; 
v_reuseFailAlloc_1234_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1234_, 0, v_code_1172_);
v___x_1233_ = v_reuseFailAlloc_1234_;
goto v_reusejp_1232_;
}
v_reusejp_1232_:
{
return v___x_1233_;
}
}
}
}
}
case 2:
{
lean_object* v_a_1236_; lean_object* v___x_1238_; uint8_t v_isShared_1239_; uint8_t v_isSharedCheck_1275_; 
v_a_1236_ = lean_ctor_get(v___x_1195_, 0);
v_isSharedCheck_1275_ = !lean_is_exclusive(v___x_1195_);
if (v_isSharedCheck_1275_ == 0)
{
v___x_1238_ = v___x_1195_;
v_isShared_1239_ = v_isSharedCheck_1275_;
goto v_resetjp_1237_;
}
else
{
lean_inc(v_a_1236_);
lean_dec(v___x_1195_);
v___x_1238_ = lean_box(0);
v_isShared_1239_ = v_isSharedCheck_1275_;
goto v_resetjp_1237_;
}
v_resetjp_1237_:
{
lean_object* v_decl_1240_; lean_object* v_k_1241_; size_t v___x_1242_; size_t v___x_1243_; uint8_t v___x_1244_; 
v_decl_1240_ = lean_ctor_get(v_code_1172_, 0);
v_k_1241_ = lean_ctor_get(v_code_1172_, 1);
v___x_1242_ = lean_ptr_addr(v_k_1241_);
v___x_1243_ = lean_ptr_addr(v_a_1236_);
v___x_1244_ = lean_usize_dec_eq(v___x_1242_, v___x_1243_);
if (v___x_1244_ == 0)
{
lean_object* v___x_1246_; uint8_t v_isShared_1247_; uint8_t v_isSharedCheck_1254_; 
v_isSharedCheck_1254_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1254_ == 0)
{
lean_object* v_unused_1255_; lean_object* v_unused_1256_; 
v_unused_1255_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1255_);
v_unused_1256_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1256_);
v___x_1246_ = v_code_1172_;
v_isShared_1247_ = v_isSharedCheck_1254_;
goto v_resetjp_1245_;
}
else
{
lean_dec(v_code_1172_);
v___x_1246_ = lean_box(0);
v_isShared_1247_ = v_isSharedCheck_1254_;
goto v_resetjp_1245_;
}
v_resetjp_1245_:
{
lean_object* v___x_1249_; 
if (v_isShared_1247_ == 0)
{
lean_ctor_set(v___x_1246_, 1, v_a_1236_);
lean_ctor_set(v___x_1246_, 0, v_a_1194_);
v___x_1249_ = v___x_1246_;
goto v_reusejp_1248_;
}
else
{
lean_object* v_reuseFailAlloc_1253_; 
v_reuseFailAlloc_1253_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1253_, 0, v_a_1194_);
lean_ctor_set(v_reuseFailAlloc_1253_, 1, v_a_1236_);
v___x_1249_ = v_reuseFailAlloc_1253_;
goto v_reusejp_1248_;
}
v_reusejp_1248_:
{
lean_object* v___x_1251_; 
if (v_isShared_1239_ == 0)
{
lean_ctor_set(v___x_1238_, 0, v___x_1249_);
v___x_1251_ = v___x_1238_;
goto v_reusejp_1250_;
}
else
{
lean_object* v_reuseFailAlloc_1252_; 
v_reuseFailAlloc_1252_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1252_, 0, v___x_1249_);
v___x_1251_ = v_reuseFailAlloc_1252_;
goto v_reusejp_1250_;
}
v_reusejp_1250_:
{
return v___x_1251_;
}
}
}
}
else
{
size_t v___x_1257_; size_t v___x_1258_; uint8_t v___x_1259_; 
v___x_1257_ = lean_ptr_addr(v_decl_1240_);
v___x_1258_ = lean_ptr_addr(v_a_1194_);
v___x_1259_ = lean_usize_dec_eq(v___x_1257_, v___x_1258_);
if (v___x_1259_ == 0)
{
lean_object* v___x_1261_; uint8_t v_isShared_1262_; uint8_t v_isSharedCheck_1269_; 
v_isSharedCheck_1269_ = !lean_is_exclusive(v_code_1172_);
if (v_isSharedCheck_1269_ == 0)
{
lean_object* v_unused_1270_; lean_object* v_unused_1271_; 
v_unused_1270_ = lean_ctor_get(v_code_1172_, 1);
lean_dec(v_unused_1270_);
v_unused_1271_ = lean_ctor_get(v_code_1172_, 0);
lean_dec(v_unused_1271_);
v___x_1261_ = v_code_1172_;
v_isShared_1262_ = v_isSharedCheck_1269_;
goto v_resetjp_1260_;
}
else
{
lean_dec(v_code_1172_);
v___x_1261_ = lean_box(0);
v_isShared_1262_ = v_isSharedCheck_1269_;
goto v_resetjp_1260_;
}
v_resetjp_1260_:
{
lean_object* v___x_1264_; 
if (v_isShared_1262_ == 0)
{
lean_ctor_set(v___x_1261_, 1, v_a_1236_);
lean_ctor_set(v___x_1261_, 0, v_a_1194_);
v___x_1264_ = v___x_1261_;
goto v_reusejp_1263_;
}
else
{
lean_object* v_reuseFailAlloc_1268_; 
v_reuseFailAlloc_1268_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1268_, 0, v_a_1194_);
lean_ctor_set(v_reuseFailAlloc_1268_, 1, v_a_1236_);
v___x_1264_ = v_reuseFailAlloc_1268_;
goto v_reusejp_1263_;
}
v_reusejp_1263_:
{
lean_object* v___x_1266_; 
if (v_isShared_1239_ == 0)
{
lean_ctor_set(v___x_1238_, 0, v___x_1264_);
v___x_1266_ = v___x_1238_;
goto v_reusejp_1265_;
}
else
{
lean_object* v_reuseFailAlloc_1267_; 
v_reuseFailAlloc_1267_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1267_, 0, v___x_1264_);
v___x_1266_ = v_reuseFailAlloc_1267_;
goto v_reusejp_1265_;
}
v_reusejp_1265_:
{
return v___x_1266_;
}
}
}
}
else
{
lean_object* v___x_1273_; 
lean_dec(v_a_1236_);
lean_dec(v_a_1194_);
if (v_isShared_1239_ == 0)
{
lean_ctor_set(v___x_1238_, 0, v_code_1172_);
v___x_1273_ = v___x_1238_;
goto v_reusejp_1272_;
}
else
{
lean_object* v_reuseFailAlloc_1274_; 
v_reuseFailAlloc_1274_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1274_, 0, v_code_1172_);
v___x_1273_ = v_reuseFailAlloc_1274_;
goto v_reusejp_1272_;
}
v_reusejp_1272_:
{
return v___x_1273_;
}
}
}
}
}
default: 
{
lean_object* v___x_1277_; uint8_t v_isShared_1278_; uint8_t v_isSharedCheck_1284_; 
lean_dec(v_a_1194_);
lean_dec_ref(v_code_1172_);
v_isSharedCheck_1284_ = !lean_is_exclusive(v___x_1195_);
if (v_isSharedCheck_1284_ == 0)
{
lean_object* v_unused_1285_; 
v_unused_1285_ = lean_ctor_get(v___x_1195_, 0);
lean_dec(v_unused_1285_);
v___x_1277_ = v___x_1195_;
v_isShared_1278_ = v_isSharedCheck_1284_;
goto v_resetjp_1276_;
}
else
{
lean_dec(v___x_1195_);
v___x_1277_ = lean_box(0);
v_isShared_1278_ = v_isSharedCheck_1284_;
goto v_resetjp_1276_;
}
v_resetjp_1276_:
{
lean_object* v___x_1279_; lean_object* v___x_1280_; lean_object* v___x_1282_; 
v___x_1279_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___closed__3);
v___x_1280_ = l_panic___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__0(v___x_1279_);
if (v_isShared_1278_ == 0)
{
lean_ctor_set(v___x_1277_, 0, v___x_1280_);
v___x_1282_ = v___x_1277_;
goto v_reusejp_1281_;
}
else
{
lean_object* v_reuseFailAlloc_1283_; 
v_reuseFailAlloc_1283_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1283_, 0, v___x_1280_);
v___x_1282_ = v_reuseFailAlloc_1283_;
goto v_reusejp_1281_;
}
v_reusejp_1281_:
{
return v___x_1282_;
}
}
}
}
}
else
{
lean_dec(v_a_1194_);
lean_dec_ref(v_code_1172_);
return v___x_1195_;
}
}
else
{
lean_object* v_a_1286_; lean_object* v___x_1288_; uint8_t v_isShared_1289_; uint8_t v_isSharedCheck_1293_; 
lean_dec_ref(v_k_1181_);
lean_dec_ref(v_code_1172_);
v_a_1286_ = lean_ctor_get(v___x_1193_, 0);
v_isSharedCheck_1293_ = !lean_is_exclusive(v___x_1193_);
if (v_isSharedCheck_1293_ == 0)
{
v___x_1288_ = v___x_1193_;
v_isShared_1289_ = v_isSharedCheck_1293_;
goto v_resetjp_1287_;
}
else
{
lean_inc(v_a_1286_);
lean_dec(v___x_1193_);
v___x_1288_ = lean_box(0);
v_isShared_1289_ = v_isSharedCheck_1293_;
goto v_resetjp_1287_;
}
v_resetjp_1287_:
{
lean_object* v___x_1291_; 
if (v_isShared_1289_ == 0)
{
v___x_1291_ = v___x_1288_;
goto v_reusejp_1290_;
}
else
{
lean_object* v_reuseFailAlloc_1292_; 
v_reuseFailAlloc_1292_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1292_, 0, v_a_1286_);
v___x_1291_ = v_reuseFailAlloc_1292_;
goto v_reusejp_1290_;
}
v_reusejp_1290_:
{
return v___x_1291_;
}
}
}
}
else
{
lean_dec_ref(v_type_1188_);
lean_dec_ref(v_params_1187_);
lean_dec_ref(v_k_1181_);
lean_dec_ref(v_decl_1180_);
lean_dec_ref(v_code_1172_);
return v___x_1191_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4(size_t v_sz_1474_, size_t v_i_1475_, lean_object* v_bs_1476_, lean_object* v___y_1477_, lean_object* v___y_1478_, lean_object* v___y_1479_, lean_object* v___y_1480_, lean_object* v___y_1481_){
_start:
{
uint8_t v___x_1483_; 
v___x_1483_ = lean_usize_dec_lt(v_i_1475_, v_sz_1474_);
if (v___x_1483_ == 0)
{
lean_object* v___x_1484_; 
v___x_1484_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1484_, 0, v_bs_1476_);
return v___x_1484_;
}
else
{
lean_object* v_v_1485_; lean_object* v___x_1486_; lean_object* v_bs_x27_1487_; lean_object* v___y_1489_; 
v_v_1485_ = lean_array_uget(v_bs_1476_, v_i_1475_);
v___x_1486_ = lean_unsigned_to_nat(0u);
v_bs_x27_1487_ = lean_array_uset(v_bs_1476_, v_i_1475_, v___x_1486_);
switch(lean_obj_tag(v_v_1485_))
{
case 0:
{
lean_object* v_code_1505_; 
v_code_1505_ = lean_ctor_get(v_v_1485_, 2);
lean_inc_ref(v_code_1505_);
v___y_1489_ = v_code_1505_;
goto v___jp_1488_;
}
case 1:
{
lean_object* v_code_1506_; 
v_code_1506_ = lean_ctor_get(v_v_1485_, 1);
lean_inc_ref(v_code_1506_);
v___y_1489_ = v_code_1506_;
goto v___jp_1488_;
}
default: 
{
lean_object* v_code_1507_; 
v_code_1507_ = lean_ctor_get(v_v_1485_, 0);
lean_inc_ref(v_code_1507_);
v___y_1489_ = v_code_1507_;
goto v___jp_1488_;
}
}
v___jp_1488_:
{
lean_object* v___x_1490_; 
v___x_1490_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v___y_1489_, v___y_1477_, v___y_1478_, v___y_1479_, v___y_1480_, v___y_1481_);
if (lean_obj_tag(v___x_1490_) == 0)
{
lean_object* v_a_1491_; lean_object* v___x_1492_; size_t v___x_1493_; size_t v___x_1494_; lean_object* v___x_1495_; 
v_a_1491_ = lean_ctor_get(v___x_1490_, 0);
lean_inc(v_a_1491_);
lean_dec_ref_known(v___x_1490_, 1);
v___x_1492_ = l___private_Lean_Compiler_LCNF_Basic_0__Lean_Compiler_LCNF_updateAltCodeImp___redArg(v_v_1485_, v_a_1491_);
v___x_1493_ = ((size_t)1ULL);
v___x_1494_ = lean_usize_add(v_i_1475_, v___x_1493_);
v___x_1495_ = lean_array_uset(v_bs_x27_1487_, v_i_1475_, v___x_1492_);
v_i_1475_ = v___x_1494_;
v_bs_1476_ = v___x_1495_;
goto _start;
}
else
{
lean_object* v_a_1497_; lean_object* v___x_1499_; uint8_t v_isShared_1500_; uint8_t v_isSharedCheck_1504_; 
lean_dec_ref(v_bs_x27_1487_);
lean_dec(v_v_1485_);
v_a_1497_ = lean_ctor_get(v___x_1490_, 0);
v_isSharedCheck_1504_ = !lean_is_exclusive(v___x_1490_);
if (v_isSharedCheck_1504_ == 0)
{
v___x_1499_ = v___x_1490_;
v_isShared_1500_ = v_isSharedCheck_1504_;
goto v_resetjp_1498_;
}
else
{
lean_inc(v_a_1497_);
lean_dec(v___x_1490_);
v___x_1499_ = lean_box(0);
v_isShared_1500_ = v_isSharedCheck_1504_;
goto v_resetjp_1498_;
}
v_resetjp_1498_:
{
lean_object* v___x_1502_; 
if (v_isShared_1500_ == 0)
{
v___x_1502_ = v___x_1499_;
goto v_reusejp_1501_;
}
else
{
lean_object* v_reuseFailAlloc_1503_; 
v_reuseFailAlloc_1503_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1503_, 0, v_a_1497_);
v___x_1502_ = v_reuseFailAlloc_1503_;
goto v_reusejp_1501_;
}
v_reusejp_1501_:
{
return v___x_1502_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4___boxed(lean_object* v_sz_1508_, lean_object* v_i_1509_, lean_object* v_bs_1510_, lean_object* v___y_1511_, lean_object* v___y_1512_, lean_object* v___y_1513_, lean_object* v___y_1514_, lean_object* v___y_1515_, lean_object* v___y_1516_){
_start:
{
size_t v_sz_boxed_1517_; size_t v_i_boxed_1518_; lean_object* v_res_1519_; 
v_sz_boxed_1517_ = lean_unbox_usize(v_sz_1508_);
lean_dec(v_sz_1508_);
v_i_boxed_1518_ = lean_unbox_usize(v_i_1509_);
lean_dec(v_i_1509_);
v_res_1519_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__4(v_sz_boxed_1517_, v_i_boxed_1518_, v_bs_1510_, v___y_1511_, v___y_1512_, v___y_1513_, v___y_1514_, v___y_1515_);
lean_dec(v___y_1515_);
lean_dec_ref(v___y_1514_);
lean_dec(v___y_1513_);
lean_dec_ref(v___y_1512_);
lean_dec(v___y_1511_);
return v_res_1519_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode___boxed(lean_object* v_code_1520_, lean_object* v_a_1521_, lean_object* v_a_1522_, lean_object* v_a_1523_, lean_object* v_a_1524_, lean_object* v_a_1525_, lean_object* v_a_1526_){
_start:
{
lean_object* v_res_1527_; 
v_res_1527_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v_code_1520_, v_a_1521_, v_a_1522_, v_a_1523_, v_a_1524_, v_a_1525_);
lean_dec(v_a_1525_);
lean_dec_ref(v_a_1524_);
lean_dec(v_a_1523_);
lean_dec_ref(v_a_1522_);
lean_dec(v_a_1521_);
return v_res_1527_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1(lean_object* v_00_u03b4_1528_, lean_object* v_t_1529_, lean_object* v_k_1530_){
_start:
{
lean_object* v___x_1531_; 
v___x_1531_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___redArg(v_t_1529_, v_k_1530_);
return v___x_1531_;
}
}
LEAN_EXPORT lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1___boxed(lean_object* v_00_u03b4_1532_, lean_object* v_t_1533_, lean_object* v_k_1534_){
_start:
{
lean_object* v_res_1535_; 
v_res_1535_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__1(v_00_u03b4_1532_, v_t_1533_, v_k_1534_);
lean_dec(v_k_1534_);
lean_dec(v_t_1533_);
return v_res_1535_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2(lean_object* v_00_u03b2_1536_, lean_object* v_m_1537_, lean_object* v_a_1538_, lean_object* v_b_1539_){
_start:
{
lean_object* v___x_1540_; 
v___x_1540_ = l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2___redArg(v_m_1537_, v_a_1538_, v_b_1539_);
return v___x_1540_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3(lean_object* v_00_u03b2_1541_, lean_object* v_m_1542_, lean_object* v_a_1543_){
_start:
{
lean_object* v___x_1544_; 
v___x_1544_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___redArg(v_m_1542_, v_a_1543_);
return v___x_1544_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3___boxed(lean_object* v_00_u03b2_1545_, lean_object* v_m_1546_, lean_object* v_a_1547_){
_start:
{
lean_object* v_res_1548_; 
v_res_1548_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3(v_00_u03b2_1545_, v_m_1546_, v_a_1547_);
lean_dec(v_a_1547_);
lean_dec_ref(v_m_1546_);
return v_res_1548_;
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2(lean_object* v_00_u03b2_1549_, lean_object* v_a_1550_, lean_object* v_x_1551_){
_start:
{
uint8_t v___x_1552_; 
v___x_1552_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_1550_, v_x_1551_);
return v___x_1552_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___boxed(lean_object* v_00_u03b2_1553_, lean_object* v_a_1554_, lean_object* v_x_1555_){
_start:
{
uint8_t v_res_1556_; lean_object* v_r_1557_; 
v_res_1556_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2(v_00_u03b2_1553_, v_a_1554_, v_x_1555_);
lean_dec(v_x_1555_);
lean_dec(v_a_1554_);
v_r_1557_ = lean_box(v_res_1556_);
return v_r_1557_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3(lean_object* v_00_u03b2_1558_, lean_object* v_data_1559_){
_start:
{
lean_object* v___x_1560_; 
v___x_1560_ = l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3___redArg(v_data_1559_);
return v___x_1560_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4(lean_object* v_00_u03b2_1561_, lean_object* v_a_1562_, lean_object* v_b_1563_, lean_object* v_x_1564_){
_start:
{
lean_object* v___x_1565_; 
v___x_1565_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__4___redArg(v_a_1562_, v_b_1563_, v_x_1564_);
return v___x_1565_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6(lean_object* v_00_u03b2_1566_, lean_object* v_a_1567_, lean_object* v_x_1568_){
_start:
{
lean_object* v___x_1569_; 
v___x_1569_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___redArg(v_a_1567_, v_x_1568_);
return v___x_1569_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6___boxed(lean_object* v_00_u03b2_1570_, lean_object* v_a_1571_, lean_object* v_x_1572_){
_start:
{
lean_object* v_res_1573_; 
v_res_1573_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__3_spec__6(v_00_u03b2_1570_, v_a_1571_, v_x_1572_);
lean_dec(v_x_1572_);
lean_dec(v_a_1571_);
return v_res_1573_;
}
}
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4(lean_object* v_00_u03b2_1574_, lean_object* v_i_1575_, lean_object* v_source_1576_, lean_object* v_target_1577_){
_start:
{
lean_object* v___x_1578_; 
v___x_1578_ = l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4___redArg(v_i_1575_, v_source_1576_, v_target_1577_);
return v___x_1578_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7(lean_object* v_00_u03b2_1579_, lean_object* v_x_1580_, lean_object* v_x_1581_){
_start:
{
lean_object* v___x_1582_; 
v___x_1582_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3_spec__4_spec__7___redArg(v_x_1580_, v_x_1581_);
return v___x_1582_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0___redArg(lean_object* v_m_1583_, lean_object* v_a_1584_, lean_object* v_b_1585_){
_start:
{
lean_object* v_size_1586_; lean_object* v_buckets_1587_; lean_object* v___x_1588_; uint64_t v___x_1589_; uint64_t v___x_1590_; uint64_t v___x_1591_; uint64_t v_fold_1592_; uint64_t v___x_1593_; uint64_t v___x_1594_; uint64_t v___x_1595_; size_t v___x_1596_; size_t v___x_1597_; size_t v___x_1598_; size_t v___x_1599_; size_t v___x_1600_; lean_object* v_bkt_1601_; uint8_t v___x_1602_; 
v_size_1586_ = lean_ctor_get(v_m_1583_, 0);
v_buckets_1587_ = lean_ctor_get(v_m_1583_, 1);
v___x_1588_ = lean_array_get_size(v_buckets_1587_);
v___x_1589_ = l_Lean_instHashableFVarId_hash(v_a_1584_);
v___x_1590_ = 32ULL;
v___x_1591_ = lean_uint64_shift_right(v___x_1589_, v___x_1590_);
v_fold_1592_ = lean_uint64_xor(v___x_1589_, v___x_1591_);
v___x_1593_ = 16ULL;
v___x_1594_ = lean_uint64_shift_right(v_fold_1592_, v___x_1593_);
v___x_1595_ = lean_uint64_xor(v_fold_1592_, v___x_1594_);
v___x_1596_ = lean_uint64_to_usize(v___x_1595_);
v___x_1597_ = lean_usize_of_nat(v___x_1588_);
v___x_1598_ = ((size_t)1ULL);
v___x_1599_ = lean_usize_sub(v___x_1597_, v___x_1598_);
v___x_1600_ = lean_usize_land(v___x_1596_, v___x_1599_);
v_bkt_1601_ = lean_array_uget_borrowed(v_buckets_1587_, v___x_1600_);
v___x_1602_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_1584_, v_bkt_1601_);
if (v___x_1602_ == 0)
{
lean_object* v___x_1604_; uint8_t v_isShared_1605_; uint8_t v_isSharedCheck_1623_; 
lean_inc_ref(v_buckets_1587_);
lean_inc(v_size_1586_);
v_isSharedCheck_1623_ = !lean_is_exclusive(v_m_1583_);
if (v_isSharedCheck_1623_ == 0)
{
lean_object* v_unused_1624_; lean_object* v_unused_1625_; 
v_unused_1624_ = lean_ctor_get(v_m_1583_, 1);
lean_dec(v_unused_1624_);
v_unused_1625_ = lean_ctor_get(v_m_1583_, 0);
lean_dec(v_unused_1625_);
v___x_1604_ = v_m_1583_;
v_isShared_1605_ = v_isSharedCheck_1623_;
goto v_resetjp_1603_;
}
else
{
lean_dec(v_m_1583_);
v___x_1604_ = lean_box(0);
v_isShared_1605_ = v_isSharedCheck_1623_;
goto v_resetjp_1603_;
}
v_resetjp_1603_:
{
lean_object* v___x_1606_; lean_object* v_size_x27_1607_; lean_object* v___x_1608_; lean_object* v_buckets_x27_1609_; lean_object* v___x_1610_; lean_object* v___x_1611_; lean_object* v___x_1612_; lean_object* v___x_1613_; lean_object* v___x_1614_; uint8_t v___x_1615_; 
v___x_1606_ = lean_unsigned_to_nat(1u);
v_size_x27_1607_ = lean_nat_add(v_size_1586_, v___x_1606_);
lean_dec(v_size_1586_);
lean_inc(v_bkt_1601_);
v___x_1608_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v___x_1608_, 0, v_a_1584_);
lean_ctor_set(v___x_1608_, 1, v_b_1585_);
lean_ctor_set(v___x_1608_, 2, v_bkt_1601_);
v_buckets_x27_1609_ = lean_array_uset(v_buckets_1587_, v___x_1600_, v___x_1608_);
v___x_1610_ = lean_unsigned_to_nat(4u);
v___x_1611_ = lean_nat_mul(v_size_x27_1607_, v___x_1610_);
v___x_1612_ = lean_unsigned_to_nat(3u);
v___x_1613_ = lean_nat_div(v___x_1611_, v___x_1612_);
lean_dec(v___x_1611_);
v___x_1614_ = lean_array_get_size(v_buckets_x27_1609_);
v___x_1615_ = lean_nat_dec_le(v___x_1613_, v___x_1614_);
lean_dec(v___x_1613_);
if (v___x_1615_ == 0)
{
lean_object* v_val_1616_; lean_object* v___x_1618_; 
v_val_1616_ = l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__3___redArg(v_buckets_x27_1609_);
if (v_isShared_1605_ == 0)
{
lean_ctor_set(v___x_1604_, 1, v_val_1616_);
lean_ctor_set(v___x_1604_, 0, v_size_x27_1607_);
v___x_1618_ = v___x_1604_;
goto v_reusejp_1617_;
}
else
{
lean_object* v_reuseFailAlloc_1619_; 
v_reuseFailAlloc_1619_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1619_, 0, v_size_x27_1607_);
lean_ctor_set(v_reuseFailAlloc_1619_, 1, v_val_1616_);
v___x_1618_ = v_reuseFailAlloc_1619_;
goto v_reusejp_1617_;
}
v_reusejp_1617_:
{
return v___x_1618_;
}
}
else
{
lean_object* v___x_1621_; 
if (v_isShared_1605_ == 0)
{
lean_ctor_set(v___x_1604_, 1, v_buckets_x27_1609_);
lean_ctor_set(v___x_1604_, 0, v_size_x27_1607_);
v___x_1621_ = v___x_1604_;
goto v_reusejp_1620_;
}
else
{
lean_object* v_reuseFailAlloc_1622_; 
v_reuseFailAlloc_1622_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1622_, 0, v_size_x27_1607_);
lean_ctor_set(v_reuseFailAlloc_1622_, 1, v_buckets_x27_1609_);
v___x_1621_ = v_reuseFailAlloc_1622_;
goto v_reusejp_1620_;
}
v_reusejp_1620_:
{
return v___x_1621_;
}
}
}
}
else
{
lean_dec(v_b_1585_);
lean_dec(v_a_1584_);
return v_m_1583_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(lean_object* v_code_1626_, lean_object* v_acc_1627_){
_start:
{
switch(lean_obj_tag(v_code_1626_))
{
case 0:
{
lean_object* v_k_1628_; 
v_k_1628_ = lean_ctor_get(v_code_1626_, 1);
lean_inc_ref(v_k_1628_);
lean_dec_ref_known(v_code_1626_, 2);
v_code_1626_ = v_k_1628_;
goto _start;
}
case 1:
{
lean_object* v_decl_1630_; lean_object* v_k_1631_; lean_object* v_value_1632_; lean_object* v___x_1633_; 
v_decl_1630_ = lean_ctor_get(v_code_1626_, 0);
lean_inc_ref(v_decl_1630_);
v_k_1631_ = lean_ctor_get(v_code_1626_, 1);
lean_inc_ref(v_k_1631_);
lean_dec_ref_known(v_code_1626_, 2);
v_value_1632_ = lean_ctor_get(v_decl_1630_, 4);
lean_inc_ref(v_value_1632_);
lean_dec_ref(v_decl_1630_);
v___x_1633_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(v_value_1632_, v_acc_1627_);
v_code_1626_ = v_k_1631_;
v_acc_1627_ = v___x_1633_;
goto _start;
}
case 2:
{
lean_object* v_decl_1635_; lean_object* v_k_1636_; lean_object* v_fvarId_1637_; lean_object* v_params_1638_; lean_object* v_value_1639_; lean_object* v_acc_1640_; lean_object* v___x_1641_; lean_object* v___x_1642_; uint8_t v___x_1643_; 
v_decl_1635_ = lean_ctor_get(v_code_1626_, 0);
lean_inc_ref(v_decl_1635_);
v_k_1636_ = lean_ctor_get(v_code_1626_, 1);
lean_inc_ref(v_k_1636_);
lean_dec_ref_known(v_code_1626_, 2);
v_fvarId_1637_ = lean_ctor_get(v_decl_1635_, 0);
lean_inc(v_fvarId_1637_);
v_params_1638_ = lean_ctor_get(v_decl_1635_, 2);
lean_inc_ref(v_params_1638_);
v_value_1639_ = lean_ctor_get(v_decl_1635_, 4);
lean_inc_ref_n(v_value_1639_, 2);
lean_dec_ref(v_decl_1635_);
v_acc_1640_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(v_value_1639_, v_acc_1627_);
v___x_1641_ = lean_array_get_size(v_params_1638_);
v___x_1642_ = lean_unsigned_to_nat(1u);
v___x_1643_ = lean_nat_dec_eq(v___x_1641_, v___x_1642_);
if (v___x_1643_ == 0)
{
lean_dec_ref(v_value_1639_);
lean_dec_ref(v_params_1638_);
lean_dec(v_fvarId_1637_);
v_code_1626_ = v_k_1636_;
v_acc_1627_ = v_acc_1640_;
goto _start;
}
else
{
if (lean_obj_tag(v_value_1639_) == 5)
{
lean_object* v_fvarId_1645_; lean_object* v___x_1646_; lean_object* v___x_1647_; lean_object* v_fvarId_1648_; uint8_t v___x_1649_; 
v_fvarId_1645_ = lean_ctor_get(v_value_1639_, 0);
lean_inc(v_fvarId_1645_);
lean_dec_ref_known(v_value_1639_, 1);
v___x_1646_ = lean_unsigned_to_nat(0u);
v___x_1647_ = lean_array_fget(v_params_1638_, v___x_1646_);
lean_dec_ref(v_params_1638_);
v_fvarId_1648_ = lean_ctor_get(v___x_1647_, 0);
lean_inc(v_fvarId_1648_);
lean_dec(v___x_1647_);
v___x_1649_ = l_Lean_instBEqFVarId_beq(v_fvarId_1645_, v_fvarId_1648_);
lean_dec(v_fvarId_1648_);
lean_dec(v_fvarId_1645_);
if (v___x_1649_ == 0)
{
lean_dec(v_fvarId_1637_);
v_code_1626_ = v_k_1636_;
v_acc_1627_ = v_acc_1640_;
goto _start;
}
else
{
lean_object* v_fst_1651_; lean_object* v_snd_1652_; lean_object* v___x_1654_; uint8_t v_isShared_1655_; uint8_t v_isSharedCheck_1662_; 
v_fst_1651_ = lean_ctor_get(v_acc_1640_, 0);
v_snd_1652_ = lean_ctor_get(v_acc_1640_, 1);
v_isSharedCheck_1662_ = !lean_is_exclusive(v_acc_1640_);
if (v_isSharedCheck_1662_ == 0)
{
v___x_1654_ = v_acc_1640_;
v_isShared_1655_ = v_isSharedCheck_1662_;
goto v_resetjp_1653_;
}
else
{
lean_inc(v_snd_1652_);
lean_inc(v_fst_1651_);
lean_dec(v_acc_1640_);
v___x_1654_ = lean_box(0);
v_isShared_1655_ = v_isSharedCheck_1662_;
goto v_resetjp_1653_;
}
v_resetjp_1653_:
{
lean_object* v___x_1656_; lean_object* v___x_1657_; lean_object* v___x_1659_; 
v___x_1656_ = lean_box(0);
v___x_1657_ = l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0___redArg(v_fst_1651_, v_fvarId_1637_, v___x_1656_);
if (v_isShared_1655_ == 0)
{
lean_ctor_set(v___x_1654_, 0, v___x_1657_);
v___x_1659_ = v___x_1654_;
goto v_reusejp_1658_;
}
else
{
lean_object* v_reuseFailAlloc_1661_; 
v_reuseFailAlloc_1661_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1661_, 0, v___x_1657_);
lean_ctor_set(v_reuseFailAlloc_1661_, 1, v_snd_1652_);
v___x_1659_ = v_reuseFailAlloc_1661_;
goto v_reusejp_1658_;
}
v_reusejp_1658_:
{
v_code_1626_ = v_k_1636_;
v_acc_1627_ = v___x_1659_;
goto _start;
}
}
}
}
else
{
lean_dec_ref(v_value_1639_);
lean_dec_ref(v_params_1638_);
lean_dec(v_fvarId_1637_);
v_code_1626_ = v_k_1636_;
v_acc_1627_ = v_acc_1640_;
goto _start;
}
}
}
case 3:
{
lean_object* v_fvarId_1664_; lean_object* v_args_1665_; lean_object* v___x_1678_; lean_object* v___x_1679_; uint8_t v___x_1680_; 
v_fvarId_1664_ = lean_ctor_get(v_code_1626_, 0);
lean_inc(v_fvarId_1664_);
v_args_1665_ = lean_ctor_get(v_code_1626_, 1);
lean_inc_ref(v_args_1665_);
lean_dec_ref_known(v_code_1626_, 2);
v___x_1678_ = lean_array_get_size(v_args_1665_);
v___x_1679_ = lean_unsigned_to_nat(1u);
v___x_1680_ = lean_nat_dec_eq(v___x_1678_, v___x_1679_);
if (v___x_1680_ == 0)
{
lean_dec_ref(v_args_1665_);
goto v___jp_1666_;
}
else
{
lean_object* v___x_1681_; lean_object* v___x_1682_; 
v___x_1681_ = lean_unsigned_to_nat(0u);
v___x_1682_ = lean_array_fget(v_args_1665_, v___x_1681_);
lean_dec_ref(v_args_1665_);
if (lean_obj_tag(v___x_1682_) == 1)
{
lean_dec_ref_known(v___x_1682_, 1);
lean_dec(v_fvarId_1664_);
return v_acc_1627_;
}
else
{
lean_dec(v___x_1682_);
goto v___jp_1666_;
}
}
v___jp_1666_:
{
lean_object* v_fst_1667_; lean_object* v_snd_1668_; lean_object* v___x_1670_; uint8_t v_isShared_1671_; uint8_t v_isSharedCheck_1677_; 
v_fst_1667_ = lean_ctor_get(v_acc_1627_, 0);
v_snd_1668_ = lean_ctor_get(v_acc_1627_, 1);
v_isSharedCheck_1677_ = !lean_is_exclusive(v_acc_1627_);
if (v_isSharedCheck_1677_ == 0)
{
v___x_1670_ = v_acc_1627_;
v_isShared_1671_ = v_isSharedCheck_1677_;
goto v_resetjp_1669_;
}
else
{
lean_inc(v_snd_1668_);
lean_inc(v_fst_1667_);
lean_dec(v_acc_1627_);
v___x_1670_ = lean_box(0);
v_isShared_1671_ = v_isSharedCheck_1677_;
goto v_resetjp_1669_;
}
v_resetjp_1669_:
{
lean_object* v___x_1672_; lean_object* v___x_1673_; lean_object* v___x_1675_; 
v___x_1672_ = lean_box(0);
v___x_1673_ = l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0___redArg(v_snd_1668_, v_fvarId_1664_, v___x_1672_);
if (v_isShared_1671_ == 0)
{
lean_ctor_set(v___x_1670_, 1, v___x_1673_);
v___x_1675_ = v___x_1670_;
goto v_reusejp_1674_;
}
else
{
lean_object* v_reuseFailAlloc_1676_; 
v_reuseFailAlloc_1676_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1676_, 0, v_fst_1667_);
lean_ctor_set(v_reuseFailAlloc_1676_, 1, v___x_1673_);
v___x_1675_ = v_reuseFailAlloc_1676_;
goto v_reusejp_1674_;
}
v_reusejp_1674_:
{
return v___x_1675_;
}
}
}
}
case 4:
{
lean_object* v_cases_1683_; lean_object* v_alts_1684_; lean_object* v___x_1685_; lean_object* v___x_1686_; uint8_t v___x_1687_; 
v_cases_1683_ = lean_ctor_get(v_code_1626_, 0);
lean_inc_ref(v_cases_1683_);
lean_dec_ref_known(v_code_1626_, 1);
v_alts_1684_ = lean_ctor_get(v_cases_1683_, 3);
lean_inc_ref(v_alts_1684_);
lean_dec_ref(v_cases_1683_);
v___x_1685_ = lean_unsigned_to_nat(0u);
v___x_1686_ = lean_array_get_size(v_alts_1684_);
v___x_1687_ = lean_nat_dec_lt(v___x_1685_, v___x_1686_);
if (v___x_1687_ == 0)
{
lean_dec_ref(v_alts_1684_);
return v_acc_1627_;
}
else
{
size_t v___x_1688_; size_t v___x_1689_; lean_object* v___x_1690_; 
v___x_1688_ = ((size_t)0ULL);
v___x_1689_ = lean_usize_of_nat(v___x_1686_);
v___x_1690_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1(v_alts_1684_, v___x_1688_, v___x_1689_, v_acc_1627_);
lean_dec_ref(v_alts_1684_);
return v___x_1690_;
}
}
default: 
{
lean_dec_ref(v_code_1626_);
return v_acc_1627_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1(lean_object* v_as_1691_, size_t v_i_1692_, size_t v_stop_1693_, lean_object* v_b_1694_){
_start:
{
lean_object* v___y_1696_; uint8_t v___x_1701_; 
v___x_1701_ = lean_usize_dec_eq(v_i_1692_, v_stop_1693_);
if (v___x_1701_ == 0)
{
lean_object* v___x_1702_; 
v___x_1702_ = lean_array_uget_borrowed(v_as_1691_, v_i_1692_);
switch(lean_obj_tag(v___x_1702_))
{
case 0:
{
lean_object* v_code_1703_; 
v_code_1703_ = lean_ctor_get(v___x_1702_, 2);
lean_inc_ref(v_code_1703_);
v___y_1696_ = v_code_1703_;
goto v___jp_1695_;
}
case 1:
{
lean_object* v_code_1704_; 
v_code_1704_ = lean_ctor_get(v___x_1702_, 1);
lean_inc_ref(v_code_1704_);
v___y_1696_ = v_code_1704_;
goto v___jp_1695_;
}
default: 
{
lean_object* v_code_1705_; 
v_code_1705_ = lean_ctor_get(v___x_1702_, 0);
lean_inc_ref(v_code_1705_);
v___y_1696_ = v_code_1705_;
goto v___jp_1695_;
}
}
}
else
{
return v_b_1694_;
}
v___jp_1695_:
{
lean_object* v___x_1697_; size_t v___x_1698_; size_t v___x_1699_; 
v___x_1697_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(v___y_1696_, v_b_1694_);
v___x_1698_ = ((size_t)1ULL);
v___x_1699_ = lean_usize_add(v_i_1692_, v___x_1698_);
v_i_1692_ = v___x_1699_;
v_b_1694_ = v___x_1697_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1___boxed(lean_object* v_as_1706_, lean_object* v_i_1707_, lean_object* v_stop_1708_, lean_object* v_b_1709_){
_start:
{
size_t v_i_boxed_1710_; size_t v_stop_boxed_1711_; lean_object* v_res_1712_; 
v_i_boxed_1710_ = lean_unbox_usize(v_i_1707_);
lean_dec(v_i_1707_);
v_stop_boxed_1711_ = lean_unbox_usize(v_stop_1708_);
lean_dec(v_stop_1708_);
v_res_1712_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__1(v_as_1706_, v_i_boxed_1710_, v_stop_boxed_1711_, v_b_1709_);
lean_dec_ref(v_as_1706_);
return v_res_1712_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0(lean_object* v_00_u03b2_1713_, lean_object* v_m_1714_, lean_object* v_a_1715_, lean_object* v_b_1716_){
_start:
{
lean_object* v___x_1717_; 
v___x_1717_ = l_Std_DHashMap_Internal_Raw_u2080_insertIfNew___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps_spec__0___redArg(v_m_1714_, v_a_1715_, v_b_1716_);
return v___x_1717_;
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(lean_object* v_m_1718_, lean_object* v_a_1719_){
_start:
{
lean_object* v_buckets_1720_; lean_object* v___x_1721_; uint64_t v___x_1722_; uint64_t v___x_1723_; uint64_t v___x_1724_; uint64_t v_fold_1725_; uint64_t v___x_1726_; uint64_t v___x_1727_; uint64_t v___x_1728_; size_t v___x_1729_; size_t v___x_1730_; size_t v___x_1731_; size_t v___x_1732_; size_t v___x_1733_; lean_object* v___x_1734_; uint8_t v___x_1735_; 
v_buckets_1720_ = lean_ctor_get(v_m_1718_, 1);
v___x_1721_ = lean_array_get_size(v_buckets_1720_);
v___x_1722_ = l_Lean_instHashableFVarId_hash(v_a_1719_);
v___x_1723_ = 32ULL;
v___x_1724_ = lean_uint64_shift_right(v___x_1722_, v___x_1723_);
v_fold_1725_ = lean_uint64_xor(v___x_1722_, v___x_1724_);
v___x_1726_ = 16ULL;
v___x_1727_ = lean_uint64_shift_right(v_fold_1725_, v___x_1726_);
v___x_1728_ = lean_uint64_xor(v_fold_1725_, v___x_1727_);
v___x_1729_ = lean_uint64_to_usize(v___x_1728_);
v___x_1730_ = lean_usize_of_nat(v___x_1721_);
v___x_1731_ = ((size_t)1ULL);
v___x_1732_ = lean_usize_sub(v___x_1730_, v___x_1731_);
v___x_1733_ = lean_usize_land(v___x_1729_, v___x_1732_);
v___x_1734_ = lean_array_uget_borrowed(v_buckets_1720_, v___x_1733_);
v___x_1735_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_1719_, v___x_1734_);
return v___x_1735_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg___boxed(lean_object* v_m_1736_, lean_object* v_a_1737_){
_start:
{
uint8_t v_res_1738_; lean_object* v_r_1739_; 
v_res_1738_ = l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(v_m_1736_, v_a_1737_);
lean_dec(v_a_1737_);
lean_dec_ref(v_m_1736_);
v_r_1739_ = lean_box(v_res_1738_);
return v_r_1739_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(lean_object* v_jps_1740_, lean_object* v_code_1741_, lean_object* v_a_1742_, lean_object* v_a_1743_, lean_object* v_a_1744_, lean_object* v_a_1745_){
_start:
{
switch(lean_obj_tag(v_code_1741_))
{
case 0:
{
lean_object* v_decl_1747_; lean_object* v_k_1748_; lean_object* v___x_1749_; 
v_decl_1747_ = lean_ctor_get(v_code_1741_, 0);
v_k_1748_ = lean_ctor_get(v_code_1741_, 1);
lean_inc_ref(v_k_1748_);
v___x_1749_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1740_, v_k_1748_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1749_) == 0)
{
lean_object* v_a_1750_; lean_object* v___x_1752_; uint8_t v_isShared_1753_; uint8_t v_isSharedCheck_1787_; 
v_a_1750_ = lean_ctor_get(v___x_1749_, 0);
v_isSharedCheck_1787_ = !lean_is_exclusive(v___x_1749_);
if (v_isSharedCheck_1787_ == 0)
{
v___x_1752_ = v___x_1749_;
v_isShared_1753_ = v_isSharedCheck_1787_;
goto v_resetjp_1751_;
}
else
{
lean_inc(v_a_1750_);
lean_dec(v___x_1749_);
v___x_1752_ = lean_box(0);
v_isShared_1753_ = v_isSharedCheck_1787_;
goto v_resetjp_1751_;
}
v_resetjp_1751_:
{
size_t v___x_1754_; size_t v___x_1755_; uint8_t v___x_1756_; 
v___x_1754_ = lean_ptr_addr(v_k_1748_);
v___x_1755_ = lean_ptr_addr(v_a_1750_);
v___x_1756_ = lean_usize_dec_eq(v___x_1754_, v___x_1755_);
if (v___x_1756_ == 0)
{
lean_object* v___x_1758_; uint8_t v_isShared_1759_; uint8_t v_isSharedCheck_1766_; 
lean_inc_ref(v_decl_1747_);
v_isSharedCheck_1766_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1766_ == 0)
{
lean_object* v_unused_1767_; lean_object* v_unused_1768_; 
v_unused_1767_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1767_);
v_unused_1768_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1768_);
v___x_1758_ = v_code_1741_;
v_isShared_1759_ = v_isSharedCheck_1766_;
goto v_resetjp_1757_;
}
else
{
lean_dec(v_code_1741_);
v___x_1758_ = lean_box(0);
v_isShared_1759_ = v_isSharedCheck_1766_;
goto v_resetjp_1757_;
}
v_resetjp_1757_:
{
lean_object* v___x_1761_; 
if (v_isShared_1759_ == 0)
{
lean_ctor_set(v___x_1758_, 1, v_a_1750_);
v___x_1761_ = v___x_1758_;
goto v_reusejp_1760_;
}
else
{
lean_object* v_reuseFailAlloc_1765_; 
v_reuseFailAlloc_1765_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1765_, 0, v_decl_1747_);
lean_ctor_set(v_reuseFailAlloc_1765_, 1, v_a_1750_);
v___x_1761_ = v_reuseFailAlloc_1765_;
goto v_reusejp_1760_;
}
v_reusejp_1760_:
{
lean_object* v___x_1763_; 
if (v_isShared_1753_ == 0)
{
lean_ctor_set(v___x_1752_, 0, v___x_1761_);
v___x_1763_ = v___x_1752_;
goto v_reusejp_1762_;
}
else
{
lean_object* v_reuseFailAlloc_1764_; 
v_reuseFailAlloc_1764_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1764_, 0, v___x_1761_);
v___x_1763_ = v_reuseFailAlloc_1764_;
goto v_reusejp_1762_;
}
v_reusejp_1762_:
{
return v___x_1763_;
}
}
}
}
else
{
size_t v___x_1769_; size_t v___x_1770_; uint8_t v___x_1771_; 
v___x_1769_ = lean_ptr_addr(v_decl_1747_);
v___x_1770_ = lean_ptr_addr(v_decl_1747_);
v___x_1771_ = lean_usize_dec_eq(v___x_1769_, v___x_1770_);
if (v___x_1771_ == 0)
{
lean_object* v___x_1773_; uint8_t v_isShared_1774_; uint8_t v_isSharedCheck_1781_; 
lean_inc_ref(v_decl_1747_);
v_isSharedCheck_1781_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1781_ == 0)
{
lean_object* v_unused_1782_; lean_object* v_unused_1783_; 
v_unused_1782_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1782_);
v_unused_1783_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1783_);
v___x_1773_ = v_code_1741_;
v_isShared_1774_ = v_isSharedCheck_1781_;
goto v_resetjp_1772_;
}
else
{
lean_dec(v_code_1741_);
v___x_1773_ = lean_box(0);
v_isShared_1774_ = v_isSharedCheck_1781_;
goto v_resetjp_1772_;
}
v_resetjp_1772_:
{
lean_object* v___x_1776_; 
if (v_isShared_1774_ == 0)
{
lean_ctor_set(v___x_1773_, 1, v_a_1750_);
v___x_1776_ = v___x_1773_;
goto v_reusejp_1775_;
}
else
{
lean_object* v_reuseFailAlloc_1780_; 
v_reuseFailAlloc_1780_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1780_, 0, v_decl_1747_);
lean_ctor_set(v_reuseFailAlloc_1780_, 1, v_a_1750_);
v___x_1776_ = v_reuseFailAlloc_1780_;
goto v_reusejp_1775_;
}
v_reusejp_1775_:
{
lean_object* v___x_1778_; 
if (v_isShared_1753_ == 0)
{
lean_ctor_set(v___x_1752_, 0, v___x_1776_);
v___x_1778_ = v___x_1752_;
goto v_reusejp_1777_;
}
else
{
lean_object* v_reuseFailAlloc_1779_; 
v_reuseFailAlloc_1779_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1779_, 0, v___x_1776_);
v___x_1778_ = v_reuseFailAlloc_1779_;
goto v_reusejp_1777_;
}
v_reusejp_1777_:
{
return v___x_1778_;
}
}
}
}
else
{
lean_object* v___x_1785_; 
lean_dec(v_a_1750_);
if (v_isShared_1753_ == 0)
{
lean_ctor_set(v___x_1752_, 0, v_code_1741_);
v___x_1785_ = v___x_1752_;
goto v_reusejp_1784_;
}
else
{
lean_object* v_reuseFailAlloc_1786_; 
v_reuseFailAlloc_1786_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1786_, 0, v_code_1741_);
v___x_1785_ = v_reuseFailAlloc_1786_;
goto v_reusejp_1784_;
}
v_reusejp_1784_:
{
return v___x_1785_;
}
}
}
}
}
else
{
lean_dec_ref_known(v_code_1741_, 2);
return v___x_1749_;
}
}
case 1:
{
lean_object* v_decl_1788_; lean_object* v_k_1789_; lean_object* v_params_1790_; lean_object* v_type_1791_; lean_object* v_value_1792_; uint8_t v___x_1793_; lean_object* v___x_1794_; 
v_decl_1788_ = lean_ctor_get(v_code_1741_, 0);
v_k_1789_ = lean_ctor_get(v_code_1741_, 1);
v_params_1790_ = lean_ctor_get(v_decl_1788_, 2);
v_type_1791_ = lean_ctor_get(v_decl_1788_, 3);
v_value_1792_ = lean_ctor_get(v_decl_1788_, 4);
v___x_1793_ = 0;
lean_inc_ref(v_value_1792_);
v___x_1794_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1740_, v_value_1792_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1794_) == 0)
{
lean_object* v_a_1795_; lean_object* v___x_1796_; 
v_a_1795_ = lean_ctor_get(v___x_1794_, 0);
lean_inc(v_a_1795_);
lean_dec_ref_known(v___x_1794_, 1);
lean_inc_ref(v_params_1790_);
lean_inc_ref(v_type_1791_);
lean_inc_ref(v_decl_1788_);
v___x_1796_ = l___private_Lean_Compiler_LCNF_CompilerM_0__Lean_Compiler_LCNF_updateFunDeclImp___redArg(v___x_1793_, v_decl_1788_, v_type_1791_, v_params_1790_, v_a_1795_, v_a_1743_);
if (lean_obj_tag(v___x_1796_) == 0)
{
lean_object* v_a_1797_; lean_object* v___x_1798_; 
v_a_1797_ = lean_ctor_get(v___x_1796_, 0);
lean_inc(v_a_1797_);
lean_dec_ref_known(v___x_1796_, 1);
lean_inc_ref(v_k_1789_);
v___x_1798_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1740_, v_k_1789_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1798_) == 0)
{
lean_object* v_a_1799_; lean_object* v___x_1801_; uint8_t v_isShared_1802_; uint8_t v_isSharedCheck_1836_; 
v_a_1799_ = lean_ctor_get(v___x_1798_, 0);
v_isSharedCheck_1836_ = !lean_is_exclusive(v___x_1798_);
if (v_isSharedCheck_1836_ == 0)
{
v___x_1801_ = v___x_1798_;
v_isShared_1802_ = v_isSharedCheck_1836_;
goto v_resetjp_1800_;
}
else
{
lean_inc(v_a_1799_);
lean_dec(v___x_1798_);
v___x_1801_ = lean_box(0);
v_isShared_1802_ = v_isSharedCheck_1836_;
goto v_resetjp_1800_;
}
v_resetjp_1800_:
{
size_t v___x_1803_; size_t v___x_1804_; uint8_t v___x_1805_; 
v___x_1803_ = lean_ptr_addr(v_k_1789_);
v___x_1804_ = lean_ptr_addr(v_a_1799_);
v___x_1805_ = lean_usize_dec_eq(v___x_1803_, v___x_1804_);
if (v___x_1805_ == 0)
{
lean_object* v___x_1807_; uint8_t v_isShared_1808_; uint8_t v_isSharedCheck_1815_; 
v_isSharedCheck_1815_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1815_ == 0)
{
lean_object* v_unused_1816_; lean_object* v_unused_1817_; 
v_unused_1816_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1816_);
v_unused_1817_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1817_);
v___x_1807_ = v_code_1741_;
v_isShared_1808_ = v_isSharedCheck_1815_;
goto v_resetjp_1806_;
}
else
{
lean_dec(v_code_1741_);
v___x_1807_ = lean_box(0);
v_isShared_1808_ = v_isSharedCheck_1815_;
goto v_resetjp_1806_;
}
v_resetjp_1806_:
{
lean_object* v___x_1810_; 
if (v_isShared_1808_ == 0)
{
lean_ctor_set(v___x_1807_, 1, v_a_1799_);
lean_ctor_set(v___x_1807_, 0, v_a_1797_);
v___x_1810_ = v___x_1807_;
goto v_reusejp_1809_;
}
else
{
lean_object* v_reuseFailAlloc_1814_; 
v_reuseFailAlloc_1814_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1814_, 0, v_a_1797_);
lean_ctor_set(v_reuseFailAlloc_1814_, 1, v_a_1799_);
v___x_1810_ = v_reuseFailAlloc_1814_;
goto v_reusejp_1809_;
}
v_reusejp_1809_:
{
lean_object* v___x_1812_; 
if (v_isShared_1802_ == 0)
{
lean_ctor_set(v___x_1801_, 0, v___x_1810_);
v___x_1812_ = v___x_1801_;
goto v_reusejp_1811_;
}
else
{
lean_object* v_reuseFailAlloc_1813_; 
v_reuseFailAlloc_1813_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1813_, 0, v___x_1810_);
v___x_1812_ = v_reuseFailAlloc_1813_;
goto v_reusejp_1811_;
}
v_reusejp_1811_:
{
return v___x_1812_;
}
}
}
}
else
{
size_t v___x_1818_; size_t v___x_1819_; uint8_t v___x_1820_; 
v___x_1818_ = lean_ptr_addr(v_decl_1788_);
v___x_1819_ = lean_ptr_addr(v_a_1797_);
v___x_1820_ = lean_usize_dec_eq(v___x_1818_, v___x_1819_);
if (v___x_1820_ == 0)
{
lean_object* v___x_1822_; uint8_t v_isShared_1823_; uint8_t v_isSharedCheck_1830_; 
v_isSharedCheck_1830_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1830_ == 0)
{
lean_object* v_unused_1831_; lean_object* v_unused_1832_; 
v_unused_1831_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1831_);
v_unused_1832_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1832_);
v___x_1822_ = v_code_1741_;
v_isShared_1823_ = v_isSharedCheck_1830_;
goto v_resetjp_1821_;
}
else
{
lean_dec(v_code_1741_);
v___x_1822_ = lean_box(0);
v_isShared_1823_ = v_isSharedCheck_1830_;
goto v_resetjp_1821_;
}
v_resetjp_1821_:
{
lean_object* v___x_1825_; 
if (v_isShared_1823_ == 0)
{
lean_ctor_set(v___x_1822_, 1, v_a_1799_);
lean_ctor_set(v___x_1822_, 0, v_a_1797_);
v___x_1825_ = v___x_1822_;
goto v_reusejp_1824_;
}
else
{
lean_object* v_reuseFailAlloc_1829_; 
v_reuseFailAlloc_1829_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1829_, 0, v_a_1797_);
lean_ctor_set(v_reuseFailAlloc_1829_, 1, v_a_1799_);
v___x_1825_ = v_reuseFailAlloc_1829_;
goto v_reusejp_1824_;
}
v_reusejp_1824_:
{
lean_object* v___x_1827_; 
if (v_isShared_1802_ == 0)
{
lean_ctor_set(v___x_1801_, 0, v___x_1825_);
v___x_1827_ = v___x_1801_;
goto v_reusejp_1826_;
}
else
{
lean_object* v_reuseFailAlloc_1828_; 
v_reuseFailAlloc_1828_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1828_, 0, v___x_1825_);
v___x_1827_ = v_reuseFailAlloc_1828_;
goto v_reusejp_1826_;
}
v_reusejp_1826_:
{
return v___x_1827_;
}
}
}
}
else
{
lean_object* v___x_1834_; 
lean_dec(v_a_1799_);
lean_dec(v_a_1797_);
if (v_isShared_1802_ == 0)
{
lean_ctor_set(v___x_1801_, 0, v_code_1741_);
v___x_1834_ = v___x_1801_;
goto v_reusejp_1833_;
}
else
{
lean_object* v_reuseFailAlloc_1835_; 
v_reuseFailAlloc_1835_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1835_, 0, v_code_1741_);
v___x_1834_ = v_reuseFailAlloc_1835_;
goto v_reusejp_1833_;
}
v_reusejp_1833_:
{
return v___x_1834_;
}
}
}
}
}
else
{
lean_dec(v_a_1797_);
lean_dec_ref_known(v_code_1741_, 2);
return v___x_1798_;
}
}
else
{
lean_object* v_a_1837_; lean_object* v___x_1839_; uint8_t v_isShared_1840_; uint8_t v_isSharedCheck_1844_; 
lean_dec_ref_known(v_code_1741_, 2);
v_a_1837_ = lean_ctor_get(v___x_1796_, 0);
v_isSharedCheck_1844_ = !lean_is_exclusive(v___x_1796_);
if (v_isSharedCheck_1844_ == 0)
{
v___x_1839_ = v___x_1796_;
v_isShared_1840_ = v_isSharedCheck_1844_;
goto v_resetjp_1838_;
}
else
{
lean_inc(v_a_1837_);
lean_dec(v___x_1796_);
v___x_1839_ = lean_box(0);
v_isShared_1840_ = v_isSharedCheck_1844_;
goto v_resetjp_1838_;
}
v_resetjp_1838_:
{
lean_object* v___x_1842_; 
if (v_isShared_1840_ == 0)
{
v___x_1842_ = v___x_1839_;
goto v_reusejp_1841_;
}
else
{
lean_object* v_reuseFailAlloc_1843_; 
v_reuseFailAlloc_1843_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1843_, 0, v_a_1837_);
v___x_1842_ = v_reuseFailAlloc_1843_;
goto v_reusejp_1841_;
}
v_reusejp_1841_:
{
return v___x_1842_;
}
}
}
}
else
{
lean_dec_ref_known(v_code_1741_, 2);
return v___x_1794_;
}
}
case 2:
{
lean_object* v_decl_1845_; lean_object* v_k_1846_; lean_object* v_fvarId_1847_; lean_object* v_params_1848_; lean_object* v_type_1849_; lean_object* v_value_1850_; uint8_t v___x_1851_; uint8_t v___x_1852_; 
v_decl_1845_ = lean_ctor_get(v_code_1741_, 0);
v_k_1846_ = lean_ctor_get(v_code_1741_, 1);
v_fvarId_1847_ = lean_ctor_get(v_decl_1845_, 0);
v_params_1848_ = lean_ctor_get(v_decl_1845_, 2);
v_type_1849_ = lean_ctor_get(v_decl_1845_, 3);
v_value_1850_ = lean_ctor_get(v_decl_1845_, 4);
v___x_1851_ = 0;
v___x_1852_ = l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(v_jps_1740_, v_fvarId_1847_);
if (v___x_1852_ == 0)
{
lean_object* v___x_1853_; 
lean_inc_ref(v_value_1850_);
v___x_1853_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1740_, v_value_1850_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1853_) == 0)
{
lean_object* v_a_1854_; lean_object* v___x_1855_; 
v_a_1854_ = lean_ctor_get(v___x_1853_, 0);
lean_inc(v_a_1854_);
lean_dec_ref_known(v___x_1853_, 1);
lean_inc_ref(v_params_1848_);
lean_inc_ref(v_type_1849_);
lean_inc_ref(v_decl_1845_);
v___x_1855_ = l___private_Lean_Compiler_LCNF_CompilerM_0__Lean_Compiler_LCNF_updateFunDeclImp___redArg(v___x_1851_, v_decl_1845_, v_type_1849_, v_params_1848_, v_a_1854_, v_a_1743_);
if (lean_obj_tag(v___x_1855_) == 0)
{
lean_object* v_a_1856_; lean_object* v___x_1857_; 
v_a_1856_ = lean_ctor_get(v___x_1855_, 0);
lean_inc(v_a_1856_);
lean_dec_ref_known(v___x_1855_, 1);
lean_inc_ref(v_k_1846_);
v___x_1857_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1740_, v_k_1846_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1857_) == 0)
{
lean_object* v_a_1858_; lean_object* v___x_1860_; uint8_t v_isShared_1861_; uint8_t v_isSharedCheck_1895_; 
v_a_1858_ = lean_ctor_get(v___x_1857_, 0);
v_isSharedCheck_1895_ = !lean_is_exclusive(v___x_1857_);
if (v_isSharedCheck_1895_ == 0)
{
v___x_1860_ = v___x_1857_;
v_isShared_1861_ = v_isSharedCheck_1895_;
goto v_resetjp_1859_;
}
else
{
lean_inc(v_a_1858_);
lean_dec(v___x_1857_);
v___x_1860_ = lean_box(0);
v_isShared_1861_ = v_isSharedCheck_1895_;
goto v_resetjp_1859_;
}
v_resetjp_1859_:
{
size_t v___x_1862_; size_t v___x_1863_; uint8_t v___x_1864_; 
v___x_1862_ = lean_ptr_addr(v_k_1846_);
v___x_1863_ = lean_ptr_addr(v_a_1858_);
v___x_1864_ = lean_usize_dec_eq(v___x_1862_, v___x_1863_);
if (v___x_1864_ == 0)
{
lean_object* v___x_1866_; uint8_t v_isShared_1867_; uint8_t v_isSharedCheck_1874_; 
v_isSharedCheck_1874_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1874_ == 0)
{
lean_object* v_unused_1875_; lean_object* v_unused_1876_; 
v_unused_1875_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1875_);
v_unused_1876_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1876_);
v___x_1866_ = v_code_1741_;
v_isShared_1867_ = v_isSharedCheck_1874_;
goto v_resetjp_1865_;
}
else
{
lean_dec(v_code_1741_);
v___x_1866_ = lean_box(0);
v_isShared_1867_ = v_isSharedCheck_1874_;
goto v_resetjp_1865_;
}
v_resetjp_1865_:
{
lean_object* v___x_1869_; 
if (v_isShared_1867_ == 0)
{
lean_ctor_set(v___x_1866_, 1, v_a_1858_);
lean_ctor_set(v___x_1866_, 0, v_a_1856_);
v___x_1869_ = v___x_1866_;
goto v_reusejp_1868_;
}
else
{
lean_object* v_reuseFailAlloc_1873_; 
v_reuseFailAlloc_1873_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1873_, 0, v_a_1856_);
lean_ctor_set(v_reuseFailAlloc_1873_, 1, v_a_1858_);
v___x_1869_ = v_reuseFailAlloc_1873_;
goto v_reusejp_1868_;
}
v_reusejp_1868_:
{
lean_object* v___x_1871_; 
if (v_isShared_1861_ == 0)
{
lean_ctor_set(v___x_1860_, 0, v___x_1869_);
v___x_1871_ = v___x_1860_;
goto v_reusejp_1870_;
}
else
{
lean_object* v_reuseFailAlloc_1872_; 
v_reuseFailAlloc_1872_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1872_, 0, v___x_1869_);
v___x_1871_ = v_reuseFailAlloc_1872_;
goto v_reusejp_1870_;
}
v_reusejp_1870_:
{
return v___x_1871_;
}
}
}
}
else
{
size_t v___x_1877_; size_t v___x_1878_; uint8_t v___x_1879_; 
v___x_1877_ = lean_ptr_addr(v_decl_1845_);
v___x_1878_ = lean_ptr_addr(v_a_1856_);
v___x_1879_ = lean_usize_dec_eq(v___x_1877_, v___x_1878_);
if (v___x_1879_ == 0)
{
lean_object* v___x_1881_; uint8_t v_isShared_1882_; uint8_t v_isSharedCheck_1889_; 
v_isSharedCheck_1889_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1889_ == 0)
{
lean_object* v_unused_1890_; lean_object* v_unused_1891_; 
v_unused_1890_ = lean_ctor_get(v_code_1741_, 1);
lean_dec(v_unused_1890_);
v_unused_1891_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1891_);
v___x_1881_ = v_code_1741_;
v_isShared_1882_ = v_isSharedCheck_1889_;
goto v_resetjp_1880_;
}
else
{
lean_dec(v_code_1741_);
v___x_1881_ = lean_box(0);
v_isShared_1882_ = v_isSharedCheck_1889_;
goto v_resetjp_1880_;
}
v_resetjp_1880_:
{
lean_object* v___x_1884_; 
if (v_isShared_1882_ == 0)
{
lean_ctor_set(v___x_1881_, 1, v_a_1858_);
lean_ctor_set(v___x_1881_, 0, v_a_1856_);
v___x_1884_ = v___x_1881_;
goto v_reusejp_1883_;
}
else
{
lean_object* v_reuseFailAlloc_1888_; 
v_reuseFailAlloc_1888_ = lean_alloc_ctor(2, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1888_, 0, v_a_1856_);
lean_ctor_set(v_reuseFailAlloc_1888_, 1, v_a_1858_);
v___x_1884_ = v_reuseFailAlloc_1888_;
goto v_reusejp_1883_;
}
v_reusejp_1883_:
{
lean_object* v___x_1886_; 
if (v_isShared_1861_ == 0)
{
lean_ctor_set(v___x_1860_, 0, v___x_1884_);
v___x_1886_ = v___x_1860_;
goto v_reusejp_1885_;
}
else
{
lean_object* v_reuseFailAlloc_1887_; 
v_reuseFailAlloc_1887_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1887_, 0, v___x_1884_);
v___x_1886_ = v_reuseFailAlloc_1887_;
goto v_reusejp_1885_;
}
v_reusejp_1885_:
{
return v___x_1886_;
}
}
}
}
else
{
lean_object* v___x_1893_; 
lean_dec(v_a_1858_);
lean_dec(v_a_1856_);
if (v_isShared_1861_ == 0)
{
lean_ctor_set(v___x_1860_, 0, v_code_1741_);
v___x_1893_ = v___x_1860_;
goto v_reusejp_1892_;
}
else
{
lean_object* v_reuseFailAlloc_1894_; 
v_reuseFailAlloc_1894_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1894_, 0, v_code_1741_);
v___x_1893_ = v_reuseFailAlloc_1894_;
goto v_reusejp_1892_;
}
v_reusejp_1892_:
{
return v___x_1893_;
}
}
}
}
}
else
{
lean_dec(v_a_1856_);
lean_dec_ref_known(v_code_1741_, 2);
return v___x_1857_;
}
}
else
{
lean_object* v_a_1896_; lean_object* v___x_1898_; uint8_t v_isShared_1899_; uint8_t v_isSharedCheck_1903_; 
lean_dec_ref_known(v_code_1741_, 2);
v_a_1896_ = lean_ctor_get(v___x_1855_, 0);
v_isSharedCheck_1903_ = !lean_is_exclusive(v___x_1855_);
if (v_isSharedCheck_1903_ == 0)
{
v___x_1898_ = v___x_1855_;
v_isShared_1899_ = v_isSharedCheck_1903_;
goto v_resetjp_1897_;
}
else
{
lean_inc(v_a_1896_);
lean_dec(v___x_1855_);
v___x_1898_ = lean_box(0);
v_isShared_1899_ = v_isSharedCheck_1903_;
goto v_resetjp_1897_;
}
v_resetjp_1897_:
{
lean_object* v___x_1901_; 
if (v_isShared_1899_ == 0)
{
v___x_1901_ = v___x_1898_;
goto v_reusejp_1900_;
}
else
{
lean_object* v_reuseFailAlloc_1902_; 
v_reuseFailAlloc_1902_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1902_, 0, v_a_1896_);
v___x_1901_ = v_reuseFailAlloc_1902_;
goto v_reusejp_1900_;
}
v_reusejp_1900_:
{
return v___x_1901_;
}
}
}
}
else
{
lean_dec_ref_known(v_code_1741_, 2);
return v___x_1853_;
}
}
else
{
lean_object* v___x_1904_; 
lean_inc_ref(v_k_1846_);
lean_inc_ref(v_decl_1845_);
lean_dec_ref_known(v_code_1741_, 2);
v___x_1904_ = l_Lean_Compiler_LCNF_eraseFunDecl___redArg(v___x_1851_, v_decl_1845_, v___x_1852_, v_a_1743_);
lean_dec_ref(v_decl_1845_);
if (lean_obj_tag(v___x_1904_) == 0)
{
lean_dec_ref_known(v___x_1904_, 1);
v_code_1741_ = v_k_1846_;
goto _start;
}
else
{
lean_object* v_a_1906_; lean_object* v___x_1908_; uint8_t v_isShared_1909_; uint8_t v_isSharedCheck_1913_; 
lean_dec_ref(v_k_1846_);
v_a_1906_ = lean_ctor_get(v___x_1904_, 0);
v_isSharedCheck_1913_ = !lean_is_exclusive(v___x_1904_);
if (v_isSharedCheck_1913_ == 0)
{
v___x_1908_ = v___x_1904_;
v_isShared_1909_ = v_isSharedCheck_1913_;
goto v_resetjp_1907_;
}
else
{
lean_inc(v_a_1906_);
lean_dec(v___x_1904_);
v___x_1908_ = lean_box(0);
v_isShared_1909_ = v_isSharedCheck_1913_;
goto v_resetjp_1907_;
}
v_resetjp_1907_:
{
lean_object* v___x_1911_; 
if (v_isShared_1909_ == 0)
{
v___x_1911_ = v___x_1908_;
goto v_reusejp_1910_;
}
else
{
lean_object* v_reuseFailAlloc_1912_; 
v_reuseFailAlloc_1912_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1912_, 0, v_a_1906_);
v___x_1911_ = v_reuseFailAlloc_1912_;
goto v_reusejp_1910_;
}
v_reusejp_1910_:
{
return v___x_1911_;
}
}
}
}
}
case 3:
{
lean_object* v_fvarId_1914_; lean_object* v_args_1915_; lean_object* v___x_1916_; lean_object* v___x_1917_; uint8_t v___x_1918_; 
v_fvarId_1914_ = lean_ctor_get(v_code_1741_, 0);
v_args_1915_ = lean_ctor_get(v_code_1741_, 1);
v___x_1916_ = lean_array_get_size(v_args_1915_);
v___x_1917_ = lean_unsigned_to_nat(1u);
v___x_1918_ = lean_nat_dec_eq(v___x_1916_, v___x_1917_);
if (v___x_1918_ == 0)
{
lean_object* v___x_1919_; 
v___x_1919_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1919_, 0, v_code_1741_);
return v___x_1919_;
}
else
{
lean_object* v___x_1920_; lean_object* v___x_1921_; 
v___x_1920_ = lean_unsigned_to_nat(0u);
v___x_1921_ = lean_array_fget(v_args_1915_, v___x_1920_);
if (lean_obj_tag(v___x_1921_) == 1)
{
lean_object* v_fvarId_1922_; lean_object* v___x_1924_; uint8_t v_isShared_1925_; uint8_t v_isSharedCheck_1934_; 
v_fvarId_1922_ = lean_ctor_get(v___x_1921_, 0);
v_isSharedCheck_1934_ = !lean_is_exclusive(v___x_1921_);
if (v_isSharedCheck_1934_ == 0)
{
v___x_1924_ = v___x_1921_;
v_isShared_1925_ = v_isSharedCheck_1934_;
goto v_resetjp_1923_;
}
else
{
lean_inc(v_fvarId_1922_);
lean_dec(v___x_1921_);
v___x_1924_ = lean_box(0);
v_isShared_1925_ = v_isSharedCheck_1934_;
goto v_resetjp_1923_;
}
v_resetjp_1923_:
{
uint8_t v___x_1926_; 
v___x_1926_ = l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(v_jps_1740_, v_fvarId_1914_);
if (v___x_1926_ == 0)
{
lean_object* v___x_1928_; 
lean_dec(v_fvarId_1922_);
if (v_isShared_1925_ == 0)
{
lean_ctor_set_tag(v___x_1924_, 0);
lean_ctor_set(v___x_1924_, 0, v_code_1741_);
v___x_1928_ = v___x_1924_;
goto v_reusejp_1927_;
}
else
{
lean_object* v_reuseFailAlloc_1929_; 
v_reuseFailAlloc_1929_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1929_, 0, v_code_1741_);
v___x_1928_ = v_reuseFailAlloc_1929_;
goto v_reusejp_1927_;
}
v_reusejp_1927_:
{
return v___x_1928_;
}
}
else
{
lean_object* v___x_1931_; 
lean_dec_ref_known(v_code_1741_, 2);
if (v_isShared_1925_ == 0)
{
lean_ctor_set_tag(v___x_1924_, 5);
v___x_1931_ = v___x_1924_;
goto v_reusejp_1930_;
}
else
{
lean_object* v_reuseFailAlloc_1933_; 
v_reuseFailAlloc_1933_ = lean_alloc_ctor(5, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1933_, 0, v_fvarId_1922_);
v___x_1931_ = v_reuseFailAlloc_1933_;
goto v_reusejp_1930_;
}
v_reusejp_1930_:
{
lean_object* v___x_1932_; 
v___x_1932_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1932_, 0, v___x_1931_);
return v___x_1932_;
}
}
}
}
else
{
lean_object* v___x_1935_; 
lean_dec(v___x_1921_);
v___x_1935_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1935_, 0, v_code_1741_);
return v___x_1935_;
}
}
}
case 4:
{
lean_object* v_cases_1936_; lean_object* v_typeName_1937_; lean_object* v_resultType_1938_; lean_object* v_discr_1939_; lean_object* v_alts_1940_; lean_object* v___x_1942_; uint8_t v_isShared_1943_; uint8_t v_isSharedCheck_1980_; 
v_cases_1936_ = lean_ctor_get(v_code_1741_, 0);
lean_inc_ref(v_cases_1936_);
v_typeName_1937_ = lean_ctor_get(v_cases_1936_, 0);
v_resultType_1938_ = lean_ctor_get(v_cases_1936_, 1);
v_discr_1939_ = lean_ctor_get(v_cases_1936_, 2);
v_alts_1940_ = lean_ctor_get(v_cases_1936_, 3);
v_isSharedCheck_1980_ = !lean_is_exclusive(v_cases_1936_);
if (v_isSharedCheck_1980_ == 0)
{
v___x_1942_ = v_cases_1936_;
v_isShared_1943_ = v_isSharedCheck_1980_;
goto v_resetjp_1941_;
}
else
{
lean_inc(v_alts_1940_);
lean_inc(v_discr_1939_);
lean_inc(v_resultType_1938_);
lean_inc(v_typeName_1937_);
lean_dec(v_cases_1936_);
v___x_1942_ = lean_box(0);
v_isShared_1943_ = v_isSharedCheck_1980_;
goto v_resetjp_1941_;
}
v_resetjp_1941_:
{
size_t v_sz_1944_; size_t v___x_1945_; lean_object* v___x_1946_; 
v_sz_1944_ = lean_array_size(v_alts_1940_);
v___x_1945_ = ((size_t)0ULL);
lean_inc_ref(v_alts_1940_);
v___x_1946_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1(v_jps_1740_, v_sz_1944_, v___x_1945_, v_alts_1940_, v_a_1742_, v_a_1743_, v_a_1744_, v_a_1745_);
if (lean_obj_tag(v___x_1946_) == 0)
{
lean_object* v_a_1947_; lean_object* v___x_1949_; uint8_t v_isShared_1950_; uint8_t v_isSharedCheck_1971_; 
v_a_1947_ = lean_ctor_get(v___x_1946_, 0);
v_isSharedCheck_1971_ = !lean_is_exclusive(v___x_1946_);
if (v_isSharedCheck_1971_ == 0)
{
v___x_1949_ = v___x_1946_;
v_isShared_1950_ = v_isSharedCheck_1971_;
goto v_resetjp_1948_;
}
else
{
lean_inc(v_a_1947_);
lean_dec(v___x_1946_);
v___x_1949_ = lean_box(0);
v_isShared_1950_ = v_isSharedCheck_1971_;
goto v_resetjp_1948_;
}
v_resetjp_1948_:
{
size_t v___x_1951_; size_t v___x_1952_; uint8_t v___x_1953_; 
v___x_1951_ = lean_ptr_addr(v_alts_1940_);
lean_dec_ref(v_alts_1940_);
v___x_1952_ = lean_ptr_addr(v_a_1947_);
v___x_1953_ = lean_usize_dec_eq(v___x_1951_, v___x_1952_);
if (v___x_1953_ == 0)
{
lean_object* v___x_1955_; uint8_t v_isShared_1956_; uint8_t v_isSharedCheck_1966_; 
v_isSharedCheck_1966_ = !lean_is_exclusive(v_code_1741_);
if (v_isSharedCheck_1966_ == 0)
{
lean_object* v_unused_1967_; 
v_unused_1967_ = lean_ctor_get(v_code_1741_, 0);
lean_dec(v_unused_1967_);
v___x_1955_ = v_code_1741_;
v_isShared_1956_ = v_isSharedCheck_1966_;
goto v_resetjp_1954_;
}
else
{
lean_dec(v_code_1741_);
v___x_1955_ = lean_box(0);
v_isShared_1956_ = v_isSharedCheck_1966_;
goto v_resetjp_1954_;
}
v_resetjp_1954_:
{
lean_object* v___x_1958_; 
if (v_isShared_1943_ == 0)
{
lean_ctor_set(v___x_1942_, 3, v_a_1947_);
v___x_1958_ = v___x_1942_;
goto v_reusejp_1957_;
}
else
{
lean_object* v_reuseFailAlloc_1965_; 
v_reuseFailAlloc_1965_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v_reuseFailAlloc_1965_, 0, v_typeName_1937_);
lean_ctor_set(v_reuseFailAlloc_1965_, 1, v_resultType_1938_);
lean_ctor_set(v_reuseFailAlloc_1965_, 2, v_discr_1939_);
lean_ctor_set(v_reuseFailAlloc_1965_, 3, v_a_1947_);
v___x_1958_ = v_reuseFailAlloc_1965_;
goto v_reusejp_1957_;
}
v_reusejp_1957_:
{
lean_object* v___x_1960_; 
if (v_isShared_1956_ == 0)
{
lean_ctor_set(v___x_1955_, 0, v___x_1958_);
v___x_1960_ = v___x_1955_;
goto v_reusejp_1959_;
}
else
{
lean_object* v_reuseFailAlloc_1964_; 
v_reuseFailAlloc_1964_ = lean_alloc_ctor(4, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1964_, 0, v___x_1958_);
v___x_1960_ = v_reuseFailAlloc_1964_;
goto v_reusejp_1959_;
}
v_reusejp_1959_:
{
lean_object* v___x_1962_; 
if (v_isShared_1950_ == 0)
{
lean_ctor_set(v___x_1949_, 0, v___x_1960_);
v___x_1962_ = v___x_1949_;
goto v_reusejp_1961_;
}
else
{
lean_object* v_reuseFailAlloc_1963_; 
v_reuseFailAlloc_1963_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1963_, 0, v___x_1960_);
v___x_1962_ = v_reuseFailAlloc_1963_;
goto v_reusejp_1961_;
}
v_reusejp_1961_:
{
return v___x_1962_;
}
}
}
}
}
else
{
lean_object* v___x_1969_; 
lean_dec(v_a_1947_);
lean_del_object(v___x_1942_);
lean_dec(v_discr_1939_);
lean_dec_ref(v_resultType_1938_);
lean_dec(v_typeName_1937_);
if (v_isShared_1950_ == 0)
{
lean_ctor_set(v___x_1949_, 0, v_code_1741_);
v___x_1969_ = v___x_1949_;
goto v_reusejp_1968_;
}
else
{
lean_object* v_reuseFailAlloc_1970_; 
v_reuseFailAlloc_1970_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1970_, 0, v_code_1741_);
v___x_1969_ = v_reuseFailAlloc_1970_;
goto v_reusejp_1968_;
}
v_reusejp_1968_:
{
return v___x_1969_;
}
}
}
}
else
{
lean_object* v_a_1972_; lean_object* v___x_1974_; uint8_t v_isShared_1975_; uint8_t v_isSharedCheck_1979_; 
lean_del_object(v___x_1942_);
lean_dec_ref(v_alts_1940_);
lean_dec(v_discr_1939_);
lean_dec_ref(v_resultType_1938_);
lean_dec(v_typeName_1937_);
lean_dec_ref_known(v_code_1741_, 1);
v_a_1972_ = lean_ctor_get(v___x_1946_, 0);
v_isSharedCheck_1979_ = !lean_is_exclusive(v___x_1946_);
if (v_isSharedCheck_1979_ == 0)
{
v___x_1974_ = v___x_1946_;
v_isShared_1975_ = v_isSharedCheck_1979_;
goto v_resetjp_1973_;
}
else
{
lean_inc(v_a_1972_);
lean_dec(v___x_1946_);
v___x_1974_ = lean_box(0);
v_isShared_1975_ = v_isSharedCheck_1979_;
goto v_resetjp_1973_;
}
v_resetjp_1973_:
{
lean_object* v___x_1977_; 
if (v_isShared_1975_ == 0)
{
v___x_1977_ = v___x_1974_;
goto v_reusejp_1976_;
}
else
{
lean_object* v_reuseFailAlloc_1978_; 
v_reuseFailAlloc_1978_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1978_, 0, v_a_1972_);
v___x_1977_ = v_reuseFailAlloc_1978_;
goto v_reusejp_1976_;
}
v_reusejp_1976_:
{
return v___x_1977_;
}
}
}
}
}
default: 
{
lean_object* v___x_1981_; 
v___x_1981_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1981_, 0, v_code_1741_);
return v___x_1981_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1(lean_object* v_jps_1982_, size_t v_sz_1983_, size_t v_i_1984_, lean_object* v_bs_1985_, lean_object* v___y_1986_, lean_object* v___y_1987_, lean_object* v___y_1988_, lean_object* v___y_1989_){
_start:
{
uint8_t v___x_1991_; 
v___x_1991_ = lean_usize_dec_lt(v_i_1984_, v_sz_1983_);
if (v___x_1991_ == 0)
{
lean_object* v___x_1992_; 
v___x_1992_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1992_, 0, v_bs_1985_);
return v___x_1992_;
}
else
{
lean_object* v_v_1993_; lean_object* v___x_1994_; lean_object* v_bs_x27_1995_; lean_object* v___y_1997_; 
v_v_1993_ = lean_array_uget(v_bs_1985_, v_i_1984_);
v___x_1994_ = lean_unsigned_to_nat(0u);
v_bs_x27_1995_ = lean_array_uset(v_bs_1985_, v_i_1984_, v___x_1994_);
switch(lean_obj_tag(v_v_1993_))
{
case 0:
{
lean_object* v_code_2013_; 
v_code_2013_ = lean_ctor_get(v_v_1993_, 2);
lean_inc_ref(v_code_2013_);
v___y_1997_ = v_code_2013_;
goto v___jp_1996_;
}
case 1:
{
lean_object* v_code_2014_; 
v_code_2014_ = lean_ctor_get(v_v_1993_, 1);
lean_inc_ref(v_code_2014_);
v___y_1997_ = v_code_2014_;
goto v___jp_1996_;
}
default: 
{
lean_object* v_code_2015_; 
v_code_2015_ = lean_ctor_get(v_v_1993_, 0);
lean_inc_ref(v_code_2015_);
v___y_1997_ = v_code_2015_;
goto v___jp_1996_;
}
}
v___jp_1996_:
{
lean_object* v___x_1998_; 
v___x_1998_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_1982_, v___y_1997_, v___y_1986_, v___y_1987_, v___y_1988_, v___y_1989_);
if (lean_obj_tag(v___x_1998_) == 0)
{
lean_object* v_a_1999_; lean_object* v___x_2000_; size_t v___x_2001_; size_t v___x_2002_; lean_object* v___x_2003_; 
v_a_1999_ = lean_ctor_get(v___x_1998_, 0);
lean_inc(v_a_1999_);
lean_dec_ref_known(v___x_1998_, 1);
v___x_2000_ = l___private_Lean_Compiler_LCNF_Basic_0__Lean_Compiler_LCNF_updateAltCodeImp___redArg(v_v_1993_, v_a_1999_);
v___x_2001_ = ((size_t)1ULL);
v___x_2002_ = lean_usize_add(v_i_1984_, v___x_2001_);
v___x_2003_ = lean_array_uset(v_bs_x27_1995_, v_i_1984_, v___x_2000_);
v_i_1984_ = v___x_2002_;
v_bs_1985_ = v___x_2003_;
goto _start;
}
else
{
lean_object* v_a_2005_; lean_object* v___x_2007_; uint8_t v_isShared_2008_; uint8_t v_isSharedCheck_2012_; 
lean_dec_ref(v_bs_x27_1995_);
lean_dec(v_v_1993_);
v_a_2005_ = lean_ctor_get(v___x_1998_, 0);
v_isSharedCheck_2012_ = !lean_is_exclusive(v___x_1998_);
if (v_isSharedCheck_2012_ == 0)
{
v___x_2007_ = v___x_1998_;
v_isShared_2008_ = v_isSharedCheck_2012_;
goto v_resetjp_2006_;
}
else
{
lean_inc(v_a_2005_);
lean_dec(v___x_1998_);
v___x_2007_ = lean_box(0);
v_isShared_2008_ = v_isSharedCheck_2012_;
goto v_resetjp_2006_;
}
v_resetjp_2006_:
{
lean_object* v___x_2010_; 
if (v_isShared_2008_ == 0)
{
v___x_2010_ = v___x_2007_;
goto v_reusejp_2009_;
}
else
{
lean_object* v_reuseFailAlloc_2011_; 
v_reuseFailAlloc_2011_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2011_, 0, v_a_2005_);
v___x_2010_ = v_reuseFailAlloc_2011_;
goto v_reusejp_2009_;
}
v_reusejp_2009_:
{
return v___x_2010_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1___boxed(lean_object* v_jps_2016_, lean_object* v_sz_2017_, lean_object* v_i_2018_, lean_object* v_bs_2019_, lean_object* v___y_2020_, lean_object* v___y_2021_, lean_object* v___y_2022_, lean_object* v___y_2023_, lean_object* v___y_2024_){
_start:
{
size_t v_sz_boxed_2025_; size_t v_i_boxed_2026_; lean_object* v_res_2027_; 
v_sz_boxed_2025_ = lean_unbox_usize(v_sz_2017_);
lean_dec(v_sz_2017_);
v_i_boxed_2026_ = lean_unbox_usize(v_i_2018_);
lean_dec(v_i_2018_);
v_res_2027_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__1(v_jps_2016_, v_sz_boxed_2025_, v_i_boxed_2026_, v_bs_2019_, v___y_2020_, v___y_2021_, v___y_2022_, v___y_2023_);
lean_dec(v___y_2023_);
lean_dec_ref(v___y_2022_);
lean_dec(v___y_2021_);
lean_dec_ref(v___y_2020_);
lean_dec_ref(v_jps_2016_);
return v_res_2027_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps___boxed(lean_object* v_jps_2028_, lean_object* v_code_2029_, lean_object* v_a_2030_, lean_object* v_a_2031_, lean_object* v_a_2032_, lean_object* v_a_2033_, lean_object* v_a_2034_){
_start:
{
lean_object* v_res_2035_; 
v_res_2035_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v_jps_2028_, v_code_2029_, v_a_2030_, v_a_2031_, v_a_2032_, v_a_2033_);
lean_dec(v_a_2033_);
lean_dec_ref(v_a_2032_);
lean_dec(v_a_2031_);
lean_dec_ref(v_a_2030_);
lean_dec_ref(v_jps_2028_);
return v_res_2035_;
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0(lean_object* v_00_u03b2_2036_, lean_object* v_m_2037_, lean_object* v_a_2038_){
_start:
{
uint8_t v___x_2039_; 
v___x_2039_ = l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___redArg(v_m_2037_, v_a_2038_);
return v___x_2039_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0___boxed(lean_object* v_00_u03b2_2040_, lean_object* v_m_2041_, lean_object* v_a_2042_){
_start:
{
uint8_t v_res_2043_; lean_object* v_r_2044_; 
v_res_2043_ = l_Std_DHashMap_Internal_Raw_u2080_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps_spec__0(v_00_u03b2_2040_, v_m_2041_, v_a_2042_);
lean_dec(v_a_2042_);
lean_dec_ref(v_m_2041_);
v_r_2044_ = lean_box(v_res_2043_);
return v_r_2044_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(lean_object* v_a_2045_, lean_object* v_x_2046_){
_start:
{
if (lean_obj_tag(v_x_2046_) == 0)
{
return v_x_2046_;
}
else
{
lean_object* v_key_2047_; lean_object* v_value_2048_; lean_object* v_tail_2049_; lean_object* v___x_2051_; uint8_t v_isShared_2052_; uint8_t v_isSharedCheck_2058_; 
v_key_2047_ = lean_ctor_get(v_x_2046_, 0);
v_value_2048_ = lean_ctor_get(v_x_2046_, 1);
v_tail_2049_ = lean_ctor_get(v_x_2046_, 2);
v_isSharedCheck_2058_ = !lean_is_exclusive(v_x_2046_);
if (v_isSharedCheck_2058_ == 0)
{
v___x_2051_ = v_x_2046_;
v_isShared_2052_ = v_isSharedCheck_2058_;
goto v_resetjp_2050_;
}
else
{
lean_inc(v_tail_2049_);
lean_inc(v_value_2048_);
lean_inc(v_key_2047_);
lean_dec(v_x_2046_);
v___x_2051_ = lean_box(0);
v_isShared_2052_ = v_isSharedCheck_2058_;
goto v_resetjp_2050_;
}
v_resetjp_2050_:
{
uint8_t v___x_2053_; 
v___x_2053_ = l_Lean_instBEqFVarId_beq(v_key_2047_, v_a_2045_);
if (v___x_2053_ == 0)
{
lean_object* v___x_2054_; lean_object* v___x_2056_; 
v___x_2054_ = l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(v_a_2045_, v_tail_2049_);
if (v_isShared_2052_ == 0)
{
lean_ctor_set(v___x_2051_, 2, v___x_2054_);
v___x_2056_ = v___x_2051_;
goto v_reusejp_2055_;
}
else
{
lean_object* v_reuseFailAlloc_2057_; 
v_reuseFailAlloc_2057_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_2057_, 0, v_key_2047_);
lean_ctor_set(v_reuseFailAlloc_2057_, 1, v_value_2048_);
lean_ctor_set(v_reuseFailAlloc_2057_, 2, v___x_2054_);
v___x_2056_ = v_reuseFailAlloc_2057_;
goto v_reusejp_2055_;
}
v_reusejp_2055_:
{
return v___x_2056_;
}
}
else
{
lean_del_object(v___x_2051_);
lean_dec(v_value_2048_);
lean_dec(v_key_2047_);
return v_tail_2049_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg___boxed(lean_object* v_a_2059_, lean_object* v_x_2060_){
_start:
{
lean_object* v_res_2061_; 
v_res_2061_ = l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(v_a_2059_, v_x_2060_);
lean_dec(v_a_2059_);
return v_res_2061_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg(lean_object* v_m_2062_, lean_object* v_a_2063_){
_start:
{
lean_object* v_size_2064_; lean_object* v_buckets_2065_; lean_object* v___x_2066_; uint64_t v___x_2067_; uint64_t v___x_2068_; uint64_t v___x_2069_; uint64_t v_fold_2070_; uint64_t v___x_2071_; uint64_t v___x_2072_; uint64_t v___x_2073_; size_t v___x_2074_; size_t v___x_2075_; size_t v___x_2076_; size_t v___x_2077_; size_t v___x_2078_; lean_object* v_bkt_2079_; uint8_t v___x_2080_; 
v_size_2064_ = lean_ctor_get(v_m_2062_, 0);
v_buckets_2065_ = lean_ctor_get(v_m_2062_, 1);
v___x_2066_ = lean_array_get_size(v_buckets_2065_);
v___x_2067_ = l_Lean_instHashableFVarId_hash(v_a_2063_);
v___x_2068_ = 32ULL;
v___x_2069_ = lean_uint64_shift_right(v___x_2067_, v___x_2068_);
v_fold_2070_ = lean_uint64_xor(v___x_2067_, v___x_2069_);
v___x_2071_ = 16ULL;
v___x_2072_ = lean_uint64_shift_right(v_fold_2070_, v___x_2071_);
v___x_2073_ = lean_uint64_xor(v_fold_2070_, v___x_2072_);
v___x_2074_ = lean_uint64_to_usize(v___x_2073_);
v___x_2075_ = lean_usize_of_nat(v___x_2066_);
v___x_2076_ = ((size_t)1ULL);
v___x_2077_ = lean_usize_sub(v___x_2075_, v___x_2076_);
v___x_2078_ = lean_usize_land(v___x_2074_, v___x_2077_);
v_bkt_2079_ = lean_array_uget_borrowed(v_buckets_2065_, v___x_2078_);
v___x_2080_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode_spec__2_spec__2___redArg(v_a_2063_, v_bkt_2079_);
if (v___x_2080_ == 0)
{
return v_m_2062_;
}
else
{
lean_object* v___x_2082_; uint8_t v_isShared_2083_; uint8_t v_isSharedCheck_2093_; 
lean_inc(v_bkt_2079_);
lean_inc_ref(v_buckets_2065_);
lean_inc(v_size_2064_);
v_isSharedCheck_2093_ = !lean_is_exclusive(v_m_2062_);
if (v_isSharedCheck_2093_ == 0)
{
lean_object* v_unused_2094_; lean_object* v_unused_2095_; 
v_unused_2094_ = lean_ctor_get(v_m_2062_, 1);
lean_dec(v_unused_2094_);
v_unused_2095_ = lean_ctor_get(v_m_2062_, 0);
lean_dec(v_unused_2095_);
v___x_2082_ = v_m_2062_;
v_isShared_2083_ = v_isSharedCheck_2093_;
goto v_resetjp_2081_;
}
else
{
lean_dec(v_m_2062_);
v___x_2082_ = lean_box(0);
v_isShared_2083_ = v_isSharedCheck_2093_;
goto v_resetjp_2081_;
}
v_resetjp_2081_:
{
lean_object* v___x_2084_; lean_object* v_buckets_x27_2085_; lean_object* v___x_2086_; lean_object* v___x_2087_; lean_object* v___x_2088_; lean_object* v___x_2089_; lean_object* v___x_2091_; 
v___x_2084_ = lean_box(0);
v_buckets_x27_2085_ = lean_array_uset(v_buckets_2065_, v___x_2078_, v___x_2084_);
v___x_2086_ = lean_unsigned_to_nat(1u);
v___x_2087_ = lean_nat_sub(v_size_2064_, v___x_2086_);
lean_dec(v_size_2064_);
v___x_2088_ = l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(v_a_2063_, v_bkt_2079_);
v___x_2089_ = lean_array_uset(v_buckets_x27_2085_, v___x_2078_, v___x_2088_);
if (v_isShared_2083_ == 0)
{
lean_ctor_set(v___x_2082_, 1, v___x_2089_);
lean_ctor_set(v___x_2082_, 0, v___x_2087_);
v___x_2091_ = v___x_2082_;
goto v_reusejp_2090_;
}
else
{
lean_object* v_reuseFailAlloc_2092_; 
v_reuseFailAlloc_2092_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2092_, 0, v___x_2087_);
lean_ctor_set(v_reuseFailAlloc_2092_, 1, v___x_2089_);
v___x_2091_ = v_reuseFailAlloc_2092_;
goto v_reusejp_2090_;
}
v_reusejp_2090_:
{
return v___x_2091_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg___boxed(lean_object* v_m_2096_, lean_object* v_a_2097_){
_start:
{
lean_object* v_res_2098_; 
v_res_2098_ = l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg(v_m_2096_, v_a_2097_);
lean_dec(v_a_2097_);
return v_res_2098_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1(lean_object* v_x_2099_, lean_object* v_x_2100_){
_start:
{
if (lean_obj_tag(v_x_2100_) == 0)
{
return v_x_2099_;
}
else
{
lean_object* v_key_2101_; lean_object* v_tail_2102_; lean_object* v___x_2103_; 
v_key_2101_ = lean_ctor_get(v_x_2100_, 0);
v_tail_2102_ = lean_ctor_get(v_x_2100_, 2);
v___x_2103_ = l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg(v_x_2099_, v_key_2101_);
v_x_2099_ = v___x_2103_;
v_x_2100_ = v_tail_2102_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1___boxed(lean_object* v_x_2105_, lean_object* v_x_2106_){
_start:
{
lean_object* v_res_2107_; 
v_res_2107_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1(v_x_2105_, v_x_2106_);
lean_dec(v_x_2106_);
return v_res_2107_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2(lean_object* v_as_2108_, size_t v_i_2109_, size_t v_stop_2110_, lean_object* v_b_2111_){
_start:
{
uint8_t v___x_2112_; 
v___x_2112_ = lean_usize_dec_eq(v_i_2109_, v_stop_2110_);
if (v___x_2112_ == 0)
{
lean_object* v___x_2113_; lean_object* v___x_2114_; size_t v___x_2115_; size_t v___x_2116_; 
v___x_2113_ = lean_array_uget_borrowed(v_as_2108_, v_i_2109_);
v___x_2114_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__1(v_b_2111_, v___x_2113_);
v___x_2115_ = ((size_t)1ULL);
v___x_2116_ = lean_usize_add(v_i_2109_, v___x_2115_);
v_i_2109_ = v___x_2116_;
v_b_2111_ = v___x_2114_;
goto _start;
}
else
{
return v_b_2111_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2___boxed(lean_object* v_as_2118_, lean_object* v_i_2119_, lean_object* v_stop_2120_, lean_object* v_b_2121_){
_start:
{
size_t v_i_boxed_2122_; size_t v_stop_boxed_2123_; lean_object* v_res_2124_; 
v_i_boxed_2122_ = lean_unbox_usize(v_i_2119_);
lean_dec(v_i_2119_);
v_stop_boxed_2123_ = lean_unbox_usize(v_stop_2120_);
lean_dec(v_stop_2120_);
v_res_2124_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2(v_as_2118_, v_i_boxed_2122_, v_stop_boxed_2123_, v_b_2121_);
lean_dec_ref(v_as_2118_);
return v_res_2124_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0(void){
_start:
{
lean_object* v___x_2125_; lean_object* v___x_2126_; lean_object* v___x_2127_; 
v___x_2125_ = lean_box(0);
v___x_2126_ = lean_unsigned_to_nat(16u);
v___x_2127_ = lean_mk_array(v___x_2126_, v___x_2125_);
return v___x_2127_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1(void){
_start:
{
lean_object* v___x_2128_; lean_object* v___x_2129_; lean_object* v___x_2130_; 
v___x_2128_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__0);
v___x_2129_ = lean_unsigned_to_nat(0u);
v___x_2130_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2130_, 0, v___x_2129_);
lean_ctor_set(v___x_2130_, 1, v___x_2128_);
return v___x_2130_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2(void){
_start:
{
lean_object* v___x_2131_; lean_object* v___x_2132_; lean_object* v___x_2133_; 
v___x_2131_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1);
v___x_2132_ = lean_box(1);
v___x_2133_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2133_, 0, v___x_2132_);
lean_ctor_set(v___x_2133_, 1, v___x_2131_);
return v___x_2133_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3(void){
_start:
{
lean_object* v___x_2134_; lean_object* v___x_2135_; 
v___x_2134_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__1);
v___x_2135_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2135_, 0, v___x_2134_);
lean_ctor_set(v___x_2135_, 1, v___x_2134_);
return v___x_2135_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers(lean_object* v_decl_2136_, lean_object* v_a_2137_, lean_object* v_a_2138_, lean_object* v_a_2139_, lean_object* v_a_2140_){
_start:
{
lean_object* v_value_2142_; 
v_value_2142_ = lean_ctor_get(v_decl_2136_, 1);
lean_inc_ref(v_value_2142_);
if (lean_obj_tag(v_value_2142_) == 0)
{
lean_object* v_toSignature_2143_; uint8_t v_recursive_2144_; lean_object* v_inlineAttr_x3f_2145_; lean_object* v_code_2146_; lean_object* v___x_2148_; uint8_t v_isShared_2149_; uint8_t v_isSharedCheck_2251_; 
v_toSignature_2143_ = lean_ctor_get(v_decl_2136_, 0);
v_recursive_2144_ = lean_ctor_get_uint8(v_decl_2136_, sizeof(void*)*3);
v_inlineAttr_x3f_2145_ = lean_ctor_get(v_decl_2136_, 2);
v_code_2146_ = lean_ctor_get(v_value_2142_, 0);
v_isSharedCheck_2251_ = !lean_is_exclusive(v_value_2142_);
if (v_isSharedCheck_2251_ == 0)
{
v___x_2148_ = v_value_2142_;
v_isShared_2149_ = v_isSharedCheck_2251_;
goto v_resetjp_2147_;
}
else
{
lean_inc(v_code_2146_);
lean_dec(v_value_2142_);
v___x_2148_ = lean_box(0);
v_isShared_2149_ = v_isSharedCheck_2251_;
goto v_resetjp_2147_;
}
v_resetjp_2147_:
{
lean_object* v___x_2150_; lean_object* v___x_2151_; lean_object* v___x_2152_; lean_object* v___x_2153_; 
v___x_2150_ = lean_unsigned_to_nat(0u);
v___x_2151_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2, &l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2_once, _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__2);
v___x_2152_ = lean_st_mk_ref(v___x_2151_);
v___x_2153_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_stripCode(v_code_2146_, v___x_2152_, v_a_2137_, v_a_2138_, v_a_2139_, v_a_2140_);
if (lean_obj_tag(v___x_2153_) == 0)
{
lean_object* v_a_2154_; lean_object* v___x_2156_; uint8_t v_isShared_2157_; uint8_t v_isSharedCheck_2242_; 
v_a_2154_ = lean_ctor_get(v___x_2153_, 0);
v_isSharedCheck_2242_ = !lean_is_exclusive(v___x_2153_);
if (v_isSharedCheck_2242_ == 0)
{
v___x_2156_ = v___x_2153_;
v_isShared_2157_ = v_isSharedCheck_2242_;
goto v_resetjp_2155_;
}
else
{
lean_inc(v_a_2154_);
lean_dec(v___x_2153_);
v___x_2156_ = lean_box(0);
v_isShared_2157_ = v_isSharedCheck_2242_;
goto v_resetjp_2155_;
}
v_resetjp_2155_:
{
lean_object* v___x_2158_; lean_object* v_subst_2159_; lean_object* v_size_2160_; uint8_t v___x_2161_; 
v___x_2158_ = lean_st_ref_get(v___x_2152_);
lean_dec(v___x_2152_);
v_subst_2159_ = lean_ctor_get(v___x_2158_, 1);
lean_inc_ref(v_subst_2159_);
lean_dec(v___x_2158_);
v_size_2160_ = lean_ctor_get(v_subst_2159_, 0);
v___x_2161_ = lean_nat_dec_eq(v_size_2160_, v___x_2150_);
if (v___x_2161_ == 0)
{
lean_object* v___x_2163_; uint8_t v_isShared_2164_; uint8_t v_isSharedCheck_2235_; 
lean_inc(v_inlineAttr_x3f_2145_);
lean_inc_ref(v_toSignature_2143_);
lean_del_object(v___x_2156_);
v_isSharedCheck_2235_ = !lean_is_exclusive(v_decl_2136_);
if (v_isSharedCheck_2235_ == 0)
{
lean_object* v_unused_2236_; lean_object* v_unused_2237_; lean_object* v_unused_2238_; 
v_unused_2236_ = lean_ctor_get(v_decl_2136_, 2);
lean_dec(v_unused_2236_);
v_unused_2237_ = lean_ctor_get(v_decl_2136_, 1);
lean_dec(v_unused_2237_);
v_unused_2238_ = lean_ctor_get(v_decl_2136_, 0);
lean_dec(v_unused_2238_);
v___x_2163_ = v_decl_2136_;
v_isShared_2164_ = v_isSharedCheck_2235_;
goto v_resetjp_2162_;
}
else
{
lean_dec(v_decl_2136_);
v___x_2163_ = lean_box(0);
v_isShared_2164_ = v_isSharedCheck_2235_;
goto v_resetjp_2162_;
}
v_resetjp_2162_:
{
uint8_t v___x_2165_; lean_object* v___x_2166_; 
v___x_2165_ = 0;
v___x_2166_ = l_Lean_Compiler_LCNF_replaceFVars(v___x_2165_, v_a_2154_, v_subst_2159_, v___x_2161_, v_a_2137_, v_a_2138_, v_a_2139_, v_a_2140_);
lean_dec_ref(v_subst_2159_);
if (lean_obj_tag(v___x_2166_) == 0)
{
lean_object* v_a_2167_; lean_object* v___x_2169_; 
v_a_2167_ = lean_ctor_get(v___x_2166_, 0);
lean_inc(v_a_2167_);
lean_dec_ref_known(v___x_2166_, 1);
if (v_isShared_2149_ == 0)
{
lean_ctor_set(v___x_2148_, 0, v_a_2167_);
v___x_2169_ = v___x_2148_;
goto v_reusejp_2168_;
}
else
{
lean_object* v_reuseFailAlloc_2226_; 
v_reuseFailAlloc_2226_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2226_, 0, v_a_2167_);
v___x_2169_ = v_reuseFailAlloc_2226_;
goto v_reusejp_2168_;
}
v_reusejp_2168_:
{
lean_object* v___x_2171_; 
if (v_isShared_2164_ == 0)
{
lean_ctor_set(v___x_2163_, 1, v___x_2169_);
v___x_2171_ = v___x_2163_;
goto v_reusejp_2170_;
}
else
{
lean_object* v_reuseFailAlloc_2225_; 
v_reuseFailAlloc_2225_ = lean_alloc_ctor(0, 3, 1);
lean_ctor_set(v_reuseFailAlloc_2225_, 0, v_toSignature_2143_);
lean_ctor_set(v_reuseFailAlloc_2225_, 1, v___x_2169_);
lean_ctor_set(v_reuseFailAlloc_2225_, 2, v_inlineAttr_x3f_2145_);
lean_ctor_set_uint8(v_reuseFailAlloc_2225_, sizeof(void*)*3, v_recursive_2144_);
v___x_2171_ = v_reuseFailAlloc_2225_;
goto v_reusejp_2170_;
}
v_reusejp_2170_:
{
lean_object* v___x_2172_; 
v___x_2172_ = l_Lean_Compiler_LCNF_Decl_elimDeadVars(v___x_2165_, v___x_2171_, v_a_2137_, v_a_2138_, v_a_2139_, v_a_2140_);
if (lean_obj_tag(v___x_2172_) == 0)
{
lean_object* v_a_2173_; lean_object* v_value_2174_; 
v_a_2173_ = lean_ctor_get(v___x_2172_, 0);
lean_inc(v_a_2173_);
v_value_2174_ = lean_ctor_get(v_a_2173_, 1);
lean_inc_ref(v_value_2174_);
if (lean_obj_tag(v_value_2174_) == 0)
{
lean_object* v_toSignature_2175_; uint8_t v_recursive_2176_; lean_object* v_inlineAttr_x3f_2177_; lean_object* v___x_2179_; uint8_t v_isShared_2180_; uint8_t v_isSharedCheck_2223_; 
v_toSignature_2175_ = lean_ctor_get(v_a_2173_, 0);
v_recursive_2176_ = lean_ctor_get_uint8(v_a_2173_, sizeof(void*)*3);
v_inlineAttr_x3f_2177_ = lean_ctor_get(v_a_2173_, 2);
v_isSharedCheck_2223_ = !lean_is_exclusive(v_a_2173_);
if (v_isSharedCheck_2223_ == 0)
{
lean_object* v_unused_2224_; 
v_unused_2224_ = lean_ctor_get(v_a_2173_, 1);
lean_dec(v_unused_2224_);
v___x_2179_ = v_a_2173_;
v_isShared_2180_ = v_isSharedCheck_2223_;
goto v_resetjp_2178_;
}
else
{
lean_inc(v_inlineAttr_x3f_2177_);
lean_inc(v_toSignature_2175_);
lean_dec(v_a_2173_);
v___x_2179_ = lean_box(0);
v_isShared_2180_ = v_isSharedCheck_2223_;
goto v_resetjp_2178_;
}
v_resetjp_2178_:
{
lean_object* v_code_2181_; lean_object* v___x_2183_; uint8_t v_isShared_2184_; uint8_t v_isSharedCheck_2222_; 
v_code_2181_ = lean_ctor_get(v_value_2174_, 0);
v_isSharedCheck_2222_ = !lean_is_exclusive(v_value_2174_);
if (v_isSharedCheck_2222_ == 0)
{
v___x_2183_ = v_value_2174_;
v_isShared_2184_ = v_isSharedCheck_2222_;
goto v_resetjp_2182_;
}
else
{
lean_inc(v_code_2181_);
lean_dec(v_value_2174_);
v___x_2183_ = lean_box(0);
v_isShared_2184_ = v_isSharedCheck_2222_;
goto v_resetjp_2182_;
}
v_resetjp_2182_:
{
lean_object* v___y_2186_; lean_object* v___x_2212_; lean_object* v___x_2213_; lean_object* v_snd_2214_; lean_object* v_fst_2215_; lean_object* v_buckets_2216_; lean_object* v___x_2217_; uint8_t v___x_2218_; 
v___x_2212_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___closed__3);
lean_inc_ref(v_code_2181_);
v___x_2213_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_returnJps(v_code_2181_, v___x_2212_);
v_snd_2214_ = lean_ctor_get(v___x_2213_, 1);
lean_inc(v_snd_2214_);
v_fst_2215_ = lean_ctor_get(v___x_2213_, 0);
lean_inc(v_fst_2215_);
lean_dec_ref(v___x_2213_);
v_buckets_2216_ = lean_ctor_get(v_snd_2214_, 1);
lean_inc_ref(v_buckets_2216_);
lean_dec(v_snd_2214_);
v___x_2217_ = lean_array_get_size(v_buckets_2216_);
v___x_2218_ = lean_nat_dec_lt(v___x_2150_, v___x_2217_);
if (v___x_2218_ == 0)
{
lean_dec_ref(v_buckets_2216_);
v___y_2186_ = v_fst_2215_;
goto v___jp_2185_;
}
else
{
size_t v___x_2219_; size_t v___x_2220_; lean_object* v___x_2221_; 
v___x_2219_ = ((size_t)0ULL);
v___x_2220_ = lean_usize_of_nat(v___x_2217_);
v___x_2221_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__2(v_buckets_2216_, v___x_2219_, v___x_2220_, v_fst_2215_);
lean_dec_ref(v_buckets_2216_);
v___y_2186_ = v___x_2221_;
goto v___jp_2185_;
}
v___jp_2185_:
{
lean_object* v_size_2187_; uint8_t v___x_2188_; 
v_size_2187_ = lean_ctor_get(v___y_2186_, 0);
v___x_2188_ = lean_nat_dec_eq(v_size_2187_, v___x_2150_);
if (v___x_2188_ == 0)
{
lean_object* v___x_2189_; 
lean_dec_ref_known(v___x_2172_, 1);
v___x_2189_ = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_inlineReturnJps(v___y_2186_, v_code_2181_, v_a_2137_, v_a_2138_, v_a_2139_, v_a_2140_);
lean_dec_ref(v___y_2186_);
if (lean_obj_tag(v___x_2189_) == 0)
{
lean_object* v_a_2190_; lean_object* v___x_2192_; uint8_t v_isShared_2193_; uint8_t v_isSharedCheck_2203_; 
v_a_2190_ = lean_ctor_get(v___x_2189_, 0);
v_isSharedCheck_2203_ = !lean_is_exclusive(v___x_2189_);
if (v_isSharedCheck_2203_ == 0)
{
v___x_2192_ = v___x_2189_;
v_isShared_2193_ = v_isSharedCheck_2203_;
goto v_resetjp_2191_;
}
else
{
lean_inc(v_a_2190_);
lean_dec(v___x_2189_);
v___x_2192_ = lean_box(0);
v_isShared_2193_ = v_isSharedCheck_2203_;
goto v_resetjp_2191_;
}
v_resetjp_2191_:
{
lean_object* v___x_2195_; 
if (v_isShared_2184_ == 0)
{
lean_ctor_set(v___x_2183_, 0, v_a_2190_);
v___x_2195_ = v___x_2183_;
goto v_reusejp_2194_;
}
else
{
lean_object* v_reuseFailAlloc_2202_; 
v_reuseFailAlloc_2202_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2202_, 0, v_a_2190_);
v___x_2195_ = v_reuseFailAlloc_2202_;
goto v_reusejp_2194_;
}
v_reusejp_2194_:
{
lean_object* v___x_2197_; 
if (v_isShared_2180_ == 0)
{
lean_ctor_set(v___x_2179_, 1, v___x_2195_);
v___x_2197_ = v___x_2179_;
goto v_reusejp_2196_;
}
else
{
lean_object* v_reuseFailAlloc_2201_; 
v_reuseFailAlloc_2201_ = lean_alloc_ctor(0, 3, 1);
lean_ctor_set(v_reuseFailAlloc_2201_, 0, v_toSignature_2175_);
lean_ctor_set(v_reuseFailAlloc_2201_, 1, v___x_2195_);
lean_ctor_set(v_reuseFailAlloc_2201_, 2, v_inlineAttr_x3f_2177_);
lean_ctor_set_uint8(v_reuseFailAlloc_2201_, sizeof(void*)*3, v_recursive_2176_);
v___x_2197_ = v_reuseFailAlloc_2201_;
goto v_reusejp_2196_;
}
v_reusejp_2196_:
{
lean_object* v___x_2199_; 
if (v_isShared_2193_ == 0)
{
lean_ctor_set(v___x_2192_, 0, v___x_2197_);
v___x_2199_ = v___x_2192_;
goto v_reusejp_2198_;
}
else
{
lean_object* v_reuseFailAlloc_2200_; 
v_reuseFailAlloc_2200_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2200_, 0, v___x_2197_);
v___x_2199_ = v_reuseFailAlloc_2200_;
goto v_reusejp_2198_;
}
v_reusejp_2198_:
{
return v___x_2199_;
}
}
}
}
}
else
{
lean_object* v_a_2204_; lean_object* v___x_2206_; uint8_t v_isShared_2207_; uint8_t v_isSharedCheck_2211_; 
lean_del_object(v___x_2183_);
lean_del_object(v___x_2179_);
lean_dec(v_inlineAttr_x3f_2177_);
lean_dec_ref(v_toSignature_2175_);
v_a_2204_ = lean_ctor_get(v___x_2189_, 0);
v_isSharedCheck_2211_ = !lean_is_exclusive(v___x_2189_);
if (v_isSharedCheck_2211_ == 0)
{
v___x_2206_ = v___x_2189_;
v_isShared_2207_ = v_isSharedCheck_2211_;
goto v_resetjp_2205_;
}
else
{
lean_inc(v_a_2204_);
lean_dec(v___x_2189_);
v___x_2206_ = lean_box(0);
v_isShared_2207_ = v_isSharedCheck_2211_;
goto v_resetjp_2205_;
}
v_resetjp_2205_:
{
lean_object* v___x_2209_; 
if (v_isShared_2207_ == 0)
{
v___x_2209_ = v___x_2206_;
goto v_reusejp_2208_;
}
else
{
lean_object* v_reuseFailAlloc_2210_; 
v_reuseFailAlloc_2210_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2210_, 0, v_a_2204_);
v___x_2209_ = v_reuseFailAlloc_2210_;
goto v_reusejp_2208_;
}
v_reusejp_2208_:
{
return v___x_2209_;
}
}
}
}
else
{
lean_dec_ref(v___y_2186_);
lean_del_object(v___x_2183_);
lean_dec_ref(v_code_2181_);
lean_del_object(v___x_2179_);
lean_dec(v_inlineAttr_x3f_2177_);
lean_dec_ref(v_toSignature_2175_);
return v___x_2172_;
}
}
}
}
}
else
{
lean_dec_ref(v_value_2174_);
lean_dec(v_a_2173_);
return v___x_2172_;
}
}
else
{
return v___x_2172_;
}
}
}
}
else
{
lean_object* v_a_2227_; lean_object* v___x_2229_; uint8_t v_isShared_2230_; uint8_t v_isSharedCheck_2234_; 
lean_del_object(v___x_2163_);
lean_del_object(v___x_2148_);
lean_dec(v_inlineAttr_x3f_2145_);
lean_dec_ref(v_toSignature_2143_);
v_a_2227_ = lean_ctor_get(v___x_2166_, 0);
v_isSharedCheck_2234_ = !lean_is_exclusive(v___x_2166_);
if (v_isSharedCheck_2234_ == 0)
{
v___x_2229_ = v___x_2166_;
v_isShared_2230_ = v_isSharedCheck_2234_;
goto v_resetjp_2228_;
}
else
{
lean_inc(v_a_2227_);
lean_dec(v___x_2166_);
v___x_2229_ = lean_box(0);
v_isShared_2230_ = v_isSharedCheck_2234_;
goto v_resetjp_2228_;
}
v_resetjp_2228_:
{
lean_object* v___x_2232_; 
if (v_isShared_2230_ == 0)
{
v___x_2232_ = v___x_2229_;
goto v_reusejp_2231_;
}
else
{
lean_object* v_reuseFailAlloc_2233_; 
v_reuseFailAlloc_2233_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2233_, 0, v_a_2227_);
v___x_2232_ = v_reuseFailAlloc_2233_;
goto v_reusejp_2231_;
}
v_reusejp_2231_:
{
return v___x_2232_;
}
}
}
}
}
else
{
lean_object* v___x_2240_; 
lean_dec_ref(v_subst_2159_);
lean_dec(v_a_2154_);
lean_del_object(v___x_2148_);
if (v_isShared_2157_ == 0)
{
lean_ctor_set(v___x_2156_, 0, v_decl_2136_);
v___x_2240_ = v___x_2156_;
goto v_reusejp_2239_;
}
else
{
lean_object* v_reuseFailAlloc_2241_; 
v_reuseFailAlloc_2241_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2241_, 0, v_decl_2136_);
v___x_2240_ = v_reuseFailAlloc_2241_;
goto v_reusejp_2239_;
}
v_reusejp_2239_:
{
return v___x_2240_;
}
}
}
}
else
{
lean_object* v_a_2243_; lean_object* v___x_2245_; uint8_t v_isShared_2246_; uint8_t v_isSharedCheck_2250_; 
lean_dec(v___x_2152_);
lean_del_object(v___x_2148_);
lean_dec_ref(v_decl_2136_);
v_a_2243_ = lean_ctor_get(v___x_2153_, 0);
v_isSharedCheck_2250_ = !lean_is_exclusive(v___x_2153_);
if (v_isSharedCheck_2250_ == 0)
{
v___x_2245_ = v___x_2153_;
v_isShared_2246_ = v_isSharedCheck_2250_;
goto v_resetjp_2244_;
}
else
{
lean_inc(v_a_2243_);
lean_dec(v___x_2153_);
v___x_2245_ = lean_box(0);
v_isShared_2246_ = v_isSharedCheck_2250_;
goto v_resetjp_2244_;
}
v_resetjp_2244_:
{
lean_object* v___x_2248_; 
if (v_isShared_2246_ == 0)
{
v___x_2248_ = v___x_2245_;
goto v_reusejp_2247_;
}
else
{
lean_object* v_reuseFailAlloc_2249_; 
v_reuseFailAlloc_2249_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2249_, 0, v_a_2243_);
v___x_2248_ = v_reuseFailAlloc_2249_;
goto v_reusejp_2247_;
}
v_reusejp_2247_:
{
return v___x_2248_;
}
}
}
}
}
else
{
lean_object* v___x_2252_; 
lean_dec_ref(v_value_2142_);
v___x_2252_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2252_, 0, v_decl_2136_);
return v___x_2252_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_stripMarkers___boxed(lean_object* v_decl_2253_, lean_object* v_a_2254_, lean_object* v_a_2255_, lean_object* v_a_2256_, lean_object* v_a_2257_, lean_object* v_a_2258_){
_start:
{
lean_object* v_res_2259_; 
v_res_2259_ = l_Lean_Compiler_LCNF_Uniqueness_stripMarkers(v_decl_2253_, v_a_2254_, v_a_2255_, v_a_2256_, v_a_2257_);
lean_dec(v_a_2257_);
lean_dec_ref(v_a_2256_);
lean_dec(v_a_2255_);
lean_dec_ref(v_a_2254_);
return v_res_2259_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0(lean_object* v_00_u03b2_2260_, lean_object* v_m_2261_, lean_object* v_a_2262_){
_start:
{
lean_object* v___x_2263_; 
v___x_2263_ = l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___redArg(v_m_2261_, v_a_2262_);
return v___x_2263_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0___boxed(lean_object* v_00_u03b2_2264_, lean_object* v_m_2265_, lean_object* v_a_2266_){
_start:
{
lean_object* v_res_2267_; 
v_res_2267_ = l_Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0(v_00_u03b2_2264_, v_m_2265_, v_a_2266_);
lean_dec(v_a_2266_);
return v_res_2267_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0(lean_object* v_00_u03b2_2268_, lean_object* v_a_2269_, lean_object* v_x_2270_){
_start:
{
lean_object* v___x_2271_; 
v___x_2271_ = l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___redArg(v_a_2269_, v_x_2270_);
return v___x_2271_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0___boxed(lean_object* v_00_u03b2_2272_, lean_object* v_a_2273_, lean_object* v_x_2274_){
_start:
{
lean_object* v_res_2275_; 
v_res_2275_ = l_Std_DHashMap_Internal_AssocList_erase___at___00Std_DHashMap_Internal_Raw_u2080_erase___at___00Lean_Compiler_LCNF_Uniqueness_stripMarkers_spec__0_spec__0(v_00_u03b2_2272_, v_a_2273_, v_x_2274_);
lean_dec(v_a_2273_);
return v_res_2275_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0(size_t v_sz_2276_, size_t v_i_2277_, lean_object* v_bs_2278_, lean_object* v___y_2279_, lean_object* v___y_2280_, lean_object* v___y_2281_, lean_object* v___y_2282_){
_start:
{
uint8_t v___x_2284_; 
v___x_2284_ = lean_usize_dec_lt(v_i_2277_, v_sz_2276_);
if (v___x_2284_ == 0)
{
lean_object* v___x_2285_; 
v___x_2285_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2285_, 0, v_bs_2278_);
return v___x_2285_;
}
else
{
lean_object* v_v_2286_; lean_object* v___x_2287_; lean_object* v_bs_x27_2288_; lean_object* v___x_2289_; 
v_v_2286_ = lean_array_uget(v_bs_2278_, v_i_2277_);
v___x_2287_ = lean_unsigned_to_nat(0u);
v_bs_x27_2288_ = lean_array_uset(v_bs_2278_, v_i_2277_, v___x_2287_);
v___x_2289_ = l_Lean_Compiler_LCNF_Uniqueness_stripMarkers(v_v_2286_, v___y_2279_, v___y_2280_, v___y_2281_, v___y_2282_);
if (lean_obj_tag(v___x_2289_) == 0)
{
lean_object* v_a_2290_; size_t v___x_2291_; size_t v___x_2292_; lean_object* v___x_2293_; 
v_a_2290_ = lean_ctor_get(v___x_2289_, 0);
lean_inc(v_a_2290_);
lean_dec_ref_known(v___x_2289_, 1);
v___x_2291_ = ((size_t)1ULL);
v___x_2292_ = lean_usize_add(v_i_2277_, v___x_2291_);
v___x_2293_ = lean_array_uset(v_bs_x27_2288_, v_i_2277_, v_a_2290_);
v_i_2277_ = v___x_2292_;
v_bs_2278_ = v___x_2293_;
goto _start;
}
else
{
lean_object* v_a_2295_; lean_object* v___x_2297_; uint8_t v_isShared_2298_; uint8_t v_isSharedCheck_2302_; 
lean_dec_ref(v_bs_x27_2288_);
v_a_2295_ = lean_ctor_get(v___x_2289_, 0);
v_isSharedCheck_2302_ = !lean_is_exclusive(v___x_2289_);
if (v_isSharedCheck_2302_ == 0)
{
v___x_2297_ = v___x_2289_;
v_isShared_2298_ = v_isSharedCheck_2302_;
goto v_resetjp_2296_;
}
else
{
lean_inc(v_a_2295_);
lean_dec(v___x_2289_);
v___x_2297_ = lean_box(0);
v_isShared_2298_ = v_isSharedCheck_2302_;
goto v_resetjp_2296_;
}
v_resetjp_2296_:
{
lean_object* v___x_2300_; 
if (v_isShared_2298_ == 0)
{
v___x_2300_ = v___x_2297_;
goto v_reusejp_2299_;
}
else
{
lean_object* v_reuseFailAlloc_2301_; 
v_reuseFailAlloc_2301_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2301_, 0, v_a_2295_);
v___x_2300_ = v_reuseFailAlloc_2301_;
goto v_reusejp_2299_;
}
v_reusejp_2299_:
{
return v___x_2300_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0___boxed(lean_object* v_sz_2303_, lean_object* v_i_2304_, lean_object* v_bs_2305_, lean_object* v___y_2306_, lean_object* v___y_2307_, lean_object* v___y_2308_, lean_object* v___y_2309_, lean_object* v___y_2310_){
_start:
{
size_t v_sz_boxed_2311_; size_t v_i_boxed_2312_; lean_object* v_res_2313_; 
v_sz_boxed_2311_ = lean_unbox_usize(v_sz_2303_);
lean_dec(v_sz_2303_);
v_i_boxed_2312_ = lean_unbox_usize(v_i_2304_);
lean_dec(v_i_2304_);
v_res_2313_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0(v_sz_boxed_2311_, v_i_boxed_2312_, v_bs_2305_, v___y_2306_, v___y_2307_, v___y_2308_, v___y_2309_);
lean_dec(v___y_2309_);
lean_dec_ref(v___y_2308_);
lean_dec(v___y_2307_);
lean_dec_ref(v___y_2306_);
return v_res_2313_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1(size_t v_sz_2314_, size_t v_i_2315_, lean_object* v_bs_2316_, lean_object* v___y_2317_, lean_object* v___y_2318_, lean_object* v___y_2319_, lean_object* v___y_2320_){
_start:
{
uint8_t v___x_2322_; 
v___x_2322_ = lean_usize_dec_lt(v_i_2315_, v_sz_2314_);
if (v___x_2322_ == 0)
{
lean_object* v___x_2323_; 
v___x_2323_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2323_, 0, v_bs_2316_);
return v___x_2323_;
}
else
{
lean_object* v_v_2324_; lean_object* v___x_2325_; lean_object* v_bs_x27_2326_; size_t v_sz_2327_; size_t v___x_2328_; lean_object* v___x_2329_; 
v_v_2324_ = lean_array_uget(v_bs_2316_, v_i_2315_);
v___x_2325_ = lean_unsigned_to_nat(0u);
v_bs_x27_2326_ = lean_array_uset(v_bs_2316_, v_i_2315_, v___x_2325_);
v_sz_2327_ = lean_array_size(v_v_2324_);
v___x_2328_ = ((size_t)0ULL);
v___x_2329_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__0(v_sz_2327_, v___x_2328_, v_v_2324_, v___y_2317_, v___y_2318_, v___y_2319_, v___y_2320_);
if (lean_obj_tag(v___x_2329_) == 0)
{
lean_object* v_a_2330_; size_t v___x_2331_; size_t v___x_2332_; lean_object* v___x_2333_; 
v_a_2330_ = lean_ctor_get(v___x_2329_, 0);
lean_inc(v_a_2330_);
lean_dec_ref_known(v___x_2329_, 1);
v___x_2331_ = ((size_t)1ULL);
v___x_2332_ = lean_usize_add(v_i_2315_, v___x_2331_);
v___x_2333_ = lean_array_uset(v_bs_x27_2326_, v_i_2315_, v_a_2330_);
v_i_2315_ = v___x_2332_;
v_bs_2316_ = v___x_2333_;
goto _start;
}
else
{
lean_dec_ref(v_bs_x27_2326_);
return v___x_2329_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1___boxed(lean_object* v_sz_2335_, lean_object* v_i_2336_, lean_object* v_bs_2337_, lean_object* v___y_2338_, lean_object* v___y_2339_, lean_object* v___y_2340_, lean_object* v___y_2341_, lean_object* v___y_2342_){
_start:
{
size_t v_sz_boxed_2343_; size_t v_i_boxed_2344_; lean_object* v_res_2345_; 
v_sz_boxed_2343_ = lean_unbox_usize(v_sz_2335_);
lean_dec(v_sz_2335_);
v_i_boxed_2344_ = lean_unbox_usize(v_i_2336_);
lean_dec(v_i_2336_);
v_res_2345_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1(v_sz_boxed_2343_, v_i_boxed_2344_, v_bs_2337_, v___y_2338_, v___y_2339_, v___y_2340_, v___y_2341_);
lean_dec(v___y_2341_);
lean_dec_ref(v___y_2340_);
lean_dec(v___y_2339_);
lean_dec_ref(v___y_2338_);
return v_res_2345_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_checkAndStrip(lean_object* v_sccs_2346_, lean_object* v_a_2347_, lean_object* v_a_2348_, lean_object* v_a_2349_, lean_object* v_a_2350_){
_start:
{
lean_object* v___x_2352_; 
v___x_2352_ = l_Lean_Compiler_LCNF_Uniqueness_checkBatch(v_sccs_2346_, v_a_2347_, v_a_2348_, v_a_2349_, v_a_2350_);
if (lean_obj_tag(v___x_2352_) == 0)
{
lean_object* v___x_2354_; uint8_t v_isShared_2355_; uint8_t v_isSharedCheck_2365_; 
v_isSharedCheck_2365_ = !lean_is_exclusive(v___x_2352_);
if (v_isSharedCheck_2365_ == 0)
{
lean_object* v_unused_2366_; 
v_unused_2366_ = lean_ctor_get(v___x_2352_, 0);
lean_dec(v_unused_2366_);
v___x_2354_ = v___x_2352_;
v_isShared_2355_ = v_isSharedCheck_2365_;
goto v_resetjp_2353_;
}
else
{
lean_dec(v___x_2352_);
v___x_2354_ = lean_box(0);
v_isShared_2355_ = v_isSharedCheck_2365_;
goto v_resetjp_2353_;
}
v_resetjp_2353_:
{
lean_object* v___x_2356_; lean_object* v___x_2357_; uint8_t v___x_2358_; 
v___x_2356_ = l_Lean_Core_instMonadOptionsCoreM_checkedOptions(v_a_2349_);
v___x_2357_ = l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_debug;
v___x_2358_ = l_Lean_Option_get___at___00Lean_logAt___at___00Lean_log___at___00Lean_logError___at___00Lean_Compiler_LCNF_Uniqueness_instrumentDecl_spec__1_spec__1_spec__2_spec__3(v___x_2356_, v___x_2357_);
lean_dec_ref(v___x_2356_);
if (v___x_2358_ == 0)
{
size_t v_sz_2359_; size_t v___x_2360_; lean_object* v___x_2361_; 
lean_del_object(v___x_2354_);
v_sz_2359_ = lean_array_size(v_sccs_2346_);
v___x_2360_ = ((size_t)0ULL);
v___x_2361_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Compiler_LCNF_Uniqueness_checkAndStrip_spec__1(v_sz_2359_, v___x_2360_, v_sccs_2346_, v_a_2347_, v_a_2348_, v_a_2349_, v_a_2350_);
return v___x_2361_;
}
else
{
lean_object* v___x_2363_; 
if (v_isShared_2355_ == 0)
{
lean_ctor_set(v___x_2354_, 0, v_sccs_2346_);
v___x_2363_ = v___x_2354_;
goto v_reusejp_2362_;
}
else
{
lean_object* v_reuseFailAlloc_2364_; 
v_reuseFailAlloc_2364_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2364_, 0, v_sccs_2346_);
v___x_2363_ = v_reuseFailAlloc_2364_;
goto v_reusejp_2362_;
}
v_reusejp_2362_:
{
return v___x_2363_;
}
}
}
}
else
{
lean_object* v_a_2367_; lean_object* v___x_2369_; uint8_t v_isShared_2370_; uint8_t v_isSharedCheck_2374_; 
lean_dec_ref(v_sccs_2346_);
v_a_2367_ = lean_ctor_get(v___x_2352_, 0);
v_isSharedCheck_2374_ = !lean_is_exclusive(v___x_2352_);
if (v_isSharedCheck_2374_ == 0)
{
v___x_2369_ = v___x_2352_;
v_isShared_2370_ = v_isSharedCheck_2374_;
goto v_resetjp_2368_;
}
else
{
lean_inc(v_a_2367_);
lean_dec(v___x_2352_);
v___x_2369_ = lean_box(0);
v_isShared_2370_ = v_isSharedCheck_2374_;
goto v_resetjp_2368_;
}
v_resetjp_2368_:
{
lean_object* v___x_2372_; 
if (v_isShared_2370_ == 0)
{
v___x_2372_ = v___x_2369_;
goto v_reusejp_2371_;
}
else
{
lean_object* v_reuseFailAlloc_2373_; 
v_reuseFailAlloc_2373_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2373_, 0, v_a_2367_);
v___x_2372_ = v_reuseFailAlloc_2373_;
goto v_reusejp_2371_;
}
v_reusejp_2371_:
{
return v___x_2372_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_checkAndStrip___boxed(lean_object* v_sccs_2375_, lean_object* v_a_2376_, lean_object* v_a_2377_, lean_object* v_a_2378_, lean_object* v_a_2379_, lean_object* v_a_2380_){
_start:
{
lean_object* v_res_2381_; 
v_res_2381_ = l_Lean_Compiler_LCNF_Uniqueness_checkAndStrip(v_sccs_2375_, v_a_2376_, v_a_2377_, v_a_2378_, v_a_2379_);
lean_dec(v_a_2379_);
lean_dec_ref(v_a_2378_);
lean_dec(v_a_2377_);
lean_dec_ref(v_a_2376_);
return v_res_2381_;
}
}
lean_object* runtime_initialize_Lean_Compiler_LCNF_PassManager(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Check(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_InferType(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_ElimDead(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Compiler_LCNF_PassManager(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Check(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_ElimDead(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Instrument_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Instrument_1247512322____hygCtx___hyg_4_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_debug = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_debug);
lean_dec_ref(res);
l_Lean_Compiler_LCNF_Uniqueness_instrument = _init_l_Lean_Compiler_LCNF_Uniqueness_instrument();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_instrument);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Compiler_LCNF_PassManager(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Check(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_InferType(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_ElimDead(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Compiler_LCNF_PassManager(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_Uniqueness_Check(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_ElimDead(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_LCNF_Uniqueness_Instrument(builtin);
}
#ifdef __cplusplus
}
#endif
