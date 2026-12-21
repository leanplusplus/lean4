// Lean compiler output
// Module: Lean.Compiler.LCNF.Uniqueness.Contract
// Imports: public import Lean.Compiler.LCNF.CompilerM import Lean.Compiler.BorrowedAnnotation import Lean.Compiler.ExternAttr import Lean.Compiler.LCNF.MonoTypes import Lean.Meta.Basic import Lean.Meta.WHNF import Lean.Meta.InferType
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
lean_object* l_Lean_instInhabitedPersistentEnvExtensionState___redArg(lean_object*);
lean_object* l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingImp(lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr1(lean_object*);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
lean_object* lean_st_ref_put(lean_object*, lean_object*);
size_t lean_uint64_to_usize(uint64_t);
size_t lean_usize_land(size_t, size_t);
lean_object* lean_usize_to_nat(size_t);
lean_object* lean_array_get_size(lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_array_fget(lean_object*, lean_object*);
lean_object* lean_array_fset(lean_object*, lean_object*, lean_object*);
uint8_t lean_name_eq(lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_mkCollisionNode___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
size_t lean_usize_shift_right(size_t, size_t);
size_t lean_usize_add(size_t, size_t);
lean_object* lean_array_push(lean_object*, lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
lean_object* lean_nat_add(lean_object*, lean_object*);
uint8_t lean_usize_dec_le(size_t, size_t);
lean_object* l_Lean_PersistentHashMap_getCollisionNodeSize___redArg(lean_object*);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntries___redArg();
size_t lean_usize_sub(size_t, size_t);
size_t lean_usize_mul(size_t, size_t);
lean_object* lean_st_ref_take(lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l_Lean_Name_mkStr5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_registerEnvExtension___redArg(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t);
lean_object* l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_object*, lean_object*, lean_object*);
lean_object* lean_st_ref_get(lean_object*);
lean_object* l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* lean_array_get_borrowed(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Environment_find_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Expr_getForallBody(lean_object*);
uint8_t l_Lean_Expr_isSort(lean_object*);
lean_object* l_Lean_annotation_x3f(lean_object*, lean_object*);
lean_object* lean_find_expr(lean_object*, lean_object*);
lean_object* l_Lean_Expr_getUsedConstants(lean_object*);
size_t lean_usize_of_nat(lean_object*);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
lean_object* lean_mk_array(lean_object*, lean_object*);
lean_object* l_Array_extract___redArg(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Expr_fvarId_x21(lean_object*);
lean_object* l_Lean_FVarId_getDecl___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_LocalDecl_type(lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
lean_object* lean_obj_tag_nat(lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
uint8_t lean_expr_eqv(lean_object*, lean_object*);
uint8_t l_Lean_Expr_containsFVar(lean_object*, lean_object*);
lean_object* lean_array_set(lean_object*, lean_object*, lean_object*);
lean_object* l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAuxAux(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
uint64_t l___private_Lean_Meta_Basic_0__Lean_Meta_Config_toKey(lean_object*);
lean_object* lean_st_mk_ref(lean_object*);
uint8_t l_Lean_Exception_isInterrupt(lean_object*);
uint8_t l_Lean_Exception_isRuntime(lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l_Repr_addAppParen(lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
lean_object* lean_nat_to_int(lean_object*);
extern lean_object* l_Lean_NameSet_empty;
lean_object* l_Lean_Name_mkStr3(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr7(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lean_register_option(lean_object*, lean_object*);
lean_object* l_Lean_Expr_headBeta(lean_object*);
lean_object* l_Lean_Meta_Context_config(lean_object*);
uint8_t l_Lean_Meta_instBEqTransparencyMode_beq(uint8_t, uint8_t);
lean_object* l_Lean_Meta_ConfigWithKey_setTransparency(uint8_t, lean_object*);
lean_object* lean_whnf(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Meta_unfoldDefinition_x3f(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_NameSet_contains(lean_object*, lean_object*);
lean_object* l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(lean_object*, lean_object*);
lean_object* l_Lean_Expr_getAppFn(lean_object*);
uint8_t lean_usize_dec_lt(size_t, size_t);
lean_object* lean_array_uget(lean_object*, size_t);
lean_object* l_Lean_Name_mkStr2(lean_object*, lean_object*);
lean_object* l_Lean_registerTagAttribute(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, uint8_t);
size_t lean_array_size(lean_object*);
lean_object* lean_array_uset(lean_object*, size_t, lean_object*);
uint8_t l_Lean_Expr_hasFVar(lean_object*);
uint8_t l_Lean_instBEqFVarId_beq(lean_object*, lean_object*);
lean_object* l_Nat_reprFast(lean_object*);
lean_object* lean_array_to_list(lean_object*);
lean_object* lean_string_length(lean_object*);
lean_object* l_Std_Format_fill(lean_object*);
lean_object* l_Lean_NameSet_insert(lean_object*, lean_object*);
lean_object* l_Lean_mkTagDeclarationExtension(lean_object*, lean_object*, uint8_t);
uint8_t l_Lean_TagAttribute_hasTag(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_markedType(lean_object*, lean_object*);
uint8_t l_Lean_Expr_hasUniqueMarks(lean_object*);
lean_object* l_Lean_Meta_isTypeFormer(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_LocalDecl_userName(lean_object*);
uint8_t l_Lean_Expr_isApp(lean_object*);
lean_object* l_Lean_Expr_getAppNumArgs(lean_object*);
lean_object* l_Lean_Expr_sort___override(lean_object*);
lean_object* l___private_Lean_Expr_0__Lean_Expr_getAppArgsAux(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_hasTrivialStructure_x3f(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_instantiateForall(lean_object*, lean_object*, lean_object*, lean_object*);
extern lean_object* l_Lean_instInhabitedExpr;
lean_object* l_Lean_Meta_isProp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_ImportM_runCoreM___redArg(lean_object*, lean_object*);
extern lean_object* l_Lean_uniqueSigExt;
lean_object* l_Lean_registerPersistentEnvExtensionUnsafe___redArg(lean_object*);
lean_object* l_Lean_PersistentEnvExtension_getState___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_SimplePersistentEnvExtension_getState___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Core_instMonadOptionsCoreM_checkedOptions(lean_object*);
lean_object* l_Lean_ConstantInfo_value_x3f(lean_object*, uint8_t);
lean_object* l_Lean_Compiler_mkUnsafeRecName(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorIdx___impl(uint8_t);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorIdx___impl___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim(lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim(lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim(lean_object*, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark_default;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(uint8_t, uint8_t);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq___boxed(lean_object*, lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instBEqMark___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqMark___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqMark___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqMark = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqMark___closed__0_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 40, .m_capacity = 40, .m_length = 39, .m_data = "Lean.Compiler.LCNF.Uniqueness.Mark.none"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__0_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 40, .m_capacity = 40, .m_length = 39, .m_data = "Lean.Compiler.LCNF.Uniqueness.Mark.cond"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__2_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__3_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 40, .m_capacity = 40, .m_length = 39, .m_data = "Lean.Compiler.LCNF.Uniqueness.Mark.hard"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__4_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__4_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__5_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr(uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___boxed(lean_object*, lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instReprMark___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprMark___closed__0_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Mark_max(uint8_t, uint8_t);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_max___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorIdx___impl(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorIdx___impl___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_plain_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_plain_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_tvar_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_tvar_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_node_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_node_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape_default;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape___closed__0_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 43, .m_capacity = 43, .m_length = 42, .m_data = "Lean.Compiler.LCNF.Uniqueness.TShape.plain"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__0_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 42, .m_capacity = 42, .m_length = 41, .m_data = "Lean.Compiler.LCNF.Uniqueness.TShape.tvar"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__2_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__3_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 5}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__3_value),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__4_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 42, .m_capacity = 42, .m_length = 41, .m_data = "Lean.Compiler.LCNF.Uniqueness.TShape.node"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__5_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__5_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__6 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__6_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 5}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__6_value),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__7 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__7_value;
static const lean_string_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = ","};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__1 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__1_value;
static const lean_ctor_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__1_value)}};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__2 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__2_value;
static const lean_ctor_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 5}, .m_objs = {((lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__2_value),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__3 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__3_value;
LEAN_EXPORT lean_object* l_List_foldl___at___00List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1_spec__3(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0(lean_object*, lean_object*);
static const lean_string_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "#["};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__0 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__0_value;
static lean_once_cell_t l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5;
static lean_once_cell_t l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6;
static const lean_ctor_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__0_value)}};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__7 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__7_value;
static const lean_string_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "]"};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__4 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__4_value;
static const lean_ctor_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__8_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__4_value)}};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__8 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__8_value;
static const lean_string_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__9_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 4, .m_capacity = 4, .m_length = 3, .m_data = "#[]"};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__9 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__9_value;
static const lean_ctor_object l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__10_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__9_value)}};
static const lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__10 = (const lean_object*)&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__10_value;
LEAN_EXPORT lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0___lam__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Nat_cast___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__1(lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instReprTShape___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprTShape___closed__0_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_mark___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0(lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard(lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0(lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0(lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0(lean_object*, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorIdx___impl(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorIdx___impl___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_param_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_param_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_marked_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_marked_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_untracked_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_untracked_elim(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedFieldPos_default___closed__0_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq___boxed(lean_object*, lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos___closed__0_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 49, .m_capacity = 49, .m_length = 48, .m_data = "Lean.Compiler.LCNF.Uniqueness.FieldPos.untracked"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__0_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 45, .m_capacity = 45, .m_length = 44, .m_data = "Lean.Compiler.LCNF.Uniqueness.FieldPos.param"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__2_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__3_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 5}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__3_value),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__4_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 46, .m_capacity = 46, .m_length = 45, .m_data = "Lean.Compiler.LCNF.Uniqueness.FieldPos.marked"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__5_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 3}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__5_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__6 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__6_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 5}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__6_value),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__7 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__7_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___boxed(lean_object*, lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos___closed__0_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos___closed__0_value;
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*4 + 0, .m_other = 4, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__0_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__1_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__1_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedIndLayout_default___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_numKids(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_numKids___boxed(lean_object*);
static const lean_ctor_object l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___closed__0 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___closed__0_value;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0(lean_object*, lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f___boxed(lean_object*, lean_object*);
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*4 + 8, .m_other = 4, .m_tag = 0}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__0_value),((lean_object*)(((size_t)(0) << 1) | 1)),LEAN_SCALAR_PTR_LITERAL(0, 0, 0, 0, 0, 0, 0, 0)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__1_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__1_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedContract_default___closed__1_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Contract_hasMark(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Contract_hasMark___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Contract_hasHardParam(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Contract_hasHardParam___boxed(lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "unique"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0_value),LEAN_SCALAR_PTR_LITERAL(9, 122, 7, 109, 163, 97, 25, 219)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "uniqueIf"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__2_value),LEAN_SCALAR_PTR_LITERAL(87, 70, 90, 120, 31, 156, 70, 181)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__3_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "borrowed"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__4_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__4_value),LEAN_SCALAR_PTR_LITERAL(225, 236, 131, 74, 166, 247, 60, 76)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__5_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks(lean_object*, uint8_t);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0___boxed(lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___closed__0_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_mentionsMark(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = "unsafeMerge"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(25, 100, 103, 244, 164, 70, 204, 201)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0_value),LEAN_SCALAR_PTR_LITERAL(19, 154, 147, 150, 192, 21, 34, 89)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(178, 55, 95, 95, 7, 7, 93, 84)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 162, .m_capacity = 162, .m_length = 161, .m_data = "(compiler) for measurement only: let identical calls with a `@*` result be merged into one, which makes two values the check takes to be distinct the same object"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*3 + 0, .m_other = 3, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Lean"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "Compiler"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "LCNF"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "Uniqueness"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_4 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(208, 253, 201, 0, 54, 140, 97, 43)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_5 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_4),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__0_value),LEAN_SCALAR_PTR_LITERAL(230, 31, 196, 159, 189, 89, 199, 45)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value_aux_5),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(139, 252, 232, 46, 104, 126, 130, 221)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_unsafeMerge;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1;
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__2_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "cacheExt"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(179, 195, 77, 69, 213, 159, 222, 119)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2___redArg(lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0;
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg(size_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0(lean_object*, uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg(lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg___boxed(lean_object*, lean_object*);
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2(lean_object*, lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3(lean_object*, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___closed__0 = (const lean_object*)&l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___closed__0_value;
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___closed__0 = (const lean_object*)&l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___closed__0_value;
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, uint8_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0;
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg();
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___boxed(lean_object*);
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*0 + 24, .m_other = 0, .m_tag = 0}, .m_objs = {LEAN_SCALAR_PTR_LITERAL(0, 0, 0, 0, 0, 1, 1, 0),LEAN_SCALAR_PTR_LITERAL(1, 1, 0, 1, 1, 1, 2, 1),LEAN_SCALAR_PTR_LITERAL(1, 1, 1, 0, 1, 0, 0, 0)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__0_value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static uint64_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6;
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__7 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__7_value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1(lean_object*);
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1___redArg();
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f___lam__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___closed__0 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___closed__0_value;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0(lean_object*, lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1(lean_object*, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3___boxed(lean_object*, lean_object*);
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_readType___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_readType___closed__0_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___closed__0 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___closed__0_value;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0(lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2____boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2____boxed, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = "unique_prim"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(214, 55, 214, 95, 23, 84, 39, 13)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 75, .m_capacity = 75, .m_length = 74, .m_data = "the signature of this primitive is its uniqueness contract, taken on trust"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 15, .m_capacity = 15, .m_length = 14, .m_data = "uniquePrimAttr"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(226, 110, 14, 180, 82, 227, 92, 243)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr;
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0(lean_object*, uint8_t, lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0_value),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0_value)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__0_value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0_value),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__0_value)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__1 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__1_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 0, .m_other = 1, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__0_value;
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*1, .m_other = 0, .m_tag = 246}, .m_size = 1, .m_capacity = 1, .m_data = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__0_value)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__1 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__1_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr(uint8_t);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1(size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0(lean_object*, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2(lean_object*, lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "Array"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 13, .m_capacity = 13, .m_length = 12, .m_data = "get!Internal"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__1_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__1_value),LEAN_SCALAR_PTR_LITERAL(210, 153, 180, 99, 106, 134, 125, 232)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*1 + 8, .m_other = 1, .m_tag = 2}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__1_value),LEAN_SCALAR_PTR_LITERAL(0, 0, 0, 0, 0, 0, 0, 0)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__5_value;
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*1, .m_other = 0, .m_tag = 246}, .m_size = 1, .m_capacity = 1, .m_data = {((lean_object*)(((size_t)(2) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__6 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__6_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__9_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 21, .m_capacity = 21, .m_length = 20, .m_data = "get!InternalBorrowed"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__9 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__9_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__9_value),LEAN_SCALAR_PTR_LITERAL(133, 131, 217, 159, 167, 207, 74, 149)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10_value;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12;
static lean_once_cell_t l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_primTable;
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f___boxed(lean_object*);
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract___boxed(lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = "getInternal"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__0_value),LEAN_SCALAR_PTR_LITERAL(91, 223, 205, 20, 178, 155, 84, 168)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "uget"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__2_value),LEAN_SCALAR_PTR_LITERAL(11, 244, 52, 162, 138, 167, 154, 217)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 20, .m_capacity = 20, .m_length = 19, .m_data = "getInternalBorrowed"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__4_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__4_value),LEAN_SCALAR_PTR_LITERAL(109, 149, 133, 58, 23, 222, 178, 51)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 13, .m_capacity = 13, .m_length = 12, .m_data = "ugetBorrowed"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__6 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__6_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__6_value),LEAN_SCALAR_PTR_LITERAL(152, 167, 221, 233, 168, 102, 210, 8)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isElementRead(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___boxed(lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 4, .m_capacity = 4, .m_length = 3, .m_data = "Nat"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__0_value),LEAN_SCALAR_PTR_LITERAL(155, 221, 223, 104, 58, 13, 204, 158)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 4, .m_capacity = 4, .m_length = 3, .m_data = "Int"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__2_value),LEAN_SCALAR_PTR_LITERAL(61, 25, 98, 154, 117, 127, 69, 97)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__3_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Bool"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__4 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__4_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__4_value),LEAN_SCALAR_PTR_LITERAL(250, 44, 198, 216, 184, 195, 199, 178)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__5 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__5_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Unit"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__6 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__6_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__6_value),LEAN_SCALAR_PTR_LITERAL(230, 84, 106, 234, 91, 210, 120, 136)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__7 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__7_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__8_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "PUnit"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__8 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__8_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__9_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__8_value),LEAN_SCALAR_PTR_LITERAL(23, 153, 158, 141, 176, 162, 235, 153)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__9 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__9_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__10_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Char"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__10 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__10_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__11_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__10_value),LEAN_SCALAR_PTR_LITERAL(18, 67, 155, 167, 151, 71, 146, 196)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__11 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__11_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__12_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "UInt8"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__12 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__12_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__13_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__12_value),LEAN_SCALAR_PTR_LITERAL(144, 254, 64, 72, 7, 99, 197, 218)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__13 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__13_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__14_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "UInt16"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__14 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__14_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__15_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__14_value),LEAN_SCALAR_PTR_LITERAL(6, 214, 154, 233, 192, 74, 99, 135)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__15 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__15_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__16_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "UInt32"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__16 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__16_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__17_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__16_value),LEAN_SCALAR_PTR_LITERAL(98, 192, 58, 241, 186, 14, 255, 186)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__17 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__17_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__18_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "UInt64"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__18 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__18_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__19_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__18_value),LEAN_SCALAR_PTR_LITERAL(58, 113, 45, 150, 103, 228, 0, 41)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__19 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__19_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__20_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "USize"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__20 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__20_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__21_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__20_value),LEAN_SCALAR_PTR_LITERAL(109, 217, 26, 131, 232, 198, 207, 245)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__21 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__21_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__22_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "Int8"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__22 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__22_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__23_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__22_value),LEAN_SCALAR_PTR_LITERAL(17, 171, 155, 218, 43, 77, 1, 67)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__23 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__23_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__24_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "Int16"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__24 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__24_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__25_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__24_value),LEAN_SCALAR_PTR_LITERAL(61, 121, 89, 120, 57, 100, 28, 22)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__25 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__25_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__26_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "Int32"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__26 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__26_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__27_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__26_value),LEAN_SCALAR_PTR_LITERAL(202, 24, 245, 188, 10, 96, 206, 241)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__27 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__27_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__28_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "Int64"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__28 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__28_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__29_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__28_value),LEAN_SCALAR_PTR_LITERAL(67, 100, 38, 50, 157, 43, 83, 90)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__29 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__29_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__30_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "ISize"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__30 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__30_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__31_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__30_value),LEAN_SCALAR_PTR_LITERAL(110, 52, 237, 35, 121, 142, 86, 222)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__31 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__31_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__32_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "Float"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__32 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__32_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__33_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__32_value),LEAN_SCALAR_PTR_LITERAL(56, 69, 114, 85, 163, 177, 220, 67)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__33 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__33_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__34_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 8, .m_capacity = 8, .m_length = 7, .m_data = "Float32"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__34 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__34_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__35_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__34_value),LEAN_SCALAR_PTR_LITERAL(246, 232, 182, 48, 64, 193, 160, 231)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__35 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__35_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__36_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "Ordering"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__36 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__36_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__37_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__36_value),LEAN_SCALAR_PTR_LITERAL(226, 44, 125, 228, 251, 150, 72, 72)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__37 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__37_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__38_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "Decidable"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__38 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__38_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__39_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__38_value),LEAN_SCALAR_PTR_LITERAL(87, 187, 205, 215, 218, 218, 68, 60)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__39 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__39_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__40_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "lcErased"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__40 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__40_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__41_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__40_value),LEAN_SCALAR_PTR_LITERAL(171, 218, 234, 194, 194, 57, 75, 5)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__41 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__41_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__42_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__41_value),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__42 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__42_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__43_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__39_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__42_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__43 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__43_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__44_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__37_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__43_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__44 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__44_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__45_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__35_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__44_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__45 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__45_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__46_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__33_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__45_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__46 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__46_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__47_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__31_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__46_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__47 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__47_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__48_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__29_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__47_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__48 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__48_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__49_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__27_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__48_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__49 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__49_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__50_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__25_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__49_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__50 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__50_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__51_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__23_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__50_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__51 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__51_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__52_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__21_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__51_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__52 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__52_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__53_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__19_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__52_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__53 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__53_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__54_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__17_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__53_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__54 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__54_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__55_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__15_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__54_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__55 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__55_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__56_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__13_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__55_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__56 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__56_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__57_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__11_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__56_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__57 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__57_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__58_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__9_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__57_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__58 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__58_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__59_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__7_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__58_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__59 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__59_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__60_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__5_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__59_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__60 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__60_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__61_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__3_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__60_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__61 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__61_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__62_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__1_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__61_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__62 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__62_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarType(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___boxed(lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarResult(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarResult___boxed(lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 4, .m_capacity = 4, .m_length = 3, .m_data = "set"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__0_value),LEAN_SCALAR_PTR_LITERAL(9, 27, 248, 22, 165, 105, 163, 43)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "uset"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__0_value),LEAN_SCALAR_PTR_LITERAL(81, 46, 193, 1, 46, 43, 107, 121)}};
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3_value_aux_0),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__2_value),LEAN_SCALAR_PTR_LITERAL(94, 60, 218, 202, 150, 167, 67, 245)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isElementStore(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f___lam__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0(uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1(lean_object*, uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "demandExt"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(219, 108, 199, 162, 6, 105, 148, 137)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandExt;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0___boxed(lean_object*);
static const lean_closure_object l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___closed__0_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*);
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*3 + 0, .m_other = 3, .m_tag = 0}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static const lean_closure_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(1) << 1) | 1))}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static const lean_string_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 15, .m_capacity = 15, .m_length = 14, .m_data = "importedAskExt"};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(70, 193, 83, 126, 233, 67, 208, 165)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_1 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_0),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(68, 195, 72, 11, 109, 136, 143, 118)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_2 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_1),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(229, 76, 245, 57, 5, 8, 44, 184)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_3 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_2),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__value),LEAN_SCALAR_PTR_LITERAL(94, 227, 231, 138, 227, 131, 238, 32)}};
static const lean_ctor_object l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value_aux_3),((lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__7_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value),LEAN_SCALAR_PTR_LITERAL(247, 138, 241, 252, 117, 187, 195, 178)}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_ = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__value;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_();
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_importedAskExt;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___boxed(lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "dbgTraceIfShared"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__0_value),LEAN_SCALAR_PTR_LITERAL(83, 217, 201, 13, 52, 163, 132, 43)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__1_value;
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asks(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asks___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0(uint8_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0(lean_object*, lean_object*, lean_object*, size_t, size_t, uint8_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorIdx___impl(uint8_t v_x_1_){
_start:
{
lean_object* v___x_2_; lean_object* v___x_3_; 
v___x_2_ = lean_box(v_x_1_);
v___x_3_ = lean_obj_tag_nat(v___x_2_);
lean_dec(v___x_2_);
return v___x_3_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorIdx___impl___boxed(lean_object* v_x_4_){
_start:
{
uint8_t v_x_4__boxed_5_; lean_object* v_res_6_; 
v_x_4__boxed_5_ = lean_unbox(v_x_4_);
v_res_6_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorIdx___impl(v_x_4__boxed_5_);
return v_res_6_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___redArg(lean_object* v_k_7_){
_start:
{
lean_inc(v_k_7_);
return v_k_7_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___redArg___boxed(lean_object* v_k_8_){
_start:
{
lean_object* v_res_9_; 
v_res_9_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___redArg(v_k_8_);
lean_dec(v_k_8_);
return v_res_9_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim(lean_object* v_motive_10_, lean_object* v_ctorIdx_11_, uint8_t v_t_12_, lean_object* v_h_13_, lean_object* v_k_14_){
_start:
{
lean_inc(v_k_14_);
return v_k_14_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim___boxed(lean_object* v_motive_15_, lean_object* v_ctorIdx_16_, lean_object* v_t_17_, lean_object* v_h_18_, lean_object* v_k_19_){
_start:
{
uint8_t v_t_boxed_20_; lean_object* v_res_21_; 
v_t_boxed_20_ = lean_unbox(v_t_17_);
v_res_21_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_ctorElim(v_motive_15_, v_ctorIdx_16_, v_t_boxed_20_, v_h_18_, v_k_19_);
lean_dec(v_k_19_);
lean_dec(v_ctorIdx_16_);
return v_res_21_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___redArg(lean_object* v_none_22_){
_start:
{
lean_inc(v_none_22_);
return v_none_22_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___redArg___boxed(lean_object* v_none_23_){
_start:
{
lean_object* v_res_24_; 
v_res_24_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___redArg(v_none_23_);
lean_dec(v_none_23_);
return v_res_24_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim(lean_object* v_motive_25_, uint8_t v_t_26_, lean_object* v_h_27_, lean_object* v_none_28_){
_start:
{
lean_inc(v_none_28_);
return v_none_28_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim___boxed(lean_object* v_motive_29_, lean_object* v_t_30_, lean_object* v_h_31_, lean_object* v_none_32_){
_start:
{
uint8_t v_t_boxed_33_; lean_object* v_res_34_; 
v_t_boxed_33_ = lean_unbox(v_t_30_);
v_res_34_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_none_elim(v_motive_29_, v_t_boxed_33_, v_h_31_, v_none_32_);
lean_dec(v_none_32_);
return v_res_34_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___redArg(lean_object* v_cond_35_){
_start:
{
lean_inc(v_cond_35_);
return v_cond_35_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___redArg___boxed(lean_object* v_cond_36_){
_start:
{
lean_object* v_res_37_; 
v_res_37_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___redArg(v_cond_36_);
lean_dec(v_cond_36_);
return v_res_37_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim(lean_object* v_motive_38_, uint8_t v_t_39_, lean_object* v_h_40_, lean_object* v_cond_41_){
_start:
{
lean_inc(v_cond_41_);
return v_cond_41_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim___boxed(lean_object* v_motive_42_, lean_object* v_t_43_, lean_object* v_h_44_, lean_object* v_cond_45_){
_start:
{
uint8_t v_t_boxed_46_; lean_object* v_res_47_; 
v_t_boxed_46_ = lean_unbox(v_t_43_);
v_res_47_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_cond_elim(v_motive_42_, v_t_boxed_46_, v_h_44_, v_cond_45_);
lean_dec(v_cond_45_);
return v_res_47_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___redArg(lean_object* v_hard_48_){
_start:
{
lean_inc(v_hard_48_);
return v_hard_48_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___redArg___boxed(lean_object* v_hard_49_){
_start:
{
lean_object* v_res_50_; 
v_res_50_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___redArg(v_hard_49_);
lean_dec(v_hard_49_);
return v_res_50_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim(lean_object* v_motive_51_, uint8_t v_t_52_, lean_object* v_h_53_, lean_object* v_hard_54_){
_start:
{
lean_inc(v_hard_54_);
return v_hard_54_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim___boxed(lean_object* v_motive_55_, lean_object* v_t_56_, lean_object* v_h_57_, lean_object* v_hard_58_){
_start:
{
uint8_t v_t_boxed_59_; lean_object* v_res_60_; 
v_t_boxed_59_ = lean_unbox(v_t_56_);
v_res_60_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_hard_elim(v_motive_55_, v_t_boxed_59_, v_h_57_, v_hard_58_);
lean_dec(v_hard_58_);
return v_res_60_;
}
}
static uint8_t _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark_default(void){
_start:
{
uint8_t v___x_61_; 
v___x_61_ = 0;
return v___x_61_;
}
}
static uint8_t _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark(void){
_start:
{
uint8_t v___x_62_; 
v___x_62_ = 0;
return v___x_62_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(uint8_t v_x_63_, uint8_t v_y_64_){
_start:
{
lean_object* v___x_65_; lean_object* v___x_66_; lean_object* v___x_67_; lean_object* v___x_68_; uint8_t v___x_69_; 
v___x_65_ = lean_box(v_x_63_);
v___x_66_ = lean_obj_tag_nat(v___x_65_);
lean_dec(v___x_65_);
v___x_67_ = lean_box(v_y_64_);
v___x_68_ = lean_obj_tag_nat(v___x_67_);
lean_dec(v___x_67_);
v___x_69_ = lean_nat_dec_eq(v___x_66_, v___x_68_);
return v___x_69_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq___boxed(lean_object* v_x_70_, lean_object* v_y_71_){
_start:
{
uint8_t v_x_24__boxed_72_; uint8_t v_y_25__boxed_73_; uint8_t v_res_74_; lean_object* v_r_75_; 
v_x_24__boxed_72_ = lean_unbox(v_x_70_);
v_y_25__boxed_73_ = lean_unbox(v_y_71_);
v_res_74_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v_x_24__boxed_72_, v_y_25__boxed_73_);
v_r_75_ = lean_box(v_res_74_);
return v_r_75_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6(void){
_start:
{
lean_object* v___x_87_; lean_object* v___x_88_; 
v___x_87_ = lean_unsigned_to_nat(2u);
v___x_88_ = lean_nat_to_int(v___x_87_);
return v___x_88_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7(void){
_start:
{
lean_object* v___x_89_; lean_object* v___x_90_; 
v___x_89_ = lean_unsigned_to_nat(1u);
v___x_90_ = lean_nat_to_int(v___x_89_);
return v___x_90_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr(uint8_t v_x_91_, lean_object* v_prec_92_){
_start:
{
lean_object* v___y_94_; lean_object* v___y_101_; lean_object* v___y_108_; 
switch(v_x_91_)
{
case 0:
{
lean_object* v___x_114_; uint8_t v___x_115_; 
v___x_114_ = lean_unsigned_to_nat(1024u);
v___x_115_ = lean_nat_dec_le(v___x_114_, v_prec_92_);
if (v___x_115_ == 0)
{
lean_object* v___x_116_; 
v___x_116_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_94_ = v___x_116_;
goto v___jp_93_;
}
else
{
lean_object* v___x_117_; 
v___x_117_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_94_ = v___x_117_;
goto v___jp_93_;
}
}
case 1:
{
lean_object* v___x_118_; uint8_t v___x_119_; 
v___x_118_ = lean_unsigned_to_nat(1024u);
v___x_119_ = lean_nat_dec_le(v___x_118_, v_prec_92_);
if (v___x_119_ == 0)
{
lean_object* v___x_120_; 
v___x_120_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_101_ = v___x_120_;
goto v___jp_100_;
}
else
{
lean_object* v___x_121_; 
v___x_121_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_101_ = v___x_121_;
goto v___jp_100_;
}
}
default: 
{
lean_object* v___x_122_; uint8_t v___x_123_; 
v___x_122_ = lean_unsigned_to_nat(1024u);
v___x_123_ = lean_nat_dec_le(v___x_122_, v_prec_92_);
if (v___x_123_ == 0)
{
lean_object* v___x_124_; 
v___x_124_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_108_ = v___x_124_;
goto v___jp_107_;
}
else
{
lean_object* v___x_125_; 
v___x_125_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_108_ = v___x_125_;
goto v___jp_107_;
}
}
}
v___jp_93_:
{
lean_object* v___x_95_; lean_object* v___x_96_; uint8_t v___x_97_; lean_object* v___x_98_; lean_object* v___x_99_; 
v___x_95_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__1));
lean_inc(v___y_94_);
v___x_96_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_96_, 0, v___y_94_);
lean_ctor_set(v___x_96_, 1, v___x_95_);
v___x_97_ = 0;
v___x_98_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_98_, 0, v___x_96_);
lean_ctor_set_uint8(v___x_98_, sizeof(void*)*1, v___x_97_);
v___x_99_ = l_Repr_addAppParen(v___x_98_, v_prec_92_);
return v___x_99_;
}
v___jp_100_:
{
lean_object* v___x_102_; lean_object* v___x_103_; uint8_t v___x_104_; lean_object* v___x_105_; lean_object* v___x_106_; 
v___x_102_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__3));
lean_inc(v___y_101_);
v___x_103_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_103_, 0, v___y_101_);
lean_ctor_set(v___x_103_, 1, v___x_102_);
v___x_104_ = 0;
v___x_105_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_105_, 0, v___x_103_);
lean_ctor_set_uint8(v___x_105_, sizeof(void*)*1, v___x_104_);
v___x_106_ = l_Repr_addAppParen(v___x_105_, v_prec_92_);
return v___x_106_;
}
v___jp_107_:
{
lean_object* v___x_109_; lean_object* v___x_110_; uint8_t v___x_111_; lean_object* v___x_112_; lean_object* v___x_113_; 
v___x_109_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__5));
lean_inc(v___y_108_);
v___x_110_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_110_, 0, v___y_108_);
lean_ctor_set(v___x_110_, 1, v___x_109_);
v___x_111_ = 0;
v___x_112_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_112_, 0, v___x_110_);
lean_ctor_set_uint8(v___x_112_, sizeof(void*)*1, v___x_111_);
v___x_113_ = l_Repr_addAppParen(v___x_112_, v_prec_92_);
return v___x_113_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___boxed(lean_object* v_x_126_, lean_object* v_prec_127_){
_start:
{
uint8_t v_x_171__boxed_128_; lean_object* v_res_129_; 
v_x_171__boxed_128_ = lean_unbox(v_x_126_);
v_res_129_ = l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr(v_x_171__boxed_128_, v_prec_127_);
lean_dec(v_prec_127_);
return v_res_129_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Mark_max(uint8_t v_x_132_, uint8_t v_x_133_){
_start:
{
switch(v_x_132_)
{
case 0:
{
return v_x_133_;
}
case 1:
{
switch(v_x_133_)
{
case 2:
{
return v_x_133_;
}
case 1:
{
return v_x_133_;
}
default: 
{
return v_x_132_;
}
}
}
default: 
{
return v_x_132_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Mark_max___boxed(lean_object* v_x_134_, lean_object* v_x_135_){
_start:
{
uint8_t v_x_40__boxed_136_; uint8_t v_x_41__boxed_137_; uint8_t v_res_138_; lean_object* v_r_139_; 
v_x_40__boxed_136_ = lean_unbox(v_x_134_);
v_x_41__boxed_137_ = lean_unbox(v_x_135_);
v_res_138_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_max(v_x_40__boxed_136_, v_x_41__boxed_137_);
v_r_139_ = lean_box(v_res_138_);
return v_r_139_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorIdx___impl(lean_object* v_x_140_){
_start:
{
lean_object* v___x_141_; 
v___x_141_ = lean_obj_tag_nat(v_x_140_);
return v___x_141_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorIdx___impl___boxed(lean_object* v_x_142_){
_start:
{
lean_object* v_res_143_; 
v_res_143_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorIdx___impl(v_x_142_);
lean_dec(v_x_142_);
return v_res_143_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(lean_object* v_t_144_, lean_object* v_k_145_){
_start:
{
switch(lean_obj_tag(v_t_144_))
{
case 0:
{
return v_k_145_;
}
case 1:
{
lean_object* v_idx_146_; lean_object* v___x_147_; 
v_idx_146_ = lean_ctor_get(v_t_144_, 0);
lean_inc(v_idx_146_);
lean_dec_ref_known(v_t_144_, 1);
v___x_147_ = lean_apply_1(v_k_145_, v_idx_146_);
return v___x_147_;
}
default: 
{
uint8_t v_mark_148_; lean_object* v_kids_149_; lean_object* v___x_150_; lean_object* v___x_151_; 
v_mark_148_ = lean_ctor_get_uint8(v_t_144_, sizeof(void*)*1);
v_kids_149_ = lean_ctor_get(v_t_144_, 0);
lean_inc_ref(v_kids_149_);
lean_dec_ref_known(v_t_144_, 1);
v___x_150_ = lean_box(v_mark_148_);
v___x_151_ = lean_apply_2(v_k_145_, v___x_150_, v_kids_149_);
return v___x_151_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim(lean_object* v_motive__1_152_, lean_object* v_ctorIdx_153_, lean_object* v_t_154_, lean_object* v_h_155_, lean_object* v_k_156_){
_start:
{
lean_object* v___x_157_; 
v___x_157_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_154_, v_k_156_);
return v___x_157_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___boxed(lean_object* v_motive__1_158_, lean_object* v_ctorIdx_159_, lean_object* v_t_160_, lean_object* v_h_161_, lean_object* v_k_162_){
_start:
{
lean_object* v_res_163_; 
v_res_163_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim(v_motive__1_158_, v_ctorIdx_159_, v_t_160_, v_h_161_, v_k_162_);
lean_dec(v_ctorIdx_159_);
return v_res_163_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_plain_elim___redArg(lean_object* v_t_164_, lean_object* v_plain_165_){
_start:
{
lean_object* v___x_166_; 
v___x_166_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_164_, v_plain_165_);
return v___x_166_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_plain_elim(lean_object* v_motive__1_167_, lean_object* v_t_168_, lean_object* v_h_169_, lean_object* v_plain_170_){
_start:
{
lean_object* v___x_171_; 
v___x_171_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_168_, v_plain_170_);
return v___x_171_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_tvar_elim___redArg(lean_object* v_t_172_, lean_object* v_tvar_173_){
_start:
{
lean_object* v___x_174_; 
v___x_174_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_172_, v_tvar_173_);
return v___x_174_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_tvar_elim(lean_object* v_motive__1_175_, lean_object* v_t_176_, lean_object* v_h_177_, lean_object* v_tvar_178_){
_start:
{
lean_object* v___x_179_; 
v___x_179_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_176_, v_tvar_178_);
return v___x_179_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_node_elim___redArg(lean_object* v_t_180_, lean_object* v_node_181_){
_start:
{
lean_object* v___x_182_; 
v___x_182_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_180_, v_node_181_);
return v___x_182_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_node_elim(lean_object* v_motive__1_183_, lean_object* v_t_184_, lean_object* v_h_185_, lean_object* v_node_186_){
_start:
{
lean_object* v___x_187_; 
v___x_187_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_ctorElim___redArg(v_t_184_, v_node_186_);
return v___x_187_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape_default(void){
_start:
{
lean_object* v___x_188_; 
v___x_188_ = lean_box(0);
return v___x_188_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape(void){
_start:
{
lean_object* v___x_189_; 
v___x_189_ = lean_box(0);
return v___x_189_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq(lean_object* v_x_190_, lean_object* v_x_191_){
_start:
{
switch(lean_obj_tag(v_x_190_))
{
case 0:
{
if (lean_obj_tag(v_x_191_) == 0)
{
uint8_t v___x_192_; 
v___x_192_ = 1;
return v___x_192_;
}
else
{
uint8_t v___x_193_; 
v___x_193_ = 0;
return v___x_193_;
}
}
case 1:
{
if (lean_obj_tag(v_x_191_) == 1)
{
lean_object* v_idx_194_; lean_object* v_idx_195_; uint8_t v___x_196_; 
v_idx_194_ = lean_ctor_get(v_x_190_, 0);
v_idx_195_ = lean_ctor_get(v_x_191_, 0);
v___x_196_ = lean_nat_dec_eq(v_idx_194_, v_idx_195_);
return v___x_196_;
}
else
{
uint8_t v___x_197_; 
v___x_197_ = 0;
return v___x_197_;
}
}
default: 
{
if (lean_obj_tag(v_x_191_) == 2)
{
uint8_t v_mark_198_; lean_object* v_kids_199_; uint8_t v_mark_200_; lean_object* v_kids_201_; uint8_t v___x_202_; 
v_mark_198_ = lean_ctor_get_uint8(v_x_190_, sizeof(void*)*1);
v_kids_199_ = lean_ctor_get(v_x_190_, 0);
v_mark_200_ = lean_ctor_get_uint8(v_x_191_, sizeof(void*)*1);
v_kids_201_ = lean_ctor_get(v_x_191_, 0);
v___x_202_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v_mark_198_, v_mark_200_);
if (v___x_202_ == 0)
{
return v___x_202_;
}
else
{
lean_object* v___x_203_; lean_object* v___x_204_; uint8_t v___x_205_; 
v___x_203_ = lean_array_get_size(v_kids_199_);
v___x_204_ = lean_array_get_size(v_kids_201_);
v___x_205_ = lean_nat_dec_eq(v___x_203_, v___x_204_);
if (v___x_205_ == 0)
{
return v___x_205_;
}
else
{
uint8_t v___x_206_; 
v___x_206_ = l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg(v_kids_199_, v_kids_201_, v___x_203_);
return v___x_206_;
}
}
}
else
{
uint8_t v___x_207_; 
v___x_207_ = 0;
return v___x_207_;
}
}
}
}
}
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg(lean_object* v_xs_208_, lean_object* v_ys_209_, lean_object* v_x_210_){
_start:
{
lean_object* v_zero_211_; uint8_t v_isZero_212_; 
v_zero_211_ = lean_unsigned_to_nat(0u);
v_isZero_212_ = lean_nat_dec_eq(v_x_210_, v_zero_211_);
if (v_isZero_212_ == 1)
{
lean_dec(v_x_210_);
return v_isZero_212_;
}
else
{
lean_object* v_one_213_; lean_object* v_n_214_; lean_object* v___x_215_; lean_object* v___x_216_; uint8_t v___x_217_; 
v_one_213_ = lean_unsigned_to_nat(1u);
v_n_214_ = lean_nat_sub(v_x_210_, v_one_213_);
lean_dec(v_x_210_);
v___x_215_ = lean_array_fget_borrowed(v_xs_208_, v_n_214_);
v___x_216_ = lean_array_fget_borrowed(v_ys_209_, v_n_214_);
v___x_217_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq(v___x_215_, v___x_216_);
if (v___x_217_ == 0)
{
lean_dec(v_n_214_);
return v___x_217_;
}
else
{
v_x_210_ = v_n_214_;
goto _start;
}
}
}
}
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg___boxed(lean_object* v_xs_219_, lean_object* v_ys_220_, lean_object* v_x_221_){
_start:
{
uint8_t v_res_222_; lean_object* v_r_223_; 
v_res_222_ = l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg(v_xs_219_, v_ys_220_, v_x_221_);
lean_dec_ref(v_ys_220_);
lean_dec_ref(v_xs_219_);
v_r_223_ = lean_box(v_res_222_);
return v_r_223_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq___boxed(lean_object* v_x_224_, lean_object* v_x_225_){
_start:
{
uint8_t v_res_226_; lean_object* v_r_227_; 
v_res_226_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq(v_x_224_, v_x_225_);
lean_dec(v_x_225_);
lean_dec(v_x_224_);
v_r_227_ = lean_box(v_res_226_);
return v_r_227_;
}
}
LEAN_EXPORT uint8_t l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0(lean_object* v_xs_228_, lean_object* v_ys_229_, lean_object* v_hsz_230_, lean_object* v_x_231_, lean_object* v_x_232_){
_start:
{
uint8_t v___x_233_; 
v___x_233_ = l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___redArg(v_xs_228_, v_ys_229_, v_x_231_);
return v___x_233_;
}
}
LEAN_EXPORT lean_object* l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0___boxed(lean_object* v_xs_234_, lean_object* v_ys_235_, lean_object* v_hsz_236_, lean_object* v_x_237_, lean_object* v_x_238_){
_start:
{
uint8_t v_res_239_; lean_object* v_r_240_; 
v_res_239_ = l_Array_isEqvAux___at___00Lean_Compiler_LCNF_Uniqueness_instBEqTShape_beq_spec__0(v_xs_234_, v_ys_235_, v_hsz_236_, v_x_237_, v_x_238_);
lean_dec_ref(v_ys_235_);
lean_dec_ref(v_xs_234_);
v_r_240_ = lean_box(v_res_239_);
return v_r_240_;
}
}
LEAN_EXPORT lean_object* l_List_foldl___at___00List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1_spec__3(lean_object* v_x_264_, lean_object* v_x_265_, lean_object* v_x_266_){
_start:
{
if (lean_obj_tag(v_x_266_) == 0)
{
lean_dec(v_x_264_);
return v_x_265_;
}
else
{
lean_object* v_head_267_; lean_object* v_tail_268_; lean_object* v___x_270_; uint8_t v_isShared_271_; uint8_t v_isSharedCheck_279_; 
v_head_267_ = lean_ctor_get(v_x_266_, 0);
v_tail_268_ = lean_ctor_get(v_x_266_, 1);
v_isSharedCheck_279_ = !lean_is_exclusive(v_x_266_);
if (v_isSharedCheck_279_ == 0)
{
v___x_270_ = v_x_266_;
v_isShared_271_ = v_isSharedCheck_279_;
goto v_resetjp_269_;
}
else
{
lean_inc(v_tail_268_);
lean_inc(v_head_267_);
lean_dec(v_x_266_);
v___x_270_ = lean_box(0);
v_isShared_271_ = v_isSharedCheck_279_;
goto v_resetjp_269_;
}
v_resetjp_269_:
{
lean_object* v___x_273_; 
lean_inc(v_x_264_);
if (v_isShared_271_ == 0)
{
lean_ctor_set_tag(v___x_270_, 5);
lean_ctor_set(v___x_270_, 1, v_x_264_);
lean_ctor_set(v___x_270_, 0, v_x_265_);
v___x_273_ = v___x_270_;
goto v_reusejp_272_;
}
else
{
lean_object* v_reuseFailAlloc_278_; 
v_reuseFailAlloc_278_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v_reuseFailAlloc_278_, 0, v_x_265_);
lean_ctor_set(v_reuseFailAlloc_278_, 1, v_x_264_);
v___x_273_ = v_reuseFailAlloc_278_;
goto v_reusejp_272_;
}
v_reusejp_272_:
{
lean_object* v___x_274_; lean_object* v___x_275_; lean_object* v___x_276_; 
v___x_274_ = lean_unsigned_to_nat(0u);
v___x_275_ = l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(v_head_267_, v___x_274_);
v___x_276_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_276_, 0, v___x_273_);
lean_ctor_set(v___x_276_, 1, v___x_275_);
v_x_265_ = v___x_276_;
v_x_266_ = v_tail_268_;
goto _start;
}
}
}
}
}
LEAN_EXPORT lean_object* l_List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1(lean_object* v_x_280_, lean_object* v_x_281_, lean_object* v_x_282_){
_start:
{
if (lean_obj_tag(v_x_282_) == 0)
{
lean_dec(v_x_280_);
return v_x_281_;
}
else
{
lean_object* v_head_283_; lean_object* v_tail_284_; lean_object* v___x_286_; uint8_t v_isShared_287_; uint8_t v_isSharedCheck_295_; 
v_head_283_ = lean_ctor_get(v_x_282_, 0);
v_tail_284_ = lean_ctor_get(v_x_282_, 1);
v_isSharedCheck_295_ = !lean_is_exclusive(v_x_282_);
if (v_isSharedCheck_295_ == 0)
{
v___x_286_ = v_x_282_;
v_isShared_287_ = v_isSharedCheck_295_;
goto v_resetjp_285_;
}
else
{
lean_inc(v_tail_284_);
lean_inc(v_head_283_);
lean_dec(v_x_282_);
v___x_286_ = lean_box(0);
v_isShared_287_ = v_isSharedCheck_295_;
goto v_resetjp_285_;
}
v_resetjp_285_:
{
lean_object* v___x_289_; 
lean_inc(v_x_280_);
if (v_isShared_287_ == 0)
{
lean_ctor_set_tag(v___x_286_, 5);
lean_ctor_set(v___x_286_, 1, v_x_280_);
lean_ctor_set(v___x_286_, 0, v_x_281_);
v___x_289_ = v___x_286_;
goto v_reusejp_288_;
}
else
{
lean_object* v_reuseFailAlloc_294_; 
v_reuseFailAlloc_294_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v_reuseFailAlloc_294_, 0, v_x_281_);
lean_ctor_set(v_reuseFailAlloc_294_, 1, v_x_280_);
v___x_289_ = v_reuseFailAlloc_294_;
goto v_reusejp_288_;
}
v_reusejp_288_:
{
lean_object* v___x_290_; lean_object* v___x_291_; lean_object* v___x_292_; lean_object* v___x_293_; 
v___x_290_ = lean_unsigned_to_nat(0u);
v___x_291_ = l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(v_head_283_, v___x_290_);
v___x_292_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_292_, 0, v___x_289_);
lean_ctor_set(v___x_292_, 1, v___x_291_);
v___x_293_ = l_List_foldl___at___00List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1_spec__3(v_x_280_, v___x_292_, v_tail_284_);
return v___x_293_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0(lean_object* v_x_296_, lean_object* v_x_297_){
_start:
{
if (lean_obj_tag(v_x_296_) == 0)
{
lean_object* v___x_298_; 
lean_dec(v_x_297_);
v___x_298_ = lean_box(0);
return v___x_298_;
}
else
{
lean_object* v_tail_299_; 
v_tail_299_ = lean_ctor_get(v_x_296_, 1);
if (lean_obj_tag(v_tail_299_) == 0)
{
lean_object* v_head_300_; lean_object* v___x_301_; 
lean_dec(v_x_297_);
v_head_300_ = lean_ctor_get(v_x_296_, 0);
lean_inc(v_head_300_);
lean_dec_ref_known(v_x_296_, 2);
v___x_301_ = l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0___lam__0(v_head_300_);
return v___x_301_;
}
else
{
lean_object* v_head_302_; lean_object* v___x_303_; lean_object* v___x_304_; 
lean_inc(v_tail_299_);
v_head_302_ = lean_ctor_get(v_x_296_, 0);
lean_inc(v_head_302_);
lean_dec_ref_known(v_x_296_, 2);
v___x_303_ = l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0___lam__0(v_head_302_);
v___x_304_ = l_List_foldl___at___00Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0_spec__1(v_x_297_, v___x_303_, v_tail_299_);
return v___x_304_;
}
}
}
}
static lean_object* _init_l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5(void){
_start:
{
lean_object* v___x_306_; lean_object* v___x_307_; 
v___x_306_ = ((lean_object*)(l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__0));
v___x_307_ = lean_string_length(v___x_306_);
return v___x_307_;
}
}
static lean_object* _init_l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6(void){
_start:
{
lean_object* v___x_308_; lean_object* v___x_309_; 
v___x_308_ = lean_obj_once(&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5, &l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5_once, _init_l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__5);
v___x_309_ = lean_nat_to_int(v___x_308_);
return v___x_309_;
}
}
LEAN_EXPORT lean_object* l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0(lean_object* v_xs_318_){
_start:
{
lean_object* v___x_319_; lean_object* v___x_320_; uint8_t v___x_321_; 
v___x_319_ = lean_array_get_size(v_xs_318_);
v___x_320_ = lean_unsigned_to_nat(0u);
v___x_321_ = lean_nat_dec_eq(v___x_319_, v___x_320_);
if (v___x_321_ == 0)
{
lean_object* v___x_322_; lean_object* v___x_323_; lean_object* v___x_324_; lean_object* v___x_325_; lean_object* v___x_326_; lean_object* v___x_327_; lean_object* v___x_328_; lean_object* v___x_329_; lean_object* v___x_330_; lean_object* v___x_331_; 
v___x_322_ = lean_array_to_list(v_xs_318_);
v___x_323_ = ((lean_object*)(l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__3));
v___x_324_ = l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0(v___x_322_, v___x_323_);
v___x_325_ = lean_obj_once(&l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6, &l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6_once, _init_l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__6);
v___x_326_ = ((lean_object*)(l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__7));
v___x_327_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_327_, 0, v___x_326_);
lean_ctor_set(v___x_327_, 1, v___x_324_);
v___x_328_ = ((lean_object*)(l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__8));
v___x_329_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_329_, 0, v___x_327_);
lean_ctor_set(v___x_329_, 1, v___x_328_);
v___x_330_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_330_, 0, v___x_325_);
lean_ctor_set(v___x_330_, 1, v___x_329_);
v___x_331_ = l_Std_Format_fill(v___x_330_);
return v___x_331_;
}
else
{
lean_object* v___x_332_; 
lean_dec_ref(v_xs_318_);
v___x_332_ = ((lean_object*)(l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0___closed__10));
return v___x_332_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(lean_object* v_x_333_, lean_object* v_prec_334_){
_start:
{
lean_object* v___y_336_; 
switch(lean_obj_tag(v_x_333_))
{
case 0:
{
lean_object* v___x_342_; uint8_t v___x_343_; 
v___x_342_ = lean_unsigned_to_nat(1024u);
v___x_343_ = lean_nat_dec_le(v___x_342_, v_prec_334_);
if (v___x_343_ == 0)
{
lean_object* v___x_344_; 
v___x_344_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_336_ = v___x_344_;
goto v___jp_335_;
}
else
{
lean_object* v___x_345_; 
v___x_345_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_336_ = v___x_345_;
goto v___jp_335_;
}
}
case 1:
{
lean_object* v_idx_346_; lean_object* v___x_348_; uint8_t v_isShared_349_; uint8_t v_isSharedCheck_366_; 
v_idx_346_ = lean_ctor_get(v_x_333_, 0);
v_isSharedCheck_366_ = !lean_is_exclusive(v_x_333_);
if (v_isSharedCheck_366_ == 0)
{
v___x_348_ = v_x_333_;
v_isShared_349_ = v_isSharedCheck_366_;
goto v_resetjp_347_;
}
else
{
lean_inc(v_idx_346_);
lean_dec(v_x_333_);
v___x_348_ = lean_box(0);
v_isShared_349_ = v_isSharedCheck_366_;
goto v_resetjp_347_;
}
v_resetjp_347_:
{
lean_object* v___y_351_; lean_object* v___x_362_; uint8_t v___x_363_; 
v___x_362_ = lean_unsigned_to_nat(1024u);
v___x_363_ = lean_nat_dec_le(v___x_362_, v_prec_334_);
if (v___x_363_ == 0)
{
lean_object* v___x_364_; 
v___x_364_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_351_ = v___x_364_;
goto v___jp_350_;
}
else
{
lean_object* v___x_365_; 
v___x_365_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_351_ = v___x_365_;
goto v___jp_350_;
}
v___jp_350_:
{
lean_object* v___x_352_; lean_object* v___x_353_; lean_object* v___x_355_; 
v___x_352_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__4));
v___x_353_ = l_Nat_reprFast(v_idx_346_);
if (v_isShared_349_ == 0)
{
lean_ctor_set_tag(v___x_348_, 3);
lean_ctor_set(v___x_348_, 0, v___x_353_);
v___x_355_ = v___x_348_;
goto v_reusejp_354_;
}
else
{
lean_object* v_reuseFailAlloc_361_; 
v_reuseFailAlloc_361_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v_reuseFailAlloc_361_, 0, v___x_353_);
v___x_355_ = v_reuseFailAlloc_361_;
goto v_reusejp_354_;
}
v_reusejp_354_:
{
lean_object* v___x_356_; lean_object* v___x_357_; uint8_t v___x_358_; lean_object* v___x_359_; lean_object* v___x_360_; 
v___x_356_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_356_, 0, v___x_352_);
lean_ctor_set(v___x_356_, 1, v___x_355_);
lean_inc(v___y_351_);
v___x_357_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_357_, 0, v___y_351_);
lean_ctor_set(v___x_357_, 1, v___x_356_);
v___x_358_ = 0;
v___x_359_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_359_, 0, v___x_357_);
lean_ctor_set_uint8(v___x_359_, sizeof(void*)*1, v___x_358_);
v___x_360_ = l_Repr_addAppParen(v___x_359_, v_prec_334_);
return v___x_360_;
}
}
}
}
default: 
{
uint8_t v_mark_367_; lean_object* v_kids_368_; lean_object* v___x_370_; uint8_t v_isShared_371_; uint8_t v_isSharedCheck_392_; 
v_mark_367_ = lean_ctor_get_uint8(v_x_333_, sizeof(void*)*1);
v_kids_368_ = lean_ctor_get(v_x_333_, 0);
v_isSharedCheck_392_ = !lean_is_exclusive(v_x_333_);
if (v_isSharedCheck_392_ == 0)
{
v___x_370_ = v_x_333_;
v_isShared_371_ = v_isSharedCheck_392_;
goto v_resetjp_369_;
}
else
{
lean_inc(v_kids_368_);
lean_dec(v_x_333_);
v___x_370_ = lean_box(0);
v_isShared_371_ = v_isSharedCheck_392_;
goto v_resetjp_369_;
}
v_resetjp_369_:
{
lean_object* v___y_373_; lean_object* v___x_388_; uint8_t v___x_389_; 
v___x_388_ = lean_unsigned_to_nat(1024u);
v___x_389_ = lean_nat_dec_le(v___x_388_, v_prec_334_);
if (v___x_389_ == 0)
{
lean_object* v___x_390_; 
v___x_390_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_373_ = v___x_390_;
goto v___jp_372_;
}
else
{
lean_object* v___x_391_; 
v___x_391_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_373_ = v___x_391_;
goto v___jp_372_;
}
v___jp_372_:
{
lean_object* v___x_374_; lean_object* v___x_375_; lean_object* v___x_376_; lean_object* v___x_377_; lean_object* v___x_378_; lean_object* v___x_379_; lean_object* v___x_380_; lean_object* v___x_381_; lean_object* v___x_382_; uint8_t v___x_383_; lean_object* v___x_385_; 
v___x_374_ = lean_box(1);
v___x_375_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__7));
v___x_376_ = lean_unsigned_to_nat(1024u);
v___x_377_ = l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr(v_mark_367_, v___x_376_);
v___x_378_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_378_, 0, v___x_375_);
lean_ctor_set(v___x_378_, 1, v___x_377_);
v___x_379_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_379_, 0, v___x_378_);
lean_ctor_set(v___x_379_, 1, v___x_374_);
v___x_380_ = l_Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0(v_kids_368_);
v___x_381_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_381_, 0, v___x_379_);
lean_ctor_set(v___x_381_, 1, v___x_380_);
lean_inc(v___y_373_);
v___x_382_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_382_, 0, v___y_373_);
lean_ctor_set(v___x_382_, 1, v___x_381_);
v___x_383_ = 0;
if (v_isShared_371_ == 0)
{
lean_ctor_set_tag(v___x_370_, 6);
lean_ctor_set(v___x_370_, 0, v___x_382_);
v___x_385_ = v___x_370_;
goto v_reusejp_384_;
}
else
{
lean_object* v_reuseFailAlloc_387_; 
v_reuseFailAlloc_387_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v_reuseFailAlloc_387_, 0, v___x_382_);
v___x_385_ = v_reuseFailAlloc_387_;
goto v_reusejp_384_;
}
v_reusejp_384_:
{
lean_object* v___x_386_; 
lean_ctor_set_uint8(v___x_385_, sizeof(void*)*1, v___x_383_);
v___x_386_ = l_Repr_addAppParen(v___x_385_, v_prec_334_);
return v___x_386_;
}
}
}
}
}
v___jp_335_:
{
lean_object* v___x_337_; lean_object* v___x_338_; uint8_t v___x_339_; lean_object* v___x_340_; lean_object* v___x_341_; 
v___x_337_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___closed__1));
lean_inc(v___y_336_);
v___x_338_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_338_, 0, v___y_336_);
lean_ctor_set(v___x_338_, 1, v___x_337_);
v___x_339_ = 0;
v___x_340_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_340_, 0, v___x_338_);
lean_ctor_set_uint8(v___x_340_, sizeof(void*)*1, v___x_339_);
v___x_341_ = l_Repr_addAppParen(v___x_340_, v_prec_334_);
return v___x_341_;
}
}
}
LEAN_EXPORT lean_object* l_Std_Format_joinSep___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__0___lam__0(lean_object* v___y_393_){
_start:
{
lean_object* v___x_394_; lean_object* v___x_395_; 
v___x_394_ = lean_unsigned_to_nat(0u);
v___x_395_ = l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(v___y_393_, v___x_394_);
return v___x_395_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr___boxed(lean_object* v_x_396_, lean_object* v_prec_397_){
_start:
{
lean_object* v_res_398_; 
v_res_398_ = l_Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr(v_x_396_, v_prec_397_);
lean_dec(v_prec_397_);
return v_res_398_;
}
}
LEAN_EXPORT lean_object* l_Nat_cast___at___00Array_repr___at___00Lean_Compiler_LCNF_Uniqueness_instReprTShape_repr_spec__0_spec__1(lean_object* v_a_399_){
_start:
{
lean_object* v___x_400_; 
v___x_400_ = lean_nat_to_int(v_a_399_);
return v___x_400_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(lean_object* v_x_403_){
_start:
{
if (lean_obj_tag(v_x_403_) == 2)
{
uint8_t v_mark_404_; 
v_mark_404_ = lean_ctor_get_uint8(v_x_403_, sizeof(void*)*1);
return v_mark_404_;
}
else
{
uint8_t v___x_405_; 
v___x_405_ = 0;
return v___x_405_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_mark___boxed(lean_object* v_x_406_){
_start:
{
uint8_t v_res_407_; lean_object* v_r_408_; 
v_res_407_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(v_x_406_);
lean_dec(v_x_406_);
v_r_408_ = lean_box(v_res_407_);
return v_r_408_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(lean_object* v_x_409_){
_start:
{
if (lean_obj_tag(v_x_409_) == 2)
{
uint8_t v_mark_410_; lean_object* v_kids_411_; uint8_t v___x_412_; uint8_t v___x_413_; 
v_mark_410_ = lean_ctor_get_uint8(v_x_409_, sizeof(void*)*1);
v_kids_411_ = lean_ctor_get(v_x_409_, 0);
v___x_412_ = 0;
v___x_413_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v_mark_410_, v___x_412_);
if (v___x_413_ == 0)
{
uint8_t v___x_414_; 
v___x_414_ = 1;
return v___x_414_;
}
else
{
lean_object* v___x_415_; lean_object* v___x_416_; uint8_t v___x_417_; 
v___x_415_ = lean_unsigned_to_nat(0u);
v___x_416_ = lean_array_get_size(v_kids_411_);
v___x_417_ = lean_nat_dec_lt(v___x_415_, v___x_416_);
if (v___x_417_ == 0)
{
return v___x_417_;
}
else
{
if (v___x_417_ == 0)
{
return v___x_417_;
}
else
{
size_t v___x_418_; size_t v___x_419_; uint8_t v___x_420_; 
v___x_418_ = ((size_t)0ULL);
v___x_419_ = lean_usize_of_nat(v___x_416_);
v___x_420_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0(v_kids_411_, v___x_418_, v___x_419_);
return v___x_420_;
}
}
}
}
else
{
uint8_t v___x_421_; 
v___x_421_ = 0;
return v___x_421_;
}
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0(lean_object* v_as_422_, size_t v_i_423_, size_t v_stop_424_){
_start:
{
uint8_t v___x_425_; 
v___x_425_ = lean_usize_dec_eq(v_i_423_, v_stop_424_);
if (v___x_425_ == 0)
{
lean_object* v___x_426_; uint8_t v___x_427_; 
v___x_426_ = lean_array_uget_borrowed(v_as_422_, v_i_423_);
v___x_427_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(v___x_426_);
if (v___x_427_ == 0)
{
size_t v___x_428_; size_t v___x_429_; 
v___x_428_ = ((size_t)1ULL);
v___x_429_ = lean_usize_add(v_i_423_, v___x_428_);
v_i_423_ = v___x_429_;
goto _start;
}
else
{
return v___x_427_;
}
}
else
{
uint8_t v___x_431_; 
v___x_431_ = 0;
return v___x_431_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0___boxed(lean_object* v_as_432_, lean_object* v_i_433_, lean_object* v_stop_434_){
_start:
{
size_t v_i_boxed_435_; size_t v_stop_boxed_436_; uint8_t v_res_437_; lean_object* v_r_438_; 
v_i_boxed_435_ = lean_unbox_usize(v_i_433_);
lean_dec(v_i_433_);
v_stop_boxed_436_ = lean_unbox_usize(v_stop_434_);
lean_dec(v_stop_434_);
v_res_437_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0(v_as_432_, v_i_boxed_435_, v_stop_boxed_436_);
lean_dec_ref(v_as_432_);
v_r_438_ = lean_box(v_res_437_);
return v_r_438_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark___boxed(lean_object* v_x_439_){
_start:
{
uint8_t v_res_440_; lean_object* v_r_441_; 
v_res_440_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(v_x_439_);
lean_dec(v_x_439_);
v_r_441_ = lean_box(v_res_440_);
return v_r_441_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard(lean_object* v_x_442_){
_start:
{
if (lean_obj_tag(v_x_442_) == 2)
{
uint8_t v_mark_443_; lean_object* v_kids_444_; uint8_t v___x_445_; uint8_t v___x_446_; 
v_mark_443_ = lean_ctor_get_uint8(v_x_442_, sizeof(void*)*1);
v_kids_444_ = lean_ctor_get(v_x_442_, 0);
v___x_445_ = 2;
v___x_446_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v_mark_443_, v___x_445_);
if (v___x_446_ == 0)
{
lean_object* v___x_447_; lean_object* v___x_448_; uint8_t v___x_449_; 
v___x_447_ = lean_unsigned_to_nat(0u);
v___x_448_ = lean_array_get_size(v_kids_444_);
v___x_449_ = lean_nat_dec_lt(v___x_447_, v___x_448_);
if (v___x_449_ == 0)
{
return v___x_449_;
}
else
{
if (v___x_449_ == 0)
{
return v___x_449_;
}
else
{
size_t v___x_450_; size_t v___x_451_; uint8_t v___x_452_; 
v___x_450_ = ((size_t)0ULL);
v___x_451_ = lean_usize_of_nat(v___x_448_);
v___x_452_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0(v_kids_444_, v___x_450_, v___x_451_);
return v___x_452_;
}
}
}
else
{
return v___x_446_;
}
}
else
{
uint8_t v___x_453_; 
v___x_453_ = 0;
return v___x_453_;
}
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0(lean_object* v_as_454_, size_t v_i_455_, size_t v_stop_456_){
_start:
{
uint8_t v___x_457_; 
v___x_457_ = lean_usize_dec_eq(v_i_455_, v_stop_456_);
if (v___x_457_ == 0)
{
lean_object* v___x_458_; uint8_t v___x_459_; 
v___x_458_ = lean_array_uget_borrowed(v_as_454_, v_i_455_);
v___x_459_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard(v___x_458_);
if (v___x_459_ == 0)
{
size_t v___x_460_; size_t v___x_461_; 
v___x_460_ = ((size_t)1ULL);
v___x_461_ = lean_usize_add(v_i_455_, v___x_460_);
v_i_455_ = v___x_461_;
goto _start;
}
else
{
return v___x_459_;
}
}
else
{
uint8_t v___x_463_; 
v___x_463_ = 0;
return v___x_463_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0___boxed(lean_object* v_as_464_, lean_object* v_i_465_, lean_object* v_stop_466_){
_start:
{
size_t v_i_boxed_467_; size_t v_stop_boxed_468_; uint8_t v_res_469_; lean_object* v_r_470_; 
v_i_boxed_467_ = lean_unbox_usize(v_i_465_);
lean_dec(v_i_465_);
v_stop_boxed_468_ = lean_unbox_usize(v_stop_466_);
lean_dec(v_stop_466_);
v_res_469_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0(v_as_464_, v_i_boxed_467_, v_stop_boxed_468_);
lean_dec_ref(v_as_464_);
v_r_470_ = lean_box(v_res_469_);
return v_r_470_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard___boxed(lean_object* v_x_471_){
_start:
{
uint8_t v_res_472_; lean_object* v_r_473_; 
v_res_472_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasHard(v_x_471_);
lean_dec(v_x_471_);
v_r_473_ = lean_box(v_res_472_);
return v_r_473_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(lean_object* v_x_474_){
_start:
{
switch(lean_obj_tag(v_x_474_))
{
case 0:
{
uint8_t v___x_475_; 
v___x_475_ = 0;
return v___x_475_;
}
case 1:
{
uint8_t v___x_476_; 
v___x_476_ = 1;
return v___x_476_;
}
default: 
{
lean_object* v_kids_477_; lean_object* v___x_478_; lean_object* v___x_479_; uint8_t v___x_480_; 
v_kids_477_ = lean_ctor_get(v_x_474_, 0);
v___x_478_ = lean_unsigned_to_nat(0u);
v___x_479_ = lean_array_get_size(v_kids_477_);
v___x_480_ = lean_nat_dec_lt(v___x_478_, v___x_479_);
if (v___x_480_ == 0)
{
return v___x_480_;
}
else
{
if (v___x_480_ == 0)
{
return v___x_480_;
}
else
{
size_t v___x_481_; size_t v___x_482_; uint8_t v___x_483_; 
v___x_481_ = ((size_t)0ULL);
v___x_482_ = lean_usize_of_nat(v___x_479_);
v___x_483_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0(v_kids_477_, v___x_481_, v___x_482_);
return v___x_483_;
}
}
}
}
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0(lean_object* v_as_484_, size_t v_i_485_, size_t v_stop_486_){
_start:
{
uint8_t v___x_487_; 
v___x_487_ = lean_usize_dec_eq(v_i_485_, v_stop_486_);
if (v___x_487_ == 0)
{
lean_object* v___x_488_; uint8_t v___x_489_; 
v___x_488_ = lean_array_uget_borrowed(v_as_484_, v_i_485_);
v___x_489_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(v___x_488_);
if (v___x_489_ == 0)
{
size_t v___x_490_; size_t v___x_491_; 
v___x_490_ = ((size_t)1ULL);
v___x_491_ = lean_usize_add(v_i_485_, v___x_490_);
v_i_485_ = v___x_491_;
goto _start;
}
else
{
return v___x_489_;
}
}
else
{
uint8_t v___x_493_; 
v___x_493_ = 0;
return v___x_493_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0___boxed(lean_object* v_as_494_, lean_object* v_i_495_, lean_object* v_stop_496_){
_start:
{
size_t v_i_boxed_497_; size_t v_stop_boxed_498_; uint8_t v_res_499_; lean_object* v_r_500_; 
v_i_boxed_497_ = lean_unbox_usize(v_i_495_);
lean_dec(v_i_495_);
v_stop_boxed_498_ = lean_unbox_usize(v_stop_496_);
lean_dec(v_stop_496_);
v_res_499_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar_spec__0(v_as_494_, v_i_boxed_497_, v_stop_boxed_498_);
lean_dec_ref(v_as_494_);
v_r_500_ = lean_box(v_res_499_);
return v_r_500_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar___boxed(lean_object* v_x_501_){
_start:
{
uint8_t v_res_502_; lean_object* v_r_503_; 
v_res_502_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasTVar(v_x_501_);
lean_dec(v_x_501_);
v_r_503_ = lean_box(v_res_502_);
return v_r_503_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions(lean_object* v_i_504_, lean_object* v_x_505_){
_start:
{
switch(lean_obj_tag(v_x_505_))
{
case 0:
{
uint8_t v___x_506_; 
v___x_506_ = 0;
return v___x_506_;
}
case 1:
{
lean_object* v_idx_507_; uint8_t v___x_508_; 
v_idx_507_ = lean_ctor_get(v_x_505_, 0);
v___x_508_ = lean_nat_dec_eq(v_i_504_, v_idx_507_);
return v___x_508_;
}
default: 
{
lean_object* v_kids_509_; lean_object* v___x_510_; lean_object* v___x_511_; uint8_t v___x_512_; 
v_kids_509_ = lean_ctor_get(v_x_505_, 0);
v___x_510_ = lean_unsigned_to_nat(0u);
v___x_511_ = lean_array_get_size(v_kids_509_);
v___x_512_ = lean_nat_dec_lt(v___x_510_, v___x_511_);
if (v___x_512_ == 0)
{
return v___x_512_;
}
else
{
if (v___x_512_ == 0)
{
return v___x_512_;
}
else
{
size_t v___x_513_; size_t v___x_514_; uint8_t v___x_515_; 
v___x_513_ = ((size_t)0ULL);
v___x_514_ = lean_usize_of_nat(v___x_511_);
v___x_515_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0(v_i_504_, v_kids_509_, v___x_513_, v___x_514_);
return v___x_515_;
}
}
}
}
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0(lean_object* v_i_516_, lean_object* v_as_517_, size_t v_i_518_, size_t v_stop_519_){
_start:
{
uint8_t v___x_520_; 
v___x_520_ = lean_usize_dec_eq(v_i_518_, v_stop_519_);
if (v___x_520_ == 0)
{
lean_object* v___x_521_; uint8_t v___x_522_; 
v___x_521_ = lean_array_uget_borrowed(v_as_517_, v_i_518_);
v___x_522_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions(v_i_516_, v___x_521_);
if (v___x_522_ == 0)
{
size_t v___x_523_; size_t v___x_524_; 
v___x_523_ = ((size_t)1ULL);
v___x_524_ = lean_usize_add(v_i_518_, v___x_523_);
v_i_518_ = v___x_524_;
goto _start;
}
else
{
return v___x_522_;
}
}
else
{
uint8_t v___x_526_; 
v___x_526_ = 0;
return v___x_526_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0___boxed(lean_object* v_i_527_, lean_object* v_as_528_, lean_object* v_i_529_, lean_object* v_stop_530_){
_start:
{
size_t v_i_boxed_531_; size_t v_stop_boxed_532_; uint8_t v_res_533_; lean_object* v_r_534_; 
v_i_boxed_531_ = lean_unbox_usize(v_i_529_);
lean_dec(v_i_529_);
v_stop_boxed_532_ = lean_unbox_usize(v_stop_530_);
lean_dec(v_stop_530_);
v_res_533_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_mentions_spec__0(v_i_527_, v_as_528_, v_i_boxed_531_, v_stop_boxed_532_);
lean_dec_ref(v_as_528_);
lean_dec(v_i_527_);
v_r_534_ = lean_box(v_res_533_);
return v_r_534_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions___boxed(lean_object* v_i_535_, lean_object* v_x_536_){
_start:
{
uint8_t v_res_537_; lean_object* v_r_538_; 
v_res_537_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mentions(v_i_535_, v_x_536_);
lean_dec(v_x_536_);
lean_dec(v_i_535_);
v_r_538_ = lean_box(v_res_537_);
return v_r_538_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorIdx___impl(lean_object* v_x_539_){
_start:
{
lean_object* v___x_540_; 
v___x_540_ = lean_obj_tag_nat(v_x_539_);
return v___x_540_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorIdx___impl___boxed(lean_object* v_x_541_){
_start:
{
lean_object* v_res_542_; 
v_res_542_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorIdx___impl(v_x_541_);
lean_dec(v_x_541_);
return v_res_542_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(lean_object* v_t_543_, lean_object* v_k_544_){
_start:
{
if (lean_obj_tag(v_t_543_) == 2)
{
return v_k_544_;
}
else
{
lean_object* v_i_545_; lean_object* v___x_546_; 
v_i_545_ = lean_ctor_get(v_t_543_, 0);
lean_inc(v_i_545_);
lean_dec(v_t_543_);
v___x_546_ = lean_apply_1(v_k_544_, v_i_545_);
return v___x_546_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim(lean_object* v_motive_547_, lean_object* v_ctorIdx_548_, lean_object* v_t_549_, lean_object* v_h_550_, lean_object* v_k_551_){
_start:
{
lean_object* v___x_552_; 
v___x_552_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_549_, v_k_551_);
return v___x_552_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___boxed(lean_object* v_motive_553_, lean_object* v_ctorIdx_554_, lean_object* v_t_555_, lean_object* v_h_556_, lean_object* v_k_557_){
_start:
{
lean_object* v_res_558_; 
v_res_558_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim(v_motive_553_, v_ctorIdx_554_, v_t_555_, v_h_556_, v_k_557_);
lean_dec(v_ctorIdx_554_);
return v_res_558_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_param_elim___redArg(lean_object* v_t_559_, lean_object* v_param_560_){
_start:
{
lean_object* v___x_561_; 
v___x_561_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_559_, v_param_560_);
return v___x_561_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_param_elim(lean_object* v_motive_562_, lean_object* v_t_563_, lean_object* v_h_564_, lean_object* v_param_565_){
_start:
{
lean_object* v___x_566_; 
v___x_566_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_563_, v_param_565_);
return v___x_566_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_marked_elim___redArg(lean_object* v_t_567_, lean_object* v_marked_568_){
_start:
{
lean_object* v___x_569_; 
v___x_569_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_567_, v_marked_568_);
return v___x_569_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_marked_elim(lean_object* v_motive_570_, lean_object* v_t_571_, lean_object* v_h_572_, lean_object* v_marked_573_){
_start:
{
lean_object* v___x_574_; 
v___x_574_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_571_, v_marked_573_);
return v___x_574_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_untracked_elim___redArg(lean_object* v_t_575_, lean_object* v_untracked_576_){
_start:
{
lean_object* v___x_577_; 
v___x_577_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_575_, v_untracked_576_);
return v___x_577_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_FieldPos_untracked_elim(lean_object* v_motive_578_, lean_object* v_t_579_, lean_object* v_h_580_, lean_object* v_untracked_581_){
_start:
{
lean_object* v___x_582_; 
v___x_582_ = l_Lean_Compiler_LCNF_Uniqueness_FieldPos_ctorElim___redArg(v_t_579_, v_untracked_581_);
return v___x_582_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq(lean_object* v_x_587_, lean_object* v_x_588_){
_start:
{
switch(lean_obj_tag(v_x_587_))
{
case 0:
{
if (lean_obj_tag(v_x_588_) == 0)
{
lean_object* v_i_589_; lean_object* v_i_590_; uint8_t v___x_591_; 
v_i_589_ = lean_ctor_get(v_x_587_, 0);
v_i_590_ = lean_ctor_get(v_x_588_, 0);
v___x_591_ = lean_nat_dec_eq(v_i_589_, v_i_590_);
return v___x_591_;
}
else
{
uint8_t v___x_592_; 
v___x_592_ = 0;
return v___x_592_;
}
}
case 1:
{
if (lean_obj_tag(v_x_588_) == 1)
{
lean_object* v_k_593_; lean_object* v_k_594_; uint8_t v___x_595_; 
v_k_593_ = lean_ctor_get(v_x_587_, 0);
v_k_594_ = lean_ctor_get(v_x_588_, 0);
v___x_595_ = lean_nat_dec_eq(v_k_593_, v_k_594_);
return v___x_595_;
}
else
{
uint8_t v___x_596_; 
v___x_596_ = 0;
return v___x_596_;
}
}
default: 
{
if (lean_obj_tag(v_x_588_) == 2)
{
uint8_t v___x_597_; 
v___x_597_ = 1;
return v___x_597_;
}
else
{
uint8_t v___x_598_; 
v___x_598_ = 0;
return v___x_598_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq___boxed(lean_object* v_x_599_, lean_object* v_x_600_){
_start:
{
uint8_t v_res_601_; lean_object* v_r_602_; 
v_res_601_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqFieldPos_beq(v_x_599_, v_x_600_);
lean_dec(v_x_600_);
lean_dec(v_x_599_);
v_r_602_ = lean_box(v_res_601_);
return v_r_602_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr(lean_object* v_x_620_, lean_object* v_prec_621_){
_start:
{
lean_object* v___y_623_; 
switch(lean_obj_tag(v_x_620_))
{
case 0:
{
lean_object* v_i_629_; lean_object* v___x_631_; uint8_t v_isShared_632_; uint8_t v_isSharedCheck_649_; 
v_i_629_ = lean_ctor_get(v_x_620_, 0);
v_isSharedCheck_649_ = !lean_is_exclusive(v_x_620_);
if (v_isSharedCheck_649_ == 0)
{
v___x_631_ = v_x_620_;
v_isShared_632_ = v_isSharedCheck_649_;
goto v_resetjp_630_;
}
else
{
lean_inc(v_i_629_);
lean_dec(v_x_620_);
v___x_631_ = lean_box(0);
v_isShared_632_ = v_isSharedCheck_649_;
goto v_resetjp_630_;
}
v_resetjp_630_:
{
lean_object* v___y_634_; lean_object* v___x_645_; uint8_t v___x_646_; 
v___x_645_ = lean_unsigned_to_nat(1024u);
v___x_646_ = lean_nat_dec_le(v___x_645_, v_prec_621_);
if (v___x_646_ == 0)
{
lean_object* v___x_647_; 
v___x_647_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_634_ = v___x_647_;
goto v___jp_633_;
}
else
{
lean_object* v___x_648_; 
v___x_648_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_634_ = v___x_648_;
goto v___jp_633_;
}
v___jp_633_:
{
lean_object* v___x_635_; lean_object* v___x_636_; lean_object* v___x_638_; 
v___x_635_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__4));
v___x_636_ = l_Nat_reprFast(v_i_629_);
if (v_isShared_632_ == 0)
{
lean_ctor_set_tag(v___x_631_, 3);
lean_ctor_set(v___x_631_, 0, v___x_636_);
v___x_638_ = v___x_631_;
goto v_reusejp_637_;
}
else
{
lean_object* v_reuseFailAlloc_644_; 
v_reuseFailAlloc_644_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v_reuseFailAlloc_644_, 0, v___x_636_);
v___x_638_ = v_reuseFailAlloc_644_;
goto v_reusejp_637_;
}
v_reusejp_637_:
{
lean_object* v___x_639_; lean_object* v___x_640_; uint8_t v___x_641_; lean_object* v___x_642_; lean_object* v___x_643_; 
v___x_639_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_639_, 0, v___x_635_);
lean_ctor_set(v___x_639_, 1, v___x_638_);
lean_inc(v___y_634_);
v___x_640_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_640_, 0, v___y_634_);
lean_ctor_set(v___x_640_, 1, v___x_639_);
v___x_641_ = 0;
v___x_642_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_642_, 0, v___x_640_);
lean_ctor_set_uint8(v___x_642_, sizeof(void*)*1, v___x_641_);
v___x_643_ = l_Repr_addAppParen(v___x_642_, v_prec_621_);
return v___x_643_;
}
}
}
}
case 1:
{
lean_object* v_k_650_; lean_object* v___x_652_; uint8_t v_isShared_653_; uint8_t v_isSharedCheck_670_; 
v_k_650_ = lean_ctor_get(v_x_620_, 0);
v_isSharedCheck_670_ = !lean_is_exclusive(v_x_620_);
if (v_isSharedCheck_670_ == 0)
{
v___x_652_ = v_x_620_;
v_isShared_653_ = v_isSharedCheck_670_;
goto v_resetjp_651_;
}
else
{
lean_inc(v_k_650_);
lean_dec(v_x_620_);
v___x_652_ = lean_box(0);
v_isShared_653_ = v_isSharedCheck_670_;
goto v_resetjp_651_;
}
v_resetjp_651_:
{
lean_object* v___y_655_; lean_object* v___x_666_; uint8_t v___x_667_; 
v___x_666_ = lean_unsigned_to_nat(1024u);
v___x_667_ = lean_nat_dec_le(v___x_666_, v_prec_621_);
if (v___x_667_ == 0)
{
lean_object* v___x_668_; 
v___x_668_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_655_ = v___x_668_;
goto v___jp_654_;
}
else
{
lean_object* v___x_669_; 
v___x_669_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_655_ = v___x_669_;
goto v___jp_654_;
}
v___jp_654_:
{
lean_object* v___x_656_; lean_object* v___x_657_; lean_object* v___x_659_; 
v___x_656_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__7));
v___x_657_ = l_Nat_reprFast(v_k_650_);
if (v_isShared_653_ == 0)
{
lean_ctor_set_tag(v___x_652_, 3);
lean_ctor_set(v___x_652_, 0, v___x_657_);
v___x_659_ = v___x_652_;
goto v_reusejp_658_;
}
else
{
lean_object* v_reuseFailAlloc_665_; 
v_reuseFailAlloc_665_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v_reuseFailAlloc_665_, 0, v___x_657_);
v___x_659_ = v_reuseFailAlloc_665_;
goto v_reusejp_658_;
}
v_reusejp_658_:
{
lean_object* v___x_660_; lean_object* v___x_661_; uint8_t v___x_662_; lean_object* v___x_663_; lean_object* v___x_664_; 
v___x_660_ = lean_alloc_ctor(5, 2, 0);
lean_ctor_set(v___x_660_, 0, v___x_656_);
lean_ctor_set(v___x_660_, 1, v___x_659_);
lean_inc(v___y_655_);
v___x_661_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_661_, 0, v___y_655_);
lean_ctor_set(v___x_661_, 1, v___x_660_);
v___x_662_ = 0;
v___x_663_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_663_, 0, v___x_661_);
lean_ctor_set_uint8(v___x_663_, sizeof(void*)*1, v___x_662_);
v___x_664_ = l_Repr_addAppParen(v___x_663_, v_prec_621_);
return v___x_664_;
}
}
}
}
default: 
{
lean_object* v___x_671_; uint8_t v___x_672_; 
v___x_671_ = lean_unsigned_to_nat(1024u);
v___x_672_ = lean_nat_dec_le(v___x_671_, v_prec_621_);
if (v___x_672_ == 0)
{
lean_object* v___x_673_; 
v___x_673_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__6);
v___y_623_ = v___x_673_;
goto v___jp_622_;
}
else
{
lean_object* v___x_674_; 
v___x_674_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instReprMark_repr___closed__7);
v___y_623_ = v___x_674_;
goto v___jp_622_;
}
}
}
v___jp_622_:
{
lean_object* v___x_624_; lean_object* v___x_625_; uint8_t v___x_626_; lean_object* v___x_627_; lean_object* v___x_628_; 
v___x_624_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___closed__1));
lean_inc(v___y_623_);
v___x_625_ = lean_alloc_ctor(4, 2, 0);
lean_ctor_set(v___x_625_, 0, v___y_623_);
lean_ctor_set(v___x_625_, 1, v___x_624_);
v___x_626_ = 0;
v___x_627_ = lean_alloc_ctor(6, 1, 1);
lean_ctor_set(v___x_627_, 0, v___x_625_);
lean_ctor_set_uint8(v___x_627_, sizeof(void*)*1, v___x_626_);
v___x_628_ = l_Repr_addAppParen(v___x_627_, v_prec_621_);
return v___x_628_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr___boxed(lean_object* v_x_675_, lean_object* v_prec_676_){
_start:
{
lean_object* v_res_677_; 
v_res_677_ = l_Lean_Compiler_LCNF_Uniqueness_instReprFieldPos_repr(v_x_675_, v_prec_676_);
lean_dec(v_prec_676_);
return v_res_677_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_numKids(lean_object* v_l_687_){
_start:
{
lean_object* v_numParams_688_; lean_object* v_marked_689_; lean_object* v___x_690_; lean_object* v___x_691_; 
v_numParams_688_ = lean_ctor_get(v_l_687_, 0);
v_marked_689_ = lean_ctor_get(v_l_687_, 1);
v___x_690_ = lean_array_get_size(v_marked_689_);
v___x_691_ = lean_nat_add(v_numParams_688_, v___x_690_);
return v___x_691_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_numKids___boxed(lean_object* v_l_692_){
_start:
{
lean_object* v_res_693_; 
v_res_693_ = l_Lean_Compiler_LCNF_Uniqueness_IndLayout_numKids(v_l_692_);
lean_dec_ref(v_l_692_);
return v_res_693_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0(lean_object* v_ctorName_697_, lean_object* v_as_698_, size_t v_sz_699_, size_t v_i_700_, lean_object* v_b_701_){
_start:
{
uint8_t v___x_702_; 
v___x_702_ = lean_usize_dec_lt(v_i_700_, v_sz_699_);
if (v___x_702_ == 0)
{
lean_inc_ref(v_b_701_);
return v_b_701_;
}
else
{
lean_object* v_a_703_; lean_object* v_fst_704_; lean_object* v_snd_705_; lean_object* v___x_707_; uint8_t v_isShared_708_; uint8_t v_isSharedCheck_720_; 
v_a_703_ = lean_array_uget(v_as_698_, v_i_700_);
v_fst_704_ = lean_ctor_get(v_a_703_, 0);
v_snd_705_ = lean_ctor_get(v_a_703_, 1);
v_isSharedCheck_720_ = !lean_is_exclusive(v_a_703_);
if (v_isSharedCheck_720_ == 0)
{
v___x_707_ = v_a_703_;
v_isShared_708_ = v_isSharedCheck_720_;
goto v_resetjp_706_;
}
else
{
lean_inc(v_snd_705_);
lean_inc(v_fst_704_);
lean_dec(v_a_703_);
v___x_707_ = lean_box(0);
v_isShared_708_ = v_isSharedCheck_720_;
goto v_resetjp_706_;
}
v_resetjp_706_:
{
lean_object* v___x_709_; uint8_t v___x_710_; 
v___x_709_ = lean_box(0);
v___x_710_ = lean_name_eq(v_fst_704_, v_ctorName_697_);
lean_dec(v_fst_704_);
if (v___x_710_ == 0)
{
lean_object* v___x_711_; size_t v___x_712_; size_t v___x_713_; 
lean_del_object(v___x_707_);
lean_dec(v_snd_705_);
v___x_711_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___closed__0));
v___x_712_ = ((size_t)1ULL);
v___x_713_ = lean_usize_add(v_i_700_, v___x_712_);
v_i_700_ = v___x_713_;
v_b_701_ = v___x_711_;
goto _start;
}
else
{
lean_object* v___x_715_; lean_object* v___x_716_; lean_object* v___x_718_; 
v___x_715_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_715_, 0, v_snd_705_);
v___x_716_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_716_, 0, v___x_715_);
if (v_isShared_708_ == 0)
{
lean_ctor_set(v___x_707_, 1, v___x_709_);
lean_ctor_set(v___x_707_, 0, v___x_716_);
v___x_718_ = v___x_707_;
goto v_reusejp_717_;
}
else
{
lean_object* v_reuseFailAlloc_719_; 
v_reuseFailAlloc_719_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_719_, 0, v___x_716_);
lean_ctor_set(v_reuseFailAlloc_719_, 1, v___x_709_);
v___x_718_ = v_reuseFailAlloc_719_;
goto v_reusejp_717_;
}
v_reusejp_717_:
{
return v___x_718_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___boxed(lean_object* v_ctorName_721_, lean_object* v_as_722_, lean_object* v_sz_723_, lean_object* v_i_724_, lean_object* v_b_725_){
_start:
{
size_t v_sz_boxed_726_; size_t v_i_boxed_727_; lean_object* v_res_728_; 
v_sz_boxed_726_ = lean_unbox_usize(v_sz_723_);
lean_dec(v_sz_723_);
v_i_boxed_727_ = lean_unbox_usize(v_i_724_);
lean_dec(v_i_724_);
v_res_728_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0(v_ctorName_721_, v_as_722_, v_sz_boxed_726_, v_i_boxed_727_, v_b_725_);
lean_dec_ref(v_b_725_);
lean_dec_ref(v_as_722_);
lean_dec(v_ctorName_721_);
return v_res_728_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(lean_object* v_l_729_, lean_object* v_ctorName_730_){
_start:
{
lean_object* v_ctors_731_; lean_object* v___x_732_; lean_object* v___x_733_; size_t v_sz_734_; size_t v___x_735_; lean_object* v___x_736_; lean_object* v_fst_737_; 
v_ctors_731_ = lean_ctor_get(v_l_729_, 2);
v___x_732_ = lean_box(0);
v___x_733_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0___closed__0));
v_sz_734_ = lean_array_size(v_ctors_731_);
v___x_735_ = ((size_t)0ULL);
v___x_736_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f_spec__0(v_ctorName_730_, v_ctors_731_, v_sz_734_, v___x_735_, v___x_733_);
v_fst_737_ = lean_ctor_get(v___x_736_, 0);
lean_inc(v_fst_737_);
lean_dec_ref(v___x_736_);
if (lean_obj_tag(v_fst_737_) == 0)
{
return v___x_732_;
}
else
{
lean_object* v_val_738_; 
v_val_738_ = lean_ctor_get(v_fst_737_, 0);
lean_inc(v_val_738_);
lean_dec_ref_known(v_fst_737_, 1);
return v_val_738_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f___boxed(lean_object* v_l_739_, lean_object* v_ctorName_740_){
_start:
{
lean_object* v_res_741_; 
v_res_741_ = l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(v_l_739_, v_ctorName_740_);
lean_dec(v_ctorName_740_);
lean_dec_ref(v_l_739_);
return v_res_741_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Contract_hasMark(lean_object* v_c_750_){
_start:
{
lean_object* v_params_751_; lean_object* v_result_752_; uint8_t v___x_753_; 
v_params_751_ = lean_ctor_get(v_c_750_, 0);
v_result_752_ = lean_ctor_get(v_c_750_, 3);
v___x_753_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(v_result_752_);
if (v___x_753_ == 0)
{
lean_object* v___x_754_; lean_object* v___x_755_; uint8_t v___x_756_; 
v___x_754_ = lean_unsigned_to_nat(0u);
v___x_755_ = lean_array_get_size(v_params_751_);
v___x_756_ = lean_nat_dec_lt(v___x_754_, v___x_755_);
if (v___x_756_ == 0)
{
return v___x_756_;
}
else
{
if (v___x_756_ == 0)
{
return v___x_756_;
}
else
{
size_t v___x_757_; size_t v___x_758_; uint8_t v___x_759_; 
v___x_757_ = ((size_t)0ULL);
v___x_758_ = lean_usize_of_nat(v___x_755_);
v___x_759_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasMark_spec__0(v_params_751_, v___x_757_, v___x_758_);
return v___x_759_;
}
}
}
else
{
return v___x_753_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Contract_hasMark___boxed(lean_object* v_c_760_){
_start:
{
uint8_t v_res_761_; lean_object* v_r_762_; 
v_res_761_ = l_Lean_Compiler_LCNF_Uniqueness_Contract_hasMark(v_c_760_);
lean_dec_ref(v_c_760_);
v_r_762_ = lean_box(v_res_761_);
return v_r_762_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Contract_hasHardParam(lean_object* v_c_763_){
_start:
{
lean_object* v_params_764_; lean_object* v___x_765_; lean_object* v___x_766_; uint8_t v___x_767_; 
v_params_764_ = lean_ctor_get(v_c_763_, 0);
v___x_765_ = lean_unsigned_to_nat(0u);
v___x_766_ = lean_array_get_size(v_params_764_);
v___x_767_ = lean_nat_dec_lt(v___x_765_, v___x_766_);
if (v___x_767_ == 0)
{
return v___x_767_;
}
else
{
if (v___x_767_ == 0)
{
return v___x_767_;
}
else
{
size_t v___x_768_; size_t v___x_769_; uint8_t v___x_770_; 
v___x_768_ = ((size_t)0ULL);
v___x_769_ = lean_usize_of_nat(v___x_766_);
v___x_770_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_TShape_hasHard_spec__0(v_params_764_, v___x_768_, v___x_769_);
return v___x_770_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Contract_hasHardParam___boxed(lean_object* v_c_771_){
_start:
{
uint8_t v_res_772_; lean_object* v_r_773_; 
v_res_772_ = l_Lean_Compiler_LCNF_Uniqueness_Contract_hasHardParam(v_c_771_);
lean_dec_ref(v_c_771_);
v_r_773_ = lean_box(v_res_772_);
return v_r_773_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks(lean_object* v_type_783_, uint8_t v_m_784_){
_start:
{
lean_object* v___x_785_; lean_object* v___x_786_; 
v___x_785_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1));
v___x_786_ = l_Lean_annotation_x3f(v___x_785_, v_type_783_);
if (lean_obj_tag(v___x_786_) == 0)
{
lean_object* v___x_787_; lean_object* v___x_788_; 
v___x_787_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__3));
v___x_788_ = l_Lean_annotation_x3f(v___x_787_, v_type_783_);
if (lean_obj_tag(v___x_788_) == 0)
{
lean_object* v___x_789_; lean_object* v___x_790_; 
v___x_789_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__5));
v___x_790_ = l_Lean_annotation_x3f(v___x_789_, v_type_783_);
if (lean_obj_tag(v___x_790_) == 0)
{
lean_object* v___x_791_; lean_object* v___x_792_; 
v___x_791_ = lean_box(v_m_784_);
v___x_792_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_792_, 0, v_type_783_);
lean_ctor_set(v___x_792_, 1, v___x_791_);
return v___x_792_;
}
else
{
lean_object* v_val_793_; 
lean_dec_ref(v_type_783_);
v_val_793_ = lean_ctor_get(v___x_790_, 0);
lean_inc(v_val_793_);
lean_dec_ref_known(v___x_790_, 1);
v_type_783_ = v_val_793_;
goto _start;
}
}
else
{
lean_object* v_val_795_; uint8_t v___x_796_; uint8_t v___x_797_; 
lean_dec_ref(v_type_783_);
v_val_795_ = lean_ctor_get(v___x_788_, 0);
lean_inc(v_val_795_);
lean_dec_ref_known(v___x_788_, 1);
v___x_796_ = 1;
v___x_797_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_max(v_m_784_, v___x_796_);
v_type_783_ = v_val_795_;
v_m_784_ = v___x_797_;
goto _start;
}
}
else
{
lean_object* v_val_799_; uint8_t v___x_800_; 
lean_dec_ref(v_type_783_);
v_val_799_ = lean_ctor_get(v___x_786_, 0);
lean_inc(v_val_799_);
lean_dec_ref_known(v___x_786_, 1);
v___x_800_ = 2;
v_type_783_ = v_val_799_;
v_m_784_ = v___x_800_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_peelMarks___boxed(lean_object* v_type_802_, lean_object* v_m_803_){
_start:
{
uint8_t v_m_boxed_804_; lean_object* v_res_805_; 
v_m_boxed_804_ = lean_unbox(v_m_803_);
v_res_805_ = l_Lean_Compiler_LCNF_Uniqueness_peelMarks(v_type_802_, v_m_boxed_804_);
return v_res_805_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0(lean_object* v_e_806_){
_start:
{
lean_object* v___x_807_; lean_object* v___x_808_; 
v___x_807_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1));
v___x_808_ = l_Lean_annotation_x3f(v___x_807_, v_e_806_);
if (lean_obj_tag(v___x_808_) == 0)
{
lean_object* v___x_809_; lean_object* v___x_810_; 
v___x_809_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__3));
v___x_810_ = l_Lean_annotation_x3f(v___x_809_, v_e_806_);
if (lean_obj_tag(v___x_810_) == 0)
{
uint8_t v___x_811_; 
v___x_811_ = 0;
return v___x_811_;
}
else
{
uint8_t v___x_812_; 
lean_dec_ref_known(v___x_810_, 1);
v___x_812_ = 1;
return v___x_812_;
}
}
else
{
uint8_t v___x_813_; 
lean_dec_ref_known(v___x_808_, 1);
v___x_813_ = 1;
return v___x_813_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0___boxed(lean_object* v_e_814_){
_start:
{
uint8_t v_res_815_; lean_object* v_r_816_; 
v_res_815_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___lam__0(v_e_814_);
lean_dec_ref(v_e_814_);
v_r_816_ = lean_box(v_res_815_);
return v_r_816_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_mentionsMark(lean_object* v_type_818_){
_start:
{
lean_object* v___f_819_; lean_object* v___x_820_; 
v___f_819_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___closed__0));
v___x_820_ = lean_find_expr(v___f_819_, v_type_818_);
if (lean_obj_tag(v___x_820_) == 0)
{
uint8_t v___x_821_; 
v___x_821_ = 0;
return v___x_821_;
}
else
{
uint8_t v___x_822_; 
lean_dec_ref_known(v___x_820_, 1);
v___x_822_ = 1;
return v___x_822_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMark___boxed(lean_object* v_type_823_){
_start:
{
uint8_t v_res_824_; lean_object* v_r_825_; 
v_res_824_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMark(v_type_823_);
lean_dec_ref(v_type_823_);
v_r_825_ = lean_box(v_res_824_);
return v_r_825_;
}
}
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0(lean_object* v_name_826_, lean_object* v_decl_827_, lean_object* v_ref_828_){
_start:
{
lean_object* v_defValue_830_; lean_object* v_descr_831_; lean_object* v_deprecation_x3f_832_; lean_object* v___x_833_; uint8_t v___x_834_; lean_object* v___x_835_; lean_object* v___x_836_; 
v_defValue_830_ = lean_ctor_get(v_decl_827_, 0);
v_descr_831_ = lean_ctor_get(v_decl_827_, 1);
v_deprecation_x3f_832_ = lean_ctor_get(v_decl_827_, 2);
v___x_833_ = lean_alloc_ctor(1, 0, 1);
v___x_834_ = lean_unbox(v_defValue_830_);
lean_ctor_set_uint8(v___x_833_, 0, v___x_834_);
lean_inc(v_deprecation_x3f_832_);
lean_inc_ref(v_descr_831_);
lean_inc_n(v_name_826_, 2);
v___x_835_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_835_, 0, v_name_826_);
lean_ctor_set(v___x_835_, 1, v_ref_828_);
lean_ctor_set(v___x_835_, 2, v___x_833_);
lean_ctor_set(v___x_835_, 3, v_descr_831_);
lean_ctor_set(v___x_835_, 4, v_deprecation_x3f_832_);
v___x_836_ = lean_register_option(v_name_826_, v___x_835_);
if (lean_obj_tag(v___x_836_) == 0)
{
lean_object* v___x_838_; uint8_t v_isShared_839_; uint8_t v_isSharedCheck_844_; 
v_isSharedCheck_844_ = !lean_is_exclusive(v___x_836_);
if (v_isSharedCheck_844_ == 0)
{
lean_object* v_unused_845_; 
v_unused_845_ = lean_ctor_get(v___x_836_, 0);
lean_dec(v_unused_845_);
v___x_838_ = v___x_836_;
v_isShared_839_ = v_isSharedCheck_844_;
goto v_resetjp_837_;
}
else
{
lean_dec(v___x_836_);
v___x_838_ = lean_box(0);
v_isShared_839_ = v_isSharedCheck_844_;
goto v_resetjp_837_;
}
v_resetjp_837_:
{
lean_object* v___x_840_; lean_object* v___x_842_; 
lean_inc(v_defValue_830_);
v___x_840_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_840_, 0, v_name_826_);
lean_ctor_set(v___x_840_, 1, v_defValue_830_);
if (v_isShared_839_ == 0)
{
lean_ctor_set(v___x_838_, 0, v___x_840_);
v___x_842_ = v___x_838_;
goto v_reusejp_841_;
}
else
{
lean_object* v_reuseFailAlloc_843_; 
v_reuseFailAlloc_843_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_843_, 0, v___x_840_);
v___x_842_ = v_reuseFailAlloc_843_;
goto v_reusejp_841_;
}
v_reusejp_841_:
{
return v___x_842_;
}
}
}
else
{
lean_object* v_a_846_; lean_object* v___x_848_; uint8_t v_isShared_849_; uint8_t v_isSharedCheck_853_; 
lean_dec(v_name_826_);
v_a_846_ = lean_ctor_get(v___x_836_, 0);
v_isSharedCheck_853_ = !lean_is_exclusive(v___x_836_);
if (v_isSharedCheck_853_ == 0)
{
v___x_848_ = v___x_836_;
v_isShared_849_ = v_isSharedCheck_853_;
goto v_resetjp_847_;
}
else
{
lean_inc(v_a_846_);
lean_dec(v___x_836_);
v___x_848_ = lean_box(0);
v_isShared_849_ = v_isSharedCheck_853_;
goto v_resetjp_847_;
}
v_resetjp_847_:
{
lean_object* v___x_851_; 
if (v_isShared_849_ == 0)
{
v___x_851_ = v___x_848_;
goto v_reusejp_850_;
}
else
{
lean_object* v_reuseFailAlloc_852_; 
v_reuseFailAlloc_852_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_852_, 0, v_a_846_);
v___x_851_ = v_reuseFailAlloc_852_;
goto v_reusejp_850_;
}
v_reusejp_850_:
{
return v___x_851_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0___boxed(lean_object* v_name_854_, lean_object* v_decl_855_, lean_object* v_ref_856_, lean_object* v_a_857_){
_start:
{
lean_object* v_res_858_; 
v_res_858_ = l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0(v_name_854_, v_decl_855_, v_ref_856_);
lean_dec_ref(v_decl_855_);
return v_res_858_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_(){
_start:
{
lean_object* v___x_884_; lean_object* v___x_885_; lean_object* v___x_886_; lean_object* v___x_887_; 
v___x_884_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_));
v___x_885_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_));
v___x_886_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_));
v___x_887_ = l_Lean_Option_register___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4__spec__0(v___x_884_, v___x_885_, v___x_886_);
return v___x_887_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4____boxed(lean_object* v_a_888_){
_start:
{
lean_object* v_res_889_; 
v_res_889_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_();
return v_res_889_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0(void){
_start:
{
lean_object* v___x_890_; 
v___x_890_ = l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
return v___x_890_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1(void){
_start:
{
lean_object* v___x_891_; lean_object* v___x_892_; 
v___x_891_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0);
v___x_892_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_892_, 0, v___x_891_);
return v___x_892_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3(void){
_start:
{
lean_object* v___x_895_; lean_object* v___x_896_; lean_object* v___x_897_; lean_object* v___x_898_; 
v___x_895_ = lean_box(0);
v___x_896_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__2));
v___x_897_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__1);
v___x_898_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v___x_898_, 0, v___x_897_);
lean_ctor_set(v___x_898_, 1, v___x_897_);
lean_ctor_set(v___x_898_, 2, v___x_896_);
lean_ctor_set(v___x_898_, 3, v___x_895_);
lean_ctor_set(v___x_898_, 4, v___x_897_);
lean_ctor_set(v___x_898_, 5, v___x_897_);
return v___x_898_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default(void){
_start:
{
lean_object* v___x_899_; 
v___x_899_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3);
return v___x_899_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache(void){
_start:
{
lean_object* v___x_900_; 
v___x_900_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
return v___x_900_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(lean_object* v_x_901_, lean_object* v_x_902_, lean_object* v_x_903_, lean_object* v_s_904_){
_start:
{
lean_inc_ref(v_s_904_);
return v_s_904_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object* v_x_905_, lean_object* v_x_906_, lean_object* v_x_907_, lean_object* v_s_908_){
_start:
{
lean_object* v_res_909_; 
v_res_909_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(v_x_905_, v_x_906_, v_x_907_, v_s_908_);
lean_dec_ref(v_s_908_);
lean_dec(v_x_907_);
lean_dec_ref(v_x_906_);
lean_dec_ref(v_x_905_);
return v_res_909_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(lean_object* v___x_910_){
_start:
{
lean_object* v___x_912_; 
v___x_912_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_912_, 0, v___x_910_);
return v___x_912_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object* v___x_913_, lean_object* v___y_914_){
_start:
{
lean_object* v_res_915_; 
v_res_915_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(v___x_913_);
return v_res_915_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___x_917_; lean_object* v___f_918_; 
v___x_917_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__3);
v___f_918_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed), 2, 1);
lean_closure_set(v___f_918_, 0, v___x_917_);
return v___f_918_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_(){
_start:
{
lean_object* v___f_929_; lean_object* v___x_930_; lean_object* v___x_931_; lean_object* v___x_932_; uint8_t v___x_933_; lean_object* v___x_934_; 
v___f_929_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_);
v___x_930_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_));
v___x_931_ = lean_box(0);
v___x_932_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_));
v___x_933_ = 0;
v___x_934_ = l_Lean_registerEnvExtension___redArg(v___f_929_, v___x_930_, v___x_931_, v___x_932_, v___x_933_, v___x_933_);
return v___x_934_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2____boxed(lean_object* v_a_935_){
_start:
{
lean_object* v_res_936_; 
v_res_936_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_();
return v_res_936_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5___redArg(lean_object* v_x_937_, lean_object* v_x_938_, lean_object* v_x_939_, lean_object* v_x_940_){
_start:
{
lean_object* v_ks_941_; lean_object* v_vs_942_; lean_object* v___x_944_; uint8_t v_isShared_945_; uint8_t v_isSharedCheck_966_; 
v_ks_941_ = lean_ctor_get(v_x_937_, 0);
v_vs_942_ = lean_ctor_get(v_x_937_, 1);
v_isSharedCheck_966_ = !lean_is_exclusive(v_x_937_);
if (v_isSharedCheck_966_ == 0)
{
v___x_944_ = v_x_937_;
v_isShared_945_ = v_isSharedCheck_966_;
goto v_resetjp_943_;
}
else
{
lean_inc(v_vs_942_);
lean_inc(v_ks_941_);
lean_dec(v_x_937_);
v___x_944_ = lean_box(0);
v_isShared_945_ = v_isSharedCheck_966_;
goto v_resetjp_943_;
}
v_resetjp_943_:
{
lean_object* v___x_946_; uint8_t v___x_947_; 
v___x_946_ = lean_array_get_size(v_ks_941_);
v___x_947_ = lean_nat_dec_lt(v_x_938_, v___x_946_);
if (v___x_947_ == 0)
{
lean_object* v___x_948_; lean_object* v___x_949_; lean_object* v___x_951_; 
lean_dec(v_x_938_);
v___x_948_ = lean_array_push(v_ks_941_, v_x_939_);
v___x_949_ = lean_array_push(v_vs_942_, v_x_940_);
if (v_isShared_945_ == 0)
{
lean_ctor_set(v___x_944_, 1, v___x_949_);
lean_ctor_set(v___x_944_, 0, v___x_948_);
v___x_951_ = v___x_944_;
goto v_reusejp_950_;
}
else
{
lean_object* v_reuseFailAlloc_952_; 
v_reuseFailAlloc_952_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_952_, 0, v___x_948_);
lean_ctor_set(v_reuseFailAlloc_952_, 1, v___x_949_);
v___x_951_ = v_reuseFailAlloc_952_;
goto v_reusejp_950_;
}
v_reusejp_950_:
{
return v___x_951_;
}
}
else
{
lean_object* v_k_x27_953_; uint8_t v___x_954_; 
v_k_x27_953_ = lean_array_fget_borrowed(v_ks_941_, v_x_938_);
v___x_954_ = lean_name_eq(v_x_939_, v_k_x27_953_);
if (v___x_954_ == 0)
{
lean_object* v___x_956_; 
if (v_isShared_945_ == 0)
{
v___x_956_ = v___x_944_;
goto v_reusejp_955_;
}
else
{
lean_object* v_reuseFailAlloc_960_; 
v_reuseFailAlloc_960_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_960_, 0, v_ks_941_);
lean_ctor_set(v_reuseFailAlloc_960_, 1, v_vs_942_);
v___x_956_ = v_reuseFailAlloc_960_;
goto v_reusejp_955_;
}
v_reusejp_955_:
{
lean_object* v___x_957_; lean_object* v___x_958_; 
v___x_957_ = lean_unsigned_to_nat(1u);
v___x_958_ = lean_nat_add(v_x_938_, v___x_957_);
lean_dec(v_x_938_);
v_x_937_ = v___x_956_;
v_x_938_ = v___x_958_;
goto _start;
}
}
else
{
lean_object* v___x_961_; lean_object* v___x_962_; lean_object* v___x_964_; 
v___x_961_ = lean_array_fset(v_ks_941_, v_x_938_, v_x_939_);
v___x_962_ = lean_array_fset(v_vs_942_, v_x_938_, v_x_940_);
lean_dec(v_x_938_);
if (v_isShared_945_ == 0)
{
lean_ctor_set(v___x_944_, 1, v___x_962_);
lean_ctor_set(v___x_944_, 0, v___x_961_);
v___x_964_ = v___x_944_;
goto v_reusejp_963_;
}
else
{
lean_object* v_reuseFailAlloc_965_; 
v_reuseFailAlloc_965_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_965_, 0, v___x_961_);
lean_ctor_set(v_reuseFailAlloc_965_, 1, v___x_962_);
v___x_964_ = v_reuseFailAlloc_965_;
goto v_reusejp_963_;
}
v_reusejp_963_:
{
return v___x_964_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2___redArg(lean_object* v_n_967_, lean_object* v_k_968_, lean_object* v_v_969_){
_start:
{
lean_object* v___x_970_; lean_object* v___x_971_; 
v___x_970_ = lean_unsigned_to_nat(0u);
v___x_971_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5___redArg(v_n_967_, v___x_970_, v_k_968_, v_v_969_);
return v___x_971_;
}
}
static lean_object* _init_l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0(void){
_start:
{
lean_object* v___x_972_; 
v___x_972_ = l_Lean_PersistentHashMap_mkEmptyEntries___redArg();
return v___x_972_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(lean_object* v_x_973_, size_t v_x_974_, size_t v_x_975_, lean_object* v_x_976_, lean_object* v_x_977_){
_start:
{
if (lean_obj_tag(v_x_973_) == 0)
{
lean_object* v_es_978_; size_t v___x_979_; size_t v___x_980_; lean_object* v_j_981_; lean_object* v___x_982_; uint8_t v___x_983_; 
v_es_978_ = lean_ctor_get(v_x_973_, 0);
v___x_979_ = ((size_t)31ULL);
v___x_980_ = lean_usize_land(v_x_974_, v___x_979_);
v_j_981_ = lean_usize_to_nat(v___x_980_);
v___x_982_ = lean_array_get_size(v_es_978_);
v___x_983_ = lean_nat_dec_lt(v_j_981_, v___x_982_);
if (v___x_983_ == 0)
{
lean_dec(v_j_981_);
lean_dec(v_x_977_);
lean_dec(v_x_976_);
return v_x_973_;
}
else
{
lean_object* v___x_985_; uint8_t v_isShared_986_; uint8_t v_isSharedCheck_1022_; 
lean_inc_ref(v_es_978_);
v_isSharedCheck_1022_ = !lean_is_exclusive(v_x_973_);
if (v_isSharedCheck_1022_ == 0)
{
lean_object* v_unused_1023_; 
v_unused_1023_ = lean_ctor_get(v_x_973_, 0);
lean_dec(v_unused_1023_);
v___x_985_ = v_x_973_;
v_isShared_986_ = v_isSharedCheck_1022_;
goto v_resetjp_984_;
}
else
{
lean_dec(v_x_973_);
v___x_985_ = lean_box(0);
v_isShared_986_ = v_isSharedCheck_1022_;
goto v_resetjp_984_;
}
v_resetjp_984_:
{
lean_object* v_v_987_; lean_object* v___x_988_; lean_object* v_xs_x27_989_; lean_object* v___y_991_; 
v_v_987_ = lean_array_fget(v_es_978_, v_j_981_);
v___x_988_ = lean_box(0);
v_xs_x27_989_ = lean_array_fset(v_es_978_, v_j_981_, v___x_988_);
switch(lean_obj_tag(v_v_987_))
{
case 0:
{
lean_object* v_key_996_; lean_object* v_val_997_; lean_object* v___x_999_; uint8_t v_isShared_1000_; uint8_t v_isSharedCheck_1007_; 
v_key_996_ = lean_ctor_get(v_v_987_, 0);
v_val_997_ = lean_ctor_get(v_v_987_, 1);
v_isSharedCheck_1007_ = !lean_is_exclusive(v_v_987_);
if (v_isSharedCheck_1007_ == 0)
{
v___x_999_ = v_v_987_;
v_isShared_1000_ = v_isSharedCheck_1007_;
goto v_resetjp_998_;
}
else
{
lean_inc(v_val_997_);
lean_inc(v_key_996_);
lean_dec(v_v_987_);
v___x_999_ = lean_box(0);
v_isShared_1000_ = v_isSharedCheck_1007_;
goto v_resetjp_998_;
}
v_resetjp_998_:
{
uint8_t v___x_1001_; 
v___x_1001_ = lean_name_eq(v_x_976_, v_key_996_);
if (v___x_1001_ == 0)
{
lean_object* v___x_1002_; lean_object* v___x_1003_; 
lean_del_object(v___x_999_);
v___x_1002_ = l_Lean_PersistentHashMap_mkCollisionNode___redArg(v_key_996_, v_val_997_, v_x_976_, v_x_977_);
v___x_1003_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1003_, 0, v___x_1002_);
v___y_991_ = v___x_1003_;
goto v___jp_990_;
}
else
{
lean_object* v___x_1005_; 
lean_dec(v_val_997_);
lean_dec(v_key_996_);
if (v_isShared_1000_ == 0)
{
lean_ctor_set(v___x_999_, 1, v_x_977_);
lean_ctor_set(v___x_999_, 0, v_x_976_);
v___x_1005_ = v___x_999_;
goto v_reusejp_1004_;
}
else
{
lean_object* v_reuseFailAlloc_1006_; 
v_reuseFailAlloc_1006_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1006_, 0, v_x_976_);
lean_ctor_set(v_reuseFailAlloc_1006_, 1, v_x_977_);
v___x_1005_ = v_reuseFailAlloc_1006_;
goto v_reusejp_1004_;
}
v_reusejp_1004_:
{
v___y_991_ = v___x_1005_;
goto v___jp_990_;
}
}
}
}
case 1:
{
lean_object* v_node_1008_; lean_object* v___x_1010_; uint8_t v_isShared_1011_; uint8_t v_isSharedCheck_1020_; 
v_node_1008_ = lean_ctor_get(v_v_987_, 0);
v_isSharedCheck_1020_ = !lean_is_exclusive(v_v_987_);
if (v_isSharedCheck_1020_ == 0)
{
v___x_1010_ = v_v_987_;
v_isShared_1011_ = v_isSharedCheck_1020_;
goto v_resetjp_1009_;
}
else
{
lean_inc(v_node_1008_);
lean_dec(v_v_987_);
v___x_1010_ = lean_box(0);
v_isShared_1011_ = v_isSharedCheck_1020_;
goto v_resetjp_1009_;
}
v_resetjp_1009_:
{
size_t v___x_1012_; size_t v___x_1013_; size_t v___x_1014_; size_t v___x_1015_; lean_object* v___x_1016_; lean_object* v___x_1018_; 
v___x_1012_ = ((size_t)5ULL);
v___x_1013_ = lean_usize_shift_right(v_x_974_, v___x_1012_);
v___x_1014_ = ((size_t)1ULL);
v___x_1015_ = lean_usize_add(v_x_975_, v___x_1014_);
v___x_1016_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(v_node_1008_, v___x_1013_, v___x_1015_, v_x_976_, v_x_977_);
if (v_isShared_1011_ == 0)
{
lean_ctor_set(v___x_1010_, 0, v___x_1016_);
v___x_1018_ = v___x_1010_;
goto v_reusejp_1017_;
}
else
{
lean_object* v_reuseFailAlloc_1019_; 
v_reuseFailAlloc_1019_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1019_, 0, v___x_1016_);
v___x_1018_ = v_reuseFailAlloc_1019_;
goto v_reusejp_1017_;
}
v_reusejp_1017_:
{
v___y_991_ = v___x_1018_;
goto v___jp_990_;
}
}
}
default: 
{
lean_object* v___x_1021_; 
v___x_1021_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1021_, 0, v_x_976_);
lean_ctor_set(v___x_1021_, 1, v_x_977_);
v___y_991_ = v___x_1021_;
goto v___jp_990_;
}
}
v___jp_990_:
{
lean_object* v___x_992_; lean_object* v___x_994_; 
v___x_992_ = lean_array_fset(v_xs_x27_989_, v_j_981_, v___y_991_);
lean_dec(v_j_981_);
if (v_isShared_986_ == 0)
{
lean_ctor_set(v___x_985_, 0, v___x_992_);
v___x_994_ = v___x_985_;
goto v_reusejp_993_;
}
else
{
lean_object* v_reuseFailAlloc_995_; 
v_reuseFailAlloc_995_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_995_, 0, v___x_992_);
v___x_994_ = v_reuseFailAlloc_995_;
goto v_reusejp_993_;
}
v_reusejp_993_:
{
return v___x_994_;
}
}
}
}
}
else
{
lean_object* v_ks_1024_; lean_object* v_vs_1025_; lean_object* v___x_1027_; uint8_t v_isShared_1028_; uint8_t v_isSharedCheck_1043_; 
v_ks_1024_ = lean_ctor_get(v_x_973_, 0);
v_vs_1025_ = lean_ctor_get(v_x_973_, 1);
v_isSharedCheck_1043_ = !lean_is_exclusive(v_x_973_);
if (v_isSharedCheck_1043_ == 0)
{
v___x_1027_ = v_x_973_;
v_isShared_1028_ = v_isSharedCheck_1043_;
goto v_resetjp_1026_;
}
else
{
lean_inc(v_vs_1025_);
lean_inc(v_ks_1024_);
lean_dec(v_x_973_);
v___x_1027_ = lean_box(0);
v_isShared_1028_ = v_isSharedCheck_1043_;
goto v_resetjp_1026_;
}
v_resetjp_1026_:
{
lean_object* v___x_1030_; 
if (v_isShared_1028_ == 0)
{
v___x_1030_ = v___x_1027_;
goto v_reusejp_1029_;
}
else
{
lean_object* v_reuseFailAlloc_1042_; 
v_reuseFailAlloc_1042_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1042_, 0, v_ks_1024_);
lean_ctor_set(v_reuseFailAlloc_1042_, 1, v_vs_1025_);
v___x_1030_ = v_reuseFailAlloc_1042_;
goto v_reusejp_1029_;
}
v_reusejp_1029_:
{
lean_object* v_newNode_1031_; size_t v___x_1032_; uint8_t v___x_1033_; 
v_newNode_1031_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2___redArg(v___x_1030_, v_x_976_, v_x_977_);
v___x_1032_ = ((size_t)7ULL);
v___x_1033_ = lean_usize_dec_le(v___x_1032_, v_x_975_);
if (v___x_1033_ == 0)
{
lean_object* v___x_1034_; lean_object* v___x_1035_; uint8_t v___x_1036_; 
v___x_1034_ = l_Lean_PersistentHashMap_getCollisionNodeSize___redArg(v_newNode_1031_);
v___x_1035_ = lean_unsigned_to_nat(4u);
v___x_1036_ = lean_nat_dec_lt(v___x_1034_, v___x_1035_);
lean_dec(v___x_1034_);
if (v___x_1036_ == 0)
{
lean_object* v_ks_1037_; lean_object* v_vs_1038_; lean_object* v___x_1039_; lean_object* v___x_1040_; lean_object* v___x_1041_; 
v_ks_1037_ = lean_ctor_get(v_newNode_1031_, 0);
lean_inc_ref(v_ks_1037_);
v_vs_1038_ = lean_ctor_get(v_newNode_1031_, 1);
lean_inc_ref(v_vs_1038_);
lean_dec_ref(v_newNode_1031_);
v___x_1039_ = lean_unsigned_to_nat(0u);
v___x_1040_ = lean_obj_once(&l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0, &l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0_once, _init_l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___closed__0);
v___x_1041_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg(v_x_975_, v_ks_1037_, v_vs_1038_, v___x_1039_, v___x_1040_);
lean_dec_ref(v_vs_1038_);
lean_dec_ref(v_ks_1037_);
return v___x_1041_;
}
else
{
return v_newNode_1031_;
}
}
else
{
return v_newNode_1031_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg(size_t v_depth_1044_, lean_object* v_keys_1045_, lean_object* v_vals_1046_, lean_object* v_i_1047_, lean_object* v_entries_1048_){
_start:
{
lean_object* v___x_1049_; uint8_t v___x_1050_; 
v___x_1049_ = lean_array_get_size(v_keys_1045_);
v___x_1050_ = lean_nat_dec_lt(v_i_1047_, v___x_1049_);
if (v___x_1050_ == 0)
{
lean_dec(v_i_1047_);
return v_entries_1048_;
}
else
{
lean_object* v_k_1051_; lean_object* v_v_1052_; uint64_t v___y_1054_; 
v_k_1051_ = lean_array_fget_borrowed(v_keys_1045_, v_i_1047_);
v_v_1052_ = lean_array_fget_borrowed(v_vals_1046_, v_i_1047_);
if (lean_obj_tag(v_k_1051_) == 0)
{
uint64_t v___x_1065_; 
v___x_1065_ = 1723ULL;
v___y_1054_ = v___x_1065_;
goto v___jp_1053_;
}
else
{
uint64_t v_hash_1066_; 
v_hash_1066_ = lean_ctor_get_uint64(v_k_1051_, sizeof(void*)*2);
v___y_1054_ = v_hash_1066_;
goto v___jp_1053_;
}
v___jp_1053_:
{
size_t v_h_1055_; size_t v___x_1056_; lean_object* v___x_1057_; size_t v___x_1058_; size_t v___x_1059_; size_t v___x_1060_; size_t v_h_1061_; lean_object* v___x_1062_; lean_object* v___x_1063_; 
v_h_1055_ = lean_uint64_to_usize(v___y_1054_);
v___x_1056_ = ((size_t)5ULL);
v___x_1057_ = lean_unsigned_to_nat(1u);
v___x_1058_ = ((size_t)1ULL);
v___x_1059_ = lean_usize_sub(v_depth_1044_, v___x_1058_);
v___x_1060_ = lean_usize_mul(v___x_1056_, v___x_1059_);
v_h_1061_ = lean_usize_shift_right(v_h_1055_, v___x_1060_);
v___x_1062_ = lean_nat_add(v_i_1047_, v___x_1057_);
lean_dec(v_i_1047_);
lean_inc(v_v_1052_);
lean_inc(v_k_1051_);
v___x_1063_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(v_entries_1048_, v_h_1061_, v_depth_1044_, v_k_1051_, v_v_1052_);
v_i_1047_ = v___x_1062_;
v_entries_1048_ = v___x_1063_;
goto _start;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg___boxed(lean_object* v_depth_1067_, lean_object* v_keys_1068_, lean_object* v_vals_1069_, lean_object* v_i_1070_, lean_object* v_entries_1071_){
_start:
{
size_t v_depth_boxed_1072_; lean_object* v_res_1073_; 
v_depth_boxed_1072_ = lean_unbox_usize(v_depth_1067_);
lean_dec(v_depth_1067_);
v_res_1073_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg(v_depth_boxed_1072_, v_keys_1068_, v_vals_1069_, v_i_1070_, v_entries_1071_);
lean_dec_ref(v_vals_1069_);
lean_dec_ref(v_keys_1068_);
return v_res_1073_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg___boxed(lean_object* v_x_1074_, lean_object* v_x_1075_, lean_object* v_x_1076_, lean_object* v_x_1077_, lean_object* v_x_1078_){
_start:
{
size_t v_x_2204__boxed_1079_; size_t v_x_2205__boxed_1080_; lean_object* v_res_1081_; 
v_x_2204__boxed_1079_ = lean_unbox_usize(v_x_1075_);
lean_dec(v_x_1075_);
v_x_2205__boxed_1080_ = lean_unbox_usize(v_x_1076_);
lean_dec(v_x_1076_);
v_res_1081_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(v_x_1074_, v_x_2204__boxed_1079_, v_x_2205__boxed_1080_, v_x_1077_, v_x_1078_);
return v_res_1081_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(lean_object* v_x_1082_, lean_object* v_x_1083_, lean_object* v_x_1084_){
_start:
{
uint64_t v___y_1086_; 
if (lean_obj_tag(v_x_1083_) == 0)
{
uint64_t v___x_1090_; 
v___x_1090_ = 1723ULL;
v___y_1086_ = v___x_1090_;
goto v___jp_1085_;
}
else
{
uint64_t v_hash_1091_; 
v_hash_1091_ = lean_ctor_get_uint64(v_x_1083_, sizeof(void*)*2);
v___y_1086_ = v_hash_1091_;
goto v___jp_1085_;
}
v___jp_1085_:
{
size_t v___x_1087_; size_t v___x_1088_; lean_object* v___x_1089_; 
v___x_1087_ = lean_uint64_to_usize(v___y_1086_);
v___x_1088_ = ((size_t)1ULL);
v___x_1089_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(v_x_1082_, v___x_1087_, v___x_1088_, v_x_1083_, v_x_1084_);
return v___x_1089_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0(lean_object* v_declName_1092_, uint8_t v_b_1093_, lean_object* v_s_1094_){
_start:
{
lean_object* v_layouts_1095_; lean_object* v_contracts_1096_; lean_object* v_batch_1097_; lean_object* v_batchDemands_x3f_1098_; lean_object* v_markedDefs_1099_; lean_object* v_uniqueResults_1100_; lean_object* v___x_1102_; uint8_t v_isShared_1103_; uint8_t v_isSharedCheck_1109_; 
v_layouts_1095_ = lean_ctor_get(v_s_1094_, 0);
v_contracts_1096_ = lean_ctor_get(v_s_1094_, 1);
v_batch_1097_ = lean_ctor_get(v_s_1094_, 2);
v_batchDemands_x3f_1098_ = lean_ctor_get(v_s_1094_, 3);
v_markedDefs_1099_ = lean_ctor_get(v_s_1094_, 4);
v_uniqueResults_1100_ = lean_ctor_get(v_s_1094_, 5);
v_isSharedCheck_1109_ = !lean_is_exclusive(v_s_1094_);
if (v_isSharedCheck_1109_ == 0)
{
v___x_1102_ = v_s_1094_;
v_isShared_1103_ = v_isSharedCheck_1109_;
goto v_resetjp_1101_;
}
else
{
lean_inc(v_uniqueResults_1100_);
lean_inc(v_markedDefs_1099_);
lean_inc(v_batchDemands_x3f_1098_);
lean_inc(v_batch_1097_);
lean_inc(v_contracts_1096_);
lean_inc(v_layouts_1095_);
lean_dec(v_s_1094_);
v___x_1102_ = lean_box(0);
v_isShared_1103_ = v_isSharedCheck_1109_;
goto v_resetjp_1101_;
}
v_resetjp_1101_:
{
lean_object* v___x_1104_; lean_object* v___x_1105_; lean_object* v___x_1107_; 
v___x_1104_ = lean_box(v_b_1093_);
v___x_1105_ = l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(v_markedDefs_1099_, v_declName_1092_, v___x_1104_);
if (v_isShared_1103_ == 0)
{
lean_ctor_set(v___x_1102_, 4, v___x_1105_);
v___x_1107_ = v___x_1102_;
goto v_reusejp_1106_;
}
else
{
lean_object* v_reuseFailAlloc_1108_; 
v_reuseFailAlloc_1108_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_1108_, 0, v_layouts_1095_);
lean_ctor_set(v_reuseFailAlloc_1108_, 1, v_contracts_1096_);
lean_ctor_set(v_reuseFailAlloc_1108_, 2, v_batch_1097_);
lean_ctor_set(v_reuseFailAlloc_1108_, 3, v_batchDemands_x3f_1098_);
lean_ctor_set(v_reuseFailAlloc_1108_, 4, v___x_1105_);
lean_ctor_set(v_reuseFailAlloc_1108_, 5, v_uniqueResults_1100_);
v___x_1107_ = v_reuseFailAlloc_1108_;
goto v_reusejp_1106_;
}
v_reusejp_1106_:
{
return v___x_1107_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0___boxed(lean_object* v_declName_1110_, lean_object* v_b_1111_, lean_object* v_s_1112_){
_start:
{
uint8_t v_b_boxed_1113_; lean_object* v_res_1114_; 
v_b_boxed_1113_ = lean_unbox(v_b_1111_);
v_res_1114_ = l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0(v_declName_1110_, v_b_boxed_1113_, v_s_1112_);
return v_res_1114_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg(lean_object* v_keys_1115_, lean_object* v_vals_1116_, lean_object* v_i_1117_, lean_object* v_k_1118_){
_start:
{
lean_object* v___x_1119_; uint8_t v___x_1120_; 
v___x_1119_ = lean_array_get_size(v_keys_1115_);
v___x_1120_ = lean_nat_dec_lt(v_i_1117_, v___x_1119_);
if (v___x_1120_ == 0)
{
lean_object* v___x_1121_; 
lean_dec(v_i_1117_);
v___x_1121_ = lean_box(0);
return v___x_1121_;
}
else
{
lean_object* v_k_x27_1122_; uint8_t v___x_1123_; 
v_k_x27_1122_ = lean_array_fget_borrowed(v_keys_1115_, v_i_1117_);
v___x_1123_ = lean_name_eq(v_k_1118_, v_k_x27_1122_);
if (v___x_1123_ == 0)
{
lean_object* v___x_1124_; lean_object* v___x_1125_; 
v___x_1124_ = lean_unsigned_to_nat(1u);
v___x_1125_ = lean_nat_add(v_i_1117_, v___x_1124_);
lean_dec(v_i_1117_);
v_i_1117_ = v___x_1125_;
goto _start;
}
else
{
lean_object* v___x_1127_; lean_object* v___x_1128_; 
v___x_1127_ = lean_array_fget_borrowed(v_vals_1116_, v_i_1117_);
lean_dec(v_i_1117_);
lean_inc(v___x_1127_);
v___x_1128_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1128_, 0, v___x_1127_);
return v___x_1128_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg___boxed(lean_object* v_keys_1129_, lean_object* v_vals_1130_, lean_object* v_i_1131_, lean_object* v_k_1132_){
_start:
{
lean_object* v_res_1133_; 
v_res_1133_ = l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg(v_keys_1129_, v_vals_1130_, v_i_1131_, v_k_1132_);
lean_dec(v_k_1132_);
lean_dec_ref(v_vals_1130_);
lean_dec_ref(v_keys_1129_);
return v_res_1133_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg(lean_object* v_x_1134_, size_t v_x_1135_, lean_object* v_x_1136_){
_start:
{
if (lean_obj_tag(v_x_1134_) == 0)
{
lean_object* v_es_1137_; lean_object* v___x_1138_; size_t v___x_1139_; size_t v___x_1140_; lean_object* v_j_1141_; lean_object* v___x_1142_; 
v_es_1137_ = lean_ctor_get(v_x_1134_, 0);
v___x_1138_ = lean_box(2);
v___x_1139_ = ((size_t)31ULL);
v___x_1140_ = lean_usize_land(v_x_1135_, v___x_1139_);
v_j_1141_ = lean_usize_to_nat(v___x_1140_);
v___x_1142_ = lean_array_get_borrowed(v___x_1138_, v_es_1137_, v_j_1141_);
lean_dec(v_j_1141_);
switch(lean_obj_tag(v___x_1142_))
{
case 0:
{
lean_object* v_key_1143_; lean_object* v_val_1144_; uint8_t v___x_1145_; 
v_key_1143_ = lean_ctor_get(v___x_1142_, 0);
v_val_1144_ = lean_ctor_get(v___x_1142_, 1);
v___x_1145_ = lean_name_eq(v_x_1136_, v_key_1143_);
if (v___x_1145_ == 0)
{
lean_object* v___x_1146_; 
v___x_1146_ = lean_box(0);
return v___x_1146_;
}
else
{
lean_object* v___x_1147_; 
lean_inc(v_val_1144_);
v___x_1147_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1147_, 0, v_val_1144_);
return v___x_1147_;
}
}
case 1:
{
lean_object* v_node_1148_; size_t v___x_1149_; size_t v___x_1150_; 
v_node_1148_ = lean_ctor_get(v___x_1142_, 0);
v___x_1149_ = ((size_t)5ULL);
v___x_1150_ = lean_usize_shift_right(v_x_1135_, v___x_1149_);
v_x_1134_ = v_node_1148_;
v_x_1135_ = v___x_1150_;
goto _start;
}
default: 
{
lean_object* v___x_1152_; 
v___x_1152_ = lean_box(0);
return v___x_1152_;
}
}
}
else
{
lean_object* v_ks_1153_; lean_object* v_vs_1154_; lean_object* v___x_1155_; lean_object* v___x_1156_; 
v_ks_1153_ = lean_ctor_get(v_x_1134_, 0);
v_vs_1154_ = lean_ctor_get(v_x_1134_, 1);
v___x_1155_ = lean_unsigned_to_nat(0u);
v___x_1156_ = l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg(v_ks_1153_, v_vs_1154_, v___x_1155_, v_x_1136_);
return v___x_1156_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg___boxed(lean_object* v_x_1157_, lean_object* v_x_1158_, lean_object* v_x_1159_){
_start:
{
size_t v_x_2412__boxed_1160_; lean_object* v_res_1161_; 
v_x_2412__boxed_1160_ = lean_unbox_usize(v_x_1158_);
lean_dec(v_x_1158_);
v_res_1161_ = l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg(v_x_1157_, v_x_2412__boxed_1160_, v_x_1159_);
lean_dec(v_x_1159_);
lean_dec_ref(v_x_1157_);
return v_res_1161_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(lean_object* v_x_1162_, lean_object* v_x_1163_){
_start:
{
uint64_t v___y_1165_; 
if (lean_obj_tag(v_x_1163_) == 0)
{
uint64_t v___x_1168_; 
v___x_1168_ = 1723ULL;
v___y_1165_ = v___x_1168_;
goto v___jp_1164_;
}
else
{
uint64_t v_hash_1169_; 
v_hash_1169_ = lean_ctor_get_uint64(v_x_1163_, sizeof(void*)*2);
v___y_1165_ = v_hash_1169_;
goto v___jp_1164_;
}
v___jp_1164_:
{
size_t v___x_1166_; lean_object* v___x_1167_; 
v___x_1166_ = lean_uint64_to_usize(v___y_1165_);
v___x_1167_ = l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg(v_x_1162_, v___x_1166_, v_x_1163_);
return v___x_1167_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg___boxed(lean_object* v_x_1170_, lean_object* v_x_1171_){
_start:
{
lean_object* v_res_1172_; 
v_res_1172_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_x_1170_, v_x_1171_);
lean_dec(v_x_1171_);
lean_dec_ref(v_x_1170_);
return v_res_1172_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0(void){
_start:
{
lean_object* v___x_1173_; lean_object* v___x_1174_; 
v___x_1173_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0);
v___x_1174_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1174_, 0, v___x_1173_);
return v___x_1174_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1(void){
_start:
{
lean_object* v___x_1175_; lean_object* v___x_1176_; 
v___x_1175_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__0);
v___x_1176_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1176_, 0, v___x_1175_);
lean_ctor_set(v___x_1176_, 1, v___x_1175_);
return v___x_1176_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(lean_object* v_type_1177_, lean_object* v_a_1178_, lean_object* v_a_1179_){
_start:
{
uint8_t v___x_1181_; 
v___x_1181_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMark(v_type_1177_);
if (v___x_1181_ == 0)
{
lean_object* v___x_1182_; lean_object* v___x_1183_; lean_object* v___x_1184_; uint8_t v___x_1185_; 
v___x_1182_ = l_Lean_Expr_getUsedConstants(v_type_1177_);
v___x_1183_ = lean_unsigned_to_nat(0u);
v___x_1184_ = lean_array_get_size(v___x_1182_);
v___x_1185_ = lean_nat_dec_lt(v___x_1183_, v___x_1184_);
if (v___x_1185_ == 0)
{
lean_object* v___x_1186_; lean_object* v___x_1187_; 
lean_dec_ref(v___x_1182_);
v___x_1186_ = lean_box(v___x_1185_);
v___x_1187_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1187_, 0, v___x_1186_);
return v___x_1187_;
}
else
{
if (v___x_1185_ == 0)
{
lean_object* v___x_1188_; lean_object* v___x_1189_; 
lean_dec_ref(v___x_1182_);
v___x_1188_ = lean_box(v___x_1185_);
v___x_1189_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1189_, 0, v___x_1188_);
return v___x_1189_;
}
else
{
size_t v___x_1190_; size_t v___x_1191_; lean_object* v___x_1192_; 
v___x_1190_ = ((size_t)0ULL);
v___x_1191_ = lean_usize_of_nat(v___x_1184_);
v___x_1192_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(v___x_1182_, v___x_1190_, v___x_1191_, v_a_1178_, v_a_1179_);
lean_dec_ref(v___x_1182_);
return v___x_1192_;
}
}
}
else
{
lean_object* v___x_1193_; lean_object* v___x_1194_; 
lean_dec_ref(v_type_1177_);
v___x_1193_ = lean_box(v___x_1181_);
v___x_1194_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1194_, 0, v___x_1193_);
return v___x_1194_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark(lean_object* v_declName_1195_, lean_object* v_a_1196_, lean_object* v_a_1197_){
_start:
{
uint8_t v___y_1200_; lean_object* v___y_1201_; lean_object* v_nextMacroScope_1202_; lean_object* v_ngen_1203_; lean_object* v_auxDeclNGen_1204_; lean_object* v_traceState_1205_; lean_object* v_recordedDeps_1206_; lean_object* v_messages_1207_; lean_object* v_infoState_1208_; lean_object* v_snapshotTasks_1209_; lean_object* v___y_1210_; uint8_t v_b_1217_; lean_object* v___y_1218_; lean_object* v___y_1240_; lean_object* v___x_1242_; lean_object* v___x_1243_; lean_object* v_env_1244_; lean_object* v___x_1245_; lean_object* v_asyncMode_1246_; lean_object* v___x_1247_; uint8_t v___x_1248_; lean_object* v___x_1249_; lean_object* v_markedDefs_1250_; lean_object* v___x_1251_; 
v___x_1242_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_1243_ = lean_st_ref_get(v_a_1197_);
v_env_1244_ = lean_ctor_get(v___x_1243_, 0);
lean_inc_ref(v_env_1244_);
lean_dec(v___x_1243_);
v___x_1245_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_1246_ = lean_ctor_get(v___x_1245_, 2);
v___x_1247_ = lean_box(0);
v___x_1248_ = 0;
v___x_1249_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_1242_, v___x_1245_, v_env_1244_, v_asyncMode_1246_, v___x_1247_, v___x_1248_);
v_markedDefs_1250_ = lean_ctor_get(v___x_1249_, 4);
lean_inc_ref(v_markedDefs_1250_);
lean_dec(v___x_1249_);
v___x_1251_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_markedDefs_1250_, v_declName_1195_);
lean_dec_ref(v_markedDefs_1250_);
if (lean_obj_tag(v___x_1251_) == 1)
{
lean_object* v_val_1252_; lean_object* v___x_1254_; uint8_t v_isShared_1255_; uint8_t v_isSharedCheck_1259_; 
lean_dec(v_declName_1195_);
v_val_1252_ = lean_ctor_get(v___x_1251_, 0);
v_isSharedCheck_1259_ = !lean_is_exclusive(v___x_1251_);
if (v_isSharedCheck_1259_ == 0)
{
v___x_1254_ = v___x_1251_;
v_isShared_1255_ = v_isSharedCheck_1259_;
goto v_resetjp_1253_;
}
else
{
lean_inc(v_val_1252_);
lean_dec(v___x_1251_);
v___x_1254_ = lean_box(0);
v_isShared_1255_ = v_isSharedCheck_1259_;
goto v_resetjp_1253_;
}
v_resetjp_1253_:
{
lean_object* v___x_1257_; 
if (v_isShared_1255_ == 0)
{
lean_ctor_set_tag(v___x_1254_, 0);
v___x_1257_ = v___x_1254_;
goto v_reusejp_1256_;
}
else
{
lean_object* v_reuseFailAlloc_1258_; 
v_reuseFailAlloc_1258_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1258_, 0, v_val_1252_);
v___x_1257_ = v_reuseFailAlloc_1258_;
goto v_reusejp_1256_;
}
v_reusejp_1256_:
{
return v___x_1257_;
}
}
}
else
{
lean_object* v___x_1260_; lean_object* v_env_1261_; lean_object* v___x_1262_; 
lean_dec(v___x_1251_);
v___x_1260_ = lean_st_ref_get(v_a_1197_);
v_env_1261_ = lean_ctor_get(v___x_1260_, 0);
lean_inc_ref(v_env_1261_);
lean_dec(v___x_1260_);
lean_inc(v_declName_1195_);
v___x_1262_ = l_Lean_Environment_find_x3f(v_env_1261_, v_declName_1195_, v___x_1248_);
if (lean_obj_tag(v___x_1262_) == 1)
{
lean_object* v_val_1263_; 
v_val_1263_ = lean_ctor_get(v___x_1262_, 0);
lean_inc(v_val_1263_);
lean_dec_ref_known(v___x_1262_, 1);
if (lean_obj_tag(v_val_1263_) == 1)
{
lean_object* v_val_1264_; lean_object* v_toConstantVal_1265_; lean_object* v_value_1266_; lean_object* v_type_1267_; lean_object* v___x_1268_; uint8_t v___x_1269_; 
v_val_1264_ = lean_ctor_get(v_val_1263_, 0);
lean_inc_ref(v_val_1264_);
lean_dec_ref_known(v_val_1263_, 1);
v_toConstantVal_1265_ = lean_ctor_get(v_val_1264_, 0);
lean_inc_ref(v_toConstantVal_1265_);
v_value_1266_ = lean_ctor_get(v_val_1264_, 1);
lean_inc_ref(v_value_1266_);
lean_dec_ref(v_val_1264_);
v_type_1267_ = lean_ctor_get(v_toConstantVal_1265_, 2);
lean_inc_ref(v_type_1267_);
lean_dec_ref(v_toConstantVal_1265_);
v___x_1268_ = l_Lean_Expr_getForallBody(v_type_1267_);
lean_dec_ref(v_type_1267_);
v___x_1269_ = l_Lean_Expr_isSort(v___x_1268_);
lean_dec_ref(v___x_1268_);
if (v___x_1269_ == 0)
{
lean_dec_ref(v_value_1266_);
v_b_1217_ = v___x_1269_;
v___y_1218_ = v_a_1197_;
goto v___jp_1216_;
}
else
{
lean_object* v___x_1270_; 
v___x_1270_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v_value_1266_, v_a_1196_, v_a_1197_);
if (lean_obj_tag(v___x_1270_) == 0)
{
lean_object* v_a_1271_; uint8_t v___x_1272_; 
v_a_1271_ = lean_ctor_get(v___x_1270_, 0);
lean_inc(v_a_1271_);
lean_dec_ref_known(v___x_1270_, 1);
v___x_1272_ = lean_unbox(v_a_1271_);
lean_dec(v_a_1271_);
v_b_1217_ = v___x_1272_;
v___y_1218_ = v_a_1197_;
goto v___jp_1216_;
}
else
{
lean_dec(v_declName_1195_);
return v___x_1270_;
}
}
}
else
{
lean_dec(v_val_1263_);
v___y_1240_ = v_a_1197_;
goto v___jp_1239_;
}
}
else
{
lean_dec(v___x_1262_);
v___y_1240_ = v_a_1197_;
goto v___jp_1239_;
}
}
v___jp_1199_:
{
lean_object* v___x_1211_; lean_object* v___x_1212_; lean_object* v___x_1213_; lean_object* v___x_1214_; lean_object* v___x_1215_; 
v___x_1211_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
v___x_1212_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v___x_1212_, 0, v___y_1210_);
lean_ctor_set(v___x_1212_, 1, v_nextMacroScope_1202_);
lean_ctor_set(v___x_1212_, 2, v_ngen_1203_);
lean_ctor_set(v___x_1212_, 3, v_auxDeclNGen_1204_);
lean_ctor_set(v___x_1212_, 4, v_traceState_1205_);
lean_ctor_set(v___x_1212_, 5, v___x_1211_);
lean_ctor_set(v___x_1212_, 6, v_recordedDeps_1206_);
lean_ctor_set(v___x_1212_, 7, v_messages_1207_);
lean_ctor_set(v___x_1212_, 8, v_infoState_1208_);
lean_ctor_set(v___x_1212_, 9, v_snapshotTasks_1209_);
v___x_1213_ = lean_st_ref_put(v___y_1201_, v___x_1212_);
v___x_1214_ = lean_box(v___y_1200_);
v___x_1215_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1215_, 0, v___x_1214_);
return v___x_1215_;
}
v___jp_1216_:
{
lean_object* v___x_1219_; lean_object* v___f_1220_; lean_object* v___x_1221_; lean_object* v_env_1222_; lean_object* v_nextMacroScope_1223_; lean_object* v_ngen_1224_; lean_object* v_auxDeclNGen_1225_; lean_object* v_traceState_1226_; lean_object* v_recordedDeps_1227_; lean_object* v_messages_1228_; lean_object* v_infoState_1229_; lean_object* v_snapshotTasks_1230_; lean_object* v___x_1231_; lean_object* v_asyncMode_1232_; uint8_t v_logWrites_1233_; lean_object* v___x_1234_; uint8_t v___x_1235_; 
v___x_1219_ = lean_box(v_b_1217_);
v___f_1220_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___lam__0___boxed), 3, 2);
lean_closure_set(v___f_1220_, 0, v_declName_1195_);
lean_closure_set(v___f_1220_, 1, v___x_1219_);
v___x_1221_ = lean_st_ref_take(v___y_1218_);
v_env_1222_ = lean_ctor_get(v___x_1221_, 0);
lean_inc_ref(v_env_1222_);
v_nextMacroScope_1223_ = lean_ctor_get(v___x_1221_, 1);
lean_inc(v_nextMacroScope_1223_);
v_ngen_1224_ = lean_ctor_get(v___x_1221_, 2);
lean_inc_ref(v_ngen_1224_);
v_auxDeclNGen_1225_ = lean_ctor_get(v___x_1221_, 3);
lean_inc_ref(v_auxDeclNGen_1225_);
v_traceState_1226_ = lean_ctor_get(v___x_1221_, 4);
lean_inc_ref(v_traceState_1226_);
v_recordedDeps_1227_ = lean_ctor_get(v___x_1221_, 6);
lean_inc_ref(v_recordedDeps_1227_);
v_messages_1228_ = lean_ctor_get(v___x_1221_, 7);
lean_inc_ref(v_messages_1228_);
v_infoState_1229_ = lean_ctor_get(v___x_1221_, 8);
lean_inc_ref(v_infoState_1229_);
v_snapshotTasks_1230_ = lean_ctor_get(v___x_1221_, 9);
lean_inc_ref(v_snapshotTasks_1230_);
lean_dec(v___x_1221_);
v___x_1231_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_1232_ = lean_ctor_get(v___x_1231_, 2);
v_logWrites_1233_ = lean_ctor_get_uint8(v___x_1231_, sizeof(void*)*6);
v___x_1234_ = lean_box(0);
v___x_1235_ = 1;
if (v_logWrites_1233_ == 0)
{
lean_object* v___x_1236_; 
v___x_1236_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_1231_, v_env_1222_, v___f_1220_, v_asyncMode_1232_, v___x_1234_, v___x_1235_);
v___y_1200_ = v_b_1217_;
v___y_1201_ = v___y_1218_;
v_nextMacroScope_1202_ = v_nextMacroScope_1223_;
v_ngen_1203_ = v_ngen_1224_;
v_auxDeclNGen_1204_ = v_auxDeclNGen_1225_;
v_traceState_1205_ = v_traceState_1226_;
v_recordedDeps_1206_ = v_recordedDeps_1227_;
v_messages_1207_ = v_messages_1228_;
v_infoState_1208_ = v_infoState_1229_;
v_snapshotTasks_1209_ = v_snapshotTasks_1230_;
v___y_1210_ = v___x_1236_;
goto v___jp_1199_;
}
else
{
lean_object* v___x_1237_; lean_object* v___x_1238_; 
v___x_1237_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_1231_, v_env_1222_);
lean_dec_ref(v_env_1222_);
v___x_1238_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_1231_, v___x_1237_, v___f_1220_, v_asyncMode_1232_, v___x_1234_, v___x_1235_);
v___y_1200_ = v_b_1217_;
v___y_1201_ = v___y_1218_;
v_nextMacroScope_1202_ = v_nextMacroScope_1223_;
v_ngen_1203_ = v_ngen_1224_;
v_auxDeclNGen_1204_ = v_auxDeclNGen_1225_;
v_traceState_1205_ = v_traceState_1226_;
v_recordedDeps_1206_ = v_recordedDeps_1227_;
v_messages_1207_ = v_messages_1228_;
v_infoState_1208_ = v_infoState_1229_;
v_snapshotTasks_1209_ = v_snapshotTasks_1230_;
v___y_1210_ = v___x_1238_;
goto v___jp_1199_;
}
}
v___jp_1239_:
{
uint8_t v___x_1241_; 
v___x_1241_ = 0;
v_b_1217_ = v___x_1241_;
v___y_1218_ = v___y_1240_;
goto v___jp_1216_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(lean_object* v_as_1273_, size_t v_i_1274_, size_t v_stop_1275_, lean_object* v___y_1276_, lean_object* v___y_1277_){
_start:
{
uint8_t v___x_1279_; 
v___x_1279_ = lean_usize_dec_eq(v_i_1274_, v_stop_1275_);
if (v___x_1279_ == 0)
{
uint8_t v___x_1280_; lean_object* v___x_1281_; lean_object* v___x_1282_; 
v___x_1280_ = 1;
v___x_1281_ = lean_array_uget_borrowed(v_as_1273_, v_i_1274_);
lean_inc(v___x_1281_);
v___x_1282_ = l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark(v___x_1281_, v___y_1276_, v___y_1277_);
if (lean_obj_tag(v___x_1282_) == 0)
{
lean_object* v_a_1283_; lean_object* v___x_1285_; uint8_t v_isShared_1286_; uint8_t v_isSharedCheck_1295_; 
v_a_1283_ = lean_ctor_get(v___x_1282_, 0);
v_isSharedCheck_1295_ = !lean_is_exclusive(v___x_1282_);
if (v_isSharedCheck_1295_ == 0)
{
v___x_1285_ = v___x_1282_;
v_isShared_1286_ = v_isSharedCheck_1295_;
goto v_resetjp_1284_;
}
else
{
lean_inc(v_a_1283_);
lean_dec(v___x_1282_);
v___x_1285_ = lean_box(0);
v_isShared_1286_ = v_isSharedCheck_1295_;
goto v_resetjp_1284_;
}
v_resetjp_1284_:
{
uint8_t v___x_1287_; 
v___x_1287_ = lean_unbox(v_a_1283_);
lean_dec(v_a_1283_);
if (v___x_1287_ == 0)
{
size_t v___x_1288_; size_t v___x_1289_; 
lean_del_object(v___x_1285_);
v___x_1288_ = ((size_t)1ULL);
v___x_1289_ = lean_usize_add(v_i_1274_, v___x_1288_);
v_i_1274_ = v___x_1289_;
goto _start;
}
else
{
lean_object* v___x_1291_; lean_object* v___x_1293_; 
v___x_1291_ = lean_box(v___x_1280_);
if (v_isShared_1286_ == 0)
{
lean_ctor_set(v___x_1285_, 0, v___x_1291_);
v___x_1293_ = v___x_1285_;
goto v_reusejp_1292_;
}
else
{
lean_object* v_reuseFailAlloc_1294_; 
v_reuseFailAlloc_1294_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1294_, 0, v___x_1291_);
v___x_1293_ = v_reuseFailAlloc_1294_;
goto v_reusejp_1292_;
}
v_reusejp_1292_:
{
return v___x_1293_;
}
}
}
}
else
{
return v___x_1282_;
}
}
else
{
uint8_t v___x_1296_; lean_object* v___x_1297_; lean_object* v___x_1298_; 
v___x_1296_ = 0;
v___x_1297_ = lean_box(v___x_1296_);
v___x_1298_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1298_, 0, v___x_1297_);
return v___x_1298_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3___boxed(lean_object* v_as_1299_, lean_object* v_i_1300_, lean_object* v_stop_1301_, lean_object* v___y_1302_, lean_object* v___y_1303_, lean_object* v___y_1304_){
_start:
{
size_t v_i_boxed_1305_; size_t v_stop_boxed_1306_; lean_object* v_res_1307_; 
v_i_boxed_1305_ = lean_unbox_usize(v_i_1300_);
lean_dec(v_i_1300_);
v_stop_boxed_1306_ = lean_unbox_usize(v_stop_1301_);
lean_dec(v_stop_1301_);
v_res_1307_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(v_as_1299_, v_i_boxed_1305_, v_stop_boxed_1306_, v___y_1302_, v___y_1303_);
lean_dec(v___y_1303_);
lean_dec_ref(v___y_1302_);
lean_dec_ref(v_as_1299_);
return v_res_1307_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep___boxed(lean_object* v_type_1308_, lean_object* v_a_1309_, lean_object* v_a_1310_, lean_object* v_a_1311_){
_start:
{
lean_object* v_res_1312_; 
v_res_1312_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v_type_1308_, v_a_1309_, v_a_1310_);
lean_dec(v_a_1310_);
lean_dec_ref(v_a_1309_);
return v_res_1312_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___boxed(lean_object* v_declName_1313_, lean_object* v_a_1314_, lean_object* v_a_1315_, lean_object* v_a_1316_){
_start:
{
lean_object* v_res_1317_; 
v_res_1317_ = l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark(v_declName_1313_, v_a_1314_, v_a_1315_);
lean_dec(v_a_1315_);
lean_dec_ref(v_a_1314_);
return v_res_1317_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0(lean_object* v_00_u03b2_1318_, lean_object* v_x_1319_, lean_object* v_x_1320_, lean_object* v_x_1321_){
_start:
{
lean_object* v___x_1322_; 
v___x_1322_ = l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(v_x_1319_, v_x_1320_, v_x_1321_);
return v___x_1322_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1(lean_object* v_00_u03b2_1323_, lean_object* v_x_1324_, lean_object* v_x_1325_){
_start:
{
lean_object* v___x_1326_; 
v___x_1326_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_x_1324_, v_x_1325_);
return v___x_1326_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___boxed(lean_object* v_00_u03b2_1327_, lean_object* v_x_1328_, lean_object* v_x_1329_){
_start:
{
lean_object* v_res_1330_; 
v_res_1330_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1(v_00_u03b2_1327_, v_x_1328_, v_x_1329_);
lean_dec(v_x_1329_);
lean_dec_ref(v_x_1328_);
return v_res_1330_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0(lean_object* v_00_u03b2_1331_, lean_object* v_x_1332_, size_t v_x_1333_, size_t v_x_1334_, lean_object* v_x_1335_, lean_object* v_x_1336_){
_start:
{
lean_object* v___x_1337_; 
v___x_1337_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___redArg(v_x_1332_, v_x_1333_, v_x_1334_, v_x_1335_, v_x_1336_);
return v___x_1337_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0___boxed(lean_object* v_00_u03b2_1338_, lean_object* v_x_1339_, lean_object* v_x_1340_, lean_object* v_x_1341_, lean_object* v_x_1342_, lean_object* v_x_1343_){
_start:
{
size_t v_x_2685__boxed_1344_; size_t v_x_2686__boxed_1345_; lean_object* v_res_1346_; 
v_x_2685__boxed_1344_ = lean_unbox_usize(v_x_1340_);
lean_dec(v_x_1340_);
v_x_2686__boxed_1345_ = lean_unbox_usize(v_x_1341_);
lean_dec(v_x_1341_);
v_res_1346_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0(v_00_u03b2_1338_, v_x_1339_, v_x_2685__boxed_1344_, v_x_2686__boxed_1345_, v_x_1342_, v_x_1343_);
return v_res_1346_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2(lean_object* v_00_u03b2_1347_, lean_object* v_x_1348_, size_t v_x_1349_, lean_object* v_x_1350_){
_start:
{
lean_object* v___x_1351_; 
v___x_1351_ = l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___redArg(v_x_1348_, v_x_1349_, v_x_1350_);
return v___x_1351_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2___boxed(lean_object* v_00_u03b2_1352_, lean_object* v_x_1353_, lean_object* v_x_1354_, lean_object* v_x_1355_){
_start:
{
size_t v_x_2702__boxed_1356_; lean_object* v_res_1357_; 
v_x_2702__boxed_1356_ = lean_unbox_usize(v_x_1354_);
lean_dec(v_x_1354_);
v_res_1357_ = l_Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2(v_00_u03b2_1352_, v_x_1353_, v_x_2702__boxed_1356_, v_x_1355_);
lean_dec(v_x_1355_);
lean_dec_ref(v_x_1353_);
return v_res_1357_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2(lean_object* v_00_u03b2_1358_, lean_object* v_n_1359_, lean_object* v_k_1360_, lean_object* v_v_1361_){
_start:
{
lean_object* v___x_1362_; 
v___x_1362_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2___redArg(v_n_1359_, v_k_1360_, v_v_1361_);
return v___x_1362_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3(lean_object* v_00_u03b2_1363_, size_t v_depth_1364_, lean_object* v_keys_1365_, lean_object* v_vals_1366_, lean_object* v_heq_1367_, lean_object* v_i_1368_, lean_object* v_entries_1369_){
_start:
{
lean_object* v___x_1370_; 
v___x_1370_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___redArg(v_depth_1364_, v_keys_1365_, v_vals_1366_, v_i_1368_, v_entries_1369_);
return v___x_1370_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3___boxed(lean_object* v_00_u03b2_1371_, lean_object* v_depth_1372_, lean_object* v_keys_1373_, lean_object* v_vals_1374_, lean_object* v_heq_1375_, lean_object* v_i_1376_, lean_object* v_entries_1377_){
_start:
{
size_t v_depth_boxed_1378_; lean_object* v_res_1379_; 
v_depth_boxed_1378_ = lean_unbox_usize(v_depth_1372_);
lean_dec(v_depth_1372_);
v_res_1379_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__3(v_00_u03b2_1371_, v_depth_boxed_1378_, v_keys_1373_, v_vals_1374_, v_heq_1375_, v_i_1376_, v_entries_1377_);
lean_dec_ref(v_vals_1374_);
lean_dec_ref(v_keys_1373_);
return v_res_1379_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6(lean_object* v_00_u03b2_1380_, lean_object* v_keys_1381_, lean_object* v_vals_1382_, lean_object* v_heq_1383_, lean_object* v_i_1384_, lean_object* v_k_1385_){
_start:
{
lean_object* v___x_1386_; 
v___x_1386_ = l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___redArg(v_keys_1381_, v_vals_1382_, v_i_1384_, v_k_1385_);
return v___x_1386_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6___boxed(lean_object* v_00_u03b2_1387_, lean_object* v_keys_1388_, lean_object* v_vals_1389_, lean_object* v_heq_1390_, lean_object* v_i_1391_, lean_object* v_k_1392_){
_start:
{
lean_object* v_res_1393_; 
v_res_1393_ = l_Lean_PersistentHashMap_findAtAux___at___00Lean_PersistentHashMap_findAux___at___00Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1_spec__2_spec__6(v_00_u03b2_1387_, v_keys_1388_, v_vals_1389_, v_heq_1390_, v_i_1391_, v_k_1392_);
lean_dec(v_k_1392_);
lean_dec_ref(v_vals_1389_);
lean_dec_ref(v_keys_1388_);
return v_res_1393_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5(lean_object* v_00_u03b2_1394_, lean_object* v_x_1395_, lean_object* v_x_1396_, lean_object* v_x_1397_, lean_object* v_x_1398_){
_start:
{
lean_object* v___x_1399_; 
v___x_1399_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0_spec__0_spec__2_spec__5___redArg(v_x_1395_, v_x_1396_, v_x_1397_, v_x_1398_);
return v___x_1399_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf(lean_object* v_type_1400_, uint8_t v_m_1401_, lean_object* v_a_1402_, lean_object* v_a_1403_, lean_object* v_a_1404_, lean_object* v_a_1405_){
_start:
{
lean_object* v___x_1407_; lean_object* v___x_1408_; lean_object* v_fst_1409_; lean_object* v_snd_1410_; lean_object* v___y_1412_; lean_object* v___x_1432_; uint8_t v_transparency_1433_; uint8_t v___x_1434_; lean_object* v___y_1436_; uint8_t v___x_1466_; uint8_t v___x_1467_; 
v___x_1407_ = l_Lean_Expr_headBeta(v_type_1400_);
v___x_1408_ = l_Lean_Compiler_LCNF_Uniqueness_peelMarks(v___x_1407_, v_m_1401_);
v_fst_1409_ = lean_ctor_get(v___x_1408_, 0);
v_snd_1410_ = lean_ctor_get(v___x_1408_, 1);
v___x_1432_ = l_Lean_Meta_Context_config(v_a_1402_);
v_transparency_1433_ = lean_ctor_get_uint8(v___x_1432_, 9);
v___x_1434_ = 0;
v___x_1466_ = 0;
v___x_1467_ = l_Lean_Meta_instBEqTransparencyMode_beq(v_transparency_1433_, v___x_1434_);
if (v___x_1467_ == 0)
{
lean_object* v_keyedConfig_1468_; uint8_t v_trackZetaDelta_1469_; lean_object* v_zetaDeltaSet_1470_; lean_object* v_lctx_1471_; lean_object* v_localInstances_1472_; lean_object* v_defEqCtx_x3f_1473_; lean_object* v_synthPendingDepth_1474_; lean_object* v_customCanUnfoldPredicate_x3f_1475_; uint8_t v_univApprox_1476_; uint8_t v_inTypeClassResolution_1477_; uint8_t v_cacheInferType_1478_; lean_object* v___x_1479_; lean_object* v___x_1480_; lean_object* v___x_1481_; 
v_keyedConfig_1468_ = lean_ctor_get(v_a_1402_, 0);
v_trackZetaDelta_1469_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7);
v_zetaDeltaSet_1470_ = lean_ctor_get(v_a_1402_, 1);
v_lctx_1471_ = lean_ctor_get(v_a_1402_, 2);
v_localInstances_1472_ = lean_ctor_get(v_a_1402_, 3);
v_defEqCtx_x3f_1473_ = lean_ctor_get(v_a_1402_, 4);
v_synthPendingDepth_1474_ = lean_ctor_get(v_a_1402_, 5);
v_customCanUnfoldPredicate_x3f_1475_ = lean_ctor_get(v_a_1402_, 6);
v_univApprox_1476_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_1477_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 2);
v_cacheInferType_1478_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 3);
lean_inc_ref(v_keyedConfig_1468_);
v___x_1479_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_1434_, v_keyedConfig_1468_);
lean_inc(v_customCanUnfoldPredicate_x3f_1475_);
lean_inc(v_synthPendingDepth_1474_);
lean_inc(v_defEqCtx_x3f_1473_);
lean_inc_ref(v_localInstances_1472_);
lean_inc_ref(v_lctx_1471_);
lean_inc(v_zetaDeltaSet_1470_);
v___x_1480_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_1480_, 0, v___x_1479_);
lean_ctor_set(v___x_1480_, 1, v_zetaDeltaSet_1470_);
lean_ctor_set(v___x_1480_, 2, v_lctx_1471_);
lean_ctor_set(v___x_1480_, 3, v_localInstances_1472_);
lean_ctor_set(v___x_1480_, 4, v_defEqCtx_x3f_1473_);
lean_ctor_set(v___x_1480_, 5, v_synthPendingDepth_1474_);
lean_ctor_set(v___x_1480_, 6, v_customCanUnfoldPredicate_x3f_1475_);
lean_ctor_set_uint8(v___x_1480_, sizeof(void*)*7, v_trackZetaDelta_1469_);
lean_ctor_set_uint8(v___x_1480_, sizeof(void*)*7 + 1, v_univApprox_1476_);
lean_ctor_set_uint8(v___x_1480_, sizeof(void*)*7 + 2, v_inTypeClassResolution_1477_);
lean_ctor_set_uint8(v___x_1480_, sizeof(void*)*7 + 3, v_cacheInferType_1478_);
lean_inc(v_fst_1409_);
v___x_1481_ = l_Lean_Meta_unfoldDefinition_x3f(v_fst_1409_, v___x_1466_, v___x_1480_, v_a_1403_, v_a_1404_, v_a_1405_);
lean_dec_ref_known(v___x_1480_, 7);
v___y_1436_ = v___x_1481_;
goto v___jp_1435_;
}
else
{
lean_object* v___x_1482_; 
lean_inc(v_fst_1409_);
v___x_1482_ = l_Lean_Meta_unfoldDefinition_x3f(v_fst_1409_, v___x_1466_, v_a_1402_, v_a_1403_, v_a_1404_, v_a_1405_);
v___y_1436_ = v___x_1482_;
goto v___jp_1435_;
}
v___jp_1411_:
{
if (lean_obj_tag(v___y_1412_) == 0)
{
lean_object* v_a_1413_; lean_object* v___x_1415_; uint8_t v_isShared_1416_; uint8_t v_isSharedCheck_1423_; 
v_a_1413_ = lean_ctor_get(v___y_1412_, 0);
v_isSharedCheck_1423_ = !lean_is_exclusive(v___y_1412_);
if (v_isSharedCheck_1423_ == 0)
{
v___x_1415_ = v___y_1412_;
v_isShared_1416_ = v_isSharedCheck_1423_;
goto v_resetjp_1414_;
}
else
{
lean_inc(v_a_1413_);
lean_dec(v___y_1412_);
v___x_1415_ = lean_box(0);
v_isShared_1416_ = v_isSharedCheck_1423_;
goto v_resetjp_1414_;
}
v_resetjp_1414_:
{
uint8_t v___x_1417_; 
v___x_1417_ = lean_expr_eqv(v_a_1413_, v_fst_1409_);
if (v___x_1417_ == 0)
{
uint8_t v___x_1418_; 
lean_inc(v_snd_1410_);
lean_del_object(v___x_1415_);
lean_dec_ref(v___x_1408_);
v___x_1418_ = lean_unbox(v_snd_1410_);
lean_dec(v_snd_1410_);
v_type_1400_ = v_a_1413_;
v_m_1401_ = v___x_1418_;
goto _start;
}
else
{
lean_object* v___x_1421_; 
lean_dec(v_a_1413_);
if (v_isShared_1416_ == 0)
{
lean_ctor_set(v___x_1415_, 0, v___x_1408_);
v___x_1421_ = v___x_1415_;
goto v_reusejp_1420_;
}
else
{
lean_object* v_reuseFailAlloc_1422_; 
v_reuseFailAlloc_1422_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1422_, 0, v___x_1408_);
v___x_1421_ = v_reuseFailAlloc_1422_;
goto v_reusejp_1420_;
}
v_reusejp_1420_:
{
return v___x_1421_;
}
}
}
}
else
{
lean_object* v_a_1424_; lean_object* v___x_1426_; uint8_t v_isShared_1427_; uint8_t v_isSharedCheck_1431_; 
lean_dec_ref(v___x_1408_);
v_a_1424_ = lean_ctor_get(v___y_1412_, 0);
v_isSharedCheck_1431_ = !lean_is_exclusive(v___y_1412_);
if (v_isSharedCheck_1431_ == 0)
{
v___x_1426_ = v___y_1412_;
v_isShared_1427_ = v_isSharedCheck_1431_;
goto v_resetjp_1425_;
}
else
{
lean_inc(v_a_1424_);
lean_dec(v___y_1412_);
v___x_1426_ = lean_box(0);
v_isShared_1427_ = v_isSharedCheck_1431_;
goto v_resetjp_1425_;
}
v_resetjp_1425_:
{
lean_object* v___x_1429_; 
if (v_isShared_1427_ == 0)
{
v___x_1429_ = v___x_1426_;
goto v_reusejp_1428_;
}
else
{
lean_object* v_reuseFailAlloc_1430_; 
v_reuseFailAlloc_1430_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1430_, 0, v_a_1424_);
v___x_1429_ = v_reuseFailAlloc_1430_;
goto v_reusejp_1428_;
}
v_reusejp_1428_:
{
return v___x_1429_;
}
}
}
}
v___jp_1435_:
{
if (lean_obj_tag(v___y_1436_) == 0)
{
lean_object* v_a_1437_; 
v_a_1437_ = lean_ctor_get(v___y_1436_, 0);
lean_inc(v_a_1437_);
lean_dec_ref_known(v___y_1436_, 1);
if (lean_obj_tag(v_a_1437_) == 1)
{
lean_object* v_val_1438_; uint8_t v___x_1439_; 
lean_inc(v_snd_1410_);
lean_dec_ref(v___x_1432_);
lean_dec_ref(v___x_1408_);
v_val_1438_ = lean_ctor_get(v_a_1437_, 0);
lean_inc(v_val_1438_);
lean_dec_ref_known(v_a_1437_, 1);
v___x_1439_ = lean_unbox(v_snd_1410_);
lean_dec(v_snd_1410_);
v_type_1400_ = v_val_1438_;
v_m_1401_ = v___x_1439_;
goto _start;
}
else
{
uint8_t v_transparency_1441_; uint8_t v___x_1442_; 
lean_dec(v_a_1437_);
v_transparency_1441_ = lean_ctor_get_uint8(v___x_1432_, 9);
lean_dec_ref(v___x_1432_);
v___x_1442_ = l_Lean_Meta_instBEqTransparencyMode_beq(v_transparency_1441_, v___x_1434_);
if (v___x_1442_ == 0)
{
lean_object* v_keyedConfig_1443_; uint8_t v_trackZetaDelta_1444_; lean_object* v_zetaDeltaSet_1445_; lean_object* v_lctx_1446_; lean_object* v_localInstances_1447_; lean_object* v_defEqCtx_x3f_1448_; lean_object* v_synthPendingDepth_1449_; lean_object* v_customCanUnfoldPredicate_x3f_1450_; uint8_t v_univApprox_1451_; uint8_t v_inTypeClassResolution_1452_; uint8_t v_cacheInferType_1453_; lean_object* v___x_1454_; lean_object* v___x_1455_; lean_object* v___x_1456_; 
v_keyedConfig_1443_ = lean_ctor_get(v_a_1402_, 0);
v_trackZetaDelta_1444_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7);
v_zetaDeltaSet_1445_ = lean_ctor_get(v_a_1402_, 1);
v_lctx_1446_ = lean_ctor_get(v_a_1402_, 2);
v_localInstances_1447_ = lean_ctor_get(v_a_1402_, 3);
v_defEqCtx_x3f_1448_ = lean_ctor_get(v_a_1402_, 4);
v_synthPendingDepth_1449_ = lean_ctor_get(v_a_1402_, 5);
v_customCanUnfoldPredicate_x3f_1450_ = lean_ctor_get(v_a_1402_, 6);
v_univApprox_1451_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_1452_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 2);
v_cacheInferType_1453_ = lean_ctor_get_uint8(v_a_1402_, sizeof(void*)*7 + 3);
lean_inc_ref(v_keyedConfig_1443_);
v___x_1454_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_1434_, v_keyedConfig_1443_);
lean_inc(v_customCanUnfoldPredicate_x3f_1450_);
lean_inc(v_synthPendingDepth_1449_);
lean_inc(v_defEqCtx_x3f_1448_);
lean_inc_ref(v_localInstances_1447_);
lean_inc_ref(v_lctx_1446_);
lean_inc(v_zetaDeltaSet_1445_);
v___x_1455_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_1455_, 0, v___x_1454_);
lean_ctor_set(v___x_1455_, 1, v_zetaDeltaSet_1445_);
lean_ctor_set(v___x_1455_, 2, v_lctx_1446_);
lean_ctor_set(v___x_1455_, 3, v_localInstances_1447_);
lean_ctor_set(v___x_1455_, 4, v_defEqCtx_x3f_1448_);
lean_ctor_set(v___x_1455_, 5, v_synthPendingDepth_1449_);
lean_ctor_set(v___x_1455_, 6, v_customCanUnfoldPredicate_x3f_1450_);
lean_ctor_set_uint8(v___x_1455_, sizeof(void*)*7, v_trackZetaDelta_1444_);
lean_ctor_set_uint8(v___x_1455_, sizeof(void*)*7 + 1, v_univApprox_1451_);
lean_ctor_set_uint8(v___x_1455_, sizeof(void*)*7 + 2, v_inTypeClassResolution_1452_);
lean_ctor_set_uint8(v___x_1455_, sizeof(void*)*7 + 3, v_cacheInferType_1453_);
lean_inc(v_a_1405_);
lean_inc_ref(v_a_1404_);
lean_inc(v_a_1403_);
lean_inc(v_fst_1409_);
v___x_1456_ = lean_whnf(v_fst_1409_, v___x_1455_, v_a_1403_, v_a_1404_, v_a_1405_);
v___y_1412_ = v___x_1456_;
goto v___jp_1411_;
}
else
{
lean_object* v___x_1457_; 
lean_inc(v_a_1405_);
lean_inc_ref(v_a_1404_);
lean_inc(v_a_1403_);
lean_inc_ref(v_a_1402_);
lean_inc(v_fst_1409_);
v___x_1457_ = lean_whnf(v_fst_1409_, v_a_1402_, v_a_1403_, v_a_1404_, v_a_1405_);
v___y_1412_ = v___x_1457_;
goto v___jp_1411_;
}
}
}
else
{
lean_object* v_a_1458_; lean_object* v___x_1460_; uint8_t v_isShared_1461_; uint8_t v_isSharedCheck_1465_; 
lean_dec_ref(v___x_1432_);
lean_dec_ref(v___x_1408_);
v_a_1458_ = lean_ctor_get(v___y_1436_, 0);
v_isSharedCheck_1465_ = !lean_is_exclusive(v___y_1436_);
if (v_isSharedCheck_1465_ == 0)
{
v___x_1460_ = v___y_1436_;
v_isShared_1461_ = v_isSharedCheck_1465_;
goto v_resetjp_1459_;
}
else
{
lean_inc(v_a_1458_);
lean_dec(v___y_1436_);
v___x_1460_ = lean_box(0);
v_isShared_1461_ = v_isSharedCheck_1465_;
goto v_resetjp_1459_;
}
v_resetjp_1459_:
{
lean_object* v___x_1463_; 
if (v_isShared_1461_ == 0)
{
v___x_1463_ = v___x_1460_;
goto v_reusejp_1462_;
}
else
{
lean_object* v_reuseFailAlloc_1464_; 
v_reuseFailAlloc_1464_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1464_, 0, v_a_1458_);
v___x_1463_ = v_reuseFailAlloc_1464_;
goto v_reusejp_1462_;
}
v_reusejp_1462_:
{
return v___x_1463_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf___boxed(lean_object* v_type_1483_, lean_object* v_m_1484_, lean_object* v_a_1485_, lean_object* v_a_1486_, lean_object* v_a_1487_, lean_object* v_a_1488_, lean_object* v_a_1489_){
_start:
{
uint8_t v_m_boxed_1490_; lean_object* v_res_1491_; 
v_m_boxed_1490_ = lean_unbox(v_m_1484_);
v_res_1491_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf(v_type_1483_, v_m_boxed_1490_, v_a_1485_, v_a_1486_, v_a_1487_, v_a_1488_);
lean_dec(v_a_1488_);
lean_dec_ref(v_a_1487_);
lean_dec(v_a_1486_);
lean_dec_ref(v_a_1485_);
return v_res_1491_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0(lean_object* v_k_1492_, lean_object* v_b_1493_, lean_object* v_c_1494_, lean_object* v___y_1495_, lean_object* v___y_1496_, lean_object* v___y_1497_, lean_object* v___y_1498_){
_start:
{
lean_object* v___x_1500_; 
lean_inc(v___y_1498_);
lean_inc_ref(v___y_1497_);
lean_inc(v___y_1496_);
lean_inc_ref(v___y_1495_);
v___x_1500_ = lean_apply_7(v_k_1492_, v_b_1493_, v_c_1494_, v___y_1495_, v___y_1496_, v___y_1497_, v___y_1498_, lean_box(0));
return v___x_1500_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0___boxed(lean_object* v_k_1501_, lean_object* v_b_1502_, lean_object* v_c_1503_, lean_object* v___y_1504_, lean_object* v___y_1505_, lean_object* v___y_1506_, lean_object* v___y_1507_, lean_object* v___y_1508_){
_start:
{
lean_object* v_res_1509_; 
v_res_1509_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0(v_k_1501_, v_b_1502_, v_c_1503_, v___y_1504_, v___y_1505_, v___y_1506_, v___y_1507_);
lean_dec(v___y_1507_);
lean_dec_ref(v___y_1506_);
lean_dec(v___y_1505_);
lean_dec_ref(v___y_1504_);
return v_res_1509_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(lean_object* v_type_1510_, lean_object* v_k_1511_, uint8_t v_cleanupAnnotations_1512_, lean_object* v___y_1513_, lean_object* v___y_1514_, lean_object* v___y_1515_, lean_object* v___y_1516_){
_start:
{
lean_object* v___f_1518_; uint8_t v___x_1519_; lean_object* v___x_1520_; lean_object* v___x_1521_; 
v___f_1518_ = lean_alloc_closure((void*)(l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0___boxed), 8, 1);
lean_closure_set(v___f_1518_, 0, v_k_1511_);
v___x_1519_ = 0;
v___x_1520_ = lean_box(0);
v___x_1521_ = l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAuxAux(lean_box(0), v___x_1519_, v___x_1520_, v_type_1510_, v___f_1518_, v_cleanupAnnotations_1512_, v___x_1519_, v___y_1513_, v___y_1514_, v___y_1515_, v___y_1516_);
if (lean_obj_tag(v___x_1521_) == 0)
{
lean_object* v_a_1522_; lean_object* v___x_1524_; uint8_t v_isShared_1525_; uint8_t v_isSharedCheck_1529_; 
v_a_1522_ = lean_ctor_get(v___x_1521_, 0);
v_isSharedCheck_1529_ = !lean_is_exclusive(v___x_1521_);
if (v_isSharedCheck_1529_ == 0)
{
v___x_1524_ = v___x_1521_;
v_isShared_1525_ = v_isSharedCheck_1529_;
goto v_resetjp_1523_;
}
else
{
lean_inc(v_a_1522_);
lean_dec(v___x_1521_);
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
v_reuseFailAlloc_1528_ = lean_alloc_ctor(0, 1, 0);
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
else
{
lean_object* v_a_1530_; lean_object* v___x_1532_; uint8_t v_isShared_1533_; uint8_t v_isSharedCheck_1537_; 
v_a_1530_ = lean_ctor_get(v___x_1521_, 0);
v_isSharedCheck_1537_ = !lean_is_exclusive(v___x_1521_);
if (v_isSharedCheck_1537_ == 0)
{
v___x_1532_ = v___x_1521_;
v_isShared_1533_ = v_isSharedCheck_1537_;
goto v_resetjp_1531_;
}
else
{
lean_inc(v_a_1530_);
lean_dec(v___x_1521_);
v___x_1532_ = lean_box(0);
v_isShared_1533_ = v_isSharedCheck_1537_;
goto v_resetjp_1531_;
}
v_resetjp_1531_:
{
lean_object* v___x_1535_; 
if (v_isShared_1533_ == 0)
{
v___x_1535_ = v___x_1532_;
goto v_reusejp_1534_;
}
else
{
lean_object* v_reuseFailAlloc_1536_; 
v_reuseFailAlloc_1536_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1536_, 0, v_a_1530_);
v___x_1535_ = v_reuseFailAlloc_1536_;
goto v_reusejp_1534_;
}
v_reusejp_1534_:
{
return v___x_1535_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___boxed(lean_object* v_type_1538_, lean_object* v_k_1539_, lean_object* v_cleanupAnnotations_1540_, lean_object* v___y_1541_, lean_object* v___y_1542_, lean_object* v___y_1543_, lean_object* v___y_1544_, lean_object* v___y_1545_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_1546_; lean_object* v_res_1547_; 
v_cleanupAnnotations_boxed_1546_ = lean_unbox(v_cleanupAnnotations_1540_);
v_res_1547_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_type_1538_, v_k_1539_, v_cleanupAnnotations_boxed_1546_, v___y_1541_, v___y_1542_, v___y_1543_, v___y_1544_);
lean_dec(v___y_1544_);
lean_dec_ref(v___y_1543_);
lean_dec(v___y_1542_);
lean_dec_ref(v___y_1541_);
return v_res_1547_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3(lean_object* v_00_u03b1_1548_, lean_object* v_type_1549_, lean_object* v_k_1550_, uint8_t v_cleanupAnnotations_1551_, lean_object* v___y_1552_, lean_object* v___y_1553_, lean_object* v___y_1554_, lean_object* v___y_1555_){
_start:
{
lean_object* v___x_1557_; 
v___x_1557_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_type_1549_, v_k_1550_, v_cleanupAnnotations_1551_, v___y_1552_, v___y_1553_, v___y_1554_, v___y_1555_);
return v___x_1557_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___boxed(lean_object* v_00_u03b1_1558_, lean_object* v_type_1559_, lean_object* v_k_1560_, lean_object* v_cleanupAnnotations_1561_, lean_object* v___y_1562_, lean_object* v___y_1563_, lean_object* v___y_1564_, lean_object* v___y_1565_, lean_object* v___y_1566_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_1567_; lean_object* v_res_1568_; 
v_cleanupAnnotations_boxed_1567_ = lean_unbox(v_cleanupAnnotations_1561_);
v_res_1568_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3(v_00_u03b1_1558_, v_type_1559_, v_k_1560_, v_cleanupAnnotations_boxed_1567_, v___y_1562_, v___y_1563_, v___y_1564_, v___y_1565_);
lean_dec(v___y_1565_);
lean_dec_ref(v___y_1564_);
lean_dec(v___y_1563_);
lean_dec_ref(v___y_1562_);
return v_res_1568_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg(lean_object* v_upperBound_1569_, lean_object* v___x_1570_, lean_object* v_fst_1571_, lean_object* v_next_1572_, lean_object* v_upperBound_1573_, lean_object* v_a_1574_, lean_object* v_b_1575_){
_start:
{
lean_object* v_a_1578_; uint8_t v___x_1582_; 
v___x_1582_ = lean_nat_dec_lt(v_a_1574_, v_upperBound_1569_);
if (v___x_1582_ == 0)
{
lean_object* v___x_1583_; 
lean_dec(v_a_1574_);
v___x_1583_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1583_, 0, v_b_1575_);
return v___x_1583_;
}
else
{
lean_object* v___x_1584_; lean_object* v___x_1585_; uint8_t v___x_1586_; 
v___x_1584_ = lean_array_fget_borrowed(v___x_1570_, v_a_1574_);
v___x_1585_ = l_Lean_Expr_fvarId_x21(v___x_1584_);
v___x_1586_ = l_Lean_Expr_containsFVar(v_fst_1571_, v___x_1585_);
lean_dec(v___x_1585_);
if (v___x_1586_ == 0)
{
v_a_1578_ = v_b_1575_;
goto v___jp_1577_;
}
else
{
uint8_t v___x_1587_; lean_object* v___x_1588_; lean_object* v___x_1589_; 
v___x_1587_ = lean_nat_dec_lt(v_next_1572_, v_upperBound_1573_);
v___x_1588_ = lean_box(v___x_1587_);
v___x_1589_ = lean_array_set(v_b_1575_, v_a_1574_, v___x_1588_);
v_a_1578_ = v___x_1589_;
goto v___jp_1577_;
}
}
v___jp_1577_:
{
lean_object* v___x_1579_; lean_object* v___x_1580_; 
v___x_1579_ = lean_unsigned_to_nat(1u);
v___x_1580_ = lean_nat_add(v_a_1574_, v___x_1579_);
lean_dec(v_a_1574_);
v_a_1574_ = v___x_1580_;
v_b_1575_ = v_a_1578_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg___boxed(lean_object* v_upperBound_1590_, lean_object* v___x_1591_, lean_object* v_fst_1592_, lean_object* v_next_1593_, lean_object* v_upperBound_1594_, lean_object* v_a_1595_, lean_object* v_b_1596_, lean_object* v___y_1597_){
_start:
{
lean_object* v_res_1598_; 
v_res_1598_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg(v_upperBound_1590_, v___x_1591_, v_fst_1592_, v_next_1593_, v_upperBound_1594_, v_a_1595_, v_b_1596_);
lean_dec(v_upperBound_1594_);
lean_dec(v_next_1593_);
lean_dec_ref(v_fst_1592_);
lean_dec_ref(v___x_1591_);
lean_dec(v_upperBound_1590_);
return v_res_1598_;
}
}
LEAN_EXPORT lean_object* l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0(lean_object* v_fst_1599_, lean_object* v_as_1600_, lean_object* v_j_1601_){
_start:
{
lean_object* v___x_1602_; uint8_t v___x_1603_; 
v___x_1602_ = lean_array_get_size(v_as_1600_);
v___x_1603_ = lean_nat_dec_lt(v_j_1601_, v___x_1602_);
if (v___x_1603_ == 0)
{
lean_object* v___x_1604_; 
lean_dec(v_j_1601_);
v___x_1604_ = lean_box(0);
return v___x_1604_;
}
else
{
lean_object* v___x_1605_; uint8_t v___x_1606_; 
v___x_1605_ = lean_array_fget_borrowed(v_as_1600_, v_j_1601_);
v___x_1606_ = lean_expr_eqv(v___x_1605_, v_fst_1599_);
if (v___x_1606_ == 0)
{
lean_object* v___x_1607_; lean_object* v___x_1608_; 
v___x_1607_ = lean_unsigned_to_nat(1u);
v___x_1608_ = lean_nat_add(v_j_1601_, v___x_1607_);
lean_dec(v_j_1601_);
v_j_1601_ = v___x_1608_;
goto _start;
}
else
{
lean_object* v___x_1610_; 
v___x_1610_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1610_, 0, v_j_1601_);
return v___x_1610_;
}
}
}
}
LEAN_EXPORT lean_object* l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0___boxed(lean_object* v_fst_1611_, lean_object* v_as_1612_, lean_object* v_j_1613_){
_start:
{
lean_object* v_res_1614_; 
v_res_1614_ = l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0(v_fst_1611_, v_as_1612_, v_j_1613_);
lean_dec_ref(v_as_1612_);
lean_dec_ref(v_fst_1611_);
return v_res_1614_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg(lean_object* v_upperBound_1615_, lean_object* v_xs_1616_, lean_object* v___x_1617_, lean_object* v_a_1618_, lean_object* v___x_1619_, lean_object* v_a_1620_, lean_object* v_b_1621_, lean_object* v___y_1622_, lean_object* v___y_1623_, lean_object* v___y_1624_, lean_object* v___y_1625_){
_start:
{
lean_object* v_a_1628_; uint8_t v___x_1632_; 
v___x_1632_ = lean_nat_dec_lt(v_a_1620_, v_upperBound_1615_);
if (v___x_1632_ == 0)
{
lean_object* v___x_1633_; 
lean_dec(v_a_1620_);
lean_dec(v_a_1618_);
v___x_1633_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1633_, 0, v_b_1621_);
return v___x_1633_;
}
else
{
lean_object* v_snd_1634_; lean_object* v_fst_1635_; lean_object* v___x_1637_; uint8_t v_isShared_1638_; uint8_t v_isSharedCheck_1722_; 
v_snd_1634_ = lean_ctor_get(v_b_1621_, 1);
v_fst_1635_ = lean_ctor_get(v_b_1621_, 0);
v_isSharedCheck_1722_ = !lean_is_exclusive(v_b_1621_);
if (v_isSharedCheck_1722_ == 0)
{
v___x_1637_ = v_b_1621_;
v_isShared_1638_ = v_isSharedCheck_1722_;
goto v_resetjp_1636_;
}
else
{
lean_inc(v_snd_1634_);
lean_inc(v_fst_1635_);
lean_dec(v_b_1621_);
v___x_1637_ = lean_box(0);
v_isShared_1638_ = v_isSharedCheck_1722_;
goto v_resetjp_1636_;
}
v_resetjp_1636_:
{
lean_object* v_fst_1639_; lean_object* v_snd_1640_; lean_object* v___x_1642_; uint8_t v_isShared_1643_; uint8_t v_isSharedCheck_1721_; 
v_fst_1639_ = lean_ctor_get(v_snd_1634_, 0);
v_snd_1640_ = lean_ctor_get(v_snd_1634_, 1);
v_isSharedCheck_1721_ = !lean_is_exclusive(v_snd_1634_);
if (v_isSharedCheck_1721_ == 0)
{
v___x_1642_ = v_snd_1634_;
v_isShared_1643_ = v_isSharedCheck_1721_;
goto v_resetjp_1641_;
}
else
{
lean_inc(v_snd_1640_);
lean_inc(v_fst_1639_);
lean_dec(v_snd_1634_);
v___x_1642_ = lean_box(0);
v_isShared_1643_ = v_isSharedCheck_1721_;
goto v_resetjp_1641_;
}
v_resetjp_1641_:
{
lean_object* v___x_1644_; lean_object* v___x_1645_; lean_object* v___x_1646_; 
v___x_1644_ = lean_array_fget_borrowed(v_xs_1616_, v_a_1620_);
v___x_1645_ = l_Lean_Expr_fvarId_x21(v___x_1644_);
v___x_1646_ = l_Lean_FVarId_getDecl___redArg(v___x_1645_, v___y_1622_, v___y_1624_, v___y_1625_);
if (lean_obj_tag(v___x_1646_) == 0)
{
lean_object* v_a_1647_; lean_object* v___x_1648_; uint8_t v___x_1649_; lean_object* v___x_1650_; lean_object* v_fst_1651_; lean_object* v_snd_1652_; lean_object* v___x_1654_; uint8_t v_isShared_1655_; uint8_t v_isSharedCheck_1712_; 
v_a_1647_ = lean_ctor_get(v___x_1646_, 0);
lean_inc(v_a_1647_);
lean_dec_ref_known(v___x_1646_, 1);
v___x_1648_ = l_Lean_LocalDecl_type(v_a_1647_);
lean_dec(v_a_1647_);
v___x_1649_ = 0;
v___x_1650_ = l_Lean_Compiler_LCNF_Uniqueness_peelMarks(v___x_1648_, v___x_1649_);
v_fst_1651_ = lean_ctor_get(v___x_1650_, 0);
v_snd_1652_ = lean_ctor_get(v___x_1650_, 1);
v_isSharedCheck_1712_ = !lean_is_exclusive(v___x_1650_);
if (v_isSharedCheck_1712_ == 0)
{
v___x_1654_ = v___x_1650_;
v_isShared_1655_ = v_isSharedCheck_1712_;
goto v_resetjp_1653_;
}
else
{
lean_inc(v_snd_1652_);
lean_inc(v_fst_1651_);
lean_dec(v___x_1650_);
v___x_1654_ = lean_box(0);
v_isShared_1655_ = v_isSharedCheck_1712_;
goto v_resetjp_1653_;
}
v_resetjp_1653_:
{
lean_object* v___x_1656_; 
lean_inc(v_fst_1651_);
v___x_1656_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v_fst_1651_, v___y_1624_, v___y_1625_);
if (lean_obj_tag(v___x_1656_) == 0)
{
lean_object* v_a_1657_; uint8_t v___x_1673_; uint8_t v___x_1674_; 
v_a_1657_ = lean_ctor_get(v___x_1656_, 0);
lean_inc(v_a_1657_);
lean_dec_ref_known(v___x_1656_, 1);
v___x_1673_ = lean_unbox(v_snd_1652_);
lean_dec(v_snd_1652_);
v___x_1674_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v___x_1673_, v___x_1649_);
if (v___x_1674_ == 0)
{
lean_dec(v_a_1657_);
lean_dec(v_fst_1651_);
goto v___jp_1658_;
}
else
{
uint8_t v___x_1675_; 
v___x_1675_ = lean_unbox(v_a_1657_);
lean_dec(v_a_1657_);
if (v___x_1675_ == 0)
{
lean_object* v___x_1676_; lean_object* v___x_1677_; 
lean_del_object(v___x_1654_);
lean_del_object(v___x_1642_);
lean_del_object(v___x_1637_);
v___x_1676_ = lean_unsigned_to_nat(0u);
v___x_1677_ = l_Array_findIdx_x3f_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__0(v_fst_1651_, v___x_1619_, v___x_1676_);
if (lean_obj_tag(v___x_1677_) == 0)
{
lean_object* v___x_1678_; lean_object* v___x_1679_; lean_object* v___x_1680_; lean_object* v___x_1681_; 
v___x_1678_ = lean_array_get_size(v___x_1619_);
v___x_1679_ = lean_box(2);
v___x_1680_ = lean_array_push(v_fst_1635_, v___x_1679_);
v___x_1681_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg(v___x_1678_, v___x_1619_, v_fst_1651_, v_a_1620_, v_upperBound_1615_, v___x_1676_, v_snd_1640_);
lean_dec(v_fst_1651_);
if (lean_obj_tag(v___x_1681_) == 0)
{
lean_object* v_a_1682_; lean_object* v___x_1683_; lean_object* v___x_1684_; 
v_a_1682_ = lean_ctor_get(v___x_1681_, 0);
lean_inc(v_a_1682_);
lean_dec_ref_known(v___x_1681_, 1);
v___x_1683_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1683_, 0, v_fst_1639_);
lean_ctor_set(v___x_1683_, 1, v_a_1682_);
v___x_1684_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1684_, 0, v___x_1680_);
lean_ctor_set(v___x_1684_, 1, v___x_1683_);
v_a_1628_ = v___x_1684_;
goto v___jp_1627_;
}
else
{
lean_object* v_a_1685_; lean_object* v___x_1687_; uint8_t v_isShared_1688_; uint8_t v_isSharedCheck_1692_; 
lean_dec_ref(v___x_1680_);
lean_dec(v_fst_1639_);
lean_dec(v_a_1620_);
lean_dec(v_a_1618_);
v_a_1685_ = lean_ctor_get(v___x_1681_, 0);
v_isSharedCheck_1692_ = !lean_is_exclusive(v___x_1681_);
if (v_isSharedCheck_1692_ == 0)
{
v___x_1687_ = v___x_1681_;
v_isShared_1688_ = v_isSharedCheck_1692_;
goto v_resetjp_1686_;
}
else
{
lean_inc(v_a_1685_);
lean_dec(v___x_1681_);
v___x_1687_ = lean_box(0);
v_isShared_1688_ = v_isSharedCheck_1692_;
goto v_resetjp_1686_;
}
v_resetjp_1686_:
{
lean_object* v___x_1690_; 
if (v_isShared_1688_ == 0)
{
v___x_1690_ = v___x_1687_;
goto v_reusejp_1689_;
}
else
{
lean_object* v_reuseFailAlloc_1691_; 
v_reuseFailAlloc_1691_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1691_, 0, v_a_1685_);
v___x_1690_ = v_reuseFailAlloc_1691_;
goto v_reusejp_1689_;
}
v_reusejp_1689_:
{
return v___x_1690_;
}
}
}
}
else
{
lean_object* v_val_1693_; lean_object* v___x_1695_; uint8_t v_isShared_1696_; uint8_t v_isSharedCheck_1703_; 
lean_dec(v_fst_1651_);
v_val_1693_ = lean_ctor_get(v___x_1677_, 0);
v_isSharedCheck_1703_ = !lean_is_exclusive(v___x_1677_);
if (v_isSharedCheck_1703_ == 0)
{
v___x_1695_ = v___x_1677_;
v_isShared_1696_ = v_isSharedCheck_1703_;
goto v_resetjp_1694_;
}
else
{
lean_inc(v_val_1693_);
lean_dec(v___x_1677_);
v___x_1695_ = lean_box(0);
v_isShared_1696_ = v_isSharedCheck_1703_;
goto v_resetjp_1694_;
}
v_resetjp_1694_:
{
lean_object* v___x_1698_; 
if (v_isShared_1696_ == 0)
{
lean_ctor_set_tag(v___x_1695_, 0);
v___x_1698_ = v___x_1695_;
goto v_reusejp_1697_;
}
else
{
lean_object* v_reuseFailAlloc_1702_; 
v_reuseFailAlloc_1702_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1702_, 0, v_val_1693_);
v___x_1698_ = v_reuseFailAlloc_1702_;
goto v_reusejp_1697_;
}
v_reusejp_1697_:
{
lean_object* v___x_1699_; lean_object* v___x_1700_; lean_object* v___x_1701_; 
v___x_1699_ = lean_array_push(v_fst_1635_, v___x_1698_);
v___x_1700_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1700_, 0, v_fst_1639_);
lean_ctor_set(v___x_1700_, 1, v_snd_1640_);
v___x_1701_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1701_, 0, v___x_1699_);
lean_ctor_set(v___x_1701_, 1, v___x_1700_);
v_a_1628_ = v___x_1701_;
goto v___jp_1627_;
}
}
}
}
else
{
lean_dec(v_fst_1651_);
goto v___jp_1658_;
}
}
v___jp_1658_:
{
lean_object* v___x_1659_; lean_object* v___x_1660_; lean_object* v___x_1661_; lean_object* v___x_1662_; lean_object* v___x_1664_; 
v___x_1659_ = lean_array_get_size(v_fst_1639_);
v___x_1660_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1660_, 0, v___x_1659_);
v___x_1661_ = lean_array_push(v_fst_1635_, v___x_1660_);
v___x_1662_ = lean_nat_sub(v_a_1620_, v___x_1617_);
lean_inc(v_a_1618_);
if (v_isShared_1655_ == 0)
{
lean_ctor_set(v___x_1654_, 1, v___x_1662_);
lean_ctor_set(v___x_1654_, 0, v_a_1618_);
v___x_1664_ = v___x_1654_;
goto v_reusejp_1663_;
}
else
{
lean_object* v_reuseFailAlloc_1672_; 
v_reuseFailAlloc_1672_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1672_, 0, v_a_1618_);
lean_ctor_set(v_reuseFailAlloc_1672_, 1, v___x_1662_);
v___x_1664_ = v_reuseFailAlloc_1672_;
goto v_reusejp_1663_;
}
v_reusejp_1663_:
{
lean_object* v___x_1665_; lean_object* v___x_1667_; 
v___x_1665_ = lean_array_push(v_fst_1639_, v___x_1664_);
if (v_isShared_1643_ == 0)
{
lean_ctor_set(v___x_1642_, 0, v___x_1665_);
v___x_1667_ = v___x_1642_;
goto v_reusejp_1666_;
}
else
{
lean_object* v_reuseFailAlloc_1671_; 
v_reuseFailAlloc_1671_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1671_, 0, v___x_1665_);
lean_ctor_set(v_reuseFailAlloc_1671_, 1, v_snd_1640_);
v___x_1667_ = v_reuseFailAlloc_1671_;
goto v_reusejp_1666_;
}
v_reusejp_1666_:
{
lean_object* v___x_1669_; 
if (v_isShared_1638_ == 0)
{
lean_ctor_set(v___x_1637_, 1, v___x_1667_);
lean_ctor_set(v___x_1637_, 0, v___x_1661_);
v___x_1669_ = v___x_1637_;
goto v_reusejp_1668_;
}
else
{
lean_object* v_reuseFailAlloc_1670_; 
v_reuseFailAlloc_1670_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1670_, 0, v___x_1661_);
lean_ctor_set(v_reuseFailAlloc_1670_, 1, v___x_1667_);
v___x_1669_ = v_reuseFailAlloc_1670_;
goto v_reusejp_1668_;
}
v_reusejp_1668_:
{
v_a_1628_ = v___x_1669_;
goto v___jp_1627_;
}
}
}
}
}
else
{
lean_object* v_a_1704_; lean_object* v___x_1706_; uint8_t v_isShared_1707_; uint8_t v_isSharedCheck_1711_; 
lean_del_object(v___x_1654_);
lean_dec(v_snd_1652_);
lean_dec(v_fst_1651_);
lean_del_object(v___x_1642_);
lean_dec(v_snd_1640_);
lean_dec(v_fst_1639_);
lean_del_object(v___x_1637_);
lean_dec(v_fst_1635_);
lean_dec(v_a_1620_);
lean_dec(v_a_1618_);
v_a_1704_ = lean_ctor_get(v___x_1656_, 0);
v_isSharedCheck_1711_ = !lean_is_exclusive(v___x_1656_);
if (v_isSharedCheck_1711_ == 0)
{
v___x_1706_ = v___x_1656_;
v_isShared_1707_ = v_isSharedCheck_1711_;
goto v_resetjp_1705_;
}
else
{
lean_inc(v_a_1704_);
lean_dec(v___x_1656_);
v___x_1706_ = lean_box(0);
v_isShared_1707_ = v_isSharedCheck_1711_;
goto v_resetjp_1705_;
}
v_resetjp_1705_:
{
lean_object* v___x_1709_; 
if (v_isShared_1707_ == 0)
{
v___x_1709_ = v___x_1706_;
goto v_reusejp_1708_;
}
else
{
lean_object* v_reuseFailAlloc_1710_; 
v_reuseFailAlloc_1710_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1710_, 0, v_a_1704_);
v___x_1709_ = v_reuseFailAlloc_1710_;
goto v_reusejp_1708_;
}
v_reusejp_1708_:
{
return v___x_1709_;
}
}
}
}
}
else
{
lean_object* v_a_1713_; lean_object* v___x_1715_; uint8_t v_isShared_1716_; uint8_t v_isSharedCheck_1720_; 
lean_del_object(v___x_1642_);
lean_dec(v_snd_1640_);
lean_dec(v_fst_1639_);
lean_del_object(v___x_1637_);
lean_dec(v_fst_1635_);
lean_dec(v_a_1620_);
lean_dec(v_a_1618_);
v_a_1713_ = lean_ctor_get(v___x_1646_, 0);
v_isSharedCheck_1720_ = !lean_is_exclusive(v___x_1646_);
if (v_isSharedCheck_1720_ == 0)
{
v___x_1715_ = v___x_1646_;
v_isShared_1716_ = v_isSharedCheck_1720_;
goto v_resetjp_1714_;
}
else
{
lean_inc(v_a_1713_);
lean_dec(v___x_1646_);
v___x_1715_ = lean_box(0);
v_isShared_1716_ = v_isSharedCheck_1720_;
goto v_resetjp_1714_;
}
v_resetjp_1714_:
{
lean_object* v___x_1718_; 
if (v_isShared_1716_ == 0)
{
v___x_1718_ = v___x_1715_;
goto v_reusejp_1717_;
}
else
{
lean_object* v_reuseFailAlloc_1719_; 
v_reuseFailAlloc_1719_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1719_, 0, v_a_1713_);
v___x_1718_ = v_reuseFailAlloc_1719_;
goto v_reusejp_1717_;
}
v_reusejp_1717_:
{
return v___x_1718_;
}
}
}
}
}
}
v___jp_1627_:
{
lean_object* v___x_1629_; lean_object* v___x_1630_; 
v___x_1629_ = lean_unsigned_to_nat(1u);
v___x_1630_ = lean_nat_add(v_a_1620_, v___x_1629_);
lean_dec(v_a_1620_);
v_a_1620_ = v___x_1630_;
v_b_1621_ = v_a_1628_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg___boxed(lean_object* v_upperBound_1723_, lean_object* v_xs_1724_, lean_object* v___x_1725_, lean_object* v_a_1726_, lean_object* v___x_1727_, lean_object* v_a_1728_, lean_object* v_b_1729_, lean_object* v___y_1730_, lean_object* v___y_1731_, lean_object* v___y_1732_, lean_object* v___y_1733_, lean_object* v___y_1734_){
_start:
{
lean_object* v_res_1735_; 
v_res_1735_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg(v_upperBound_1723_, v_xs_1724_, v___x_1725_, v_a_1726_, v___x_1727_, v_a_1728_, v_b_1729_, v___y_1730_, v___y_1731_, v___y_1732_, v___y_1733_);
lean_dec(v___y_1733_);
lean_dec_ref(v___y_1732_);
lean_dec(v___y_1731_);
lean_dec_ref(v___y_1730_);
lean_dec_ref(v___x_1727_);
lean_dec(v___x_1725_);
lean_dec_ref(v_xs_1724_);
lean_dec(v_upperBound_1723_);
return v_res_1735_;
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0(lean_object* v___x_1738_, lean_object* v_fst_1739_, lean_object* v_snd_1740_, lean_object* v_head_1741_, lean_object* v_xs_1742_, lean_object* v_x_1743_, lean_object* v___y_1744_, lean_object* v___y_1745_, lean_object* v___y_1746_, lean_object* v___y_1747_){
_start:
{
lean_object* v___x_1749_; lean_object* v___x_1750_; lean_object* v___x_1751_; lean_object* v___x_1752_; lean_object* v___x_1753_; lean_object* v___x_1754_; lean_object* v___x_1755_; 
v___x_1749_ = lean_unsigned_to_nat(0u);
lean_inc_n(v___x_1738_, 2);
v___x_1750_ = l_Array_extract___redArg(v_xs_1742_, v___x_1749_, v___x_1738_);
v___x_1751_ = lean_array_get_size(v_xs_1742_);
v___x_1752_ = ((lean_object*)(l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___closed__0));
v___x_1753_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1753_, 0, v_fst_1739_);
lean_ctor_set(v___x_1753_, 1, v_snd_1740_);
v___x_1754_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1754_, 0, v___x_1752_);
lean_ctor_set(v___x_1754_, 1, v___x_1753_);
v___x_1755_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg(v___x_1751_, v_xs_1742_, v___x_1738_, v_head_1741_, v___x_1750_, v___x_1738_, v___x_1754_, v___y_1744_, v___y_1745_, v___y_1746_, v___y_1747_);
lean_dec_ref(v___x_1750_);
lean_dec(v___x_1738_);
if (lean_obj_tag(v___x_1755_) == 0)
{
lean_object* v_a_1756_; lean_object* v___x_1758_; uint8_t v_isShared_1759_; uint8_t v_isSharedCheck_1781_; 
v_a_1756_ = lean_ctor_get(v___x_1755_, 0);
v_isSharedCheck_1781_ = !lean_is_exclusive(v___x_1755_);
if (v_isSharedCheck_1781_ == 0)
{
v___x_1758_ = v___x_1755_;
v_isShared_1759_ = v_isSharedCheck_1781_;
goto v_resetjp_1757_;
}
else
{
lean_inc(v_a_1756_);
lean_dec(v___x_1755_);
v___x_1758_ = lean_box(0);
v_isShared_1759_ = v_isSharedCheck_1781_;
goto v_resetjp_1757_;
}
v_resetjp_1757_:
{
lean_object* v_snd_1760_; lean_object* v_fst_1761_; lean_object* v___x_1763_; uint8_t v_isShared_1764_; uint8_t v_isSharedCheck_1780_; 
v_snd_1760_ = lean_ctor_get(v_a_1756_, 1);
v_fst_1761_ = lean_ctor_get(v_a_1756_, 0);
v_isSharedCheck_1780_ = !lean_is_exclusive(v_a_1756_);
if (v_isSharedCheck_1780_ == 0)
{
v___x_1763_ = v_a_1756_;
v_isShared_1764_ = v_isSharedCheck_1780_;
goto v_resetjp_1762_;
}
else
{
lean_inc(v_snd_1760_);
lean_inc(v_fst_1761_);
lean_dec(v_a_1756_);
v___x_1763_ = lean_box(0);
v_isShared_1764_ = v_isSharedCheck_1780_;
goto v_resetjp_1762_;
}
v_resetjp_1762_:
{
lean_object* v_fst_1765_; lean_object* v_snd_1766_; lean_object* v___x_1768_; uint8_t v_isShared_1769_; uint8_t v_isSharedCheck_1779_; 
v_fst_1765_ = lean_ctor_get(v_snd_1760_, 0);
v_snd_1766_ = lean_ctor_get(v_snd_1760_, 1);
v_isSharedCheck_1779_ = !lean_is_exclusive(v_snd_1760_);
if (v_isSharedCheck_1779_ == 0)
{
v___x_1768_ = v_snd_1760_;
v_isShared_1769_ = v_isSharedCheck_1779_;
goto v_resetjp_1767_;
}
else
{
lean_inc(v_snd_1766_);
lean_inc(v_fst_1765_);
lean_dec(v_snd_1760_);
v___x_1768_ = lean_box(0);
v_isShared_1769_ = v_isSharedCheck_1779_;
goto v_resetjp_1767_;
}
v_resetjp_1767_:
{
lean_object* v___x_1771_; 
if (v_isShared_1769_ == 0)
{
v___x_1771_ = v___x_1768_;
goto v_reusejp_1770_;
}
else
{
lean_object* v_reuseFailAlloc_1778_; 
v_reuseFailAlloc_1778_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1778_, 0, v_fst_1765_);
lean_ctor_set(v_reuseFailAlloc_1778_, 1, v_snd_1766_);
v___x_1771_ = v_reuseFailAlloc_1778_;
goto v_reusejp_1770_;
}
v_reusejp_1770_:
{
lean_object* v___x_1773_; 
if (v_isShared_1764_ == 0)
{
lean_ctor_set(v___x_1763_, 1, v___x_1771_);
v___x_1773_ = v___x_1763_;
goto v_reusejp_1772_;
}
else
{
lean_object* v_reuseFailAlloc_1777_; 
v_reuseFailAlloc_1777_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1777_, 0, v_fst_1761_);
lean_ctor_set(v_reuseFailAlloc_1777_, 1, v___x_1771_);
v___x_1773_ = v_reuseFailAlloc_1777_;
goto v_reusejp_1772_;
}
v_reusejp_1772_:
{
lean_object* v___x_1775_; 
if (v_isShared_1759_ == 0)
{
lean_ctor_set(v___x_1758_, 0, v___x_1773_);
v___x_1775_ = v___x_1758_;
goto v_reusejp_1774_;
}
else
{
lean_object* v_reuseFailAlloc_1776_; 
v_reuseFailAlloc_1776_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1776_, 0, v___x_1773_);
v___x_1775_ = v_reuseFailAlloc_1776_;
goto v_reusejp_1774_;
}
v_reusejp_1774_:
{
return v___x_1775_;
}
}
}
}
}
}
}
else
{
return v___x_1755_;
}
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___boxed(lean_object* v___x_1782_, lean_object* v_fst_1783_, lean_object* v_snd_1784_, lean_object* v_head_1785_, lean_object* v_xs_1786_, lean_object* v_x_1787_, lean_object* v___y_1788_, lean_object* v___y_1789_, lean_object* v___y_1790_, lean_object* v___y_1791_, lean_object* v___y_1792_){
_start:
{
lean_object* v_res_1793_; 
v_res_1793_ = l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0(v___x_1782_, v_fst_1783_, v_snd_1784_, v_head_1785_, v_xs_1786_, v_x_1787_, v___y_1788_, v___y_1789_, v___y_1790_, v___y_1791_);
lean_dec(v___y_1791_);
lean_dec_ref(v___y_1790_);
lean_dec(v___y_1789_);
lean_dec_ref(v___y_1788_);
lean_dec_ref(v_x_1787_);
lean_dec_ref(v_xs_1786_);
return v_res_1793_;
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg(lean_object* v___x_1796_, lean_object* v_as_x27_1797_, lean_object* v_b_1798_, lean_object* v___y_1799_, lean_object* v___y_1800_, lean_object* v___y_1801_, lean_object* v___y_1802_){
_start:
{
if (lean_obj_tag(v_as_x27_1797_) == 0)
{
lean_object* v___x_1804_; 
lean_dec(v___x_1796_);
v___x_1804_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1804_, 0, v_b_1798_);
return v___x_1804_;
}
else
{
lean_object* v_snd_1805_; lean_object* v___x_1807_; uint8_t v_isShared_1808_; uint8_t v_isSharedCheck_1878_; 
v_snd_1805_ = lean_ctor_get(v_b_1798_, 1);
v_isSharedCheck_1878_ = !lean_is_exclusive(v_b_1798_);
if (v_isSharedCheck_1878_ == 0)
{
lean_object* v_unused_1879_; 
v_unused_1879_ = lean_ctor_get(v_b_1798_, 0);
lean_dec(v_unused_1879_);
v___x_1807_ = v_b_1798_;
v_isShared_1808_ = v_isSharedCheck_1878_;
goto v_resetjp_1806_;
}
else
{
lean_inc(v_snd_1805_);
lean_dec(v_b_1798_);
v___x_1807_ = lean_box(0);
v_isShared_1808_ = v_isSharedCheck_1878_;
goto v_resetjp_1806_;
}
v_resetjp_1806_:
{
lean_object* v_snd_1809_; lean_object* v_head_1810_; lean_object* v_tail_1811_; lean_object* v_fst_1812_; lean_object* v___x_1814_; uint8_t v_isShared_1815_; uint8_t v_isSharedCheck_1876_; 
v_snd_1809_ = lean_ctor_get(v_snd_1805_, 1);
lean_inc(v_snd_1809_);
v_head_1810_ = lean_ctor_get(v_as_x27_1797_, 0);
v_tail_1811_ = lean_ctor_get(v_as_x27_1797_, 1);
v_fst_1812_ = lean_ctor_get(v_snd_1805_, 0);
v_isSharedCheck_1876_ = !lean_is_exclusive(v_snd_1805_);
if (v_isSharedCheck_1876_ == 0)
{
lean_object* v_unused_1877_; 
v_unused_1877_ = lean_ctor_get(v_snd_1805_, 1);
lean_dec(v_unused_1877_);
v___x_1814_ = v_snd_1805_;
v_isShared_1815_ = v_isSharedCheck_1876_;
goto v_resetjp_1813_;
}
else
{
lean_inc(v_fst_1812_);
lean_dec(v_snd_1805_);
v___x_1814_ = lean_box(0);
v_isShared_1815_ = v_isSharedCheck_1876_;
goto v_resetjp_1813_;
}
v_resetjp_1813_:
{
lean_object* v_fst_1816_; lean_object* v_snd_1817_; lean_object* v___x_1819_; uint8_t v_isShared_1820_; uint8_t v_isSharedCheck_1875_; 
v_fst_1816_ = lean_ctor_get(v_snd_1809_, 0);
v_snd_1817_ = lean_ctor_get(v_snd_1809_, 1);
v_isSharedCheck_1875_ = !lean_is_exclusive(v_snd_1809_);
if (v_isSharedCheck_1875_ == 0)
{
v___x_1819_ = v_snd_1809_;
v_isShared_1820_ = v_isSharedCheck_1875_;
goto v_resetjp_1818_;
}
else
{
lean_inc(v_snd_1817_);
lean_inc(v_fst_1816_);
lean_dec(v_snd_1809_);
v___x_1819_ = lean_box(0);
v_isShared_1820_ = v_isSharedCheck_1875_;
goto v_resetjp_1818_;
}
v_resetjp_1818_:
{
uint8_t v___x_1833_; lean_object* v___x_1834_; lean_object* v___f_1835_; lean_object* v___x_1836_; lean_object* v_env_1837_; lean_object* v___x_1838_; 
v___x_1833_ = 0;
v___x_1834_ = lean_box(0);
lean_inc_n(v_head_1810_, 2);
lean_inc(v_snd_1817_);
lean_inc(v_fst_1812_);
lean_inc(v___x_1796_);
v___f_1835_ = lean_alloc_closure((void*)(l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___lam__0___boxed), 11, 4);
lean_closure_set(v___f_1835_, 0, v___x_1796_);
lean_closure_set(v___f_1835_, 1, v_fst_1812_);
lean_closure_set(v___f_1835_, 2, v_snd_1817_);
lean_closure_set(v___f_1835_, 3, v_head_1810_);
v___x_1836_ = lean_st_ref_get(v___y_1802_);
v_env_1837_ = lean_ctor_get(v___x_1836_, 0);
lean_inc_ref(v_env_1837_);
lean_dec(v___x_1836_);
v___x_1838_ = l_Lean_Environment_find_x3f(v_env_1837_, v_head_1810_, v___x_1833_);
if (lean_obj_tag(v___x_1838_) == 1)
{
lean_object* v_val_1839_; 
v_val_1839_ = lean_ctor_get(v___x_1838_, 0);
lean_inc(v_val_1839_);
lean_dec_ref_known(v___x_1838_, 1);
if (lean_obj_tag(v_val_1839_) == 6)
{
lean_object* v_val_1840_; lean_object* v_toConstantVal_1841_; lean_object* v_type_1842_; lean_object* v___x_1843_; 
lean_del_object(v___x_1819_);
lean_dec(v_snd_1817_);
lean_del_object(v___x_1814_);
lean_dec(v_fst_1812_);
lean_del_object(v___x_1807_);
v_val_1840_ = lean_ctor_get(v_val_1839_, 0);
lean_inc_ref(v_val_1840_);
lean_dec_ref_known(v_val_1839_, 1);
v_toConstantVal_1841_ = lean_ctor_get(v_val_1840_, 0);
lean_inc_ref(v_toConstantVal_1841_);
lean_dec_ref(v_val_1840_);
v_type_1842_ = lean_ctor_get(v_toConstantVal_1841_, 2);
lean_inc_ref(v_type_1842_);
lean_dec_ref(v_toConstantVal_1841_);
v___x_1843_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_type_1842_, v___f_1835_, v___x_1833_, v___y_1799_, v___y_1800_, v___y_1801_, v___y_1802_);
if (lean_obj_tag(v___x_1843_) == 0)
{
lean_object* v_a_1844_; lean_object* v_snd_1845_; lean_object* v_fst_1846_; lean_object* v___x_1848_; uint8_t v_isShared_1849_; uint8_t v_isSharedCheck_1866_; 
v_a_1844_ = lean_ctor_get(v___x_1843_, 0);
lean_inc(v_a_1844_);
lean_dec_ref_known(v___x_1843_, 1);
v_snd_1845_ = lean_ctor_get(v_a_1844_, 1);
v_fst_1846_ = lean_ctor_get(v_a_1844_, 0);
v_isSharedCheck_1866_ = !lean_is_exclusive(v_a_1844_);
if (v_isSharedCheck_1866_ == 0)
{
v___x_1848_ = v_a_1844_;
v_isShared_1849_ = v_isSharedCheck_1866_;
goto v_resetjp_1847_;
}
else
{
lean_inc(v_snd_1845_);
lean_inc(v_fst_1846_);
lean_dec(v_a_1844_);
v___x_1848_ = lean_box(0);
v_isShared_1849_ = v_isSharedCheck_1866_;
goto v_resetjp_1847_;
}
v_resetjp_1847_:
{
lean_object* v_fst_1850_; lean_object* v_snd_1851_; lean_object* v___x_1853_; uint8_t v_isShared_1854_; uint8_t v_isSharedCheck_1865_; 
v_fst_1850_ = lean_ctor_get(v_snd_1845_, 0);
v_snd_1851_ = lean_ctor_get(v_snd_1845_, 1);
v_isSharedCheck_1865_ = !lean_is_exclusive(v_snd_1845_);
if (v_isSharedCheck_1865_ == 0)
{
v___x_1853_ = v_snd_1845_;
v_isShared_1854_ = v_isSharedCheck_1865_;
goto v_resetjp_1852_;
}
else
{
lean_inc(v_snd_1851_);
lean_inc(v_fst_1850_);
lean_dec(v_snd_1845_);
v___x_1853_ = lean_box(0);
v_isShared_1854_ = v_isSharedCheck_1865_;
goto v_resetjp_1852_;
}
v_resetjp_1852_:
{
lean_object* v___x_1856_; 
lean_inc(v_head_1810_);
if (v_isShared_1854_ == 0)
{
lean_ctor_set(v___x_1853_, 1, v_fst_1846_);
lean_ctor_set(v___x_1853_, 0, v_head_1810_);
v___x_1856_ = v___x_1853_;
goto v_reusejp_1855_;
}
else
{
lean_object* v_reuseFailAlloc_1864_; 
v_reuseFailAlloc_1864_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1864_, 0, v_head_1810_);
lean_ctor_set(v_reuseFailAlloc_1864_, 1, v_fst_1846_);
v___x_1856_ = v_reuseFailAlloc_1864_;
goto v_reusejp_1855_;
}
v_reusejp_1855_:
{
lean_object* v___x_1857_; lean_object* v___x_1859_; 
v___x_1857_ = lean_array_push(v_fst_1816_, v___x_1856_);
if (v_isShared_1849_ == 0)
{
lean_ctor_set(v___x_1848_, 1, v_snd_1851_);
lean_ctor_set(v___x_1848_, 0, v___x_1857_);
v___x_1859_ = v___x_1848_;
goto v_reusejp_1858_;
}
else
{
lean_object* v_reuseFailAlloc_1863_; 
v_reuseFailAlloc_1863_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1863_, 0, v___x_1857_);
lean_ctor_set(v_reuseFailAlloc_1863_, 1, v_snd_1851_);
v___x_1859_ = v_reuseFailAlloc_1863_;
goto v_reusejp_1858_;
}
v_reusejp_1858_:
{
lean_object* v___x_1860_; lean_object* v___x_1861_; 
v___x_1860_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1860_, 0, v_fst_1850_);
lean_ctor_set(v___x_1860_, 1, v___x_1859_);
v___x_1861_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1861_, 0, v___x_1834_);
lean_ctor_set(v___x_1861_, 1, v___x_1860_);
v_as_x27_1797_ = v_tail_1811_;
v_b_1798_ = v___x_1861_;
goto _start;
}
}
}
}
}
else
{
lean_object* v_a_1867_; lean_object* v___x_1869_; uint8_t v_isShared_1870_; uint8_t v_isSharedCheck_1874_; 
lean_dec(v_fst_1816_);
lean_dec(v___x_1796_);
v_a_1867_ = lean_ctor_get(v___x_1843_, 0);
v_isSharedCheck_1874_ = !lean_is_exclusive(v___x_1843_);
if (v_isSharedCheck_1874_ == 0)
{
v___x_1869_ = v___x_1843_;
v_isShared_1870_ = v_isSharedCheck_1874_;
goto v_resetjp_1868_;
}
else
{
lean_inc(v_a_1867_);
lean_dec(v___x_1843_);
v___x_1869_ = lean_box(0);
v_isShared_1870_ = v_isSharedCheck_1874_;
goto v_resetjp_1868_;
}
v_resetjp_1868_:
{
lean_object* v___x_1872_; 
if (v_isShared_1870_ == 0)
{
v___x_1872_ = v___x_1869_;
goto v_reusejp_1871_;
}
else
{
lean_object* v_reuseFailAlloc_1873_; 
v_reuseFailAlloc_1873_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1873_, 0, v_a_1867_);
v___x_1872_ = v_reuseFailAlloc_1873_;
goto v_reusejp_1871_;
}
v_reusejp_1871_:
{
return v___x_1872_;
}
}
}
}
else
{
lean_dec(v_val_1839_);
lean_dec_ref(v___f_1835_);
lean_dec(v___x_1796_);
goto v___jp_1821_;
}
}
else
{
lean_dec(v___x_1838_);
lean_dec_ref(v___f_1835_);
lean_dec(v___x_1796_);
goto v___jp_1821_;
}
v___jp_1821_:
{
lean_object* v___x_1822_; lean_object* v___x_1824_; 
v___x_1822_ = ((lean_object*)(l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___closed__0));
if (v_isShared_1820_ == 0)
{
v___x_1824_ = v___x_1819_;
goto v_reusejp_1823_;
}
else
{
lean_object* v_reuseFailAlloc_1832_; 
v_reuseFailAlloc_1832_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1832_, 0, v_fst_1816_);
lean_ctor_set(v_reuseFailAlloc_1832_, 1, v_snd_1817_);
v___x_1824_ = v_reuseFailAlloc_1832_;
goto v_reusejp_1823_;
}
v_reusejp_1823_:
{
lean_object* v___x_1826_; 
if (v_isShared_1815_ == 0)
{
lean_ctor_set(v___x_1814_, 1, v___x_1824_);
v___x_1826_ = v___x_1814_;
goto v_reusejp_1825_;
}
else
{
lean_object* v_reuseFailAlloc_1831_; 
v_reuseFailAlloc_1831_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1831_, 0, v_fst_1812_);
lean_ctor_set(v_reuseFailAlloc_1831_, 1, v___x_1824_);
v___x_1826_ = v_reuseFailAlloc_1831_;
goto v_reusejp_1825_;
}
v_reusejp_1825_:
{
lean_object* v___x_1828_; 
if (v_isShared_1808_ == 0)
{
lean_ctor_set(v___x_1807_, 1, v___x_1826_);
lean_ctor_set(v___x_1807_, 0, v___x_1822_);
v___x_1828_ = v___x_1807_;
goto v_reusejp_1827_;
}
else
{
lean_object* v_reuseFailAlloc_1830_; 
v_reuseFailAlloc_1830_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1830_, 0, v___x_1822_);
lean_ctor_set(v_reuseFailAlloc_1830_, 1, v___x_1826_);
v___x_1828_ = v_reuseFailAlloc_1830_;
goto v_reusejp_1827_;
}
v_reusejp_1827_:
{
lean_object* v___x_1829_; 
v___x_1829_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1829_, 0, v___x_1828_);
return v___x_1829_;
}
}
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg___boxed(lean_object* v___x_1880_, lean_object* v_as_x27_1881_, lean_object* v_b_1882_, lean_object* v___y_1883_, lean_object* v___y_1884_, lean_object* v___y_1885_, lean_object* v___y_1886_, lean_object* v___y_1887_){
_start:
{
lean_object* v_res_1888_; 
v_res_1888_ = l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg(v___x_1880_, v_as_x27_1881_, v_b_1882_, v___y_1883_, v___y_1884_, v___y_1885_, v___y_1886_);
lean_dec(v___y_1886_);
lean_dec_ref(v___y_1885_);
lean_dec(v___y_1884_);
lean_dec_ref(v___y_1883_);
lean_dec(v_as_x27_1881_);
return v_res_1888_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout(lean_object* v_indName_1891_, lean_object* v_a_1892_, lean_object* v_a_1893_, lean_object* v_a_1894_, lean_object* v_a_1895_){
_start:
{
lean_object* v___x_1900_; lean_object* v_env_1901_; uint8_t v___x_1902_; lean_object* v___x_1903_; 
v___x_1900_ = lean_st_ref_get(v_a_1895_);
v_env_1901_ = lean_ctor_get(v___x_1900_, 0);
lean_inc_ref(v_env_1901_);
lean_dec(v___x_1900_);
v___x_1902_ = 0;
v___x_1903_ = l_Lean_Environment_find_x3f(v_env_1901_, v_indName_1891_, v___x_1902_);
if (lean_obj_tag(v___x_1903_) == 1)
{
lean_object* v_val_1904_; lean_object* v___x_1906_; uint8_t v_isShared_1907_; uint8_t v_isSharedCheck_1949_; 
v_val_1904_ = lean_ctor_get(v___x_1903_, 0);
v_isSharedCheck_1949_ = !lean_is_exclusive(v___x_1903_);
if (v_isSharedCheck_1949_ == 0)
{
v___x_1906_ = v___x_1903_;
v_isShared_1907_ = v_isSharedCheck_1949_;
goto v_resetjp_1905_;
}
else
{
lean_inc(v_val_1904_);
lean_dec(v___x_1903_);
v___x_1906_ = lean_box(0);
v_isShared_1907_ = v_isSharedCheck_1949_;
goto v_resetjp_1905_;
}
v_resetjp_1905_:
{
if (lean_obj_tag(v_val_1904_) == 5)
{
lean_object* v_val_1908_; lean_object* v_numParams_1909_; lean_object* v_ctors_1910_; lean_object* v___x_1911_; lean_object* v___x_1912_; lean_object* v___x_1913_; lean_object* v___x_1914_; lean_object* v___x_1915_; lean_object* v___x_1916_; lean_object* v___x_1917_; lean_object* v___x_1918_; 
v_val_1908_ = lean_ctor_get(v_val_1904_, 0);
lean_inc_ref(v_val_1908_);
lean_dec_ref_known(v_val_1904_, 1);
v_numParams_1909_ = lean_ctor_get(v_val_1908_, 1);
lean_inc_n(v_numParams_1909_, 3);
v_ctors_1910_ = lean_ctor_get(v_val_1908_, 4);
lean_inc(v_ctors_1910_);
lean_dec_ref(v_val_1908_);
v___x_1911_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0));
v___x_1912_ = lean_box(v___x_1902_);
v___x_1913_ = lean_mk_array(v_numParams_1909_, v___x_1912_);
v___x_1914_ = lean_box(0);
v___x_1915_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1915_, 0, v___x_1911_);
lean_ctor_set(v___x_1915_, 1, v___x_1913_);
v___x_1916_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1916_, 0, v___x_1911_);
lean_ctor_set(v___x_1916_, 1, v___x_1915_);
v___x_1917_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1917_, 0, v___x_1914_);
lean_ctor_set(v___x_1917_, 1, v___x_1916_);
v___x_1918_ = l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg(v_numParams_1909_, v_ctors_1910_, v___x_1917_, v_a_1892_, v_a_1893_, v_a_1894_, v_a_1895_);
lean_dec(v_ctors_1910_);
if (lean_obj_tag(v___x_1918_) == 0)
{
lean_object* v_a_1919_; lean_object* v___x_1921_; uint8_t v_isShared_1922_; uint8_t v_isSharedCheck_1940_; 
v_a_1919_ = lean_ctor_get(v___x_1918_, 0);
v_isSharedCheck_1940_ = !lean_is_exclusive(v___x_1918_);
if (v_isSharedCheck_1940_ == 0)
{
v___x_1921_ = v___x_1918_;
v_isShared_1922_ = v_isSharedCheck_1940_;
goto v_resetjp_1920_;
}
else
{
lean_inc(v_a_1919_);
lean_dec(v___x_1918_);
v___x_1921_ = lean_box(0);
v_isShared_1922_ = v_isSharedCheck_1940_;
goto v_resetjp_1920_;
}
v_resetjp_1920_:
{
lean_object* v_fst_1923_; 
v_fst_1923_ = lean_ctor_get(v_a_1919_, 0);
if (lean_obj_tag(v_fst_1923_) == 0)
{
lean_object* v_snd_1924_; lean_object* v_snd_1925_; lean_object* v_fst_1926_; lean_object* v_fst_1927_; lean_object* v_snd_1928_; lean_object* v___x_1929_; lean_object* v___x_1931_; 
v_snd_1924_ = lean_ctor_get(v_a_1919_, 1);
lean_inc(v_snd_1924_);
lean_dec(v_a_1919_);
v_snd_1925_ = lean_ctor_get(v_snd_1924_, 1);
lean_inc(v_snd_1925_);
v_fst_1926_ = lean_ctor_get(v_snd_1924_, 0);
lean_inc(v_fst_1926_);
lean_dec(v_snd_1924_);
v_fst_1927_ = lean_ctor_get(v_snd_1925_, 0);
lean_inc(v_fst_1927_);
v_snd_1928_ = lean_ctor_get(v_snd_1925_, 1);
lean_inc(v_snd_1928_);
lean_dec(v_snd_1925_);
v___x_1929_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v___x_1929_, 0, v_numParams_1909_);
lean_ctor_set(v___x_1929_, 1, v_fst_1926_);
lean_ctor_set(v___x_1929_, 2, v_fst_1927_);
lean_ctor_set(v___x_1929_, 3, v_snd_1928_);
if (v_isShared_1907_ == 0)
{
lean_ctor_set(v___x_1906_, 0, v___x_1929_);
v___x_1931_ = v___x_1906_;
goto v_reusejp_1930_;
}
else
{
lean_object* v_reuseFailAlloc_1935_; 
v_reuseFailAlloc_1935_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1935_, 0, v___x_1929_);
v___x_1931_ = v_reuseFailAlloc_1935_;
goto v_reusejp_1930_;
}
v_reusejp_1930_:
{
lean_object* v___x_1933_; 
if (v_isShared_1922_ == 0)
{
lean_ctor_set(v___x_1921_, 0, v___x_1931_);
v___x_1933_ = v___x_1921_;
goto v_reusejp_1932_;
}
else
{
lean_object* v_reuseFailAlloc_1934_; 
v_reuseFailAlloc_1934_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1934_, 0, v___x_1931_);
v___x_1933_ = v_reuseFailAlloc_1934_;
goto v_reusejp_1932_;
}
v_reusejp_1932_:
{
return v___x_1933_;
}
}
}
else
{
lean_object* v_val_1936_; lean_object* v___x_1938_; 
lean_inc_ref(v_fst_1923_);
lean_dec(v_a_1919_);
lean_dec(v_numParams_1909_);
lean_del_object(v___x_1906_);
v_val_1936_ = lean_ctor_get(v_fst_1923_, 0);
lean_inc(v_val_1936_);
lean_dec_ref_known(v_fst_1923_, 1);
if (v_isShared_1922_ == 0)
{
lean_ctor_set(v___x_1921_, 0, v_val_1936_);
v___x_1938_ = v___x_1921_;
goto v_reusejp_1937_;
}
else
{
lean_object* v_reuseFailAlloc_1939_; 
v_reuseFailAlloc_1939_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1939_, 0, v_val_1936_);
v___x_1938_ = v_reuseFailAlloc_1939_;
goto v_reusejp_1937_;
}
v_reusejp_1937_:
{
return v___x_1938_;
}
}
}
}
else
{
lean_object* v_a_1941_; lean_object* v___x_1943_; uint8_t v_isShared_1944_; uint8_t v_isSharedCheck_1948_; 
lean_dec(v_numParams_1909_);
lean_del_object(v___x_1906_);
v_a_1941_ = lean_ctor_get(v___x_1918_, 0);
v_isSharedCheck_1948_ = !lean_is_exclusive(v___x_1918_);
if (v_isSharedCheck_1948_ == 0)
{
v___x_1943_ = v___x_1918_;
v_isShared_1944_ = v_isSharedCheck_1948_;
goto v_resetjp_1942_;
}
else
{
lean_inc(v_a_1941_);
lean_dec(v___x_1918_);
v___x_1943_ = lean_box(0);
v_isShared_1944_ = v_isSharedCheck_1948_;
goto v_resetjp_1942_;
}
v_resetjp_1942_:
{
lean_object* v___x_1946_; 
if (v_isShared_1944_ == 0)
{
v___x_1946_ = v___x_1943_;
goto v_reusejp_1945_;
}
else
{
lean_object* v_reuseFailAlloc_1947_; 
v_reuseFailAlloc_1947_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1947_, 0, v_a_1941_);
v___x_1946_ = v_reuseFailAlloc_1947_;
goto v_reusejp_1945_;
}
v_reusejp_1945_:
{
return v___x_1946_;
}
}
}
}
else
{
lean_del_object(v___x_1906_);
lean_dec(v_val_1904_);
goto v___jp_1897_;
}
}
}
else
{
lean_dec(v___x_1903_);
goto v___jp_1897_;
}
v___jp_1897_:
{
lean_object* v___x_1898_; lean_object* v___x_1899_; 
v___x_1898_ = lean_box(0);
v___x_1899_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1899_, 0, v___x_1898_);
return v___x_1899_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___boxed(lean_object* v_indName_1950_, lean_object* v_a_1951_, lean_object* v_a_1952_, lean_object* v_a_1953_, lean_object* v_a_1954_, lean_object* v_a_1955_){
_start:
{
lean_object* v_res_1956_; 
v_res_1956_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout(v_indName_1950_, v_a_1951_, v_a_1952_, v_a_1953_, v_a_1954_);
lean_dec(v_a_1954_);
lean_dec_ref(v_a_1953_);
lean_dec(v_a_1952_);
lean_dec_ref(v_a_1951_);
return v_res_1956_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1(lean_object* v_upperBound_1957_, lean_object* v___x_1958_, lean_object* v_fst_1959_, lean_object* v_next_1960_, lean_object* v_upperBound_1961_, lean_object* v_inst_1962_, lean_object* v_R_1963_, lean_object* v_a_1964_, lean_object* v_b_1965_, lean_object* v_c_1966_, lean_object* v___y_1967_, lean_object* v___y_1968_, lean_object* v___y_1969_, lean_object* v___y_1970_){
_start:
{
lean_object* v___x_1972_; 
v___x_1972_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___redArg(v_upperBound_1957_, v___x_1958_, v_fst_1959_, v_next_1960_, v_upperBound_1961_, v_a_1964_, v_b_1965_);
return v___x_1972_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1___boxed(lean_object* v_upperBound_1973_, lean_object* v___x_1974_, lean_object* v_fst_1975_, lean_object* v_next_1976_, lean_object* v_upperBound_1977_, lean_object* v_inst_1978_, lean_object* v_R_1979_, lean_object* v_a_1980_, lean_object* v_b_1981_, lean_object* v_c_1982_, lean_object* v___y_1983_, lean_object* v___y_1984_, lean_object* v___y_1985_, lean_object* v___y_1986_, lean_object* v___y_1987_){
_start:
{
lean_object* v_res_1988_; 
v_res_1988_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__1(v_upperBound_1973_, v___x_1974_, v_fst_1975_, v_next_1976_, v_upperBound_1977_, v_inst_1978_, v_R_1979_, v_a_1980_, v_b_1981_, v_c_1982_, v___y_1983_, v___y_1984_, v___y_1985_, v___y_1986_);
lean_dec(v___y_1986_);
lean_dec_ref(v___y_1985_);
lean_dec(v___y_1984_);
lean_dec_ref(v___y_1983_);
lean_dec(v_upperBound_1977_);
lean_dec(v_next_1976_);
lean_dec_ref(v_fst_1975_);
lean_dec_ref(v___x_1974_);
lean_dec(v_upperBound_1973_);
return v_res_1988_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2(lean_object* v_upperBound_1989_, lean_object* v_xs_1990_, lean_object* v___x_1991_, lean_object* v_a_1992_, lean_object* v___x_1993_, lean_object* v_inst_1994_, lean_object* v_R_1995_, lean_object* v_a_1996_, lean_object* v_b_1997_, lean_object* v_c_1998_, lean_object* v___y_1999_, lean_object* v___y_2000_, lean_object* v___y_2001_, lean_object* v___y_2002_){
_start:
{
lean_object* v___x_2004_; 
v___x_2004_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___redArg(v_upperBound_1989_, v_xs_1990_, v___x_1991_, v_a_1992_, v___x_1993_, v_a_1996_, v_b_1997_, v___y_1999_, v___y_2000_, v___y_2001_, v___y_2002_);
return v___x_2004_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2___boxed(lean_object* v_upperBound_2005_, lean_object* v_xs_2006_, lean_object* v___x_2007_, lean_object* v_a_2008_, lean_object* v___x_2009_, lean_object* v_inst_2010_, lean_object* v_R_2011_, lean_object* v_a_2012_, lean_object* v_b_2013_, lean_object* v_c_2014_, lean_object* v___y_2015_, lean_object* v___y_2016_, lean_object* v___y_2017_, lean_object* v___y_2018_, lean_object* v___y_2019_){
_start:
{
lean_object* v_res_2020_; 
v_res_2020_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__2(v_upperBound_2005_, v_xs_2006_, v___x_2007_, v_a_2008_, v___x_2009_, v_inst_2010_, v_R_2011_, v_a_2012_, v_b_2013_, v_c_2014_, v___y_2015_, v___y_2016_, v___y_2017_, v___y_2018_);
lean_dec(v___y_2018_);
lean_dec_ref(v___y_2017_);
lean_dec(v___y_2016_);
lean_dec_ref(v___y_2015_);
lean_dec_ref(v___x_2009_);
lean_dec(v___x_2007_);
lean_dec_ref(v_xs_2006_);
lean_dec(v_upperBound_2005_);
return v_res_2020_;
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4(lean_object* v___x_2021_, lean_object* v_as_2022_, lean_object* v_as_x27_2023_, lean_object* v_b_2024_, lean_object* v_a_2025_, lean_object* v___y_2026_, lean_object* v___y_2027_, lean_object* v___y_2028_, lean_object* v___y_2029_){
_start:
{
lean_object* v___x_2031_; 
v___x_2031_ = l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___redArg(v___x_2021_, v_as_x27_2023_, v_b_2024_, v___y_2026_, v___y_2027_, v___y_2028_, v___y_2029_);
return v___x_2031_;
}
}
LEAN_EXPORT lean_object* l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4___boxed(lean_object* v___x_2032_, lean_object* v_as_2033_, lean_object* v_as_x27_2034_, lean_object* v_b_2035_, lean_object* v_a_2036_, lean_object* v___y_2037_, lean_object* v___y_2038_, lean_object* v___y_2039_, lean_object* v___y_2040_, lean_object* v___y_2041_){
_start:
{
lean_object* v_res_2042_; 
v_res_2042_ = l_List_forIn_x27_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__4(v___x_2032_, v_as_2033_, v_as_x27_2034_, v_b_2035_, v_a_2036_, v___y_2037_, v___y_2038_, v___y_2039_, v___y_2040_);
lean_dec(v___y_2040_);
lean_dec_ref(v___y_2039_);
lean_dec(v___y_2038_);
lean_dec_ref(v___y_2037_);
lean_dec(v_as_x27_2034_);
lean_dec(v_as_2033_);
return v_res_2042_;
}
}
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(lean_object* v_env_2043_, lean_object* v___y_2044_){
_start:
{
lean_object* v___x_2046_; lean_object* v_nextMacroScope_2047_; lean_object* v_ngen_2048_; lean_object* v_auxDeclNGen_2049_; lean_object* v_traceState_2050_; lean_object* v_recordedDeps_2051_; lean_object* v_messages_2052_; lean_object* v_infoState_2053_; lean_object* v_snapshotTasks_2054_; lean_object* v___x_2056_; uint8_t v_isShared_2057_; uint8_t v_isSharedCheck_2065_; 
v___x_2046_ = lean_st_ref_take(v___y_2044_);
v_nextMacroScope_2047_ = lean_ctor_get(v___x_2046_, 1);
v_ngen_2048_ = lean_ctor_get(v___x_2046_, 2);
v_auxDeclNGen_2049_ = lean_ctor_get(v___x_2046_, 3);
v_traceState_2050_ = lean_ctor_get(v___x_2046_, 4);
v_recordedDeps_2051_ = lean_ctor_get(v___x_2046_, 6);
v_messages_2052_ = lean_ctor_get(v___x_2046_, 7);
v_infoState_2053_ = lean_ctor_get(v___x_2046_, 8);
v_snapshotTasks_2054_ = lean_ctor_get(v___x_2046_, 9);
v_isSharedCheck_2065_ = !lean_is_exclusive(v___x_2046_);
if (v_isSharedCheck_2065_ == 0)
{
lean_object* v_unused_2066_; lean_object* v_unused_2067_; 
v_unused_2066_ = lean_ctor_get(v___x_2046_, 5);
lean_dec(v_unused_2066_);
v_unused_2067_ = lean_ctor_get(v___x_2046_, 0);
lean_dec(v_unused_2067_);
v___x_2056_ = v___x_2046_;
v_isShared_2057_ = v_isSharedCheck_2065_;
goto v_resetjp_2055_;
}
else
{
lean_inc(v_snapshotTasks_2054_);
lean_inc(v_infoState_2053_);
lean_inc(v_messages_2052_);
lean_inc(v_recordedDeps_2051_);
lean_inc(v_traceState_2050_);
lean_inc(v_auxDeclNGen_2049_);
lean_inc(v_ngen_2048_);
lean_inc(v_nextMacroScope_2047_);
lean_dec(v___x_2046_);
v___x_2056_ = lean_box(0);
v_isShared_2057_ = v_isSharedCheck_2065_;
goto v_resetjp_2055_;
}
v_resetjp_2055_:
{
lean_object* v___x_2058_; lean_object* v___x_2059_; lean_object* v___x_2061_; 
v___x_2058_ = lean_box(0);
v___x_2059_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
if (v_isShared_2057_ == 0)
{
lean_ctor_set(v___x_2056_, 5, v___x_2059_);
lean_ctor_set(v___x_2056_, 0, v_env_2043_);
v___x_2061_ = v___x_2056_;
goto v_reusejp_2060_;
}
else
{
lean_object* v_reuseFailAlloc_2064_; 
v_reuseFailAlloc_2064_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_2064_, 0, v_env_2043_);
lean_ctor_set(v_reuseFailAlloc_2064_, 1, v_nextMacroScope_2047_);
lean_ctor_set(v_reuseFailAlloc_2064_, 2, v_ngen_2048_);
lean_ctor_set(v_reuseFailAlloc_2064_, 3, v_auxDeclNGen_2049_);
lean_ctor_set(v_reuseFailAlloc_2064_, 4, v_traceState_2050_);
lean_ctor_set(v_reuseFailAlloc_2064_, 5, v___x_2059_);
lean_ctor_set(v_reuseFailAlloc_2064_, 6, v_recordedDeps_2051_);
lean_ctor_set(v_reuseFailAlloc_2064_, 7, v_messages_2052_);
lean_ctor_set(v_reuseFailAlloc_2064_, 8, v_infoState_2053_);
lean_ctor_set(v_reuseFailAlloc_2064_, 9, v_snapshotTasks_2054_);
v___x_2061_ = v_reuseFailAlloc_2064_;
goto v_reusejp_2060_;
}
v_reusejp_2060_:
{
lean_object* v___x_2062_; lean_object* v___x_2063_; 
v___x_2062_ = lean_st_ref_put(v___y_2044_, v___x_2061_);
v___x_2063_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2063_, 0, v___x_2058_);
return v___x_2063_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg___boxed(lean_object* v_env_2068_, lean_object* v___y_2069_, lean_object* v___y_2070_){
_start:
{
lean_object* v_res_2071_; 
v_res_2071_ = l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(v_env_2068_, v___y_2069_);
lean_dec(v___y_2069_);
return v_res_2071_;
}
}
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0(lean_object* v_env_2072_, lean_object* v___y_2073_, lean_object* v___y_2074_){
_start:
{
lean_object* v___x_2076_; 
v___x_2076_ = l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(v_env_2072_, v___y_2074_);
return v___x_2076_;
}
}
LEAN_EXPORT lean_object* l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___boxed(lean_object* v_env_2077_, lean_object* v___y_2078_, lean_object* v___y_2079_, lean_object* v___y_2080_){
_start:
{
lean_object* v_res_2081_; 
v_res_2081_ = l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0(v_env_2077_, v___y_2078_, v___y_2079_);
lean_dec(v___y_2079_);
lean_dec_ref(v___y_2078_);
return v_res_2081_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0(lean_object* v___x_2082_, lean_object* v_x_2083_){
_start:
{
lean_inc(v___x_2082_);
return v___x_2082_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0___boxed(lean_object* v___x_2084_, lean_object* v_x_2085_){
_start:
{
lean_object* v_res_2086_; 
v_res_2086_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0(v___x_2084_, v_x_2085_);
lean_dec_ref(v_x_2085_);
lean_dec(v___x_2084_);
return v_res_2086_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1(lean_object* v_a_2087_, lean_object* v_ngen_2088_, lean_object* v___x_2089_, uint8_t v___x_2090_, lean_object* v_env_2091_, uint8_t v___x_2092_, lean_object* v_a_x3f_2093_){
_start:
{
lean_object* v___x_2095_; lean_object* v_env_2096_; lean_object* v_nextMacroScope_2097_; lean_object* v_auxDeclNGen_2098_; lean_object* v_traceState_2099_; lean_object* v_cache_2100_; lean_object* v_recordedDeps_2101_; lean_object* v_messages_2102_; lean_object* v_infoState_2103_; lean_object* v_snapshotTasks_2104_; lean_object* v___x_2106_; uint8_t v_isShared_2107_; uint8_t v_isSharedCheck_2125_; 
v___x_2095_ = lean_st_ref_take(v_a_2087_);
v_env_2096_ = lean_ctor_get(v___x_2095_, 0);
v_nextMacroScope_2097_ = lean_ctor_get(v___x_2095_, 1);
v_auxDeclNGen_2098_ = lean_ctor_get(v___x_2095_, 3);
v_traceState_2099_ = lean_ctor_get(v___x_2095_, 4);
v_cache_2100_ = lean_ctor_get(v___x_2095_, 5);
v_recordedDeps_2101_ = lean_ctor_get(v___x_2095_, 6);
v_messages_2102_ = lean_ctor_get(v___x_2095_, 7);
v_infoState_2103_ = lean_ctor_get(v___x_2095_, 8);
v_snapshotTasks_2104_ = lean_ctor_get(v___x_2095_, 9);
v_isSharedCheck_2125_ = !lean_is_exclusive(v___x_2095_);
if (v_isSharedCheck_2125_ == 0)
{
lean_object* v_unused_2126_; 
v_unused_2126_ = lean_ctor_get(v___x_2095_, 2);
lean_dec(v_unused_2126_);
v___x_2106_ = v___x_2095_;
v_isShared_2107_ = v_isSharedCheck_2125_;
goto v_resetjp_2105_;
}
else
{
lean_inc(v_snapshotTasks_2104_);
lean_inc(v_infoState_2103_);
lean_inc(v_messages_2102_);
lean_inc(v_recordedDeps_2101_);
lean_inc(v_cache_2100_);
lean_inc(v_traceState_2099_);
lean_inc(v_auxDeclNGen_2098_);
lean_inc(v_nextMacroScope_2097_);
lean_inc(v_env_2096_);
lean_dec(v___x_2095_);
v___x_2106_ = lean_box(0);
v_isShared_2107_ = v_isSharedCheck_2125_;
goto v_resetjp_2105_;
}
v_resetjp_2105_:
{
lean_object* v___x_2109_; 
if (v_isShared_2107_ == 0)
{
lean_ctor_set(v___x_2106_, 2, v_ngen_2088_);
v___x_2109_ = v___x_2106_;
goto v_reusejp_2108_;
}
else
{
lean_object* v_reuseFailAlloc_2124_; 
v_reuseFailAlloc_2124_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_2124_, 0, v_env_2096_);
lean_ctor_set(v_reuseFailAlloc_2124_, 1, v_nextMacroScope_2097_);
lean_ctor_set(v_reuseFailAlloc_2124_, 2, v_ngen_2088_);
lean_ctor_set(v_reuseFailAlloc_2124_, 3, v_auxDeclNGen_2098_);
lean_ctor_set(v_reuseFailAlloc_2124_, 4, v_traceState_2099_);
lean_ctor_set(v_reuseFailAlloc_2124_, 5, v_cache_2100_);
lean_ctor_set(v_reuseFailAlloc_2124_, 6, v_recordedDeps_2101_);
lean_ctor_set(v_reuseFailAlloc_2124_, 7, v_messages_2102_);
lean_ctor_set(v_reuseFailAlloc_2124_, 8, v_infoState_2103_);
lean_ctor_set(v_reuseFailAlloc_2124_, 9, v_snapshotTasks_2104_);
v___x_2109_ = v_reuseFailAlloc_2124_;
goto v_reusejp_2108_;
}
v_reusejp_2108_:
{
lean_object* v___x_2110_; lean_object* v___x_2111_; lean_object* v_env_2112_; lean_object* v___x_2113_; lean_object* v_asyncMode_2114_; uint8_t v_logWrites_2115_; lean_object* v___x_2116_; lean_object* v___x_2117_; lean_object* v___f_2118_; 
v___x_2110_ = lean_st_ref_put(v_a_2087_, v___x_2109_);
v___x_2111_ = lean_st_ref_get(v_a_2087_);
v_env_2112_ = lean_ctor_get(v___x_2111_, 0);
lean_inc_ref(v_env_2112_);
lean_dec(v___x_2111_);
v___x_2113_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_2114_ = lean_ctor_get(v___x_2113_, 2);
v_logWrites_2115_ = lean_ctor_get_uint8(v___x_2113_, sizeof(void*)*6);
v___x_2116_ = lean_box(0);
v___x_2117_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_2089_, v___x_2113_, v_env_2112_, v_asyncMode_2114_, v___x_2116_, v___x_2090_);
v___f_2118_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__0___boxed), 2, 1);
lean_closure_set(v___f_2118_, 0, v___x_2117_);
if (v_logWrites_2115_ == 0)
{
lean_object* v___x_2119_; lean_object* v___x_2120_; 
v___x_2119_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_2113_, v_env_2091_, v___f_2118_, v_asyncMode_2114_, v___x_2116_, v___x_2092_);
v___x_2120_ = l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(v___x_2119_, v_a_2087_);
return v___x_2120_;
}
else
{
lean_object* v___x_2121_; lean_object* v___x_2122_; lean_object* v___x_2123_; 
v___x_2121_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_2113_, v_env_2091_);
lean_dec_ref(v_env_2091_);
v___x_2122_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_2113_, v___x_2121_, v___f_2118_, v_asyncMode_2114_, v___x_2116_, v___x_2092_);
v___x_2123_ = l_Lean_setEnv___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__0___redArg(v___x_2122_, v_a_2087_);
return v___x_2123_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1___boxed(lean_object* v_a_2127_, lean_object* v_ngen_2128_, lean_object* v___x_2129_, lean_object* v___x_2130_, lean_object* v_env_2131_, lean_object* v___x_2132_, lean_object* v_a_x3f_2133_, lean_object* v___y_2134_){
_start:
{
uint8_t v___x_2197__boxed_2135_; uint8_t v___x_2198__boxed_2136_; lean_object* v_res_2137_; 
v___x_2197__boxed_2135_ = lean_unbox(v___x_2130_);
v___x_2198__boxed_2136_ = lean_unbox(v___x_2132_);
v_res_2137_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1(v_a_2127_, v_ngen_2128_, v___x_2129_, v___x_2197__boxed_2135_, v_env_2131_, v___x_2198__boxed_2136_, v_a_x3f_2133_);
lean_dec(v_a_x3f_2133_);
lean_dec_ref(v___x_2129_);
lean_dec(v_a_2127_);
return v_res_2137_;
}
}
static lean_object* _init_l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0(void){
_start:
{
lean_object* v___x_2138_; lean_object* v___x_2139_; 
v___x_2138_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0);
v___x_2139_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2139_, 0, v___x_2138_);
return v___x_2139_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg(){
_start:
{
lean_object* v___x_2141_; 
v___x_2141_ = lean_obj_once(&l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0, &l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0_once, _init_l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___closed__0);
return v___x_2141_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg___boxed(lean_object* v___dummy_2142_){
_start:
{
lean_object* v_res_2143_; 
v_res_2143_ = l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg();
return v_res_2143_;
}
}
static uint64_t _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1(void){
_start:
{
lean_object* v___x_2150_; uint64_t v___x_2151_; 
v___x_2150_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__0));
v___x_2151_ = l___private_Lean_Meta_Basic_0__Lean_Meta_Config_toKey(v___x_2150_);
return v___x_2151_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2(void){
_start:
{
uint64_t v___x_2152_; lean_object* v___x_2153_; lean_object* v___x_2154_; 
v___x_2152_ = lean_uint64_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__1);
v___x_2153_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__0));
v___x_2154_ = lean_alloc_ctor(0, 1, 8);
lean_ctor_set(v___x_2154_, 0, v___x_2153_);
lean_ctor_set_uint64(v___x_2154_, sizeof(void*)*1, v___x_2152_);
return v___x_2154_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3(void){
_start:
{
lean_object* v___x_2155_; lean_object* v___x_2156_; 
v___x_2155_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0, &l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0_once, _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default___closed__0);
v___x_2156_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2156_, 0, v___x_2155_);
return v___x_2156_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4(void){
_start:
{
lean_object* v___x_2157_; lean_object* v___x_2158_; lean_object* v___x_2159_; 
v___x_2157_ = lean_unsigned_to_nat(32u);
v___x_2158_ = lean_mk_empty_array_with_capacity(v___x_2157_);
v___x_2159_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2159_, 0, v___x_2158_);
return v___x_2159_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5(void){
_start:
{
size_t v___x_2160_; lean_object* v___x_2161_; lean_object* v___x_2162_; lean_object* v___x_2163_; lean_object* v___x_2164_; lean_object* v___x_2165_; 
v___x_2160_ = ((size_t)5ULL);
v___x_2161_ = lean_unsigned_to_nat(0u);
v___x_2162_ = lean_unsigned_to_nat(32u);
v___x_2163_ = lean_mk_empty_array_with_capacity(v___x_2162_);
v___x_2164_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__4);
v___x_2165_ = lean_alloc_ctor(0, 4, sizeof(size_t)*1);
lean_ctor_set(v___x_2165_, 0, v___x_2164_);
lean_ctor_set(v___x_2165_, 1, v___x_2163_);
lean_ctor_set(v___x_2165_, 2, v___x_2161_);
lean_ctor_set(v___x_2165_, 3, v___x_2161_);
lean_ctor_set_usize(v___x_2165_, 4, v___x_2160_);
return v___x_2165_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6(void){
_start:
{
lean_object* v___x_2166_; lean_object* v___x_2167_; lean_object* v___x_2168_; lean_object* v___x_2169_; 
v___x_2166_ = lean_box(1);
v___x_2167_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5);
v___x_2168_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2169_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_2169_, 0, v___x_2168_);
lean_ctor_set(v___x_2169_, 1, v___x_2167_);
lean_ctor_set(v___x_2169_, 2, v___x_2166_);
return v___x_2169_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8(void){
_start:
{
uint8_t v___x_2172_; lean_object* v___x_2173_; lean_object* v___x_2174_; lean_object* v___x_2175_; lean_object* v___x_2176_; lean_object* v___x_2177_; uint8_t v___x_2178_; lean_object* v___x_2179_; lean_object* v___x_2180_; 
v___x_2172_ = 1;
v___x_2173_ = lean_unsigned_to_nat(0u);
v___x_2174_ = lean_box(0);
v___x_2175_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__7));
v___x_2176_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__6);
v___x_2177_ = lean_box(1);
v___x_2178_ = 0;
v___x_2179_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__2);
v___x_2180_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_2180_, 0, v___x_2179_);
lean_ctor_set(v___x_2180_, 1, v___x_2177_);
lean_ctor_set(v___x_2180_, 2, v___x_2176_);
lean_ctor_set(v___x_2180_, 3, v___x_2175_);
lean_ctor_set(v___x_2180_, 4, v___x_2174_);
lean_ctor_set(v___x_2180_, 5, v___x_2173_);
lean_ctor_set(v___x_2180_, 6, v___x_2174_);
lean_ctor_set_uint8(v___x_2180_, sizeof(void*)*7, v___x_2178_);
lean_ctor_set_uint8(v___x_2180_, sizeof(void*)*7 + 1, v___x_2178_);
lean_ctor_set_uint8(v___x_2180_, sizeof(void*)*7 + 2, v___x_2178_);
lean_ctor_set_uint8(v___x_2180_, sizeof(void*)*7 + 3, v___x_2172_);
return v___x_2180_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9(void){
_start:
{
lean_object* v___x_2181_; lean_object* v___x_2182_; lean_object* v___x_2183_; 
v___x_2181_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2182_ = lean_unsigned_to_nat(0u);
v___x_2183_ = lean_alloc_ctor(0, 11, 0);
lean_ctor_set(v___x_2183_, 0, v___x_2182_);
lean_ctor_set(v___x_2183_, 1, v___x_2182_);
lean_ctor_set(v___x_2183_, 2, v___x_2182_);
lean_ctor_set(v___x_2183_, 3, v___x_2182_);
lean_ctor_set(v___x_2183_, 4, v___x_2181_);
lean_ctor_set(v___x_2183_, 5, v___x_2181_);
lean_ctor_set(v___x_2183_, 6, v___x_2181_);
lean_ctor_set(v___x_2183_, 7, v___x_2181_);
lean_ctor_set(v___x_2183_, 8, v___x_2181_);
lean_ctor_set(v___x_2183_, 9, v___x_2181_);
lean_ctor_set(v___x_2183_, 10, v___x_2181_);
return v___x_2183_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10(void){
_start:
{
lean_object* v___x_2184_; 
v___x_2184_ = l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1___redArg();
return v___x_2184_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11(void){
_start:
{
lean_object* v___x_2185_; lean_object* v___x_2186_; 
v___x_2185_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2186_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2186_, 0, v___x_2185_);
lean_ctor_set(v___x_2186_, 1, v___x_2185_);
return v___x_2186_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12(void){
_start:
{
lean_object* v___x_2187_; lean_object* v___x_2188_; lean_object* v___x_2189_; 
v___x_2187_ = lean_unsigned_to_nat(0u);
v___x_2188_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2189_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_2189_, 0, v___x_2188_);
lean_ctor_set(v___x_2189_, 1, v___x_2188_);
lean_ctor_set(v___x_2189_, 2, v___x_2187_);
return v___x_2189_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13(void){
_start:
{
lean_object* v___x_2190_; lean_object* v___x_2191_; lean_object* v___x_2192_; lean_object* v___x_2193_; lean_object* v___x_2194_; 
v___x_2190_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__12);
v___x_2191_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__11);
v___x_2192_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2193_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10);
v___x_2194_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v___x_2194_, 0, v___x_2193_);
lean_ctor_set(v___x_2194_, 1, v___x_2192_);
lean_ctor_set(v___x_2194_, 2, v___x_2191_);
lean_ctor_set(v___x_2194_, 3, v___x_2192_);
lean_ctor_set(v___x_2194_, 4, v___x_2192_);
lean_ctor_set(v___x_2194_, 5, v___x_2192_);
lean_ctor_set(v___x_2194_, 6, v___x_2190_);
return v___x_2194_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14(void){
_start:
{
lean_object* v___x_2195_; lean_object* v___x_2196_; 
v___x_2195_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__3);
v___x_2196_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_2196_, 0, v___x_2195_);
lean_ctor_set(v___x_2196_, 1, v___x_2195_);
lean_ctor_set(v___x_2196_, 2, v___x_2195_);
lean_ctor_set(v___x_2196_, 3, v___x_2195_);
lean_ctor_set(v___x_2196_, 4, v___x_2195_);
return v___x_2196_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15(void){
_start:
{
lean_object* v___x_2197_; lean_object* v___x_2198_; lean_object* v___x_2199_; lean_object* v___x_2200_; lean_object* v___x_2201_; lean_object* v___x_2202_; 
v___x_2197_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__14);
v___x_2198_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__5);
v___x_2199_ = lean_box(1);
v___x_2200_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__13);
v___x_2201_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__9);
v___x_2202_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_2202_, 0, v___x_2201_);
lean_ctor_set(v___x_2202_, 1, v___x_2200_);
lean_ctor_set(v___x_2202_, 2, v___x_2199_);
lean_ctor_set(v___x_2202_, 3, v___x_2198_);
lean_ctor_set(v___x_2202_, 4, v___x_2197_);
return v___x_2202_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(lean_object* v_x_2203_, lean_object* v_a_2204_, lean_object* v_a_2205_){
_start:
{
lean_object* v___x_2207_; lean_object* v___x_2208_; lean_object* v_ngen_2209_; lean_object* v___x_2210_; lean_object* v_env_2211_; uint8_t v___x_2212_; uint8_t v___x_2213_; lean_object* v___x_2214_; lean_object* v___x_2215_; lean_object* v___x_2216_; lean_object* v___x_2217_; lean_object* v___x_2218_; 
v___x_2207_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_2208_ = lean_st_ref_get(v_a_2205_);
v_ngen_2209_ = lean_ctor_get(v___x_2208_, 2);
lean_inc_ref(v_ngen_2209_);
lean_dec(v___x_2208_);
v___x_2210_ = lean_st_ref_get(v_a_2205_);
v_env_2211_ = lean_ctor_get(v___x_2210_, 0);
lean_inc_ref(v_env_2211_);
lean_dec(v___x_2210_);
v___x_2212_ = 0;
v___x_2213_ = 1;
v___x_2214_ = lean_box(0);
v___x_2215_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__8);
v___x_2216_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__15);
v___x_2217_ = lean_st_mk_ref(v___x_2216_);
lean_inc(v_a_2205_);
lean_inc_ref(v_a_2204_);
lean_inc(v___x_2217_);
v___x_2218_ = lean_apply_5(v_x_2203_, v___x_2215_, v___x_2217_, v_a_2204_, v_a_2205_, lean_box(0));
if (lean_obj_tag(v___x_2218_) == 0)
{
lean_object* v_a_2219_; lean_object* v___x_2221_; uint8_t v_isShared_2222_; uint8_t v_isSharedCheck_2236_; 
v_a_2219_ = lean_ctor_get(v___x_2218_, 0);
v_isSharedCheck_2236_ = !lean_is_exclusive(v___x_2218_);
if (v_isSharedCheck_2236_ == 0)
{
v___x_2221_ = v___x_2218_;
v_isShared_2222_ = v_isSharedCheck_2236_;
goto v_resetjp_2220_;
}
else
{
lean_inc(v_a_2219_);
lean_dec(v___x_2218_);
v___x_2221_ = lean_box(0);
v_isShared_2222_ = v_isSharedCheck_2236_;
goto v_resetjp_2220_;
}
v_resetjp_2220_:
{
lean_object* v___x_2223_; lean_object* v___x_2225_; 
v___x_2223_ = lean_st_ref_get(v___x_2217_);
lean_dec(v___x_2217_);
lean_dec(v___x_2223_);
lean_inc(v_a_2219_);
if (v_isShared_2222_ == 0)
{
lean_ctor_set_tag(v___x_2221_, 1);
v___x_2225_ = v___x_2221_;
goto v_reusejp_2224_;
}
else
{
lean_object* v_reuseFailAlloc_2235_; 
v_reuseFailAlloc_2235_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2235_, 0, v_a_2219_);
v___x_2225_ = v_reuseFailAlloc_2235_;
goto v_reusejp_2224_;
}
v_reusejp_2224_:
{
lean_object* v___x_2226_; lean_object* v___x_2228_; uint8_t v_isShared_2229_; uint8_t v_isSharedCheck_2233_; 
v___x_2226_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1(v_a_2205_, v_ngen_2209_, v___x_2207_, v___x_2212_, v_env_2211_, v___x_2213_, v___x_2225_);
lean_dec_ref(v___x_2225_);
v_isSharedCheck_2233_ = !lean_is_exclusive(v___x_2226_);
if (v_isSharedCheck_2233_ == 0)
{
lean_object* v_unused_2234_; 
v_unused_2234_ = lean_ctor_get(v___x_2226_, 0);
lean_dec(v_unused_2234_);
v___x_2228_ = v___x_2226_;
v_isShared_2229_ = v_isSharedCheck_2233_;
goto v_resetjp_2227_;
}
else
{
lean_dec(v___x_2226_);
v___x_2228_ = lean_box(0);
v_isShared_2229_ = v_isSharedCheck_2233_;
goto v_resetjp_2227_;
}
v_resetjp_2227_:
{
lean_object* v___x_2231_; 
if (v_isShared_2229_ == 0)
{
lean_ctor_set(v___x_2228_, 0, v_a_2219_);
v___x_2231_ = v___x_2228_;
goto v_reusejp_2230_;
}
else
{
lean_object* v_reuseFailAlloc_2232_; 
v_reuseFailAlloc_2232_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2232_, 0, v_a_2219_);
v___x_2231_ = v_reuseFailAlloc_2232_;
goto v_reusejp_2230_;
}
v_reusejp_2230_:
{
return v___x_2231_;
}
}
}
}
}
else
{
lean_object* v_a_2237_; lean_object* v___x_2238_; lean_object* v___x_2240_; uint8_t v_isShared_2241_; uint8_t v_isSharedCheck_2245_; 
lean_dec(v___x_2217_);
v_a_2237_ = lean_ctor_get(v___x_2218_, 0);
lean_inc(v_a_2237_);
lean_dec_ref_known(v___x_2218_, 1);
v___x_2238_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___lam__1(v_a_2205_, v_ngen_2209_, v___x_2207_, v___x_2212_, v_env_2211_, v___x_2213_, v___x_2214_);
v_isSharedCheck_2245_ = !lean_is_exclusive(v___x_2238_);
if (v_isSharedCheck_2245_ == 0)
{
lean_object* v_unused_2246_; 
v_unused_2246_ = lean_ctor_get(v___x_2238_, 0);
lean_dec(v_unused_2246_);
v___x_2240_ = v___x_2238_;
v_isShared_2241_ = v_isSharedCheck_2245_;
goto v_resetjp_2239_;
}
else
{
lean_dec(v___x_2238_);
v___x_2240_ = lean_box(0);
v_isShared_2241_ = v_isSharedCheck_2245_;
goto v_resetjp_2239_;
}
v_resetjp_2239_:
{
lean_object* v___x_2243_; 
if (v_isShared_2241_ == 0)
{
lean_ctor_set_tag(v___x_2240_, 1);
lean_ctor_set(v___x_2240_, 0, v_a_2237_);
v___x_2243_ = v___x_2240_;
goto v_reusejp_2242_;
}
else
{
lean_object* v_reuseFailAlloc_2244_; 
v_reuseFailAlloc_2244_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2244_, 0, v_a_2237_);
v___x_2243_ = v_reuseFailAlloc_2244_;
goto v_reusejp_2242_;
}
v_reusejp_2242_:
{
return v___x_2243_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___boxed(lean_object* v_x_2247_, lean_object* v_a_2248_, lean_object* v_a_2249_, lean_object* v_a_2250_){
_start:
{
lean_object* v_res_2251_; 
v_res_2251_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(v_x_2247_, v_a_2248_, v_a_2249_);
lean_dec(v_a_2249_);
lean_dec_ref(v_a_2248_);
return v_res_2251_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames(lean_object* v_00_u03b1_2252_, lean_object* v_x_2253_, lean_object* v_a_2254_, lean_object* v_a_2255_){
_start:
{
lean_object* v___x_2257_; 
v___x_2257_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(v_x_2253_, v_a_2254_, v_a_2255_);
return v___x_2257_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___boxed(lean_object* v_00_u03b1_2258_, lean_object* v_x_2259_, lean_object* v_a_2260_, lean_object* v_a_2261_, lean_object* v_a_2262_){
_start:
{
lean_object* v_res_2263_; 
v_res_2263_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames(v_00_u03b1_2258_, v_x_2259_, v_a_2260_, v_a_2261_);
lean_dec(v_a_2261_);
lean_dec_ref(v_a_2260_);
return v_res_2263_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_empty___at___00Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1_spec__1(lean_object* v_00_u03b2_2264_){
_start:
{
lean_object* v___x_2265_; 
v___x_2265_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10);
return v___x_2265_;
}
}
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1___redArg(){
_start:
{
lean_object* v___x_2267_; 
v___x_2267_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10);
return v___x_2267_;
}
}
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1___redArg___boxed(lean_object* v___dummy_2268_){
_start:
{
lean_object* v_res_2269_; 
v_res_2269_ = l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1___redArg();
return v_res_2269_;
}
}
LEAN_EXPORT lean_object* l_Lean_instInhabitedBudgetedCache_default___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames_spec__1(lean_object* v_00_u03b2_2270_){
_start:
{
lean_object* v___x_2271_; 
v___x_2271_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg___closed__10);
return v___x_2271_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f___lam__0(lean_object* v_indName_2272_, lean_object* v_a_2273_, lean_object* v_c_2274_){
_start:
{
lean_object* v_layouts_2275_; lean_object* v_contracts_2276_; lean_object* v_batch_2277_; lean_object* v_batchDemands_x3f_2278_; lean_object* v_markedDefs_2279_; lean_object* v_uniqueResults_2280_; lean_object* v___x_2282_; uint8_t v_isShared_2283_; uint8_t v_isSharedCheck_2288_; 
v_layouts_2275_ = lean_ctor_get(v_c_2274_, 0);
v_contracts_2276_ = lean_ctor_get(v_c_2274_, 1);
v_batch_2277_ = lean_ctor_get(v_c_2274_, 2);
v_batchDemands_x3f_2278_ = lean_ctor_get(v_c_2274_, 3);
v_markedDefs_2279_ = lean_ctor_get(v_c_2274_, 4);
v_uniqueResults_2280_ = lean_ctor_get(v_c_2274_, 5);
v_isSharedCheck_2288_ = !lean_is_exclusive(v_c_2274_);
if (v_isSharedCheck_2288_ == 0)
{
v___x_2282_ = v_c_2274_;
v_isShared_2283_ = v_isSharedCheck_2288_;
goto v_resetjp_2281_;
}
else
{
lean_inc(v_uniqueResults_2280_);
lean_inc(v_markedDefs_2279_);
lean_inc(v_batchDemands_x3f_2278_);
lean_inc(v_batch_2277_);
lean_inc(v_contracts_2276_);
lean_inc(v_layouts_2275_);
lean_dec(v_c_2274_);
v___x_2282_ = lean_box(0);
v_isShared_2283_ = v_isSharedCheck_2288_;
goto v_resetjp_2281_;
}
v_resetjp_2281_:
{
lean_object* v___x_2284_; lean_object* v___x_2286_; 
v___x_2284_ = l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(v_layouts_2275_, v_indName_2272_, v_a_2273_);
if (v_isShared_2283_ == 0)
{
lean_ctor_set(v___x_2282_, 0, v___x_2284_);
v___x_2286_ = v___x_2282_;
goto v_reusejp_2285_;
}
else
{
lean_object* v_reuseFailAlloc_2287_; 
v_reuseFailAlloc_2287_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_2287_, 0, v___x_2284_);
lean_ctor_set(v_reuseFailAlloc_2287_, 1, v_contracts_2276_);
lean_ctor_set(v_reuseFailAlloc_2287_, 2, v_batch_2277_);
lean_ctor_set(v_reuseFailAlloc_2287_, 3, v_batchDemands_x3f_2278_);
lean_ctor_set(v_reuseFailAlloc_2287_, 4, v_markedDefs_2279_);
lean_ctor_set(v_reuseFailAlloc_2287_, 5, v_uniqueResults_2280_);
v___x_2286_ = v_reuseFailAlloc_2287_;
goto v_reusejp_2285_;
}
v_reusejp_2285_:
{
return v___x_2286_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(lean_object* v_indName_2289_, lean_object* v_a_2290_, lean_object* v_a_2291_){
_start:
{
lean_object* v___y_2294_; lean_object* v_nextMacroScope_2295_; lean_object* v_ngen_2296_; lean_object* v_auxDeclNGen_2297_; lean_object* v_traceState_2298_; lean_object* v_recordedDeps_2299_; lean_object* v_messages_2300_; lean_object* v_infoState_2301_; lean_object* v_snapshotTasks_2302_; lean_object* v___y_2303_; lean_object* v_a_2309_; lean_object* v___x_2329_; lean_object* v___x_2330_; lean_object* v_env_2331_; lean_object* v___x_2332_; lean_object* v_asyncMode_2333_; lean_object* v___x_2334_; uint8_t v___x_2335_; lean_object* v___x_2336_; lean_object* v_layouts_2337_; lean_object* v___x_2338_; 
v___x_2329_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_2330_ = lean_st_ref_get(v_a_2291_);
v_env_2331_ = lean_ctor_get(v___x_2330_, 0);
lean_inc_ref(v_env_2331_);
lean_dec(v___x_2330_);
v___x_2332_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_2333_ = lean_ctor_get(v___x_2332_, 2);
v___x_2334_ = lean_box(0);
v___x_2335_ = 0;
v___x_2336_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_2329_, v___x_2332_, v_env_2331_, v_asyncMode_2333_, v___x_2334_, v___x_2335_);
v_layouts_2337_ = lean_ctor_get(v___x_2336_, 0);
lean_inc_ref(v_layouts_2337_);
lean_dec(v___x_2336_);
v___x_2338_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_layouts_2337_, v_indName_2289_);
lean_dec_ref(v_layouts_2337_);
if (lean_obj_tag(v___x_2338_) == 1)
{
lean_object* v_val_2339_; lean_object* v___x_2341_; uint8_t v_isShared_2342_; uint8_t v_isSharedCheck_2346_; 
lean_dec(v_indName_2289_);
v_val_2339_ = lean_ctor_get(v___x_2338_, 0);
v_isSharedCheck_2346_ = !lean_is_exclusive(v___x_2338_);
if (v_isSharedCheck_2346_ == 0)
{
v___x_2341_ = v___x_2338_;
v_isShared_2342_ = v_isSharedCheck_2346_;
goto v_resetjp_2340_;
}
else
{
lean_inc(v_val_2339_);
lean_dec(v___x_2338_);
v___x_2341_ = lean_box(0);
v_isShared_2342_ = v_isSharedCheck_2346_;
goto v_resetjp_2340_;
}
v_resetjp_2340_:
{
lean_object* v___x_2344_; 
if (v_isShared_2342_ == 0)
{
lean_ctor_set_tag(v___x_2341_, 0);
v___x_2344_ = v___x_2341_;
goto v_reusejp_2343_;
}
else
{
lean_object* v_reuseFailAlloc_2345_; 
v_reuseFailAlloc_2345_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2345_, 0, v_val_2339_);
v___x_2344_ = v_reuseFailAlloc_2345_;
goto v_reusejp_2343_;
}
v_reusejp_2343_:
{
return v___x_2344_;
}
}
}
else
{
lean_object* v___x_2347_; lean_object* v___x_2348_; 
lean_dec(v___x_2338_);
lean_inc(v_indName_2289_);
v___x_2347_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___boxed), 6, 1);
lean_closure_set(v___x_2347_, 0, v_indName_2289_);
v___x_2348_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(v___x_2347_, v_a_2290_, v_a_2291_);
if (lean_obj_tag(v___x_2348_) == 0)
{
lean_object* v_a_2349_; 
v_a_2349_ = lean_ctor_get(v___x_2348_, 0);
lean_inc(v_a_2349_);
lean_dec_ref_known(v___x_2348_, 1);
v_a_2309_ = v_a_2349_;
goto v___jp_2308_;
}
else
{
lean_object* v_a_2350_; uint8_t v___x_2351_; 
v_a_2350_ = lean_ctor_get(v___x_2348_, 0);
v___x_2351_ = l_Lean_Exception_isInterrupt(v_a_2350_);
if (v___x_2351_ == 0)
{
uint8_t v___x_2352_; 
lean_inc(v_a_2350_);
v___x_2352_ = l_Lean_Exception_isRuntime(v_a_2350_);
if (v___x_2352_ == 0)
{
lean_object* v___x_2353_; 
lean_dec_ref_known(v___x_2348_, 1);
v___x_2353_ = lean_box(0);
v_a_2309_ = v___x_2353_;
goto v___jp_2308_;
}
else
{
lean_dec(v_indName_2289_);
return v___x_2348_;
}
}
else
{
lean_dec(v_indName_2289_);
return v___x_2348_;
}
}
}
v___jp_2293_:
{
lean_object* v___x_2304_; lean_object* v___x_2305_; lean_object* v___x_2306_; lean_object* v___x_2307_; 
v___x_2304_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
v___x_2305_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v___x_2305_, 0, v___y_2303_);
lean_ctor_set(v___x_2305_, 1, v_nextMacroScope_2295_);
lean_ctor_set(v___x_2305_, 2, v_ngen_2296_);
lean_ctor_set(v___x_2305_, 3, v_auxDeclNGen_2297_);
lean_ctor_set(v___x_2305_, 4, v_traceState_2298_);
lean_ctor_set(v___x_2305_, 5, v___x_2304_);
lean_ctor_set(v___x_2305_, 6, v_recordedDeps_2299_);
lean_ctor_set(v___x_2305_, 7, v_messages_2300_);
lean_ctor_set(v___x_2305_, 8, v_infoState_2301_);
lean_ctor_set(v___x_2305_, 9, v_snapshotTasks_2302_);
v___x_2306_ = lean_st_ref_put(v_a_2291_, v___x_2305_);
v___x_2307_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2307_, 0, v___y_2294_);
return v___x_2307_;
}
v___jp_2308_:
{
lean_object* v___f_2310_; lean_object* v___x_2311_; lean_object* v_env_2312_; lean_object* v_nextMacroScope_2313_; lean_object* v_ngen_2314_; lean_object* v_auxDeclNGen_2315_; lean_object* v_traceState_2316_; lean_object* v_recordedDeps_2317_; lean_object* v_messages_2318_; lean_object* v_infoState_2319_; lean_object* v_snapshotTasks_2320_; lean_object* v___x_2321_; lean_object* v_asyncMode_2322_; uint8_t v_logWrites_2323_; lean_object* v___x_2324_; uint8_t v___x_2325_; 
lean_inc(v_a_2309_);
v___f_2310_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f___lam__0), 3, 2);
lean_closure_set(v___f_2310_, 0, v_indName_2289_);
lean_closure_set(v___f_2310_, 1, v_a_2309_);
v___x_2311_ = lean_st_ref_take(v_a_2291_);
v_env_2312_ = lean_ctor_get(v___x_2311_, 0);
lean_inc_ref(v_env_2312_);
v_nextMacroScope_2313_ = lean_ctor_get(v___x_2311_, 1);
lean_inc(v_nextMacroScope_2313_);
v_ngen_2314_ = lean_ctor_get(v___x_2311_, 2);
lean_inc_ref(v_ngen_2314_);
v_auxDeclNGen_2315_ = lean_ctor_get(v___x_2311_, 3);
lean_inc_ref(v_auxDeclNGen_2315_);
v_traceState_2316_ = lean_ctor_get(v___x_2311_, 4);
lean_inc_ref(v_traceState_2316_);
v_recordedDeps_2317_ = lean_ctor_get(v___x_2311_, 6);
lean_inc_ref(v_recordedDeps_2317_);
v_messages_2318_ = lean_ctor_get(v___x_2311_, 7);
lean_inc_ref(v_messages_2318_);
v_infoState_2319_ = lean_ctor_get(v___x_2311_, 8);
lean_inc_ref(v_infoState_2319_);
v_snapshotTasks_2320_ = lean_ctor_get(v___x_2311_, 9);
lean_inc_ref(v_snapshotTasks_2320_);
lean_dec(v___x_2311_);
v___x_2321_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_2322_ = lean_ctor_get(v___x_2321_, 2);
v_logWrites_2323_ = lean_ctor_get_uint8(v___x_2321_, sizeof(void*)*6);
v___x_2324_ = lean_box(0);
v___x_2325_ = 1;
if (v_logWrites_2323_ == 0)
{
lean_object* v___x_2326_; 
v___x_2326_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_2321_, v_env_2312_, v___f_2310_, v_asyncMode_2322_, v___x_2324_, v___x_2325_);
v___y_2294_ = v_a_2309_;
v_nextMacroScope_2295_ = v_nextMacroScope_2313_;
v_ngen_2296_ = v_ngen_2314_;
v_auxDeclNGen_2297_ = v_auxDeclNGen_2315_;
v_traceState_2298_ = v_traceState_2316_;
v_recordedDeps_2299_ = v_recordedDeps_2317_;
v_messages_2300_ = v_messages_2318_;
v_infoState_2301_ = v_infoState_2319_;
v_snapshotTasks_2302_ = v_snapshotTasks_2320_;
v___y_2303_ = v___x_2326_;
goto v___jp_2293_;
}
else
{
lean_object* v___x_2327_; lean_object* v___x_2328_; 
v___x_2327_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_2321_, v_env_2312_);
lean_dec_ref(v_env_2312_);
v___x_2328_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_2321_, v___x_2327_, v___f_2310_, v_asyncMode_2322_, v___x_2324_, v___x_2325_);
v___y_2294_ = v_a_2309_;
v_nextMacroScope_2295_ = v_nextMacroScope_2313_;
v_ngen_2296_ = v_ngen_2314_;
v_auxDeclNGen_2297_ = v_auxDeclNGen_2315_;
v_traceState_2298_ = v_traceState_2316_;
v_recordedDeps_2299_ = v_recordedDeps_2317_;
v_messages_2300_ = v_messages_2318_;
v_infoState_2301_ = v_infoState_2319_;
v_snapshotTasks_2302_ = v_snapshotTasks_2320_;
v___y_2303_ = v___x_2328_;
goto v___jp_2293_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f___boxed(lean_object* v_indName_2354_, lean_object* v_a_2355_, lean_object* v_a_2356_, lean_object* v_a_2357_){
_start:
{
lean_object* v_res_2358_; 
v_res_2358_ = l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(v_indName_2354_, v_a_2355_, v_a_2356_);
lean_dec(v_a_2356_);
lean_dec_ref(v_a_2355_);
return v_res_2358_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0(lean_object* v_snd_2359_, lean_object* v_fst_2360_, lean_object* v_kid_2361_, lean_object* v___y_2362_, lean_object* v___y_2363_, lean_object* v___y_2364_, lean_object* v___y_2365_){
_start:
{
uint8_t v___x_2367_; uint8_t v___x_2368_; uint8_t v___x_2369_; lean_object* v___x_2370_; lean_object* v___x_2371_; lean_object* v___x_2372_; lean_object* v___x_2373_; lean_object* v___x_2374_; 
v___x_2367_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_mark(v_kid_2361_);
v___x_2368_ = lean_unbox(v_snd_2359_);
v___x_2369_ = l_Lean_Compiler_LCNF_Uniqueness_Mark_max(v___x_2368_, v___x_2367_);
v___x_2370_ = lean_array_push(v_fst_2360_, v_kid_2361_);
v___x_2371_ = lean_box(v___x_2369_);
v___x_2372_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2372_, 0, v___x_2370_);
lean_ctor_set(v___x_2372_, 1, v___x_2371_);
v___x_2373_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_2373_, 0, v___x_2372_);
v___x_2374_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2374_, 0, v___x_2373_);
return v___x_2374_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0___boxed(lean_object* v_snd_2375_, lean_object* v_fst_2376_, lean_object* v_kid_2377_, lean_object* v___y_2378_, lean_object* v___y_2379_, lean_object* v___y_2380_, lean_object* v___y_2381_, lean_object* v___y_2382_){
_start:
{
lean_object* v_res_2383_; 
v_res_2383_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0(v_snd_2375_, v_fst_2376_, v_kid_2377_, v___y_2378_, v___y_2379_, v___y_2380_, v___y_2381_);
lean_dec(v___y_2381_);
lean_dec_ref(v___y_2380_);
lean_dec(v___y_2379_);
lean_dec_ref(v___y_2378_);
lean_dec(v_snd_2375_);
return v_res_2383_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0(lean_object* v_fvarId_2387_, lean_object* v_as_2388_, size_t v_sz_2389_, size_t v_i_2390_, lean_object* v_b_2391_){
_start:
{
uint8_t v___x_2392_; 
v___x_2392_ = lean_usize_dec_lt(v_i_2390_, v_sz_2389_);
if (v___x_2392_ == 0)
{
lean_inc_ref(v_b_2391_);
return v_b_2391_;
}
else
{
lean_object* v_a_2393_; lean_object* v_fst_2394_; lean_object* v___x_2395_; uint8_t v___x_2396_; 
v_a_2393_ = lean_array_uget_borrowed(v_as_2388_, v_i_2390_);
v_fst_2394_ = lean_ctor_get(v_a_2393_, 0);
v___x_2395_ = lean_box(0);
v___x_2396_ = l_Lean_instBEqFVarId_beq(v_fst_2394_, v_fvarId_2387_);
if (v___x_2396_ == 0)
{
lean_object* v___x_2397_; size_t v___x_2398_; size_t v___x_2399_; 
v___x_2397_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___closed__0));
v___x_2398_ = ((size_t)1ULL);
v___x_2399_ = lean_usize_add(v_i_2390_, v___x_2398_);
v_i_2390_ = v___x_2399_;
v_b_2391_ = v___x_2397_;
goto _start;
}
else
{
lean_object* v___x_2401_; lean_object* v___x_2402_; lean_object* v___x_2403_; 
lean_inc(v_a_2393_);
v___x_2401_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_2401_, 0, v_a_2393_);
v___x_2402_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_2402_, 0, v___x_2401_);
v___x_2403_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2403_, 0, v___x_2402_);
lean_ctor_set(v___x_2403_, 1, v___x_2395_);
return v___x_2403_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___boxed(lean_object* v_fvarId_2404_, lean_object* v_as_2405_, lean_object* v_sz_2406_, lean_object* v_i_2407_, lean_object* v_b_2408_){
_start:
{
size_t v_sz_boxed_2409_; size_t v_i_boxed_2410_; lean_object* v_res_2411_; 
v_sz_boxed_2409_ = lean_unbox_usize(v_sz_2406_);
lean_dec(v_sz_2406_);
v_i_boxed_2410_ = lean_unbox_usize(v_i_2407_);
lean_dec(v_i_2407_);
v_res_2411_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0(v_fvarId_2404_, v_as_2405_, v_sz_boxed_2409_, v_i_boxed_2410_, v_b_2408_);
lean_dec_ref(v_b_2408_);
lean_dec_ref(v_as_2405_);
lean_dec(v_fvarId_2404_);
return v_res_2411_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1(lean_object* v_f_2412_, lean_object* v_as_2413_, size_t v_i_2414_, size_t v_stop_2415_){
_start:
{
uint8_t v___x_2416_; 
v___x_2416_ = lean_usize_dec_eq(v_i_2414_, v_stop_2415_);
if (v___x_2416_ == 0)
{
lean_object* v___x_2417_; lean_object* v___x_2418_; uint8_t v___x_2419_; 
v___x_2417_ = lean_array_uget_borrowed(v_as_2413_, v_i_2414_);
v___x_2418_ = l_Lean_Expr_fvarId_x21(v___x_2417_);
v___x_2419_ = l_Lean_instBEqFVarId_beq(v___x_2418_, v_f_2412_);
lean_dec(v___x_2418_);
if (v___x_2419_ == 0)
{
size_t v___x_2420_; size_t v___x_2421_; 
v___x_2420_ = ((size_t)1ULL);
v___x_2421_ = lean_usize_add(v_i_2414_, v___x_2420_);
v_i_2414_ = v___x_2421_;
goto _start;
}
else
{
return v___x_2419_;
}
}
else
{
uint8_t v___x_2423_; 
v___x_2423_ = 0;
return v___x_2423_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1___boxed(lean_object* v_f_2424_, lean_object* v_as_2425_, lean_object* v_i_2426_, lean_object* v_stop_2427_){
_start:
{
size_t v_i_boxed_2428_; size_t v_stop_boxed_2429_; uint8_t v_res_2430_; lean_object* v_r_2431_; 
v_i_boxed_2428_ = lean_unbox_usize(v_i_2426_);
lean_dec(v_i_2426_);
v_stop_boxed_2429_ = lean_unbox_usize(v_stop_2427_);
lean_dec(v_stop_2427_);
v_res_2430_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1(v_f_2424_, v_as_2425_, v_i_boxed_2428_, v_stop_boxed_2429_);
lean_dec_ref(v_as_2425_);
lean_dec(v_f_2424_);
v_r_2431_ = lean_box(v_res_2430_);
return v_r_2431_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(lean_object* v_xs_2432_, lean_object* v_e_2433_){
_start:
{
uint8_t v___x_2434_; lean_object* v_d_2436_; lean_object* v_b_2437_; 
v___x_2434_ = l_Lean_Expr_hasFVar(v_e_2433_);
if (v___x_2434_ == 0)
{
return v___x_2434_;
}
else
{
switch(lean_obj_tag(v_e_2433_))
{
case 7:
{
lean_object* v_binderType_2440_; lean_object* v_body_2441_; 
v_binderType_2440_ = lean_ctor_get(v_e_2433_, 1);
v_body_2441_ = lean_ctor_get(v_e_2433_, 2);
v_d_2436_ = v_binderType_2440_;
v_b_2437_ = v_body_2441_;
goto v___jp_2435_;
}
case 6:
{
lean_object* v_binderType_2442_; lean_object* v_body_2443_; 
v_binderType_2442_ = lean_ctor_get(v_e_2433_, 1);
v_body_2443_ = lean_ctor_get(v_e_2433_, 2);
v_d_2436_ = v_binderType_2442_;
v_b_2437_ = v_body_2443_;
goto v___jp_2435_;
}
case 10:
{
lean_object* v_expr_2444_; 
v_expr_2444_ = lean_ctor_get(v_e_2433_, 1);
v_e_2433_ = v_expr_2444_;
goto _start;
}
case 8:
{
lean_object* v_type_2446_; lean_object* v_value_2447_; lean_object* v_body_2448_; uint8_t v___x_2449_; 
v_type_2446_ = lean_ctor_get(v_e_2433_, 1);
v_value_2447_ = lean_ctor_get(v_e_2433_, 2);
v_body_2448_ = lean_ctor_get(v_e_2433_, 3);
v___x_2449_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2432_, v_type_2446_);
if (v___x_2449_ == 0)
{
uint8_t v___x_2450_; 
v___x_2450_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2432_, v_value_2447_);
if (v___x_2450_ == 0)
{
v_e_2433_ = v_body_2448_;
goto _start;
}
else
{
return v___x_2434_;
}
}
else
{
return v___x_2434_;
}
}
case 5:
{
lean_object* v_fn_2452_; lean_object* v_arg_2453_; uint8_t v___x_2454_; 
v_fn_2452_ = lean_ctor_get(v_e_2433_, 0);
v_arg_2453_ = lean_ctor_get(v_e_2433_, 1);
v___x_2454_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2432_, v_fn_2452_);
if (v___x_2454_ == 0)
{
v_e_2433_ = v_arg_2453_;
goto _start;
}
else
{
return v___x_2434_;
}
}
case 11:
{
lean_object* v_struct_2456_; 
v_struct_2456_ = lean_ctor_get(v_e_2433_, 2);
v_e_2433_ = v_struct_2456_;
goto _start;
}
case 1:
{
lean_object* v_fvarId_2458_; lean_object* v___x_2459_; lean_object* v___x_2460_; uint8_t v___x_2461_; 
v_fvarId_2458_ = lean_ctor_get(v_e_2433_, 0);
v___x_2459_ = lean_unsigned_to_nat(0u);
v___x_2460_ = lean_array_get_size(v_xs_2432_);
v___x_2461_ = lean_nat_dec_lt(v___x_2459_, v___x_2460_);
if (v___x_2461_ == 0)
{
return v___x_2461_;
}
else
{
if (v___x_2461_ == 0)
{
return v___x_2461_;
}
else
{
size_t v___x_2462_; size_t v___x_2463_; uint8_t v___x_2464_; 
v___x_2462_ = ((size_t)0ULL);
v___x_2463_ = lean_usize_of_nat(v___x_2460_);
v___x_2464_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__1(v_fvarId_2458_, v_xs_2432_, v___x_2462_, v___x_2463_);
return v___x_2464_;
}
}
}
default: 
{
uint8_t v___x_2465_; 
v___x_2465_ = 0;
return v___x_2465_;
}
}
}
v___jp_2435_:
{
uint8_t v___x_2438_; 
v___x_2438_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2432_, v_d_2436_);
if (v___x_2438_ == 0)
{
v_e_2433_ = v_b_2437_;
goto _start;
}
else
{
return v___x_2434_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2___boxed(lean_object* v_xs_2466_, lean_object* v_e_2467_){
_start:
{
uint8_t v_res_2468_; lean_object* v_r_2469_; 
v_res_2468_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2466_, v_e_2467_);
lean_dec_ref(v_e_2467_);
lean_dec_ref(v_xs_2466_);
v_r_2469_ = lean_box(v_res_2468_);
return v_r_2469_;
}
}
LEAN_EXPORT uint8_t l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3(lean_object* v_a_2470_, lean_object* v_x_2471_){
_start:
{
if (lean_obj_tag(v_x_2471_) == 0)
{
uint8_t v___x_2472_; 
v___x_2472_ = 0;
return v___x_2472_;
}
else
{
lean_object* v_head_2473_; lean_object* v_tail_2474_; uint8_t v___x_2475_; 
v_head_2473_ = lean_ctor_get(v_x_2471_, 0);
v_tail_2474_ = lean_ctor_get(v_x_2471_, 1);
v___x_2475_ = lean_name_eq(v_a_2470_, v_head_2473_);
if (v___x_2475_ == 0)
{
v_x_2471_ = v_tail_2474_;
goto _start;
}
else
{
return v___x_2475_;
}
}
}
}
LEAN_EXPORT lean_object* l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3___boxed(lean_object* v_a_2477_, lean_object* v_x_2478_){
_start:
{
uint8_t v_res_2479_; lean_object* v_r_2480_; 
v_res_2479_ = l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3(v_a_2477_, v_x_2478_);
lean_dec(v_x_2478_);
lean_dec(v_a_2477_);
v_r_2480_ = lean_box(v_res_2479_);
return v_r_2480_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1(void){
_start:
{
lean_object* v___x_2483_; lean_object* v_dummy_2484_; 
v___x_2483_ = lean_box(0);
v_dummy_2484_ = l_Lean_Expr_sort___override(v___x_2483_);
return v_dummy_2484_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0(lean_object* v_fieldIdx_2485_, uint8_t v_snd_2486_, lean_object* v_tvars_2487_, lean_object* v_stack_2488_, lean_object* v_xs_2489_, lean_object* v_x_2490_, lean_object* v___y_2491_, lean_object* v___y_2492_, lean_object* v___y_2493_, lean_object* v___y_2494_){
_start:
{
lean_object* v___x_2496_; uint8_t v___x_2497_; 
v___x_2496_ = lean_array_get_size(v_xs_2489_);
v___x_2497_ = lean_nat_dec_lt(v_fieldIdx_2485_, v___x_2496_);
if (v___x_2497_ == 0)
{
lean_object* v___x_2498_; lean_object* v___x_2499_; 
lean_dec(v_stack_2488_);
lean_dec_ref(v_tvars_2487_);
v___x_2498_ = lean_box(0);
v___x_2499_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2499_, 0, v___x_2498_);
return v___x_2499_;
}
else
{
lean_object* v___x_2500_; lean_object* v___x_2501_; lean_object* v___x_2502_; 
v___x_2500_ = lean_array_fget_borrowed(v_xs_2489_, v_fieldIdx_2485_);
v___x_2501_ = l_Lean_Expr_fvarId_x21(v___x_2500_);
v___x_2502_ = l_Lean_FVarId_getDecl___redArg(v___x_2501_, v___y_2491_, v___y_2493_, v___y_2494_);
if (lean_obj_tag(v___x_2502_) == 0)
{
lean_object* v_a_2503_; lean_object* v___x_2505_; uint8_t v_isShared_2506_; uint8_t v_isSharedCheck_2519_; 
v_a_2503_ = lean_ctor_get(v___x_2502_, 0);
v_isSharedCheck_2519_ = !lean_is_exclusive(v___x_2502_);
if (v_isSharedCheck_2519_ == 0)
{
v___x_2505_ = v___x_2502_;
v_isShared_2506_ = v_isSharedCheck_2519_;
goto v_resetjp_2504_;
}
else
{
lean_inc(v_a_2503_);
lean_dec(v___x_2502_);
v___x_2505_ = lean_box(0);
v_isShared_2506_ = v_isSharedCheck_2519_;
goto v_resetjp_2504_;
}
v_resetjp_2504_:
{
lean_object* v___x_2507_; uint8_t v___x_2508_; 
v___x_2507_ = l_Lean_LocalDecl_type(v_a_2503_);
lean_dec(v_a_2503_);
v___x_2508_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2489_, v___x_2507_);
if (v___x_2508_ == 0)
{
uint8_t v___x_2509_; uint8_t v___x_2510_; 
lean_del_object(v___x_2505_);
v___x_2509_ = 0;
v___x_2510_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v_snd_2486_, v___x_2509_);
if (v___x_2510_ == 0)
{
lean_object* v___x_2511_; 
v___x_2511_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_tvars_2487_, v___x_2507_, v_snd_2486_, v_stack_2488_, v___y_2491_, v___y_2492_, v___y_2493_, v___y_2494_);
return v___x_2511_;
}
else
{
lean_object* v___x_2512_; lean_object* v_fst_2513_; lean_object* v___x_2514_; 
v___x_2512_ = l_Lean_Compiler_LCNF_Uniqueness_peelMarks(v___x_2507_, v___x_2509_);
v_fst_2513_ = lean_ctor_get(v___x_2512_, 0);
lean_inc(v_fst_2513_);
lean_dec_ref(v___x_2512_);
v___x_2514_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_tvars_2487_, v_fst_2513_, v_snd_2486_, v_stack_2488_, v___y_2491_, v___y_2492_, v___y_2493_, v___y_2494_);
return v___x_2514_;
}
}
else
{
lean_object* v___x_2515_; lean_object* v___x_2517_; 
lean_dec_ref(v___x_2507_);
lean_dec(v_stack_2488_);
lean_dec_ref(v_tvars_2487_);
v___x_2515_ = lean_box(0);
if (v_isShared_2506_ == 0)
{
lean_ctor_set(v___x_2505_, 0, v___x_2515_);
v___x_2517_ = v___x_2505_;
goto v_reusejp_2516_;
}
else
{
lean_object* v_reuseFailAlloc_2518_; 
v_reuseFailAlloc_2518_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2518_, 0, v___x_2515_);
v___x_2517_ = v_reuseFailAlloc_2518_;
goto v_reusejp_2516_;
}
v_reusejp_2516_:
{
return v___x_2517_;
}
}
}
}
else
{
lean_object* v_a_2520_; lean_object* v___x_2522_; uint8_t v_isShared_2523_; uint8_t v_isSharedCheck_2527_; 
lean_dec(v_stack_2488_);
lean_dec_ref(v_tvars_2487_);
v_a_2520_ = lean_ctor_get(v___x_2502_, 0);
v_isSharedCheck_2527_ = !lean_is_exclusive(v___x_2502_);
if (v_isSharedCheck_2527_ == 0)
{
v___x_2522_ = v___x_2502_;
v_isShared_2523_ = v_isSharedCheck_2527_;
goto v_resetjp_2521_;
}
else
{
lean_inc(v_a_2520_);
lean_dec(v___x_2502_);
v___x_2522_ = lean_box(0);
v_isShared_2523_ = v_isSharedCheck_2527_;
goto v_resetjp_2521_;
}
v_resetjp_2521_:
{
lean_object* v___x_2525_; 
if (v_isShared_2523_ == 0)
{
v___x_2525_ = v___x_2522_;
goto v_reusejp_2524_;
}
else
{
lean_object* v_reuseFailAlloc_2526_; 
v_reuseFailAlloc_2526_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2526_, 0, v_a_2520_);
v___x_2525_ = v_reuseFailAlloc_2526_;
goto v_reusejp_2524_;
}
v_reusejp_2524_:
{
return v___x_2525_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0___boxed(lean_object* v_fieldIdx_2528_, lean_object* v_snd_2529_, lean_object* v_tvars_2530_, lean_object* v_stack_2531_, lean_object* v_xs_2532_, lean_object* v_x_2533_, lean_object* v___y_2534_, lean_object* v___y_2535_, lean_object* v___y_2536_, lean_object* v___y_2537_, lean_object* v___y_2538_){
_start:
{
uint8_t v_snd_12644__boxed_2539_; lean_object* v_res_2540_; 
v_snd_12644__boxed_2539_ = lean_unbox(v_snd_2529_);
v_res_2540_ = l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0(v_fieldIdx_2528_, v_snd_12644__boxed_2539_, v_tvars_2530_, v_stack_2531_, v_xs_2532_, v_x_2533_, v___y_2534_, v___y_2535_, v___y_2536_, v___y_2537_);
lean_dec(v___y_2537_);
lean_dec_ref(v___y_2536_);
lean_dec(v___y_2535_);
lean_dec_ref(v___y_2534_);
lean_dec_ref(v_x_2533_);
lean_dec_ref(v_xs_2532_);
lean_dec(v_fieldIdx_2528_);
return v_res_2540_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg(lean_object* v_upperBound_2541_, lean_object* v___x_2542_, lean_object* v_tvars_2543_, lean_object* v_stack_2544_, lean_object* v_a_2545_, lean_object* v_b_2546_, lean_object* v___y_2547_, lean_object* v___y_2548_, lean_object* v___y_2549_, lean_object* v___y_2550_){
_start:
{
lean_object* v___y_2553_; uint8_t v___x_2575_; 
v___x_2575_ = lean_nat_dec_lt(v_a_2545_, v_upperBound_2541_);
if (v___x_2575_ == 0)
{
lean_object* v___x_2576_; 
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v___x_2576_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2576_, 0, v_b_2546_);
return v___x_2576_;
}
else
{
lean_object* v_fst_2577_; lean_object* v_snd_2578_; lean_object* v___x_2579_; lean_object* v___x_2580_; lean_object* v___x_2581_; 
v_fst_2577_ = lean_ctor_get(v_b_2546_, 0);
lean_inc(v_fst_2577_);
v_snd_2578_ = lean_ctor_get(v_b_2546_, 1);
lean_inc(v_snd_2578_);
lean_dec_ref(v_b_2546_);
v___x_2579_ = l_Lean_instInhabitedExpr;
v___x_2580_ = lean_array_get_borrowed(v___x_2579_, v___x_2542_, v_a_2545_);
lean_inc(v___x_2580_);
v___x_2581_ = l_Lean_Meta_isTypeFormer(v___x_2580_, v___y_2547_, v___y_2548_, v___y_2549_, v___y_2550_);
if (lean_obj_tag(v___x_2581_) == 0)
{
lean_object* v_a_2582_; lean_object* v___x_2583_; 
v_a_2582_ = lean_ctor_get(v___x_2581_, 0);
lean_inc(v_a_2582_);
lean_dec_ref_known(v___x_2581_, 1);
lean_inc(v___x_2580_);
v___x_2583_ = l_Lean_Meta_isProp(v___x_2580_, v___y_2547_, v___y_2548_, v___y_2549_, v___y_2550_);
if (lean_obj_tag(v___x_2583_) == 0)
{
lean_object* v_a_2584_; uint8_t v___x_2588_; 
v_a_2584_ = lean_ctor_get(v___x_2583_, 0);
lean_inc(v_a_2584_);
lean_dec_ref_known(v___x_2583_, 1);
v___x_2588_ = lean_unbox(v_a_2582_);
lean_dec(v_a_2582_);
if (v___x_2588_ == 0)
{
lean_dec(v_a_2584_);
goto v___jp_2585_;
}
else
{
uint8_t v___x_2589_; 
v___x_2589_ = lean_unbox(v_a_2584_);
lean_dec(v_a_2584_);
if (v___x_2589_ == 0)
{
uint8_t v___x_2590_; lean_object* v___x_2591_; 
v___x_2590_ = 0;
lean_inc(v_stack_2544_);
lean_inc(v___x_2580_);
lean_inc_ref(v_tvars_2543_);
v___x_2591_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_tvars_2543_, v___x_2580_, v___x_2590_, v_stack_2544_, v___y_2547_, v___y_2548_, v___y_2549_, v___y_2550_);
if (lean_obj_tag(v___x_2591_) == 0)
{
lean_object* v_a_2592_; lean_object* v___x_2593_; 
v_a_2592_ = lean_ctor_get(v___x_2591_, 0);
lean_inc(v_a_2592_);
lean_dec_ref_known(v___x_2591_, 1);
v___x_2593_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0(v_snd_2578_, v_fst_2577_, v_a_2592_, v___y_2547_, v___y_2548_, v___y_2549_, v___y_2550_);
lean_dec(v_snd_2578_);
v___y_2553_ = v___x_2593_;
goto v___jp_2552_;
}
else
{
lean_object* v_a_2594_; lean_object* v___x_2596_; uint8_t v_isShared_2597_; uint8_t v_isSharedCheck_2601_; 
lean_dec(v_snd_2578_);
lean_dec(v_fst_2577_);
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v_a_2594_ = lean_ctor_get(v___x_2591_, 0);
v_isSharedCheck_2601_ = !lean_is_exclusive(v___x_2591_);
if (v_isSharedCheck_2601_ == 0)
{
v___x_2596_ = v___x_2591_;
v_isShared_2597_ = v_isSharedCheck_2601_;
goto v_resetjp_2595_;
}
else
{
lean_inc(v_a_2594_);
lean_dec(v___x_2591_);
v___x_2596_ = lean_box(0);
v_isShared_2597_ = v_isSharedCheck_2601_;
goto v_resetjp_2595_;
}
v_resetjp_2595_:
{
lean_object* v___x_2599_; 
if (v_isShared_2597_ == 0)
{
v___x_2599_ = v___x_2596_;
goto v_reusejp_2598_;
}
else
{
lean_object* v_reuseFailAlloc_2600_; 
v_reuseFailAlloc_2600_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2600_, 0, v_a_2594_);
v___x_2599_ = v_reuseFailAlloc_2600_;
goto v_reusejp_2598_;
}
v_reusejp_2598_:
{
return v___x_2599_;
}
}
}
}
else
{
goto v___jp_2585_;
}
}
v___jp_2585_:
{
lean_object* v___x_2586_; lean_object* v___x_2587_; 
v___x_2586_ = lean_box(0);
v___x_2587_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___lam__0(v_snd_2578_, v_fst_2577_, v___x_2586_, v___y_2547_, v___y_2548_, v___y_2549_, v___y_2550_);
lean_dec(v_snd_2578_);
v___y_2553_ = v___x_2587_;
goto v___jp_2552_;
}
}
else
{
lean_object* v_a_2602_; lean_object* v___x_2604_; uint8_t v_isShared_2605_; uint8_t v_isSharedCheck_2609_; 
lean_dec(v_a_2582_);
lean_dec(v_snd_2578_);
lean_dec(v_fst_2577_);
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v_a_2602_ = lean_ctor_get(v___x_2583_, 0);
v_isSharedCheck_2609_ = !lean_is_exclusive(v___x_2583_);
if (v_isSharedCheck_2609_ == 0)
{
v___x_2604_ = v___x_2583_;
v_isShared_2605_ = v_isSharedCheck_2609_;
goto v_resetjp_2603_;
}
else
{
lean_inc(v_a_2602_);
lean_dec(v___x_2583_);
v___x_2604_ = lean_box(0);
v_isShared_2605_ = v_isSharedCheck_2609_;
goto v_resetjp_2603_;
}
v_resetjp_2603_:
{
lean_object* v___x_2607_; 
if (v_isShared_2605_ == 0)
{
v___x_2607_ = v___x_2604_;
goto v_reusejp_2606_;
}
else
{
lean_object* v_reuseFailAlloc_2608_; 
v_reuseFailAlloc_2608_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2608_, 0, v_a_2602_);
v___x_2607_ = v_reuseFailAlloc_2608_;
goto v_reusejp_2606_;
}
v_reusejp_2606_:
{
return v___x_2607_;
}
}
}
}
else
{
lean_object* v_a_2610_; lean_object* v___x_2612_; uint8_t v_isShared_2613_; uint8_t v_isSharedCheck_2617_; 
lean_dec(v_snd_2578_);
lean_dec(v_fst_2577_);
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v_a_2610_ = lean_ctor_get(v___x_2581_, 0);
v_isSharedCheck_2617_ = !lean_is_exclusive(v___x_2581_);
if (v_isSharedCheck_2617_ == 0)
{
v___x_2612_ = v___x_2581_;
v_isShared_2613_ = v_isSharedCheck_2617_;
goto v_resetjp_2611_;
}
else
{
lean_inc(v_a_2610_);
lean_dec(v___x_2581_);
v___x_2612_ = lean_box(0);
v_isShared_2613_ = v_isSharedCheck_2617_;
goto v_resetjp_2611_;
}
v_resetjp_2611_:
{
lean_object* v___x_2615_; 
if (v_isShared_2613_ == 0)
{
v___x_2615_ = v___x_2612_;
goto v_reusejp_2614_;
}
else
{
lean_object* v_reuseFailAlloc_2616_; 
v_reuseFailAlloc_2616_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2616_, 0, v_a_2610_);
v___x_2615_ = v_reuseFailAlloc_2616_;
goto v_reusejp_2614_;
}
v_reusejp_2614_:
{
return v___x_2615_;
}
}
}
}
v___jp_2552_:
{
if (lean_obj_tag(v___y_2553_) == 0)
{
lean_object* v_a_2554_; lean_object* v___x_2556_; uint8_t v_isShared_2557_; uint8_t v_isSharedCheck_2566_; 
v_a_2554_ = lean_ctor_get(v___y_2553_, 0);
v_isSharedCheck_2566_ = !lean_is_exclusive(v___y_2553_);
if (v_isSharedCheck_2566_ == 0)
{
v___x_2556_ = v___y_2553_;
v_isShared_2557_ = v_isSharedCheck_2566_;
goto v_resetjp_2555_;
}
else
{
lean_inc(v_a_2554_);
lean_dec(v___y_2553_);
v___x_2556_ = lean_box(0);
v_isShared_2557_ = v_isSharedCheck_2566_;
goto v_resetjp_2555_;
}
v_resetjp_2555_:
{
if (lean_obj_tag(v_a_2554_) == 0)
{
lean_object* v_a_2558_; lean_object* v___x_2560_; 
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v_a_2558_ = lean_ctor_get(v_a_2554_, 0);
lean_inc(v_a_2558_);
lean_dec_ref_known(v_a_2554_, 1);
if (v_isShared_2557_ == 0)
{
lean_ctor_set(v___x_2556_, 0, v_a_2558_);
v___x_2560_ = v___x_2556_;
goto v_reusejp_2559_;
}
else
{
lean_object* v_reuseFailAlloc_2561_; 
v_reuseFailAlloc_2561_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2561_, 0, v_a_2558_);
v___x_2560_ = v_reuseFailAlloc_2561_;
goto v_reusejp_2559_;
}
v_reusejp_2559_:
{
return v___x_2560_;
}
}
else
{
lean_object* v_a_2562_; lean_object* v___x_2563_; lean_object* v___x_2564_; 
lean_del_object(v___x_2556_);
v_a_2562_ = lean_ctor_get(v_a_2554_, 0);
lean_inc(v_a_2562_);
lean_dec_ref_known(v_a_2554_, 1);
v___x_2563_ = lean_unsigned_to_nat(1u);
v___x_2564_ = lean_nat_add(v_a_2545_, v___x_2563_);
lean_dec(v_a_2545_);
v_a_2545_ = v___x_2564_;
v_b_2546_ = v_a_2562_;
goto _start;
}
}
}
else
{
lean_object* v_a_2567_; lean_object* v___x_2569_; uint8_t v_isShared_2570_; uint8_t v_isSharedCheck_2574_; 
lean_dec(v_a_2545_);
lean_dec(v_stack_2544_);
lean_dec_ref(v_tvars_2543_);
v_a_2567_ = lean_ctor_get(v___y_2553_, 0);
v_isSharedCheck_2574_ = !lean_is_exclusive(v___y_2553_);
if (v_isSharedCheck_2574_ == 0)
{
v___x_2569_ = v___y_2553_;
v_isShared_2570_ = v_isSharedCheck_2574_;
goto v_resetjp_2568_;
}
else
{
lean_inc(v_a_2567_);
lean_dec(v___y_2553_);
v___x_2569_ = lean_box(0);
v_isShared_2570_ = v_isSharedCheck_2574_;
goto v_resetjp_2568_;
}
v_resetjp_2568_:
{
lean_object* v___x_2572_; 
if (v_isShared_2570_ == 0)
{
v___x_2572_ = v___x_2569_;
goto v_reusejp_2571_;
}
else
{
lean_object* v_reuseFailAlloc_2573_; 
v_reuseFailAlloc_2573_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2573_, 0, v_a_2567_);
v___x_2572_ = v_reuseFailAlloc_2573_;
goto v_reusejp_2571_;
}
v_reusejp_2571_:
{
return v___x_2572_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0___boxed(lean_object* v_snd_2620_, lean_object* v_declName_2621_, lean_object* v_stack_2622_, lean_object* v_tvars_2623_, lean_object* v___x_2624_, lean_object* v_xs_2625_, lean_object* v_x_2626_, lean_object* v___y_2627_, lean_object* v___y_2628_, lean_object* v___y_2629_, lean_object* v___y_2630_, lean_object* v___y_2631_){
_start:
{
uint8_t v___x_12621__boxed_2632_; lean_object* v_res_2633_; 
v___x_12621__boxed_2632_ = lean_unbox(v___x_2624_);
v_res_2633_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0(v_snd_2620_, v_declName_2621_, v_stack_2622_, v_tvars_2623_, v___x_12621__boxed_2632_, v_xs_2625_, v_x_2626_, v___y_2627_, v___y_2628_, v___y_2629_, v___y_2630_);
lean_dec(v___y_2630_);
lean_dec_ref(v___y_2629_);
lean_dec(v___y_2628_);
lean_dec_ref(v___y_2627_);
lean_dec_ref(v_x_2626_);
lean_dec_ref(v_xs_2625_);
lean_dec(v_snd_2620_);
return v_res_2633_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4(uint8_t v___x_2634_, lean_object* v_declName_2635_, lean_object* v_stack_2636_, lean_object* v_tvars_2637_, lean_object* v___x_2638_, lean_object* v___x_2639_, lean_object* v_as_2640_, size_t v_sz_2641_, size_t v_i_2642_, lean_object* v_b_2643_, lean_object* v___y_2644_, lean_object* v___y_2645_, lean_object* v___y_2646_, lean_object* v___y_2647_){
_start:
{
lean_object* v_a_2650_; uint8_t v___x_2654_; 
v___x_2654_ = lean_usize_dec_lt(v_i_2642_, v_sz_2641_);
if (v___x_2654_ == 0)
{
lean_object* v___x_2655_; 
lean_dec(v___x_2639_);
lean_dec_ref(v_tvars_2637_);
lean_dec(v_stack_2636_);
lean_dec(v_declName_2635_);
v___x_2655_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2655_, 0, v_b_2643_);
return v___x_2655_;
}
else
{
lean_object* v_a_2656_; lean_object* v_fst_2657_; lean_object* v_snd_2658_; lean_object* v___x_2660_; uint8_t v_isShared_2661_; uint8_t v_isSharedCheck_2717_; 
v_a_2656_ = lean_array_uget(v_as_2640_, v_i_2642_);
v_fst_2657_ = lean_ctor_get(v_a_2656_, 0);
v_snd_2658_ = lean_ctor_get(v_a_2656_, 1);
v_isSharedCheck_2717_ = !lean_is_exclusive(v_a_2656_);
if (v_isSharedCheck_2717_ == 0)
{
v___x_2660_ = v_a_2656_;
v_isShared_2661_ = v_isSharedCheck_2717_;
goto v_resetjp_2659_;
}
else
{
lean_inc(v_snd_2658_);
lean_inc(v_fst_2657_);
lean_dec(v_a_2656_);
v___x_2660_ = lean_box(0);
v_isShared_2661_ = v_isSharedCheck_2717_;
goto v_resetjp_2659_;
}
v_resetjp_2659_:
{
lean_object* v_snd_2662_; lean_object* v___x_2664_; uint8_t v_isShared_2665_; uint8_t v_isSharedCheck_2715_; 
v_snd_2662_ = lean_ctor_get(v_b_2643_, 1);
v_isSharedCheck_2715_ = !lean_is_exclusive(v_b_2643_);
if (v_isSharedCheck_2715_ == 0)
{
lean_object* v_unused_2716_; 
v_unused_2716_ = lean_ctor_get(v_b_2643_, 0);
lean_dec(v_unused_2716_);
v___x_2664_ = v_b_2643_;
v_isShared_2665_ = v_isSharedCheck_2715_;
goto v_resetjp_2663_;
}
else
{
lean_inc(v_snd_2662_);
lean_dec(v_b_2643_);
v___x_2664_ = lean_box(0);
v_isShared_2665_ = v_isSharedCheck_2715_;
goto v_resetjp_2663_;
}
v_resetjp_2663_:
{
lean_object* v___x_2672_; uint8_t v___x_2679_; uint8_t v___x_2680_; 
v___x_2672_ = lean_box(0);
v___x_2679_ = 0;
v___x_2680_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v___x_2634_, v___x_2679_);
if (v___x_2680_ == 0)
{
uint8_t v___x_2681_; 
v___x_2681_ = l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3(v_declName_2635_, v_stack_2636_);
if (v___x_2681_ == 0)
{
lean_object* v___x_2682_; lean_object* v___f_2683_; lean_object* v___x_2684_; lean_object* v_env_2685_; lean_object* v___x_2686_; 
lean_del_object(v___x_2660_);
v___x_2682_ = lean_box(v___x_2634_);
lean_inc_ref(v_tvars_2637_);
lean_inc(v_stack_2636_);
lean_inc(v_declName_2635_);
v___f_2683_ = lean_alloc_closure((void*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0___boxed), 12, 5);
lean_closure_set(v___f_2683_, 0, v_snd_2658_);
lean_closure_set(v___f_2683_, 1, v_declName_2635_);
lean_closure_set(v___f_2683_, 2, v_stack_2636_);
lean_closure_set(v___f_2683_, 3, v_tvars_2637_);
lean_closure_set(v___f_2683_, 4, v___x_2682_);
v___x_2684_ = lean_st_ref_get(v___y_2647_);
v_env_2685_ = lean_ctor_get(v___x_2684_, 0);
lean_inc_ref(v_env_2685_);
lean_dec(v___x_2684_);
v___x_2686_ = l_Lean_Environment_find_x3f(v_env_2685_, v_fst_2657_, v___x_2681_);
if (lean_obj_tag(v___x_2686_) == 1)
{
lean_object* v_val_2687_; 
v_val_2687_ = lean_ctor_get(v___x_2686_, 0);
lean_inc(v_val_2687_);
lean_dec_ref_known(v___x_2686_, 1);
if (lean_obj_tag(v_val_2687_) == 6)
{
lean_object* v_val_2688_; lean_object* v_toConstantVal_2689_; lean_object* v_type_2690_; lean_object* v___x_2691_; lean_object* v___x_2692_; lean_object* v___x_2693_; 
lean_del_object(v___x_2664_);
v_val_2688_ = lean_ctor_get(v_val_2687_, 0);
lean_inc_ref(v_val_2688_);
lean_dec_ref_known(v_val_2687_, 1);
v_toConstantVal_2689_ = lean_ctor_get(v_val_2688_, 0);
lean_inc_ref(v_toConstantVal_2689_);
lean_dec_ref(v_val_2688_);
v_type_2690_ = lean_ctor_get(v_toConstantVal_2689_, 2);
lean_inc_ref(v_type_2690_);
lean_dec_ref(v_toConstantVal_2689_);
v___x_2691_ = lean_unsigned_to_nat(0u);
lean_inc(v___x_2639_);
v___x_2692_ = l_Array_extract___redArg(v___x_2638_, v___x_2691_, v___x_2639_);
v___x_2693_ = l_Lean_Compiler_LCNF_instantiateForall(v_type_2690_, v___x_2692_, v___y_2646_, v___y_2647_);
lean_dec_ref(v___x_2692_);
if (lean_obj_tag(v___x_2693_) == 0)
{
lean_object* v_a_2694_; lean_object* v___x_2695_; 
v_a_2694_ = lean_ctor_get(v___x_2693_, 0);
lean_inc(v_a_2694_);
lean_dec_ref_known(v___x_2693_, 1);
v___x_2695_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_a_2694_, v___f_2683_, v___x_2681_, v___y_2644_, v___y_2645_, v___y_2646_, v___y_2647_);
if (lean_obj_tag(v___x_2695_) == 0)
{
lean_object* v_a_2696_; lean_object* v___x_2697_; lean_object* v___x_2698_; 
v_a_2696_ = lean_ctor_get(v___x_2695_, 0);
lean_inc(v_a_2696_);
lean_dec_ref_known(v___x_2695_, 1);
v___x_2697_ = lean_array_push(v_snd_2662_, v_a_2696_);
v___x_2698_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2698_, 0, v___x_2672_);
lean_ctor_set(v___x_2698_, 1, v___x_2697_);
v_a_2650_ = v___x_2698_;
goto v___jp_2649_;
}
else
{
lean_object* v_a_2699_; lean_object* v___x_2701_; uint8_t v_isShared_2702_; uint8_t v_isSharedCheck_2706_; 
lean_dec(v_snd_2662_);
lean_dec(v___x_2639_);
lean_dec_ref(v_tvars_2637_);
lean_dec(v_stack_2636_);
lean_dec(v_declName_2635_);
v_a_2699_ = lean_ctor_get(v___x_2695_, 0);
v_isSharedCheck_2706_ = !lean_is_exclusive(v___x_2695_);
if (v_isSharedCheck_2706_ == 0)
{
v___x_2701_ = v___x_2695_;
v_isShared_2702_ = v_isSharedCheck_2706_;
goto v_resetjp_2700_;
}
else
{
lean_inc(v_a_2699_);
lean_dec(v___x_2695_);
v___x_2701_ = lean_box(0);
v_isShared_2702_ = v_isSharedCheck_2706_;
goto v_resetjp_2700_;
}
v_resetjp_2700_:
{
lean_object* v___x_2704_; 
if (v_isShared_2702_ == 0)
{
v___x_2704_ = v___x_2701_;
goto v_reusejp_2703_;
}
else
{
lean_object* v_reuseFailAlloc_2705_; 
v_reuseFailAlloc_2705_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2705_, 0, v_a_2699_);
v___x_2704_ = v_reuseFailAlloc_2705_;
goto v_reusejp_2703_;
}
v_reusejp_2703_:
{
return v___x_2704_;
}
}
}
}
else
{
lean_object* v_a_2707_; lean_object* v___x_2709_; uint8_t v_isShared_2710_; uint8_t v_isSharedCheck_2714_; 
lean_dec_ref(v___f_2683_);
lean_dec(v_snd_2662_);
lean_dec(v___x_2639_);
lean_dec_ref(v_tvars_2637_);
lean_dec(v_stack_2636_);
lean_dec(v_declName_2635_);
v_a_2707_ = lean_ctor_get(v___x_2693_, 0);
v_isSharedCheck_2714_ = !lean_is_exclusive(v___x_2693_);
if (v_isSharedCheck_2714_ == 0)
{
v___x_2709_ = v___x_2693_;
v_isShared_2710_ = v_isSharedCheck_2714_;
goto v_resetjp_2708_;
}
else
{
lean_inc(v_a_2707_);
lean_dec(v___x_2693_);
v___x_2709_ = lean_box(0);
v_isShared_2710_ = v_isSharedCheck_2714_;
goto v_resetjp_2708_;
}
v_resetjp_2708_:
{
lean_object* v___x_2712_; 
if (v_isShared_2710_ == 0)
{
v___x_2712_ = v___x_2709_;
goto v_reusejp_2711_;
}
else
{
lean_object* v_reuseFailAlloc_2713_; 
v_reuseFailAlloc_2713_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2713_, 0, v_a_2707_);
v___x_2712_ = v_reuseFailAlloc_2713_;
goto v_reusejp_2711_;
}
v_reusejp_2711_:
{
return v___x_2712_;
}
}
}
}
else
{
lean_dec(v_val_2687_);
lean_dec_ref(v___f_2683_);
lean_dec(v___x_2639_);
lean_dec_ref(v_tvars_2637_);
lean_dec(v_stack_2636_);
lean_dec(v_declName_2635_);
goto v___jp_2666_;
}
}
else
{
lean_dec(v___x_2686_);
lean_dec_ref(v___f_2683_);
lean_dec(v___x_2639_);
lean_dec_ref(v_tvars_2637_);
lean_dec(v_stack_2636_);
lean_dec(v_declName_2635_);
goto v___jp_2666_;
}
}
else
{
lean_del_object(v___x_2664_);
lean_dec(v_snd_2658_);
lean_dec(v_fst_2657_);
goto v___jp_2673_;
}
}
else
{
lean_del_object(v___x_2664_);
lean_dec(v_snd_2658_);
lean_dec(v_fst_2657_);
goto v___jp_2673_;
}
v___jp_2666_:
{
lean_object* v___x_2667_; lean_object* v___x_2669_; 
v___x_2667_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___closed__0));
if (v_isShared_2665_ == 0)
{
lean_ctor_set(v___x_2664_, 0, v___x_2667_);
v___x_2669_ = v___x_2664_;
goto v_reusejp_2668_;
}
else
{
lean_object* v_reuseFailAlloc_2671_; 
v_reuseFailAlloc_2671_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2671_, 0, v___x_2667_);
lean_ctor_set(v_reuseFailAlloc_2671_, 1, v_snd_2662_);
v___x_2669_ = v_reuseFailAlloc_2671_;
goto v_reusejp_2668_;
}
v_reusejp_2668_:
{
lean_object* v___x_2670_; 
v___x_2670_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2670_, 0, v___x_2669_);
return v___x_2670_;
}
}
v___jp_2673_:
{
lean_object* v___x_2674_; lean_object* v___x_2675_; lean_object* v___x_2677_; 
v___x_2674_ = lean_box(0);
v___x_2675_ = lean_array_push(v_snd_2662_, v___x_2674_);
if (v_isShared_2661_ == 0)
{
lean_ctor_set(v___x_2660_, 1, v___x_2675_);
lean_ctor_set(v___x_2660_, 0, v___x_2672_);
v___x_2677_ = v___x_2660_;
goto v_reusejp_2676_;
}
else
{
lean_object* v_reuseFailAlloc_2678_; 
v_reuseFailAlloc_2678_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2678_, 0, v___x_2672_);
lean_ctor_set(v_reuseFailAlloc_2678_, 1, v___x_2675_);
v___x_2677_ = v_reuseFailAlloc_2678_;
goto v_reusejp_2676_;
}
v_reusejp_2676_:
{
v_a_2650_ = v___x_2677_;
goto v___jp_2649_;
}
}
}
}
}
v___jp_2649_:
{
size_t v___x_2651_; size_t v___x_2652_; 
v___x_2651_ = ((size_t)1ULL);
v___x_2652_ = lean_usize_add(v_i_2642_, v___x_2651_);
v_i_2642_ = v___x_2652_;
v_b_2643_ = v_a_2650_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType(lean_object* v_tvars_2718_, lean_object* v_type_2719_, uint8_t v_inherit_2720_, lean_object* v_stack_2721_, lean_object* v_a_2722_, lean_object* v_a_2723_, lean_object* v_a_2724_, lean_object* v_a_2725_){
_start:
{
lean_object* v___x_2733_; 
v___x_2733_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_headOf(v_type_2719_, v_inherit_2720_, v_a_2722_, v_a_2723_, v_a_2724_, v_a_2725_);
if (lean_obj_tag(v___x_2733_) == 0)
{
lean_object* v_a_2734_; lean_object* v___x_2736_; uint8_t v_isShared_2737_; uint8_t v_isSharedCheck_2919_; 
v_a_2734_ = lean_ctor_get(v___x_2733_, 0);
v_isSharedCheck_2919_ = !lean_is_exclusive(v___x_2733_);
if (v_isSharedCheck_2919_ == 0)
{
v___x_2736_ = v___x_2733_;
v_isShared_2737_ = v_isSharedCheck_2919_;
goto v_resetjp_2735_;
}
else
{
lean_inc(v_a_2734_);
lean_dec(v___x_2733_);
v___x_2736_ = lean_box(0);
v_isShared_2737_ = v_isSharedCheck_2919_;
goto v_resetjp_2735_;
}
v_resetjp_2735_:
{
lean_object* v_fst_2743_; lean_object* v_snd_2744_; lean_object* v___x_2746_; uint8_t v_isShared_2747_; uint8_t v_isSharedCheck_2918_; 
v_fst_2743_ = lean_ctor_get(v_a_2734_, 0);
v_snd_2744_ = lean_ctor_get(v_a_2734_, 1);
v_isSharedCheck_2918_ = !lean_is_exclusive(v_a_2734_);
if (v_isSharedCheck_2918_ == 0)
{
v___x_2746_ = v_a_2734_;
v_isShared_2747_ = v_isSharedCheck_2918_;
goto v_resetjp_2745_;
}
else
{
lean_inc(v_snd_2744_);
lean_inc(v_fst_2743_);
lean_dec(v_a_2734_);
v___x_2746_ = lean_box(0);
v_isShared_2747_ = v_isSharedCheck_2918_;
goto v_resetjp_2745_;
}
v___jp_2738_:
{
lean_object* v___x_2739_; lean_object* v___x_2741_; 
v___x_2739_ = lean_box(0);
if (v_isShared_2737_ == 0)
{
lean_ctor_set(v___x_2736_, 0, v___x_2739_);
v___x_2741_ = v___x_2736_;
goto v_reusejp_2740_;
}
else
{
lean_object* v_reuseFailAlloc_2742_; 
v_reuseFailAlloc_2742_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2742_, 0, v___x_2739_);
v___x_2741_ = v_reuseFailAlloc_2742_;
goto v_reusejp_2740_;
}
v_reusejp_2740_:
{
return v___x_2741_;
}
}
v_resetjp_2745_:
{
lean_object* v___x_2748_; 
v___x_2748_ = l_Lean_Expr_getAppFn(v_fst_2743_);
switch(lean_obj_tag(v___x_2748_))
{
case 1:
{
lean_object* v_fvarId_2749_; uint8_t v___x_2750_; uint8_t v___x_2751_; uint8_t v___x_2752_; 
lean_del_object(v___x_2746_);
lean_dec(v_stack_2721_);
v_fvarId_2749_ = lean_ctor_get(v___x_2748_, 0);
lean_inc(v_fvarId_2749_);
lean_dec_ref_known(v___x_2748_, 1);
v___x_2750_ = 0;
v___x_2751_ = lean_unbox(v_snd_2744_);
v___x_2752_ = l_Lean_Compiler_LCNF_Uniqueness_instBEqMark_beq(v___x_2751_, v___x_2750_);
if (v___x_2752_ == 0)
{
lean_object* v___x_2753_; lean_object* v___x_2754_; uint8_t v___x_2755_; lean_object* v___x_2756_; 
lean_dec(v_fvarId_2749_);
lean_dec(v_fst_2743_);
lean_del_object(v___x_2736_);
lean_dec_ref(v_tvars_2718_);
v___x_2753_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_readType___closed__0));
v___x_2754_ = lean_alloc_ctor(2, 1, 1);
lean_ctor_set(v___x_2754_, 0, v___x_2753_);
v___x_2755_ = lean_unbox(v_snd_2744_);
lean_dec(v_snd_2744_);
lean_ctor_set_uint8(v___x_2754_, sizeof(void*)*1, v___x_2755_);
v___x_2756_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2756_, 0, v___x_2754_);
return v___x_2756_;
}
else
{
lean_object* v___x_2757_; size_t v_sz_2758_; size_t v___x_2759_; lean_object* v___x_2760_; lean_object* v_fst_2761_; 
lean_dec(v_snd_2744_);
v___x_2757_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0___closed__0));
v_sz_2758_ = lean_array_size(v_tvars_2718_);
v___x_2759_ = ((size_t)0ULL);
v___x_2760_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__0(v_fvarId_2749_, v_tvars_2718_, v_sz_2758_, v___x_2759_, v___x_2757_);
lean_dec_ref(v_tvars_2718_);
lean_dec(v_fvarId_2749_);
v_fst_2761_ = lean_ctor_get(v___x_2760_, 0);
lean_inc(v_fst_2761_);
lean_dec_ref(v___x_2760_);
if (lean_obj_tag(v_fst_2761_) == 0)
{
lean_dec(v_fst_2743_);
goto v___jp_2738_;
}
else
{
lean_object* v_val_2762_; lean_object* v___x_2764_; uint8_t v_isShared_2765_; uint8_t v_isSharedCheck_2783_; 
v_val_2762_ = lean_ctor_get(v_fst_2761_, 0);
v_isSharedCheck_2783_ = !lean_is_exclusive(v_fst_2761_);
if (v_isSharedCheck_2783_ == 0)
{
v___x_2764_ = v_fst_2761_;
v_isShared_2765_ = v_isSharedCheck_2783_;
goto v_resetjp_2763_;
}
else
{
lean_inc(v_val_2762_);
lean_dec(v_fst_2761_);
v___x_2764_ = lean_box(0);
v_isShared_2765_ = v_isSharedCheck_2783_;
goto v_resetjp_2763_;
}
v_resetjp_2763_:
{
if (lean_obj_tag(v_val_2762_) == 0)
{
lean_del_object(v___x_2764_);
lean_dec(v_fst_2743_);
goto v___jp_2738_;
}
else
{
lean_object* v_val_2766_; lean_object* v___x_2768_; uint8_t v_isShared_2769_; uint8_t v_isSharedCheck_2782_; 
lean_del_object(v___x_2736_);
v_val_2766_ = lean_ctor_get(v_val_2762_, 0);
v_isSharedCheck_2782_ = !lean_is_exclusive(v_val_2762_);
if (v_isSharedCheck_2782_ == 0)
{
v___x_2768_ = v_val_2762_;
v_isShared_2769_ = v_isSharedCheck_2782_;
goto v_resetjp_2767_;
}
else
{
lean_inc(v_val_2766_);
lean_dec(v_val_2762_);
v___x_2768_ = lean_box(0);
v_isShared_2769_ = v_isSharedCheck_2782_;
goto v_resetjp_2767_;
}
v_resetjp_2767_:
{
lean_object* v_snd_2770_; uint8_t v___x_2771_; 
v_snd_2770_ = lean_ctor_get(v_val_2766_, 1);
lean_inc(v_snd_2770_);
lean_dec(v_val_2766_);
v___x_2771_ = l_Lean_Expr_isApp(v_fst_2743_);
lean_dec(v_fst_2743_);
if (v___x_2771_ == 0)
{
lean_object* v___x_2773_; 
if (v_isShared_2769_ == 0)
{
lean_ctor_set(v___x_2768_, 0, v_snd_2770_);
v___x_2773_ = v___x_2768_;
goto v_reusejp_2772_;
}
else
{
lean_object* v_reuseFailAlloc_2777_; 
v_reuseFailAlloc_2777_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2777_, 0, v_snd_2770_);
v___x_2773_ = v_reuseFailAlloc_2777_;
goto v_reusejp_2772_;
}
v_reusejp_2772_:
{
lean_object* v___x_2775_; 
if (v_isShared_2765_ == 0)
{
lean_ctor_set_tag(v___x_2764_, 0);
lean_ctor_set(v___x_2764_, 0, v___x_2773_);
v___x_2775_ = v___x_2764_;
goto v_reusejp_2774_;
}
else
{
lean_object* v_reuseFailAlloc_2776_; 
v_reuseFailAlloc_2776_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2776_, 0, v___x_2773_);
v___x_2775_ = v_reuseFailAlloc_2776_;
goto v_reusejp_2774_;
}
v_reusejp_2774_:
{
return v___x_2775_;
}
}
}
else
{
lean_object* v___x_2778_; lean_object* v___x_2780_; 
lean_dec(v_snd_2770_);
lean_del_object(v___x_2764_);
v___x_2778_ = lean_box(0);
if (v_isShared_2769_ == 0)
{
lean_ctor_set_tag(v___x_2768_, 0);
lean_ctor_set(v___x_2768_, 0, v___x_2778_);
v___x_2780_ = v___x_2768_;
goto v_reusejp_2779_;
}
else
{
lean_object* v_reuseFailAlloc_2781_; 
v_reuseFailAlloc_2781_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2781_, 0, v___x_2778_);
v___x_2780_ = v_reuseFailAlloc_2781_;
goto v_reusejp_2779_;
}
v_reusejp_2779_:
{
return v___x_2780_;
}
}
}
}
}
}
}
}
case 4:
{
lean_object* v_declName_2784_; lean_object* v___x_2785_; lean_object* v_env_2786_; uint8_t v___x_2787_; lean_object* v___x_2788_; 
lean_del_object(v___x_2736_);
v_declName_2784_ = lean_ctor_get(v___x_2748_, 0);
lean_inc_n(v_declName_2784_, 2);
lean_dec_ref_known(v___x_2748_, 2);
v___x_2785_ = lean_st_ref_get(v_a_2725_);
v_env_2786_ = lean_ctor_get(v___x_2785_, 0);
lean_inc_ref(v_env_2786_);
lean_dec(v___x_2785_);
v___x_2787_ = 0;
v___x_2788_ = l_Lean_Environment_find_x3f(v_env_2786_, v_declName_2784_, v___x_2787_);
if (lean_obj_tag(v___x_2788_) == 1)
{
lean_object* v_val_2789_; 
v_val_2789_ = lean_ctor_get(v___x_2788_, 0);
lean_inc(v_val_2789_);
lean_dec_ref_known(v___x_2788_, 1);
if (lean_obj_tag(v_val_2789_) == 5)
{
lean_object* v_val_2790_; lean_object* v___x_2792_; uint8_t v_isShared_2793_; uint8_t v_isSharedCheck_2915_; 
v_val_2790_ = lean_ctor_get(v_val_2789_, 0);
v_isSharedCheck_2915_ = !lean_is_exclusive(v_val_2789_);
if (v_isSharedCheck_2915_ == 0)
{
v___x_2792_ = v_val_2789_;
v_isShared_2793_ = v_isSharedCheck_2915_;
goto v_resetjp_2791_;
}
else
{
lean_inc(v_val_2790_);
lean_dec(v_val_2789_);
v___x_2792_ = lean_box(0);
v_isShared_2793_ = v_isSharedCheck_2915_;
goto v_resetjp_2791_;
}
v_resetjp_2791_:
{
lean_object* v_numParams_2794_; lean_object* v_nargs_2795_; lean_object* v_dummy_2796_; lean_object* v___x_2797_; lean_object* v___x_2798_; lean_object* v___x_2799_; lean_object* v___x_2800_; lean_object* v___x_2801_; uint8_t v___x_2802_; 
v_numParams_2794_ = lean_ctor_get(v_val_2790_, 1);
lean_inc(v_numParams_2794_);
lean_dec_ref(v_val_2790_);
v_nargs_2795_ = l_Lean_Expr_getAppNumArgs(v_fst_2743_);
v_dummy_2796_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_readType___closed__1);
lean_inc(v_nargs_2795_);
v___x_2797_ = lean_mk_array(v_nargs_2795_, v_dummy_2796_);
v___x_2798_ = lean_unsigned_to_nat(1u);
v___x_2799_ = lean_nat_sub(v_nargs_2795_, v___x_2798_);
lean_dec(v_nargs_2795_);
v___x_2800_ = l___private_Lean_Expr_0__Lean_Expr_getAppArgsAux(v_fst_2743_, v___x_2797_, v___x_2799_);
v___x_2801_ = lean_array_get_size(v___x_2800_);
v___x_2802_ = lean_nat_dec_lt(v___x_2801_, v_numParams_2794_);
if (v___x_2802_ == 0)
{
lean_object* v___x_2803_; 
lean_del_object(v___x_2792_);
lean_inc(v_declName_2784_);
v___x_2803_ = l_Lean_Compiler_LCNF_hasTrivialStructure_x3f(v_declName_2784_, v_a_2724_, v_a_2725_);
if (lean_obj_tag(v___x_2803_) == 0)
{
lean_object* v_a_2804_; 
v_a_2804_ = lean_ctor_get(v___x_2803_, 0);
lean_inc(v_a_2804_);
lean_dec_ref_known(v___x_2803_, 1);
if (lean_obj_tag(v_a_2804_) == 1)
{
lean_object* v_val_2805_; lean_object* v___x_2806_; lean_object* v_env_2807_; lean_object* v_ctorName_2808_; lean_object* v_numParams_2809_; lean_object* v_fieldIdx_2810_; lean_object* v___x_2811_; 
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
v_val_2805_ = lean_ctor_get(v_a_2804_, 0);
lean_inc(v_val_2805_);
lean_dec_ref_known(v_a_2804_, 1);
v___x_2806_ = lean_st_ref_get(v_a_2725_);
v_env_2807_ = lean_ctor_get(v___x_2806_, 0);
lean_inc_ref(v_env_2807_);
lean_dec(v___x_2806_);
v_ctorName_2808_ = lean_ctor_get(v_val_2805_, 0);
lean_inc(v_ctorName_2808_);
v_numParams_2809_ = lean_ctor_get(v_val_2805_, 1);
lean_inc(v_numParams_2809_);
v_fieldIdx_2810_ = lean_ctor_get(v_val_2805_, 2);
lean_inc(v_fieldIdx_2810_);
lean_dec(v_val_2805_);
v___x_2811_ = l_Lean_Environment_find_x3f(v_env_2807_, v_ctorName_2808_, v___x_2802_);
if (lean_obj_tag(v___x_2811_) == 1)
{
lean_object* v_val_2812_; 
v_val_2812_ = lean_ctor_get(v___x_2811_, 0);
lean_inc(v_val_2812_);
lean_dec_ref_known(v___x_2811_, 1);
if (lean_obj_tag(v_val_2812_) == 6)
{
lean_object* v_val_2813_; lean_object* v_toConstantVal_2814_; lean_object* v_type_2815_; lean_object* v___f_2816_; lean_object* v___x_2817_; lean_object* v___x_2818_; lean_object* v___x_2819_; 
v_val_2813_ = lean_ctor_get(v_val_2812_, 0);
lean_inc_ref(v_val_2813_);
lean_dec_ref_known(v_val_2812_, 1);
v_toConstantVal_2814_ = lean_ctor_get(v_val_2813_, 0);
lean_inc_ref(v_toConstantVal_2814_);
lean_dec_ref(v_val_2813_);
v_type_2815_ = lean_ctor_get(v_toConstantVal_2814_, 2);
lean_inc_ref(v_type_2815_);
lean_dec_ref(v_toConstantVal_2814_);
v___f_2816_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_readType___lam__0___boxed), 11, 4);
lean_closure_set(v___f_2816_, 0, v_fieldIdx_2810_);
lean_closure_set(v___f_2816_, 1, v_snd_2744_);
lean_closure_set(v___f_2816_, 2, v_tvars_2718_);
lean_closure_set(v___f_2816_, 3, v_stack_2721_);
v___x_2817_ = lean_unsigned_to_nat(0u);
v___x_2818_ = l_Array_extract___redArg(v___x_2800_, v___x_2817_, v_numParams_2809_);
lean_dec_ref(v___x_2800_);
v___x_2819_ = l_Lean_Compiler_LCNF_instantiateForall(v_type_2815_, v___x_2818_, v_a_2724_, v_a_2725_);
lean_dec_ref(v___x_2818_);
if (lean_obj_tag(v___x_2819_) == 0)
{
lean_object* v_a_2820_; lean_object* v___x_2821_; 
v_a_2820_ = lean_ctor_get(v___x_2819_, 0);
lean_inc(v_a_2820_);
lean_dec_ref_known(v___x_2819_, 1);
v___x_2821_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_a_2820_, v___f_2816_, v___x_2802_, v_a_2722_, v_a_2723_, v_a_2724_, v_a_2725_);
return v___x_2821_;
}
else
{
lean_object* v_a_2822_; lean_object* v___x_2824_; uint8_t v_isShared_2825_; uint8_t v_isSharedCheck_2829_; 
lean_dec_ref(v___f_2816_);
v_a_2822_ = lean_ctor_get(v___x_2819_, 0);
v_isSharedCheck_2829_ = !lean_is_exclusive(v___x_2819_);
if (v_isSharedCheck_2829_ == 0)
{
v___x_2824_ = v___x_2819_;
v_isShared_2825_ = v_isSharedCheck_2829_;
goto v_resetjp_2823_;
}
else
{
lean_inc(v_a_2822_);
lean_dec(v___x_2819_);
v___x_2824_ = lean_box(0);
v_isShared_2825_ = v_isSharedCheck_2829_;
goto v_resetjp_2823_;
}
v_resetjp_2823_:
{
lean_object* v___x_2827_; 
if (v_isShared_2825_ == 0)
{
v___x_2827_ = v___x_2824_;
goto v_reusejp_2826_;
}
else
{
lean_object* v_reuseFailAlloc_2828_; 
v_reuseFailAlloc_2828_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2828_, 0, v_a_2822_);
v___x_2827_ = v_reuseFailAlloc_2828_;
goto v_reusejp_2826_;
}
v_reusejp_2826_:
{
return v___x_2827_;
}
}
}
}
else
{
lean_dec(v_val_2812_);
lean_dec(v_fieldIdx_2810_);
lean_dec(v_numParams_2809_);
lean_dec_ref(v___x_2800_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
goto v___jp_2727_;
}
}
else
{
lean_dec(v___x_2811_);
lean_dec(v_fieldIdx_2810_);
lean_dec(v_numParams_2809_);
lean_dec_ref(v___x_2800_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
goto v___jp_2727_;
}
}
else
{
lean_object* v___x_2830_; 
lean_dec(v_a_2804_);
lean_inc(v_declName_2784_);
v___x_2830_ = l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(v_declName_2784_, v_a_2724_, v_a_2725_);
if (lean_obj_tag(v___x_2830_) == 0)
{
lean_object* v_a_2831_; lean_object* v___x_2833_; uint8_t v_isShared_2834_; uint8_t v_isSharedCheck_2894_; 
v_a_2831_ = lean_ctor_get(v___x_2830_, 0);
v_isSharedCheck_2894_ = !lean_is_exclusive(v___x_2830_);
if (v_isSharedCheck_2894_ == 0)
{
v___x_2833_ = v___x_2830_;
v_isShared_2834_ = v_isSharedCheck_2894_;
goto v_resetjp_2832_;
}
else
{
lean_inc(v_a_2831_);
lean_dec(v___x_2830_);
v___x_2833_ = lean_box(0);
v_isShared_2834_ = v_isSharedCheck_2894_;
goto v_resetjp_2832_;
}
v_resetjp_2832_:
{
if (lean_obj_tag(v_a_2831_) == 1)
{
lean_object* v_val_2835_; lean_object* v___x_2836_; lean_object* v___x_2837_; lean_object* v___x_2839_; 
lean_del_object(v___x_2833_);
v_val_2835_ = lean_ctor_get(v_a_2831_, 0);
lean_inc(v_val_2835_);
lean_dec_ref_known(v_a_2831_, 1);
v___x_2836_ = lean_unsigned_to_nat(0u);
v___x_2837_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_readType___closed__0));
if (v_isShared_2747_ == 0)
{
lean_ctor_set(v___x_2746_, 0, v___x_2837_);
v___x_2839_ = v___x_2746_;
goto v_reusejp_2838_;
}
else
{
lean_object* v_reuseFailAlloc_2889_; 
v_reuseFailAlloc_2889_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2889_, 0, v___x_2837_);
lean_ctor_set(v_reuseFailAlloc_2889_, 1, v_snd_2744_);
v___x_2839_ = v_reuseFailAlloc_2889_;
goto v_reusejp_2838_;
}
v_reusejp_2838_:
{
lean_object* v___x_2840_; 
lean_inc(v_stack_2721_);
lean_inc_ref(v_tvars_2718_);
v___x_2840_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg(v_numParams_2794_, v___x_2800_, v_tvars_2718_, v_stack_2721_, v___x_2836_, v___x_2839_, v_a_2722_, v_a_2723_, v_a_2724_, v_a_2725_);
if (lean_obj_tag(v___x_2840_) == 0)
{
lean_object* v_a_2841_; lean_object* v_fst_2842_; lean_object* v_snd_2843_; lean_object* v___x_2845_; uint8_t v_isShared_2846_; uint8_t v_isSharedCheck_2880_; 
v_a_2841_ = lean_ctor_get(v___x_2840_, 0);
lean_inc(v_a_2841_);
lean_dec_ref_known(v___x_2840_, 1);
v_fst_2842_ = lean_ctor_get(v_a_2841_, 0);
v_snd_2843_ = lean_ctor_get(v_a_2841_, 1);
v_isSharedCheck_2880_ = !lean_is_exclusive(v_a_2841_);
if (v_isSharedCheck_2880_ == 0)
{
v___x_2845_ = v_a_2841_;
v_isShared_2846_ = v_isSharedCheck_2880_;
goto v_resetjp_2844_;
}
else
{
lean_inc(v_snd_2843_);
lean_inc(v_fst_2842_);
lean_dec(v_a_2841_);
v___x_2845_ = lean_box(0);
v_isShared_2846_ = v_isSharedCheck_2880_;
goto v_resetjp_2844_;
}
v_resetjp_2844_:
{
lean_object* v_marked_2847_; lean_object* v___x_2848_; lean_object* v___x_2850_; 
v_marked_2847_ = lean_ctor_get(v_val_2835_, 1);
lean_inc_ref(v_marked_2847_);
lean_dec(v_val_2835_);
v___x_2848_ = lean_box(0);
if (v_isShared_2846_ == 0)
{
lean_ctor_set(v___x_2845_, 1, v_fst_2842_);
lean_ctor_set(v___x_2845_, 0, v___x_2848_);
v___x_2850_ = v___x_2845_;
goto v_reusejp_2849_;
}
else
{
lean_object* v_reuseFailAlloc_2879_; 
v_reuseFailAlloc_2879_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2879_, 0, v___x_2848_);
lean_ctor_set(v_reuseFailAlloc_2879_, 1, v_fst_2842_);
v___x_2850_ = v_reuseFailAlloc_2879_;
goto v_reusejp_2849_;
}
v_reusejp_2849_:
{
size_t v_sz_2851_; size_t v___x_2852_; uint8_t v___x_2853_; lean_object* v___x_2854_; 
v_sz_2851_ = lean_array_size(v_marked_2847_);
v___x_2852_ = ((size_t)0ULL);
v___x_2853_ = lean_unbox(v_snd_2843_);
v___x_2854_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4(v___x_2853_, v_declName_2784_, v_stack_2721_, v_tvars_2718_, v___x_2800_, v_numParams_2794_, v_marked_2847_, v_sz_2851_, v___x_2852_, v___x_2850_, v_a_2722_, v_a_2723_, v_a_2724_, v_a_2725_);
lean_dec_ref(v_marked_2847_);
lean_dec_ref(v___x_2800_);
if (lean_obj_tag(v___x_2854_) == 0)
{
lean_object* v_a_2855_; lean_object* v___x_2857_; uint8_t v_isShared_2858_; uint8_t v_isSharedCheck_2870_; 
v_a_2855_ = lean_ctor_get(v___x_2854_, 0);
v_isSharedCheck_2870_ = !lean_is_exclusive(v___x_2854_);
if (v_isSharedCheck_2870_ == 0)
{
v___x_2857_ = v___x_2854_;
v_isShared_2858_ = v_isSharedCheck_2870_;
goto v_resetjp_2856_;
}
else
{
lean_inc(v_a_2855_);
lean_dec(v___x_2854_);
v___x_2857_ = lean_box(0);
v_isShared_2858_ = v_isSharedCheck_2870_;
goto v_resetjp_2856_;
}
v_resetjp_2856_:
{
lean_object* v_fst_2859_; 
v_fst_2859_ = lean_ctor_get(v_a_2855_, 0);
if (lean_obj_tag(v_fst_2859_) == 0)
{
lean_object* v_snd_2860_; lean_object* v___x_2861_; uint8_t v___x_2862_; lean_object* v___x_2864_; 
v_snd_2860_ = lean_ctor_get(v_a_2855_, 1);
lean_inc(v_snd_2860_);
lean_dec(v_a_2855_);
v___x_2861_ = lean_alloc_ctor(2, 1, 1);
lean_ctor_set(v___x_2861_, 0, v_snd_2860_);
v___x_2862_ = lean_unbox(v_snd_2843_);
lean_dec(v_snd_2843_);
lean_ctor_set_uint8(v___x_2861_, sizeof(void*)*1, v___x_2862_);
if (v_isShared_2858_ == 0)
{
lean_ctor_set(v___x_2857_, 0, v___x_2861_);
v___x_2864_ = v___x_2857_;
goto v_reusejp_2863_;
}
else
{
lean_object* v_reuseFailAlloc_2865_; 
v_reuseFailAlloc_2865_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2865_, 0, v___x_2861_);
v___x_2864_ = v_reuseFailAlloc_2865_;
goto v_reusejp_2863_;
}
v_reusejp_2863_:
{
return v___x_2864_;
}
}
else
{
lean_object* v_val_2866_; lean_object* v___x_2868_; 
lean_inc_ref(v_fst_2859_);
lean_dec(v_a_2855_);
lean_dec(v_snd_2843_);
v_val_2866_ = lean_ctor_get(v_fst_2859_, 0);
lean_inc(v_val_2866_);
lean_dec_ref_known(v_fst_2859_, 1);
if (v_isShared_2858_ == 0)
{
lean_ctor_set(v___x_2857_, 0, v_val_2866_);
v___x_2868_ = v___x_2857_;
goto v_reusejp_2867_;
}
else
{
lean_object* v_reuseFailAlloc_2869_; 
v_reuseFailAlloc_2869_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2869_, 0, v_val_2866_);
v___x_2868_ = v_reuseFailAlloc_2869_;
goto v_reusejp_2867_;
}
v_reusejp_2867_:
{
return v___x_2868_;
}
}
}
}
else
{
lean_object* v_a_2871_; lean_object* v___x_2873_; uint8_t v_isShared_2874_; uint8_t v_isSharedCheck_2878_; 
lean_dec(v_snd_2843_);
v_a_2871_ = lean_ctor_get(v___x_2854_, 0);
v_isSharedCheck_2878_ = !lean_is_exclusive(v___x_2854_);
if (v_isSharedCheck_2878_ == 0)
{
v___x_2873_ = v___x_2854_;
v_isShared_2874_ = v_isSharedCheck_2878_;
goto v_resetjp_2872_;
}
else
{
lean_inc(v_a_2871_);
lean_dec(v___x_2854_);
v___x_2873_ = lean_box(0);
v_isShared_2874_ = v_isSharedCheck_2878_;
goto v_resetjp_2872_;
}
v_resetjp_2872_:
{
lean_object* v___x_2876_; 
if (v_isShared_2874_ == 0)
{
v___x_2876_ = v___x_2873_;
goto v_reusejp_2875_;
}
else
{
lean_object* v_reuseFailAlloc_2877_; 
v_reuseFailAlloc_2877_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2877_, 0, v_a_2871_);
v___x_2876_ = v_reuseFailAlloc_2877_;
goto v_reusejp_2875_;
}
v_reusejp_2875_:
{
return v___x_2876_;
}
}
}
}
}
}
else
{
lean_object* v_a_2881_; lean_object* v___x_2883_; uint8_t v_isShared_2884_; uint8_t v_isSharedCheck_2888_; 
lean_dec(v_val_2835_);
lean_dec_ref(v___x_2800_);
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v_a_2881_ = lean_ctor_get(v___x_2840_, 0);
v_isSharedCheck_2888_ = !lean_is_exclusive(v___x_2840_);
if (v_isSharedCheck_2888_ == 0)
{
v___x_2883_ = v___x_2840_;
v_isShared_2884_ = v_isSharedCheck_2888_;
goto v_resetjp_2882_;
}
else
{
lean_inc(v_a_2881_);
lean_dec(v___x_2840_);
v___x_2883_ = lean_box(0);
v_isShared_2884_ = v_isSharedCheck_2888_;
goto v_resetjp_2882_;
}
v_resetjp_2882_:
{
lean_object* v___x_2886_; 
if (v_isShared_2884_ == 0)
{
v___x_2886_ = v___x_2883_;
goto v_reusejp_2885_;
}
else
{
lean_object* v_reuseFailAlloc_2887_; 
v_reuseFailAlloc_2887_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2887_, 0, v_a_2881_);
v___x_2886_ = v_reuseFailAlloc_2887_;
goto v_reusejp_2885_;
}
v_reusejp_2885_:
{
return v___x_2886_;
}
}
}
}
}
else
{
lean_object* v___x_2890_; lean_object* v___x_2892_; 
lean_dec(v_a_2831_);
lean_dec_ref(v___x_2800_);
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v___x_2890_ = lean_box(0);
if (v_isShared_2834_ == 0)
{
lean_ctor_set(v___x_2833_, 0, v___x_2890_);
v___x_2892_ = v___x_2833_;
goto v_reusejp_2891_;
}
else
{
lean_object* v_reuseFailAlloc_2893_; 
v_reuseFailAlloc_2893_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2893_, 0, v___x_2890_);
v___x_2892_ = v_reuseFailAlloc_2893_;
goto v_reusejp_2891_;
}
v_reusejp_2891_:
{
return v___x_2892_;
}
}
}
}
else
{
lean_object* v_a_2895_; lean_object* v___x_2897_; uint8_t v_isShared_2898_; uint8_t v_isSharedCheck_2902_; 
lean_dec_ref(v___x_2800_);
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v_a_2895_ = lean_ctor_get(v___x_2830_, 0);
v_isSharedCheck_2902_ = !lean_is_exclusive(v___x_2830_);
if (v_isSharedCheck_2902_ == 0)
{
v___x_2897_ = v___x_2830_;
v_isShared_2898_ = v_isSharedCheck_2902_;
goto v_resetjp_2896_;
}
else
{
lean_inc(v_a_2895_);
lean_dec(v___x_2830_);
v___x_2897_ = lean_box(0);
v_isShared_2898_ = v_isSharedCheck_2902_;
goto v_resetjp_2896_;
}
v_resetjp_2896_:
{
lean_object* v___x_2900_; 
if (v_isShared_2898_ == 0)
{
v___x_2900_ = v___x_2897_;
goto v_reusejp_2899_;
}
else
{
lean_object* v_reuseFailAlloc_2901_; 
v_reuseFailAlloc_2901_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2901_, 0, v_a_2895_);
v___x_2900_ = v_reuseFailAlloc_2901_;
goto v_reusejp_2899_;
}
v_reusejp_2899_:
{
return v___x_2900_;
}
}
}
}
}
else
{
lean_object* v_a_2903_; lean_object* v___x_2905_; uint8_t v_isShared_2906_; uint8_t v_isSharedCheck_2910_; 
lean_dec_ref(v___x_2800_);
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v_a_2903_ = lean_ctor_get(v___x_2803_, 0);
v_isSharedCheck_2910_ = !lean_is_exclusive(v___x_2803_);
if (v_isSharedCheck_2910_ == 0)
{
v___x_2905_ = v___x_2803_;
v_isShared_2906_ = v_isSharedCheck_2910_;
goto v_resetjp_2904_;
}
else
{
lean_inc(v_a_2903_);
lean_dec(v___x_2803_);
v___x_2905_ = lean_box(0);
v_isShared_2906_ = v_isSharedCheck_2910_;
goto v_resetjp_2904_;
}
v_resetjp_2904_:
{
lean_object* v___x_2908_; 
if (v_isShared_2906_ == 0)
{
v___x_2908_ = v___x_2905_;
goto v_reusejp_2907_;
}
else
{
lean_object* v_reuseFailAlloc_2909_; 
v_reuseFailAlloc_2909_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2909_, 0, v_a_2903_);
v___x_2908_ = v_reuseFailAlloc_2909_;
goto v_reusejp_2907_;
}
v_reusejp_2907_:
{
return v___x_2908_;
}
}
}
}
else
{
lean_object* v___x_2911_; lean_object* v___x_2913_; 
lean_dec_ref(v___x_2800_);
lean_dec(v_numParams_2794_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v___x_2911_ = lean_box(0);
if (v_isShared_2793_ == 0)
{
lean_ctor_set_tag(v___x_2792_, 0);
lean_ctor_set(v___x_2792_, 0, v___x_2911_);
v___x_2913_ = v___x_2792_;
goto v_reusejp_2912_;
}
else
{
lean_object* v_reuseFailAlloc_2914_; 
v_reuseFailAlloc_2914_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2914_, 0, v___x_2911_);
v___x_2913_ = v_reuseFailAlloc_2914_;
goto v_reusejp_2912_;
}
v_reusejp_2912_:
{
return v___x_2913_;
}
}
}
}
else
{
lean_dec(v_val_2789_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_fst_2743_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
goto v___jp_2730_;
}
}
else
{
lean_dec(v___x_2788_);
lean_dec(v_declName_2784_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_fst_2743_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
goto v___jp_2730_;
}
}
default: 
{
lean_object* v___x_2916_; lean_object* v___x_2917_; 
lean_dec_ref(v___x_2748_);
lean_del_object(v___x_2746_);
lean_dec(v_snd_2744_);
lean_dec(v_fst_2743_);
lean_del_object(v___x_2736_);
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v___x_2916_ = lean_box(0);
v___x_2917_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2917_, 0, v___x_2916_);
return v___x_2917_;
}
}
}
}
}
else
{
lean_object* v_a_2920_; lean_object* v___x_2922_; uint8_t v_isShared_2923_; uint8_t v_isSharedCheck_2927_; 
lean_dec(v_stack_2721_);
lean_dec_ref(v_tvars_2718_);
v_a_2920_ = lean_ctor_get(v___x_2733_, 0);
v_isSharedCheck_2927_ = !lean_is_exclusive(v___x_2733_);
if (v_isSharedCheck_2927_ == 0)
{
v___x_2922_ = v___x_2733_;
v_isShared_2923_ = v_isSharedCheck_2927_;
goto v_resetjp_2921_;
}
else
{
lean_inc(v_a_2920_);
lean_dec(v___x_2733_);
v___x_2922_ = lean_box(0);
v_isShared_2923_ = v_isSharedCheck_2927_;
goto v_resetjp_2921_;
}
v_resetjp_2921_:
{
lean_object* v___x_2925_; 
if (v_isShared_2923_ == 0)
{
v___x_2925_ = v___x_2922_;
goto v_reusejp_2924_;
}
else
{
lean_object* v_reuseFailAlloc_2926_; 
v_reuseFailAlloc_2926_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2926_, 0, v_a_2920_);
v___x_2925_ = v_reuseFailAlloc_2926_;
goto v_reusejp_2924_;
}
v_reusejp_2924_:
{
return v___x_2925_;
}
}
}
v___jp_2727_:
{
lean_object* v___x_2728_; lean_object* v___x_2729_; 
v___x_2728_ = lean_box(0);
v___x_2729_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2729_, 0, v___x_2728_);
return v___x_2729_;
}
v___jp_2730_:
{
lean_object* v___x_2731_; lean_object* v___x_2732_; 
v___x_2731_ = lean_box(0);
v___x_2732_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2732_, 0, v___x_2731_);
return v___x_2732_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___lam__0(lean_object* v_snd_2928_, lean_object* v_declName_2929_, lean_object* v_stack_2930_, lean_object* v_tvars_2931_, uint8_t v___x_2932_, lean_object* v_xs_2933_, lean_object* v_x_2934_, lean_object* v___y_2935_, lean_object* v___y_2936_, lean_object* v___y_2937_, lean_object* v___y_2938_){
_start:
{
lean_object* v___x_2940_; uint8_t v___x_2941_; 
v___x_2940_ = lean_array_get_size(v_xs_2933_);
v___x_2941_ = lean_nat_dec_lt(v_snd_2928_, v___x_2940_);
if (v___x_2941_ == 0)
{
lean_object* v___x_2942_; lean_object* v___x_2943_; 
lean_dec_ref(v_tvars_2931_);
lean_dec(v_stack_2930_);
lean_dec(v_declName_2929_);
v___x_2942_ = lean_box(0);
v___x_2943_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2943_, 0, v___x_2942_);
return v___x_2943_;
}
else
{
lean_object* v___x_2944_; lean_object* v___x_2945_; lean_object* v___x_2946_; 
v___x_2944_ = lean_array_fget_borrowed(v_xs_2933_, v_snd_2928_);
v___x_2945_ = l_Lean_Expr_fvarId_x21(v___x_2944_);
v___x_2946_ = l_Lean_FVarId_getDecl___redArg(v___x_2945_, v___y_2935_, v___y_2937_, v___y_2938_);
if (lean_obj_tag(v___x_2946_) == 0)
{
lean_object* v_a_2947_; lean_object* v___x_2949_; uint8_t v_isShared_2950_; uint8_t v_isSharedCheck_2959_; 
v_a_2947_ = lean_ctor_get(v___x_2946_, 0);
v_isSharedCheck_2959_ = !lean_is_exclusive(v___x_2946_);
if (v_isSharedCheck_2959_ == 0)
{
v___x_2949_ = v___x_2946_;
v_isShared_2950_ = v_isSharedCheck_2959_;
goto v_resetjp_2948_;
}
else
{
lean_inc(v_a_2947_);
lean_dec(v___x_2946_);
v___x_2949_ = lean_box(0);
v_isShared_2950_ = v_isSharedCheck_2959_;
goto v_resetjp_2948_;
}
v_resetjp_2948_:
{
lean_object* v___x_2951_; uint8_t v___x_2952_; 
v___x_2951_ = l_Lean_LocalDecl_type(v_a_2947_);
lean_dec(v_a_2947_);
v___x_2952_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__2(v_xs_2933_, v___x_2951_);
if (v___x_2952_ == 0)
{
lean_object* v___x_2953_; lean_object* v___x_2954_; 
lean_del_object(v___x_2949_);
v___x_2953_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_2953_, 0, v_declName_2929_);
lean_ctor_set(v___x_2953_, 1, v_stack_2930_);
v___x_2954_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_tvars_2931_, v___x_2951_, v___x_2932_, v___x_2953_, v___y_2935_, v___y_2936_, v___y_2937_, v___y_2938_);
return v___x_2954_;
}
else
{
lean_object* v___x_2955_; lean_object* v___x_2957_; 
lean_dec_ref(v___x_2951_);
lean_dec_ref(v_tvars_2931_);
lean_dec(v_stack_2930_);
lean_dec(v_declName_2929_);
v___x_2955_ = lean_box(0);
if (v_isShared_2950_ == 0)
{
lean_ctor_set(v___x_2949_, 0, v___x_2955_);
v___x_2957_ = v___x_2949_;
goto v_reusejp_2956_;
}
else
{
lean_object* v_reuseFailAlloc_2958_; 
v_reuseFailAlloc_2958_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2958_, 0, v___x_2955_);
v___x_2957_ = v_reuseFailAlloc_2958_;
goto v_reusejp_2956_;
}
v_reusejp_2956_:
{
return v___x_2957_;
}
}
}
}
else
{
lean_object* v_a_2960_; lean_object* v___x_2962_; uint8_t v_isShared_2963_; uint8_t v_isSharedCheck_2967_; 
lean_dec_ref(v_tvars_2931_);
lean_dec(v_stack_2930_);
lean_dec(v_declName_2929_);
v_a_2960_ = lean_ctor_get(v___x_2946_, 0);
v_isSharedCheck_2967_ = !lean_is_exclusive(v___x_2946_);
if (v_isSharedCheck_2967_ == 0)
{
v___x_2962_ = v___x_2946_;
v_isShared_2963_ = v_isSharedCheck_2967_;
goto v_resetjp_2961_;
}
else
{
lean_inc(v_a_2960_);
lean_dec(v___x_2946_);
v___x_2962_ = lean_box(0);
v_isShared_2963_ = v_isSharedCheck_2967_;
goto v_resetjp_2961_;
}
v_resetjp_2961_:
{
lean_object* v___x_2965_; 
if (v_isShared_2963_ == 0)
{
v___x_2965_ = v___x_2962_;
goto v_reusejp_2964_;
}
else
{
lean_object* v_reuseFailAlloc_2966_; 
v_reuseFailAlloc_2966_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2966_, 0, v_a_2960_);
v___x_2965_ = v_reuseFailAlloc_2966_;
goto v_reusejp_2964_;
}
v_reusejp_2964_:
{
return v___x_2965_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg___boxed(lean_object* v_upperBound_2968_, lean_object* v___x_2969_, lean_object* v_tvars_2970_, lean_object* v_stack_2971_, lean_object* v_a_2972_, lean_object* v_b_2973_, lean_object* v___y_2974_, lean_object* v___y_2975_, lean_object* v___y_2976_, lean_object* v___y_2977_, lean_object* v___y_2978_){
_start:
{
lean_object* v_res_2979_; 
v_res_2979_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg(v_upperBound_2968_, v___x_2969_, v_tvars_2970_, v_stack_2971_, v_a_2972_, v_b_2973_, v___y_2974_, v___y_2975_, v___y_2976_, v___y_2977_);
lean_dec(v___y_2977_);
lean_dec_ref(v___y_2976_);
lean_dec(v___y_2975_);
lean_dec_ref(v___y_2974_);
lean_dec_ref(v___x_2969_);
lean_dec(v_upperBound_2968_);
return v_res_2979_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4___boxed(lean_object* v___x_2980_, lean_object* v_declName_2981_, lean_object* v_stack_2982_, lean_object* v_tvars_2983_, lean_object* v___x_2984_, lean_object* v___x_2985_, lean_object* v_as_2986_, lean_object* v_sz_2987_, lean_object* v_i_2988_, lean_object* v_b_2989_, lean_object* v___y_2990_, lean_object* v___y_2991_, lean_object* v___y_2992_, lean_object* v___y_2993_, lean_object* v___y_2994_){
_start:
{
uint8_t v___x_12711__boxed_2995_; size_t v_sz_boxed_2996_; size_t v_i_boxed_2997_; lean_object* v_res_2998_; 
v___x_12711__boxed_2995_ = lean_unbox(v___x_2980_);
v_sz_boxed_2996_ = lean_unbox_usize(v_sz_2987_);
lean_dec(v_sz_2987_);
v_i_boxed_2997_ = lean_unbox_usize(v_i_2988_);
lean_dec(v_i_2988_);
v_res_2998_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__4(v___x_12711__boxed_2995_, v_declName_2981_, v_stack_2982_, v_tvars_2983_, v___x_2984_, v___x_2985_, v_as_2986_, v_sz_boxed_2996_, v_i_boxed_2997_, v_b_2989_, v___y_2990_, v___y_2991_, v___y_2992_, v___y_2993_);
lean_dec(v___y_2993_);
lean_dec_ref(v___y_2992_);
lean_dec(v___y_2991_);
lean_dec_ref(v___y_2990_);
lean_dec_ref(v_as_2986_);
lean_dec_ref(v___x_2984_);
return v_res_2998_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_readType___boxed(lean_object* v_tvars_2999_, lean_object* v_type_3000_, lean_object* v_inherit_3001_, lean_object* v_stack_3002_, lean_object* v_a_3003_, lean_object* v_a_3004_, lean_object* v_a_3005_, lean_object* v_a_3006_, lean_object* v_a_3007_){
_start:
{
uint8_t v_inherit_boxed_3008_; lean_object* v_res_3009_; 
v_inherit_boxed_3008_ = lean_unbox(v_inherit_3001_);
v_res_3009_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_tvars_2999_, v_type_3000_, v_inherit_boxed_3008_, v_stack_3002_, v_a_3003_, v_a_3004_, v_a_3005_, v_a_3006_);
lean_dec(v_a_3006_);
lean_dec_ref(v_a_3005_);
lean_dec(v_a_3004_);
lean_dec_ref(v_a_3003_);
return v_res_3009_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5(lean_object* v_upperBound_3010_, lean_object* v___x_3011_, lean_object* v_tvars_3012_, lean_object* v_stack_3013_, lean_object* v_inst_3014_, lean_object* v_R_3015_, lean_object* v_a_3016_, lean_object* v_b_3017_, lean_object* v_c_3018_, lean_object* v___y_3019_, lean_object* v___y_3020_, lean_object* v___y_3021_, lean_object* v___y_3022_){
_start:
{
lean_object* v___x_3024_; 
v___x_3024_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___redArg(v_upperBound_3010_, v___x_3011_, v_tvars_3012_, v_stack_3013_, v_a_3016_, v_b_3017_, v___y_3019_, v___y_3020_, v___y_3021_, v___y_3022_);
return v___x_3024_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5___boxed(lean_object* v_upperBound_3025_, lean_object* v___x_3026_, lean_object* v_tvars_3027_, lean_object* v_stack_3028_, lean_object* v_inst_3029_, lean_object* v_R_3030_, lean_object* v_a_3031_, lean_object* v_b_3032_, lean_object* v_c_3033_, lean_object* v___y_3034_, lean_object* v___y_3035_, lean_object* v___y_3036_, lean_object* v___y_3037_, lean_object* v___y_3038_){
_start:
{
lean_object* v_res_3039_; 
v_res_3039_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__5(v_upperBound_3025_, v___x_3026_, v_tvars_3027_, v_stack_3028_, v_inst_3029_, v_R_3030_, v_a_3031_, v_b_3032_, v_c_3033_, v___y_3034_, v___y_3035_, v___y_3036_, v___y_3037_);
lean_dec(v___y_3037_);
lean_dec_ref(v___y_3036_);
lean_dec(v___y_3035_);
lean_dec_ref(v___y_3034_);
lean_dec_ref(v___x_3026_);
lean_dec(v_upperBound_3025_);
return v_res_3039_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(lean_object* v_type_3040_, lean_object* v_k_3041_, uint8_t v_cleanupAnnotations_3042_, uint8_t v_whnfType_3043_, lean_object* v___y_3044_, lean_object* v___y_3045_, lean_object* v___y_3046_, lean_object* v___y_3047_){
_start:
{
lean_object* v___f_3049_; lean_object* v___x_3050_; 
v___f_3049_ = lean_alloc_closure((void*)(l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg___lam__0___boxed), 8, 1);
lean_closure_set(v___f_3049_, 0, v_k_3041_);
v___x_3050_ = l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingImp(lean_box(0), v_type_3040_, v___f_3049_, v_cleanupAnnotations_3042_, v_whnfType_3043_, v___y_3044_, v___y_3045_, v___y_3046_, v___y_3047_);
if (lean_obj_tag(v___x_3050_) == 0)
{
lean_object* v_a_3051_; lean_object* v___x_3053_; uint8_t v_isShared_3054_; uint8_t v_isSharedCheck_3058_; 
v_a_3051_ = lean_ctor_get(v___x_3050_, 0);
v_isSharedCheck_3058_ = !lean_is_exclusive(v___x_3050_);
if (v_isSharedCheck_3058_ == 0)
{
v___x_3053_ = v___x_3050_;
v_isShared_3054_ = v_isSharedCheck_3058_;
goto v_resetjp_3052_;
}
else
{
lean_inc(v_a_3051_);
lean_dec(v___x_3050_);
v___x_3053_ = lean_box(0);
v_isShared_3054_ = v_isSharedCheck_3058_;
goto v_resetjp_3052_;
}
v_resetjp_3052_:
{
lean_object* v___x_3056_; 
if (v_isShared_3054_ == 0)
{
v___x_3056_ = v___x_3053_;
goto v_reusejp_3055_;
}
else
{
lean_object* v_reuseFailAlloc_3057_; 
v_reuseFailAlloc_3057_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3057_, 0, v_a_3051_);
v___x_3056_ = v_reuseFailAlloc_3057_;
goto v_reusejp_3055_;
}
v_reusejp_3055_:
{
return v___x_3056_;
}
}
}
else
{
lean_object* v_a_3059_; lean_object* v___x_3061_; uint8_t v_isShared_3062_; uint8_t v_isSharedCheck_3066_; 
v_a_3059_ = lean_ctor_get(v___x_3050_, 0);
v_isSharedCheck_3066_ = !lean_is_exclusive(v___x_3050_);
if (v_isSharedCheck_3066_ == 0)
{
v___x_3061_ = v___x_3050_;
v_isShared_3062_ = v_isSharedCheck_3066_;
goto v_resetjp_3060_;
}
else
{
lean_inc(v_a_3059_);
lean_dec(v___x_3050_);
v___x_3061_ = lean_box(0);
v_isShared_3062_ = v_isSharedCheck_3066_;
goto v_resetjp_3060_;
}
v_resetjp_3060_:
{
lean_object* v___x_3064_; 
if (v_isShared_3062_ == 0)
{
v___x_3064_ = v___x_3061_;
goto v_reusejp_3063_;
}
else
{
lean_object* v_reuseFailAlloc_3065_; 
v_reuseFailAlloc_3065_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3065_, 0, v_a_3059_);
v___x_3064_ = v_reuseFailAlloc_3065_;
goto v_reusejp_3063_;
}
v_reusejp_3063_:
{
return v___x_3064_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg___boxed(lean_object* v_type_3067_, lean_object* v_k_3068_, lean_object* v_cleanupAnnotations_3069_, lean_object* v_whnfType_3070_, lean_object* v___y_3071_, lean_object* v___y_3072_, lean_object* v___y_3073_, lean_object* v___y_3074_, lean_object* v___y_3075_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_3076_; uint8_t v_whnfType_boxed_3077_; lean_object* v_res_3078_; 
v_cleanupAnnotations_boxed_3076_ = lean_unbox(v_cleanupAnnotations_3069_);
v_whnfType_boxed_3077_ = lean_unbox(v_whnfType_3070_);
v_res_3078_ = l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(v_type_3067_, v_k_3068_, v_cleanupAnnotations_boxed_3076_, v_whnfType_boxed_3077_, v___y_3071_, v___y_3072_, v___y_3073_, v___y_3074_);
lean_dec(v___y_3074_);
lean_dec_ref(v___y_3073_);
lean_dec(v___y_3072_);
lean_dec_ref(v___y_3071_);
return v_res_3078_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0(lean_object* v_00_u03b1_3079_, lean_object* v_type_3080_, lean_object* v_k_3081_, uint8_t v_cleanupAnnotations_3082_, uint8_t v_whnfType_3083_, lean_object* v___y_3084_, lean_object* v___y_3085_, lean_object* v___y_3086_, lean_object* v___y_3087_){
_start:
{
lean_object* v___x_3089_; 
v___x_3089_ = l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(v_type_3080_, v_k_3081_, v_cleanupAnnotations_3082_, v_whnfType_3083_, v___y_3084_, v___y_3085_, v___y_3086_, v___y_3087_);
return v___x_3089_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___boxed(lean_object* v_00_u03b1_3090_, lean_object* v_type_3091_, lean_object* v_k_3092_, lean_object* v_cleanupAnnotations_3093_, lean_object* v_whnfType_3094_, lean_object* v___y_3095_, lean_object* v___y_3096_, lean_object* v___y_3097_, lean_object* v___y_3098_, lean_object* v___y_3099_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_3100_; uint8_t v_whnfType_boxed_3101_; lean_object* v_res_3102_; 
v_cleanupAnnotations_boxed_3100_ = lean_unbox(v_cleanupAnnotations_3093_);
v_whnfType_boxed_3101_ = lean_unbox(v_whnfType_3094_);
v_res_3102_ = l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0(v_00_u03b1_3090_, v_type_3091_, v_k_3092_, v_cleanupAnnotations_boxed_3100_, v_whnfType_boxed_3101_, v___y_3095_, v___y_3096_, v___y_3097_, v___y_3098_);
lean_dec(v___y_3098_);
lean_dec_ref(v___y_3097_);
lean_dec(v___y_3096_);
lean_dec_ref(v___y_3095_);
return v_res_3102_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg(lean_object* v_type_3103_, lean_object* v_k_3104_, lean_object* v_a_3105_, lean_object* v_a_3106_, lean_object* v_a_3107_, lean_object* v_a_3108_){
_start:
{
lean_object* v___y_3111_; lean_object* v___x_3128_; 
lean_inc_ref(v_type_3103_);
v___x_3128_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v_type_3103_, v_a_3107_, v_a_3108_);
if (lean_obj_tag(v___x_3128_) == 0)
{
lean_object* v_a_3129_; uint8_t v___x_3130_; 
v_a_3129_ = lean_ctor_get(v___x_3128_, 0);
lean_inc(v_a_3129_);
lean_dec_ref_known(v___x_3128_, 1);
v___x_3130_ = lean_unbox(v_a_3129_);
if (v___x_3130_ == 0)
{
uint8_t v___x_3131_; lean_object* v___x_3132_; 
v___x_3131_ = lean_unbox(v_a_3129_);
lean_dec(v_a_3129_);
v___x_3132_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout_spec__3___redArg(v_type_3103_, v_k_3104_, v___x_3131_, v_a_3105_, v_a_3106_, v_a_3107_, v_a_3108_);
return v___x_3132_;
}
else
{
lean_object* v___x_3133_; uint8_t v_transparency_3134_; uint8_t v___x_3135_; uint8_t v___x_3136_; uint8_t v___x_3137_; 
lean_dec(v_a_3129_);
v___x_3133_ = l_Lean_Meta_Context_config(v_a_3105_);
v_transparency_3134_ = lean_ctor_get_uint8(v___x_3133_, 9);
lean_dec_ref(v___x_3133_);
v___x_3135_ = 0;
v___x_3136_ = 0;
v___x_3137_ = l_Lean_Meta_instBEqTransparencyMode_beq(v_transparency_3134_, v___x_3135_);
if (v___x_3137_ == 0)
{
lean_object* v_keyedConfig_3138_; uint8_t v_trackZetaDelta_3139_; lean_object* v_zetaDeltaSet_3140_; lean_object* v_lctx_3141_; lean_object* v_localInstances_3142_; lean_object* v_defEqCtx_x3f_3143_; lean_object* v_synthPendingDepth_3144_; lean_object* v_customCanUnfoldPredicate_x3f_3145_; uint8_t v_univApprox_3146_; uint8_t v_inTypeClassResolution_3147_; uint8_t v_cacheInferType_3148_; lean_object* v___x_3149_; lean_object* v___x_3150_; lean_object* v___x_3151_; 
v_keyedConfig_3138_ = lean_ctor_get(v_a_3105_, 0);
v_trackZetaDelta_3139_ = lean_ctor_get_uint8(v_a_3105_, sizeof(void*)*7);
v_zetaDeltaSet_3140_ = lean_ctor_get(v_a_3105_, 1);
v_lctx_3141_ = lean_ctor_get(v_a_3105_, 2);
v_localInstances_3142_ = lean_ctor_get(v_a_3105_, 3);
v_defEqCtx_x3f_3143_ = lean_ctor_get(v_a_3105_, 4);
v_synthPendingDepth_3144_ = lean_ctor_get(v_a_3105_, 5);
v_customCanUnfoldPredicate_x3f_3145_ = lean_ctor_get(v_a_3105_, 6);
v_univApprox_3146_ = lean_ctor_get_uint8(v_a_3105_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_3147_ = lean_ctor_get_uint8(v_a_3105_, sizeof(void*)*7 + 2);
v_cacheInferType_3148_ = lean_ctor_get_uint8(v_a_3105_, sizeof(void*)*7 + 3);
lean_inc_ref(v_keyedConfig_3138_);
v___x_3149_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_3135_, v_keyedConfig_3138_);
lean_inc(v_customCanUnfoldPredicate_x3f_3145_);
lean_inc(v_synthPendingDepth_3144_);
lean_inc(v_defEqCtx_x3f_3143_);
lean_inc_ref(v_localInstances_3142_);
lean_inc_ref(v_lctx_3141_);
lean_inc(v_zetaDeltaSet_3140_);
v___x_3150_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_3150_, 0, v___x_3149_);
lean_ctor_set(v___x_3150_, 1, v_zetaDeltaSet_3140_);
lean_ctor_set(v___x_3150_, 2, v_lctx_3141_);
lean_ctor_set(v___x_3150_, 3, v_localInstances_3142_);
lean_ctor_set(v___x_3150_, 4, v_defEqCtx_x3f_3143_);
lean_ctor_set(v___x_3150_, 5, v_synthPendingDepth_3144_);
lean_ctor_set(v___x_3150_, 6, v_customCanUnfoldPredicate_x3f_3145_);
lean_ctor_set_uint8(v___x_3150_, sizeof(void*)*7, v_trackZetaDelta_3139_);
lean_ctor_set_uint8(v___x_3150_, sizeof(void*)*7 + 1, v_univApprox_3146_);
lean_ctor_set_uint8(v___x_3150_, sizeof(void*)*7 + 2, v_inTypeClassResolution_3147_);
lean_ctor_set_uint8(v___x_3150_, sizeof(void*)*7 + 3, v_cacheInferType_3148_);
v___x_3151_ = l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(v_type_3103_, v_k_3104_, v___x_3136_, v___x_3136_, v___x_3150_, v_a_3106_, v_a_3107_, v_a_3108_);
lean_dec_ref_known(v___x_3150_, 7);
v___y_3111_ = v___x_3151_;
goto v___jp_3110_;
}
else
{
lean_object* v___x_3152_; 
v___x_3152_ = l_Lean_Meta_forallTelescopeReducing___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope_spec__0___redArg(v_type_3103_, v_k_3104_, v___x_3136_, v___x_3136_, v_a_3105_, v_a_3106_, v_a_3107_, v_a_3108_);
v___y_3111_ = v___x_3152_;
goto v___jp_3110_;
}
}
}
else
{
lean_object* v_a_3153_; lean_object* v___x_3155_; uint8_t v_isShared_3156_; uint8_t v_isSharedCheck_3160_; 
lean_dec_ref(v_k_3104_);
lean_dec_ref(v_type_3103_);
v_a_3153_ = lean_ctor_get(v___x_3128_, 0);
v_isSharedCheck_3160_ = !lean_is_exclusive(v___x_3128_);
if (v_isSharedCheck_3160_ == 0)
{
v___x_3155_ = v___x_3128_;
v_isShared_3156_ = v_isSharedCheck_3160_;
goto v_resetjp_3154_;
}
else
{
lean_inc(v_a_3153_);
lean_dec(v___x_3128_);
v___x_3155_ = lean_box(0);
v_isShared_3156_ = v_isSharedCheck_3160_;
goto v_resetjp_3154_;
}
v_resetjp_3154_:
{
lean_object* v___x_3158_; 
if (v_isShared_3156_ == 0)
{
v___x_3158_ = v___x_3155_;
goto v_reusejp_3157_;
}
else
{
lean_object* v_reuseFailAlloc_3159_; 
v_reuseFailAlloc_3159_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3159_, 0, v_a_3153_);
v___x_3158_ = v_reuseFailAlloc_3159_;
goto v_reusejp_3157_;
}
v_reusejp_3157_:
{
return v___x_3158_;
}
}
}
v___jp_3110_:
{
if (lean_obj_tag(v___y_3111_) == 0)
{
lean_object* v_a_3112_; lean_object* v___x_3114_; uint8_t v_isShared_3115_; uint8_t v_isSharedCheck_3119_; 
v_a_3112_ = lean_ctor_get(v___y_3111_, 0);
v_isSharedCheck_3119_ = !lean_is_exclusive(v___y_3111_);
if (v_isSharedCheck_3119_ == 0)
{
v___x_3114_ = v___y_3111_;
v_isShared_3115_ = v_isSharedCheck_3119_;
goto v_resetjp_3113_;
}
else
{
lean_inc(v_a_3112_);
lean_dec(v___y_3111_);
v___x_3114_ = lean_box(0);
v_isShared_3115_ = v_isSharedCheck_3119_;
goto v_resetjp_3113_;
}
v_resetjp_3113_:
{
lean_object* v___x_3117_; 
if (v_isShared_3115_ == 0)
{
v___x_3117_ = v___x_3114_;
goto v_reusejp_3116_;
}
else
{
lean_object* v_reuseFailAlloc_3118_; 
v_reuseFailAlloc_3118_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3118_, 0, v_a_3112_);
v___x_3117_ = v_reuseFailAlloc_3118_;
goto v_reusejp_3116_;
}
v_reusejp_3116_:
{
return v___x_3117_;
}
}
}
else
{
lean_object* v_a_3120_; lean_object* v___x_3122_; uint8_t v_isShared_3123_; uint8_t v_isSharedCheck_3127_; 
v_a_3120_ = lean_ctor_get(v___y_3111_, 0);
v_isSharedCheck_3127_ = !lean_is_exclusive(v___y_3111_);
if (v_isSharedCheck_3127_ == 0)
{
v___x_3122_ = v___y_3111_;
v_isShared_3123_ = v_isSharedCheck_3127_;
goto v_resetjp_3121_;
}
else
{
lean_inc(v_a_3120_);
lean_dec(v___y_3111_);
v___x_3122_ = lean_box(0);
v_isShared_3123_ = v_isSharedCheck_3127_;
goto v_resetjp_3121_;
}
v_resetjp_3121_:
{
lean_object* v___x_3125_; 
if (v_isShared_3123_ == 0)
{
v___x_3125_ = v___x_3122_;
goto v_reusejp_3124_;
}
else
{
lean_object* v_reuseFailAlloc_3126_; 
v_reuseFailAlloc_3126_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3126_, 0, v_a_3120_);
v___x_3125_ = v_reuseFailAlloc_3126_;
goto v_reusejp_3124_;
}
v_reusejp_3124_:
{
return v___x_3125_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg___boxed(lean_object* v_type_3161_, lean_object* v_k_3162_, lean_object* v_a_3163_, lean_object* v_a_3164_, lean_object* v_a_3165_, lean_object* v_a_3166_, lean_object* v_a_3167_){
_start:
{
lean_object* v_res_3168_; 
v_res_3168_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg(v_type_3161_, v_k_3162_, v_a_3163_, v_a_3164_, v_a_3165_, v_a_3166_);
lean_dec(v_a_3166_);
lean_dec_ref(v_a_3165_);
lean_dec(v_a_3164_);
lean_dec_ref(v_a_3163_);
return v_res_3168_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope(lean_object* v_00_u03b1_3169_, lean_object* v_type_3170_, lean_object* v_k_3171_, lean_object* v_a_3172_, lean_object* v_a_3173_, lean_object* v_a_3174_, lean_object* v_a_3175_){
_start:
{
lean_object* v___x_3177_; 
v___x_3177_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg(v_type_3170_, v_k_3171_, v_a_3172_, v_a_3173_, v_a_3174_, v_a_3175_);
return v___x_3177_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___boxed(lean_object* v_00_u03b1_3178_, lean_object* v_type_3179_, lean_object* v_k_3180_, lean_object* v_a_3181_, lean_object* v_a_3182_, lean_object* v_a_3183_, lean_object* v_a_3184_, lean_object* v_a_3185_){
_start:
{
lean_object* v_res_3186_; 
v_res_3186_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope(v_00_u03b1_3178_, v_type_3179_, v_k_3180_, v_a_3181_, v_a_3182_, v_a_3183_, v_a_3184_);
lean_dec(v_a_3184_);
lean_dec_ref(v_a_3183_);
lean_dec(v_a_3182_);
lean_dec_ref(v_a_3181_);
return v_res_3186_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_(lean_object* v_x_3187_, lean_object* v___y_3188_, lean_object* v___y_3189_){
_start:
{
lean_object* v___x_3191_; lean_object* v___x_3192_; 
v___x_3191_ = lean_box(0);
v___x_3192_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3192_, 0, v___x_3191_);
return v___x_3192_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2____boxed(lean_object* v_x_3193_, lean_object* v___y_3194_, lean_object* v___y_3195_, lean_object* v___y_3196_){
_start:
{
lean_object* v_res_3197_; 
v_res_3197_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_(v_x_3193_, v___y_3194_, v___y_3195_);
lean_dec(v___y_3195_);
lean_dec_ref(v___y_3194_);
lean_dec(v_x_3193_);
return v_res_3197_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_(){
_start:
{
lean_object* v___f_3211_; lean_object* v___x_3212_; lean_object* v___x_3213_; lean_object* v___x_3214_; uint8_t v___x_3215_; lean_object* v___x_3216_; uint8_t v___x_3217_; lean_object* v___x_3218_; 
v___f_3211_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_));
v___x_3212_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_));
v___x_3213_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_));
v___x_3214_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_));
v___x_3215_ = 0;
v___x_3216_ = lean_box(2);
v___x_3217_ = 0;
v___x_3218_ = l_Lean_registerTagAttribute(v___x_3212_, v___x_3213_, v___f_3211_, v___x_3214_, v___x_3215_, v___x_3216_, v___x_3217_);
return v___x_3218_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2____boxed(lean_object* v_a_3219_){
_start:
{
lean_object* v_res_3220_; 
v_res_3220_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_();
return v_res_3220_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg(lean_object* v_upperBound_3221_, lean_object* v_xs_3222_, lean_object* v_a_3223_, lean_object* v_b_3224_, lean_object* v___y_3225_, lean_object* v___y_3226_, lean_object* v___y_3227_, lean_object* v___y_3228_){
_start:
{
lean_object* v_a_3231_; uint8_t v___x_3235_; 
v___x_3235_ = lean_nat_dec_lt(v_a_3223_, v_upperBound_3221_);
if (v___x_3235_ == 0)
{
lean_object* v___x_3236_; 
lean_dec(v_a_3223_);
v___x_3236_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3236_, 0, v_b_3224_);
return v___x_3236_;
}
else
{
lean_object* v___x_3237_; lean_object* v___x_3238_; 
v___x_3237_ = lean_array_fget_borrowed(v_xs_3222_, v_a_3223_);
lean_inc(v___x_3237_);
v___x_3238_ = l_Lean_Meta_isTypeFormer(v___x_3237_, v___y_3225_, v___y_3226_, v___y_3227_, v___y_3228_);
if (lean_obj_tag(v___x_3238_) == 0)
{
lean_object* v_a_3239_; uint8_t v___x_3240_; 
v_a_3239_ = lean_ctor_get(v___x_3238_, 0);
lean_inc(v_a_3239_);
lean_dec_ref_known(v___x_3238_, 1);
v___x_3240_ = lean_unbox(v_a_3239_);
lean_dec(v_a_3239_);
if (v___x_3240_ == 0)
{
v_a_3231_ = v_b_3224_;
goto v___jp_3230_;
}
else
{
lean_object* v___x_3241_; lean_object* v___x_3242_; lean_object* v___x_3243_; 
v___x_3241_ = l_Lean_Expr_fvarId_x21(v___x_3237_);
lean_inc(v_a_3223_);
v___x_3242_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3242_, 0, v___x_3241_);
lean_ctor_set(v___x_3242_, 1, v_a_3223_);
v___x_3243_ = lean_array_push(v_b_3224_, v___x_3242_);
v_a_3231_ = v___x_3243_;
goto v___jp_3230_;
}
}
else
{
lean_object* v_a_3244_; lean_object* v___x_3246_; uint8_t v_isShared_3247_; uint8_t v_isSharedCheck_3251_; 
lean_dec_ref(v_b_3224_);
lean_dec(v_a_3223_);
v_a_3244_ = lean_ctor_get(v___x_3238_, 0);
v_isSharedCheck_3251_ = !lean_is_exclusive(v___x_3238_);
if (v_isSharedCheck_3251_ == 0)
{
v___x_3246_ = v___x_3238_;
v_isShared_3247_ = v_isSharedCheck_3251_;
goto v_resetjp_3245_;
}
else
{
lean_inc(v_a_3244_);
lean_dec(v___x_3238_);
v___x_3246_ = lean_box(0);
v_isShared_3247_ = v_isSharedCheck_3251_;
goto v_resetjp_3245_;
}
v_resetjp_3245_:
{
lean_object* v___x_3249_; 
if (v_isShared_3247_ == 0)
{
v___x_3249_ = v___x_3246_;
goto v_reusejp_3248_;
}
else
{
lean_object* v_reuseFailAlloc_3250_; 
v_reuseFailAlloc_3250_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3250_, 0, v_a_3244_);
v___x_3249_ = v_reuseFailAlloc_3250_;
goto v_reusejp_3248_;
}
v_reusejp_3248_:
{
return v___x_3249_;
}
}
}
}
v___jp_3230_:
{
lean_object* v___x_3232_; lean_object* v___x_3233_; 
v___x_3232_ = lean_unsigned_to_nat(1u);
v___x_3233_ = lean_nat_add(v_a_3223_, v___x_3232_);
lean_dec(v_a_3223_);
v_a_3223_ = v___x_3233_;
v_b_3224_ = v_a_3231_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg___boxed(lean_object* v_upperBound_3252_, lean_object* v_xs_3253_, lean_object* v_a_3254_, lean_object* v_b_3255_, lean_object* v___y_3256_, lean_object* v___y_3257_, lean_object* v___y_3258_, lean_object* v___y_3259_, lean_object* v___y_3260_){
_start:
{
lean_object* v_res_3261_; 
v_res_3261_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg(v_upperBound_3252_, v_xs_3253_, v_a_3254_, v_b_3255_, v___y_3256_, v___y_3257_, v___y_3258_, v___y_3259_);
lean_dec(v___y_3259_);
lean_dec_ref(v___y_3258_);
lean_dec(v___y_3257_);
lean_dec_ref(v___y_3256_);
lean_dec_ref(v_xs_3253_);
lean_dec(v_upperBound_3252_);
return v_res_3261_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0(lean_object* v_a_3262_, uint8_t v___x_3263_, lean_object* v_as_3264_, size_t v_sz_3265_, size_t v_i_3266_, lean_object* v_b_3267_, lean_object* v___y_3268_, lean_object* v___y_3269_, lean_object* v___y_3270_, lean_object* v___y_3271_){
_start:
{
uint8_t v___x_3273_; 
v___x_3273_ = lean_usize_dec_lt(v_i_3266_, v_sz_3265_);
if (v___x_3273_ == 0)
{
lean_object* v___x_3274_; 
lean_dec_ref(v_a_3262_);
v___x_3274_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3274_, 0, v_b_3267_);
return v___x_3274_;
}
else
{
lean_object* v_snd_3275_; lean_object* v_fst_3276_; lean_object* v___x_3278_; uint8_t v_isShared_3279_; uint8_t v_isSharedCheck_3340_; 
v_snd_3275_ = lean_ctor_get(v_b_3267_, 1);
v_fst_3276_ = lean_ctor_get(v_b_3267_, 0);
v_isSharedCheck_3340_ = !lean_is_exclusive(v_b_3267_);
if (v_isSharedCheck_3340_ == 0)
{
v___x_3278_ = v_b_3267_;
v_isShared_3279_ = v_isSharedCheck_3340_;
goto v_resetjp_3277_;
}
else
{
lean_inc(v_snd_3275_);
lean_inc(v_fst_3276_);
lean_dec(v_b_3267_);
v___x_3278_ = lean_box(0);
v_isShared_3279_ = v_isSharedCheck_3340_;
goto v_resetjp_3277_;
}
v_resetjp_3277_:
{
lean_object* v_fst_3280_; lean_object* v_snd_3281_; lean_object* v___x_3283_; uint8_t v_isShared_3284_; uint8_t v_isSharedCheck_3339_; 
v_fst_3280_ = lean_ctor_get(v_snd_3275_, 0);
v_snd_3281_ = lean_ctor_get(v_snd_3275_, 1);
v_isSharedCheck_3339_ = !lean_is_exclusive(v_snd_3275_);
if (v_isSharedCheck_3339_ == 0)
{
v___x_3283_ = v_snd_3275_;
v_isShared_3284_ = v_isSharedCheck_3339_;
goto v_resetjp_3282_;
}
else
{
lean_inc(v_snd_3281_);
lean_inc(v_fst_3280_);
lean_dec(v_snd_3275_);
v___x_3283_ = lean_box(0);
v_isShared_3284_ = v_isSharedCheck_3339_;
goto v_resetjp_3282_;
}
v_resetjp_3282_:
{
lean_object* v___x_3285_; lean_object* v_a_3286_; lean_object* v___x_3287_; lean_object* v___x_3288_; 
v___x_3285_ = lean_box(0);
v_a_3286_ = lean_array_uget_borrowed(v_as_3264_, v_i_3266_);
v___x_3287_ = l_Lean_Expr_fvarId_x21(v_a_3286_);
v___x_3288_ = l_Lean_FVarId_getDecl___redArg(v___x_3287_, v___y_3268_, v___y_3270_, v___y_3271_);
if (lean_obj_tag(v___x_3288_) == 0)
{
lean_object* v_a_3289_; lean_object* v___x_3290_; lean_object* v___x_3291_; lean_object* v___y_3293_; lean_object* v_____do__lift_3294_; lean_object* v___y_3306_; lean_object* v___y_3307_; lean_object* v___x_3319_; lean_object* v___x_3320_; lean_object* v___x_3321_; lean_object* v___y_3323_; 
v_a_3289_ = lean_ctor_get(v___x_3288_, 0);
lean_inc(v_a_3289_);
lean_dec_ref_known(v___x_3288_, 1);
v___x_3290_ = l_Lean_LocalDecl_userName(v_a_3289_);
v___x_3291_ = lean_array_push(v_fst_3280_, v___x_3290_);
v___x_3319_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__5));
v___x_3320_ = l_Lean_LocalDecl_type(v_a_3289_);
lean_dec(v_a_3289_);
v___x_3321_ = l_Lean_annotation_x3f(v___x_3319_, v___x_3320_);
if (lean_obj_tag(v___x_3321_) == 0)
{
uint8_t v___x_3325_; lean_object* v___x_3326_; lean_object* v___x_3327_; 
v___x_3325_ = 0;
v___x_3326_ = lean_box(v___x_3325_);
v___x_3327_ = lean_array_push(v_snd_3281_, v___x_3326_);
v___y_3323_ = v___x_3327_;
goto v___jp_3322_;
}
else
{
lean_object* v___x_3328_; lean_object* v___x_3329_; 
v___x_3328_ = lean_box(v___x_3273_);
v___x_3329_ = lean_array_push(v_snd_3281_, v___x_3328_);
if (v___x_3263_ == 0)
{
lean_object* v___x_3330_; 
lean_dec_ref_known(v___x_3321_, 1);
lean_dec_ref(v___x_3320_);
v___x_3330_ = lean_box(0);
v___y_3293_ = v___x_3329_;
v_____do__lift_3294_ = v___x_3330_;
goto v___jp_3292_;
}
else
{
v___y_3323_ = v___x_3329_;
goto v___jp_3322_;
}
}
v___jp_3292_:
{
lean_object* v___x_3295_; lean_object* v___x_3297_; 
v___x_3295_ = lean_array_push(v_fst_3276_, v_____do__lift_3294_);
if (v_isShared_3284_ == 0)
{
lean_ctor_set(v___x_3283_, 1, v___y_3293_);
lean_ctor_set(v___x_3283_, 0, v___x_3291_);
v___x_3297_ = v___x_3283_;
goto v_reusejp_3296_;
}
else
{
lean_object* v_reuseFailAlloc_3304_; 
v_reuseFailAlloc_3304_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3304_, 0, v___x_3291_);
lean_ctor_set(v_reuseFailAlloc_3304_, 1, v___y_3293_);
v___x_3297_ = v_reuseFailAlloc_3304_;
goto v_reusejp_3296_;
}
v_reusejp_3296_:
{
lean_object* v___x_3299_; 
if (v_isShared_3279_ == 0)
{
lean_ctor_set(v___x_3278_, 1, v___x_3297_);
lean_ctor_set(v___x_3278_, 0, v___x_3295_);
v___x_3299_ = v___x_3278_;
goto v_reusejp_3298_;
}
else
{
lean_object* v_reuseFailAlloc_3303_; 
v_reuseFailAlloc_3303_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3303_, 0, v___x_3295_);
lean_ctor_set(v_reuseFailAlloc_3303_, 1, v___x_3297_);
v___x_3299_ = v_reuseFailAlloc_3303_;
goto v_reusejp_3298_;
}
v_reusejp_3298_:
{
size_t v___x_3300_; size_t v___x_3301_; 
v___x_3300_ = ((size_t)1ULL);
v___x_3301_ = lean_usize_add(v_i_3266_, v___x_3300_);
v_i_3266_ = v___x_3301_;
v_b_3267_ = v___x_3299_;
goto _start;
}
}
}
v___jp_3305_:
{
uint8_t v___x_3308_; lean_object* v___x_3309_; 
v___x_3308_ = 0;
lean_inc_ref(v_a_3262_);
v___x_3309_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_a_3262_, v___y_3307_, v___x_3308_, v___x_3285_, v___y_3268_, v___y_3269_, v___y_3270_, v___y_3271_);
if (lean_obj_tag(v___x_3309_) == 0)
{
lean_object* v_a_3310_; 
v_a_3310_ = lean_ctor_get(v___x_3309_, 0);
lean_inc(v_a_3310_);
lean_dec_ref_known(v___x_3309_, 1);
v___y_3293_ = v___y_3306_;
v_____do__lift_3294_ = v_a_3310_;
goto v___jp_3292_;
}
else
{
lean_object* v_a_3311_; lean_object* v___x_3313_; uint8_t v_isShared_3314_; uint8_t v_isSharedCheck_3318_; 
lean_dec_ref(v___y_3306_);
lean_dec_ref(v___x_3291_);
lean_del_object(v___x_3283_);
lean_del_object(v___x_3278_);
lean_dec(v_fst_3276_);
lean_dec_ref(v_a_3262_);
v_a_3311_ = lean_ctor_get(v___x_3309_, 0);
v_isSharedCheck_3318_ = !lean_is_exclusive(v___x_3309_);
if (v_isSharedCheck_3318_ == 0)
{
v___x_3313_ = v___x_3309_;
v_isShared_3314_ = v_isSharedCheck_3318_;
goto v_resetjp_3312_;
}
else
{
lean_inc(v_a_3311_);
lean_dec(v___x_3309_);
v___x_3313_ = lean_box(0);
v_isShared_3314_ = v_isSharedCheck_3318_;
goto v_resetjp_3312_;
}
v_resetjp_3312_:
{
lean_object* v___x_3316_; 
if (v_isShared_3314_ == 0)
{
v___x_3316_ = v___x_3313_;
goto v_reusejp_3315_;
}
else
{
lean_object* v_reuseFailAlloc_3317_; 
v_reuseFailAlloc_3317_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3317_, 0, v_a_3311_);
v___x_3316_ = v_reuseFailAlloc_3317_;
goto v_reusejp_3315_;
}
v_reusejp_3315_:
{
return v___x_3316_;
}
}
}
}
v___jp_3322_:
{
if (lean_obj_tag(v___x_3321_) == 0)
{
v___y_3306_ = v___y_3323_;
v___y_3307_ = v___x_3320_;
goto v___jp_3305_;
}
else
{
lean_object* v_val_3324_; 
lean_dec_ref(v___x_3320_);
v_val_3324_ = lean_ctor_get(v___x_3321_, 0);
lean_inc(v_val_3324_);
lean_dec_ref_known(v___x_3321_, 1);
v___y_3306_ = v___y_3323_;
v___y_3307_ = v_val_3324_;
goto v___jp_3305_;
}
}
}
else
{
lean_object* v_a_3331_; lean_object* v___x_3333_; uint8_t v_isShared_3334_; uint8_t v_isSharedCheck_3338_; 
lean_del_object(v___x_3283_);
lean_dec(v_snd_3281_);
lean_dec(v_fst_3280_);
lean_del_object(v___x_3278_);
lean_dec(v_fst_3276_);
lean_dec_ref(v_a_3262_);
v_a_3331_ = lean_ctor_get(v___x_3288_, 0);
v_isSharedCheck_3338_ = !lean_is_exclusive(v___x_3288_);
if (v_isSharedCheck_3338_ == 0)
{
v___x_3333_ = v___x_3288_;
v_isShared_3334_ = v_isSharedCheck_3338_;
goto v_resetjp_3332_;
}
else
{
lean_inc(v_a_3331_);
lean_dec(v___x_3288_);
v___x_3333_ = lean_box(0);
v_isShared_3334_ = v_isSharedCheck_3338_;
goto v_resetjp_3332_;
}
v_resetjp_3332_:
{
lean_object* v___x_3336_; 
if (v_isShared_3334_ == 0)
{
v___x_3336_ = v___x_3333_;
goto v_reusejp_3335_;
}
else
{
lean_object* v_reuseFailAlloc_3337_; 
v_reuseFailAlloc_3337_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3337_, 0, v_a_3331_);
v___x_3336_ = v_reuseFailAlloc_3337_;
goto v_reusejp_3335_;
}
v_reusejp_3335_:
{
return v___x_3336_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0___boxed(lean_object* v_a_3341_, lean_object* v___x_3342_, lean_object* v_as_3343_, lean_object* v_sz_3344_, lean_object* v_i_3345_, lean_object* v_b_3346_, lean_object* v___y_3347_, lean_object* v___y_3348_, lean_object* v___y_3349_, lean_object* v___y_3350_, lean_object* v___y_3351_){
_start:
{
uint8_t v___x_4266__boxed_3352_; size_t v_sz_boxed_3353_; size_t v_i_boxed_3354_; lean_object* v_res_3355_; 
v___x_4266__boxed_3352_ = lean_unbox(v___x_3342_);
v_sz_boxed_3353_ = lean_unbox_usize(v_sz_3344_);
lean_dec(v_sz_3344_);
v_i_boxed_3354_ = lean_unbox_usize(v_i_3345_);
lean_dec(v_i_3345_);
v_res_3355_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0(v_a_3341_, v___x_4266__boxed_3352_, v_as_3343_, v_sz_boxed_3353_, v_i_boxed_3354_, v_b_3346_, v___y_3347_, v___y_3348_, v___y_3349_, v___y_3350_);
lean_dec(v___y_3350_);
lean_dec_ref(v___y_3349_);
lean_dec(v___y_3348_);
lean_dec_ref(v___y_3347_);
lean_dec_ref(v_as_3343_);
return v_res_3355_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0(uint8_t v___x_3361_, lean_object* v_xs_3362_, lean_object* v_body_3363_, lean_object* v___y_3364_, lean_object* v___y_3365_, lean_object* v___y_3366_, lean_object* v___y_3367_){
_start:
{
lean_object* v___x_3369_; lean_object* v___x_3370_; lean_object* v___x_3371_; lean_object* v___x_3372_; 
v___x_3369_ = lean_array_get_size(v_xs_3362_);
v___x_3370_ = lean_unsigned_to_nat(0u);
v___x_3371_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeLayout___closed__0));
v___x_3372_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg(v___x_3369_, v_xs_3362_, v___x_3370_, v___x_3371_, v___y_3364_, v___y_3365_, v___y_3366_, v___y_3367_);
if (lean_obj_tag(v___x_3372_) == 0)
{
lean_object* v_a_3373_; lean_object* v___x_3374_; lean_object* v___x_3375_; size_t v_sz_3376_; size_t v___x_3377_; lean_object* v___x_3378_; 
v_a_3373_ = lean_ctor_get(v___x_3372_, 0);
lean_inc_n(v_a_3373_, 2);
lean_dec_ref_known(v___x_3372_, 1);
v___x_3374_ = lean_box(0);
v___x_3375_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___closed__1));
v_sz_3376_ = lean_array_size(v_xs_3362_);
v___x_3377_ = ((size_t)0ULL);
v___x_3378_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__0(v_a_3373_, v___x_3361_, v_xs_3362_, v_sz_3376_, v___x_3377_, v___x_3375_, v___y_3364_, v___y_3365_, v___y_3366_, v___y_3367_);
if (lean_obj_tag(v___x_3378_) == 0)
{
lean_object* v_a_3379_; lean_object* v_snd_3380_; lean_object* v_fst_3381_; lean_object* v_fst_3382_; lean_object* v_snd_3383_; uint8_t v___x_3384_; lean_object* v___x_3385_; 
v_a_3379_ = lean_ctor_get(v___x_3378_, 0);
lean_inc(v_a_3379_);
lean_dec_ref_known(v___x_3378_, 1);
v_snd_3380_ = lean_ctor_get(v_a_3379_, 1);
lean_inc(v_snd_3380_);
v_fst_3381_ = lean_ctor_get(v_a_3379_, 0);
lean_inc(v_fst_3381_);
lean_dec(v_a_3379_);
v_fst_3382_ = lean_ctor_get(v_snd_3380_, 0);
lean_inc(v_fst_3382_);
v_snd_3383_ = lean_ctor_get(v_snd_3380_, 1);
lean_inc(v_snd_3383_);
lean_dec(v_snd_3380_);
v___x_3384_ = 0;
v___x_3385_ = l_Lean_Compiler_LCNF_Uniqueness_readType(v_a_3373_, v_body_3363_, v___x_3384_, v___x_3374_, v___y_3364_, v___y_3365_, v___y_3366_, v___y_3367_);
if (lean_obj_tag(v___x_3385_) == 0)
{
lean_object* v_a_3386_; lean_object* v___x_3388_; uint8_t v_isShared_3389_; uint8_t v_isSharedCheck_3395_; 
v_a_3386_ = lean_ctor_get(v___x_3385_, 0);
v_isSharedCheck_3395_ = !lean_is_exclusive(v___x_3385_);
if (v_isSharedCheck_3395_ == 0)
{
v___x_3388_ = v___x_3385_;
v_isShared_3389_ = v_isSharedCheck_3395_;
goto v_resetjp_3387_;
}
else
{
lean_inc(v_a_3386_);
lean_dec(v___x_3385_);
v___x_3388_ = lean_box(0);
v_isShared_3389_ = v_isSharedCheck_3395_;
goto v_resetjp_3387_;
}
v_resetjp_3387_:
{
lean_object* v___x_3390_; lean_object* v___x_3391_; lean_object* v___x_3393_; 
v___x_3390_ = lean_alloc_ctor(0, 4, 1);
lean_ctor_set(v___x_3390_, 0, v_fst_3381_);
lean_ctor_set(v___x_3390_, 1, v_fst_3382_);
lean_ctor_set(v___x_3390_, 2, v_snd_3383_);
lean_ctor_set(v___x_3390_, 3, v_a_3386_);
lean_ctor_set_uint8(v___x_3390_, sizeof(void*)*4, v___x_3361_);
v___x_3391_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3391_, 0, v___x_3390_);
if (v_isShared_3389_ == 0)
{
lean_ctor_set(v___x_3388_, 0, v___x_3391_);
v___x_3393_ = v___x_3388_;
goto v_reusejp_3392_;
}
else
{
lean_object* v_reuseFailAlloc_3394_; 
v_reuseFailAlloc_3394_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3394_, 0, v___x_3391_);
v___x_3393_ = v_reuseFailAlloc_3394_;
goto v_reusejp_3392_;
}
v_reusejp_3392_:
{
return v___x_3393_;
}
}
}
else
{
lean_object* v_a_3396_; lean_object* v___x_3398_; uint8_t v_isShared_3399_; uint8_t v_isSharedCheck_3403_; 
lean_dec(v_snd_3383_);
lean_dec(v_fst_3382_);
lean_dec(v_fst_3381_);
v_a_3396_ = lean_ctor_get(v___x_3385_, 0);
v_isSharedCheck_3403_ = !lean_is_exclusive(v___x_3385_);
if (v_isSharedCheck_3403_ == 0)
{
v___x_3398_ = v___x_3385_;
v_isShared_3399_ = v_isSharedCheck_3403_;
goto v_resetjp_3397_;
}
else
{
lean_inc(v_a_3396_);
lean_dec(v___x_3385_);
v___x_3398_ = lean_box(0);
v_isShared_3399_ = v_isSharedCheck_3403_;
goto v_resetjp_3397_;
}
v_resetjp_3397_:
{
lean_object* v___x_3401_; 
if (v_isShared_3399_ == 0)
{
v___x_3401_ = v___x_3398_;
goto v_reusejp_3400_;
}
else
{
lean_object* v_reuseFailAlloc_3402_; 
v_reuseFailAlloc_3402_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3402_, 0, v_a_3396_);
v___x_3401_ = v_reuseFailAlloc_3402_;
goto v_reusejp_3400_;
}
v_reusejp_3400_:
{
return v___x_3401_;
}
}
}
}
else
{
lean_object* v_a_3404_; lean_object* v___x_3406_; uint8_t v_isShared_3407_; uint8_t v_isSharedCheck_3411_; 
lean_dec(v_a_3373_);
lean_dec_ref(v_body_3363_);
v_a_3404_ = lean_ctor_get(v___x_3378_, 0);
v_isSharedCheck_3411_ = !lean_is_exclusive(v___x_3378_);
if (v_isSharedCheck_3411_ == 0)
{
v___x_3406_ = v___x_3378_;
v_isShared_3407_ = v_isSharedCheck_3411_;
goto v_resetjp_3405_;
}
else
{
lean_inc(v_a_3404_);
lean_dec(v___x_3378_);
v___x_3406_ = lean_box(0);
v_isShared_3407_ = v_isSharedCheck_3411_;
goto v_resetjp_3405_;
}
v_resetjp_3405_:
{
lean_object* v___x_3409_; 
if (v_isShared_3407_ == 0)
{
v___x_3409_ = v___x_3406_;
goto v_reusejp_3408_;
}
else
{
lean_object* v_reuseFailAlloc_3410_; 
v_reuseFailAlloc_3410_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3410_, 0, v_a_3404_);
v___x_3409_ = v_reuseFailAlloc_3410_;
goto v_reusejp_3408_;
}
v_reusejp_3408_:
{
return v___x_3409_;
}
}
}
}
else
{
lean_object* v_a_3412_; lean_object* v___x_3414_; uint8_t v_isShared_3415_; uint8_t v_isSharedCheck_3419_; 
lean_dec_ref(v_body_3363_);
v_a_3412_ = lean_ctor_get(v___x_3372_, 0);
v_isSharedCheck_3419_ = !lean_is_exclusive(v___x_3372_);
if (v_isSharedCheck_3419_ == 0)
{
v___x_3414_ = v___x_3372_;
v_isShared_3415_ = v_isSharedCheck_3419_;
goto v_resetjp_3413_;
}
else
{
lean_inc(v_a_3412_);
lean_dec(v___x_3372_);
v___x_3414_ = lean_box(0);
v_isShared_3415_ = v_isSharedCheck_3419_;
goto v_resetjp_3413_;
}
v_resetjp_3413_:
{
lean_object* v___x_3417_; 
if (v_isShared_3415_ == 0)
{
v___x_3417_ = v___x_3414_;
goto v_reusejp_3416_;
}
else
{
lean_object* v_reuseFailAlloc_3418_; 
v_reuseFailAlloc_3418_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3418_, 0, v_a_3412_);
v___x_3417_ = v_reuseFailAlloc_3418_;
goto v_reusejp_3416_;
}
v_reusejp_3416_:
{
return v___x_3417_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___boxed(lean_object* v___x_3420_, lean_object* v_xs_3421_, lean_object* v_body_3422_, lean_object* v___y_3423_, lean_object* v___y_3424_, lean_object* v___y_3425_, lean_object* v___y_3426_, lean_object* v___y_3427_){
_start:
{
uint8_t v___x_4428__boxed_3428_; lean_object* v_res_3429_; 
v___x_4428__boxed_3428_ = lean_unbox(v___x_3420_);
v_res_3429_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0(v___x_4428__boxed_3428_, v_xs_3421_, v_body_3422_, v___y_3423_, v___y_3424_, v___y_3425_, v___y_3426_);
lean_dec(v___y_3426_);
lean_dec_ref(v___y_3425_);
lean_dec(v___y_3424_);
lean_dec_ref(v___y_3423_);
lean_dec_ref(v_xs_3421_);
return v_res_3429_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract(lean_object* v_declName_3430_, lean_object* v_a_3431_, lean_object* v_a_3432_, lean_object* v_a_3433_, lean_object* v_a_3434_){
_start:
{
lean_object* v___x_3436_; lean_object* v_env_3437_; uint8_t v___x_3438_; lean_object* v___x_3439_; 
v___x_3436_ = lean_st_ref_get(v_a_3434_);
v_env_3437_ = lean_ctor_get(v___x_3436_, 0);
lean_inc_ref(v_env_3437_);
lean_dec(v___x_3436_);
v___x_3438_ = 0;
lean_inc(v_declName_3430_);
v___x_3439_ = l_Lean_Environment_find_x3f(v_env_3437_, v_declName_3430_, v___x_3438_);
if (lean_obj_tag(v___x_3439_) == 1)
{
lean_object* v_val_3440_; lean_object* v___x_3441_; lean_object* v_env_3442_; lean_object* v___x_3443_; uint8_t v___x_3444_; lean_object* v___x_3445_; lean_object* v___f_3446_; lean_object* v___x_3447_; lean_object* v_env_3448_; lean_object* v___x_3449_; lean_object* v___x_3450_; 
v_val_3440_ = lean_ctor_get(v___x_3439_, 0);
lean_inc(v_val_3440_);
lean_dec_ref_known(v___x_3439_, 1);
v___x_3441_ = lean_st_ref_get(v_a_3434_);
v_env_3442_ = lean_ctor_get(v___x_3441_, 0);
lean_inc_ref(v_env_3442_);
lean_dec(v___x_3441_);
v___x_3443_ = l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr;
v___x_3444_ = l_Lean_TagAttribute_hasTag(v___x_3443_, v_env_3442_, v_declName_3430_);
v___x_3445_ = lean_box(v___x_3444_);
v___f_3446_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___lam__0___boxed), 8, 1);
lean_closure_set(v___f_3446_, 0, v___x_3445_);
v___x_3447_ = lean_st_ref_get(v_a_3434_);
v_env_3448_ = lean_ctor_get(v___x_3447_, 0);
lean_inc_ref(v_env_3448_);
lean_dec(v___x_3447_);
v___x_3449_ = l_Lean_markedType(v_env_3448_, v_val_3440_);
lean_dec(v_val_3440_);
v___x_3450_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_contractTelescope___redArg(v___x_3449_, v___f_3446_, v_a_3431_, v_a_3432_, v_a_3433_, v_a_3434_);
return v___x_3450_;
}
else
{
lean_object* v___x_3451_; lean_object* v___x_3452_; 
lean_dec(v___x_3439_);
lean_dec(v_declName_3430_);
v___x_3451_ = lean_box(0);
v___x_3452_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3452_, 0, v___x_3451_);
return v___x_3452_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___boxed(lean_object* v_declName_3453_, lean_object* v_a_3454_, lean_object* v_a_3455_, lean_object* v_a_3456_, lean_object* v_a_3457_, lean_object* v_a_3458_){
_start:
{
lean_object* v_res_3459_; 
v_res_3459_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract(v_declName_3453_, v_a_3454_, v_a_3455_, v_a_3456_, v_a_3457_);
lean_dec(v_a_3457_);
lean_dec_ref(v_a_3456_);
lean_dec(v_a_3455_);
lean_dec_ref(v_a_3454_);
return v_res_3459_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1(lean_object* v_upperBound_3460_, lean_object* v_xs_3461_, lean_object* v_inst_3462_, lean_object* v_R_3463_, lean_object* v_a_3464_, lean_object* v_b_3465_, lean_object* v_c_3466_, lean_object* v___y_3467_, lean_object* v___y_3468_, lean_object* v___y_3469_, lean_object* v___y_3470_){
_start:
{
lean_object* v___x_3472_; 
v___x_3472_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___redArg(v_upperBound_3460_, v_xs_3461_, v_a_3464_, v_b_3465_, v___y_3467_, v___y_3468_, v___y_3469_, v___y_3470_);
return v___x_3472_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1___boxed(lean_object* v_upperBound_3473_, lean_object* v_xs_3474_, lean_object* v_inst_3475_, lean_object* v_R_3476_, lean_object* v_a_3477_, lean_object* v_b_3478_, lean_object* v_c_3479_, lean_object* v___y_3480_, lean_object* v___y_3481_, lean_object* v___y_3482_, lean_object* v___y_3483_, lean_object* v___y_3484_){
_start:
{
lean_object* v_res_3485_; 
v_res_3485_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract_spec__1(v_upperBound_3473_, v_xs_3474_, v_inst_3475_, v_R_3476_, v_a_3477_, v_b_3478_, v_c_3479_, v___y_3480_, v___y_3481_, v___y_3482_, v___y_3483_);
lean_dec(v___y_3483_);
lean_dec_ref(v___y_3482_);
lean_dec(v___y_3481_);
lean_dec_ref(v___y_3480_);
lean_dec_ref(v_xs_3474_);
lean_dec(v_upperBound_3473_);
return v_res_3485_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr(uint8_t v_m_3492_){
_start:
{
lean_object* v___x_3493_; lean_object* v___x_3494_; 
v___x_3493_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___closed__1));
v___x_3494_ = lean_alloc_ctor(2, 1, 1);
lean_ctor_set(v___x_3494_, 0, v___x_3493_);
lean_ctor_set_uint8(v___x_3494_, sizeof(void*)*1, v_m_3492_);
return v___x_3494_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr___boxed(lean_object* v_m_3495_){
_start:
{
uint8_t v_m_boxed_3496_; lean_object* v_res_3497_; 
v_m_boxed_3496_ = lean_unbox(v_m_3495_);
v_res_3497_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr(v_m_boxed_3496_);
return v_res_3497_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1(size_t v_sz_3498_, size_t v_i_3499_, lean_object* v_bs_3500_){
_start:
{
uint8_t v___x_3501_; 
v___x_3501_ = lean_usize_dec_lt(v_i_3499_, v_sz_3498_);
if (v___x_3501_ == 0)
{
return v_bs_3500_;
}
else
{
lean_object* v___x_3502_; lean_object* v_bs_x27_3503_; lean_object* v___x_3504_; size_t v___x_3505_; size_t v___x_3506_; lean_object* v___x_3507_; 
v___x_3502_ = lean_unsigned_to_nat(0u);
v_bs_x27_3503_ = lean_array_uset(v_bs_3500_, v_i_3499_, v___x_3502_);
v___x_3504_ = lean_box(0);
v___x_3505_ = ((size_t)1ULL);
v___x_3506_ = lean_usize_add(v_i_3499_, v___x_3505_);
v___x_3507_ = lean_array_uset(v_bs_x27_3503_, v_i_3499_, v___x_3504_);
v_i_3499_ = v___x_3506_;
v_bs_3500_ = v___x_3507_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1___boxed(lean_object* v_sz_3509_, lean_object* v_i_3510_, lean_object* v_bs_3511_){
_start:
{
size_t v_sz_boxed_3512_; size_t v_i_boxed_3513_; lean_object* v_res_3514_; 
v_sz_boxed_3512_ = lean_unbox_usize(v_sz_3509_);
lean_dec(v_sz_3509_);
v_i_boxed_3513_ = lean_unbox_usize(v_i_3510_);
lean_dec(v_i_3510_);
v_res_3514_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1(v_sz_boxed_3512_, v_i_boxed_3513_, v_bs_3511_);
return v_res_3514_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0(lean_object* v_a_3515_, lean_object* v_as_3516_, size_t v_i_3517_, size_t v_stop_3518_){
_start:
{
uint8_t v___x_3519_; 
v___x_3519_ = lean_usize_dec_eq(v_i_3517_, v_stop_3518_);
if (v___x_3519_ == 0)
{
lean_object* v___x_3520_; uint8_t v___x_3521_; 
v___x_3520_ = lean_array_uget_borrowed(v_as_3516_, v_i_3517_);
v___x_3521_ = lean_nat_dec_eq(v_a_3515_, v___x_3520_);
if (v___x_3521_ == 0)
{
size_t v___x_3522_; size_t v___x_3523_; 
v___x_3522_ = ((size_t)1ULL);
v___x_3523_ = lean_usize_add(v_i_3517_, v___x_3522_);
v_i_3517_ = v___x_3523_;
goto _start;
}
else
{
return v___x_3521_;
}
}
else
{
uint8_t v___x_3525_; 
v___x_3525_ = 0;
return v___x_3525_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0___boxed(lean_object* v_a_3526_, lean_object* v_as_3527_, lean_object* v_i_3528_, lean_object* v_stop_3529_){
_start:
{
size_t v_i_boxed_3530_; size_t v_stop_boxed_3531_; uint8_t v_res_3532_; lean_object* v_r_3533_; 
v_i_boxed_3530_ = lean_unbox_usize(v_i_3528_);
lean_dec(v_i_3528_);
v_stop_boxed_3531_ = lean_unbox_usize(v_stop_3529_);
lean_dec(v_stop_3529_);
v_res_3532_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0(v_a_3526_, v_as_3527_, v_i_boxed_3530_, v_stop_boxed_3531_);
lean_dec_ref(v_as_3527_);
lean_dec(v_a_3526_);
v_r_3533_ = lean_box(v_res_3532_);
return v_r_3533_;
}
}
LEAN_EXPORT uint8_t l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0(lean_object* v_as_3534_, lean_object* v_a_3535_){
_start:
{
lean_object* v___x_3536_; lean_object* v___x_3537_; uint8_t v___x_3538_; 
v___x_3536_ = lean_unsigned_to_nat(0u);
v___x_3537_ = lean_array_get_size(v_as_3534_);
v___x_3538_ = lean_nat_dec_lt(v___x_3536_, v___x_3537_);
if (v___x_3538_ == 0)
{
return v___x_3538_;
}
else
{
size_t v___x_3539_; size_t v___x_3540_; uint8_t v___x_3541_; 
v___x_3539_ = ((size_t)0ULL);
v___x_3540_ = lean_usize_of_nat(v___x_3537_);
v___x_3541_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0_spec__0(v_a_3535_, v_as_3534_, v___x_3539_, v___x_3540_);
return v___x_3541_;
}
}
}
LEAN_EXPORT lean_object* l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0___boxed(lean_object* v_as_3542_, lean_object* v_a_3543_){
_start:
{
uint8_t v_res_3544_; lean_object* v_r_3545_; 
v_res_3544_ = l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0(v_as_3542_, v_a_3543_);
lean_dec(v_a_3543_);
lean_dec_ref(v_as_3542_);
v_r_3545_ = lean_box(v_res_3544_);
return v_r_3545_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg(lean_object* v_borrowed_3546_, size_t v_sz_3547_, size_t v_i_3548_, lean_object* v_bs_3549_){
_start:
{
uint8_t v___x_3550_; 
v___x_3550_ = lean_usize_dec_lt(v_i_3548_, v_sz_3547_);
if (v___x_3550_ == 0)
{
return v_bs_3549_;
}
else
{
lean_object* v___x_3551_; lean_object* v_bs_x27_3552_; lean_object* v___x_3553_; uint8_t v___x_3554_; size_t v___x_3555_; size_t v___x_3556_; lean_object* v___x_3557_; lean_object* v___x_3558_; 
v___x_3551_ = lean_unsigned_to_nat(0u);
v_bs_x27_3552_ = lean_array_uset(v_bs_3549_, v_i_3548_, v___x_3551_);
v___x_3553_ = lean_usize_to_nat(v_i_3548_);
v___x_3554_ = l_Array_contains___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__0(v_borrowed_3546_, v___x_3553_);
lean_dec(v___x_3553_);
v___x_3555_ = ((size_t)1ULL);
v___x_3556_ = lean_usize_add(v_i_3548_, v___x_3555_);
v___x_3557_ = lean_box(v___x_3554_);
v___x_3558_ = lean_array_uset(v_bs_x27_3552_, v_i_3548_, v___x_3557_);
v_i_3548_ = v___x_3556_;
v_bs_3549_ = v___x_3558_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg___boxed(lean_object* v_borrowed_3560_, lean_object* v_sz_3561_, lean_object* v_i_3562_, lean_object* v_bs_3563_){
_start:
{
size_t v_sz_boxed_3564_; size_t v_i_boxed_3565_; lean_object* v_res_3566_; 
v_sz_boxed_3564_ = lean_unbox_usize(v_sz_3561_);
lean_dec(v_sz_3561_);
v_i_boxed_3565_ = lean_unbox_usize(v_i_3562_);
lean_dec(v_i_3562_);
v_res_3566_ = l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg(v_borrowed_3560_, v_sz_boxed_3564_, v_i_boxed_3565_, v_bs_3563_);
lean_dec_ref(v_borrowed_3560_);
return v_res_3566_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim(lean_object* v_params_3567_, lean_object* v_result_3568_, lean_object* v_borrowed_3569_){
_start:
{
size_t v_sz_3570_; size_t v___x_3571_; lean_object* v___x_3572_; lean_object* v___x_3573_; uint8_t v___x_3574_; lean_object* v___x_3575_; 
v_sz_3570_ = lean_array_size(v_params_3567_);
v___x_3571_ = ((size_t)0ULL);
lean_inc_ref_n(v_params_3567_, 2);
v___x_3572_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__1(v_sz_3570_, v___x_3571_, v_params_3567_);
v___x_3573_ = l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg(v_borrowed_3569_, v_sz_3570_, v___x_3571_, v_params_3567_);
v___x_3574_ = 1;
v___x_3575_ = lean_alloc_ctor(0, 4, 1);
lean_ctor_set(v___x_3575_, 0, v_params_3567_);
lean_ctor_set(v___x_3575_, 1, v___x_3572_);
lean_ctor_set(v___x_3575_, 2, v___x_3573_);
lean_ctor_set(v___x_3575_, 3, v_result_3568_);
lean_ctor_set_uint8(v___x_3575_, sizeof(void*)*4, v___x_3574_);
return v___x_3575_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim___boxed(lean_object* v_params_3576_, lean_object* v_result_3577_, lean_object* v_borrowed_3578_){
_start:
{
lean_object* v_res_3579_; 
v_res_3579_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim(v_params_3576_, v_result_3577_, v_borrowed_3578_);
lean_dec_ref(v_borrowed_3578_);
return v_res_3579_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2(lean_object* v_borrowed_3580_, lean_object* v_as_3581_, size_t v_sz_3582_, size_t v_i_3583_, lean_object* v_bs_3584_){
_start:
{
lean_object* v___x_3585_; 
v___x_3585_ = l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___redArg(v_borrowed_3580_, v_sz_3582_, v_i_3583_, v_bs_3584_);
return v___x_3585_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2___boxed(lean_object* v_borrowed_3586_, lean_object* v_as_3587_, lean_object* v_sz_3588_, lean_object* v_i_3589_, lean_object* v_bs_3590_){
_start:
{
size_t v_sz_boxed_3591_; size_t v_i_boxed_3592_; lean_object* v_res_3593_; 
v_sz_boxed_3591_ = lean_unbox_usize(v_sz_3588_);
lean_dec(v_sz_3588_);
v_i_boxed_3592_ = lean_unbox_usize(v_i_3589_);
lean_dec(v_i_3589_);
v_res_3593_ = l___private_Init_Data_Array_Basic_0__Array_mapFinIdxMUnsafe_map___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim_spec__2(v_borrowed_3586_, v_as_3587_, v_sz_boxed_3591_, v_i_boxed_3592_, v_bs_3590_);
lean_dec_ref(v_as_3587_);
lean_dec_ref(v_borrowed_3586_);
return v_res_3593_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3(void){
_start:
{
uint8_t v___x_3599_; lean_object* v___x_3600_; 
v___x_3599_ = 0;
v___x_3600_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_arr(v___x_3599_);
return v___x_3600_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4(void){
_start:
{
lean_object* v___x_3601_; lean_object* v___x_3602_; lean_object* v___x_3603_; lean_object* v___x_3604_; lean_object* v___x_3605_; lean_object* v___x_3606_; lean_object* v___x_3607_; lean_object* v___x_3608_; 
v___x_3601_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__3);
v___x_3602_ = lean_box(0);
v___x_3603_ = lean_unsigned_to_nat(4u);
v___x_3604_ = lean_mk_empty_array_with_capacity(v___x_3603_);
v___x_3605_ = lean_array_push(v___x_3604_, v___x_3602_);
v___x_3606_ = lean_array_push(v___x_3605_, v___x_3602_);
v___x_3607_ = lean_array_push(v___x_3606_, v___x_3601_);
v___x_3608_ = lean_array_push(v___x_3607_, v___x_3602_);
return v___x_3608_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7(void){
_start:
{
lean_object* v___x_3616_; lean_object* v___x_3617_; lean_object* v___x_3618_; lean_object* v___x_3619_; 
v___x_3616_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__6));
v___x_3617_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__5));
v___x_3618_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__4);
v___x_3619_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_prim(v___x_3618_, v___x_3617_, v___x_3616_);
return v___x_3619_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8(void){
_start:
{
lean_object* v___x_3620_; lean_object* v___x_3621_; lean_object* v___x_3622_; 
v___x_3620_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7);
v___x_3621_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__2));
v___x_3622_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3622_, 0, v___x_3621_);
lean_ctor_set(v___x_3622_, 1, v___x_3620_);
return v___x_3622_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11(void){
_start:
{
lean_object* v___x_3627_; lean_object* v___x_3628_; lean_object* v___x_3629_; 
v___x_3627_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__7);
v___x_3628_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__10));
v___x_3629_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3629_, 0, v___x_3628_);
lean_ctor_set(v___x_3629_, 1, v___x_3627_);
return v___x_3629_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12(void){
_start:
{
lean_object* v___x_3630_; lean_object* v___x_3631_; lean_object* v___x_3632_; 
v___x_3630_ = lean_box(0);
v___x_3631_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__11);
v___x_3632_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_3632_, 0, v___x_3631_);
lean_ctor_set(v___x_3632_, 1, v___x_3630_);
return v___x_3632_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13(void){
_start:
{
lean_object* v___x_3633_; lean_object* v___x_3634_; lean_object* v___x_3635_; 
v___x_3633_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__12);
v___x_3634_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__8);
v___x_3635_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_3635_, 0, v___x_3634_);
lean_ctor_set(v___x_3635_, 1, v___x_3633_);
return v___x_3635_;
}
}
static lean_object* _init_l_Lean_Compiler_LCNF_Uniqueness_primTable(void){
_start:
{
lean_object* v___x_3636_; 
v___x_3636_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13, &l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13_once, _init_l_Lean_Compiler_LCNF_Uniqueness_primTable___closed__13);
return v___x_3636_;
}
}
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg(lean_object* v_x_3637_, lean_object* v_x_3638_){
_start:
{
if (lean_obj_tag(v_x_3638_) == 0)
{
lean_object* v___x_3639_; 
v___x_3639_ = lean_box(0);
return v___x_3639_;
}
else
{
lean_object* v_head_3640_; lean_object* v_tail_3641_; lean_object* v_fst_3642_; lean_object* v_snd_3643_; uint8_t v___x_3644_; 
v_head_3640_ = lean_ctor_get(v_x_3638_, 0);
v_tail_3641_ = lean_ctor_get(v_x_3638_, 1);
v_fst_3642_ = lean_ctor_get(v_head_3640_, 0);
v_snd_3643_ = lean_ctor_get(v_head_3640_, 1);
v___x_3644_ = lean_name_eq(v_x_3637_, v_fst_3642_);
if (v___x_3644_ == 0)
{
v_x_3638_ = v_tail_3641_;
goto _start;
}
else
{
lean_object* v___x_3646_; 
lean_inc(v_snd_3643_);
v___x_3646_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3646_, 0, v_snd_3643_);
return v___x_3646_;
}
}
}
}
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg___boxed(lean_object* v_x_3647_, lean_object* v_x_3648_){
_start:
{
lean_object* v_res_3649_; 
v_res_3649_ = l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg(v_x_3647_, v_x_3648_);
lean_dec(v_x_3648_);
lean_dec(v_x_3647_);
return v_res_3649_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f(lean_object* v_declName_3650_){
_start:
{
lean_object* v___x_3651_; lean_object* v___x_3652_; 
v___x_3651_ = l_Lean_Compiler_LCNF_Uniqueness_primTable;
v___x_3652_ = l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg(v_declName_3650_, v___x_3651_);
return v___x_3652_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f___boxed(lean_object* v_declName_3653_){
_start:
{
lean_object* v_res_3654_; 
v_res_3654_ = l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f(v_declName_3653_);
lean_dec(v_declName_3653_);
return v_res_3654_;
}
}
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0(lean_object* v_00_u03b2_3655_, lean_object* v_x_3656_, lean_object* v_x_3657_){
_start:
{
lean_object* v___x_3658_; 
v___x_3658_ = l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___redArg(v_x_3656_, v_x_3657_);
return v___x_3658_;
}
}
LEAN_EXPORT lean_object* l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0___boxed(lean_object* v_00_u03b2_3659_, lean_object* v_x_3660_, lean_object* v_x_3661_){
_start:
{
lean_object* v_res_3662_; 
v_res_3662_ = l_List_lookup___at___00Lean_Compiler_LCNF_Uniqueness_primContract_x3f_spec__0(v_00_u03b2_3659_, v_x_3660_, v_x_3661_);
lean_dec(v_x_3661_);
lean_dec(v_x_3660_);
return v_res_3662_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract(lean_object* v_env_3663_, lean_object* v_declName_3664_){
_start:
{
lean_object* v___x_3665_; uint8_t v___x_3666_; 
v___x_3665_ = l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr;
lean_inc(v_declName_3664_);
lean_inc_ref(v_env_3663_);
v___x_3666_ = l_Lean_TagAttribute_hasTag(v___x_3665_, v_env_3663_, v_declName_3664_);
if (v___x_3666_ == 0)
{
lean_object* v___x_3667_; 
lean_inc_ref(v_env_3663_);
v___x_3667_ = l_Lean_Environment_find_x3f(v_env_3663_, v_declName_3664_, v___x_3666_);
if (lean_obj_tag(v___x_3667_) == 0)
{
lean_dec_ref(v_env_3663_);
return v___x_3666_;
}
else
{
lean_object* v_val_3668_; lean_object* v___x_3669_; uint8_t v___x_3670_; 
v_val_3668_ = lean_ctor_get(v___x_3667_, 0);
lean_inc(v_val_3668_);
lean_dec_ref_known(v___x_3667_, 1);
v___x_3669_ = l_Lean_markedType(v_env_3663_, v_val_3668_);
lean_dec(v_val_3668_);
v___x_3670_ = l_Lean_Expr_hasUniqueMarks(v___x_3669_);
lean_dec_ref(v___x_3669_);
return v___x_3670_;
}
}
else
{
lean_dec(v_declName_3664_);
lean_dec_ref(v_env_3663_);
return v___x_3666_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract___boxed(lean_object* v_env_3671_, lean_object* v_declName_3672_){
_start:
{
uint8_t v_res_3673_; lean_object* v_r_3674_; 
v_res_3673_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract(v_env_3671_, v_declName_3672_);
v_r_3674_ = lean_box(v_res_3673_);
return v_r_3674_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isElementRead(lean_object* v_declName_3691_){
_start:
{
lean_object* v___x_3692_; uint8_t v___x_3693_; 
v___x_3692_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__1));
v___x_3693_ = lean_name_eq(v_declName_3691_, v___x_3692_);
if (v___x_3693_ == 0)
{
lean_object* v___x_3694_; uint8_t v___x_3695_; 
v___x_3694_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__3));
v___x_3695_ = lean_name_eq(v_declName_3691_, v___x_3694_);
if (v___x_3695_ == 0)
{
lean_object* v___x_3696_; uint8_t v___x_3697_; 
v___x_3696_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__5));
v___x_3697_ = lean_name_eq(v_declName_3691_, v___x_3696_);
if (v___x_3697_ == 0)
{
lean_object* v___x_3698_; uint8_t v___x_3699_; 
v___x_3698_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementRead___closed__7));
v___x_3699_ = lean_name_eq(v_declName_3691_, v___x_3698_);
return v___x_3699_;
}
else
{
return v___x_3697_;
}
}
else
{
return v___x_3695_;
}
}
else
{
return v___x_3693_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementRead___boxed(lean_object* v_declName_3700_){
_start:
{
uint8_t v_res_3701_; lean_object* v_r_3702_; 
v_res_3701_ = l_Lean_Compiler_LCNF_Uniqueness_isElementRead(v_declName_3700_);
lean_dec(v_declName_3700_);
v_r_3702_ = lean_box(v_res_3701_);
return v_r_3702_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarType(lean_object* v_type_3829_){
_start:
{
uint8_t v___x_3830_; lean_object* v___x_3831_; lean_object* v_fst_3832_; lean_object* v___x_3833_; 
v___x_3830_ = 0;
v___x_3831_ = l_Lean_Compiler_LCNF_Uniqueness_peelMarks(v_type_3829_, v___x_3830_);
v_fst_3832_ = lean_ctor_get(v___x_3831_, 0);
lean_inc(v_fst_3832_);
lean_dec_ref(v___x_3831_);
v___x_3833_ = l_Lean_Expr_getAppFn(v_fst_3832_);
lean_dec(v_fst_3832_);
switch(lean_obj_tag(v___x_3833_))
{
case 4:
{
lean_object* v_declName_3834_; lean_object* v___x_3835_; uint8_t v___x_3836_; 
v_declName_3834_ = lean_ctor_get(v___x_3833_, 0);
lean_inc(v_declName_3834_);
lean_dec_ref_known(v___x_3833_, 2);
v___x_3835_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isScalarType___closed__62));
v___x_3836_ = l_List_elem___at___00Lean_Compiler_LCNF_Uniqueness_readType_spec__3(v_declName_3834_, v___x_3835_);
lean_dec(v_declName_3834_);
return v___x_3836_;
}
case 3:
{
uint8_t v___x_3837_; 
lean_dec_ref_known(v___x_3833_, 1);
v___x_3837_ = 1;
return v___x_3837_;
}
default: 
{
uint8_t v___x_3838_; 
lean_dec_ref(v___x_3833_);
v___x_3838_ = 0;
return v___x_3838_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarType___boxed(lean_object* v_type_3839_){
_start:
{
uint8_t v_res_3840_; lean_object* v_r_3841_; 
v_res_3840_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarType(v_type_3839_);
v_r_3841_ = lean_box(v_res_3840_);
return v_r_3841_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isScalarResult(lean_object* v_type_3842_){
_start:
{
lean_object* v___x_3843_; uint8_t v___x_3844_; 
v___x_3843_ = l_Lean_Expr_getForallBody(v_type_3842_);
v___x_3844_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarType(v___x_3843_);
return v___x_3844_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isScalarResult___boxed(lean_object* v_type_3845_){
_start:
{
uint8_t v_res_3846_; lean_object* v_r_3847_; 
v_res_3846_ = l_Lean_Compiler_LCNF_Uniqueness_isScalarResult(v_type_3845_);
lean_dec_ref(v_type_3845_);
v_r_3847_ = lean_box(v_res_3846_);
return v_r_3847_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_isElementStore(lean_object* v_declName_3856_){
_start:
{
lean_object* v___x_3857_; uint8_t v___x_3858_; 
v___x_3857_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__1));
v___x_3858_ = lean_name_eq(v_declName_3856_, v___x_3857_);
if (v___x_3858_ == 0)
{
lean_object* v___x_3859_; uint8_t v___x_3860_; 
v___x_3859_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_isElementStore___closed__3));
v___x_3860_ = lean_name_eq(v_declName_3856_, v___x_3859_);
return v___x_3860_;
}
else
{
return v___x_3858_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_isElementStore___boxed(lean_object* v_declName_3861_){
_start:
{
uint8_t v_res_3862_; lean_object* v_r_3863_; 
v_res_3862_ = l_Lean_Compiler_LCNF_Uniqueness_isElementStore(v_declName_3861_);
lean_dec(v_declName_3861_);
v_r_3863_ = lean_box(v_res_3862_);
return v_r_3863_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f___lam__0(lean_object* v_declName_3864_, lean_object* v_a_3865_, lean_object* v_s_3866_){
_start:
{
lean_object* v_layouts_3867_; lean_object* v_contracts_3868_; lean_object* v_batch_3869_; lean_object* v_batchDemands_x3f_3870_; lean_object* v_markedDefs_3871_; lean_object* v_uniqueResults_3872_; lean_object* v___x_3874_; uint8_t v_isShared_3875_; uint8_t v_isSharedCheck_3880_; 
v_layouts_3867_ = lean_ctor_get(v_s_3866_, 0);
v_contracts_3868_ = lean_ctor_get(v_s_3866_, 1);
v_batch_3869_ = lean_ctor_get(v_s_3866_, 2);
v_batchDemands_x3f_3870_ = lean_ctor_get(v_s_3866_, 3);
v_markedDefs_3871_ = lean_ctor_get(v_s_3866_, 4);
v_uniqueResults_3872_ = lean_ctor_get(v_s_3866_, 5);
v_isSharedCheck_3880_ = !lean_is_exclusive(v_s_3866_);
if (v_isSharedCheck_3880_ == 0)
{
v___x_3874_ = v_s_3866_;
v_isShared_3875_ = v_isSharedCheck_3880_;
goto v_resetjp_3873_;
}
else
{
lean_inc(v_uniqueResults_3872_);
lean_inc(v_markedDefs_3871_);
lean_inc(v_batchDemands_x3f_3870_);
lean_inc(v_batch_3869_);
lean_inc(v_contracts_3868_);
lean_inc(v_layouts_3867_);
lean_dec(v_s_3866_);
v___x_3874_ = lean_box(0);
v_isShared_3875_ = v_isSharedCheck_3880_;
goto v_resetjp_3873_;
}
v_resetjp_3873_:
{
lean_object* v___x_3876_; lean_object* v___x_3878_; 
v___x_3876_ = l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(v_contracts_3868_, v_declName_3864_, v_a_3865_);
if (v_isShared_3875_ == 0)
{
lean_ctor_set(v___x_3874_, 1, v___x_3876_);
v___x_3878_ = v___x_3874_;
goto v_reusejp_3877_;
}
else
{
lean_object* v_reuseFailAlloc_3879_; 
v_reuseFailAlloc_3879_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_3879_, 0, v_layouts_3867_);
lean_ctor_set(v_reuseFailAlloc_3879_, 1, v___x_3876_);
lean_ctor_set(v_reuseFailAlloc_3879_, 2, v_batch_3869_);
lean_ctor_set(v_reuseFailAlloc_3879_, 3, v_batchDemands_x3f_3870_);
lean_ctor_set(v_reuseFailAlloc_3879_, 4, v_markedDefs_3871_);
lean_ctor_set(v_reuseFailAlloc_3879_, 5, v_uniqueResults_3872_);
v___x_3878_ = v_reuseFailAlloc_3879_;
goto v_reusejp_3877_;
}
v_reusejp_3877_:
{
return v___x_3878_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(lean_object* v_declName_3881_, lean_object* v_a_3882_, lean_object* v_a_3883_){
_start:
{
lean_object* v___y_3886_; lean_object* v_nextMacroScope_3887_; lean_object* v_ngen_3888_; lean_object* v_auxDeclNGen_3889_; lean_object* v_traceState_3890_; lean_object* v_recordedDeps_3891_; lean_object* v_messages_3892_; lean_object* v_infoState_3893_; lean_object* v_snapshotTasks_3894_; lean_object* v___y_3895_; lean_object* v___y_3896_; lean_object* v___y_3902_; lean_object* v_a_3903_; lean_object* v___y_3924_; lean_object* v___y_3925_; lean_object* v___x_3933_; lean_object* v___x_3934_; lean_object* v_env_3935_; lean_object* v___x_3936_; lean_object* v_asyncMode_3937_; lean_object* v___x_3938_; uint8_t v___x_3939_; lean_object* v___x_3940_; lean_object* v_contracts_3941_; lean_object* v___x_3942_; 
v___x_3933_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_3934_ = lean_st_ref_get(v_a_3883_);
v_env_3935_ = lean_ctor_get(v___x_3934_, 0);
lean_inc_ref(v_env_3935_);
lean_dec(v___x_3934_);
v___x_3936_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_3937_ = lean_ctor_get(v___x_3936_, 2);
v___x_3938_ = lean_box(0);
v___x_3939_ = 0;
v___x_3940_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_3933_, v___x_3936_, v_env_3935_, v_asyncMode_3937_, v___x_3938_, v___x_3939_);
v_contracts_3941_ = lean_ctor_get(v___x_3940_, 1);
lean_inc_ref(v_contracts_3941_);
lean_dec(v___x_3940_);
v___x_3942_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_contracts_3941_, v_declName_3881_);
lean_dec_ref(v_contracts_3941_);
if (lean_obj_tag(v___x_3942_) == 1)
{
lean_object* v_val_3943_; lean_object* v___x_3945_; uint8_t v_isShared_3946_; uint8_t v_isSharedCheck_3950_; 
lean_dec(v_declName_3881_);
v_val_3943_ = lean_ctor_get(v___x_3942_, 0);
v_isSharedCheck_3950_ = !lean_is_exclusive(v___x_3942_);
if (v_isSharedCheck_3950_ == 0)
{
v___x_3945_ = v___x_3942_;
v_isShared_3946_ = v_isSharedCheck_3950_;
goto v_resetjp_3944_;
}
else
{
lean_inc(v_val_3943_);
lean_dec(v___x_3942_);
v___x_3945_ = lean_box(0);
v_isShared_3946_ = v_isSharedCheck_3950_;
goto v_resetjp_3944_;
}
v_resetjp_3944_:
{
lean_object* v___x_3948_; 
if (v_isShared_3946_ == 0)
{
lean_ctor_set_tag(v___x_3945_, 0);
v___x_3948_ = v___x_3945_;
goto v_reusejp_3947_;
}
else
{
lean_object* v_reuseFailAlloc_3949_; 
v_reuseFailAlloc_3949_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3949_, 0, v_val_3943_);
v___x_3948_ = v_reuseFailAlloc_3949_;
goto v_reusejp_3947_;
}
v_reusejp_3947_:
{
return v___x_3948_;
}
}
}
else
{
lean_object* v___x_3951_; 
lean_dec(v___x_3942_);
v___x_3951_ = l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f(v_declName_3881_);
if (lean_obj_tag(v___x_3951_) == 1)
{
lean_object* v___x_3952_; lean_object* v_env_3953_; uint8_t v___x_3954_; 
v___x_3952_ = lean_st_ref_get(v_a_3883_);
v_env_3953_ = lean_ctor_get(v___x_3952_, 0);
lean_inc_ref(v_env_3953_);
lean_dec(v___x_3952_);
lean_inc(v_declName_3881_);
v___x_3954_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract(v_env_3953_, v_declName_3881_);
if (v___x_3954_ == 0)
{
lean_object* v___x_3955_; 
lean_dec(v_declName_3881_);
v___x_3955_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3955_, 0, v___x_3951_);
return v___x_3955_;
}
else
{
lean_dec_ref_known(v___x_3951_, 1);
v___y_3924_ = v_a_3882_;
v___y_3925_ = v_a_3883_;
goto v___jp_3923_;
}
}
else
{
lean_dec(v___x_3951_);
v___y_3924_ = v_a_3882_;
v___y_3925_ = v_a_3883_;
goto v___jp_3923_;
}
}
v___jp_3885_:
{
lean_object* v___x_3897_; lean_object* v___x_3898_; lean_object* v___x_3899_; lean_object* v___x_3900_; 
v___x_3897_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
v___x_3898_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v___x_3898_, 0, v___y_3896_);
lean_ctor_set(v___x_3898_, 1, v_nextMacroScope_3887_);
lean_ctor_set(v___x_3898_, 2, v_ngen_3888_);
lean_ctor_set(v___x_3898_, 3, v_auxDeclNGen_3889_);
lean_ctor_set(v___x_3898_, 4, v_traceState_3890_);
lean_ctor_set(v___x_3898_, 5, v___x_3897_);
lean_ctor_set(v___x_3898_, 6, v_recordedDeps_3891_);
lean_ctor_set(v___x_3898_, 7, v_messages_3892_);
lean_ctor_set(v___x_3898_, 8, v_infoState_3893_);
lean_ctor_set(v___x_3898_, 9, v_snapshotTasks_3894_);
v___x_3899_ = lean_st_ref_put(v___y_3895_, v___x_3898_);
v___x_3900_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3900_, 0, v___y_3886_);
return v___x_3900_;
}
v___jp_3901_:
{
lean_object* v___f_3904_; lean_object* v___x_3905_; lean_object* v_env_3906_; lean_object* v_nextMacroScope_3907_; lean_object* v_ngen_3908_; lean_object* v_auxDeclNGen_3909_; lean_object* v_traceState_3910_; lean_object* v_recordedDeps_3911_; lean_object* v_messages_3912_; lean_object* v_infoState_3913_; lean_object* v_snapshotTasks_3914_; lean_object* v___x_3915_; lean_object* v_asyncMode_3916_; uint8_t v_logWrites_3917_; lean_object* v___x_3918_; uint8_t v___x_3919_; 
lean_inc(v_a_3903_);
v___f_3904_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f___lam__0), 3, 2);
lean_closure_set(v___f_3904_, 0, v_declName_3881_);
lean_closure_set(v___f_3904_, 1, v_a_3903_);
v___x_3905_ = lean_st_ref_take(v___y_3902_);
v_env_3906_ = lean_ctor_get(v___x_3905_, 0);
lean_inc_ref(v_env_3906_);
v_nextMacroScope_3907_ = lean_ctor_get(v___x_3905_, 1);
lean_inc(v_nextMacroScope_3907_);
v_ngen_3908_ = lean_ctor_get(v___x_3905_, 2);
lean_inc_ref(v_ngen_3908_);
v_auxDeclNGen_3909_ = lean_ctor_get(v___x_3905_, 3);
lean_inc_ref(v_auxDeclNGen_3909_);
v_traceState_3910_ = lean_ctor_get(v___x_3905_, 4);
lean_inc_ref(v_traceState_3910_);
v_recordedDeps_3911_ = lean_ctor_get(v___x_3905_, 6);
lean_inc_ref(v_recordedDeps_3911_);
v_messages_3912_ = lean_ctor_get(v___x_3905_, 7);
lean_inc_ref(v_messages_3912_);
v_infoState_3913_ = lean_ctor_get(v___x_3905_, 8);
lean_inc_ref(v_infoState_3913_);
v_snapshotTasks_3914_ = lean_ctor_get(v___x_3905_, 9);
lean_inc_ref(v_snapshotTasks_3914_);
lean_dec(v___x_3905_);
v___x_3915_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_3916_ = lean_ctor_get(v___x_3915_, 2);
v_logWrites_3917_ = lean_ctor_get_uint8(v___x_3915_, sizeof(void*)*6);
v___x_3918_ = lean_box(0);
v___x_3919_ = 1;
if (v_logWrites_3917_ == 0)
{
lean_object* v___x_3920_; 
v___x_3920_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_3915_, v_env_3906_, v___f_3904_, v_asyncMode_3916_, v___x_3918_, v___x_3919_);
v___y_3886_ = v_a_3903_;
v_nextMacroScope_3887_ = v_nextMacroScope_3907_;
v_ngen_3888_ = v_ngen_3908_;
v_auxDeclNGen_3889_ = v_auxDeclNGen_3909_;
v_traceState_3890_ = v_traceState_3910_;
v_recordedDeps_3891_ = v_recordedDeps_3911_;
v_messages_3892_ = v_messages_3912_;
v_infoState_3893_ = v_infoState_3913_;
v_snapshotTasks_3894_ = v_snapshotTasks_3914_;
v___y_3895_ = v___y_3902_;
v___y_3896_ = v___x_3920_;
goto v___jp_3885_;
}
else
{
lean_object* v___x_3921_; lean_object* v___x_3922_; 
v___x_3921_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_3915_, v_env_3906_);
lean_dec_ref(v_env_3906_);
v___x_3922_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_3915_, v___x_3921_, v___f_3904_, v_asyncMode_3916_, v___x_3918_, v___x_3919_);
v___y_3886_ = v_a_3903_;
v_nextMacroScope_3887_ = v_nextMacroScope_3907_;
v_ngen_3888_ = v_ngen_3908_;
v_auxDeclNGen_3889_ = v_auxDeclNGen_3909_;
v_traceState_3890_ = v_traceState_3910_;
v_recordedDeps_3891_ = v_recordedDeps_3911_;
v_messages_3892_ = v_messages_3912_;
v_infoState_3893_ = v_infoState_3913_;
v_snapshotTasks_3894_ = v_snapshotTasks_3914_;
v___y_3895_ = v___y_3902_;
v___y_3896_ = v___x_3922_;
goto v___jp_3885_;
}
}
v___jp_3923_:
{
lean_object* v___x_3926_; lean_object* v___x_3927_; 
lean_inc(v_declName_3881_);
v___x_3926_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_computeContract___boxed), 6, 1);
lean_closure_set(v___x_3926_, 0, v_declName_3881_);
v___x_3927_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_withOwnNames___redArg(v___x_3926_, v___y_3924_, v___y_3925_);
if (lean_obj_tag(v___x_3927_) == 0)
{
lean_object* v_a_3928_; 
v_a_3928_ = lean_ctor_get(v___x_3927_, 0);
lean_inc(v_a_3928_);
lean_dec_ref_known(v___x_3927_, 1);
v___y_3902_ = v___y_3925_;
v_a_3903_ = v_a_3928_;
goto v___jp_3901_;
}
else
{
lean_object* v_a_3929_; uint8_t v___x_3930_; 
v_a_3929_ = lean_ctor_get(v___x_3927_, 0);
v___x_3930_ = l_Lean_Exception_isInterrupt(v_a_3929_);
if (v___x_3930_ == 0)
{
uint8_t v___x_3931_; 
lean_inc(v_a_3929_);
v___x_3931_ = l_Lean_Exception_isRuntime(v_a_3929_);
if (v___x_3931_ == 0)
{
lean_object* v___x_3932_; 
lean_dec_ref_known(v___x_3927_, 1);
v___x_3932_ = lean_box(0);
v___y_3902_ = v___y_3925_;
v_a_3903_ = v___x_3932_;
goto v___jp_3901_;
}
else
{
lean_dec(v_declName_3881_);
return v___x_3927_;
}
}
else
{
lean_dec(v_declName_3881_);
return v___x_3927_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f___boxed(lean_object* v_declName_3956_, lean_object* v_a_3957_, lean_object* v_a_3958_, lean_object* v_a_3959_){
_start:
{
lean_object* v_res_3960_; 
v_res_3960_ = l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(v_declName_3956_, v_a_3957_, v_a_3958_);
lean_dec(v_a_3958_);
lean_dec_ref(v_a_3957_);
return v_res_3960_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(lean_object* v_declName_3961_, lean_object* v_a_3962_, lean_object* v_a_3963_){
_start:
{
lean_object* v___x_3965_; lean_object* v_env_3966_; lean_object* v___x_3967_; uint8_t v___x_3968_; 
v___x_3965_ = lean_st_ref_get(v_a_3963_);
v_env_3966_ = lean_ctor_get(v___x_3965_, 0);
lean_inc_ref_n(v_env_3966_, 2);
lean_dec(v___x_3965_);
v___x_3967_ = l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr;
lean_inc(v_declName_3961_);
v___x_3968_ = l_Lean_TagAttribute_hasTag(v___x_3967_, v_env_3966_, v_declName_3961_);
if (v___x_3968_ == 0)
{
lean_object* v___x_3969_; 
v___x_3969_ = l_Lean_Compiler_LCNF_Uniqueness_primContract_x3f(v_declName_3961_);
if (lean_obj_tag(v___x_3969_) == 1)
{
uint8_t v___x_3970_; 
v___x_3970_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_statesContract(v_env_3966_, v_declName_3961_);
if (v___x_3970_ == 0)
{
lean_object* v___x_3971_; 
v___x_3971_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3971_, 0, v___x_3969_);
return v___x_3971_;
}
else
{
lean_object* v___x_3973_; uint8_t v_isShared_3974_; uint8_t v_isSharedCheck_3979_; 
v_isSharedCheck_3979_ = !lean_is_exclusive(v___x_3969_);
if (v_isSharedCheck_3979_ == 0)
{
lean_object* v_unused_3980_; 
v_unused_3980_ = lean_ctor_get(v___x_3969_, 0);
lean_dec(v_unused_3980_);
v___x_3973_ = v___x_3969_;
v_isShared_3974_ = v_isSharedCheck_3979_;
goto v_resetjp_3972_;
}
else
{
lean_dec(v___x_3969_);
v___x_3973_ = lean_box(0);
v_isShared_3974_ = v_isSharedCheck_3979_;
goto v_resetjp_3972_;
}
v_resetjp_3972_:
{
lean_object* v___x_3975_; lean_object* v___x_3977_; 
v___x_3975_ = lean_box(0);
if (v_isShared_3974_ == 0)
{
lean_ctor_set_tag(v___x_3973_, 0);
lean_ctor_set(v___x_3973_, 0, v___x_3975_);
v___x_3977_ = v___x_3973_;
goto v_reusejp_3976_;
}
else
{
lean_object* v_reuseFailAlloc_3978_; 
v_reuseFailAlloc_3978_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3978_, 0, v___x_3975_);
v___x_3977_ = v_reuseFailAlloc_3978_;
goto v_reusejp_3976_;
}
v_reusejp_3976_:
{
return v___x_3977_;
}
}
}
}
else
{
lean_object* v___x_3981_; lean_object* v___x_3982_; 
lean_dec(v___x_3969_);
lean_dec_ref(v_env_3966_);
lean_dec(v_declName_3961_);
v___x_3981_ = lean_box(0);
v___x_3982_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3982_, 0, v___x_3981_);
return v___x_3982_;
}
}
else
{
lean_object* v___x_3983_; 
lean_dec_ref(v_env_3966_);
v___x_3983_ = l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(v_declName_3961_, v_a_3962_, v_a_3963_);
if (lean_obj_tag(v___x_3983_) == 0)
{
lean_object* v_a_3984_; 
v_a_3984_ = lean_ctor_get(v___x_3983_, 0);
if (lean_obj_tag(v_a_3984_) == 0)
{
return v___x_3983_;
}
else
{
lean_object* v_val_3985_; uint8_t v_trusted_3986_; 
v_val_3985_ = lean_ctor_get(v_a_3984_, 0);
v_trusted_3986_ = lean_ctor_get_uint8(v_val_3985_, sizeof(void*)*4);
if (v_trusted_3986_ == 0)
{
lean_object* v___x_3988_; uint8_t v_isShared_3989_; uint8_t v_isSharedCheck_3994_; 
v_isSharedCheck_3994_ = !lean_is_exclusive(v___x_3983_);
if (v_isSharedCheck_3994_ == 0)
{
lean_object* v_unused_3995_; 
v_unused_3995_ = lean_ctor_get(v___x_3983_, 0);
lean_dec(v_unused_3995_);
v___x_3988_ = v___x_3983_;
v_isShared_3989_ = v_isSharedCheck_3994_;
goto v_resetjp_3987_;
}
else
{
lean_dec(v___x_3983_);
v___x_3988_ = lean_box(0);
v_isShared_3989_ = v_isSharedCheck_3994_;
goto v_resetjp_3987_;
}
v_resetjp_3987_:
{
lean_object* v___x_3990_; lean_object* v___x_3992_; 
v___x_3990_ = lean_box(0);
if (v_isShared_3989_ == 0)
{
lean_ctor_set(v___x_3988_, 0, v___x_3990_);
v___x_3992_ = v___x_3988_;
goto v_reusejp_3991_;
}
else
{
lean_object* v_reuseFailAlloc_3993_; 
v_reuseFailAlloc_3993_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3993_, 0, v___x_3990_);
v___x_3992_ = v_reuseFailAlloc_3993_;
goto v_reusejp_3991_;
}
v_reusejp_3991_:
{
return v___x_3992_;
}
}
}
else
{
return v___x_3983_;
}
}
}
else
{
return v___x_3983_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f___boxed(lean_object* v_declName_3996_, lean_object* v_a_3997_, lean_object* v_a_3998_, lean_object* v_a_3999_){
_start:
{
lean_object* v_res_4000_; 
v_res_4000_ = l_Lean_Compiler_LCNF_Uniqueness_trustedContract_x3f(v_declName_3996_, v_a_3997_, v_a_3998_);
lean_dec(v_a_3998_);
lean_dec_ref(v_a_3997_);
return v_res_4000_;
}
}
LEAN_EXPORT uint8_t l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0(lean_object* v_opts_4001_, lean_object* v_opt_4002_){
_start:
{
lean_object* v_name_4003_; lean_object* v_defValue_4004_; lean_object* v_map_4005_; lean_object* v___x_4006_; 
v_name_4003_ = lean_ctor_get(v_opt_4002_, 0);
v_defValue_4004_ = lean_ctor_get(v_opt_4002_, 1);
v_map_4005_ = lean_ctor_get(v_opts_4001_, 0);
v___x_4006_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v_map_4005_, v_name_4003_);
if (lean_obj_tag(v___x_4006_) == 0)
{
uint8_t v___x_4007_; 
v___x_4007_ = lean_unbox(v_defValue_4004_);
return v___x_4007_;
}
else
{
lean_object* v_val_4008_; 
v_val_4008_ = lean_ctor_get(v___x_4006_, 0);
lean_inc(v_val_4008_);
lean_dec_ref_known(v___x_4006_, 1);
if (lean_obj_tag(v_val_4008_) == 1)
{
uint8_t v_v_4009_; 
v_v_4009_ = lean_ctor_get_uint8(v_val_4008_, 0);
lean_dec_ref_known(v_val_4008_, 0);
return v_v_4009_;
}
else
{
uint8_t v___x_4010_; 
lean_dec(v_val_4008_);
v___x_4010_ = lean_unbox(v_defValue_4004_);
return v___x_4010_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0___boxed(lean_object* v_opts_4011_, lean_object* v_opt_4012_){
_start:
{
uint8_t v_res_4013_; lean_object* v_r_4014_; 
v_res_4013_ = l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0(v_opts_4011_, v_opt_4012_);
lean_dec_ref(v_opt_4012_);
lean_dec_ref(v_opts_4011_);
v_r_4014_ = lean_box(v_res_4013_);
return v_r_4014_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0(uint8_t v___x_4015_, lean_object* v_e_4016_){
_start:
{
lean_object* v___x_4017_; lean_object* v___x_4018_; 
v___x_4017_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1));
v___x_4018_ = l_Lean_annotation_x3f(v___x_4017_, v_e_4016_);
if (lean_obj_tag(v___x_4018_) == 0)
{
return v___x_4015_;
}
else
{
uint8_t v___x_4019_; 
lean_dec_ref_known(v___x_4018_, 1);
v___x_4019_ = 1;
return v___x_4019_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0___boxed(lean_object* v___x_4020_, lean_object* v_e_4021_){
_start:
{
uint8_t v___x_1815__boxed_4022_; uint8_t v_res_4023_; lean_object* v_r_4024_; 
v___x_1815__boxed_4022_ = lean_unbox(v___x_4020_);
v_res_4023_ = l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0(v___x_1815__boxed_4022_, v_e_4021_);
lean_dec_ref(v_e_4021_);
v_r_4024_ = lean_box(v_res_4023_);
return v_r_4024_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1(lean_object* v_declName_4025_, uint8_t v_b_4026_, lean_object* v_s_4027_){
_start:
{
lean_object* v_layouts_4028_; lean_object* v_contracts_4029_; lean_object* v_batch_4030_; lean_object* v_batchDemands_x3f_4031_; lean_object* v_markedDefs_4032_; lean_object* v_uniqueResults_4033_; lean_object* v___x_4035_; uint8_t v_isShared_4036_; uint8_t v_isSharedCheck_4042_; 
v_layouts_4028_ = lean_ctor_get(v_s_4027_, 0);
v_contracts_4029_ = lean_ctor_get(v_s_4027_, 1);
v_batch_4030_ = lean_ctor_get(v_s_4027_, 2);
v_batchDemands_x3f_4031_ = lean_ctor_get(v_s_4027_, 3);
v_markedDefs_4032_ = lean_ctor_get(v_s_4027_, 4);
v_uniqueResults_4033_ = lean_ctor_get(v_s_4027_, 5);
v_isSharedCheck_4042_ = !lean_is_exclusive(v_s_4027_);
if (v_isSharedCheck_4042_ == 0)
{
v___x_4035_ = v_s_4027_;
v_isShared_4036_ = v_isSharedCheck_4042_;
goto v_resetjp_4034_;
}
else
{
lean_inc(v_uniqueResults_4033_);
lean_inc(v_markedDefs_4032_);
lean_inc(v_batchDemands_x3f_4031_);
lean_inc(v_batch_4030_);
lean_inc(v_contracts_4029_);
lean_inc(v_layouts_4028_);
lean_dec(v_s_4027_);
v___x_4035_ = lean_box(0);
v_isShared_4036_ = v_isSharedCheck_4042_;
goto v_resetjp_4034_;
}
v_resetjp_4034_:
{
lean_object* v___x_4037_; lean_object* v___x_4038_; lean_object* v___x_4040_; 
v___x_4037_ = lean_box(v_b_4026_);
v___x_4038_ = l_Lean_PersistentHashMap_insert___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__0___redArg(v_uniqueResults_4033_, v_declName_4025_, v___x_4037_);
if (v_isShared_4036_ == 0)
{
lean_ctor_set(v___x_4035_, 5, v___x_4038_);
v___x_4040_ = v___x_4035_;
goto v_reusejp_4039_;
}
else
{
lean_object* v_reuseFailAlloc_4041_; 
v_reuseFailAlloc_4041_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_4041_, 0, v_layouts_4028_);
lean_ctor_set(v_reuseFailAlloc_4041_, 1, v_contracts_4029_);
lean_ctor_set(v_reuseFailAlloc_4041_, 2, v_batch_4030_);
lean_ctor_set(v_reuseFailAlloc_4041_, 3, v_batchDemands_x3f_4031_);
lean_ctor_set(v_reuseFailAlloc_4041_, 4, v_markedDefs_4032_);
lean_ctor_set(v_reuseFailAlloc_4041_, 5, v___x_4038_);
v___x_4040_ = v_reuseFailAlloc_4041_;
goto v_reusejp_4039_;
}
v_reusejp_4039_:
{
return v___x_4040_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1___boxed(lean_object* v_declName_4043_, lean_object* v_b_4044_, lean_object* v_s_4045_){
_start:
{
uint8_t v_b_boxed_4046_; lean_object* v_res_4047_; 
v_b_boxed_4046_ = lean_unbox(v_b_4044_);
v_res_4047_ = l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1(v_declName_4043_, v_b_boxed_4046_, v_s_4045_);
return v_res_4047_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult(lean_object* v_declName_4048_, lean_object* v_a_4049_, lean_object* v_a_4050_){
_start:
{
uint8_t v___y_4053_; lean_object* v___y_4054_; lean_object* v_nextMacroScope_4055_; lean_object* v_ngen_4056_; lean_object* v_auxDeclNGen_4057_; lean_object* v_traceState_4058_; lean_object* v_recordedDeps_4059_; lean_object* v_messages_4060_; lean_object* v_infoState_4061_; lean_object* v_snapshotTasks_4062_; lean_object* v___y_4063_; lean_object* v___x_4069_; lean_object* v___x_4070_; uint8_t v___x_4071_; 
v___x_4069_ = l_Lean_Core_instMonadOptionsCoreM_checkedOptions(v_a_4049_);
v___x_4070_ = l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_unsafeMerge;
v___x_4071_ = l_Lean_Option_get___at___00Lean_Compiler_LCNF_Uniqueness_hasUniqueResult_spec__0(v___x_4069_, v___x_4070_);
lean_dec_ref(v___x_4069_);
if (v___x_4071_ == 0)
{
lean_object* v___x_4072_; lean_object* v___x_4073_; lean_object* v___f_4074_; uint8_t v___x_4075_; uint8_t v_b_4077_; lean_object* v___y_4078_; lean_object* v___x_4098_; lean_object* v_env_4099_; lean_object* v___x_4100_; lean_object* v_asyncMode_4101_; lean_object* v___x_4102_; lean_object* v___x_4103_; lean_object* v_uniqueResults_4104_; lean_object* v___x_4105_; 
v___x_4072_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_4073_ = lean_box(v___x_4071_);
v___f_4074_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__0___boxed), 2, 1);
lean_closure_set(v___f_4074_, 0, v___x_4073_);
v___x_4075_ = 1;
v___x_4098_ = lean_st_ref_get(v_a_4050_);
v_env_4099_ = lean_ctor_get(v___x_4098_, 0);
lean_inc_ref_n(v_env_4099_, 2);
lean_dec(v___x_4098_);
v___x_4100_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_4101_ = lean_ctor_get(v___x_4100_, 2);
v___x_4102_ = lean_box(0);
v___x_4103_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_4072_, v___x_4100_, v_env_4099_, v_asyncMode_4101_, v___x_4102_, v___x_4071_);
v_uniqueResults_4104_ = lean_ctor_get(v___x_4103_, 5);
lean_inc_ref(v_uniqueResults_4104_);
lean_dec(v___x_4103_);
v___x_4105_ = l_Lean_PersistentHashMap_find_x3f___at___00Lean_Compiler_LCNF_Uniqueness_defMentionsMark_spec__1___redArg(v_uniqueResults_4104_, v_declName_4048_);
lean_dec_ref(v_uniqueResults_4104_);
if (lean_obj_tag(v___x_4105_) == 1)
{
lean_object* v_val_4106_; lean_object* v___x_4108_; uint8_t v_isShared_4109_; uint8_t v_isSharedCheck_4113_; 
lean_dec_ref(v_env_4099_);
lean_dec_ref(v___f_4074_);
lean_dec(v_declName_4048_);
v_val_4106_ = lean_ctor_get(v___x_4105_, 0);
v_isSharedCheck_4113_ = !lean_is_exclusive(v___x_4105_);
if (v_isSharedCheck_4113_ == 0)
{
v___x_4108_ = v___x_4105_;
v_isShared_4109_ = v_isSharedCheck_4113_;
goto v_resetjp_4107_;
}
else
{
lean_inc(v_val_4106_);
lean_dec(v___x_4105_);
v___x_4108_ = lean_box(0);
v_isShared_4109_ = v_isSharedCheck_4113_;
goto v_resetjp_4107_;
}
v_resetjp_4107_:
{
lean_object* v___x_4111_; 
if (v_isShared_4109_ == 0)
{
lean_ctor_set_tag(v___x_4108_, 0);
v___x_4111_ = v___x_4108_;
goto v_reusejp_4110_;
}
else
{
lean_object* v_reuseFailAlloc_4112_; 
v_reuseFailAlloc_4112_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4112_, 0, v_val_4106_);
v___x_4111_ = v_reuseFailAlloc_4112_;
goto v_reusejp_4110_;
}
v_reusejp_4110_:
{
return v___x_4111_;
}
}
}
else
{
lean_object* v___x_4114_; 
lean_dec(v___x_4105_);
lean_inc(v_declName_4048_);
lean_inc_ref(v_env_4099_);
v___x_4114_ = l_Lean_Environment_find_x3f(v_env_4099_, v_declName_4048_, v___x_4071_);
if (lean_obj_tag(v___x_4114_) == 0)
{
lean_dec_ref(v_env_4099_);
lean_dec_ref(v___f_4074_);
v_b_4077_ = v___x_4071_;
v___y_4078_ = v_a_4050_;
goto v___jp_4076_;
}
else
{
lean_object* v_val_4115_; lean_object* v___x_4116_; lean_object* v___x_4117_; lean_object* v___x_4118_; 
v_val_4115_ = lean_ctor_get(v___x_4114_, 0);
lean_inc(v_val_4115_);
lean_dec_ref_known(v___x_4114_, 1);
v___x_4116_ = l_Lean_markedType(v_env_4099_, v_val_4115_);
lean_dec(v_val_4115_);
v___x_4117_ = l_Lean_Expr_getForallBody(v___x_4116_);
lean_dec_ref(v___x_4116_);
v___x_4118_ = lean_find_expr(v___f_4074_, v___x_4117_);
lean_dec_ref(v___f_4074_);
if (lean_obj_tag(v___x_4118_) == 0)
{
lean_object* v___x_4119_; lean_object* v___x_4120_; lean_object* v___x_4121_; uint8_t v___x_4122_; 
v___x_4119_ = l_Lean_Expr_getUsedConstants(v___x_4117_);
v___x_4120_ = lean_unsigned_to_nat(0u);
v___x_4121_ = lean_array_get_size(v___x_4119_);
v___x_4122_ = lean_nat_dec_lt(v___x_4120_, v___x_4121_);
if (v___x_4122_ == 0)
{
lean_dec_ref(v___x_4119_);
v_b_4077_ = v___x_4122_;
v___y_4078_ = v_a_4050_;
goto v___jp_4076_;
}
else
{
if (v___x_4122_ == 0)
{
lean_dec_ref(v___x_4119_);
v_b_4077_ = v___x_4122_;
v___y_4078_ = v_a_4050_;
goto v___jp_4076_;
}
else
{
size_t v___x_4123_; size_t v___x_4124_; lean_object* v___x_4125_; 
v___x_4123_ = ((size_t)0ULL);
v___x_4124_ = lean_usize_of_nat(v___x_4121_);
v___x_4125_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(v___x_4119_, v___x_4123_, v___x_4124_, v_a_4049_, v_a_4050_);
lean_dec_ref(v___x_4119_);
if (lean_obj_tag(v___x_4125_) == 0)
{
lean_object* v_a_4126_; uint8_t v___x_4127_; 
v_a_4126_ = lean_ctor_get(v___x_4125_, 0);
lean_inc(v_a_4126_);
lean_dec_ref_known(v___x_4125_, 1);
v___x_4127_ = lean_unbox(v_a_4126_);
lean_dec(v_a_4126_);
v_b_4077_ = v___x_4127_;
v___y_4078_ = v_a_4050_;
goto v___jp_4076_;
}
else
{
lean_dec(v_declName_4048_);
return v___x_4125_;
}
}
}
}
else
{
lean_dec_ref_known(v___x_4118_, 1);
lean_dec_ref(v___x_4117_);
v_b_4077_ = v___x_4075_;
v___y_4078_ = v_a_4050_;
goto v___jp_4076_;
}
}
}
v___jp_4076_:
{
lean_object* v___x_4079_; lean_object* v___f_4080_; lean_object* v___x_4081_; lean_object* v_env_4082_; lean_object* v_nextMacroScope_4083_; lean_object* v_ngen_4084_; lean_object* v_auxDeclNGen_4085_; lean_object* v_traceState_4086_; lean_object* v_recordedDeps_4087_; lean_object* v_messages_4088_; lean_object* v_infoState_4089_; lean_object* v_snapshotTasks_4090_; lean_object* v___x_4091_; lean_object* v_asyncMode_4092_; uint8_t v_logWrites_4093_; lean_object* v___x_4094_; 
v___x_4079_ = lean_box(v_b_4077_);
v___f_4080_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___lam__1___boxed), 3, 2);
lean_closure_set(v___f_4080_, 0, v_declName_4048_);
lean_closure_set(v___f_4080_, 1, v___x_4079_);
v___x_4081_ = lean_st_ref_take(v___y_4078_);
v_env_4082_ = lean_ctor_get(v___x_4081_, 0);
lean_inc_ref(v_env_4082_);
v_nextMacroScope_4083_ = lean_ctor_get(v___x_4081_, 1);
lean_inc(v_nextMacroScope_4083_);
v_ngen_4084_ = lean_ctor_get(v___x_4081_, 2);
lean_inc_ref(v_ngen_4084_);
v_auxDeclNGen_4085_ = lean_ctor_get(v___x_4081_, 3);
lean_inc_ref(v_auxDeclNGen_4085_);
v_traceState_4086_ = lean_ctor_get(v___x_4081_, 4);
lean_inc_ref(v_traceState_4086_);
v_recordedDeps_4087_ = lean_ctor_get(v___x_4081_, 6);
lean_inc_ref(v_recordedDeps_4087_);
v_messages_4088_ = lean_ctor_get(v___x_4081_, 7);
lean_inc_ref(v_messages_4088_);
v_infoState_4089_ = lean_ctor_get(v___x_4081_, 8);
lean_inc_ref(v_infoState_4089_);
v_snapshotTasks_4090_ = lean_ctor_get(v___x_4081_, 9);
lean_inc_ref(v_snapshotTasks_4090_);
lean_dec(v___x_4081_);
v___x_4091_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_4092_ = lean_ctor_get(v___x_4091_, 2);
v_logWrites_4093_ = lean_ctor_get_uint8(v___x_4091_, sizeof(void*)*6);
v___x_4094_ = lean_box(0);
if (v_logWrites_4093_ == 0)
{
lean_object* v___x_4095_; 
v___x_4095_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4091_, v_env_4082_, v___f_4080_, v_asyncMode_4092_, v___x_4094_, v___x_4075_);
v___y_4053_ = v_b_4077_;
v___y_4054_ = v___y_4078_;
v_nextMacroScope_4055_ = v_nextMacroScope_4083_;
v_ngen_4056_ = v_ngen_4084_;
v_auxDeclNGen_4057_ = v_auxDeclNGen_4085_;
v_traceState_4058_ = v_traceState_4086_;
v_recordedDeps_4059_ = v_recordedDeps_4087_;
v_messages_4060_ = v_messages_4088_;
v_infoState_4061_ = v_infoState_4089_;
v_snapshotTasks_4062_ = v_snapshotTasks_4090_;
v___y_4063_ = v___x_4095_;
goto v___jp_4052_;
}
else
{
lean_object* v___x_4096_; lean_object* v___x_4097_; 
v___x_4096_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_4091_, v_env_4082_);
lean_dec_ref(v_env_4082_);
v___x_4097_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4091_, v___x_4096_, v___f_4080_, v_asyncMode_4092_, v___x_4094_, v___x_4075_);
v___y_4053_ = v_b_4077_;
v___y_4054_ = v___y_4078_;
v_nextMacroScope_4055_ = v_nextMacroScope_4083_;
v_ngen_4056_ = v_ngen_4084_;
v_auxDeclNGen_4057_ = v_auxDeclNGen_4085_;
v_traceState_4058_ = v_traceState_4086_;
v_recordedDeps_4059_ = v_recordedDeps_4087_;
v_messages_4060_ = v_messages_4088_;
v_infoState_4061_ = v_infoState_4089_;
v_snapshotTasks_4062_ = v_snapshotTasks_4090_;
v___y_4063_ = v___x_4097_;
goto v___jp_4052_;
}
}
}
else
{
uint8_t v___x_4128_; lean_object* v___x_4129_; lean_object* v___x_4130_; 
lean_dec(v_declName_4048_);
v___x_4128_ = 0;
v___x_4129_ = lean_box(v___x_4128_);
v___x_4130_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4130_, 0, v___x_4129_);
return v___x_4130_;
}
v___jp_4052_:
{
lean_object* v___x_4064_; lean_object* v___x_4065_; lean_object* v___x_4066_; lean_object* v___x_4067_; lean_object* v___x_4068_; 
v___x_4064_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
v___x_4065_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v___x_4065_, 0, v___y_4063_);
lean_ctor_set(v___x_4065_, 1, v_nextMacroScope_4055_);
lean_ctor_set(v___x_4065_, 2, v_ngen_4056_);
lean_ctor_set(v___x_4065_, 3, v_auxDeclNGen_4057_);
lean_ctor_set(v___x_4065_, 4, v_traceState_4058_);
lean_ctor_set(v___x_4065_, 5, v___x_4064_);
lean_ctor_set(v___x_4065_, 6, v_recordedDeps_4059_);
lean_ctor_set(v___x_4065_, 7, v_messages_4060_);
lean_ctor_set(v___x_4065_, 8, v_infoState_4061_);
lean_ctor_set(v___x_4065_, 9, v_snapshotTasks_4062_);
v___x_4066_ = lean_st_ref_put(v___y_4054_, v___x_4065_);
v___x_4067_ = lean_box(v___y_4053_);
v___x_4068_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4068_, 0, v___x_4067_);
return v___x_4068_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult___boxed(lean_object* v_declName_4131_, lean_object* v_a_4132_, lean_object* v_a_4133_, lean_object* v_a_4134_){
_start:
{
lean_object* v_res_4135_; 
v_res_4135_ = l_Lean_Compiler_LCNF_Uniqueness_hasUniqueResult(v_declName_4131_, v_a_4132_, v_a_4133_);
lean_dec(v_a_4133_);
lean_dec_ref(v_a_4132_);
return v_res_4135_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_(){
_start:
{
lean_object* v___x_4144_; lean_object* v___x_4145_; uint8_t v___x_4146_; lean_object* v___x_4147_; 
v___x_4144_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_));
v___x_4145_ = lean_box(0);
v___x_4146_ = 0;
v___x_4147_ = l_Lean_mkTagDeclarationExtension(v___x_4144_, v___x_4145_, v___x_4146_);
return v___x_4147_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2____boxed(lean_object* v_a_4148_){
_start:
{
lean_object* v_res_4149_; 
v_res_4149_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_();
return v_res_4149_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0(lean_object* v_e_4150_){
_start:
{
lean_object* v___x_4151_; lean_object* v___x_4152_; 
v___x_4151_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_peelMarks___closed__1));
v___x_4152_ = l_Lean_annotation_x3f(v___x_4151_, v_e_4150_);
if (lean_obj_tag(v___x_4152_) == 0)
{
uint8_t v___x_4153_; 
v___x_4153_ = 0;
return v___x_4153_;
}
else
{
uint8_t v___x_4154_; 
lean_dec_ref_known(v___x_4152_, 1);
v___x_4154_ = 1;
return v___x_4154_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0___boxed(lean_object* v_e_4155_){
_start:
{
uint8_t v_res_4156_; lean_object* v_r_4157_; 
v_res_4156_ = l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___lam__0(v_e_4155_);
lean_dec_ref(v_e_4155_);
v_r_4157_ = lean_box(v_res_4156_);
return v_r_4157_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique(lean_object* v_type_4159_, lean_object* v_a_4160_, lean_object* v_a_4161_){
_start:
{
switch(lean_obj_tag(v_type_4159_))
{
case 7:
{
lean_object* v_binderType_4163_; lean_object* v_body_4164_; lean_object* v___f_4165_; lean_object* v___x_4166_; 
v_binderType_4163_ = lean_ctor_get(v_type_4159_, 1);
lean_inc_ref(v_binderType_4163_);
v_body_4164_ = lean_ctor_get(v_type_4159_, 2);
lean_inc_ref(v_body_4164_);
lean_dec_ref_known(v_type_4159_, 3);
v___f_4165_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___closed__0));
v___x_4166_ = lean_find_expr(v___f_4165_, v_binderType_4163_);
if (lean_obj_tag(v___x_4166_) == 0)
{
lean_object* v___x_4167_; lean_object* v___x_4168_; lean_object* v___x_4169_; uint8_t v___x_4170_; 
v___x_4167_ = l_Lean_Expr_getUsedConstants(v_binderType_4163_);
v___x_4168_ = lean_unsigned_to_nat(0u);
v___x_4169_ = lean_array_get_size(v___x_4167_);
v___x_4170_ = lean_nat_dec_lt(v___x_4168_, v___x_4169_);
if (v___x_4170_ == 0)
{
lean_dec_ref(v___x_4167_);
v_type_4159_ = v_body_4164_;
goto _start;
}
else
{
if (v___x_4170_ == 0)
{
lean_dec_ref(v___x_4167_);
v_type_4159_ = v_body_4164_;
goto _start;
}
else
{
size_t v___x_4173_; size_t v___x_4174_; lean_object* v___x_4175_; 
v___x_4173_ = ((size_t)0ULL);
v___x_4174_ = lean_usize_of_nat(v___x_4169_);
v___x_4175_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep_spec__3(v___x_4167_, v___x_4173_, v___x_4174_, v_a_4160_, v_a_4161_);
lean_dec_ref(v___x_4167_);
if (lean_obj_tag(v___x_4175_) == 0)
{
lean_object* v_a_4176_; lean_object* v___x_4178_; uint8_t v_isShared_4179_; uint8_t v_isSharedCheck_4186_; 
v_a_4176_ = lean_ctor_get(v___x_4175_, 0);
v_isSharedCheck_4186_ = !lean_is_exclusive(v___x_4175_);
if (v_isSharedCheck_4186_ == 0)
{
v___x_4178_ = v___x_4175_;
v_isShared_4179_ = v_isSharedCheck_4186_;
goto v_resetjp_4177_;
}
else
{
lean_inc(v_a_4176_);
lean_dec(v___x_4175_);
v___x_4178_ = lean_box(0);
v_isShared_4179_ = v_isSharedCheck_4186_;
goto v_resetjp_4177_;
}
v_resetjp_4177_:
{
uint8_t v___x_4180_; 
v___x_4180_ = lean_unbox(v_a_4176_);
lean_dec(v_a_4176_);
if (v___x_4180_ == 0)
{
lean_del_object(v___x_4178_);
v_type_4159_ = v_body_4164_;
goto _start;
}
else
{
lean_object* v___x_4182_; lean_object* v___x_4184_; 
lean_dec_ref(v_body_4164_);
v___x_4182_ = lean_box(v___x_4170_);
if (v_isShared_4179_ == 0)
{
lean_ctor_set(v___x_4178_, 0, v___x_4182_);
v___x_4184_ = v___x_4178_;
goto v_reusejp_4183_;
}
else
{
lean_object* v_reuseFailAlloc_4185_; 
v_reuseFailAlloc_4185_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4185_, 0, v___x_4182_);
v___x_4184_ = v_reuseFailAlloc_4185_;
goto v_reusejp_4183_;
}
v_reusejp_4183_:
{
return v___x_4184_;
}
}
}
}
else
{
lean_dec_ref(v_body_4164_);
return v___x_4175_;
}
}
}
}
else
{
lean_object* v___x_4188_; uint8_t v_isShared_4189_; uint8_t v_isSharedCheck_4195_; 
lean_dec_ref(v_body_4164_);
lean_dec_ref(v_binderType_4163_);
v_isSharedCheck_4195_ = !lean_is_exclusive(v___x_4166_);
if (v_isSharedCheck_4195_ == 0)
{
lean_object* v_unused_4196_; 
v_unused_4196_ = lean_ctor_get(v___x_4166_, 0);
lean_dec(v_unused_4196_);
v___x_4188_ = v___x_4166_;
v_isShared_4189_ = v_isSharedCheck_4195_;
goto v_resetjp_4187_;
}
else
{
lean_dec(v___x_4166_);
v___x_4188_ = lean_box(0);
v_isShared_4189_ = v_isSharedCheck_4195_;
goto v_resetjp_4187_;
}
v_resetjp_4187_:
{
uint8_t v___x_4190_; lean_object* v___x_4191_; lean_object* v___x_4193_; 
v___x_4190_ = 1;
v___x_4191_ = lean_box(v___x_4190_);
if (v_isShared_4189_ == 0)
{
lean_ctor_set_tag(v___x_4188_, 0);
lean_ctor_set(v___x_4188_, 0, v___x_4191_);
v___x_4193_ = v___x_4188_;
goto v_reusejp_4192_;
}
else
{
lean_object* v_reuseFailAlloc_4194_; 
v_reuseFailAlloc_4194_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4194_, 0, v___x_4191_);
v___x_4193_ = v_reuseFailAlloc_4194_;
goto v_reusejp_4192_;
}
v_reusejp_4192_:
{
return v___x_4193_;
}
}
}
}
case 10:
{
lean_object* v_expr_4197_; 
v_expr_4197_ = lean_ctor_get(v_type_4159_, 1);
lean_inc_ref(v_expr_4197_);
lean_dec_ref_known(v_type_4159_, 2);
v_type_4159_ = v_expr_4197_;
goto _start;
}
default: 
{
lean_object* v___x_4199_; 
v___x_4199_ = l_Lean_Expr_getAppFn(v_type_4159_);
if (lean_obj_tag(v___x_4199_) == 4)
{
lean_object* v_declName_4200_; lean_object* v___x_4201_; lean_object* v_env_4202_; uint8_t v___x_4203_; lean_object* v___x_4204_; 
v_declName_4200_ = lean_ctor_get(v___x_4199_, 0);
lean_inc(v_declName_4200_);
lean_dec_ref_known(v___x_4199_, 2);
v___x_4201_ = lean_st_ref_get(v_a_4161_);
v_env_4202_ = lean_ctor_get(v___x_4201_, 0);
lean_inc_ref(v_env_4202_);
lean_dec(v___x_4201_);
v___x_4203_ = 0;
v___x_4204_ = l_Lean_Environment_find_x3f(v_env_4202_, v_declName_4200_, v___x_4203_);
if (lean_obj_tag(v___x_4204_) == 0)
{
lean_object* v___x_4205_; lean_object* v___x_4206_; 
lean_dec_ref(v_type_4159_);
v___x_4205_ = lean_box(v___x_4203_);
v___x_4206_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4206_, 0, v___x_4205_);
return v___x_4206_;
}
else
{
lean_object* v_val_4207_; lean_object* v___x_4209_; uint8_t v_isShared_4210_; uint8_t v_isSharedCheck_4216_; 
v_val_4207_ = lean_ctor_get(v___x_4204_, 0);
v_isSharedCheck_4216_ = !lean_is_exclusive(v___x_4204_);
if (v_isSharedCheck_4216_ == 0)
{
v___x_4209_ = v___x_4204_;
v_isShared_4210_ = v_isSharedCheck_4216_;
goto v_resetjp_4208_;
}
else
{
lean_inc(v_val_4207_);
lean_dec(v___x_4204_);
v___x_4209_ = lean_box(0);
v_isShared_4210_ = v_isSharedCheck_4216_;
goto v_resetjp_4208_;
}
v_resetjp_4208_:
{
if (lean_obj_tag(v_val_4207_) == 1)
{
lean_object* v___x_4211_; 
lean_dec_ref_known(v_val_4207_, 1);
lean_del_object(v___x_4209_);
v___x_4211_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v_type_4159_, v_a_4160_, v_a_4161_);
return v___x_4211_;
}
else
{
lean_object* v___x_4212_; lean_object* v___x_4214_; 
lean_dec(v_val_4207_);
lean_dec_ref(v_type_4159_);
v___x_4212_ = lean_box(v___x_4203_);
if (v_isShared_4210_ == 0)
{
lean_ctor_set_tag(v___x_4209_, 0);
lean_ctor_set(v___x_4209_, 0, v___x_4212_);
v___x_4214_ = v___x_4209_;
goto v_reusejp_4213_;
}
else
{
lean_object* v_reuseFailAlloc_4215_; 
v_reuseFailAlloc_4215_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4215_, 0, v___x_4212_);
v___x_4214_ = v_reuseFailAlloc_4215_;
goto v_reusejp_4213_;
}
v_reusejp_4213_:
{
return v___x_4214_;
}
}
}
}
}
else
{
uint8_t v___x_4217_; lean_object* v___x_4218_; lean_object* v___x_4219_; 
lean_dec_ref(v___x_4199_);
lean_dec_ref(v_type_4159_);
v___x_4217_ = 0;
v___x_4218_ = lean_box(v___x_4217_);
v___x_4219_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4219_, 0, v___x_4218_);
return v___x_4219_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_demandsUnique___boxed(lean_object* v_type_4220_, lean_object* v_a_4221_, lean_object* v_a_4222_, lean_object* v_a_4223_){
_start:
{
lean_object* v_res_4224_; 
v_res_4224_ = l_Lean_Compiler_LCNF_Uniqueness_demandsUnique(v_type_4220_, v_a_4221_, v_a_4222_);
lean_dec(v_a_4222_);
lean_dec_ref(v_a_4221_);
return v_res_4224_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v_x_4227_){
_start:
{
lean_object* v___x_4228_; 
v___x_4228_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
return v___x_4228_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_x_4229_){
_start:
{
lean_object* v_res_4230_; 
v_res_4230_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v_x_4229_);
lean_dec(v_x_4229_);
return v_res_4230_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v_x_4231_){
_start:
{
lean_object* v___x_4232_; 
v___x_4232_ = lean_box(0);
return v___x_4232_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_x_4233_){
_start:
{
lean_object* v_res_4234_; 
v_res_4234_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v_x_4233_);
lean_dec(v_x_4233_);
return v_res_4234_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v_x_4237_, lean_object* v_s_4238_){
_start:
{
lean_object* v___x_4239_; 
v___x_4239_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
return v___x_4239_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_x_4240_, lean_object* v_s_4241_){
_start:
{
lean_object* v_res_4242_; 
v_res_4242_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v_x_4240_, v_s_4241_);
lean_dec(v_s_4241_);
lean_dec_ref(v_x_4240_);
return v_res_4242_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v_s_4243_, lean_object* v_x_4244_){
_start:
{
lean_inc(v_s_4243_);
return v_s_4243_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_s_4245_, lean_object* v_x_4246_){
_start:
{
lean_object* v_res_4247_; 
v_res_4247_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v_s_4245_, v_x_4246_);
lean_dec(v_s_4245_);
return v_res_4247_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v_s_4248_){
_start:
{
lean_object* v___x_4250_; 
v___x_4250_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4250_, 0, v_s_4248_);
return v___x_4250_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_s_4251_, lean_object* v___y_4252_){
_start:
{
lean_object* v_res_4253_; 
v_res_4253_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v_s_4251_);
return v_res_4253_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg(lean_object* v_as_4254_, size_t v_sz_4255_, size_t v_i_4256_, lean_object* v_b_4257_){
_start:
{
uint8_t v___x_4259_; 
v___x_4259_ = lean_usize_dec_lt(v_i_4256_, v_sz_4255_);
if (v___x_4259_ == 0)
{
lean_object* v___x_4260_; 
v___x_4260_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4260_, 0, v_b_4257_);
return v___x_4260_;
}
else
{
lean_object* v_a_4261_; lean_object* v___x_4262_; size_t v___x_4263_; size_t v___x_4264_; 
v_a_4261_ = lean_array_uget_borrowed(v_as_4254_, v_i_4256_);
lean_inc(v_a_4261_);
v___x_4262_ = l_Lean_NameSet_insert(v_b_4257_, v_a_4261_);
v___x_4263_ = ((size_t)1ULL);
v___x_4264_ = lean_usize_add(v_i_4256_, v___x_4263_);
v_i_4256_ = v___x_4264_;
v_b_4257_ = v___x_4262_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg___boxed(lean_object* v_as_4266_, lean_object* v_sz_4267_, lean_object* v_i_4268_, lean_object* v_b_4269_, lean_object* v___y_4270_){
_start:
{
size_t v_sz_boxed_4271_; size_t v_i_boxed_4272_; lean_object* v_res_4273_; 
v_sz_boxed_4271_ = lean_unbox_usize(v_sz_4267_);
lean_dec(v_sz_4267_);
v_i_boxed_4272_ = lean_unbox_usize(v_i_4268_);
lean_dec(v_i_4268_);
v_res_4273_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg(v_as_4266_, v_sz_boxed_4271_, v_i_boxed_4272_, v_b_4269_);
lean_dec_ref(v_as_4266_);
return v_res_4273_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2(lean_object* v_as_4274_, size_t v_sz_4275_, size_t v_i_4276_, lean_object* v_b_4277_, lean_object* v___y_4278_, lean_object* v___y_4279_){
_start:
{
uint8_t v___x_4281_; 
v___x_4281_ = lean_usize_dec_lt(v_i_4276_, v_sz_4275_);
if (v___x_4281_ == 0)
{
lean_object* v___x_4282_; 
v___x_4282_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4282_, 0, v_b_4277_);
return v___x_4282_;
}
else
{
lean_object* v_a_4283_; size_t v_sz_4284_; size_t v___x_4285_; lean_object* v___x_4286_; 
v_a_4283_ = lean_array_uget_borrowed(v_as_4274_, v_i_4276_);
v_sz_4284_ = lean_array_size(v_a_4283_);
v___x_4285_ = ((size_t)0ULL);
v___x_4286_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg(v_a_4283_, v_sz_4284_, v___x_4285_, v_b_4277_);
if (lean_obj_tag(v___x_4286_) == 0)
{
lean_object* v_a_4287_; size_t v___x_4288_; size_t v___x_4289_; 
v_a_4287_ = lean_ctor_get(v___x_4286_, 0);
lean_inc(v_a_4287_);
lean_dec_ref_known(v___x_4286_, 1);
v___x_4288_ = ((size_t)1ULL);
v___x_4289_ = lean_usize_add(v_i_4276_, v___x_4288_);
v_i_4276_ = v___x_4289_;
v_b_4277_ = v_a_4287_;
goto _start;
}
else
{
return v___x_4286_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2___boxed(lean_object* v_as_4291_, lean_object* v_sz_4292_, lean_object* v_i_4293_, lean_object* v_b_4294_, lean_object* v___y_4295_, lean_object* v___y_4296_, lean_object* v___y_4297_){
_start:
{
size_t v_sz_boxed_4298_; size_t v_i_boxed_4299_; lean_object* v_res_4300_; 
v_sz_boxed_4298_ = lean_unbox_usize(v_sz_4292_);
lean_dec(v_sz_4292_);
v_i_boxed_4299_ = lean_unbox_usize(v_i_4293_);
lean_dec(v_i_4293_);
v_res_4300_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2(v_as_4291_, v_sz_boxed_4298_, v_i_boxed_4299_, v_b_4294_, v___y_4295_, v___y_4296_);
lean_dec(v___y_4296_);
lean_dec_ref(v___y_4295_);
lean_dec_ref(v_as_4291_);
return v_res_4300_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0(lean_object* v_as_4301_, size_t v_sz_4302_, size_t v_i_4303_, lean_object* v_b_4304_, lean_object* v___y_4305_, lean_object* v___y_4306_){
_start:
{
lean_object* v_a_4309_; uint8_t v___x_4313_; 
v___x_4313_ = lean_usize_dec_lt(v_i_4303_, v_sz_4302_);
if (v___x_4313_ == 0)
{
lean_object* v___x_4314_; 
v___x_4314_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4314_, 0, v_b_4304_);
return v___x_4314_;
}
else
{
lean_object* v_a_4315_; lean_object* v_fst_4316_; lean_object* v_snd_4317_; lean_object* v___x_4318_; 
v_a_4315_ = lean_array_uget_borrowed(v_as_4301_, v_i_4303_);
v_fst_4316_ = lean_ctor_get(v_a_4315_, 0);
v_snd_4317_ = lean_ctor_get(v_a_4315_, 1);
lean_inc(v_snd_4317_);
v___x_4318_ = l_Lean_Compiler_LCNF_Uniqueness_demandsUnique(v_snd_4317_, v___y_4305_, v___y_4306_);
if (lean_obj_tag(v___x_4318_) == 0)
{
lean_object* v_a_4319_; uint8_t v___x_4320_; 
v_a_4319_ = lean_ctor_get(v___x_4318_, 0);
lean_inc(v_a_4319_);
lean_dec_ref_known(v___x_4318_, 1);
v___x_4320_ = lean_unbox(v_a_4319_);
lean_dec(v_a_4319_);
if (v___x_4320_ == 0)
{
v_a_4309_ = v_b_4304_;
goto v___jp_4308_;
}
else
{
lean_object* v___x_4321_; 
lean_inc(v_fst_4316_);
v___x_4321_ = l_Lean_NameSet_insert(v_b_4304_, v_fst_4316_);
v_a_4309_ = v___x_4321_;
goto v___jp_4308_;
}
}
else
{
lean_object* v_a_4322_; lean_object* v___x_4324_; uint8_t v_isShared_4325_; uint8_t v_isSharedCheck_4329_; 
lean_dec(v_b_4304_);
v_a_4322_ = lean_ctor_get(v___x_4318_, 0);
v_isSharedCheck_4329_ = !lean_is_exclusive(v___x_4318_);
if (v_isSharedCheck_4329_ == 0)
{
v___x_4324_ = v___x_4318_;
v_isShared_4325_ = v_isSharedCheck_4329_;
goto v_resetjp_4323_;
}
else
{
lean_inc(v_a_4322_);
lean_dec(v___x_4318_);
v___x_4324_ = lean_box(0);
v_isShared_4325_ = v_isSharedCheck_4329_;
goto v_resetjp_4323_;
}
v_resetjp_4323_:
{
lean_object* v___x_4327_; 
if (v_isShared_4325_ == 0)
{
v___x_4327_ = v___x_4324_;
goto v_reusejp_4326_;
}
else
{
lean_object* v_reuseFailAlloc_4328_; 
v_reuseFailAlloc_4328_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4328_, 0, v_a_4322_);
v___x_4327_ = v_reuseFailAlloc_4328_;
goto v_reusejp_4326_;
}
v_reusejp_4326_:
{
return v___x_4327_;
}
}
}
}
v___jp_4308_:
{
size_t v___x_4310_; size_t v___x_4311_; 
v___x_4310_ = ((size_t)1ULL);
v___x_4311_ = lean_usize_add(v_i_4303_, v___x_4310_);
v_i_4303_ = v___x_4311_;
v_b_4304_ = v_a_4309_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0___boxed(lean_object* v_as_4330_, lean_object* v_sz_4331_, lean_object* v_i_4332_, lean_object* v_b_4333_, lean_object* v___y_4334_, lean_object* v___y_4335_, lean_object* v___y_4336_){
_start:
{
size_t v_sz_boxed_4337_; size_t v_i_boxed_4338_; lean_object* v_res_4339_; 
v_sz_boxed_4337_ = lean_unbox_usize(v_sz_4331_);
lean_dec(v_sz_4331_);
v_i_boxed_4338_ = lean_unbox_usize(v_i_4332_);
lean_dec(v_i_4332_);
v_res_4339_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0(v_as_4330_, v_sz_boxed_4337_, v_i_boxed_4338_, v_b_4333_, v___y_4334_, v___y_4335_);
lean_dec(v___y_4335_);
lean_dec_ref(v___y_4334_);
lean_dec_ref(v_as_4330_);
return v_res_4339_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3(lean_object* v_as_4340_, size_t v_sz_4341_, size_t v_i_4342_, lean_object* v_b_4343_, lean_object* v___y_4344_, lean_object* v___y_4345_){
_start:
{
uint8_t v___x_4347_; 
v___x_4347_ = lean_usize_dec_lt(v_i_4342_, v_sz_4341_);
if (v___x_4347_ == 0)
{
lean_object* v___x_4348_; 
v___x_4348_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4348_, 0, v_b_4343_);
return v___x_4348_;
}
else
{
lean_object* v_a_4349_; size_t v_sz_4350_; size_t v___x_4351_; lean_object* v___x_4352_; 
v_a_4349_ = lean_array_uget_borrowed(v_as_4340_, v_i_4342_);
v_sz_4350_ = lean_array_size(v_a_4349_);
v___x_4351_ = ((size_t)0ULL);
v___x_4352_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__0(v_a_4349_, v_sz_4350_, v___x_4351_, v_b_4343_, v___y_4344_, v___y_4345_);
if (lean_obj_tag(v___x_4352_) == 0)
{
lean_object* v_a_4353_; size_t v___x_4354_; size_t v___x_4355_; 
v_a_4353_ = lean_ctor_get(v___x_4352_, 0);
lean_inc(v_a_4353_);
lean_dec_ref_known(v___x_4352_, 1);
v___x_4354_ = ((size_t)1ULL);
v___x_4355_ = lean_usize_add(v_i_4342_, v___x_4354_);
v_i_4342_ = v___x_4355_;
v_b_4343_ = v_a_4353_;
goto _start;
}
else
{
return v___x_4352_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3___boxed(lean_object* v_as_4357_, lean_object* v_sz_4358_, lean_object* v_i_4359_, lean_object* v_b_4360_, lean_object* v___y_4361_, lean_object* v___y_4362_, lean_object* v___y_4363_){
_start:
{
size_t v_sz_boxed_4364_; size_t v_i_boxed_4365_; lean_object* v_res_4366_; 
v_sz_boxed_4364_ = lean_unbox_usize(v_sz_4358_);
lean_dec(v_sz_4358_);
v_i_boxed_4365_ = lean_unbox_usize(v_i_4359_);
lean_dec(v_i_4359_);
v_res_4366_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3(v_as_4357_, v_sz_boxed_4364_, v_i_boxed_4365_, v_b_4360_, v___y_4361_, v___y_4362_);
lean_dec(v___y_4362_);
lean_dec_ref(v___y_4361_);
lean_dec_ref(v_as_4357_);
return v_res_4366_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v___x_4367_, lean_object* v_s_4368_, lean_object* v___x_4369_, lean_object* v___y_4370_, lean_object* v___y_4371_){
_start:
{
lean_object* v___x_4373_; lean_object* v_env_4374_; lean_object* v___x_4375_; lean_object* v_toEnvExtension_4376_; lean_object* v_asyncMode_4377_; lean_object* v___x_4378_; uint8_t v___x_4379_; lean_object* v___x_4380_; lean_object* v_importedEntries_4381_; size_t v_sz_4382_; size_t v___x_4383_; lean_object* v___x_4384_; 
v___x_4373_ = lean_st_ref_get(v___y_4371_);
v_env_4374_ = lean_ctor_get(v___x_4373_, 0);
lean_inc_ref_n(v_env_4374_, 2);
lean_dec(v___x_4373_);
v___x_4375_ = l_Lean_Compiler_LCNF_Uniqueness_demandExt;
v_toEnvExtension_4376_ = lean_ctor_get(v___x_4375_, 0);
v_asyncMode_4377_ = lean_ctor_get(v_toEnvExtension_4376_, 2);
v___x_4378_ = lean_box(0);
v___x_4379_ = 0;
v___x_4380_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_4367_, v_toEnvExtension_4376_, v_env_4374_, v_asyncMode_4377_, v___x_4378_, v___x_4379_);
v_importedEntries_4381_ = lean_ctor_get(v___x_4380_, 0);
lean_inc_ref(v_importedEntries_4381_);
lean_dec(v___x_4380_);
v_sz_4382_ = lean_array_size(v_importedEntries_4381_);
v___x_4383_ = ((size_t)0ULL);
v___x_4384_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__2(v_importedEntries_4381_, v_sz_4382_, v___x_4383_, v_s_4368_, v___y_4370_, v___y_4371_);
lean_dec_ref(v_importedEntries_4381_);
if (lean_obj_tag(v___x_4384_) == 0)
{
lean_object* v_a_4385_; lean_object* v___x_4386_; lean_object* v_toEnvExtension_4387_; lean_object* v_asyncMode_4388_; lean_object* v___x_4389_; lean_object* v_importedEntries_4390_; size_t v_sz_4391_; lean_object* v___x_4392_; 
v_a_4385_ = lean_ctor_get(v___x_4384_, 0);
lean_inc(v_a_4385_);
lean_dec_ref_known(v___x_4384_, 1);
v___x_4386_ = l_Lean_uniqueSigExt;
v_toEnvExtension_4387_ = lean_ctor_get(v___x_4386_, 0);
v_asyncMode_4388_ = lean_ctor_get(v_toEnvExtension_4387_, 2);
v___x_4389_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_4369_, v_toEnvExtension_4387_, v_env_4374_, v_asyncMode_4388_, v___x_4378_, v___x_4379_);
v_importedEntries_4390_ = lean_ctor_get(v___x_4389_, 0);
lean_inc_ref(v_importedEntries_4390_);
lean_dec(v___x_4389_);
v_sz_4391_ = lean_array_size(v_importedEntries_4390_);
v___x_4392_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__3(v_importedEntries_4390_, v_sz_4391_, v___x_4383_, v_a_4385_, v___y_4370_, v___y_4371_);
lean_dec_ref(v_importedEntries_4390_);
return v___x_4392_;
}
else
{
lean_dec_ref(v_env_4374_);
return v___x_4384_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v___x_4393_, lean_object* v_s_4394_, lean_object* v___x_4395_, lean_object* v___y_4396_, lean_object* v___y_4397_, lean_object* v___y_4398_){
_start:
{
lean_object* v_res_4399_; 
v_res_4399_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v___x_4393_, v_s_4394_, v___x_4395_, v___y_4396_, v___y_4397_);
lean_dec(v___y_4397_);
lean_dec_ref(v___y_4396_);
lean_dec_ref(v___x_4395_);
lean_dec_ref(v___x_4393_);
return v_res_4399_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(lean_object* v___f_4400_, lean_object* v_x_4401_, lean_object* v___y_4402_){
_start:
{
lean_object* v___x_4404_; 
v___x_4404_ = l_Lean_ImportM_runCoreM___redArg(v___f_4400_, v___y_4402_);
return v___x_4404_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v___f_4405_, lean_object* v_x_4406_, lean_object* v___y_4407_, lean_object* v___y_4408_){
_start:
{
lean_object* v_res_4409_; 
v_res_4409_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(v___f_4405_, v_x_4406_, v___y_4407_);
lean_dec_ref(v___y_4407_);
lean_dec_ref(v_x_4406_);
return v_res_4409_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___x_4417_; lean_object* v___x_4418_; 
v___x_4417_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___x_4418_ = l_Lean_instInhabitedPersistentEnvExtensionState___redArg(v___x_4417_);
return v___x_4418_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___x_4419_; lean_object* v___x_4420_; 
v___x_4419_ = lean_box(1);
v___x_4420_ = l_Lean_instInhabitedPersistentEnvExtensionState___redArg(v___x_4419_);
return v___x_4420_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v_s_4428_; lean_object* v___f_4429_; 
v_s_4428_ = l_Lean_NameSet_empty;
v___f_4429_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__4_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed), 2, 1);
lean_closure_set(v___f_4429_, 0, v_s_4428_);
return v___f_4429_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___x_4430_; lean_object* v_s_4431_; lean_object* v___x_4432_; lean_object* v___f_4433_; 
v___x_4430_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v_s_4431_ = l_Lean_NameSet_empty;
v___x_4432_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___f_4433_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__5_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed), 6, 3);
lean_closure_set(v___f_4433_, 0, v___x_4432_);
lean_closure_set(v___f_4433_, 1, v_s_4431_);
lean_closure_set(v___f_4433_, 2, v___x_4430_);
return v___f_4433_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___f_4434_; lean_object* v___f_4435_; 
v___f_4434_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__10_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___f_4435_ = lean_alloc_closure((void*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___lam__6_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed), 4, 1);
lean_closure_set(v___f_4435_, 0, v___f_4434_);
return v___f_4435_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
uint8_t v___x_4436_; lean_object* v___x_4437_; lean_object* v___x_4438_; lean_object* v___f_4439_; lean_object* v___f_4440_; lean_object* v___f_4441_; lean_object* v___f_4442_; lean_object* v___f_4443_; lean_object* v___x_4444_; lean_object* v___x_4445_; 
v___x_4436_ = 0;
v___x_4437_ = lean_box(0);
v___x_4438_ = lean_box(1);
v___f_4439_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__1_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___f_4440_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__2_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___f_4441_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__3_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___f_4442_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__11_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___f_4443_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__9_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___x_4444_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__8_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___x_4445_ = lean_alloc_ctor(0, 8, 2);
lean_ctor_set(v___x_4445_, 0, v___x_4444_);
lean_ctor_set(v___x_4445_, 1, v___f_4443_);
lean_ctor_set(v___x_4445_, 2, v___f_4442_);
lean_ctor_set(v___x_4445_, 3, v___f_4441_);
lean_ctor_set(v___x_4445_, 4, v___f_4440_);
lean_ctor_set(v___x_4445_, 5, v___f_4439_);
lean_ctor_set(v___x_4445_, 6, v___x_4438_);
lean_ctor_set(v___x_4445_, 7, v___x_4437_);
lean_ctor_set_uint8(v___x_4445_, sizeof(void*)*8, v___x_4436_);
lean_ctor_set_uint8(v___x_4445_, sizeof(void*)*8 + 1, v___x_4436_);
return v___x_4445_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(void){
_start:
{
lean_object* v___f_4446_; lean_object* v___x_4447_; lean_object* v___x_4448_; 
v___f_4446_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__0_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_));
v___x_4447_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__12_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___x_4448_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_4448_, 0, v___x_4447_);
lean_ctor_set(v___x_4448_, 1, v___f_4446_);
return v___x_4448_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_(){
_start:
{
lean_object* v___x_4450_; lean_object* v___x_4451_; 
v___x_4450_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_, &l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn___closed__13_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_);
v___x_4451_ = l_Lean_registerPersistentEnvExtensionUnsafe___redArg(v___x_4450_);
return v___x_4451_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2____boxed(lean_object* v_a_4452_){
_start:
{
lean_object* v_res_4453_; 
v_res_4453_ = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_();
return v_res_4453_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1(lean_object* v_as_4454_, size_t v_sz_4455_, size_t v_i_4456_, lean_object* v_b_4457_, lean_object* v___y_4458_, lean_object* v___y_4459_){
_start:
{
lean_object* v___x_4461_; 
v___x_4461_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___redArg(v_as_4454_, v_sz_4455_, v_i_4456_, v_b_4457_);
return v___x_4461_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1___boxed(lean_object* v_as_4462_, lean_object* v_sz_4463_, lean_object* v_i_4464_, lean_object* v_b_4465_, lean_object* v___y_4466_, lean_object* v___y_4467_, lean_object* v___y_4468_){
_start:
{
size_t v_sz_boxed_4469_; size_t v_i_boxed_4470_; lean_object* v_res_4471_; 
v_sz_boxed_4469_ = lean_unbox_usize(v_sz_4463_);
lean_dec(v_sz_4463_);
v_i_boxed_4470_ = lean_unbox_usize(v_i_4464_);
lean_dec(v_i_4464_);
v_res_4471_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00__private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2__spec__1(v_as_4462_, v_sz_boxed_4469_, v_i_boxed_4470_, v_b_4465_, v___y_4466_, v___y_4467_);
lean_dec(v___y_4467_);
lean_dec_ref(v___y_4466_);
lean_dec_ref(v_as_4462_);
return v_res_4471_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg(lean_object* v_a_4472_){
_start:
{
lean_object* v___x_4474_; lean_object* v___x_4475_; lean_object* v_env_4476_; lean_object* v___x_4477_; lean_object* v_toEnvExtension_4478_; lean_object* v_asyncMode_4479_; lean_object* v___x_4480_; lean_object* v_toEnvExtension_4481_; lean_object* v_asyncMode_4482_; lean_object* v___x_4483_; uint8_t v___x_4484_; lean_object* v___x_4485_; lean_object* v___x_4486_; lean_object* v___x_4487_; lean_object* v___x_4488_; lean_object* v___x_4489_; lean_object* v___x_4490_; lean_object* v___x_4491_; 
v___x_4474_ = lean_box(1);
v___x_4475_ = lean_st_ref_get(v_a_4472_);
v_env_4476_ = lean_ctor_get(v___x_4475_, 0);
lean_inc_ref_n(v_env_4476_, 3);
lean_dec(v___x_4475_);
v___x_4477_ = l_Lean_Compiler_LCNF_Uniqueness_importedAskExt;
v_toEnvExtension_4478_ = lean_ctor_get(v___x_4477_, 0);
v_asyncMode_4479_ = lean_ctor_get(v_toEnvExtension_4478_, 2);
v___x_4480_ = l_Lean_Compiler_LCNF_Uniqueness_demandExt;
v_toEnvExtension_4481_ = lean_ctor_get(v___x_4480_, 0);
v_asyncMode_4482_ = lean_ctor_get(v_toEnvExtension_4481_, 2);
v___x_4483_ = lean_box(0);
v___x_4484_ = 0;
v___x_4485_ = l_Lean_PersistentEnvExtension_getState___redArg(v___x_4474_, v___x_4477_, v_env_4476_, v_asyncMode_4479_, v___x_4483_, v___x_4484_);
v___x_4486_ = l_Lean_SimplePersistentEnvExtension_getState___redArg(v___x_4474_, v___x_4480_, v_env_4476_, v_asyncMode_4482_, v___x_4483_);
v___x_4487_ = l_Lean_uniqueSigExt;
v___x_4488_ = lean_box(0);
v___x_4489_ = l_Lean_PersistentEnvExtension_getState___redArg(v___x_4474_, v___x_4487_, v_env_4476_, v___x_4488_, v___x_4483_, v___x_4484_);
v___x_4490_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_4490_, 0, v___x_4485_);
lean_ctor_set(v___x_4490_, 1, v___x_4486_);
lean_ctor_set(v___x_4490_, 2, v___x_4489_);
v___x_4491_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4491_, 0, v___x_4490_);
return v___x_4491_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg___boxed(lean_object* v_a_4492_, lean_object* v_a_4493_){
_start:
{
lean_object* v_res_4494_; 
v_res_4494_ = l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg(v_a_4492_);
lean_dec(v_a_4492_);
return v_res_4494_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking(lean_object* v_a_4495_, lean_object* v_a_4496_){
_start:
{
lean_object* v___x_4498_; 
v___x_4498_ = l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg(v_a_4496_);
return v___x_4498_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_getAsking___boxed(lean_object* v_a_4499_, lean_object* v_a_4500_, lean_object* v_a_4501_){
_start:
{
lean_object* v_res_4502_; 
v_res_4502_ = l_Lean_Compiler_LCNF_Uniqueness_getAsking(v_a_4499_, v_a_4500_);
lean_dec(v_a_4500_);
lean_dec_ref(v_a_4499_);
return v_res_4502_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain(lean_object* v_a_4506_, lean_object* v_declName_4507_){
_start:
{
lean_object* v___x_4508_; uint8_t v___x_4509_; 
v___x_4508_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___closed__1));
v___x_4509_ = lean_name_eq(v_declName_4507_, v___x_4508_);
if (v___x_4509_ == 0)
{
lean_object* v_imported_4510_; lean_object* v_tags_4511_; uint8_t v___x_4512_; 
v_imported_4510_ = lean_ctor_get(v_a_4506_, 0);
v_tags_4511_ = lean_ctor_get(v_a_4506_, 1);
v___x_4512_ = l_Lean_NameSet_contains(v_imported_4510_, v_declName_4507_);
if (v___x_4512_ == 0)
{
uint8_t v___x_4513_; 
v___x_4513_ = l_Lean_NameSet_contains(v_tags_4511_, v_declName_4507_);
return v___x_4513_;
}
else
{
return v___x_4512_;
}
}
else
{
return v___x_4509_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain___boxed(lean_object* v_a_4514_, lean_object* v_declName_4515_){
_start:
{
uint8_t v_res_4516_; lean_object* v_r_4517_; 
v_res_4516_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain(v_a_4514_, v_declName_4515_);
lean_dec(v_declName_4515_);
lean_dec_ref(v_a_4514_);
v_r_4517_ = lean_box(v_res_4516_);
return v_r_4517_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asks(lean_object* v_a_4518_, lean_object* v_declName_4519_, lean_object* v_a_4520_, lean_object* v_a_4521_){
_start:
{
uint8_t v___x_4523_; 
v___x_4523_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain(v_a_4518_, v_declName_4519_);
if (v___x_4523_ == 0)
{
lean_object* v_sigs_4524_; lean_object* v___x_4525_; 
v_sigs_4524_ = lean_ctor_get(v_a_4518_, 2);
v___x_4525_ = l_Std_DTreeMap_Internal_Impl_Const_get_x3f___at___00Lean_NameMap_find_x3f_spec__0___redArg(v_sigs_4524_, v_declName_4519_);
if (lean_obj_tag(v___x_4525_) == 0)
{
lean_object* v___x_4526_; lean_object* v___x_4527_; 
v___x_4526_ = lean_box(v___x_4523_);
v___x_4527_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4527_, 0, v___x_4526_);
return v___x_4527_;
}
else
{
lean_object* v_val_4528_; lean_object* v___x_4529_; 
v_val_4528_ = lean_ctor_get(v___x_4525_, 0);
lean_inc(v_val_4528_);
lean_dec_ref_known(v___x_4525_, 1);
v___x_4529_ = l_Lean_Compiler_LCNF_Uniqueness_demandsUnique(v_val_4528_, v_a_4520_, v_a_4521_);
return v___x_4529_;
}
}
else
{
lean_object* v___x_4530_; lean_object* v___x_4531_; 
v___x_4530_ = lean_box(v___x_4523_);
v___x_4531_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4531_, 0, v___x_4530_);
return v___x_4531_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asks___boxed(lean_object* v_a_4532_, lean_object* v_declName_4533_, lean_object* v_a_4534_, lean_object* v_a_4535_, lean_object* v_a_4536_){
_start:
{
lean_object* v_res_4537_; 
v_res_4537_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asks(v_a_4532_, v_declName_4533_, v_a_4534_, v_a_4535_);
lean_dec(v_a_4535_);
lean_dec_ref(v_a_4534_);
lean_dec(v_declName_4533_);
lean_dec_ref(v_a_4532_);
return v_res_4537_;
}
}
LEAN_EXPORT uint8_t l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0(lean_object* v_a_4538_, lean_object* v_x_4539_){
_start:
{
if (lean_obj_tag(v_x_4539_) == 4)
{
lean_object* v_declName_4540_; uint8_t v___x_4541_; 
v_declName_4540_ = lean_ctor_get(v_x_4539_, 0);
v___x_4541_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksPlain(v_a_4538_, v_declName_4540_);
return v___x_4541_;
}
else
{
uint8_t v___x_4542_; 
v___x_4542_ = 0;
return v___x_4542_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0___boxed(lean_object* v_a_4543_, lean_object* v_x_4544_){
_start:
{
uint8_t v_res_4545_; lean_object* v_r_4546_; 
v_res_4545_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0(v_a_4543_, v_x_4544_);
lean_dec_ref(v_x_4544_);
lean_dec_ref(v_a_4543_);
v_r_4546_ = lean_box(v_res_4545_);
return v_r_4546_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0(lean_object* v_a_4547_, lean_object* v_as_4548_, size_t v_i_4549_, size_t v_stop_4550_, lean_object* v___y_4551_, lean_object* v___y_4552_){
_start:
{
uint8_t v___x_4554_; 
v___x_4554_ = lean_usize_dec_eq(v_i_4549_, v_stop_4550_);
if (v___x_4554_ == 0)
{
uint8_t v___x_4555_; lean_object* v___x_4556_; lean_object* v___x_4557_; 
v___x_4555_ = 1;
v___x_4556_ = lean_array_uget_borrowed(v_as_4548_, v_i_4549_);
v___x_4557_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asks(v_a_4547_, v___x_4556_, v___y_4551_, v___y_4552_);
if (lean_obj_tag(v___x_4557_) == 0)
{
lean_object* v_a_4558_; lean_object* v___x_4560_; uint8_t v_isShared_4561_; uint8_t v_isSharedCheck_4570_; 
v_a_4558_ = lean_ctor_get(v___x_4557_, 0);
v_isSharedCheck_4570_ = !lean_is_exclusive(v___x_4557_);
if (v_isSharedCheck_4570_ == 0)
{
v___x_4560_ = v___x_4557_;
v_isShared_4561_ = v_isSharedCheck_4570_;
goto v_resetjp_4559_;
}
else
{
lean_inc(v_a_4558_);
lean_dec(v___x_4557_);
v___x_4560_ = lean_box(0);
v_isShared_4561_ = v_isSharedCheck_4570_;
goto v_resetjp_4559_;
}
v_resetjp_4559_:
{
uint8_t v___x_4562_; 
v___x_4562_ = lean_unbox(v_a_4558_);
lean_dec(v_a_4558_);
if (v___x_4562_ == 0)
{
size_t v___x_4563_; size_t v___x_4564_; 
lean_del_object(v___x_4560_);
v___x_4563_ = ((size_t)1ULL);
v___x_4564_ = lean_usize_add(v_i_4549_, v___x_4563_);
v_i_4549_ = v___x_4564_;
goto _start;
}
else
{
lean_object* v___x_4566_; lean_object* v___x_4568_; 
v___x_4566_ = lean_box(v___x_4555_);
if (v_isShared_4561_ == 0)
{
lean_ctor_set(v___x_4560_, 0, v___x_4566_);
v___x_4568_ = v___x_4560_;
goto v_reusejp_4567_;
}
else
{
lean_object* v_reuseFailAlloc_4569_; 
v_reuseFailAlloc_4569_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4569_, 0, v___x_4566_);
v___x_4568_ = v_reuseFailAlloc_4569_;
goto v_reusejp_4567_;
}
v_reusejp_4567_:
{
return v___x_4568_;
}
}
}
}
else
{
return v___x_4557_;
}
}
else
{
uint8_t v___x_4571_; lean_object* v___x_4572_; lean_object* v___x_4573_; 
v___x_4571_ = 0;
v___x_4572_ = lean_box(v___x_4571_);
v___x_4573_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4573_, 0, v___x_4572_);
return v___x_4573_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0___boxed(lean_object* v_a_4574_, lean_object* v_as_4575_, lean_object* v_i_4576_, lean_object* v_stop_4577_, lean_object* v___y_4578_, lean_object* v___y_4579_, lean_object* v___y_4580_){
_start:
{
size_t v_i_boxed_4581_; size_t v_stop_boxed_4582_; lean_object* v_res_4583_; 
v_i_boxed_4581_ = lean_unbox_usize(v_i_4576_);
lean_dec(v_i_4576_);
v_stop_boxed_4582_ = lean_unbox_usize(v_stop_4577_);
lean_dec(v_stop_4577_);
v_res_4583_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0(v_a_4574_, v_as_4575_, v_i_boxed_4581_, v_stop_boxed_4582_, v___y_4578_, v___y_4579_);
lean_dec(v___y_4579_);
lean_dec_ref(v___y_4578_);
lean_dec_ref(v_as_4575_);
lean_dec_ref(v_a_4574_);
return v_res_4583_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn(lean_object* v_a_4584_, lean_object* v_e_4585_, lean_object* v_a_4586_, lean_object* v_a_4587_){
_start:
{
lean_object* v___f_4589_; lean_object* v_plain_4590_; 
lean_inc_ref(v_a_4584_);
v___f_4589_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___lam__0___boxed), 2, 1);
lean_closure_set(v___f_4589_, 0, v_a_4584_);
v_plain_4590_ = lean_find_expr(v___f_4589_, v_e_4585_);
lean_dec_ref(v___f_4589_);
if (lean_obj_tag(v_plain_4590_) == 0)
{
lean_object* v_sigs_4591_; 
v_sigs_4591_ = lean_ctor_get(v_a_4584_, 2);
if (lean_obj_tag(v_sigs_4591_) == 0)
{
lean_object* v___x_4592_; lean_object* v___x_4593_; lean_object* v___x_4594_; uint8_t v___x_4595_; 
v___x_4592_ = l_Lean_Expr_getUsedConstants(v_e_4585_);
v___x_4593_ = lean_unsigned_to_nat(0u);
v___x_4594_ = lean_array_get_size(v___x_4592_);
v___x_4595_ = lean_nat_dec_lt(v___x_4593_, v___x_4594_);
if (v___x_4595_ == 0)
{
lean_object* v___x_4596_; lean_object* v___x_4597_; 
lean_dec_ref(v___x_4592_);
lean_dec_ref(v_a_4584_);
v___x_4596_ = lean_box(v___x_4595_);
v___x_4597_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4597_, 0, v___x_4596_);
return v___x_4597_;
}
else
{
if (v___x_4595_ == 0)
{
lean_object* v___x_4598_; lean_object* v___x_4599_; 
lean_dec_ref(v___x_4592_);
lean_dec_ref(v_a_4584_);
v___x_4598_ = lean_box(v___x_4595_);
v___x_4599_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4599_, 0, v___x_4598_);
return v___x_4599_;
}
else
{
size_t v___x_4600_; size_t v___x_4601_; lean_object* v___x_4602_; 
v___x_4600_ = ((size_t)0ULL);
v___x_4601_ = lean_usize_of_nat(v___x_4594_);
v___x_4602_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Compiler_LCNF_Uniqueness_Asking_asksIn_spec__0(v_a_4584_, v___x_4592_, v___x_4600_, v___x_4601_, v_a_4586_, v_a_4587_);
lean_dec_ref(v___x_4592_);
lean_dec_ref(v_a_4584_);
return v___x_4602_;
}
}
}
else
{
uint8_t v___x_4603_; lean_object* v___x_4604_; lean_object* v___x_4605_; 
lean_dec_ref(v_e_4585_);
lean_dec_ref(v_a_4584_);
v___x_4603_ = 0;
v___x_4604_ = lean_box(v___x_4603_);
v___x_4605_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4605_, 0, v___x_4604_);
return v___x_4605_;
}
}
else
{
lean_object* v___x_4607_; uint8_t v_isShared_4608_; uint8_t v_isSharedCheck_4614_; 
lean_dec_ref(v_e_4585_);
lean_dec_ref(v_a_4584_);
v_isSharedCheck_4614_ = !lean_is_exclusive(v_plain_4590_);
if (v_isSharedCheck_4614_ == 0)
{
lean_object* v_unused_4615_; 
v_unused_4615_ = lean_ctor_get(v_plain_4590_, 0);
lean_dec(v_unused_4615_);
v___x_4607_ = v_plain_4590_;
v_isShared_4608_ = v_isSharedCheck_4614_;
goto v_resetjp_4606_;
}
else
{
lean_dec(v_plain_4590_);
v___x_4607_ = lean_box(0);
v_isShared_4608_ = v_isSharedCheck_4614_;
goto v_resetjp_4606_;
}
v_resetjp_4606_:
{
uint8_t v___x_4609_; lean_object* v___x_4610_; lean_object* v___x_4612_; 
v___x_4609_ = 1;
v___x_4610_ = lean_box(v___x_4609_);
if (v_isShared_4608_ == 0)
{
lean_ctor_set_tag(v___x_4607_, 0);
lean_ctor_set(v___x_4607_, 0, v___x_4610_);
v___x_4612_ = v___x_4607_;
goto v_reusejp_4611_;
}
else
{
lean_object* v_reuseFailAlloc_4613_; 
v_reuseFailAlloc_4613_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4613_, 0, v___x_4610_);
v___x_4612_ = v_reuseFailAlloc_4613_;
goto v_reusejp_4611_;
}
v_reusejp_4611_:
{
return v___x_4612_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn___boxed(lean_object* v_a_4616_, lean_object* v_e_4617_, lean_object* v_a_4618_, lean_object* v_a_4619_, lean_object* v_a_4620_){
_start:
{
lean_object* v_res_4621_; 
v_res_4621_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn(v_a_4616_, v_e_4617_, v_a_4618_, v_a_4619_);
lean_dec(v_a_4619_);
lean_dec_ref(v_a_4618_);
return v_res_4621_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg___lam__0(lean_object* v_declNames_4622_, lean_object* v_s_4623_){
_start:
{
lean_object* v_layouts_4624_; lean_object* v_contracts_4625_; lean_object* v_markedDefs_4626_; lean_object* v_uniqueResults_4627_; lean_object* v___x_4629_; uint8_t v_isShared_4630_; uint8_t v_isSharedCheck_4635_; 
v_layouts_4624_ = lean_ctor_get(v_s_4623_, 0);
v_contracts_4625_ = lean_ctor_get(v_s_4623_, 1);
v_markedDefs_4626_ = lean_ctor_get(v_s_4623_, 4);
v_uniqueResults_4627_ = lean_ctor_get(v_s_4623_, 5);
v_isSharedCheck_4635_ = !lean_is_exclusive(v_s_4623_);
if (v_isSharedCheck_4635_ == 0)
{
lean_object* v_unused_4636_; lean_object* v_unused_4637_; 
v_unused_4636_ = lean_ctor_get(v_s_4623_, 3);
lean_dec(v_unused_4636_);
v_unused_4637_ = lean_ctor_get(v_s_4623_, 2);
lean_dec(v_unused_4637_);
v___x_4629_ = v_s_4623_;
v_isShared_4630_ = v_isSharedCheck_4635_;
goto v_resetjp_4628_;
}
else
{
lean_inc(v_uniqueResults_4627_);
lean_inc(v_markedDefs_4626_);
lean_inc(v_contracts_4625_);
lean_inc(v_layouts_4624_);
lean_dec(v_s_4623_);
v___x_4629_ = lean_box(0);
v_isShared_4630_ = v_isSharedCheck_4635_;
goto v_resetjp_4628_;
}
v_resetjp_4628_:
{
lean_object* v___x_4631_; lean_object* v___x_4633_; 
v___x_4631_ = lean_box(0);
if (v_isShared_4630_ == 0)
{
lean_ctor_set(v___x_4629_, 3, v___x_4631_);
lean_ctor_set(v___x_4629_, 2, v_declNames_4622_);
v___x_4633_ = v___x_4629_;
goto v_reusejp_4632_;
}
else
{
lean_object* v_reuseFailAlloc_4634_; 
v_reuseFailAlloc_4634_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_4634_, 0, v_layouts_4624_);
lean_ctor_set(v_reuseFailAlloc_4634_, 1, v_contracts_4625_);
lean_ctor_set(v_reuseFailAlloc_4634_, 2, v_declNames_4622_);
lean_ctor_set(v_reuseFailAlloc_4634_, 3, v___x_4631_);
lean_ctor_set(v_reuseFailAlloc_4634_, 4, v_markedDefs_4626_);
lean_ctor_set(v_reuseFailAlloc_4634_, 5, v_uniqueResults_4627_);
v___x_4633_ = v_reuseFailAlloc_4634_;
goto v_reusejp_4632_;
}
v_reusejp_4632_:
{
return v___x_4633_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg(lean_object* v_declNames_4638_, lean_object* v_a_4639_){
_start:
{
lean_object* v___f_4641_; lean_object* v___x_4642_; lean_object* v_env_4643_; lean_object* v_nextMacroScope_4644_; lean_object* v_ngen_4645_; lean_object* v_auxDeclNGen_4646_; lean_object* v_traceState_4647_; lean_object* v_recordedDeps_4648_; lean_object* v_messages_4649_; lean_object* v_infoState_4650_; lean_object* v_snapshotTasks_4651_; lean_object* v___x_4653_; uint8_t v_isShared_4654_; uint8_t v_isSharedCheck_4672_; 
v___f_4641_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg___lam__0), 2, 1);
lean_closure_set(v___f_4641_, 0, v_declNames_4638_);
v___x_4642_ = lean_st_ref_take(v_a_4639_);
v_env_4643_ = lean_ctor_get(v___x_4642_, 0);
v_nextMacroScope_4644_ = lean_ctor_get(v___x_4642_, 1);
v_ngen_4645_ = lean_ctor_get(v___x_4642_, 2);
v_auxDeclNGen_4646_ = lean_ctor_get(v___x_4642_, 3);
v_traceState_4647_ = lean_ctor_get(v___x_4642_, 4);
v_recordedDeps_4648_ = lean_ctor_get(v___x_4642_, 6);
v_messages_4649_ = lean_ctor_get(v___x_4642_, 7);
v_infoState_4650_ = lean_ctor_get(v___x_4642_, 8);
v_snapshotTasks_4651_ = lean_ctor_get(v___x_4642_, 9);
v_isSharedCheck_4672_ = !lean_is_exclusive(v___x_4642_);
if (v_isSharedCheck_4672_ == 0)
{
lean_object* v_unused_4673_; 
v_unused_4673_ = lean_ctor_get(v___x_4642_, 5);
lean_dec(v_unused_4673_);
v___x_4653_ = v___x_4642_;
v_isShared_4654_ = v_isSharedCheck_4672_;
goto v_resetjp_4652_;
}
else
{
lean_inc(v_snapshotTasks_4651_);
lean_inc(v_infoState_4650_);
lean_inc(v_messages_4649_);
lean_inc(v_recordedDeps_4648_);
lean_inc(v_traceState_4647_);
lean_inc(v_auxDeclNGen_4646_);
lean_inc(v_ngen_4645_);
lean_inc(v_nextMacroScope_4644_);
lean_inc(v_env_4643_);
lean_dec(v___x_4642_);
v___x_4653_ = lean_box(0);
v_isShared_4654_ = v_isSharedCheck_4672_;
goto v_resetjp_4652_;
}
v_resetjp_4652_:
{
lean_object* v___x_4655_; lean_object* v_asyncMode_4656_; uint8_t v_logWrites_4657_; lean_object* v___x_4658_; lean_object* v___y_4660_; lean_object* v___x_4667_; uint8_t v___x_4668_; 
v___x_4655_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_4656_ = lean_ctor_get(v___x_4655_, 2);
v_logWrites_4657_ = lean_ctor_get_uint8(v___x_4655_, sizeof(void*)*6);
v___x_4658_ = lean_box(0);
v___x_4667_ = lean_box(0);
v___x_4668_ = 1;
if (v_logWrites_4657_ == 0)
{
lean_object* v___x_4669_; 
v___x_4669_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4655_, v_env_4643_, v___f_4641_, v_asyncMode_4656_, v___x_4667_, v___x_4668_);
v___y_4660_ = v___x_4669_;
goto v___jp_4659_;
}
else
{
lean_object* v___x_4670_; lean_object* v___x_4671_; 
v___x_4670_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_4655_, v_env_4643_);
lean_dec_ref(v_env_4643_);
v___x_4671_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4655_, v___x_4670_, v___f_4641_, v_asyncMode_4656_, v___x_4667_, v___x_4668_);
v___y_4660_ = v___x_4671_;
goto v___jp_4659_;
}
v___jp_4659_:
{
lean_object* v___x_4661_; lean_object* v___x_4663_; 
v___x_4661_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
if (v_isShared_4654_ == 0)
{
lean_ctor_set(v___x_4653_, 5, v___x_4661_);
lean_ctor_set(v___x_4653_, 0, v___y_4660_);
v___x_4663_ = v___x_4653_;
goto v_reusejp_4662_;
}
else
{
lean_object* v_reuseFailAlloc_4666_; 
v_reuseFailAlloc_4666_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_4666_, 0, v___y_4660_);
lean_ctor_set(v_reuseFailAlloc_4666_, 1, v_nextMacroScope_4644_);
lean_ctor_set(v_reuseFailAlloc_4666_, 2, v_ngen_4645_);
lean_ctor_set(v_reuseFailAlloc_4666_, 3, v_auxDeclNGen_4646_);
lean_ctor_set(v_reuseFailAlloc_4666_, 4, v_traceState_4647_);
lean_ctor_set(v_reuseFailAlloc_4666_, 5, v___x_4661_);
lean_ctor_set(v_reuseFailAlloc_4666_, 6, v_recordedDeps_4648_);
lean_ctor_set(v_reuseFailAlloc_4666_, 7, v_messages_4649_);
lean_ctor_set(v_reuseFailAlloc_4666_, 8, v_infoState_4650_);
lean_ctor_set(v_reuseFailAlloc_4666_, 9, v_snapshotTasks_4651_);
v___x_4663_ = v_reuseFailAlloc_4666_;
goto v_reusejp_4662_;
}
v_reusejp_4662_:
{
lean_object* v___x_4664_; lean_object* v___x_4665_; 
v___x_4664_ = lean_st_ref_put(v_a_4639_, v___x_4663_);
v___x_4665_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4665_, 0, v___x_4658_);
return v___x_4665_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg___boxed(lean_object* v_declNames_4674_, lean_object* v_a_4675_, lean_object* v_a_4676_){
_start:
{
lean_object* v_res_4677_; 
v_res_4677_ = l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg(v_declNames_4674_, v_a_4675_);
lean_dec(v_a_4675_);
return v_res_4677_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch(lean_object* v_declNames_4678_, lean_object* v_a_4679_, lean_object* v_a_4680_){
_start:
{
lean_object* v___x_4682_; 
v___x_4682_ = l_Lean_Compiler_LCNF_Uniqueness_setBatch___redArg(v_declNames_4678_, v_a_4680_);
return v___x_4682_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_setBatch___boxed(lean_object* v_declNames_4683_, lean_object* v_a_4684_, lean_object* v_a_4685_, lean_object* v_a_4686_){
_start:
{
lean_object* v_res_4687_; 
v_res_4687_ = l_Lean_Compiler_LCNF_Uniqueness_setBatch(v_declNames_4683_, v_a_4684_, v_a_4685_);
lean_dec(v_a_4685_);
lean_dec_ref(v_a_4684_);
return v_res_4687_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0(uint8_t v_a_4688_, lean_object* v_s_4689_){
_start:
{
lean_object* v_layouts_4690_; lean_object* v_contracts_4691_; lean_object* v_batch_4692_; lean_object* v_markedDefs_4693_; lean_object* v_uniqueResults_4694_; lean_object* v___x_4696_; uint8_t v_isShared_4697_; uint8_t v_isSharedCheck_4703_; 
v_layouts_4690_ = lean_ctor_get(v_s_4689_, 0);
v_contracts_4691_ = lean_ctor_get(v_s_4689_, 1);
v_batch_4692_ = lean_ctor_get(v_s_4689_, 2);
v_markedDefs_4693_ = lean_ctor_get(v_s_4689_, 4);
v_uniqueResults_4694_ = lean_ctor_get(v_s_4689_, 5);
v_isSharedCheck_4703_ = !lean_is_exclusive(v_s_4689_);
if (v_isSharedCheck_4703_ == 0)
{
lean_object* v_unused_4704_; 
v_unused_4704_ = lean_ctor_get(v_s_4689_, 3);
lean_dec(v_unused_4704_);
v___x_4696_ = v_s_4689_;
v_isShared_4697_ = v_isSharedCheck_4703_;
goto v_resetjp_4695_;
}
else
{
lean_inc(v_uniqueResults_4694_);
lean_inc(v_markedDefs_4693_);
lean_inc(v_batch_4692_);
lean_inc(v_contracts_4691_);
lean_inc(v_layouts_4690_);
lean_dec(v_s_4689_);
v___x_4696_ = lean_box(0);
v_isShared_4697_ = v_isSharedCheck_4703_;
goto v_resetjp_4695_;
}
v_resetjp_4695_:
{
lean_object* v___x_4698_; lean_object* v___x_4699_; lean_object* v___x_4701_; 
v___x_4698_ = lean_box(v_a_4688_);
v___x_4699_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_4699_, 0, v___x_4698_);
if (v_isShared_4697_ == 0)
{
lean_ctor_set(v___x_4696_, 3, v___x_4699_);
v___x_4701_ = v___x_4696_;
goto v_reusejp_4700_;
}
else
{
lean_object* v_reuseFailAlloc_4702_; 
v_reuseFailAlloc_4702_ = lean_alloc_ctor(0, 6, 0);
lean_ctor_set(v_reuseFailAlloc_4702_, 0, v_layouts_4690_);
lean_ctor_set(v_reuseFailAlloc_4702_, 1, v_contracts_4691_);
lean_ctor_set(v_reuseFailAlloc_4702_, 2, v_batch_4692_);
lean_ctor_set(v_reuseFailAlloc_4702_, 3, v___x_4699_);
lean_ctor_set(v_reuseFailAlloc_4702_, 4, v_markedDefs_4693_);
lean_ctor_set(v_reuseFailAlloc_4702_, 5, v_uniqueResults_4694_);
v___x_4701_ = v_reuseFailAlloc_4702_;
goto v_reusejp_4700_;
}
v_reusejp_4700_:
{
return v___x_4701_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0___boxed(lean_object* v_a_4705_, lean_object* v_s_4706_){
_start:
{
uint8_t v_a_2213__boxed_4707_; lean_object* v_res_4708_; 
v_a_2213__boxed_4707_ = lean_unbox(v_a_4705_);
v_res_4708_ = l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0(v_a_2213__boxed_4707_, v_s_4706_);
return v_res_4708_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0(lean_object* v___x_4709_, lean_object* v_a_4710_, lean_object* v_as_4711_, size_t v_sz_4712_, size_t v_i_4713_, uint8_t v_b_4714_, lean_object* v___y_4715_, lean_object* v___y_4716_){
_start:
{
uint8_t v_a_4719_; uint8_t v___x_4723_; lean_object* v_val_4725_; 
v___x_4723_ = lean_usize_dec_lt(v_i_4713_, v_sz_4712_);
if (v___x_4723_ == 0)
{
lean_object* v___x_4751_; lean_object* v___x_4752_; 
lean_dec_ref(v_a_4710_);
lean_dec_ref(v___x_4709_);
v___x_4751_ = lean_box(v_b_4714_);
v___x_4752_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4752_, 0, v___x_4751_);
return v___x_4752_;
}
else
{
uint8_t v___x_4753_; lean_object* v_a_4754_; lean_object* v___x_4755_; lean_object* v___x_4756_; 
v___x_4753_ = 0;
v_a_4754_ = lean_array_uget_borrowed(v_as_4711_, v_i_4713_);
lean_inc(v_a_4754_);
v___x_4755_ = l_Lean_Compiler_mkUnsafeRecName(v_a_4754_);
lean_inc_ref(v___x_4709_);
v___x_4756_ = l_Lean_Environment_find_x3f(v___x_4709_, v___x_4755_, v___x_4753_);
if (lean_obj_tag(v___x_4756_) == 0)
{
lean_object* v___x_4757_; 
lean_inc(v_a_4754_);
lean_inc_ref(v___x_4709_);
v___x_4757_ = l_Lean_Environment_find_x3f(v___x_4709_, v_a_4754_, v___x_4753_);
if (lean_obj_tag(v___x_4757_) == 1)
{
lean_object* v_val_4758_; 
v_val_4758_ = lean_ctor_get(v___x_4757_, 0);
lean_inc(v_val_4758_);
lean_dec_ref_known(v___x_4757_, 1);
v_val_4725_ = v_val_4758_;
goto v___jp_4724_;
}
else
{
lean_dec(v___x_4757_);
v_a_4719_ = v_b_4714_;
goto v___jp_4718_;
}
}
else
{
lean_object* v_val_4759_; 
v_val_4759_ = lean_ctor_get(v___x_4756_, 0);
lean_inc(v_val_4759_);
lean_dec_ref_known(v___x_4756_, 1);
v_val_4725_ = v_val_4759_;
goto v___jp_4724_;
}
}
v___jp_4718_:
{
size_t v___x_4720_; size_t v___x_4721_; 
v___x_4720_ = ((size_t)1ULL);
v___x_4721_ = lean_usize_add(v_i_4713_, v___x_4720_);
v_i_4713_ = v___x_4721_;
v_b_4714_ = v_a_4719_;
goto _start;
}
v___jp_4724_:
{
lean_object* v___x_4726_; lean_object* v___x_4727_; 
lean_inc_ref(v___x_4709_);
v___x_4726_ = l_Lean_markedType(v___x_4709_, v_val_4725_);
v___x_4727_ = l_Lean_Compiler_LCNF_Uniqueness_mentionsMarkDeep(v___x_4726_, v___y_4715_, v___y_4716_);
if (lean_obj_tag(v___x_4727_) == 0)
{
lean_object* v_a_4728_; lean_object* v___x_4730_; uint8_t v_isShared_4731_; uint8_t v_isSharedCheck_4750_; 
v_a_4728_ = lean_ctor_get(v___x_4727_, 0);
v_isSharedCheck_4750_ = !lean_is_exclusive(v___x_4727_);
if (v_isSharedCheck_4750_ == 0)
{
v___x_4730_ = v___x_4727_;
v_isShared_4731_ = v_isSharedCheck_4750_;
goto v_resetjp_4729_;
}
else
{
lean_inc(v_a_4728_);
lean_dec(v___x_4727_);
v___x_4730_ = lean_box(0);
v_isShared_4731_ = v_isSharedCheck_4750_;
goto v_resetjp_4729_;
}
v_resetjp_4729_:
{
uint8_t v___x_4732_; 
v___x_4732_ = lean_unbox(v_a_4728_);
lean_dec(v_a_4728_);
if (v___x_4732_ == 0)
{
lean_object* v___x_4733_; 
lean_del_object(v___x_4730_);
v___x_4733_ = l_Lean_ConstantInfo_value_x3f(v_val_4725_, v___x_4723_);
if (lean_obj_tag(v___x_4733_) == 1)
{
lean_object* v_val_4734_; lean_object* v___x_4735_; 
v_val_4734_ = lean_ctor_get(v___x_4733_, 0);
lean_inc(v_val_4734_);
lean_dec_ref_known(v___x_4733_, 1);
lean_inc_ref(v_a_4710_);
v___x_4735_ = l_Lean_Compiler_LCNF_Uniqueness_Asking_asksIn(v_a_4710_, v_val_4734_, v___y_4715_, v___y_4716_);
if (lean_obj_tag(v___x_4735_) == 0)
{
lean_object* v_a_4736_; lean_object* v___x_4738_; uint8_t v_isShared_4739_; uint8_t v_isSharedCheck_4745_; 
v_a_4736_ = lean_ctor_get(v___x_4735_, 0);
v_isSharedCheck_4745_ = !lean_is_exclusive(v___x_4735_);
if (v_isSharedCheck_4745_ == 0)
{
v___x_4738_ = v___x_4735_;
v_isShared_4739_ = v_isSharedCheck_4745_;
goto v_resetjp_4737_;
}
else
{
lean_inc(v_a_4736_);
lean_dec(v___x_4735_);
v___x_4738_ = lean_box(0);
v_isShared_4739_ = v_isSharedCheck_4745_;
goto v_resetjp_4737_;
}
v_resetjp_4737_:
{
uint8_t v___x_4740_; 
v___x_4740_ = lean_unbox(v_a_4736_);
lean_dec(v_a_4736_);
if (v___x_4740_ == 0)
{
lean_del_object(v___x_4738_);
v_a_4719_ = v_b_4714_;
goto v___jp_4718_;
}
else
{
lean_object* v___x_4741_; lean_object* v___x_4743_; 
lean_dec_ref(v_a_4710_);
lean_dec_ref(v___x_4709_);
v___x_4741_ = lean_box(v___x_4723_);
if (v_isShared_4739_ == 0)
{
lean_ctor_set(v___x_4738_, 0, v___x_4741_);
v___x_4743_ = v___x_4738_;
goto v_reusejp_4742_;
}
else
{
lean_object* v_reuseFailAlloc_4744_; 
v_reuseFailAlloc_4744_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4744_, 0, v___x_4741_);
v___x_4743_ = v_reuseFailAlloc_4744_;
goto v_reusejp_4742_;
}
v_reusejp_4742_:
{
return v___x_4743_;
}
}
}
}
else
{
lean_dec_ref(v_a_4710_);
lean_dec_ref(v___x_4709_);
return v___x_4735_;
}
}
else
{
lean_dec(v___x_4733_);
v_a_4719_ = v_b_4714_;
goto v___jp_4718_;
}
}
else
{
lean_object* v___x_4746_; lean_object* v___x_4748_; 
lean_dec_ref(v_val_4725_);
lean_dec_ref(v_a_4710_);
lean_dec_ref(v___x_4709_);
v___x_4746_ = lean_box(v___x_4723_);
if (v_isShared_4731_ == 0)
{
lean_ctor_set(v___x_4730_, 0, v___x_4746_);
v___x_4748_ = v___x_4730_;
goto v_reusejp_4747_;
}
else
{
lean_object* v_reuseFailAlloc_4749_; 
v_reuseFailAlloc_4749_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4749_, 0, v___x_4746_);
v___x_4748_ = v_reuseFailAlloc_4749_;
goto v_reusejp_4747_;
}
v_reusejp_4747_:
{
return v___x_4748_;
}
}
}
}
else
{
lean_dec_ref(v_val_4725_);
lean_dec_ref(v_a_4710_);
lean_dec_ref(v___x_4709_);
return v___x_4727_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0___boxed(lean_object* v___x_4760_, lean_object* v_a_4761_, lean_object* v_as_4762_, lean_object* v_sz_4763_, lean_object* v_i_4764_, lean_object* v_b_4765_, lean_object* v___y_4766_, lean_object* v___y_4767_, lean_object* v___y_4768_){
_start:
{
size_t v_sz_boxed_4769_; size_t v_i_boxed_4770_; uint8_t v_b_boxed_4771_; lean_object* v_res_4772_; 
v_sz_boxed_4769_ = lean_unbox_usize(v_sz_4763_);
lean_dec(v_sz_4763_);
v_i_boxed_4770_ = lean_unbox_usize(v_i_4764_);
lean_dec(v_i_4764_);
v_b_boxed_4771_ = lean_unbox(v_b_4765_);
v_res_4772_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0(v___x_4760_, v_a_4761_, v_as_4762_, v_sz_boxed_4769_, v_i_boxed_4770_, v_b_boxed_4771_, v___y_4766_, v___y_4767_);
lean_dec(v___y_4767_);
lean_dec_ref(v___y_4766_);
lean_dec_ref(v_as_4762_);
return v_res_4772_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands(lean_object* v_a_4773_, lean_object* v_a_4774_){
_start:
{
lean_object* v___x_4776_; lean_object* v___x_4777_; lean_object* v_env_4778_; lean_object* v___x_4779_; lean_object* v_asyncMode_4780_; uint8_t v_logWrites_4781_; lean_object* v___x_4782_; uint8_t v___x_4783_; lean_object* v___x_4784_; lean_object* v_batchDemands_x3f_4785_; 
v___x_4776_ = l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default;
v___x_4777_ = lean_st_ref_get(v_a_4774_);
v_env_4778_ = lean_ctor_get(v___x_4777_, 0);
lean_inc_ref_n(v_env_4778_, 2);
lean_dec(v___x_4777_);
v___x_4779_ = l_Lean_Compiler_LCNF_Uniqueness_cacheExt;
v_asyncMode_4780_ = lean_ctor_get(v___x_4779_, 2);
v_logWrites_4781_ = lean_ctor_get_uint8(v___x_4779_, sizeof(void*)*6);
v___x_4782_ = lean_box(0);
v___x_4783_ = 0;
v___x_4784_ = l___private_Lean_Environment_0__Lean_EnvExtension_getStateUnsafe___redArg(v___x_4776_, v___x_4779_, v_env_4778_, v_asyncMode_4780_, v___x_4782_, v___x_4783_);
v_batchDemands_x3f_4785_ = lean_ctor_get(v___x_4784_, 3);
lean_inc(v_batchDemands_x3f_4785_);
if (lean_obj_tag(v_batchDemands_x3f_4785_) == 1)
{
lean_object* v_val_4786_; lean_object* v___x_4788_; uint8_t v_isShared_4789_; uint8_t v_isSharedCheck_4793_; 
lean_dec(v___x_4784_);
lean_dec_ref(v_env_4778_);
v_val_4786_ = lean_ctor_get(v_batchDemands_x3f_4785_, 0);
v_isSharedCheck_4793_ = !lean_is_exclusive(v_batchDemands_x3f_4785_);
if (v_isSharedCheck_4793_ == 0)
{
v___x_4788_ = v_batchDemands_x3f_4785_;
v_isShared_4789_ = v_isSharedCheck_4793_;
goto v_resetjp_4787_;
}
else
{
lean_inc(v_val_4786_);
lean_dec(v_batchDemands_x3f_4785_);
v___x_4788_ = lean_box(0);
v_isShared_4789_ = v_isSharedCheck_4793_;
goto v_resetjp_4787_;
}
v_resetjp_4787_:
{
lean_object* v___x_4791_; 
if (v_isShared_4789_ == 0)
{
lean_ctor_set_tag(v___x_4788_, 0);
v___x_4791_ = v___x_4788_;
goto v_reusejp_4790_;
}
else
{
lean_object* v_reuseFailAlloc_4792_; 
v_reuseFailAlloc_4792_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4792_, 0, v_val_4786_);
v___x_4791_ = v_reuseFailAlloc_4792_;
goto v_reusejp_4790_;
}
v_reusejp_4790_:
{
return v___x_4791_;
}
}
}
else
{
lean_object* v_batch_4794_; lean_object* v___x_4795_; lean_object* v_a_4796_; size_t v_sz_4797_; size_t v___x_4798_; lean_object* v___x_4799_; 
lean_dec(v_batchDemands_x3f_4785_);
v_batch_4794_ = lean_ctor_get(v___x_4784_, 2);
lean_inc_ref(v_batch_4794_);
lean_dec(v___x_4784_);
v___x_4795_ = l_Lean_Compiler_LCNF_Uniqueness_getAsking___redArg(v_a_4774_);
v_a_4796_ = lean_ctor_get(v___x_4795_, 0);
lean_inc(v_a_4796_);
lean_dec_ref(v___x_4795_);
v_sz_4797_ = lean_array_size(v_batch_4794_);
v___x_4798_ = ((size_t)0ULL);
v___x_4799_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Compiler_LCNF_Uniqueness_batchDemands_spec__0(v_env_4778_, v_a_4796_, v_batch_4794_, v_sz_4797_, v___x_4798_, v___x_4783_, v_a_4773_, v_a_4774_);
lean_dec_ref(v_batch_4794_);
if (lean_obj_tag(v___x_4799_) == 0)
{
lean_object* v_a_4800_; lean_object* v___x_4802_; uint8_t v_isShared_4803_; uint8_t v_isSharedCheck_4834_; 
v_a_4800_ = lean_ctor_get(v___x_4799_, 0);
v_isSharedCheck_4834_ = !lean_is_exclusive(v___x_4799_);
if (v_isSharedCheck_4834_ == 0)
{
v___x_4802_ = v___x_4799_;
v_isShared_4803_ = v_isSharedCheck_4834_;
goto v_resetjp_4801_;
}
else
{
lean_inc(v_a_4800_);
lean_dec(v___x_4799_);
v___x_4802_ = lean_box(0);
v_isShared_4803_ = v_isSharedCheck_4834_;
goto v_resetjp_4801_;
}
v_resetjp_4801_:
{
lean_object* v___f_4804_; lean_object* v___x_4805_; lean_object* v_env_4806_; lean_object* v_nextMacroScope_4807_; lean_object* v_ngen_4808_; lean_object* v_auxDeclNGen_4809_; lean_object* v_traceState_4810_; lean_object* v_recordedDeps_4811_; lean_object* v_messages_4812_; lean_object* v_infoState_4813_; lean_object* v_snapshotTasks_4814_; lean_object* v___x_4816_; uint8_t v_isShared_4817_; uint8_t v_isSharedCheck_4832_; 
lean_inc(v_a_4800_);
v___f_4804_ = lean_alloc_closure((void*)(l_Lean_Compiler_LCNF_Uniqueness_batchDemands___lam__0___boxed), 2, 1);
lean_closure_set(v___f_4804_, 0, v_a_4800_);
v___x_4805_ = lean_st_ref_take(v_a_4774_);
v_env_4806_ = lean_ctor_get(v___x_4805_, 0);
v_nextMacroScope_4807_ = lean_ctor_get(v___x_4805_, 1);
v_ngen_4808_ = lean_ctor_get(v___x_4805_, 2);
v_auxDeclNGen_4809_ = lean_ctor_get(v___x_4805_, 3);
v_traceState_4810_ = lean_ctor_get(v___x_4805_, 4);
v_recordedDeps_4811_ = lean_ctor_get(v___x_4805_, 6);
v_messages_4812_ = lean_ctor_get(v___x_4805_, 7);
v_infoState_4813_ = lean_ctor_get(v___x_4805_, 8);
v_snapshotTasks_4814_ = lean_ctor_get(v___x_4805_, 9);
v_isSharedCheck_4832_ = !lean_is_exclusive(v___x_4805_);
if (v_isSharedCheck_4832_ == 0)
{
lean_object* v_unused_4833_; 
v_unused_4833_ = lean_ctor_get(v___x_4805_, 5);
lean_dec(v_unused_4833_);
v___x_4816_ = v___x_4805_;
v_isShared_4817_ = v_isSharedCheck_4832_;
goto v_resetjp_4815_;
}
else
{
lean_inc(v_snapshotTasks_4814_);
lean_inc(v_infoState_4813_);
lean_inc(v_messages_4812_);
lean_inc(v_recordedDeps_4811_);
lean_inc(v_traceState_4810_);
lean_inc(v_auxDeclNGen_4809_);
lean_inc(v_ngen_4808_);
lean_inc(v_nextMacroScope_4807_);
lean_inc(v_env_4806_);
lean_dec(v___x_4805_);
v___x_4816_ = lean_box(0);
v_isShared_4817_ = v_isSharedCheck_4832_;
goto v_resetjp_4815_;
}
v_resetjp_4815_:
{
lean_object* v___y_4819_; uint8_t v___x_4828_; 
v___x_4828_ = 1;
if (v_logWrites_4781_ == 0)
{
lean_object* v___x_4829_; 
v___x_4829_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4779_, v_env_4806_, v___f_4804_, v_asyncMode_4780_, v___x_4782_, v___x_4828_);
v___y_4819_ = v___x_4829_;
goto v___jp_4818_;
}
else
{
lean_object* v___x_4830_; lean_object* v___x_4831_; 
v___x_4830_ = l___private_Lean_Environment_0__Lean_EnvExtension_panicUnloggedWrite(lean_box(0), v___x_4779_, v_env_4806_);
lean_dec_ref(v_env_4806_);
v___x_4831_ = l___private_Lean_Environment_0__Lean_EnvExtension_modifyStateCore(lean_box(0), v___x_4779_, v___x_4830_, v___f_4804_, v_asyncMode_4780_, v___x_4782_, v___x_4828_);
v___y_4819_ = v___x_4831_;
goto v___jp_4818_;
}
v___jp_4818_:
{
lean_object* v___x_4820_; lean_object* v___x_4822_; 
v___x_4820_ = lean_obj_once(&l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1, &l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1_once, _init_l_Lean_Compiler_LCNF_Uniqueness_defMentionsMark___closed__1);
if (v_isShared_4817_ == 0)
{
lean_ctor_set(v___x_4816_, 5, v___x_4820_);
lean_ctor_set(v___x_4816_, 0, v___y_4819_);
v___x_4822_ = v___x_4816_;
goto v_reusejp_4821_;
}
else
{
lean_object* v_reuseFailAlloc_4827_; 
v_reuseFailAlloc_4827_ = lean_alloc_ctor(0, 10, 0);
lean_ctor_set(v_reuseFailAlloc_4827_, 0, v___y_4819_);
lean_ctor_set(v_reuseFailAlloc_4827_, 1, v_nextMacroScope_4807_);
lean_ctor_set(v_reuseFailAlloc_4827_, 2, v_ngen_4808_);
lean_ctor_set(v_reuseFailAlloc_4827_, 3, v_auxDeclNGen_4809_);
lean_ctor_set(v_reuseFailAlloc_4827_, 4, v_traceState_4810_);
lean_ctor_set(v_reuseFailAlloc_4827_, 5, v___x_4820_);
lean_ctor_set(v_reuseFailAlloc_4827_, 6, v_recordedDeps_4811_);
lean_ctor_set(v_reuseFailAlloc_4827_, 7, v_messages_4812_);
lean_ctor_set(v_reuseFailAlloc_4827_, 8, v_infoState_4813_);
lean_ctor_set(v_reuseFailAlloc_4827_, 9, v_snapshotTasks_4814_);
v___x_4822_ = v_reuseFailAlloc_4827_;
goto v_reusejp_4821_;
}
v_reusejp_4821_:
{
lean_object* v___x_4823_; lean_object* v___x_4825_; 
v___x_4823_ = lean_st_ref_put(v_a_4774_, v___x_4822_);
if (v_isShared_4803_ == 0)
{
v___x_4825_ = v___x_4802_;
goto v_reusejp_4824_;
}
else
{
lean_object* v_reuseFailAlloc_4826_; 
v_reuseFailAlloc_4826_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4826_, 0, v_a_4800_);
v___x_4825_ = v_reuseFailAlloc_4826_;
goto v_reusejp_4824_;
}
v_reusejp_4824_:
{
return v___x_4825_;
}
}
}
}
}
}
else
{
return v___x_4799_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_batchDemands___boxed(lean_object* v_a_4835_, lean_object* v_a_4836_, lean_object* v_a_4837_){
_start:
{
lean_object* v_res_4838_; 
v_res_4838_ = l_Lean_Compiler_LCNF_Uniqueness_batchDemands(v_a_4835_, v_a_4836_);
lean_dec(v_a_4836_);
lean_dec_ref(v_a_4835_);
return v_res_4838_;
}
}
lean_object* runtime_initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_ExternAttr(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_MonoTypes(uint8_t builtin);
lean_object* runtime_initialize_Lean_Meta_Basic(uint8_t builtin);
lean_object* runtime_initialize_Lean_Meta_WHNF(uint8_t builtin);
lean_object* runtime_initialize_Lean_Meta_InferType(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Compiler_LCNF_CompilerM(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_ExternAttr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_MonoTypes(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Meta_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Meta_WHNF(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Meta_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark_default = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark_default();
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedMark();
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape_default = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape_default();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape_default);
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTShape);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_517559289____hygCtx___hyg_4_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_unsafeMerge = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_compiler_unique_unsafeMerge);
lean_dec_ref(res);
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache_default);
l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache = _init_l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedCache);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_2942093665____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_cacheExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_cacheExt);
lean_dec_ref(res);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3759404999____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_uniquePrimAttr);
lean_dec_ref(res);
l_Lean_Compiler_LCNF_Uniqueness_primTable = _init_l_Lean_Compiler_LCNF_Uniqueness_primTable();
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_primTable);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_3792782931____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_demandExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_demandExt);
lean_dec_ref(res);
res = l___private_Lean_Compiler_LCNF_Uniqueness_Contract_0__Lean_Compiler_LCNF_Uniqueness_initFn_00___x40_Lean_Compiler_LCNF_Uniqueness_Contract_479234460____hygCtx___hyg_2_();
if (lean_io_result_is_error(res)) return res;
l_Lean_Compiler_LCNF_Uniqueness_importedAskExt = lean_io_result_get_value(res);
lean_mark_persistent(l_Lean_Compiler_LCNF_Uniqueness_importedAskExt);
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin);
lean_object* initialize_Lean_Compiler_ExternAttr(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_MonoTypes(uint8_t builtin);
lean_object* initialize_Lean_Meta_Basic(uint8_t builtin);
lean_object* initialize_Lean_Meta_WHNF(uint8_t builtin);
lean_object* initialize_Lean_Meta_InferType(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Compiler_LCNF_CompilerM(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_ExternAttr(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_MonoTypes(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Meta_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Meta_WHNF(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Meta_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
}
#ifdef __cplusplus
}
#endif
