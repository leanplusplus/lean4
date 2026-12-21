// Lean compiler output
// Module: Lean.Meta.InferType
// Imports: public import Lean.Data.LBool public import Lean.Meta.Basic public import Lean.Compiler.BorrowedAnnotation import Init.Data.Range.Polymorphic.Iterators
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
lean_object* l_Lean_Environment_setRecordingDeps(lean_object*, uint8_t);
lean_object* l_Lean_stringToMessageData(lean_object*);
lean_object* l_Lean_Expr_looseBVarRange(lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
lean_object* lean_array_get_size(lean_object*);
uint64_t l_Lean_ExprStructEq_hash(lean_object*);
uint64_t lean_uint64_of_nat(lean_object*);
uint64_t lean_uint64_mix_hash(uint64_t, uint64_t);
uint64_t lean_uint64_shift_right(uint64_t, uint64_t);
uint64_t lean_uint64_xor(uint64_t, uint64_t);
size_t lean_uint64_to_usize(uint64_t);
size_t lean_usize_of_nat(lean_object*);
size_t lean_usize_sub(size_t, size_t);
size_t lean_usize_land(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
uint8_t l_Lean_ExprStructEq_beq(lean_object*, lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* lean_nat_add(lean_object*, lean_object*);
lean_object* lean_array_uset(lean_object*, size_t, lean_object*);
lean_object* lean_nat_mul(lean_object*, lean_object*);
lean_object* lean_nat_div(lean_object*, lean_object*);
lean_object* lean_mk_array(lean_object*, lean_object*);
lean_object* lean_array_propagate_mark(lean_object*, lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_array_fget(lean_object*, lean_object*);
lean_object* lean_array_fset(lean_object*, lean_object*, lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
lean_object* l_Lean_Expr_bvar___override(lean_object*);
extern lean_object* l_Lean_instInhabitedExpr;
lean_object* lean_array_get_borrowed(lean_object*, lean_object*, lean_object*);
lean_object* lean_expr_lift_loose_bvars(lean_object*, lean_object*, lean_object*);
lean_object* l_mkPanicMessageWithDecl(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_ExprStructEq_beq___boxed(lean_object*, lean_object*);
lean_object* l_instDecidableEqNat___boxed(lean_object*, lean_object*);
lean_object* l_instBEqOfDecidableEq___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*);
lean_object* l_instBEqProd___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_ExprStructEq_hash___boxed(lean_object*);
lean_object* l_UInt64_ofNat___boxed(lean_object*);
lean_object* l_instHashableProd___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__0(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__2___boxed(lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__3(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Id_instMonad___lam__6(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_MonadStateCacheT_instMonad___redArg(lean_object*, lean_object*, lean_object*);
lean_object* l_instInhabitedOfMonad___redArg(lean_object*, lean_object*);
lean_object* lean_panic_fn_borrowed(lean_object*, lean_object*);
lean_object* l_Lean_Expr_getAppFn(lean_object*);
uint8_t l_Lean_Expr_isBVar(lean_object*);
size_t lean_ptr_addr(lean_object*);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* l_Lean_Expr_app___override(lean_object*, lean_object*);
lean_object* l_Lean_Expr_getAppNumArgs(lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* l___private_Lean_Expr_0__Lean_Expr_getAppRevArgsAux(lean_object*, lean_object*);
size_t lean_array_size(lean_object*);
uint8_t lean_usize_dec_lt(size_t, size_t);
size_t lean_usize_add(size_t, size_t);
lean_object* l_Lean_Expr_betaRev(lean_object*, lean_object*, uint8_t, uint8_t);
lean_object* l_Lean_Expr_lam___override(lean_object*, lean_object*, lean_object*, uint8_t);
uint8_t l_Lean_instBEqBinderInfo_beq(uint8_t, uint8_t);
lean_object* l_Lean_Expr_forallE___override(lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Expr_letE___override(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Expr_mdata___override(lean_object*, lean_object*);
lean_object* l_Lean_Expr_proj___override(lean_object*, lean_object*, lean_object*);
lean_object* lean_instantiate_level_mvars(lean_object*, lean_object*);
lean_object* lean_st_ref_take(lean_object*);
lean_object* lean_st_ref_put(lean_object*, lean_object*);
uint8_t l_Lean_Name_isAnonymous(lean_object*);
lean_object* l_Lean_Environment_setExporting(lean_object*, uint8_t);
uint8_t l_Lean_Environment_contains(lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
extern lean_object* l_Lean_Options_empty;
lean_object* l_Lean_MessageData_ofConstName(lean_object*, uint8_t);
lean_object* l_Lean_Environment_getModuleIdxFor_x3f(lean_object*, lean_object*);
lean_object* l_Lean_MessageData_note(lean_object*);
lean_object* l_Lean_Environment_header(lean_object*);
lean_object* lean_array_get(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_MessageData_ofName(lean_object*);
uint8_t l_Lean_isPrivateName(lean_object*);
extern lean_object* l_Lean_unknownIdentifierMessageTag;
lean_object* l_Lean_replaceRef(lean_object*, lean_object*);
lean_object* l_Lean_mkConst(lean_object*, lean_object*);
lean_object* l_Lean_MessageData_ofExpr(lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
uint64_t l_Lean_instHashableMVarId_hash(lean_object*);
size_t lean_usize_mul(size_t, size_t);
size_t lean_usize_shift_right(size_t, size_t);
lean_object* lean_usize_to_nat(size_t);
uint8_t l_Lean_instBEqMVarId_beq(lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_mkCollisionNode___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* lean_array_push(lean_object*, lean_object*);
uint8_t lean_usize_dec_le(size_t, size_t);
lean_object* l_Lean_PersistentHashMap_getCollisionNodeSize___redArg(lean_object*);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntries___redArg();
extern lean_object* l_Lean_maxRecDepthErrorMessage;
lean_object* l_Lean_MessageData_ofFormat(lean_object*);
lean_object* l_Lean_Name_mkStr2(lean_object*, lean_object*);
lean_object* l_instMonadExceptOfEIO___redArg();
lean_object* l_StateRefT_x27_instMonadExceptOf___redArg___lam__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_StateRefT_x27_instMonadExceptOf___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
uint64_t l_Lean_Expr_hash(lean_object*);
uint8_t lean_uint64_dec_eq(uint64_t, uint64_t);
lean_object* lean_expr_instantiate_rev(lean_object*, lean_object*);
lean_object* l_Lean_Meta_withLocalDeclNoLocalInstanceUpdate___redArg(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Meta_whnfD(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Level_isAlwaysZero(lean_object*);
lean_object* l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAux(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Meta_Context_config(lean_object*);
uint8_t l_Lean_Meta_TransparencyMode_lt(uint8_t, uint8_t);
uint64_t l___private_Lean_Meta_Basic_0__Lean_Meta_Config_toKey(lean_object*);
lean_object* lean_obj_tag_nat(lean_object*);
uint8_t l_Lean_Meta_instBEqEtaStructMode_beq(uint8_t, uint8_t);
lean_object* l_Lean_Meta_ConfigWithKey_setTransparency(uint8_t, lean_object*);
lean_object* l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAuxAux(lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_IO_CancelToken_isSet(lean_object*);
lean_object* l_Lean_Level_normalize(lean_object*);
lean_object* l_Lean_mkSort(lean_object*);
lean_object* lean_infer_type(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_MVarId_isReadOnlyOrSyntheticOpaque(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Meta_mkFreshLevelMVar(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_indentExpr(lean_object*);
lean_object* l_Lean_mkLevelIMax_x27(lean_object*, lean_object*);
extern lean_object* l_Lean_interruptExceptionId;
lean_object* l_Lean_Meta_mkForallFVars(lean_object*, lean_object*, uint8_t, uint8_t, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l___private_Lean_Meta_Basic_0__Lean_Meta_lambdaTelescopeImp(lean_object*, lean_object*, uint8_t, uint8_t, uint8_t, uint8_t, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_mkBVar(lean_object*);
lean_object* lean_local_ctx_find(lean_object*, lean_object*);
lean_object* l_Lean_FVarId_throwUnknown___redArg(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_LocalDecl_type(lean_object*);
lean_object* l_Lean_MetavarContext_findDecl_x3f(lean_object*, lean_object*);
lean_object* l_Lean_Level_succ___override(lean_object*);
lean_object* l_Lean_Environment_findConstVal_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_List_lengthTR___redArg(lean_object*);
lean_object* l_Lean_Core_instantiateTypeLevelParams___redArg(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Expr_hasMVar(lean_object*);
lean_object* l_Lean_Meta_mkExprConfigCacheKey___redArg(lean_object*, lean_object*);
uint8_t lean_expr_equal_budgeted(lean_object*, lean_object*, size_t);
lean_object* lean_array_set(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_isUnaryNode___redArg(lean_object*);
lean_object* l_Array_eraseIdx___redArg(lean_object*, lean_object*);
lean_object* l_Lean_Expr_sort___override(lean_object*);
lean_object* l___private_Lean_Expr_0__Lean_Expr_getAppArgsAux(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Expr_hasLooseBVars(lean_object*);
lean_object* lean_expr_instantiate_rev_range(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Expr_consumeMData(lean_object*);
uint8_t l_Lean_Expr_isLambda(lean_object*);
lean_object* lean_whnf(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_mkAppRange(lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Expr_isMData(lean_object*);
uint8_t l_Lean_Expr_isForall(lean_object*);
uint8_t l_Lean_Expr_isConst(lean_object*);
lean_object* l_Lean_Expr_eraseUniqueMarks(lean_object*);
lean_object* l_Lean_Expr_dropInferredUniqueMarks(lean_object*);
lean_object* l_Lean_Literal_type(lean_object*);
lean_object* l_Lean_mkProj(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Environment_find_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_Array_toSubarray___redArg(lean_object*, lean_object*, lean_object*);
lean_object* l_Subarray_copy___redArg(lean_object*);
lean_object* lean_expr_instantiate1(lean_object*, lean_object*);
lean_object* lean_expr_consume_type_annotations(lean_object*);
uint8_t lean_name_eq(lean_object*, lean_object*);
lean_object* l_List_reverse___redArg(lean_object*);
uint8_t l_List_isEmpty___redArg(lean_object*);
lean_object* l_Lean_Level_instantiateParams(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Bool_toLBool(uint8_t);
lean_object* lean_array_uget(lean_object*, size_t);
uint8_t l_Lean_Expr_hasFVar(lean_object*);
lean_object* l_Lean_Expr_fvar___override(lean_object*);
uint8_t lean_expr_eqv(lean_object*, lean_object*);
lean_object* l_Nat_reprFast(lean_object*);
lean_object* l_instMonadEIO___redArg();
lean_object* l_StateRefT_x27_instMonad___redArg(lean_object*);
lean_object* l_Lean_Core_instMonadCoreM___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Core_instMonadCoreM___lam__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instFunctorOfMonad___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instFunctorOfMonad___redArg___lam__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instApplicativeOfMonad___redArg___lam__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instApplicativeOfMonad___redArg___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instApplicativeOfMonad___redArg___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instMonadExceptOf___redArg___lam__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_ReaderT_instMonadExceptOf___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
extern lean_object* l_Lean_Core_instMonadRefCoreM;
extern lean_object* l_Lean_Core_instAddMessageContextCoreM;
lean_object* l_Lean_instAddErrorMessageContextOfAddMessageContextOfMonad___redArg(lean_object*, lean_object*);
lean_object* l_Lean_throwInterruptException___redArg(lean_object*);
lean_object* l_Lean_Meta_instHashableExprConfigCacheKey___private__1___boxed(lean_object*);
lean_object* l_Lean_PersistentHashMap_insert___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_findEntry_x3f___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_erase___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Level_isNeverZero(lean_object*);
uint8_t l_Lean_Level_isZero(lean_object*);
uint8_t lean_string_dec_eq(lean_object*, lean_object*);
lean_object* l_List_mapTR_loop___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3___redArg(lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp_spec__6(lean_object*);
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_ExprStructEq_beq___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__0 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__0_value;
static lean_once_cell_t l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_ExprStructEq_hash___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__2 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__2_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_UInt64_ofNat___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__3 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__3_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__0, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__4 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__4_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__1___boxed, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__5 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__5_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__2___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__6 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__6_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__3, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__7 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__7_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__8_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__4___boxed, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__8 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__8_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__9_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__5___boxed, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__9 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__9_value;
static const lean_closure_object l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__10_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Id_instMonad___lam__6, .m_arity = 4, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__10 = (const lean_object*)&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__10_value;
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg___boxed(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 34, .m_capacity = 34, .m_length = 33, .m_data = "unreachable code has been reached"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2_value;
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 71, .m_capacity = 71, .m_length = 70, .m_data = "_private.Lean.Meta.InferType.0.Lean.Expr.instantiateBetaRevRange.visit"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1_value;
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 20, .m_capacity = 20, .m_length = 19, .m_data = "Lean.Meta.InferType"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0_value;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 21, .m_capacity = 21, .m_length = 20, .m_data = "application expected"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__2 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__2_value;
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 46, .m_capacity = 46, .m_length = 45, .m_data = "_private.Lean.Expr.0.Lean.Expr.updateApp!Impl"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__1 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__1_value;
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "Lean.Expr"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__0_value;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0(lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0___boxed(lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Expr_instantiateBetaRevRange___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 34, .m_capacity = 34, .m_length = 33, .m_data = "Lean.Expr.instantiateBetaRevRange"};
static const lean_object* l_Lean_Expr_instantiateBetaRevRange___closed__0 = (const lean_object*)&l_Lean_Expr_instantiateBetaRevRange___closed__0_value;
static const lean_string_object l_Lean_Expr_instantiateBetaRevRange___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 45, .m_capacity = 45, .m_length = 42, .m_data = "assertion violation: stop ≤ args.size\n    "};
static const lean_object* l_Lean_Expr_instantiateBetaRevRange___closed__1 = (const lean_object*)&l_Lean_Expr_instantiateBetaRevRange___closed__1_value;
static lean_once_cell_t l_Lean_Expr_instantiateBetaRevRange___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Expr_instantiateBetaRevRange___closed__2;
static lean_once_cell_t l_Lean_Expr_instantiateBetaRevRange___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Expr_instantiateBetaRevRange___closed__3;
static lean_once_cell_t l_Lean_Expr_instantiateBetaRevRange___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Expr_instantiateBetaRevRange___closed__4;
LEAN_EXPORT lean_object* l_Lean_Expr_instantiateBetaRevRange(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Expr_instantiateBetaRevRange___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_throwFunctionExpected___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 18, .m_capacity = 18, .m_length = 17, .m_data = "function expected"};
static const lean_object* l_Lean_Meta_throwFunctionExpected___redArg___closed__0 = (const lean_object*)&l_Lean_Meta_throwFunctionExpected___redArg___closed__0_value;
static lean_once_cell_t l_Lean_Meta_throwFunctionExpected___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_throwFunctionExpected___redArg___closed__1;
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferAppType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferAppType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 37, .m_capacity = 37, .m_length = 36, .m_data = "incorrect number of universe levels "};
static const lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__0 = (const lean_object*)&l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__0_value;
static lean_once_cell_t l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1;
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 24, .m_capacity = 24, .m_length = 23, .m_data = "A private declaration `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__6 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__6_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__8_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 79, .m_capacity = 79, .m_length = 78, .m_data = "` (from the current module) exists but would need to be public to access here."};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__8 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__8_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__10_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 23, .m_capacity = 23, .m_length = 22, .m_data = "A public declaration `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__10 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__10_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__12_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 68, .m_capacity = 68, .m_length = 67, .m_data = "` exists but is imported privately; consider adding `public import "};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__12 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__12_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__14_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "`."};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__14 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__14_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__16_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 16, .m_capacity = 16, .m_length = 15, .m_data = "A declaration `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__16 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__16_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__18_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 35, .m_capacity = 35, .m_length = 34, .m_data = "` exists in the private scope of `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__18 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__18_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__20_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 56, .m_capacity = 56, .m_length = 55, .m_data = "`, which is accessible here through `import all`, but `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__20 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__20_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__22_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 66, .m_capacity = 66, .m_length = 65, .m_data = "` does not export it, so it cannot be accessed in a public scope."};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__22 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__22_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__24_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "` (from `"};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__24 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__24_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25;
static const lean_string_object l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__26_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 54, .m_capacity = 54, .m_length = 53, .m_data = "`) exists but would need to be public to access here."};
static const lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__26 = (const lean_object*)&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__26_value;
static lean_once_cell_t l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27;
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 19, .m_capacity = 19, .m_length = 18, .m_data = "Unknown constant `"};
static const lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__0 = (const lean_object*)&l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__0_value;
static lean_once_cell_t l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1;
static const lean_string_object l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "`"};
static const lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__2 = (const lean_object*)&l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__2_value;
static lean_once_cell_t l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3;
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_LevelSubst_apply(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_LevelSubst_applyList(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_inferProjType___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 19, .m_capacity = 19, .m_length = 18, .m_data = "invalid projection"};
static const lean_object* l_Lean_Meta_inferProjType___lam__0___closed__0 = (const lean_object*)&l_Lean_Meta_inferProjType___lam__0___closed__0_value;
static lean_once_cell_t l_Lean_Meta_inferProjType___lam__0___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_inferProjType___lam__0___closed__1;
static const lean_string_object l_Lean_Meta_inferProjType___lam__0___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "\nfrom type"};
static const lean_object* l_Lean_Meta_inferProjType___lam__0___closed__2 = (const lean_object*)&l_Lean_Meta_inferProjType___lam__0___closed__2_value;
static lean_once_cell_t l_Lean_Meta_inferProjType___lam__0___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_inferProjType___lam__0___closed__3;
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_Meta_inferProjType___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_inferProjType___closed__0;
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_throwTypeExpected___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 14, .m_capacity = 14, .m_length = 13, .m_data = "type expected"};
static const lean_object* l_Lean_Meta_throwTypeExpected___redArg___closed__0 = (const lean_object*)&l_Lean_Meta_throwTypeExpected___redArg___closed__0_value;
static lean_once_cell_t l_Lean_Meta_throwTypeExpected___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_throwTypeExpected___redArg___closed__1;
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2___redArg(lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0;
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg(size_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_getLevel(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_getLevel___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3(lean_object*, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg(lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1(lean_object*, lean_object*, lean_object*, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0(lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0___boxed, .m_arity = 7, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg(lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0(lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0___boxed, .m_arity = 7, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_throwUnknownMVar___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 24, .m_capacity = 24, .m_length = 23, .m_data = "unknown metavariable '\?"};
static const lean_object* l_Lean_Meta_throwUnknownMVar___redArg___closed__0 = (const lean_object*)&l_Lean_Meta_throwUnknownMVar___redArg___closed__0_value;
static lean_once_cell_t l_Lean_Meta_throwUnknownMVar___redArg___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_throwUnknownMVar___redArg___closed__1;
static const lean_string_object l_Lean_Meta_throwUnknownMVar___redArg___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "'"};
static const lean_object* l_Lean_Meta_throwUnknownMVar___redArg___closed__2 = (const lean_object*)&l_Lean_Meta_throwUnknownMVar___redArg___closed__2_value;
static lean_once_cell_t l_Lean_Meta_throwUnknownMVar___redArg___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_throwUnknownMVar___redArg___closed__3;
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0___boxed(lean_object*, lean_object*);
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1;
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Core_instMonadCoreM___lam__0___boxed, .m_arity = 5, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__2 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__2_value;
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Core_instMonadCoreM___lam__1___boxed, .m_arity = 7, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__3 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__3_value;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10;
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__11_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0___boxed, .m_arity = 2, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__11 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__11_value;
static const lean_closure_object l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__12_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_closure_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 245}, .m_fun = (void*)l_Lean_Meta_instHashableExprConfigCacheKey___private__1___boxed, .m_arity = 1, .m_num_fixed = 0, .m_objs = {} };
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__12 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__12_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0;
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg(size_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg(lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg___boxed(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 27, .m_capacity = 27, .m_length = 26, .m_data = "unexpected bound variable "};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__0_value;
static lean_once_cell_t l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1(lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3(lean_object*, lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5(lean_object*, lean_object*, size_t, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3(lean_object*, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 8, .m_capacity = 8, .m_length = 7, .m_data = "runtime"};
static const lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__0 = (const lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__0_value;
static const lean_string_object l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = "maxRecDepth"};
static const lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__1 = (const lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__1_value;
static const lean_ctor_object l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2_value_aux_0 = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__0_value),LEAN_SCALAR_PTR_LITERAL(2, 128, 123, 132, 117, 90, 116, 101)}};
static const lean_ctor_object l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2_value_aux_0),((lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__1_value),LEAN_SCALAR_PTR_LITERAL(88, 230, 219, 180, 63, 89, 202, 3)}};
static const lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2 = (const lean_object*)&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2_value;
static lean_once_cell_t l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3;
static lean_once_cell_t l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4;
static lean_once_cell_t l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5;
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg(lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___boxed(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* lean_infer_type(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero___boxed(lean_object*);
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_List_mapTR_loop___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp_spec__0(lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isPropQuick(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isPropQuick___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorIdx___impl(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorIdx___impl___boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_false_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_false_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_true_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_true_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_undef_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_undef_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_bvar_elim___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_bvar_elim(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult(uint8_t);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult___boxed(lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool___boxed(lean_object*);
static const lean_string_object l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "outParam"};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_processResult(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProofQuick(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProofQuick___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProof(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isProof___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeQuick(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeQuick___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevelQuick(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevelQuick___boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___closed__0 = (const lean_object*)&l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___lam__0(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormerType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormerType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isPropFormerType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isPropFormerType___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormer(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormer___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg(lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4(lean_object*, lean_object*, lean_object*, lean_object*, uint8_t, uint8_t, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0(lean_object*, lean_object*, size_t, size_t);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT uint8_t l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0___boxed(lean_object*, lean_object*);
LEAN_EXPORT uint8_t l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2___boxed(lean_object*, lean_object*);
static const lean_string_object l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 27, .m_capacity = 27, .m_length = 26, .m_data = "unexpected dependent type "};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__0 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__0_value;
static lean_once_cell_t l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1;
static const lean_string_object l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = " in "};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__2 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__2_value;
static lean_once_cell_t l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3(lean_object*, lean_object*, lean_object*, size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1(size_t, size_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Meta_arrowDomainsN___lam__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "type "};
static const lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__0 = (const lean_object*)&l_Lean_Meta_arrowDomainsN___lam__0___closed__0_value;
static lean_once_cell_t l_Lean_Meta_arrowDomainsN___lam__0___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__1;
static const lean_string_object l_Lean_Meta_arrowDomainsN___lam__0___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 16, .m_capacity = 16, .m_length = 15, .m_data = " does not have "};
static const lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__2 = (const lean_object*)&l_Lean_Meta_arrowDomainsN___lam__0___closed__2_value;
static lean_once_cell_t l_Lean_Meta_arrowDomainsN___lam__0___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__3;
static const lean_string_object l_Lean_Meta_arrowDomainsN___lam__0___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = " parameters"};
static const lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__4 = (const lean_object*)&l_Lean_Meta_arrowDomainsN___lam__0___closed__4_value;
static lean_once_cell_t l_Lean_Meta_arrowDomainsN___lam__0___closed__5_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l_Lean_Meta_arrowDomainsN___lam__0___closed__5;
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferArgumentTypesN(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Meta_inferArgumentTypesN___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar(lean_object* v_start_1_, lean_object* v_stop_2_, lean_object* v_args_3_, lean_object* v_vidx_4_, lean_object* v_offset_5_){
_start:
{
lean_object* v_n_6_; lean_object* v___x_7_; uint8_t v___x_8_; 
v_n_6_ = lean_nat_sub(v_stop_2_, v_start_1_);
v___x_7_ = lean_nat_add(v_offset_5_, v_n_6_);
v___x_8_ = lean_nat_dec_lt(v_vidx_4_, v___x_7_);
lean_dec(v___x_7_);
if (v___x_8_ == 0)
{
lean_object* v___x_9_; lean_object* v___x_10_; 
v___x_9_ = lean_nat_sub(v_vidx_4_, v_n_6_);
lean_dec(v_n_6_);
v___x_10_ = l_Lean_Expr_bvar___override(v___x_9_);
return v___x_10_;
}
else
{
lean_object* v___x_11_; lean_object* v___x_12_; lean_object* v___x_13_; lean_object* v___x_14_; lean_object* v___x_15_; lean_object* v___x_16_; lean_object* v___x_17_; lean_object* v___x_18_; 
lean_dec(v_n_6_);
v___x_11_ = l_Lean_instInhabitedExpr;
v___x_12_ = lean_nat_sub(v_vidx_4_, v_offset_5_);
v___x_13_ = lean_nat_sub(v_stop_2_, v___x_12_);
lean_dec(v___x_12_);
v___x_14_ = lean_unsigned_to_nat(1u);
v___x_15_ = lean_nat_sub(v___x_13_, v___x_14_);
lean_dec(v___x_13_);
v___x_16_ = lean_array_get_borrowed(v___x_11_, v_args_3_, v___x_15_);
lean_dec(v___x_15_);
v___x_17_ = lean_unsigned_to_nat(0u);
v___x_18_ = lean_expr_lift_loose_bvars(v___x_16_, v___x_17_, v_offset_5_);
return v___x_18_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar___boxed(lean_object* v_start_19_, lean_object* v_stop_20_, lean_object* v_args_21_, lean_object* v_vidx_22_, lean_object* v_offset_23_){
_start:
{
lean_object* v_res_24_; 
v_res_24_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar(v_start_19_, v_stop_20_, v_args_21_, v_vidx_22_, v_offset_23_);
lean_dec(v_offset_23_);
lean_dec(v_vidx_22_);
lean_dec_ref(v_args_21_);
lean_dec(v_stop_20_);
lean_dec(v_start_19_);
return v_res_24_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10___redArg(lean_object* v_x_25_, lean_object* v_x_26_){
_start:
{
if (lean_obj_tag(v_x_26_) == 0)
{
return v_x_25_;
}
else
{
lean_object* v_key_27_; lean_object* v_value_28_; lean_object* v_tail_29_; lean_object* v___x_31_; uint8_t v_isShared_32_; uint8_t v_isSharedCheck_56_; 
v_key_27_ = lean_ctor_get(v_x_26_, 0);
v_value_28_ = lean_ctor_get(v_x_26_, 1);
v_tail_29_ = lean_ctor_get(v_x_26_, 2);
v_isSharedCheck_56_ = !lean_is_exclusive(v_x_26_);
if (v_isSharedCheck_56_ == 0)
{
v___x_31_ = v_x_26_;
v_isShared_32_ = v_isSharedCheck_56_;
goto v_resetjp_30_;
}
else
{
lean_inc(v_tail_29_);
lean_inc(v_value_28_);
lean_inc(v_key_27_);
lean_dec(v_x_26_);
v___x_31_ = lean_box(0);
v_isShared_32_ = v_isSharedCheck_56_;
goto v_resetjp_30_;
}
v_resetjp_30_:
{
lean_object* v_fst_33_; lean_object* v_snd_34_; lean_object* v___x_35_; uint64_t v___x_36_; uint64_t v___x_37_; uint64_t v___x_38_; uint64_t v___x_39_; uint64_t v___x_40_; uint64_t v_fold_41_; uint64_t v___x_42_; uint64_t v___x_43_; uint64_t v___x_44_; size_t v___x_45_; size_t v___x_46_; size_t v___x_47_; size_t v___x_48_; size_t v___x_49_; lean_object* v___x_50_; lean_object* v___x_52_; 
v_fst_33_ = lean_ctor_get(v_key_27_, 0);
v_snd_34_ = lean_ctor_get(v_key_27_, 1);
v___x_35_ = lean_array_get_size(v_x_25_);
v___x_36_ = l_Lean_ExprStructEq_hash(v_fst_33_);
v___x_37_ = lean_uint64_of_nat(v_snd_34_);
v___x_38_ = lean_uint64_mix_hash(v___x_36_, v___x_37_);
v___x_39_ = 32ULL;
v___x_40_ = lean_uint64_shift_right(v___x_38_, v___x_39_);
v_fold_41_ = lean_uint64_xor(v___x_38_, v___x_40_);
v___x_42_ = 16ULL;
v___x_43_ = lean_uint64_shift_right(v_fold_41_, v___x_42_);
v___x_44_ = lean_uint64_xor(v_fold_41_, v___x_43_);
v___x_45_ = lean_uint64_to_usize(v___x_44_);
v___x_46_ = lean_usize_of_nat(v___x_35_);
v___x_47_ = ((size_t)1ULL);
v___x_48_ = lean_usize_sub(v___x_46_, v___x_47_);
v___x_49_ = lean_usize_land(v___x_45_, v___x_48_);
v___x_50_ = lean_array_uget_borrowed(v_x_25_, v___x_49_);
lean_inc(v___x_50_);
if (v_isShared_32_ == 0)
{
lean_ctor_set(v___x_31_, 2, v___x_50_);
v___x_52_ = v___x_31_;
goto v_reusejp_51_;
}
else
{
lean_object* v_reuseFailAlloc_55_; 
v_reuseFailAlloc_55_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_55_, 0, v_key_27_);
lean_ctor_set(v_reuseFailAlloc_55_, 1, v_value_28_);
lean_ctor_set(v_reuseFailAlloc_55_, 2, v___x_50_);
v___x_52_ = v_reuseFailAlloc_55_;
goto v_reusejp_51_;
}
v_reusejp_51_:
{
lean_object* v___x_53_; 
v___x_53_ = lean_array_uset(v_x_25_, v___x_49_, v___x_52_);
v_x_25_ = v___x_53_;
v_x_26_ = v_tail_29_;
goto _start;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8___redArg(lean_object* v_i_57_, lean_object* v_source_58_, lean_object* v_target_59_){
_start:
{
lean_object* v___x_60_; uint8_t v___x_61_; 
v___x_60_ = lean_array_get_size(v_source_58_);
v___x_61_ = lean_nat_dec_lt(v_i_57_, v___x_60_);
if (v___x_61_ == 0)
{
lean_dec_ref(v_source_58_);
lean_dec(v_i_57_);
return v_target_59_;
}
else
{
lean_object* v_es_62_; lean_object* v___x_63_; lean_object* v_source_64_; lean_object* v_target_65_; lean_object* v___x_66_; lean_object* v___x_67_; 
v_es_62_ = lean_array_fget(v_source_58_, v_i_57_);
v___x_63_ = lean_box(0);
v_source_64_ = lean_array_fset(v_source_58_, v_i_57_, v___x_63_);
v_target_65_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10___redArg(v_target_59_, v_es_62_);
v___x_66_ = lean_unsigned_to_nat(1u);
v___x_67_ = lean_nat_add(v_i_57_, v___x_66_);
lean_dec(v_i_57_);
v_i_57_ = v___x_67_;
v_source_58_ = v_source_64_;
v_target_59_ = v_target_65_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3___redArg(lean_object* v_data_69_){
_start:
{
lean_object* v___x_70_; lean_object* v___x_71_; lean_object* v_nbuckets_72_; lean_object* v___x_73_; lean_object* v___x_74_; lean_object* v___x_75_; lean_object* v___x_76_; lean_object* v___x_77_; 
v___x_70_ = lean_array_get_size(v_data_69_);
v___x_71_ = lean_unsigned_to_nat(2u);
v_nbuckets_72_ = lean_nat_mul(v___x_70_, v___x_71_);
v___x_73_ = lean_unsigned_to_nat(0u);
v___x_74_ = lean_box(0);
v___x_75_ = lean_mk_array(v_nbuckets_72_, v___x_74_);
v___x_76_ = lean_array_propagate_mark(v_data_69_, v___x_75_);
v___x_77_ = l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8___redArg(v___x_73_, v_data_69_, v___x_76_);
return v___x_77_;
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg(lean_object* v_a_78_, lean_object* v_x_79_){
_start:
{
if (lean_obj_tag(v_x_79_) == 0)
{
uint8_t v___x_80_; 
v___x_80_ = 0;
return v___x_80_;
}
else
{
lean_object* v_key_81_; lean_object* v_tail_82_; lean_object* v_fst_83_; lean_object* v_snd_84_; lean_object* v_fst_85_; lean_object* v_snd_86_; uint8_t v___x_87_; 
v_key_81_ = lean_ctor_get(v_x_79_, 0);
v_tail_82_ = lean_ctor_get(v_x_79_, 2);
v_fst_83_ = lean_ctor_get(v_key_81_, 0);
v_snd_84_ = lean_ctor_get(v_key_81_, 1);
v_fst_85_ = lean_ctor_get(v_a_78_, 0);
v_snd_86_ = lean_ctor_get(v_a_78_, 1);
v___x_87_ = l_Lean_ExprStructEq_beq(v_fst_83_, v_fst_85_);
if (v___x_87_ == 0)
{
v_x_79_ = v_tail_82_;
goto _start;
}
else
{
uint8_t v___x_89_; 
v___x_89_ = lean_nat_dec_eq(v_snd_84_, v_snd_86_);
if (v___x_89_ == 0)
{
v_x_79_ = v_tail_82_;
goto _start;
}
else
{
return v___x_89_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg___boxed(lean_object* v_a_91_, lean_object* v_x_92_){
_start:
{
uint8_t v_res_93_; lean_object* v_r_94_; 
v_res_93_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg(v_a_91_, v_x_92_);
lean_dec(v_x_92_);
lean_dec_ref(v_a_91_);
v_r_94_ = lean_box(v_res_93_);
return v_r_94_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4___redArg(lean_object* v_a_95_, lean_object* v_b_96_, lean_object* v_x_97_){
_start:
{
if (lean_obj_tag(v_x_97_) == 0)
{
lean_dec(v_b_96_);
lean_dec_ref(v_a_95_);
return v_x_97_;
}
else
{
lean_object* v_key_98_; lean_object* v_value_99_; lean_object* v_tail_100_; lean_object* v___x_102_; uint8_t v_isShared_103_; uint8_t v_isSharedCheck_116_; 
v_key_98_ = lean_ctor_get(v_x_97_, 0);
v_value_99_ = lean_ctor_get(v_x_97_, 1);
v_tail_100_ = lean_ctor_get(v_x_97_, 2);
v_isSharedCheck_116_ = !lean_is_exclusive(v_x_97_);
if (v_isSharedCheck_116_ == 0)
{
v___x_102_ = v_x_97_;
v_isShared_103_ = v_isSharedCheck_116_;
goto v_resetjp_101_;
}
else
{
lean_inc(v_tail_100_);
lean_inc(v_value_99_);
lean_inc(v_key_98_);
lean_dec(v_x_97_);
v___x_102_ = lean_box(0);
v_isShared_103_ = v_isSharedCheck_116_;
goto v_resetjp_101_;
}
v_resetjp_101_:
{
lean_object* v_fst_109_; lean_object* v_snd_110_; lean_object* v_fst_111_; lean_object* v_snd_112_; uint8_t v___x_113_; 
v_fst_109_ = lean_ctor_get(v_key_98_, 0);
v_snd_110_ = lean_ctor_get(v_key_98_, 1);
v_fst_111_ = lean_ctor_get(v_a_95_, 0);
v_snd_112_ = lean_ctor_get(v_a_95_, 1);
v___x_113_ = l_Lean_ExprStructEq_beq(v_fst_109_, v_fst_111_);
if (v___x_113_ == 0)
{
goto v___jp_104_;
}
else
{
uint8_t v___x_114_; 
v___x_114_ = lean_nat_dec_eq(v_snd_110_, v_snd_112_);
if (v___x_114_ == 0)
{
goto v___jp_104_;
}
else
{
lean_object* v___x_115_; 
lean_del_object(v___x_102_);
lean_dec(v_value_99_);
lean_dec(v_key_98_);
v___x_115_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v___x_115_, 0, v_a_95_);
lean_ctor_set(v___x_115_, 1, v_b_96_);
lean_ctor_set(v___x_115_, 2, v_tail_100_);
return v___x_115_;
}
}
v___jp_104_:
{
lean_object* v___x_105_; lean_object* v___x_107_; 
v___x_105_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4___redArg(v_a_95_, v_b_96_, v_tail_100_);
if (v_isShared_103_ == 0)
{
lean_ctor_set(v___x_102_, 2, v___x_105_);
v___x_107_ = v___x_102_;
goto v_reusejp_106_;
}
else
{
lean_object* v_reuseFailAlloc_108_; 
v_reuseFailAlloc_108_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v_reuseFailAlloc_108_, 0, v_key_98_);
lean_ctor_set(v_reuseFailAlloc_108_, 1, v_value_99_);
lean_ctor_set(v_reuseFailAlloc_108_, 2, v___x_105_);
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
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1___redArg(lean_object* v_m_117_, lean_object* v_a_118_, lean_object* v_b_119_){
_start:
{
lean_object* v_size_120_; lean_object* v_buckets_121_; lean_object* v___x_123_; uint8_t v_isShared_124_; uint8_t v_isSharedCheck_168_; 
v_size_120_ = lean_ctor_get(v_m_117_, 0);
v_buckets_121_ = lean_ctor_get(v_m_117_, 1);
v_isSharedCheck_168_ = !lean_is_exclusive(v_m_117_);
if (v_isSharedCheck_168_ == 0)
{
v___x_123_ = v_m_117_;
v_isShared_124_ = v_isSharedCheck_168_;
goto v_resetjp_122_;
}
else
{
lean_inc(v_buckets_121_);
lean_inc(v_size_120_);
lean_dec(v_m_117_);
v___x_123_ = lean_box(0);
v_isShared_124_ = v_isSharedCheck_168_;
goto v_resetjp_122_;
}
v_resetjp_122_:
{
lean_object* v_fst_125_; lean_object* v_snd_126_; lean_object* v___x_127_; uint64_t v___x_128_; uint64_t v___x_129_; uint64_t v___x_130_; uint64_t v___x_131_; uint64_t v___x_132_; uint64_t v_fold_133_; uint64_t v___x_134_; uint64_t v___x_135_; uint64_t v___x_136_; size_t v___x_137_; size_t v___x_138_; size_t v___x_139_; size_t v___x_140_; size_t v___x_141_; lean_object* v_bkt_142_; uint8_t v___x_143_; 
v_fst_125_ = lean_ctor_get(v_a_118_, 0);
v_snd_126_ = lean_ctor_get(v_a_118_, 1);
v___x_127_ = lean_array_get_size(v_buckets_121_);
v___x_128_ = l_Lean_ExprStructEq_hash(v_fst_125_);
v___x_129_ = lean_uint64_of_nat(v_snd_126_);
v___x_130_ = lean_uint64_mix_hash(v___x_128_, v___x_129_);
v___x_131_ = 32ULL;
v___x_132_ = lean_uint64_shift_right(v___x_130_, v___x_131_);
v_fold_133_ = lean_uint64_xor(v___x_130_, v___x_132_);
v___x_134_ = 16ULL;
v___x_135_ = lean_uint64_shift_right(v_fold_133_, v___x_134_);
v___x_136_ = lean_uint64_xor(v_fold_133_, v___x_135_);
v___x_137_ = lean_uint64_to_usize(v___x_136_);
v___x_138_ = lean_usize_of_nat(v___x_127_);
v___x_139_ = ((size_t)1ULL);
v___x_140_ = lean_usize_sub(v___x_138_, v___x_139_);
v___x_141_ = lean_usize_land(v___x_137_, v___x_140_);
v_bkt_142_ = lean_array_uget_borrowed(v_buckets_121_, v___x_141_);
v___x_143_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg(v_a_118_, v_bkt_142_);
if (v___x_143_ == 0)
{
lean_object* v___x_144_; lean_object* v_size_x27_145_; lean_object* v___x_146_; lean_object* v_buckets_x27_147_; lean_object* v___x_148_; lean_object* v___x_149_; lean_object* v___x_150_; lean_object* v___x_151_; lean_object* v___x_152_; uint8_t v___x_153_; 
v___x_144_ = lean_unsigned_to_nat(1u);
v_size_x27_145_ = lean_nat_add(v_size_120_, v___x_144_);
lean_dec(v_size_120_);
lean_inc(v_bkt_142_);
v___x_146_ = lean_alloc_ctor(1, 3, 0);
lean_ctor_set(v___x_146_, 0, v_a_118_);
lean_ctor_set(v___x_146_, 1, v_b_119_);
lean_ctor_set(v___x_146_, 2, v_bkt_142_);
v_buckets_x27_147_ = lean_array_uset(v_buckets_121_, v___x_141_, v___x_146_);
v___x_148_ = lean_unsigned_to_nat(4u);
v___x_149_ = lean_nat_mul(v_size_x27_145_, v___x_148_);
v___x_150_ = lean_unsigned_to_nat(3u);
v___x_151_ = lean_nat_div(v___x_149_, v___x_150_);
lean_dec(v___x_149_);
v___x_152_ = lean_array_get_size(v_buckets_x27_147_);
v___x_153_ = lean_nat_dec_le(v___x_151_, v___x_152_);
lean_dec(v___x_151_);
if (v___x_153_ == 0)
{
lean_object* v_val_154_; lean_object* v___x_156_; 
v_val_154_ = l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3___redArg(v_buckets_x27_147_);
if (v_isShared_124_ == 0)
{
lean_ctor_set(v___x_123_, 1, v_val_154_);
lean_ctor_set(v___x_123_, 0, v_size_x27_145_);
v___x_156_ = v___x_123_;
goto v_reusejp_155_;
}
else
{
lean_object* v_reuseFailAlloc_157_; 
v_reuseFailAlloc_157_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_157_, 0, v_size_x27_145_);
lean_ctor_set(v_reuseFailAlloc_157_, 1, v_val_154_);
v___x_156_ = v_reuseFailAlloc_157_;
goto v_reusejp_155_;
}
v_reusejp_155_:
{
return v___x_156_;
}
}
else
{
lean_object* v___x_159_; 
if (v_isShared_124_ == 0)
{
lean_ctor_set(v___x_123_, 1, v_buckets_x27_147_);
lean_ctor_set(v___x_123_, 0, v_size_x27_145_);
v___x_159_ = v___x_123_;
goto v_reusejp_158_;
}
else
{
lean_object* v_reuseFailAlloc_160_; 
v_reuseFailAlloc_160_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_160_, 0, v_size_x27_145_);
lean_ctor_set(v_reuseFailAlloc_160_, 1, v_buckets_x27_147_);
v___x_159_ = v_reuseFailAlloc_160_;
goto v_reusejp_158_;
}
v_reusejp_158_:
{
return v___x_159_;
}
}
}
else
{
lean_object* v___x_161_; lean_object* v_buckets_x27_162_; lean_object* v___x_163_; lean_object* v___x_164_; lean_object* v___x_166_; 
lean_inc(v_bkt_142_);
v___x_161_ = lean_box(0);
v_buckets_x27_162_ = lean_array_uset(v_buckets_121_, v___x_141_, v___x_161_);
v___x_163_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4___redArg(v_a_118_, v_b_119_, v_bkt_142_);
v___x_164_ = lean_array_uset(v_buckets_x27_162_, v___x_141_, v___x_163_);
if (v_isShared_124_ == 0)
{
lean_ctor_set(v___x_123_, 1, v___x_164_);
v___x_166_ = v___x_123_;
goto v_reusejp_165_;
}
else
{
lean_object* v_reuseFailAlloc_167_; 
v_reuseFailAlloc_167_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_167_, 0, v_size_120_);
lean_ctor_set(v_reuseFailAlloc_167_, 1, v___x_164_);
v___x_166_ = v_reuseFailAlloc_167_;
goto v_reusejp_165_;
}
v_reusejp_165_:
{
return v___x_166_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp_spec__6(lean_object* v_msg_169_){
_start:
{
lean_object* v___x_170_; lean_object* v___x_171_; 
v___x_170_ = l_Lean_instInhabitedExpr;
v___x_171_ = lean_panic_fn_borrowed(v___x_170_, v_msg_169_);
return v___x_171_;
}
}
static lean_object* _init_l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1(void){
_start:
{
lean_object* v___x_173_; lean_object* v___f_174_; 
v___x_173_ = lean_alloc_closure((void*)(l_instDecidableEqNat___boxed), 2, 0);
v___f_174_ = lean_alloc_closure((void*)(l_instBEqOfDecidableEq___redArg___lam__0___boxed), 3, 1);
lean_closure_set(v___f_174_, 0, v___x_173_);
return v___f_174_;
}
}
LEAN_EXPORT lean_object* l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(lean_object* v_msg_184_, lean_object* v___y_185_){
_start:
{
lean_object* v___x_186_; lean_object* v___f_187_; lean_object* v___f_188_; lean_object* v___x_189_; lean_object* v___f_190_; lean_object* v___f_191_; lean_object* v___f_192_; lean_object* v___f_193_; lean_object* v___f_194_; lean_object* v___f_195_; lean_object* v___f_196_; lean_object* v___f_197_; lean_object* v___f_198_; lean_object* v___x_199_; lean_object* v___x_200_; lean_object* v___x_201_; lean_object* v___x_202_; lean_object* v___x_203_; lean_object* v___x_204_; lean_object* v___x_4808__overap_205_; lean_object* v___x_206_; 
v___x_186_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__0));
v___f_187_ = lean_obj_once(&l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1, &l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1_once, _init_l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__1);
v___f_188_ = lean_alloc_closure((void*)(l_instBEqProd___redArg___lam__0___boxed), 4, 2);
lean_closure_set(v___f_188_, 0, v___x_186_);
lean_closure_set(v___f_188_, 1, v___f_187_);
v___x_189_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__2));
v___f_190_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__3));
v___f_191_ = lean_alloc_closure((void*)(l_instHashableProd___redArg___lam__0___boxed), 3, 2);
lean_closure_set(v___f_191_, 0, v___x_189_);
lean_closure_set(v___f_191_, 1, v___f_190_);
v___f_192_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__4));
v___f_193_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__5));
v___f_194_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__6));
v___f_195_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__7));
v___f_196_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__8));
v___f_197_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__9));
v___f_198_ = ((lean_object*)(l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3___closed__10));
v___x_199_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_199_, 0, v___f_192_);
lean_ctor_set(v___x_199_, 1, v___f_193_);
v___x_200_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_200_, 0, v___x_199_);
lean_ctor_set(v___x_200_, 1, v___f_194_);
lean_ctor_set(v___x_200_, 2, v___f_195_);
lean_ctor_set(v___x_200_, 3, v___f_196_);
lean_ctor_set(v___x_200_, 4, v___f_197_);
v___x_201_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_201_, 0, v___x_200_);
lean_ctor_set(v___x_201_, 1, v___f_198_);
v___x_202_ = l_Lean_MonadStateCacheT_instMonad___redArg(v___f_188_, v___f_191_, v___x_201_);
v___x_203_ = l_Lean_instInhabitedExpr;
v___x_204_ = l_instInhabitedOfMonad___redArg(v___x_202_, v___x_203_);
v___x_4808__overap_205_ = lean_panic_fn_borrowed(v___x_204_, v_msg_184_);
lean_dec(v___x_204_);
v___x_206_ = lean_apply_1(v___x_4808__overap_205_, v___y_185_);
return v___x_206_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg(lean_object* v_a_207_, lean_object* v_x_208_){
_start:
{
if (lean_obj_tag(v_x_208_) == 0)
{
lean_object* v___x_209_; 
v___x_209_ = lean_box(0);
return v___x_209_;
}
else
{
lean_object* v_key_210_; lean_object* v_value_211_; lean_object* v_tail_212_; lean_object* v_fst_213_; lean_object* v_snd_214_; lean_object* v_fst_215_; lean_object* v_snd_216_; uint8_t v___x_217_; 
v_key_210_ = lean_ctor_get(v_x_208_, 0);
v_value_211_ = lean_ctor_get(v_x_208_, 1);
v_tail_212_ = lean_ctor_get(v_x_208_, 2);
v_fst_213_ = lean_ctor_get(v_key_210_, 0);
v_snd_214_ = lean_ctor_get(v_key_210_, 1);
v_fst_215_ = lean_ctor_get(v_a_207_, 0);
v_snd_216_ = lean_ctor_get(v_a_207_, 1);
v___x_217_ = l_Lean_ExprStructEq_beq(v_fst_213_, v_fst_215_);
if (v___x_217_ == 0)
{
v_x_208_ = v_tail_212_;
goto _start;
}
else
{
uint8_t v___x_219_; 
v___x_219_ = lean_nat_dec_eq(v_snd_214_, v_snd_216_);
if (v___x_219_ == 0)
{
v_x_208_ = v_tail_212_;
goto _start;
}
else
{
lean_object* v___x_221_; 
lean_inc(v_value_211_);
v___x_221_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_221_, 0, v_value_211_);
return v___x_221_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg___boxed(lean_object* v_a_222_, lean_object* v_x_223_){
_start:
{
lean_object* v_res_224_; 
v_res_224_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg(v_a_222_, v_x_223_);
lean_dec(v_x_223_);
lean_dec_ref(v_a_222_);
return v_res_224_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(lean_object* v_m_225_, lean_object* v_a_226_){
_start:
{
lean_object* v_buckets_227_; lean_object* v_fst_228_; lean_object* v_snd_229_; lean_object* v___x_230_; uint64_t v___x_231_; uint64_t v___x_232_; uint64_t v___x_233_; uint64_t v___x_234_; uint64_t v___x_235_; uint64_t v_fold_236_; uint64_t v___x_237_; uint64_t v___x_238_; uint64_t v___x_239_; size_t v___x_240_; size_t v___x_241_; size_t v___x_242_; size_t v___x_243_; size_t v___x_244_; lean_object* v___x_245_; lean_object* v___x_246_; 
v_buckets_227_ = lean_ctor_get(v_m_225_, 1);
v_fst_228_ = lean_ctor_get(v_a_226_, 0);
v_snd_229_ = lean_ctor_get(v_a_226_, 1);
v___x_230_ = lean_array_get_size(v_buckets_227_);
v___x_231_ = l_Lean_ExprStructEq_hash(v_fst_228_);
v___x_232_ = lean_uint64_of_nat(v_snd_229_);
v___x_233_ = lean_uint64_mix_hash(v___x_231_, v___x_232_);
v___x_234_ = 32ULL;
v___x_235_ = lean_uint64_shift_right(v___x_233_, v___x_234_);
v_fold_236_ = lean_uint64_xor(v___x_233_, v___x_235_);
v___x_237_ = 16ULL;
v___x_238_ = lean_uint64_shift_right(v_fold_236_, v___x_237_);
v___x_239_ = lean_uint64_xor(v_fold_236_, v___x_238_);
v___x_240_ = lean_uint64_to_usize(v___x_239_);
v___x_241_ = lean_usize_of_nat(v___x_230_);
v___x_242_ = ((size_t)1ULL);
v___x_243_ = lean_usize_sub(v___x_241_, v___x_242_);
v___x_244_ = lean_usize_land(v___x_240_, v___x_243_);
v___x_245_ = lean_array_uget_borrowed(v_buckets_227_, v___x_244_);
v___x_246_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg(v_a_226_, v___x_245_);
return v___x_246_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg___boxed(lean_object* v_m_247_, lean_object* v_a_248_){
_start:
{
lean_object* v_res_249_; 
v_res_249_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(v_m_247_, v_a_248_);
lean_dec_ref(v_a_248_);
lean_dec_ref(v_m_247_);
return v_res_249_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3(void){
_start:
{
lean_object* v___x_253_; lean_object* v___x_254_; lean_object* v___x_255_; lean_object* v___x_256_; lean_object* v___x_257_; lean_object* v___x_258_; 
v___x_253_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2));
v___x_254_ = lean_unsigned_to_nat(21u);
v___x_255_ = lean_unsigned_to_nat(97u);
v___x_256_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1));
v___x_257_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_258_ = l_mkPanicMessageWithDecl(v___x_257_, v___x_256_, v___x_255_, v___x_254_, v___x_253_);
return v___x_258_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4(void){
_start:
{
lean_object* v___x_259_; lean_object* v___x_260_; lean_object* v___x_261_; lean_object* v___x_262_; lean_object* v___x_263_; lean_object* v___x_264_; 
v___x_259_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2));
v___x_260_ = lean_unsigned_to_nat(21u);
v___x_261_ = lean_unsigned_to_nat(98u);
v___x_262_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1));
v___x_263_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_264_ = l_mkPanicMessageWithDecl(v___x_263_, v___x_262_, v___x_261_, v___x_260_, v___x_259_);
return v___x_264_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5(void){
_start:
{
lean_object* v___x_265_; lean_object* v___x_266_; lean_object* v___x_267_; lean_object* v___x_268_; lean_object* v___x_269_; lean_object* v___x_270_; 
v___x_265_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2));
v___x_266_ = lean_unsigned_to_nat(21u);
v___x_267_ = lean_unsigned_to_nat(99u);
v___x_268_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1));
v___x_269_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_270_ = l_mkPanicMessageWithDecl(v___x_269_, v___x_268_, v___x_267_, v___x_266_, v___x_265_);
return v___x_270_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6(void){
_start:
{
lean_object* v___x_271_; lean_object* v___x_272_; lean_object* v___x_273_; lean_object* v___x_274_; lean_object* v___x_275_; lean_object* v___x_276_; 
v___x_271_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2));
v___x_272_ = lean_unsigned_to_nat(21u);
v___x_273_ = lean_unsigned_to_nat(96u);
v___x_274_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1));
v___x_275_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_276_ = l_mkPanicMessageWithDecl(v___x_275_, v___x_274_, v___x_273_, v___x_272_, v___x_271_);
return v___x_276_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta(lean_object* v_start_277_, lean_object* v_stop_278_, lean_object* v_args_279_, lean_object* v_e_280_, lean_object* v_offset_281_, lean_object* v_a_282_){
_start:
{
lean_object* v___x_283_; uint8_t v___x_284_; 
v___x_283_ = l_Lean_Expr_looseBVarRange(v_e_280_);
v___x_284_ = lean_nat_dec_le(v___x_283_, v_offset_281_);
lean_dec(v___x_283_);
if (v___x_284_ == 0)
{
if (lean_obj_tag(v_e_280_) == 5)
{
lean_object* v_fn_285_; lean_object* v_arg_286_; lean_object* v___x_287_; lean_object* v___x_288_; 
v_fn_285_ = lean_ctor_get(v_e_280_, 0);
lean_inc_ref(v_fn_285_);
v_arg_286_ = lean_ctor_get(v_e_280_, 1);
lean_inc_ref(v_arg_286_);
lean_inc(v_offset_281_);
lean_inc_ref(v_e_280_);
v___x_287_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_287_, 0, v_e_280_);
lean_ctor_set(v___x_287_, 1, v_offset_281_);
v___x_288_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(v_a_282_, v___x_287_);
if (lean_obj_tag(v___x_288_) == 0)
{
lean_object* v___x_289_; lean_object* v_fst_290_; lean_object* v_snd_291_; lean_object* v___x_293_; uint8_t v_isShared_294_; uint8_t v_isSharedCheck_299_; 
v___x_289_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp(v_start_277_, v_stop_278_, v_args_279_, v_e_280_, v_fn_285_, v_arg_286_, v_offset_281_, v_a_282_);
v_fst_290_ = lean_ctor_get(v___x_289_, 0);
v_snd_291_ = lean_ctor_get(v___x_289_, 1);
v_isSharedCheck_299_ = !lean_is_exclusive(v___x_289_);
if (v_isSharedCheck_299_ == 0)
{
v___x_293_ = v___x_289_;
v_isShared_294_ = v_isSharedCheck_299_;
goto v_resetjp_292_;
}
else
{
lean_inc(v_snd_291_);
lean_inc(v_fst_290_);
lean_dec(v___x_289_);
v___x_293_ = lean_box(0);
v_isShared_294_ = v_isSharedCheck_299_;
goto v_resetjp_292_;
}
v_resetjp_292_:
{
lean_object* v___x_295_; lean_object* v___x_297_; 
lean_inc(v_fst_290_);
v___x_295_ = l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1___redArg(v_snd_291_, v___x_287_, v_fst_290_);
if (v_isShared_294_ == 0)
{
lean_ctor_set(v___x_293_, 1, v___x_295_);
v___x_297_ = v___x_293_;
goto v_reusejp_296_;
}
else
{
lean_object* v_reuseFailAlloc_298_; 
v_reuseFailAlloc_298_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_298_, 0, v_fst_290_);
lean_ctor_set(v_reuseFailAlloc_298_, 1, v___x_295_);
v___x_297_ = v_reuseFailAlloc_298_;
goto v_reusejp_296_;
}
v_reusejp_296_:
{
return v___x_297_;
}
}
}
else
{
lean_object* v_val_300_; lean_object* v___x_301_; 
lean_dec_ref_known(v___x_287_, 2);
lean_dec_ref(v_arg_286_);
lean_dec_ref_known(v_e_280_, 2);
lean_dec_ref(v_fn_285_);
lean_dec(v_offset_281_);
v_val_300_ = lean_ctor_get(v___x_288_, 0);
lean_inc(v_val_300_);
lean_dec_ref_known(v___x_288_, 1);
v___x_301_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_301_, 0, v_val_300_);
lean_ctor_set(v___x_301_, 1, v_a_282_);
return v___x_301_;
}
}
else
{
lean_object* v___x_302_; 
v___x_302_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_277_, v_stop_278_, v_args_279_, v_e_280_, v_offset_281_, v_a_282_);
return v___x_302_;
}
}
else
{
lean_object* v___x_303_; 
lean_dec(v_offset_281_);
v___x_303_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_303_, 0, v_e_280_);
lean_ctor_set(v___x_303_, 1, v_a_282_);
return v___x_303_;
}
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3(void){
_start:
{
lean_object* v___x_307_; lean_object* v___x_308_; lean_object* v___x_309_; lean_object* v___x_310_; lean_object* v___x_311_; lean_object* v___x_312_; 
v___x_307_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__2));
v___x_308_ = lean_unsigned_to_nat(18u);
v___x_309_ = lean_unsigned_to_nat(1913u);
v___x_310_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__1));
v___x_311_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__0));
v___x_312_ = l_mkPanicMessageWithDecl(v___x_311_, v___x_310_, v___x_309_, v___x_308_, v___x_307_);
return v___x_312_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp(lean_object* v_start_313_, lean_object* v_stop_314_, lean_object* v_args_315_, lean_object* v_e_316_, lean_object* v_f_317_, lean_object* v_a_318_, lean_object* v_offset_319_, lean_object* v_a_320_){
_start:
{
lean_object* v___x_321_; lean_object* v_fst_322_; lean_object* v_snd_323_; lean_object* v___x_324_; 
lean_inc(v_offset_319_);
v___x_321_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta(v_start_313_, v_stop_314_, v_args_315_, v_f_317_, v_offset_319_, v_a_320_);
v_fst_322_ = lean_ctor_get(v___x_321_, 0);
lean_inc(v_fst_322_);
v_snd_323_ = lean_ctor_get(v___x_321_, 1);
lean_inc(v_snd_323_);
lean_dec_ref(v___x_321_);
v___x_324_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_313_, v_stop_314_, v_args_315_, v_a_318_, v_offset_319_, v_snd_323_);
if (lean_obj_tag(v_e_316_) == 5)
{
lean_object* v_fst_325_; lean_object* v_snd_326_; lean_object* v___x_328_; uint8_t v_isShared_329_; uint8_t v_isSharedCheck_349_; 
v_fst_325_ = lean_ctor_get(v___x_324_, 0);
v_snd_326_ = lean_ctor_get(v___x_324_, 1);
v_isSharedCheck_349_ = !lean_is_exclusive(v___x_324_);
if (v_isSharedCheck_349_ == 0)
{
v___x_328_ = v___x_324_;
v_isShared_329_ = v_isSharedCheck_349_;
goto v_resetjp_327_;
}
else
{
lean_inc(v_snd_326_);
lean_inc(v_fst_325_);
lean_dec(v___x_324_);
v___x_328_ = lean_box(0);
v_isShared_329_ = v_isSharedCheck_349_;
goto v_resetjp_327_;
}
v_resetjp_327_:
{
lean_object* v_fn_330_; lean_object* v_arg_331_; size_t v___x_332_; size_t v___x_333_; uint8_t v___x_334_; 
v_fn_330_ = lean_ctor_get(v_e_316_, 0);
v_arg_331_ = lean_ctor_get(v_e_316_, 1);
v___x_332_ = lean_ptr_addr(v_fn_330_);
v___x_333_ = lean_ptr_addr(v_fst_322_);
v___x_334_ = lean_usize_dec_eq(v___x_332_, v___x_333_);
if (v___x_334_ == 0)
{
lean_object* v___x_335_; lean_object* v___x_337_; 
lean_dec_ref_known(v_e_316_, 2);
v___x_335_ = l_Lean_Expr_app___override(v_fst_322_, v_fst_325_);
if (v_isShared_329_ == 0)
{
lean_ctor_set(v___x_328_, 0, v___x_335_);
v___x_337_ = v___x_328_;
goto v_reusejp_336_;
}
else
{
lean_object* v_reuseFailAlloc_338_; 
v_reuseFailAlloc_338_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_338_, 0, v___x_335_);
lean_ctor_set(v_reuseFailAlloc_338_, 1, v_snd_326_);
v___x_337_ = v_reuseFailAlloc_338_;
goto v_reusejp_336_;
}
v_reusejp_336_:
{
return v___x_337_;
}
}
else
{
size_t v___x_339_; size_t v___x_340_; uint8_t v___x_341_; 
v___x_339_ = lean_ptr_addr(v_arg_331_);
v___x_340_ = lean_ptr_addr(v_fst_325_);
v___x_341_ = lean_usize_dec_eq(v___x_339_, v___x_340_);
if (v___x_341_ == 0)
{
lean_object* v___x_342_; lean_object* v___x_344_; 
lean_dec_ref_known(v_e_316_, 2);
v___x_342_ = l_Lean_Expr_app___override(v_fst_322_, v_fst_325_);
if (v_isShared_329_ == 0)
{
lean_ctor_set(v___x_328_, 0, v___x_342_);
v___x_344_ = v___x_328_;
goto v_reusejp_343_;
}
else
{
lean_object* v_reuseFailAlloc_345_; 
v_reuseFailAlloc_345_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_345_, 0, v___x_342_);
lean_ctor_set(v_reuseFailAlloc_345_, 1, v_snd_326_);
v___x_344_ = v_reuseFailAlloc_345_;
goto v_reusejp_343_;
}
v_reusejp_343_:
{
return v___x_344_;
}
}
else
{
lean_object* v___x_347_; 
lean_dec(v_fst_325_);
lean_dec(v_fst_322_);
if (v_isShared_329_ == 0)
{
lean_ctor_set(v___x_328_, 0, v_e_316_);
v___x_347_ = v___x_328_;
goto v_reusejp_346_;
}
else
{
lean_object* v_reuseFailAlloc_348_; 
v_reuseFailAlloc_348_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_348_, 0, v_e_316_);
lean_ctor_set(v_reuseFailAlloc_348_, 1, v_snd_326_);
v___x_347_ = v_reuseFailAlloc_348_;
goto v_reusejp_346_;
}
v_reusejp_346_:
{
return v___x_347_;
}
}
}
}
}
else
{
lean_object* v_snd_350_; lean_object* v___x_352_; uint8_t v_isShared_353_; uint8_t v_isSharedCheck_359_; 
lean_dec(v_fst_322_);
lean_dec_ref(v_e_316_);
v_snd_350_ = lean_ctor_get(v___x_324_, 1);
v_isSharedCheck_359_ = !lean_is_exclusive(v___x_324_);
if (v_isSharedCheck_359_ == 0)
{
lean_object* v_unused_360_; 
v_unused_360_ = lean_ctor_get(v___x_324_, 0);
lean_dec(v_unused_360_);
v___x_352_ = v___x_324_;
v_isShared_353_ = v_isSharedCheck_359_;
goto v_resetjp_351_;
}
else
{
lean_inc(v_snd_350_);
lean_dec(v___x_324_);
v___x_352_ = lean_box(0);
v_isShared_353_ = v_isSharedCheck_359_;
goto v_resetjp_351_;
}
v_resetjp_351_:
{
lean_object* v___x_354_; lean_object* v___x_355_; lean_object* v___x_357_; 
v___x_354_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___closed__3);
v___x_355_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp_spec__6(v___x_354_);
if (v_isShared_353_ == 0)
{
lean_ctor_set(v___x_352_, 0, v___x_355_);
v___x_357_ = v___x_352_;
goto v_reusejp_356_;
}
else
{
lean_object* v_reuseFailAlloc_358_; 
v_reuseFailAlloc_358_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_358_, 0, v___x_355_);
lean_ctor_set(v_reuseFailAlloc_358_, 1, v_snd_350_);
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
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7(void){
_start:
{
lean_object* v___x_361_; lean_object* v___x_362_; lean_object* v___x_363_; lean_object* v___x_364_; lean_object* v___x_365_; lean_object* v___x_366_; 
v___x_361_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__2));
v___x_362_ = lean_unsigned_to_nat(21u);
v___x_363_ = lean_unsigned_to_nat(100u);
v___x_364_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__1));
v___x_365_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_366_ = l_mkPanicMessageWithDecl(v___x_365_, v___x_364_, v___x_363_, v___x_362_, v___x_361_);
return v___x_366_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(lean_object* v_start_367_, lean_object* v_stop_368_, lean_object* v_args_369_, lean_object* v_e_370_, lean_object* v_offset_371_, lean_object* v_a_372_){
_start:
{
lean_object* v___x_373_; uint8_t v___x_374_; 
v___x_373_ = l_Lean_Expr_looseBVarRange(v_e_370_);
v___x_374_ = lean_nat_dec_le(v___x_373_, v_offset_371_);
lean_dec(v___x_373_);
if (v___x_374_ == 0)
{
lean_object* v___x_375_; lean_object* v_fst_377_; lean_object* v_snd_378_; lean_object* v___y_382_; lean_object* v___x_385_; 
lean_inc(v_offset_371_);
lean_inc_ref(v_e_370_);
v___x_375_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_375_, 0, v_e_370_);
lean_ctor_set(v___x_375_, 1, v_offset_371_);
v___x_385_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(v_a_372_, v___x_375_);
if (lean_obj_tag(v___x_385_) == 0)
{
switch(lean_obj_tag(v_e_370_))
{
case 0:
{
lean_object* v_deBruijnIndex_386_; lean_object* v___x_387_; 
v_deBruijnIndex_386_ = lean_ctor_get(v_e_370_, 0);
lean_inc(v_deBruijnIndex_386_);
lean_dec_ref_known(v_e_370_, 1);
v___x_387_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitBVar(v_start_367_, v_stop_368_, v_args_369_, v_deBruijnIndex_386_, v_offset_371_);
lean_dec(v_offset_371_);
lean_dec(v_deBruijnIndex_386_);
v_fst_377_ = v___x_387_;
v_snd_378_ = v_a_372_;
goto v___jp_376_;
}
case 1:
{
lean_object* v___x_388_; lean_object* v___x_389_; 
lean_dec_ref_known(v_e_370_, 1);
lean_dec(v_offset_371_);
v___x_388_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__3);
v___x_389_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(v___x_388_, v_a_372_);
v___y_382_ = v___x_389_;
goto v___jp_381_;
}
case 2:
{
lean_object* v___x_390_; lean_object* v___x_391_; 
lean_dec_ref_known(v_e_370_, 1);
lean_dec(v_offset_371_);
v___x_390_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__4);
v___x_391_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(v___x_390_, v_a_372_);
v___y_382_ = v___x_391_;
goto v___jp_381_;
}
case 3:
{
lean_object* v___x_392_; lean_object* v___x_393_; 
lean_dec_ref_known(v_e_370_, 1);
lean_dec(v_offset_371_);
v___x_392_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__5);
v___x_393_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(v___x_392_, v_a_372_);
v___y_382_ = v___x_393_;
goto v___jp_381_;
}
case 4:
{
lean_object* v___x_394_; lean_object* v___x_395_; 
lean_dec_ref_known(v_e_370_, 2);
lean_dec(v_offset_371_);
v___x_394_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__6);
v___x_395_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(v___x_394_, v_a_372_);
v___y_382_ = v___x_395_;
goto v___jp_381_;
}
case 5:
{
lean_object* v_fn_396_; lean_object* v_arg_397_; lean_object* v_head_398_; uint8_t v___x_399_; 
v_fn_396_ = lean_ctor_get(v_e_370_, 0);
v_arg_397_ = lean_ctor_get(v_e_370_, 1);
v_head_398_ = l_Lean_Expr_getAppFn(v_e_370_);
v___x_399_ = l_Lean_Expr_isBVar(v_head_398_);
if (v___x_399_ == 0)
{
lean_object* v___x_400_; 
lean_inc_ref(v_arg_397_);
lean_inc_ref(v_fn_396_);
lean_dec_ref(v_head_398_);
v___x_400_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp(v_start_367_, v_stop_368_, v_args_369_, v_e_370_, v_fn_396_, v_arg_397_, v_offset_371_, v_a_372_);
v___y_382_ = v___x_400_;
goto v___jp_381_;
}
else
{
lean_object* v___x_401_; lean_object* v_fst_402_; lean_object* v_snd_403_; lean_object* v___x_404_; lean_object* v___x_405_; lean_object* v___x_406_; size_t v_sz_407_; size_t v___x_408_; lean_object* v___x_409_; lean_object* v_fst_410_; lean_object* v_snd_411_; lean_object* v___x_412_; 
lean_inc(v_offset_371_);
v___x_401_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_head_398_, v_offset_371_, v_a_372_);
v_fst_402_ = lean_ctor_get(v___x_401_, 0);
lean_inc(v_fst_402_);
v_snd_403_ = lean_ctor_get(v___x_401_, 1);
lean_inc(v_snd_403_);
lean_dec_ref(v___x_401_);
v___x_404_ = l_Lean_Expr_getAppNumArgs(v_e_370_);
v___x_405_ = lean_mk_empty_array_with_capacity(v___x_404_);
lean_dec(v___x_404_);
v___x_406_ = l___private_Lean_Expr_0__Lean_Expr_getAppRevArgsAux(v_e_370_, v___x_405_);
v_sz_407_ = lean_array_size(v___x_406_);
v___x_408_ = ((size_t)0ULL);
v___x_409_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4(v_start_367_, v_stop_368_, v_args_369_, v_offset_371_, v_sz_407_, v___x_408_, v___x_406_, v_snd_403_);
v_fst_410_ = lean_ctor_get(v___x_409_, 0);
lean_inc(v_fst_410_);
v_snd_411_ = lean_ctor_get(v___x_409_, 1);
lean_inc(v_snd_411_);
lean_dec_ref(v___x_409_);
v___x_412_ = l_Lean_Expr_betaRev(v_fst_402_, v_fst_410_, v___x_374_, v___x_374_);
lean_dec(v_fst_410_);
v_fst_377_ = v___x_412_;
v_snd_378_ = v_snd_411_;
goto v___jp_376_;
}
}
case 6:
{
lean_object* v_binderName_413_; lean_object* v_binderType_414_; lean_object* v_body_415_; uint8_t v_binderInfo_416_; lean_object* v___x_417_; lean_object* v_fst_418_; lean_object* v_snd_419_; lean_object* v___x_420_; lean_object* v___x_421_; lean_object* v___x_422_; lean_object* v_fst_423_; lean_object* v_snd_424_; size_t v___x_425_; size_t v___x_426_; uint8_t v___x_427_; 
v_binderName_413_ = lean_ctor_get(v_e_370_, 0);
v_binderType_414_ = lean_ctor_get(v_e_370_, 1);
v_body_415_ = lean_ctor_get(v_e_370_, 2);
v_binderInfo_416_ = lean_ctor_get_uint8(v_e_370_, sizeof(void*)*3 + 8);
lean_inc(v_offset_371_);
lean_inc_ref(v_binderType_414_);
v___x_417_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_binderType_414_, v_offset_371_, v_a_372_);
v_fst_418_ = lean_ctor_get(v___x_417_, 0);
lean_inc(v_fst_418_);
v_snd_419_ = lean_ctor_get(v___x_417_, 1);
lean_inc(v_snd_419_);
lean_dec_ref(v___x_417_);
v___x_420_ = lean_unsigned_to_nat(1u);
v___x_421_ = lean_nat_add(v_offset_371_, v___x_420_);
lean_dec(v_offset_371_);
lean_inc_ref(v_body_415_);
v___x_422_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_body_415_, v___x_421_, v_snd_419_);
v_fst_423_ = lean_ctor_get(v___x_422_, 0);
lean_inc(v_fst_423_);
v_snd_424_ = lean_ctor_get(v___x_422_, 1);
lean_inc(v_snd_424_);
lean_dec_ref(v___x_422_);
v___x_425_ = lean_ptr_addr(v_binderType_414_);
v___x_426_ = lean_ptr_addr(v_fst_418_);
v___x_427_ = lean_usize_dec_eq(v___x_425_, v___x_426_);
if (v___x_427_ == 0)
{
lean_object* v___x_428_; 
lean_inc(v_binderName_413_);
lean_dec_ref_known(v_e_370_, 3);
v___x_428_ = l_Lean_Expr_lam___override(v_binderName_413_, v_fst_418_, v_fst_423_, v_binderInfo_416_);
v_fst_377_ = v___x_428_;
v_snd_378_ = v_snd_424_;
goto v___jp_376_;
}
else
{
size_t v___x_429_; size_t v___x_430_; uint8_t v___x_431_; 
v___x_429_ = lean_ptr_addr(v_body_415_);
v___x_430_ = lean_ptr_addr(v_fst_423_);
v___x_431_ = lean_usize_dec_eq(v___x_429_, v___x_430_);
if (v___x_431_ == 0)
{
lean_object* v___x_432_; 
lean_inc(v_binderName_413_);
lean_dec_ref_known(v_e_370_, 3);
v___x_432_ = l_Lean_Expr_lam___override(v_binderName_413_, v_fst_418_, v_fst_423_, v_binderInfo_416_);
v_fst_377_ = v___x_432_;
v_snd_378_ = v_snd_424_;
goto v___jp_376_;
}
else
{
uint8_t v___x_433_; 
v___x_433_ = l_Lean_instBEqBinderInfo_beq(v_binderInfo_416_, v_binderInfo_416_);
if (v___x_433_ == 0)
{
lean_object* v___x_434_; 
lean_inc(v_binderName_413_);
lean_dec_ref_known(v_e_370_, 3);
v___x_434_ = l_Lean_Expr_lam___override(v_binderName_413_, v_fst_418_, v_fst_423_, v_binderInfo_416_);
v_fst_377_ = v___x_434_;
v_snd_378_ = v_snd_424_;
goto v___jp_376_;
}
else
{
lean_dec(v_fst_423_);
lean_dec(v_fst_418_);
v_fst_377_ = v_e_370_;
v_snd_378_ = v_snd_424_;
goto v___jp_376_;
}
}
}
}
case 7:
{
lean_object* v_binderName_435_; lean_object* v_binderType_436_; lean_object* v_body_437_; uint8_t v_binderInfo_438_; lean_object* v___x_439_; lean_object* v_fst_440_; lean_object* v_snd_441_; lean_object* v___x_442_; lean_object* v___x_443_; lean_object* v___x_444_; lean_object* v_fst_445_; lean_object* v_snd_446_; size_t v___x_447_; size_t v___x_448_; uint8_t v___x_449_; 
v_binderName_435_ = lean_ctor_get(v_e_370_, 0);
v_binderType_436_ = lean_ctor_get(v_e_370_, 1);
v_body_437_ = lean_ctor_get(v_e_370_, 2);
v_binderInfo_438_ = lean_ctor_get_uint8(v_e_370_, sizeof(void*)*3 + 8);
lean_inc(v_offset_371_);
lean_inc_ref(v_binderType_436_);
v___x_439_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_binderType_436_, v_offset_371_, v_a_372_);
v_fst_440_ = lean_ctor_get(v___x_439_, 0);
lean_inc(v_fst_440_);
v_snd_441_ = lean_ctor_get(v___x_439_, 1);
lean_inc(v_snd_441_);
lean_dec_ref(v___x_439_);
v___x_442_ = lean_unsigned_to_nat(1u);
v___x_443_ = lean_nat_add(v_offset_371_, v___x_442_);
lean_dec(v_offset_371_);
lean_inc_ref(v_body_437_);
v___x_444_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_body_437_, v___x_443_, v_snd_441_);
v_fst_445_ = lean_ctor_get(v___x_444_, 0);
lean_inc(v_fst_445_);
v_snd_446_ = lean_ctor_get(v___x_444_, 1);
lean_inc(v_snd_446_);
lean_dec_ref(v___x_444_);
v___x_447_ = lean_ptr_addr(v_binderType_436_);
v___x_448_ = lean_ptr_addr(v_fst_440_);
v___x_449_ = lean_usize_dec_eq(v___x_447_, v___x_448_);
if (v___x_449_ == 0)
{
lean_object* v___x_450_; 
lean_inc(v_binderName_435_);
lean_dec_ref_known(v_e_370_, 3);
v___x_450_ = l_Lean_Expr_forallE___override(v_binderName_435_, v_fst_440_, v_fst_445_, v_binderInfo_438_);
v_fst_377_ = v___x_450_;
v_snd_378_ = v_snd_446_;
goto v___jp_376_;
}
else
{
size_t v___x_451_; size_t v___x_452_; uint8_t v___x_453_; 
v___x_451_ = lean_ptr_addr(v_body_437_);
v___x_452_ = lean_ptr_addr(v_fst_445_);
v___x_453_ = lean_usize_dec_eq(v___x_451_, v___x_452_);
if (v___x_453_ == 0)
{
lean_object* v___x_454_; 
lean_inc(v_binderName_435_);
lean_dec_ref_known(v_e_370_, 3);
v___x_454_ = l_Lean_Expr_forallE___override(v_binderName_435_, v_fst_440_, v_fst_445_, v_binderInfo_438_);
v_fst_377_ = v___x_454_;
v_snd_378_ = v_snd_446_;
goto v___jp_376_;
}
else
{
uint8_t v___x_455_; 
v___x_455_ = l_Lean_instBEqBinderInfo_beq(v_binderInfo_438_, v_binderInfo_438_);
if (v___x_455_ == 0)
{
lean_object* v___x_456_; 
lean_inc(v_binderName_435_);
lean_dec_ref_known(v_e_370_, 3);
v___x_456_ = l_Lean_Expr_forallE___override(v_binderName_435_, v_fst_440_, v_fst_445_, v_binderInfo_438_);
v_fst_377_ = v___x_456_;
v_snd_378_ = v_snd_446_;
goto v___jp_376_;
}
else
{
lean_dec(v_fst_445_);
lean_dec(v_fst_440_);
v_fst_377_ = v_e_370_;
v_snd_378_ = v_snd_446_;
goto v___jp_376_;
}
}
}
}
case 8:
{
lean_object* v_declName_457_; lean_object* v_type_458_; lean_object* v_value_459_; lean_object* v_body_460_; uint8_t v_nondep_461_; lean_object* v___x_462_; lean_object* v_fst_463_; lean_object* v_snd_464_; lean_object* v___x_465_; lean_object* v_fst_466_; lean_object* v_snd_467_; lean_object* v___x_468_; lean_object* v___x_469_; lean_object* v___x_470_; lean_object* v_fst_471_; lean_object* v_snd_472_; size_t v___x_473_; size_t v___x_474_; uint8_t v___x_475_; 
v_declName_457_ = lean_ctor_get(v_e_370_, 0);
v_type_458_ = lean_ctor_get(v_e_370_, 1);
v_value_459_ = lean_ctor_get(v_e_370_, 2);
v_body_460_ = lean_ctor_get(v_e_370_, 3);
v_nondep_461_ = lean_ctor_get_uint8(v_e_370_, sizeof(void*)*4 + 8);
lean_inc_n(v_offset_371_, 2);
lean_inc_ref(v_type_458_);
v___x_462_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_type_458_, v_offset_371_, v_a_372_);
v_fst_463_ = lean_ctor_get(v___x_462_, 0);
lean_inc(v_fst_463_);
v_snd_464_ = lean_ctor_get(v___x_462_, 1);
lean_inc(v_snd_464_);
lean_dec_ref(v___x_462_);
lean_inc_ref(v_value_459_);
v___x_465_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_value_459_, v_offset_371_, v_snd_464_);
v_fst_466_ = lean_ctor_get(v___x_465_, 0);
lean_inc(v_fst_466_);
v_snd_467_ = lean_ctor_get(v___x_465_, 1);
lean_inc(v_snd_467_);
lean_dec_ref(v___x_465_);
v___x_468_ = lean_unsigned_to_nat(1u);
v___x_469_ = lean_nat_add(v_offset_371_, v___x_468_);
lean_dec(v_offset_371_);
lean_inc_ref(v_body_460_);
v___x_470_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_body_460_, v___x_469_, v_snd_467_);
v_fst_471_ = lean_ctor_get(v___x_470_, 0);
lean_inc(v_fst_471_);
v_snd_472_ = lean_ctor_get(v___x_470_, 1);
lean_inc(v_snd_472_);
lean_dec_ref(v___x_470_);
v___x_473_ = lean_ptr_addr(v_type_458_);
v___x_474_ = lean_ptr_addr(v_fst_463_);
v___x_475_ = lean_usize_dec_eq(v___x_473_, v___x_474_);
if (v___x_475_ == 0)
{
lean_object* v___x_476_; 
lean_inc(v_declName_457_);
lean_dec_ref_known(v_e_370_, 4);
v___x_476_ = l_Lean_Expr_letE___override(v_declName_457_, v_fst_463_, v_fst_466_, v_fst_471_, v_nondep_461_);
v_fst_377_ = v___x_476_;
v_snd_378_ = v_snd_472_;
goto v___jp_376_;
}
else
{
size_t v___x_477_; size_t v___x_478_; uint8_t v___x_479_; 
v___x_477_ = lean_ptr_addr(v_value_459_);
v___x_478_ = lean_ptr_addr(v_fst_466_);
v___x_479_ = lean_usize_dec_eq(v___x_477_, v___x_478_);
if (v___x_479_ == 0)
{
lean_object* v___x_480_; 
lean_inc(v_declName_457_);
lean_dec_ref_known(v_e_370_, 4);
v___x_480_ = l_Lean_Expr_letE___override(v_declName_457_, v_fst_463_, v_fst_466_, v_fst_471_, v_nondep_461_);
v_fst_377_ = v___x_480_;
v_snd_378_ = v_snd_472_;
goto v___jp_376_;
}
else
{
size_t v___x_481_; size_t v___x_482_; uint8_t v___x_483_; 
v___x_481_ = lean_ptr_addr(v_body_460_);
v___x_482_ = lean_ptr_addr(v_fst_471_);
v___x_483_ = lean_usize_dec_eq(v___x_481_, v___x_482_);
if (v___x_483_ == 0)
{
lean_object* v___x_484_; 
lean_inc(v_declName_457_);
lean_dec_ref_known(v_e_370_, 4);
v___x_484_ = l_Lean_Expr_letE___override(v_declName_457_, v_fst_463_, v_fst_466_, v_fst_471_, v_nondep_461_);
v_fst_377_ = v___x_484_;
v_snd_378_ = v_snd_472_;
goto v___jp_376_;
}
else
{
lean_dec(v_fst_471_);
lean_dec(v_fst_466_);
lean_dec(v_fst_463_);
v_fst_377_ = v_e_370_;
v_snd_378_ = v_snd_472_;
goto v___jp_376_;
}
}
}
}
case 9:
{
lean_object* v___x_485_; lean_object* v___x_486_; 
lean_dec_ref_known(v_e_370_, 1);
lean_dec(v_offset_371_);
v___x_485_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7, &l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7_once, _init_l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__7);
v___x_486_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__3(v___x_485_, v_a_372_);
v___y_382_ = v___x_486_;
goto v___jp_381_;
}
case 10:
{
lean_object* v_data_487_; lean_object* v_expr_488_; lean_object* v___x_489_; lean_object* v_fst_490_; lean_object* v_snd_491_; size_t v___x_492_; size_t v___x_493_; uint8_t v___x_494_; 
v_data_487_ = lean_ctor_get(v_e_370_, 0);
v_expr_488_ = lean_ctor_get(v_e_370_, 1);
lean_inc_ref(v_expr_488_);
v___x_489_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_expr_488_, v_offset_371_, v_a_372_);
v_fst_490_ = lean_ctor_get(v___x_489_, 0);
lean_inc(v_fst_490_);
v_snd_491_ = lean_ctor_get(v___x_489_, 1);
lean_inc(v_snd_491_);
lean_dec_ref(v___x_489_);
v___x_492_ = lean_ptr_addr(v_expr_488_);
v___x_493_ = lean_ptr_addr(v_fst_490_);
v___x_494_ = lean_usize_dec_eq(v___x_492_, v___x_493_);
if (v___x_494_ == 0)
{
lean_object* v___x_495_; 
lean_inc(v_data_487_);
lean_dec_ref_known(v_e_370_, 2);
v___x_495_ = l_Lean_Expr_mdata___override(v_data_487_, v_fst_490_);
v_fst_377_ = v___x_495_;
v_snd_378_ = v_snd_491_;
goto v___jp_376_;
}
else
{
lean_dec(v_fst_490_);
v_fst_377_ = v_e_370_;
v_snd_378_ = v_snd_491_;
goto v___jp_376_;
}
}
default: 
{
lean_object* v_typeName_496_; lean_object* v_idx_497_; lean_object* v_struct_498_; lean_object* v___x_499_; lean_object* v_fst_500_; lean_object* v_snd_501_; size_t v___x_502_; size_t v___x_503_; uint8_t v___x_504_; 
v_typeName_496_ = lean_ctor_get(v_e_370_, 0);
v_idx_497_ = lean_ctor_get(v_e_370_, 1);
v_struct_498_ = lean_ctor_get(v_e_370_, 2);
lean_inc_ref(v_struct_498_);
v___x_499_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_367_, v_stop_368_, v_args_369_, v_struct_498_, v_offset_371_, v_a_372_);
v_fst_500_ = lean_ctor_get(v___x_499_, 0);
lean_inc(v_fst_500_);
v_snd_501_ = lean_ctor_get(v___x_499_, 1);
lean_inc(v_snd_501_);
lean_dec_ref(v___x_499_);
v___x_502_ = lean_ptr_addr(v_struct_498_);
v___x_503_ = lean_ptr_addr(v_fst_500_);
v___x_504_ = lean_usize_dec_eq(v___x_502_, v___x_503_);
if (v___x_504_ == 0)
{
lean_object* v___x_505_; 
lean_inc(v_idx_497_);
lean_inc(v_typeName_496_);
lean_dec_ref_known(v_e_370_, 3);
v___x_505_ = l_Lean_Expr_proj___override(v_typeName_496_, v_idx_497_, v_fst_500_);
v_fst_377_ = v___x_505_;
v_snd_378_ = v_snd_501_;
goto v___jp_376_;
}
else
{
lean_dec(v_fst_500_);
v_fst_377_ = v_e_370_;
v_snd_378_ = v_snd_501_;
goto v___jp_376_;
}
}
}
}
else
{
lean_object* v_val_506_; lean_object* v___x_507_; 
lean_dec_ref_known(v___x_375_, 2);
lean_dec(v_offset_371_);
lean_dec_ref(v_e_370_);
v_val_506_ = lean_ctor_get(v___x_385_, 0);
lean_inc(v_val_506_);
lean_dec_ref_known(v___x_385_, 1);
v___x_507_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_507_, 0, v_val_506_);
lean_ctor_set(v___x_507_, 1, v_a_372_);
return v___x_507_;
}
v___jp_376_:
{
lean_object* v___x_379_; lean_object* v___x_380_; 
lean_inc_ref(v_fst_377_);
v___x_379_ = l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1___redArg(v_snd_378_, v___x_375_, v_fst_377_);
v___x_380_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_380_, 0, v_fst_377_);
lean_ctor_set(v___x_380_, 1, v___x_379_);
return v___x_380_;
}
v___jp_381_:
{
lean_object* v_fst_383_; lean_object* v_snd_384_; 
v_fst_383_ = lean_ctor_get(v___y_382_, 0);
lean_inc(v_fst_383_);
v_snd_384_ = lean_ctor_get(v___y_382_, 1);
lean_inc(v_snd_384_);
lean_dec_ref(v___y_382_);
v_fst_377_ = v_fst_383_;
v_snd_378_ = v_snd_384_;
goto v___jp_376_;
}
}
else
{
lean_object* v___x_508_; 
lean_dec(v_offset_371_);
v___x_508_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_508_, 0, v_e_370_);
lean_ctor_set(v___x_508_, 1, v_a_372_);
return v___x_508_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4(lean_object* v_start_509_, lean_object* v_stop_510_, lean_object* v_args_511_, lean_object* v_offset_512_, size_t v_sz_513_, size_t v_i_514_, lean_object* v_bs_515_, lean_object* v___y_516_){
_start:
{
uint8_t v___x_517_; 
v___x_517_ = lean_usize_dec_lt(v_i_514_, v_sz_513_);
if (v___x_517_ == 0)
{
lean_object* v___x_518_; 
lean_dec(v_offset_512_);
v___x_518_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_518_, 0, v_bs_515_);
lean_ctor_set(v___x_518_, 1, v___y_516_);
return v___x_518_;
}
else
{
lean_object* v_v_519_; lean_object* v___x_520_; lean_object* v_fst_521_; lean_object* v_snd_522_; lean_object* v___x_523_; lean_object* v_bs_x27_524_; size_t v___x_525_; size_t v___x_526_; lean_object* v___x_527_; 
v_v_519_ = lean_array_uget_borrowed(v_bs_515_, v_i_514_);
lean_inc(v_offset_512_);
lean_inc(v_v_519_);
v___x_520_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_509_, v_stop_510_, v_args_511_, v_v_519_, v_offset_512_, v___y_516_);
v_fst_521_ = lean_ctor_get(v___x_520_, 0);
lean_inc(v_fst_521_);
v_snd_522_ = lean_ctor_get(v___x_520_, 1);
lean_inc(v_snd_522_);
lean_dec_ref(v___x_520_);
v___x_523_ = lean_unsigned_to_nat(0u);
v_bs_x27_524_ = lean_array_uset(v_bs_515_, v_i_514_, v___x_523_);
v___x_525_ = ((size_t)1ULL);
v___x_526_ = lean_usize_add(v_i_514_, v___x_525_);
v___x_527_ = lean_array_uset(v_bs_x27_524_, v_i_514_, v_fst_521_);
v_i_514_ = v___x_526_;
v_bs_515_ = v___x_527_;
v___y_516_ = v_snd_522_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4___boxed(lean_object* v_start_529_, lean_object* v_stop_530_, lean_object* v_args_531_, lean_object* v_offset_532_, lean_object* v_sz_533_, lean_object* v_i_534_, lean_object* v_bs_535_, lean_object* v___y_536_){
_start:
{
size_t v_sz_boxed_537_; size_t v_i_boxed_538_; lean_object* v_res_539_; 
v_sz_boxed_537_ = lean_unbox_usize(v_sz_533_);
lean_dec(v_sz_533_);
v_i_boxed_538_ = lean_unbox_usize(v_i_534_);
lean_dec(v_i_534_);
v_res_539_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit_spec__4(v_start_529_, v_stop_530_, v_args_531_, v_offset_532_, v_sz_boxed_537_, v_i_boxed_538_, v_bs_535_, v___y_536_);
lean_dec_ref(v_args_531_);
lean_dec(v_stop_530_);
lean_dec(v_start_529_);
return v_res_539_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta___boxed(lean_object* v_start_540_, lean_object* v_stop_541_, lean_object* v_args_542_, lean_object* v_e_543_, lean_object* v_offset_544_, lean_object* v_a_545_){
_start:
{
lean_object* v_res_546_; 
v_res_546_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta(v_start_540_, v_stop_541_, v_args_542_, v_e_543_, v_offset_544_, v_a_545_);
lean_dec_ref(v_args_542_);
lean_dec(v_stop_541_);
lean_dec(v_start_540_);
return v_res_546_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp___boxed(lean_object* v_start_547_, lean_object* v_stop_548_, lean_object* v_args_549_, lean_object* v_e_550_, lean_object* v_f_551_, lean_object* v_a_552_, lean_object* v_offset_553_, lean_object* v_a_554_){
_start:
{
lean_object* v_res_555_; 
v_res_555_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp(v_start_547_, v_stop_548_, v_args_549_, v_e_550_, v_f_551_, v_a_552_, v_offset_553_, v_a_554_);
lean_dec_ref(v_args_549_);
lean_dec(v_stop_548_);
lean_dec(v_start_547_);
return v_res_555_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___boxed(lean_object* v_start_556_, lean_object* v_stop_557_, lean_object* v_args_558_, lean_object* v_e_559_, lean_object* v_offset_560_, lean_object* v_a_561_){
_start:
{
lean_object* v_res_562_; 
v_res_562_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_556_, v_stop_557_, v_args_558_, v_e_559_, v_offset_560_, v_a_561_);
lean_dec_ref(v_args_558_);
lean_dec(v_stop_557_);
lean_dec(v_start_556_);
return v_res_562_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0(lean_object* v_00_u03b2_563_, lean_object* v_m_564_, lean_object* v_a_565_){
_start:
{
lean_object* v___x_566_; 
v___x_566_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___redArg(v_m_564_, v_a_565_);
return v___x_566_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0___boxed(lean_object* v_00_u03b2_567_, lean_object* v_m_568_, lean_object* v_a_569_){
_start:
{
lean_object* v_res_570_; 
v_res_570_ = l_Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0(v_00_u03b2_567_, v_m_568_, v_a_569_);
lean_dec_ref(v_a_569_);
lean_dec_ref(v_m_568_);
return v_res_570_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1(lean_object* v_00_u03b2_571_, lean_object* v_m_572_, lean_object* v_a_573_, lean_object* v_b_574_){
_start:
{
lean_object* v___x_575_; 
v___x_575_ = l_Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1___redArg(v_m_572_, v_a_573_, v_b_574_);
return v___x_575_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0(lean_object* v_00_u03b2_576_, lean_object* v_a_577_, lean_object* v_x_578_){
_start:
{
lean_object* v___x_579_; 
v___x_579_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___redArg(v_a_577_, v_x_578_);
return v___x_579_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0___boxed(lean_object* v_00_u03b2_580_, lean_object* v_a_581_, lean_object* v_x_582_){
_start:
{
lean_object* v_res_583_; 
v_res_583_ = l_Std_DHashMap_Internal_AssocList_get_x3f___at___00Std_DHashMap_Internal_Raw_u2080_Const_get_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__0_spec__0(v_00_u03b2_580_, v_a_581_, v_x_582_);
lean_dec(v_x_582_);
lean_dec_ref(v_a_581_);
return v_res_583_;
}
}
LEAN_EXPORT uint8_t l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2(lean_object* v_00_u03b2_584_, lean_object* v_a_585_, lean_object* v_x_586_){
_start:
{
uint8_t v___x_587_; 
v___x_587_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___redArg(v_a_585_, v_x_586_);
return v___x_587_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2___boxed(lean_object* v_00_u03b2_588_, lean_object* v_a_589_, lean_object* v_x_590_){
_start:
{
uint8_t v_res_591_; lean_object* v_r_592_; 
v_res_591_ = l_Std_DHashMap_Internal_AssocList_contains___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__2(v_00_u03b2_588_, v_a_589_, v_x_590_);
lean_dec(v_x_590_);
lean_dec_ref(v_a_589_);
v_r_592_ = lean_box(v_res_591_);
return v_r_592_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3(lean_object* v_00_u03b2_593_, lean_object* v_data_594_){
_start:
{
lean_object* v___x_595_; 
v___x_595_ = l_Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3___redArg(v_data_594_);
return v___x_595_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4(lean_object* v_00_u03b2_596_, lean_object* v_a_597_, lean_object* v_b_598_, lean_object* v_x_599_){
_start:
{
lean_object* v___x_600_; 
v___x_600_ = l_Std_DHashMap_Internal_AssocList_replace___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__4___redArg(v_a_597_, v_b_598_, v_x_599_);
return v___x_600_;
}
}
LEAN_EXPORT lean_object* l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8(lean_object* v_00_u03b2_601_, lean_object* v_i_602_, lean_object* v_source_603_, lean_object* v_target_604_){
_start:
{
lean_object* v___x_605_; 
v___x_605_ = l___private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8___redArg(v_i_602_, v_source_603_, v_target_604_);
return v___x_605_;
}
}
LEAN_EXPORT lean_object* l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10(lean_object* v_00_u03b2_606_, lean_object* v_x_607_, lean_object* v_x_608_){
_start:
{
lean_object* v___x_609_; 
v___x_609_ = l_Std_DHashMap_Internal_AssocList_foldlM___at___00__private_Std_Data_DHashMap_Internal_Defs_0__Std_DHashMap_Internal_Raw_u2080_expand_go___at___00Std_DHashMap_Internal_Raw_u2080_expand___at___00Std_DHashMap_Internal_Raw_u2080_insert___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitWithoutBeta_spec__1_spec__3_spec__8_spec__10___redArg(v_x_607_, v_x_608_);
return v___x_609_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0(lean_object* v_as_610_, size_t v_i_611_, size_t v_stop_612_){
_start:
{
uint8_t v___x_613_; 
v___x_613_ = lean_usize_dec_eq(v_i_611_, v_stop_612_);
if (v___x_613_ == 0)
{
lean_object* v___x_614_; lean_object* v___x_615_; uint8_t v___x_616_; 
v___x_614_ = lean_array_uget_borrowed(v_as_610_, v_i_611_);
v___x_615_ = l_Lean_Expr_consumeMData(v___x_614_);
v___x_616_ = l_Lean_Expr_isLambda(v___x_615_);
lean_dec_ref(v___x_615_);
if (v___x_616_ == 0)
{
size_t v___x_617_; size_t v___x_618_; 
v___x_617_ = ((size_t)1ULL);
v___x_618_ = lean_usize_add(v_i_611_, v___x_617_);
v_i_611_ = v___x_618_;
goto _start;
}
else
{
return v___x_616_;
}
}
else
{
uint8_t v___x_620_; 
v___x_620_ = 0;
return v___x_620_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0___boxed(lean_object* v_as_621_, lean_object* v_i_622_, lean_object* v_stop_623_){
_start:
{
size_t v_i_boxed_624_; size_t v_stop_boxed_625_; uint8_t v_res_626_; lean_object* v_r_627_; 
v_i_boxed_624_ = lean_unbox_usize(v_i_622_);
lean_dec(v_i_622_);
v_stop_boxed_625_ = lean_unbox_usize(v_stop_623_);
lean_dec(v_stop_623_);
v_res_626_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0(v_as_621_, v_i_boxed_624_, v_stop_boxed_625_);
lean_dec_ref(v_as_621_);
v_r_627_ = lean_box(v_res_626_);
return v_r_627_;
}
}
static lean_object* _init_l_Lean_Expr_instantiateBetaRevRange___closed__2(void){
_start:
{
lean_object* v___x_630_; lean_object* v___x_631_; lean_object* v___x_632_; lean_object* v___x_633_; lean_object* v___x_634_; lean_object* v___x_635_; 
v___x_630_ = ((lean_object*)(l_Lean_Expr_instantiateBetaRevRange___closed__1));
v___x_631_ = lean_unsigned_to_nat(4u);
v___x_632_ = lean_unsigned_to_nat(40u);
v___x_633_ = ((lean_object*)(l_Lean_Expr_instantiateBetaRevRange___closed__0));
v___x_634_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit___closed__0));
v___x_635_ = l_mkPanicMessageWithDecl(v___x_634_, v___x_633_, v___x_632_, v___x_631_, v___x_630_);
return v___x_635_;
}
}
static lean_object* _init_l_Lean_Expr_instantiateBetaRevRange___closed__3(void){
_start:
{
lean_object* v___x_636_; lean_object* v___x_637_; lean_object* v___x_638_; 
v___x_636_ = lean_box(0);
v___x_637_ = lean_unsigned_to_nat(16u);
v___x_638_ = lean_mk_array(v___x_637_, v___x_636_);
return v___x_638_;
}
}
static lean_object* _init_l_Lean_Expr_instantiateBetaRevRange___closed__4(void){
_start:
{
lean_object* v___x_639_; lean_object* v___x_640_; lean_object* v___x_641_; 
v___x_639_ = lean_obj_once(&l_Lean_Expr_instantiateBetaRevRange___closed__3, &l_Lean_Expr_instantiateBetaRevRange___closed__3_once, _init_l_Lean_Expr_instantiateBetaRevRange___closed__3);
v___x_640_ = lean_unsigned_to_nat(0u);
v___x_641_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_641_, 0, v___x_640_);
lean_ctor_set(v___x_641_, 1, v___x_639_);
return v___x_641_;
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_instantiateBetaRevRange(lean_object* v_e_642_, lean_object* v_start_643_, lean_object* v_stop_644_, lean_object* v_args_645_){
_start:
{
uint8_t v___x_646_; 
v___x_646_ = l_Lean_Expr_hasLooseBVars(v_e_642_);
if (v___x_646_ == 0)
{
return v_e_642_;
}
else
{
uint8_t v___x_647_; 
v___x_647_ = lean_nat_dec_lt(v_start_643_, v_stop_644_);
if (v___x_647_ == 0)
{
return v_e_642_;
}
else
{
lean_object* v___x_648_; uint8_t v___x_649_; 
v___x_648_ = lean_array_get_size(v_args_645_);
v___x_649_ = lean_nat_dec_le(v_stop_644_, v___x_648_);
if (v___x_649_ == 0)
{
lean_object* v___x_650_; lean_object* v___x_651_; 
lean_dec_ref(v_e_642_);
v___x_650_ = lean_obj_once(&l_Lean_Expr_instantiateBetaRevRange___closed__2, &l_Lean_Expr_instantiateBetaRevRange___closed__2_once, _init_l_Lean_Expr_instantiateBetaRevRange___closed__2);
v___x_651_ = l_panic___at___00__private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visitApp_spec__6(v___x_650_);
return v___x_651_;
}
else
{
if (v___x_647_ == 0)
{
lean_object* v___x_652_; 
v___x_652_ = lean_expr_instantiate_rev_range(v_e_642_, v_start_643_, v_stop_644_, v_args_645_);
lean_dec_ref(v_e_642_);
return v___x_652_;
}
else
{
size_t v___x_653_; size_t v___x_654_; uint8_t v___x_655_; 
v___x_653_ = lean_usize_of_nat(v_start_643_);
v___x_654_ = lean_usize_of_nat(v_stop_644_);
v___x_655_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Lean_Expr_instantiateBetaRevRange_spec__0(v_args_645_, v___x_653_, v___x_654_);
if (v___x_655_ == 0)
{
lean_object* v___x_656_; 
v___x_656_ = lean_expr_instantiate_rev_range(v_e_642_, v_start_643_, v_stop_644_, v_args_645_);
lean_dec_ref(v_e_642_);
return v___x_656_;
}
else
{
lean_object* v___x_657_; lean_object* v___x_658_; lean_object* v___x_659_; lean_object* v_fst_660_; 
v___x_657_ = lean_unsigned_to_nat(0u);
v___x_658_ = lean_obj_once(&l_Lean_Expr_instantiateBetaRevRange___closed__4, &l_Lean_Expr_instantiateBetaRevRange___closed__4_once, _init_l_Lean_Expr_instantiateBetaRevRange___closed__4);
v___x_659_ = l___private_Lean_Meta_InferType_0__Lean_Expr_instantiateBetaRevRange_visit(v_start_643_, v_stop_644_, v_args_645_, v_e_642_, v___x_657_, v___x_658_);
v_fst_660_ = lean_ctor_get(v___x_659_, 0);
lean_inc(v_fst_660_);
lean_dec_ref(v___x_659_);
return v_fst_660_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Expr_instantiateBetaRevRange___boxed(lean_object* v_e_661_, lean_object* v_start_662_, lean_object* v_stop_663_, lean_object* v_args_664_){
_start:
{
lean_object* v_res_665_; 
v_res_665_ = l_Lean_Expr_instantiateBetaRevRange(v_e_661_, v_start_662_, v_stop_663_, v_args_664_);
lean_dec_ref(v_args_664_);
lean_dec(v_stop_663_);
lean_dec(v_start_662_);
return v_res_665_;
}
}
LEAN_EXPORT lean_object* l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0(lean_object* v_msgData_666_, lean_object* v___y_667_, lean_object* v___y_668_, lean_object* v___y_669_, lean_object* v___y_670_){
_start:
{
lean_object* v___x_672_; lean_object* v_env_673_; uint8_t v___x_674_; lean_object* v_env_675_; lean_object* v___x_676_; lean_object* v_toCold_677_; lean_object* v_mctx_678_; lean_object* v_lctx_679_; lean_object* v_options_680_; lean_object* v___x_681_; lean_object* v___x_682_; lean_object* v___x_683_; 
v___x_672_ = lean_st_ref_get(v___y_670_);
v_env_673_ = lean_ctor_get(v___x_672_, 0);
lean_inc_ref(v_env_673_);
lean_dec(v___x_672_);
v___x_674_ = 0;
v_env_675_ = l_Lean_Environment_setRecordingDeps(v_env_673_, v___x_674_);
v___x_676_ = lean_st_ref_get(v___y_668_);
v_toCold_677_ = lean_ctor_get(v___y_669_, 0);
v_mctx_678_ = lean_ctor_get(v___x_676_, 0);
lean_inc_ref(v_mctx_678_);
lean_dec(v___x_676_);
v_lctx_679_ = lean_ctor_get(v___y_667_, 2);
v_options_680_ = lean_ctor_get(v_toCold_677_, 2);
lean_inc_ref(v_options_680_);
lean_inc_ref(v_lctx_679_);
v___x_681_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v___x_681_, 0, v_env_675_);
lean_ctor_set(v___x_681_, 1, v_mctx_678_);
lean_ctor_set(v___x_681_, 2, v_lctx_679_);
lean_ctor_set(v___x_681_, 3, v_options_680_);
v___x_682_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v___x_682_, 0, v___x_681_);
lean_ctor_set(v___x_682_, 1, v_msgData_666_);
v___x_683_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_683_, 0, v___x_682_);
return v___x_683_;
}
}
LEAN_EXPORT lean_object* l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0___boxed(lean_object* v_msgData_684_, lean_object* v___y_685_, lean_object* v___y_686_, lean_object* v___y_687_, lean_object* v___y_688_, lean_object* v___y_689_){
_start:
{
lean_object* v_res_690_; 
v_res_690_ = l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0(v_msgData_684_, v___y_685_, v___y_686_, v___y_687_, v___y_688_);
lean_dec(v___y_688_);
lean_dec_ref(v___y_687_);
lean_dec(v___y_686_);
lean_dec_ref(v___y_685_);
return v_res_690_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(lean_object* v_msg_691_, lean_object* v___y_692_, lean_object* v___y_693_, lean_object* v___y_694_, lean_object* v___y_695_){
_start:
{
lean_object* v_ref_697_; lean_object* v___x_698_; lean_object* v_a_699_; lean_object* v___x_701_; uint8_t v_isShared_702_; uint8_t v_isSharedCheck_707_; 
v_ref_697_ = lean_ctor_get(v___y_694_, 2);
v___x_698_ = l_Lean_addMessageContextFull___at___00Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0_spec__0(v_msg_691_, v___y_692_, v___y_693_, v___y_694_, v___y_695_);
v_a_699_ = lean_ctor_get(v___x_698_, 0);
v_isSharedCheck_707_ = !lean_is_exclusive(v___x_698_);
if (v_isSharedCheck_707_ == 0)
{
v___x_701_ = v___x_698_;
v_isShared_702_ = v_isSharedCheck_707_;
goto v_resetjp_700_;
}
else
{
lean_inc(v_a_699_);
lean_dec(v___x_698_);
v___x_701_ = lean_box(0);
v_isShared_702_ = v_isSharedCheck_707_;
goto v_resetjp_700_;
}
v_resetjp_700_:
{
lean_object* v___x_703_; lean_object* v___x_705_; 
lean_inc(v_ref_697_);
v___x_703_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_703_, 0, v_ref_697_);
lean_ctor_set(v___x_703_, 1, v_a_699_);
if (v_isShared_702_ == 0)
{
lean_ctor_set_tag(v___x_701_, 1);
lean_ctor_set(v___x_701_, 0, v___x_703_);
v___x_705_ = v___x_701_;
goto v_reusejp_704_;
}
else
{
lean_object* v_reuseFailAlloc_706_; 
v_reuseFailAlloc_706_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_706_, 0, v___x_703_);
v___x_705_ = v_reuseFailAlloc_706_;
goto v_reusejp_704_;
}
v_reusejp_704_:
{
return v___x_705_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg___boxed(lean_object* v_msg_708_, lean_object* v___y_709_, lean_object* v___y_710_, lean_object* v___y_711_, lean_object* v___y_712_, lean_object* v___y_713_){
_start:
{
lean_object* v_res_714_; 
v_res_714_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v_msg_708_, v___y_709_, v___y_710_, v___y_711_, v___y_712_);
lean_dec(v___y_712_);
lean_dec_ref(v___y_711_);
lean_dec(v___y_710_);
lean_dec_ref(v___y_709_);
return v_res_714_;
}
}
static lean_object* _init_l_Lean_Meta_throwFunctionExpected___redArg___closed__1(void){
_start:
{
lean_object* v___x_716_; lean_object* v___x_717_; 
v___x_716_ = ((lean_object*)(l_Lean_Meta_throwFunctionExpected___redArg___closed__0));
v___x_717_ = l_Lean_stringToMessageData(v___x_716_);
return v___x_717_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___redArg(lean_object* v_f_718_, lean_object* v_a_719_, lean_object* v_a_720_, lean_object* v_a_721_, lean_object* v_a_722_){
_start:
{
lean_object* v___x_724_; lean_object* v___x_725_; lean_object* v___x_726_; lean_object* v___x_727_; 
v___x_724_ = lean_obj_once(&l_Lean_Meta_throwFunctionExpected___redArg___closed__1, &l_Lean_Meta_throwFunctionExpected___redArg___closed__1_once, _init_l_Lean_Meta_throwFunctionExpected___redArg___closed__1);
v___x_725_ = l_Lean_indentExpr(v_f_718_);
v___x_726_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_726_, 0, v___x_724_);
lean_ctor_set(v___x_726_, 1, v___x_725_);
v___x_727_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_726_, v_a_719_, v_a_720_, v_a_721_, v_a_722_);
return v___x_727_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___redArg___boxed(lean_object* v_f_728_, lean_object* v_a_729_, lean_object* v_a_730_, lean_object* v_a_731_, lean_object* v_a_732_, lean_object* v_a_733_){
_start:
{
lean_object* v_res_734_; 
v_res_734_ = l_Lean_Meta_throwFunctionExpected___redArg(v_f_728_, v_a_729_, v_a_730_, v_a_731_, v_a_732_);
lean_dec(v_a_732_);
lean_dec_ref(v_a_731_);
lean_dec(v_a_730_);
lean_dec_ref(v_a_729_);
return v_res_734_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected(lean_object* v_00_u03b1_735_, lean_object* v_f_736_, lean_object* v_a_737_, lean_object* v_a_738_, lean_object* v_a_739_, lean_object* v_a_740_){
_start:
{
lean_object* v___x_742_; 
v___x_742_ = l_Lean_Meta_throwFunctionExpected___redArg(v_f_736_, v_a_737_, v_a_738_, v_a_739_, v_a_740_);
return v___x_742_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwFunctionExpected___boxed(lean_object* v_00_u03b1_743_, lean_object* v_f_744_, lean_object* v_a_745_, lean_object* v_a_746_, lean_object* v_a_747_, lean_object* v_a_748_, lean_object* v_a_749_){
_start:
{
lean_object* v_res_750_; 
v_res_750_ = l_Lean_Meta_throwFunctionExpected(v_00_u03b1_743_, v_f_744_, v_a_745_, v_a_746_, v_a_747_, v_a_748_);
lean_dec(v_a_748_);
lean_dec_ref(v_a_747_);
lean_dec(v_a_746_);
lean_dec_ref(v_a_745_);
return v_res_750_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0(lean_object* v_00_u03b1_751_, lean_object* v_msg_752_, lean_object* v___y_753_, lean_object* v___y_754_, lean_object* v___y_755_, lean_object* v___y_756_){
_start:
{
lean_object* v___x_758_; 
v___x_758_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v_msg_752_, v___y_753_, v___y_754_, v___y_755_, v___y_756_);
return v___x_758_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___boxed(lean_object* v_00_u03b1_759_, lean_object* v_msg_760_, lean_object* v___y_761_, lean_object* v___y_762_, lean_object* v___y_763_, lean_object* v___y_764_, lean_object* v___y_765_){
_start:
{
lean_object* v_res_766_; 
v_res_766_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0(v_00_u03b1_759_, v_msg_760_, v___y_761_, v___y_762_, v___y_763_, v___y_764_);
lean_dec(v___y_764_);
lean_dec_ref(v___y_763_);
lean_dec(v___y_762_);
lean_dec_ref(v___y_761_);
return v_res_766_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg(lean_object* v_upperBound_767_, lean_object* v_args_768_, lean_object* v_f_769_, lean_object* v_a_770_, lean_object* v_b_771_, lean_object* v___y_772_, lean_object* v___y_773_, lean_object* v___y_774_, lean_object* v___y_775_){
_start:
{
lean_object* v_a_778_; uint8_t v___x_782_; 
v___x_782_ = lean_nat_dec_lt(v_a_770_, v_upperBound_767_);
if (v___x_782_ == 0)
{
lean_object* v___x_783_; 
lean_dec(v_a_770_);
lean_dec_ref(v_f_769_);
v___x_783_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_783_, 0, v_b_771_);
return v___x_783_;
}
else
{
lean_object* v_fst_784_; 
v_fst_784_ = lean_ctor_get(v_b_771_, 0);
lean_inc(v_fst_784_);
if (lean_obj_tag(v_fst_784_) == 7)
{
lean_object* v_snd_785_; lean_object* v___x_787_; uint8_t v_isShared_788_; uint8_t v_isSharedCheck_793_; 
v_snd_785_ = lean_ctor_get(v_b_771_, 1);
v_isSharedCheck_793_ = !lean_is_exclusive(v_b_771_);
if (v_isSharedCheck_793_ == 0)
{
lean_object* v_unused_794_; 
v_unused_794_ = lean_ctor_get(v_b_771_, 0);
lean_dec(v_unused_794_);
v___x_787_ = v_b_771_;
v_isShared_788_ = v_isSharedCheck_793_;
goto v_resetjp_786_;
}
else
{
lean_inc(v_snd_785_);
lean_dec(v_b_771_);
v___x_787_ = lean_box(0);
v_isShared_788_ = v_isSharedCheck_793_;
goto v_resetjp_786_;
}
v_resetjp_786_:
{
lean_object* v_body_789_; lean_object* v___x_791_; 
v_body_789_ = lean_ctor_get(v_fst_784_, 2);
lean_inc_ref(v_body_789_);
lean_dec_ref_known(v_fst_784_, 3);
if (v_isShared_788_ == 0)
{
lean_ctor_set(v___x_787_, 0, v_body_789_);
v___x_791_ = v___x_787_;
goto v_reusejp_790_;
}
else
{
lean_object* v_reuseFailAlloc_792_; 
v_reuseFailAlloc_792_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_792_, 0, v_body_789_);
lean_ctor_set(v_reuseFailAlloc_792_, 1, v_snd_785_);
v___x_791_ = v_reuseFailAlloc_792_;
goto v_reusejp_790_;
}
v_reusejp_790_:
{
v_a_778_ = v___x_791_;
goto v___jp_777_;
}
}
}
else
{
lean_object* v_snd_795_; lean_object* v___x_797_; uint8_t v_isShared_798_; uint8_t v_isSharedCheck_830_; 
v_snd_795_ = lean_ctor_get(v_b_771_, 1);
v_isSharedCheck_830_ = !lean_is_exclusive(v_b_771_);
if (v_isSharedCheck_830_ == 0)
{
lean_object* v_unused_831_; 
v_unused_831_ = lean_ctor_get(v_b_771_, 0);
lean_dec(v_unused_831_);
v___x_797_ = v_b_771_;
v_isShared_798_ = v_isSharedCheck_830_;
goto v_resetjp_796_;
}
else
{
lean_inc(v_snd_795_);
lean_dec(v_b_771_);
v___x_797_ = lean_box(0);
v_isShared_798_ = v_isSharedCheck_830_;
goto v_resetjp_796_;
}
v_resetjp_796_:
{
lean_object* v___x_799_; lean_object* v___x_800_; lean_object* v___x_801_; 
v___x_799_ = lean_unsigned_to_nat(0u);
lean_inc(v_fst_784_);
v___x_800_ = l_Lean_Expr_instantiateBetaRevRange(v_fst_784_, v_snd_795_, v_a_770_, v_args_768_);
lean_inc(v___y_775_);
lean_inc_ref(v___y_774_);
lean_inc(v___y_773_);
lean_inc_ref(v___y_772_);
v___x_801_ = lean_whnf(v___x_800_, v___y_772_, v___y_773_, v___y_774_, v___y_775_);
if (lean_obj_tag(v___x_801_) == 0)
{
lean_object* v_a_802_; 
v_a_802_ = lean_ctor_get(v___x_801_, 0);
lean_inc(v_a_802_);
lean_dec_ref_known(v___x_801_, 1);
if (lean_obj_tag(v_a_802_) == 7)
{
lean_object* v_body_803_; lean_object* v___x_805_; 
lean_dec(v_snd_795_);
lean_dec(v_fst_784_);
v_body_803_ = lean_ctor_get(v_a_802_, 2);
lean_inc_ref(v_body_803_);
lean_dec_ref_known(v_a_802_, 3);
lean_inc(v_a_770_);
if (v_isShared_798_ == 0)
{
lean_ctor_set(v___x_797_, 1, v_a_770_);
lean_ctor_set(v___x_797_, 0, v_body_803_);
v___x_805_ = v___x_797_;
goto v_reusejp_804_;
}
else
{
lean_object* v_reuseFailAlloc_806_; 
v_reuseFailAlloc_806_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_806_, 0, v_body_803_);
lean_ctor_set(v_reuseFailAlloc_806_, 1, v_a_770_);
v___x_805_ = v_reuseFailAlloc_806_;
goto v_reusejp_804_;
}
v_reusejp_804_:
{
v_a_778_ = v___x_805_;
goto v___jp_777_;
}
}
else
{
lean_object* v___x_807_; lean_object* v___x_808_; lean_object* v___x_809_; lean_object* v___x_810_; 
lean_dec(v_a_802_);
v___x_807_ = lean_unsigned_to_nat(1u);
v___x_808_ = lean_nat_add(v_a_770_, v___x_807_);
lean_inc_ref(v_f_769_);
v___x_809_ = l_Lean_mkAppRange(v_f_769_, v___x_799_, v___x_808_, v_args_768_);
lean_dec(v___x_808_);
v___x_810_ = l_Lean_Meta_throwFunctionExpected___redArg(v___x_809_, v___y_772_, v___y_773_, v___y_774_, v___y_775_);
if (lean_obj_tag(v___x_810_) == 0)
{
lean_object* v___x_812_; 
lean_dec_ref_known(v___x_810_, 1);
if (v_isShared_798_ == 0)
{
v___x_812_ = v___x_797_;
goto v_reusejp_811_;
}
else
{
lean_object* v_reuseFailAlloc_813_; 
v_reuseFailAlloc_813_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_813_, 0, v_fst_784_);
lean_ctor_set(v_reuseFailAlloc_813_, 1, v_snd_795_);
v___x_812_ = v_reuseFailAlloc_813_;
goto v_reusejp_811_;
}
v_reusejp_811_:
{
v_a_778_ = v___x_812_;
goto v___jp_777_;
}
}
else
{
lean_object* v_a_814_; lean_object* v___x_816_; uint8_t v_isShared_817_; uint8_t v_isSharedCheck_821_; 
lean_del_object(v___x_797_);
lean_dec(v_snd_795_);
lean_dec(v_fst_784_);
lean_dec(v_a_770_);
lean_dec_ref(v_f_769_);
v_a_814_ = lean_ctor_get(v___x_810_, 0);
v_isSharedCheck_821_ = !lean_is_exclusive(v___x_810_);
if (v_isSharedCheck_821_ == 0)
{
v___x_816_ = v___x_810_;
v_isShared_817_ = v_isSharedCheck_821_;
goto v_resetjp_815_;
}
else
{
lean_inc(v_a_814_);
lean_dec(v___x_810_);
v___x_816_ = lean_box(0);
v_isShared_817_ = v_isSharedCheck_821_;
goto v_resetjp_815_;
}
v_resetjp_815_:
{
lean_object* v___x_819_; 
if (v_isShared_817_ == 0)
{
v___x_819_ = v___x_816_;
goto v_reusejp_818_;
}
else
{
lean_object* v_reuseFailAlloc_820_; 
v_reuseFailAlloc_820_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_820_, 0, v_a_814_);
v___x_819_ = v_reuseFailAlloc_820_;
goto v_reusejp_818_;
}
v_reusejp_818_:
{
return v___x_819_;
}
}
}
}
}
else
{
lean_object* v_a_822_; lean_object* v___x_824_; uint8_t v_isShared_825_; uint8_t v_isSharedCheck_829_; 
lean_del_object(v___x_797_);
lean_dec(v_snd_795_);
lean_dec(v_fst_784_);
lean_dec(v_a_770_);
lean_dec_ref(v_f_769_);
v_a_822_ = lean_ctor_get(v___x_801_, 0);
v_isSharedCheck_829_ = !lean_is_exclusive(v___x_801_);
if (v_isSharedCheck_829_ == 0)
{
v___x_824_ = v___x_801_;
v_isShared_825_ = v_isSharedCheck_829_;
goto v_resetjp_823_;
}
else
{
lean_inc(v_a_822_);
lean_dec(v___x_801_);
v___x_824_ = lean_box(0);
v_isShared_825_ = v_isSharedCheck_829_;
goto v_resetjp_823_;
}
v_resetjp_823_:
{
lean_object* v___x_827_; 
if (v_isShared_825_ == 0)
{
v___x_827_ = v___x_824_;
goto v_reusejp_826_;
}
else
{
lean_object* v_reuseFailAlloc_828_; 
v_reuseFailAlloc_828_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_828_, 0, v_a_822_);
v___x_827_ = v_reuseFailAlloc_828_;
goto v_reusejp_826_;
}
v_reusejp_826_:
{
return v___x_827_;
}
}
}
}
}
}
v___jp_777_:
{
lean_object* v___x_779_; lean_object* v___x_780_; 
v___x_779_ = lean_unsigned_to_nat(1u);
v___x_780_ = lean_nat_add(v_a_770_, v___x_779_);
lean_dec(v_a_770_);
v_a_770_ = v___x_780_;
v_b_771_ = v_a_778_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg___boxed(lean_object* v_upperBound_832_, lean_object* v_args_833_, lean_object* v_f_834_, lean_object* v_a_835_, lean_object* v_b_836_, lean_object* v___y_837_, lean_object* v___y_838_, lean_object* v___y_839_, lean_object* v___y_840_, lean_object* v___y_841_){
_start:
{
lean_object* v_res_842_; 
v_res_842_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg(v_upperBound_832_, v_args_833_, v_f_834_, v_a_835_, v_b_836_, v___y_837_, v___y_838_, v___y_839_, v___y_840_);
lean_dec(v___y_840_);
lean_dec_ref(v___y_839_);
lean_dec(v___y_838_);
lean_dec_ref(v___y_837_);
lean_dec_ref(v_args_833_);
lean_dec(v_upperBound_832_);
return v_res_842_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferAppType(lean_object* v_f_843_, lean_object* v_args_844_, lean_object* v_a_845_, lean_object* v_a_846_, lean_object* v_a_847_, lean_object* v_a_848_){
_start:
{
lean_object* v___x_850_; 
lean_inc(v_a_848_);
lean_inc_ref(v_a_847_);
lean_inc(v_a_846_);
lean_inc_ref(v_a_845_);
lean_inc_ref(v_f_843_);
v___x_850_ = lean_infer_type(v_f_843_, v_a_845_, v_a_846_, v_a_847_, v_a_848_);
if (lean_obj_tag(v___x_850_) == 0)
{
lean_object* v_a_851_; lean_object* v___x_852_; lean_object* v___x_853_; lean_object* v___x_854_; lean_object* v___x_855_; 
v_a_851_ = lean_ctor_get(v___x_850_, 0);
lean_inc(v_a_851_);
lean_dec_ref_known(v___x_850_, 1);
v___x_852_ = lean_array_get_size(v_args_844_);
v___x_853_ = lean_unsigned_to_nat(0u);
v___x_854_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_854_, 0, v_a_851_);
lean_ctor_set(v___x_854_, 1, v___x_853_);
lean_inc_ref(v_f_843_);
v___x_855_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg(v___x_852_, v_args_844_, v_f_843_, v___x_853_, v___x_854_, v_a_845_, v_a_846_, v_a_847_, v_a_848_);
if (lean_obj_tag(v___x_855_) == 0)
{
lean_object* v_a_856_; lean_object* v___x_858_; uint8_t v_isShared_859_; uint8_t v_isSharedCheck_873_; 
v_a_856_ = lean_ctor_get(v___x_855_, 0);
v_isSharedCheck_873_ = !lean_is_exclusive(v___x_855_);
if (v_isSharedCheck_873_ == 0)
{
v___x_858_ = v___x_855_;
v_isShared_859_ = v_isSharedCheck_873_;
goto v_resetjp_857_;
}
else
{
lean_inc(v_a_856_);
lean_dec(v___x_855_);
v___x_858_ = lean_box(0);
v_isShared_859_ = v_isSharedCheck_873_;
goto v_resetjp_857_;
}
v_resetjp_857_:
{
lean_object* v_fst_860_; lean_object* v_snd_861_; lean_object* v_fType_863_; uint8_t v___x_868_; 
v_fst_860_ = lean_ctor_get(v_a_856_, 0);
lean_inc(v_fst_860_);
v_snd_861_ = lean_ctor_get(v_a_856_, 1);
lean_inc(v_snd_861_);
lean_dec(v_a_856_);
v___x_868_ = l_Lean_Expr_isMData(v_fst_860_);
if (v___x_868_ == 0)
{
uint8_t v___x_869_; 
v___x_869_ = l_Lean_Expr_isForall(v_fst_860_);
if (v___x_869_ == 0)
{
lean_dec_ref(v_f_843_);
v_fType_863_ = v_fst_860_;
goto v___jp_862_;
}
else
{
uint8_t v___x_870_; 
v___x_870_ = l_Lean_Expr_isConst(v_f_843_);
lean_dec_ref(v_f_843_);
if (v___x_870_ == 0)
{
v_fType_863_ = v_fst_860_;
goto v___jp_862_;
}
else
{
lean_object* v___x_871_; 
v___x_871_ = l_Lean_Expr_eraseUniqueMarks(v_fst_860_);
lean_dec(v_fst_860_);
v_fType_863_ = v___x_871_;
goto v___jp_862_;
}
}
}
else
{
lean_object* v___x_872_; 
lean_dec_ref(v_f_843_);
v___x_872_ = l_Lean_Expr_dropInferredUniqueMarks(v_fst_860_);
lean_dec(v_fst_860_);
v_fType_863_ = v___x_872_;
goto v___jp_862_;
}
v___jp_862_:
{
lean_object* v___x_864_; lean_object* v___x_866_; 
v___x_864_ = l_Lean_Expr_instantiateBetaRevRange(v_fType_863_, v_snd_861_, v___x_852_, v_args_844_);
lean_dec(v_snd_861_);
if (v_isShared_859_ == 0)
{
lean_ctor_set(v___x_858_, 0, v___x_864_);
v___x_866_ = v___x_858_;
goto v_reusejp_865_;
}
else
{
lean_object* v_reuseFailAlloc_867_; 
v_reuseFailAlloc_867_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_867_, 0, v___x_864_);
v___x_866_ = v_reuseFailAlloc_867_;
goto v_reusejp_865_;
}
v_reusejp_865_:
{
return v___x_866_;
}
}
}
}
else
{
lean_object* v_a_874_; lean_object* v___x_876_; uint8_t v_isShared_877_; uint8_t v_isSharedCheck_881_; 
lean_dec_ref(v_f_843_);
v_a_874_ = lean_ctor_get(v___x_855_, 0);
v_isSharedCheck_881_ = !lean_is_exclusive(v___x_855_);
if (v_isSharedCheck_881_ == 0)
{
v___x_876_ = v___x_855_;
v_isShared_877_ = v_isSharedCheck_881_;
goto v_resetjp_875_;
}
else
{
lean_inc(v_a_874_);
lean_dec(v___x_855_);
v___x_876_ = lean_box(0);
v_isShared_877_ = v_isSharedCheck_881_;
goto v_resetjp_875_;
}
v_resetjp_875_:
{
lean_object* v___x_879_; 
if (v_isShared_877_ == 0)
{
v___x_879_ = v___x_876_;
goto v_reusejp_878_;
}
else
{
lean_object* v_reuseFailAlloc_880_; 
v_reuseFailAlloc_880_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_880_, 0, v_a_874_);
v___x_879_ = v_reuseFailAlloc_880_;
goto v_reusejp_878_;
}
v_reusejp_878_:
{
return v___x_879_;
}
}
}
}
else
{
lean_dec_ref(v_f_843_);
return v___x_850_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferAppType___boxed(lean_object* v_f_882_, lean_object* v_args_883_, lean_object* v_a_884_, lean_object* v_a_885_, lean_object* v_a_886_, lean_object* v_a_887_, lean_object* v_a_888_){
_start:
{
lean_object* v_res_889_; 
v_res_889_ = l_Lean_Meta_inferAppType(v_f_882_, v_args_883_, v_a_884_, v_a_885_, v_a_886_, v_a_887_);
lean_dec(v_a_887_);
lean_dec_ref(v_a_886_);
lean_dec(v_a_885_);
lean_dec_ref(v_a_884_);
lean_dec_ref(v_args_883_);
return v_res_889_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0(lean_object* v_upperBound_890_, lean_object* v_args_891_, lean_object* v_f_892_, lean_object* v_inst_893_, lean_object* v_R_894_, lean_object* v_a_895_, lean_object* v_b_896_, lean_object* v_c_897_, lean_object* v___y_898_, lean_object* v___y_899_, lean_object* v___y_900_, lean_object* v___y_901_){
_start:
{
lean_object* v___x_903_; 
v___x_903_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___redArg(v_upperBound_890_, v_args_891_, v_f_892_, v_a_895_, v_b_896_, v___y_898_, v___y_899_, v___y_900_, v___y_901_);
return v___x_903_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0___boxed(lean_object* v_upperBound_904_, lean_object* v_args_905_, lean_object* v_f_906_, lean_object* v_inst_907_, lean_object* v_R_908_, lean_object* v_a_909_, lean_object* v_b_910_, lean_object* v_c_911_, lean_object* v___y_912_, lean_object* v___y_913_, lean_object* v___y_914_, lean_object* v___y_915_, lean_object* v___y_916_){
_start:
{
lean_object* v_res_917_; 
v_res_917_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferAppType_spec__0(v_upperBound_904_, v_args_905_, v_f_906_, v_inst_907_, v_R_908_, v_a_909_, v_b_910_, v_c_911_, v___y_912_, v___y_913_, v___y_914_, v___y_915_);
lean_dec(v___y_915_);
lean_dec_ref(v___y_914_);
lean_dec(v___y_913_);
lean_dec_ref(v___y_912_);
lean_dec_ref(v_args_905_);
lean_dec(v_upperBound_904_);
return v_res_917_;
}
}
static lean_object* _init_l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1(void){
_start:
{
lean_object* v___x_919_; lean_object* v___x_920_; 
v___x_919_ = ((lean_object*)(l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__0));
v___x_920_ = l_Lean_stringToMessageData(v___x_919_);
return v___x_920_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(lean_object* v_constName_921_, lean_object* v_us_922_, lean_object* v_a_923_, lean_object* v_a_924_, lean_object* v_a_925_, lean_object* v_a_926_){
_start:
{
lean_object* v___x_928_; lean_object* v___x_929_; lean_object* v___x_930_; lean_object* v___x_931_; lean_object* v___x_932_; 
v___x_928_ = lean_obj_once(&l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1, &l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1_once, _init_l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___closed__1);
v___x_929_ = l_Lean_mkConst(v_constName_921_, v_us_922_);
v___x_930_ = l_Lean_MessageData_ofExpr(v___x_929_);
v___x_931_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_931_, 0, v___x_928_);
lean_ctor_set(v___x_931_, 1, v___x_930_);
v___x_932_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_931_, v_a_923_, v_a_924_, v_a_925_, v_a_926_);
return v___x_932_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___redArg___boxed(lean_object* v_constName_933_, lean_object* v_us_934_, lean_object* v_a_935_, lean_object* v_a_936_, lean_object* v_a_937_, lean_object* v_a_938_, lean_object* v_a_939_){
_start:
{
lean_object* v_res_940_; 
v_res_940_ = l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(v_constName_933_, v_us_934_, v_a_935_, v_a_936_, v_a_937_, v_a_938_);
lean_dec(v_a_938_);
lean_dec_ref(v_a_937_);
lean_dec(v_a_936_);
lean_dec_ref(v_a_935_);
return v_res_940_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels(lean_object* v_00_u03b1_941_, lean_object* v_constName_942_, lean_object* v_us_943_, lean_object* v_a_944_, lean_object* v_a_945_, lean_object* v_a_946_, lean_object* v_a_947_){
_start:
{
lean_object* v___x_949_; 
v___x_949_ = l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(v_constName_942_, v_us_943_, v_a_944_, v_a_945_, v_a_946_, v_a_947_);
return v___x_949_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwIncorrectNumberOfLevels___boxed(lean_object* v_00_u03b1_950_, lean_object* v_constName_951_, lean_object* v_us_952_, lean_object* v_a_953_, lean_object* v_a_954_, lean_object* v_a_955_, lean_object* v_a_956_, lean_object* v_a_957_){
_start:
{
lean_object* v_res_958_; 
v_res_958_ = l_Lean_Meta_throwIncorrectNumberOfLevels(v_00_u03b1_950_, v_constName_951_, v_us_952_, v_a_953_, v_a_954_, v_a_955_, v_a_956_);
lean_dec(v_a_956_);
lean_dec_ref(v_a_955_);
lean_dec(v_a_954_);
lean_dec_ref(v_a_953_);
return v_res_958_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg(lean_object* v_ref_959_, lean_object* v_msg_960_, lean_object* v___y_961_, lean_object* v___y_962_, lean_object* v___y_963_, lean_object* v___y_964_){
_start:
{
lean_object* v_toCold_966_; lean_object* v_currRecDepth_967_; lean_object* v_ref_968_; uint16_t v_optionFlags_969_; uint8_t v_suppressElabErrors_970_; uint8_t v_checkDeprecated_971_; uint8_t v_isRecordingDeps_972_; lean_object* v_ref_973_; lean_object* v___x_974_; lean_object* v___x_975_; 
v_toCold_966_ = lean_ctor_get(v___y_963_, 0);
v_currRecDepth_967_ = lean_ctor_get(v___y_963_, 1);
v_ref_968_ = lean_ctor_get(v___y_963_, 2);
v_optionFlags_969_ = lean_ctor_get_uint16(v___y_963_, sizeof(void*)*3);
v_suppressElabErrors_970_ = lean_ctor_get_uint8(v___y_963_, sizeof(void*)*3 + 2);
v_checkDeprecated_971_ = lean_ctor_get_uint8(v___y_963_, sizeof(void*)*3 + 3);
v_isRecordingDeps_972_ = lean_ctor_get_uint8(v___y_963_, sizeof(void*)*3 + 4);
v_ref_973_ = l_Lean_replaceRef(v_ref_959_, v_ref_968_);
lean_inc(v_currRecDepth_967_);
lean_inc_ref(v_toCold_966_);
v___x_974_ = lean_alloc_ctor(0, 3, 5);
lean_ctor_set(v___x_974_, 0, v_toCold_966_);
lean_ctor_set(v___x_974_, 1, v_currRecDepth_967_);
lean_ctor_set(v___x_974_, 2, v_ref_973_);
lean_ctor_set_uint16(v___x_974_, sizeof(void*)*3, v_optionFlags_969_);
lean_ctor_set_uint8(v___x_974_, sizeof(void*)*3 + 2, v_suppressElabErrors_970_);
lean_ctor_set_uint8(v___x_974_, sizeof(void*)*3 + 3, v_checkDeprecated_971_);
lean_ctor_set_uint8(v___x_974_, sizeof(void*)*3 + 4, v_isRecordingDeps_972_);
v___x_975_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v_msg_960_, v___y_961_, v___y_962_, v___x_974_, v___y_964_);
lean_dec_ref_known(v___x_974_, 3);
return v___x_975_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg___boxed(lean_object* v_ref_976_, lean_object* v_msg_977_, lean_object* v___y_978_, lean_object* v___y_979_, lean_object* v___y_980_, lean_object* v___y_981_, lean_object* v___y_982_){
_start:
{
lean_object* v_res_983_; 
v_res_983_ = l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg(v_ref_976_, v_msg_977_, v___y_978_, v___y_979_, v___y_980_, v___y_981_);
lean_dec(v___y_981_);
lean_dec_ref(v___y_980_);
lean_dec(v___y_979_);
lean_dec_ref(v___y_978_);
lean_dec(v_ref_976_);
return v_res_983_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0(void){
_start:
{
lean_object* v___x_984_; 
v___x_984_ = l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
return v___x_984_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1(void){
_start:
{
lean_object* v___x_985_; lean_object* v___x_986_; 
v___x_985_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__0);
v___x_986_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_986_, 0, v___x_985_);
return v___x_986_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2(void){
_start:
{
lean_object* v___x_987_; lean_object* v___x_988_; lean_object* v___x_989_; 
v___x_987_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1);
v___x_988_ = lean_unsigned_to_nat(0u);
v___x_989_ = lean_alloc_ctor(0, 11, 0);
lean_ctor_set(v___x_989_, 0, v___x_988_);
lean_ctor_set(v___x_989_, 1, v___x_988_);
lean_ctor_set(v___x_989_, 2, v___x_988_);
lean_ctor_set(v___x_989_, 3, v___x_988_);
lean_ctor_set(v___x_989_, 4, v___x_987_);
lean_ctor_set(v___x_989_, 5, v___x_987_);
lean_ctor_set(v___x_989_, 6, v___x_987_);
lean_ctor_set(v___x_989_, 7, v___x_987_);
lean_ctor_set(v___x_989_, 8, v___x_987_);
lean_ctor_set(v___x_989_, 9, v___x_987_);
lean_ctor_set(v___x_989_, 10, v___x_987_);
return v___x_989_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3(void){
_start:
{
lean_object* v___x_990_; lean_object* v___x_991_; lean_object* v___x_992_; 
v___x_990_ = lean_unsigned_to_nat(32u);
v___x_991_ = lean_mk_empty_array_with_capacity(v___x_990_);
v___x_992_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_992_, 0, v___x_991_);
return v___x_992_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4(void){
_start:
{
size_t v___x_993_; lean_object* v___x_994_; lean_object* v___x_995_; lean_object* v___x_996_; lean_object* v___x_997_; lean_object* v___x_998_; 
v___x_993_ = ((size_t)5ULL);
v___x_994_ = lean_unsigned_to_nat(0u);
v___x_995_ = lean_unsigned_to_nat(32u);
v___x_996_ = lean_mk_empty_array_with_capacity(v___x_995_);
v___x_997_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__3);
v___x_998_ = lean_alloc_ctor(0, 4, sizeof(size_t)*1);
lean_ctor_set(v___x_998_, 0, v___x_997_);
lean_ctor_set(v___x_998_, 1, v___x_996_);
lean_ctor_set(v___x_998_, 2, v___x_994_);
lean_ctor_set(v___x_998_, 3, v___x_994_);
lean_ctor_set_usize(v___x_998_, 4, v___x_993_);
return v___x_998_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5(void){
_start:
{
lean_object* v___x_999_; lean_object* v___x_1000_; lean_object* v___x_1001_; lean_object* v___x_1002_; 
v___x_999_ = lean_box(1);
v___x_1000_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__4);
v___x_1001_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__1);
v___x_1002_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_1002_, 0, v___x_1001_);
lean_ctor_set(v___x_1002_, 1, v___x_1000_);
lean_ctor_set(v___x_1002_, 2, v___x_999_);
return v___x_1002_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7(void){
_start:
{
lean_object* v___x_1004_; lean_object* v___x_1005_; 
v___x_1004_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__6));
v___x_1005_ = l_Lean_stringToMessageData(v___x_1004_);
return v___x_1005_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9(void){
_start:
{
lean_object* v___x_1007_; lean_object* v___x_1008_; 
v___x_1007_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__8));
v___x_1008_ = l_Lean_stringToMessageData(v___x_1007_);
return v___x_1008_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11(void){
_start:
{
lean_object* v___x_1010_; lean_object* v___x_1011_; 
v___x_1010_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__10));
v___x_1011_ = l_Lean_stringToMessageData(v___x_1010_);
return v___x_1011_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13(void){
_start:
{
lean_object* v___x_1013_; lean_object* v___x_1014_; 
v___x_1013_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__12));
v___x_1014_ = l_Lean_stringToMessageData(v___x_1013_);
return v___x_1014_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15(void){
_start:
{
lean_object* v___x_1016_; lean_object* v___x_1017_; 
v___x_1016_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__14));
v___x_1017_ = l_Lean_stringToMessageData(v___x_1016_);
return v___x_1017_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17(void){
_start:
{
lean_object* v___x_1019_; lean_object* v___x_1020_; 
v___x_1019_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__16));
v___x_1020_ = l_Lean_stringToMessageData(v___x_1019_);
return v___x_1020_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19(void){
_start:
{
lean_object* v___x_1022_; lean_object* v___x_1023_; 
v___x_1022_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__18));
v___x_1023_ = l_Lean_stringToMessageData(v___x_1022_);
return v___x_1023_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21(void){
_start:
{
lean_object* v___x_1025_; lean_object* v___x_1026_; 
v___x_1025_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__20));
v___x_1026_ = l_Lean_stringToMessageData(v___x_1025_);
return v___x_1026_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23(void){
_start:
{
lean_object* v___x_1028_; lean_object* v___x_1029_; 
v___x_1028_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__22));
v___x_1029_ = l_Lean_stringToMessageData(v___x_1028_);
return v___x_1029_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25(void){
_start:
{
lean_object* v___x_1031_; lean_object* v___x_1032_; 
v___x_1031_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__24));
v___x_1032_ = l_Lean_stringToMessageData(v___x_1031_);
return v___x_1032_;
}
}
static lean_object* _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27(void){
_start:
{
lean_object* v___x_1034_; lean_object* v___x_1035_; 
v___x_1034_ = ((lean_object*)(l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__26));
v___x_1035_ = l_Lean_stringToMessageData(v___x_1034_);
return v___x_1035_;
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg(lean_object* v_msg_1036_, lean_object* v_declHint_1037_, lean_object* v___y_1038_){
_start:
{
lean_object* v___x_1040_; lean_object* v___x_1041_; lean_object* v_env_1042_; uint8_t v___x_1043_; 
v___x_1040_ = lean_box(0);
v___x_1041_ = lean_st_ref_get(v___y_1038_);
v_env_1042_ = lean_ctor_get(v___x_1041_, 0);
lean_inc_ref(v_env_1042_);
lean_dec(v___x_1041_);
v___x_1043_ = l_Lean_Name_isAnonymous(v_declHint_1037_);
if (v___x_1043_ == 0)
{
uint8_t v_isExporting_1044_; 
v_isExporting_1044_ = lean_ctor_get_uint8(v_env_1042_, sizeof(void*)*13);
if (v_isExporting_1044_ == 0)
{
lean_object* v___x_1045_; 
lean_dec_ref(v_env_1042_);
lean_dec(v_declHint_1037_);
v___x_1045_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1045_, 0, v_msg_1036_);
return v___x_1045_;
}
else
{
lean_object* v___x_1046_; uint8_t v___x_1047_; 
lean_inc_ref(v_env_1042_);
v___x_1046_ = l_Lean_Environment_setExporting(v_env_1042_, v___x_1043_);
lean_inc(v_declHint_1037_);
lean_inc_ref(v___x_1046_);
v___x_1047_ = l_Lean_Environment_contains(v___x_1046_, v_declHint_1037_, v_isExporting_1044_);
if (v___x_1047_ == 0)
{
lean_object* v___x_1048_; 
lean_dec_ref(v___x_1046_);
lean_dec_ref(v_env_1042_);
lean_dec(v_declHint_1037_);
v___x_1048_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1048_, 0, v_msg_1036_);
return v___x_1048_;
}
else
{
lean_object* v___x_1049_; lean_object* v___x_1050_; lean_object* v___x_1051_; lean_object* v___x_1052_; lean_object* v___x_1053_; lean_object* v_c_1054_; lean_object* v___x_1055_; 
v___x_1049_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__2);
v___x_1050_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__5);
v___x_1051_ = l_Lean_Options_empty;
lean_inc_ref(v___x_1046_);
v___x_1052_ = lean_alloc_ctor(0, 4, 0);
lean_ctor_set(v___x_1052_, 0, v___x_1046_);
lean_ctor_set(v___x_1052_, 1, v___x_1049_);
lean_ctor_set(v___x_1052_, 2, v___x_1050_);
lean_ctor_set(v___x_1052_, 3, v___x_1051_);
lean_inc(v_declHint_1037_);
v___x_1053_ = l_Lean_MessageData_ofConstName(v_declHint_1037_, v___x_1043_);
v_c_1054_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v_c_1054_, 0, v___x_1052_);
lean_ctor_set(v_c_1054_, 1, v___x_1053_);
v___x_1055_ = l_Lean_Environment_getModuleIdxFor_x3f(v___x_1046_, v_declHint_1037_);
lean_dec_ref(v___x_1046_);
if (lean_obj_tag(v___x_1055_) == 0)
{
lean_object* v___x_1056_; lean_object* v___x_1057_; lean_object* v___x_1058_; lean_object* v___x_1059_; lean_object* v___x_1060_; lean_object* v___x_1061_; lean_object* v___x_1062_; 
lean_dec_ref(v_env_1042_);
lean_dec(v_declHint_1037_);
v___x_1056_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7);
v___x_1057_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1057_, 0, v___x_1056_);
lean_ctor_set(v___x_1057_, 1, v_c_1054_);
v___x_1058_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__9);
v___x_1059_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1059_, 0, v___x_1057_);
lean_ctor_set(v___x_1059_, 1, v___x_1058_);
v___x_1060_ = l_Lean_MessageData_note(v___x_1059_);
v___x_1061_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1061_, 0, v_msg_1036_);
lean_ctor_set(v___x_1061_, 1, v___x_1060_);
v___x_1062_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1062_, 0, v___x_1061_);
return v___x_1062_;
}
else
{
lean_object* v_val_1063_; lean_object* v___x_1065_; uint8_t v_isShared_1066_; uint8_t v_isSharedCheck_1116_; 
v_val_1063_ = lean_ctor_get(v___x_1055_, 0);
v_isSharedCheck_1116_ = !lean_is_exclusive(v___x_1055_);
if (v_isSharedCheck_1116_ == 0)
{
v___x_1065_ = v___x_1055_;
v_isShared_1066_ = v_isSharedCheck_1116_;
goto v_resetjp_1064_;
}
else
{
lean_inc(v_val_1063_);
lean_dec(v___x_1055_);
v___x_1065_ = lean_box(0);
v_isShared_1066_ = v_isSharedCheck_1116_;
goto v_resetjp_1064_;
}
v_resetjp_1064_:
{
lean_object* v___x_1067_; lean_object* v_modules_1068_; lean_object* v_moduleNames_1069_; lean_object* v_mod_1070_; uint8_t v___x_1085_; 
v___x_1067_ = l_Lean_Environment_header(v_env_1042_);
lean_dec_ref(v_env_1042_);
v_modules_1068_ = lean_ctor_get(v___x_1067_, 3);
lean_inc_ref(v_modules_1068_);
v_moduleNames_1069_ = lean_ctor_get(v___x_1067_, 4);
lean_inc_ref(v_moduleNames_1069_);
lean_dec_ref(v___x_1067_);
v_mod_1070_ = lean_array_get(v___x_1040_, v_moduleNames_1069_, v_val_1063_);
lean_dec_ref(v_moduleNames_1069_);
v___x_1085_ = l_Lean_isPrivateName(v_declHint_1037_);
lean_dec(v_declHint_1037_);
if (v___x_1085_ == 0)
{
lean_object* v___x_1086_; uint8_t v___x_1087_; 
v___x_1086_ = lean_array_get_size(v_modules_1068_);
v___x_1087_ = lean_nat_dec_lt(v_val_1063_, v___x_1086_);
if (v___x_1087_ == 0)
{
lean_dec_ref(v_modules_1068_);
lean_dec(v_val_1063_);
goto v___jp_1071_;
}
else
{
lean_object* v___x_1088_; lean_object* v_toImport_1089_; uint8_t v_isExported_1090_; 
v___x_1088_ = lean_array_fget(v_modules_1068_, v_val_1063_);
lean_dec(v_val_1063_);
lean_dec_ref(v_modules_1068_);
v_toImport_1089_ = lean_ctor_get(v___x_1088_, 0);
lean_inc_ref(v_toImport_1089_);
lean_dec(v___x_1088_);
v_isExported_1090_ = lean_ctor_get_uint8(v_toImport_1089_, sizeof(void*)*1 + 1);
lean_dec_ref(v_toImport_1089_);
if (v_isExported_1090_ == 0)
{
goto v___jp_1071_;
}
else
{
lean_object* v___x_1091_; lean_object* v___x_1092_; lean_object* v___x_1093_; lean_object* v___x_1094_; lean_object* v___x_1095_; lean_object* v___x_1096_; lean_object* v___x_1097_; lean_object* v___x_1098_; lean_object* v___x_1099_; lean_object* v___x_1100_; lean_object* v___x_1101_; lean_object* v___x_1102_; lean_object* v___x_1103_; lean_object* v___x_1104_; 
lean_del_object(v___x_1065_);
v___x_1091_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__17);
v___x_1092_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1092_, 0, v___x_1091_);
lean_ctor_set(v___x_1092_, 1, v_c_1054_);
v___x_1093_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__19);
v___x_1094_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1094_, 0, v___x_1092_);
lean_ctor_set(v___x_1094_, 1, v___x_1093_);
v___x_1095_ = l_Lean_MessageData_ofName(v_mod_1070_);
lean_inc_ref(v___x_1095_);
v___x_1096_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1096_, 0, v___x_1094_);
lean_ctor_set(v___x_1096_, 1, v___x_1095_);
v___x_1097_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__21);
v___x_1098_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1098_, 0, v___x_1096_);
lean_ctor_set(v___x_1098_, 1, v___x_1097_);
v___x_1099_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1099_, 0, v___x_1098_);
lean_ctor_set(v___x_1099_, 1, v___x_1095_);
v___x_1100_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__23);
v___x_1101_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1101_, 0, v___x_1099_);
lean_ctor_set(v___x_1101_, 1, v___x_1100_);
v___x_1102_ = l_Lean_MessageData_note(v___x_1101_);
v___x_1103_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1103_, 0, v_msg_1036_);
lean_ctor_set(v___x_1103_, 1, v___x_1102_);
v___x_1104_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1104_, 0, v___x_1103_);
return v___x_1104_;
}
}
}
else
{
lean_object* v___x_1105_; lean_object* v___x_1106_; lean_object* v___x_1107_; lean_object* v___x_1108_; lean_object* v___x_1109_; lean_object* v___x_1110_; lean_object* v___x_1111_; lean_object* v___x_1112_; lean_object* v___x_1113_; lean_object* v___x_1114_; lean_object* v___x_1115_; 
lean_dec_ref(v_modules_1068_);
lean_del_object(v___x_1065_);
lean_dec(v_val_1063_);
v___x_1105_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__7);
v___x_1106_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1106_, 0, v___x_1105_);
lean_ctor_set(v___x_1106_, 1, v_c_1054_);
v___x_1107_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__25);
v___x_1108_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1108_, 0, v___x_1106_);
lean_ctor_set(v___x_1108_, 1, v___x_1107_);
v___x_1109_ = l_Lean_MessageData_ofName(v_mod_1070_);
v___x_1110_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1110_, 0, v___x_1108_);
lean_ctor_set(v___x_1110_, 1, v___x_1109_);
v___x_1111_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__27);
v___x_1112_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1112_, 0, v___x_1110_);
lean_ctor_set(v___x_1112_, 1, v___x_1111_);
v___x_1113_ = l_Lean_MessageData_note(v___x_1112_);
v___x_1114_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1114_, 0, v_msg_1036_);
lean_ctor_set(v___x_1114_, 1, v___x_1113_);
v___x_1115_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1115_, 0, v___x_1114_);
return v___x_1115_;
}
v___jp_1071_:
{
lean_object* v___x_1072_; lean_object* v___x_1073_; lean_object* v___x_1074_; lean_object* v___x_1075_; lean_object* v___x_1076_; lean_object* v___x_1077_; lean_object* v___x_1078_; lean_object* v___x_1079_; lean_object* v___x_1080_; lean_object* v___x_1081_; lean_object* v___x_1083_; 
v___x_1072_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__11);
v___x_1073_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1073_, 0, v___x_1072_);
lean_ctor_set(v___x_1073_, 1, v_c_1054_);
v___x_1074_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__13);
v___x_1075_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1075_, 0, v___x_1073_);
lean_ctor_set(v___x_1075_, 1, v___x_1074_);
v___x_1076_ = l_Lean_MessageData_ofName(v_mod_1070_);
v___x_1077_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1077_, 0, v___x_1075_);
lean_ctor_set(v___x_1077_, 1, v___x_1076_);
v___x_1078_ = lean_obj_once(&l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15, &l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15_once, _init_l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___closed__15);
v___x_1079_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1079_, 0, v___x_1077_);
lean_ctor_set(v___x_1079_, 1, v___x_1078_);
v___x_1080_ = l_Lean_MessageData_note(v___x_1079_);
v___x_1081_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1081_, 0, v_msg_1036_);
lean_ctor_set(v___x_1081_, 1, v___x_1080_);
if (v_isShared_1066_ == 0)
{
lean_ctor_set_tag(v___x_1065_, 0);
lean_ctor_set(v___x_1065_, 0, v___x_1081_);
v___x_1083_ = v___x_1065_;
goto v_reusejp_1082_;
}
else
{
lean_object* v_reuseFailAlloc_1084_; 
v_reuseFailAlloc_1084_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1084_, 0, v___x_1081_);
v___x_1083_ = v_reuseFailAlloc_1084_;
goto v_reusejp_1082_;
}
v_reusejp_1082_:
{
return v___x_1083_;
}
}
}
}
}
}
}
else
{
lean_object* v___x_1117_; 
lean_dec_ref(v_env_1042_);
lean_dec(v_declHint_1037_);
v___x_1117_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1117_, 0, v_msg_1036_);
return v___x_1117_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg___boxed(lean_object* v_msg_1118_, lean_object* v_declHint_1119_, lean_object* v___y_1120_, lean_object* v___y_1121_){
_start:
{
lean_object* v_res_1122_; 
v_res_1122_ = l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg(v_msg_1118_, v_declHint_1119_, v___y_1120_);
lean_dec(v___y_1120_);
return v_res_1122_;
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3(lean_object* v_msg_1123_, lean_object* v_declHint_1124_, lean_object* v___y_1125_, lean_object* v___y_1126_, lean_object* v___y_1127_, lean_object* v___y_1128_){
_start:
{
lean_object* v___x_1130_; lean_object* v_a_1131_; lean_object* v___x_1133_; uint8_t v_isShared_1134_; uint8_t v_isSharedCheck_1140_; 
v___x_1130_ = l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg(v_msg_1123_, v_declHint_1124_, v___y_1128_);
v_a_1131_ = lean_ctor_get(v___x_1130_, 0);
v_isSharedCheck_1140_ = !lean_is_exclusive(v___x_1130_);
if (v_isSharedCheck_1140_ == 0)
{
v___x_1133_ = v___x_1130_;
v_isShared_1134_ = v_isSharedCheck_1140_;
goto v_resetjp_1132_;
}
else
{
lean_inc(v_a_1131_);
lean_dec(v___x_1130_);
v___x_1133_ = lean_box(0);
v_isShared_1134_ = v_isSharedCheck_1140_;
goto v_resetjp_1132_;
}
v_resetjp_1132_:
{
lean_object* v___x_1135_; lean_object* v___x_1136_; lean_object* v___x_1138_; 
v___x_1135_ = l_Lean_unknownIdentifierMessageTag;
v___x_1136_ = lean_alloc_ctor(8, 2, 0);
lean_ctor_set(v___x_1136_, 0, v___x_1135_);
lean_ctor_set(v___x_1136_, 1, v_a_1131_);
if (v_isShared_1134_ == 0)
{
lean_ctor_set(v___x_1133_, 0, v___x_1136_);
v___x_1138_ = v___x_1133_;
goto v_reusejp_1137_;
}
else
{
lean_object* v_reuseFailAlloc_1139_; 
v_reuseFailAlloc_1139_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1139_, 0, v___x_1136_);
v___x_1138_ = v_reuseFailAlloc_1139_;
goto v_reusejp_1137_;
}
v_reusejp_1137_:
{
return v___x_1138_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3___boxed(lean_object* v_msg_1141_, lean_object* v_declHint_1142_, lean_object* v___y_1143_, lean_object* v___y_1144_, lean_object* v___y_1145_, lean_object* v___y_1146_, lean_object* v___y_1147_){
_start:
{
lean_object* v_res_1148_; 
v_res_1148_ = l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3(v_msg_1141_, v_declHint_1142_, v___y_1143_, v___y_1144_, v___y_1145_, v___y_1146_);
lean_dec(v___y_1146_);
lean_dec_ref(v___y_1145_);
lean_dec(v___y_1144_);
lean_dec_ref(v___y_1143_);
return v_res_1148_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg(lean_object* v_ref_1149_, lean_object* v_msg_1150_, lean_object* v_declHint_1151_, lean_object* v___y_1152_, lean_object* v___y_1153_, lean_object* v___y_1154_, lean_object* v___y_1155_){
_start:
{
lean_object* v___x_1157_; lean_object* v_a_1158_; lean_object* v___x_1159_; 
v___x_1157_ = l_Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3(v_msg_1150_, v_declHint_1151_, v___y_1152_, v___y_1153_, v___y_1154_, v___y_1155_);
v_a_1158_ = lean_ctor_get(v___x_1157_, 0);
lean_inc(v_a_1158_);
lean_dec_ref(v___x_1157_);
v___x_1159_ = l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg(v_ref_1149_, v_a_1158_, v___y_1152_, v___y_1153_, v___y_1154_, v___y_1155_);
return v___x_1159_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg___boxed(lean_object* v_ref_1160_, lean_object* v_msg_1161_, lean_object* v_declHint_1162_, lean_object* v___y_1163_, lean_object* v___y_1164_, lean_object* v___y_1165_, lean_object* v___y_1166_, lean_object* v___y_1167_){
_start:
{
lean_object* v_res_1168_; 
v_res_1168_ = l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg(v_ref_1160_, v_msg_1161_, v_declHint_1162_, v___y_1163_, v___y_1164_, v___y_1165_, v___y_1166_);
lean_dec(v___y_1166_);
lean_dec_ref(v___y_1165_);
lean_dec(v___y_1164_);
lean_dec_ref(v___y_1163_);
lean_dec(v_ref_1160_);
return v_res_1168_;
}
}
static lean_object* _init_l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1(void){
_start:
{
lean_object* v___x_1170_; lean_object* v___x_1171_; 
v___x_1170_ = ((lean_object*)(l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__0));
v___x_1171_ = l_Lean_stringToMessageData(v___x_1170_);
return v___x_1171_;
}
}
static lean_object* _init_l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3(void){
_start:
{
lean_object* v___x_1173_; lean_object* v___x_1174_; 
v___x_1173_ = ((lean_object*)(l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__2));
v___x_1174_ = l_Lean_stringToMessageData(v___x_1173_);
return v___x_1174_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg(lean_object* v_ref_1175_, lean_object* v_constName_1176_, lean_object* v___y_1177_, lean_object* v___y_1178_, lean_object* v___y_1179_, lean_object* v___y_1180_){
_start:
{
lean_object* v___x_1182_; uint8_t v___x_1183_; lean_object* v___x_1184_; lean_object* v___x_1185_; lean_object* v___x_1186_; lean_object* v___x_1187_; lean_object* v___x_1188_; 
v___x_1182_ = lean_obj_once(&l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1, &l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1_once, _init_l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__1);
v___x_1183_ = 0;
lean_inc(v_constName_1176_);
v___x_1184_ = l_Lean_MessageData_ofConstName(v_constName_1176_, v___x_1183_);
v___x_1185_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1185_, 0, v___x_1182_);
lean_ctor_set(v___x_1185_, 1, v___x_1184_);
v___x_1186_ = lean_obj_once(&l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3, &l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3_once, _init_l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___closed__3);
v___x_1187_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1187_, 0, v___x_1185_);
lean_ctor_set(v___x_1187_, 1, v___x_1186_);
v___x_1188_ = l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg(v_ref_1175_, v___x_1187_, v_constName_1176_, v___y_1177_, v___y_1178_, v___y_1179_, v___y_1180_);
return v___x_1188_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg___boxed(lean_object* v_ref_1189_, lean_object* v_constName_1190_, lean_object* v___y_1191_, lean_object* v___y_1192_, lean_object* v___y_1193_, lean_object* v___y_1194_, lean_object* v___y_1195_){
_start:
{
lean_object* v_res_1196_; 
v_res_1196_ = l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg(v_ref_1189_, v_constName_1190_, v___y_1191_, v___y_1192_, v___y_1193_, v___y_1194_);
lean_dec(v___y_1194_);
lean_dec_ref(v___y_1193_);
lean_dec(v___y_1192_);
lean_dec_ref(v___y_1191_);
lean_dec(v_ref_1189_);
return v_res_1196_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(lean_object* v_constName_1197_, lean_object* v___y_1198_, lean_object* v___y_1199_, lean_object* v___y_1200_, lean_object* v___y_1201_){
_start:
{
lean_object* v_ref_1203_; lean_object* v___x_1204_; 
v_ref_1203_ = lean_ctor_get(v___y_1200_, 2);
v___x_1204_ = l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg(v_ref_1203_, v_constName_1197_, v___y_1198_, v___y_1199_, v___y_1200_, v___y_1201_);
return v___x_1204_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg___boxed(lean_object* v_constName_1205_, lean_object* v___y_1206_, lean_object* v___y_1207_, lean_object* v___y_1208_, lean_object* v___y_1209_, lean_object* v___y_1210_){
_start:
{
lean_object* v_res_1211_; 
v_res_1211_ = l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(v_constName_1205_, v___y_1206_, v___y_1207_, v___y_1208_, v___y_1209_);
lean_dec(v___y_1209_);
lean_dec_ref(v___y_1208_);
lean_dec(v___y_1207_);
lean_dec_ref(v___y_1206_);
return v_res_1211_;
}
}
LEAN_EXPORT lean_object* l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0(lean_object* v_constName_1212_, lean_object* v___y_1213_, lean_object* v___y_1214_, lean_object* v___y_1215_, lean_object* v___y_1216_){
_start:
{
lean_object* v___x_1218_; lean_object* v_env_1219_; uint8_t v___x_1220_; lean_object* v___x_1221_; 
v___x_1218_ = lean_st_ref_get(v___y_1216_);
v_env_1219_ = lean_ctor_get(v___x_1218_, 0);
lean_inc_ref(v_env_1219_);
lean_dec(v___x_1218_);
v___x_1220_ = 0;
lean_inc(v_constName_1212_);
v___x_1221_ = l_Lean_Environment_findConstVal_x3f(v_env_1219_, v_constName_1212_, v___x_1220_);
if (lean_obj_tag(v___x_1221_) == 0)
{
lean_object* v___x_1222_; 
v___x_1222_ = l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(v_constName_1212_, v___y_1213_, v___y_1214_, v___y_1215_, v___y_1216_);
return v___x_1222_;
}
else
{
lean_object* v_val_1223_; lean_object* v___x_1225_; uint8_t v_isShared_1226_; uint8_t v_isSharedCheck_1230_; 
lean_dec(v_constName_1212_);
v_val_1223_ = lean_ctor_get(v___x_1221_, 0);
v_isSharedCheck_1230_ = !lean_is_exclusive(v___x_1221_);
if (v_isSharedCheck_1230_ == 0)
{
v___x_1225_ = v___x_1221_;
v_isShared_1226_ = v_isSharedCheck_1230_;
goto v_resetjp_1224_;
}
else
{
lean_inc(v_val_1223_);
lean_dec(v___x_1221_);
v___x_1225_ = lean_box(0);
v_isShared_1226_ = v_isSharedCheck_1230_;
goto v_resetjp_1224_;
}
v_resetjp_1224_:
{
lean_object* v___x_1228_; 
if (v_isShared_1226_ == 0)
{
lean_ctor_set_tag(v___x_1225_, 0);
v___x_1228_ = v___x_1225_;
goto v_reusejp_1227_;
}
else
{
lean_object* v_reuseFailAlloc_1229_; 
v_reuseFailAlloc_1229_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1229_, 0, v_val_1223_);
v___x_1228_ = v_reuseFailAlloc_1229_;
goto v_reusejp_1227_;
}
v_reusejp_1227_:
{
return v___x_1228_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0___boxed(lean_object* v_constName_1231_, lean_object* v___y_1232_, lean_object* v___y_1233_, lean_object* v___y_1234_, lean_object* v___y_1235_, lean_object* v___y_1236_){
_start:
{
lean_object* v_res_1237_; 
v_res_1237_ = l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0(v_constName_1231_, v___y_1232_, v___y_1233_, v___y_1234_, v___y_1235_);
lean_dec(v___y_1235_);
lean_dec_ref(v___y_1234_);
lean_dec(v___y_1233_);
lean_dec_ref(v___y_1232_);
return v_res_1237_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(lean_object* v_c_1238_, lean_object* v_us_1239_, lean_object* v_a_1240_, lean_object* v_a_1241_, lean_object* v_a_1242_, lean_object* v_a_1243_){
_start:
{
lean_object* v___x_1245_; 
lean_inc(v_c_1238_);
v___x_1245_ = l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0(v_c_1238_, v_a_1240_, v_a_1241_, v_a_1242_, v_a_1243_);
if (lean_obj_tag(v___x_1245_) == 0)
{
lean_object* v_a_1246_; lean_object* v_levelParams_1247_; lean_object* v___x_1248_; lean_object* v___x_1249_; uint8_t v___x_1250_; 
v_a_1246_ = lean_ctor_get(v___x_1245_, 0);
lean_inc(v_a_1246_);
lean_dec_ref_known(v___x_1245_, 1);
v_levelParams_1247_ = lean_ctor_get(v_a_1246_, 1);
v___x_1248_ = l_List_lengthTR___redArg(v_levelParams_1247_);
v___x_1249_ = l_List_lengthTR___redArg(v_us_1239_);
v___x_1250_ = lean_nat_dec_eq(v___x_1248_, v___x_1249_);
lean_dec(v___x_1249_);
lean_dec(v___x_1248_);
if (v___x_1250_ == 0)
{
lean_object* v___x_1251_; 
lean_dec(v_a_1246_);
v___x_1251_ = l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(v_c_1238_, v_us_1239_, v_a_1240_, v_a_1241_, v_a_1242_, v_a_1243_);
return v___x_1251_;
}
else
{
lean_object* v___x_1252_; 
lean_dec(v_c_1238_);
v___x_1252_ = l_Lean_Core_instantiateTypeLevelParams___redArg(v_a_1246_, v_us_1239_, v_a_1243_);
return v___x_1252_;
}
}
else
{
lean_object* v_a_1253_; lean_object* v___x_1255_; uint8_t v_isShared_1256_; uint8_t v_isSharedCheck_1260_; 
lean_dec(v_us_1239_);
lean_dec(v_c_1238_);
v_a_1253_ = lean_ctor_get(v___x_1245_, 0);
v_isSharedCheck_1260_ = !lean_is_exclusive(v___x_1245_);
if (v_isSharedCheck_1260_ == 0)
{
v___x_1255_ = v___x_1245_;
v_isShared_1256_ = v_isSharedCheck_1260_;
goto v_resetjp_1254_;
}
else
{
lean_inc(v_a_1253_);
lean_dec(v___x_1245_);
v___x_1255_ = lean_box(0);
v_isShared_1256_ = v_isSharedCheck_1260_;
goto v_resetjp_1254_;
}
v_resetjp_1254_:
{
lean_object* v___x_1258_; 
if (v_isShared_1256_ == 0)
{
v___x_1258_ = v___x_1255_;
goto v_reusejp_1257_;
}
else
{
lean_object* v_reuseFailAlloc_1259_; 
v_reuseFailAlloc_1259_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1259_, 0, v_a_1253_);
v___x_1258_ = v_reuseFailAlloc_1259_;
goto v_reusejp_1257_;
}
v_reusejp_1257_:
{
return v___x_1258_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType___boxed(lean_object* v_c_1261_, lean_object* v_us_1262_, lean_object* v_a_1263_, lean_object* v_a_1264_, lean_object* v_a_1265_, lean_object* v_a_1266_, lean_object* v_a_1267_){
_start:
{
lean_object* v_res_1268_; 
v_res_1268_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(v_c_1261_, v_us_1262_, v_a_1263_, v_a_1264_, v_a_1265_, v_a_1266_);
lean_dec(v_a_1266_);
lean_dec_ref(v_a_1265_);
lean_dec(v_a_1264_);
lean_dec_ref(v_a_1263_);
return v_res_1268_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0(lean_object* v_00_u03b1_1269_, lean_object* v_constName_1270_, lean_object* v___y_1271_, lean_object* v___y_1272_, lean_object* v___y_1273_, lean_object* v___y_1274_){
_start:
{
lean_object* v___x_1276_; 
v___x_1276_ = l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(v_constName_1270_, v___y_1271_, v___y_1272_, v___y_1273_, v___y_1274_);
return v___x_1276_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___boxed(lean_object* v_00_u03b1_1277_, lean_object* v_constName_1278_, lean_object* v___y_1279_, lean_object* v___y_1280_, lean_object* v___y_1281_, lean_object* v___y_1282_, lean_object* v___y_1283_){
_start:
{
lean_object* v_res_1284_; 
v_res_1284_ = l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0(v_00_u03b1_1277_, v_constName_1278_, v___y_1279_, v___y_1280_, v___y_1281_, v___y_1282_);
lean_dec(v___y_1282_);
lean_dec_ref(v___y_1281_);
lean_dec(v___y_1280_);
lean_dec_ref(v___y_1279_);
return v_res_1284_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1(lean_object* v_00_u03b1_1285_, lean_object* v_ref_1286_, lean_object* v_constName_1287_, lean_object* v___y_1288_, lean_object* v___y_1289_, lean_object* v___y_1290_, lean_object* v___y_1291_){
_start:
{
lean_object* v___x_1293_; 
v___x_1293_ = l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___redArg(v_ref_1286_, v_constName_1287_, v___y_1288_, v___y_1289_, v___y_1290_, v___y_1291_);
return v___x_1293_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1___boxed(lean_object* v_00_u03b1_1294_, lean_object* v_ref_1295_, lean_object* v_constName_1296_, lean_object* v___y_1297_, lean_object* v___y_1298_, lean_object* v___y_1299_, lean_object* v___y_1300_, lean_object* v___y_1301_){
_start:
{
lean_object* v_res_1302_; 
v_res_1302_ = l_Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1(v_00_u03b1_1294_, v_ref_1295_, v_constName_1296_, v___y_1297_, v___y_1298_, v___y_1299_, v___y_1300_);
lean_dec(v___y_1300_);
lean_dec_ref(v___y_1299_);
lean_dec(v___y_1298_);
lean_dec_ref(v___y_1297_);
lean_dec(v_ref_1295_);
return v_res_1302_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2(lean_object* v_00_u03b1_1303_, lean_object* v_ref_1304_, lean_object* v_msg_1305_, lean_object* v_declHint_1306_, lean_object* v___y_1307_, lean_object* v___y_1308_, lean_object* v___y_1309_, lean_object* v___y_1310_){
_start:
{
lean_object* v___x_1312_; 
v___x_1312_ = l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___redArg(v_ref_1304_, v_msg_1305_, v_declHint_1306_, v___y_1307_, v___y_1308_, v___y_1309_, v___y_1310_);
return v___x_1312_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2___boxed(lean_object* v_00_u03b1_1313_, lean_object* v_ref_1314_, lean_object* v_msg_1315_, lean_object* v_declHint_1316_, lean_object* v___y_1317_, lean_object* v___y_1318_, lean_object* v___y_1319_, lean_object* v___y_1320_, lean_object* v___y_1321_){
_start:
{
lean_object* v_res_1322_; 
v_res_1322_ = l_Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2(v_00_u03b1_1313_, v_ref_1314_, v_msg_1315_, v_declHint_1316_, v___y_1317_, v___y_1318_, v___y_1319_, v___y_1320_);
lean_dec(v___y_1320_);
lean_dec_ref(v___y_1319_);
lean_dec(v___y_1318_);
lean_dec_ref(v___y_1317_);
lean_dec(v_ref_1314_);
return v_res_1322_;
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4(lean_object* v_msg_1323_, lean_object* v_declHint_1324_, lean_object* v___y_1325_, lean_object* v___y_1326_, lean_object* v___y_1327_, lean_object* v___y_1328_){
_start:
{
lean_object* v___x_1330_; 
v___x_1330_ = l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___redArg(v_msg_1323_, v_declHint_1324_, v___y_1328_);
return v___x_1330_;
}
}
LEAN_EXPORT lean_object* l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4___boxed(lean_object* v_msg_1331_, lean_object* v_declHint_1332_, lean_object* v___y_1333_, lean_object* v___y_1334_, lean_object* v___y_1335_, lean_object* v___y_1336_, lean_object* v___y_1337_){
_start:
{
lean_object* v_res_1338_; 
v_res_1338_ = l_Lean_mkUnknownIdentifierMessageCore___at___00Lean_mkUnknownIdentifierMessage___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__3_spec__4(v_msg_1331_, v_declHint_1332_, v___y_1333_, v___y_1334_, v___y_1335_, v___y_1336_);
lean_dec(v___y_1336_);
lean_dec_ref(v___y_1335_);
lean_dec(v___y_1334_);
lean_dec_ref(v___y_1333_);
return v_res_1338_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4(lean_object* v_00_u03b1_1339_, lean_object* v_ref_1340_, lean_object* v_msg_1341_, lean_object* v___y_1342_, lean_object* v___y_1343_, lean_object* v___y_1344_, lean_object* v___y_1345_){
_start:
{
lean_object* v___x_1347_; 
v___x_1347_ = l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___redArg(v_ref_1340_, v_msg_1341_, v___y_1342_, v___y_1343_, v___y_1344_, v___y_1345_);
return v___x_1347_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4___boxed(lean_object* v_00_u03b1_1348_, lean_object* v_ref_1349_, lean_object* v_msg_1350_, lean_object* v___y_1351_, lean_object* v___y_1352_, lean_object* v___y_1353_, lean_object* v___y_1354_, lean_object* v___y_1355_){
_start:
{
lean_object* v_res_1356_; 
v_res_1356_ = l_Lean_throwErrorAt___at___00Lean_throwUnknownIdentifierAt___at___00Lean_throwUnknownConstantAt___at___00Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0_spec__1_spec__2_spec__4(v_00_u03b1_1348_, v_ref_1349_, v_msg_1350_, v___y_1351_, v___y_1352_, v___y_1353_, v___y_1354_);
lean_dec(v___y_1354_);
lean_dec_ref(v___y_1353_);
lean_dec(v___y_1352_);
lean_dec_ref(v___y_1351_);
lean_dec(v_ref_1349_);
return v_res_1356_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_LevelSubst_apply(lean_object* v_00_u03c3_1357_, lean_object* v_u_1358_){
_start:
{
lean_object* v_paramNames_1359_; lean_object* v_lvls_1360_; uint8_t v___x_1361_; 
v_paramNames_1359_ = lean_ctor_get(v_00_u03c3_1357_, 0);
lean_inc(v_paramNames_1359_);
v_lvls_1360_ = lean_ctor_get(v_00_u03c3_1357_, 1);
lean_inc(v_lvls_1360_);
lean_dec_ref(v_00_u03c3_1357_);
v___x_1361_ = l_List_isEmpty___redArg(v_paramNames_1359_);
if (v___x_1361_ == 0)
{
lean_object* v___x_1362_; 
v___x_1362_ = l_Lean_Level_instantiateParams(v_u_1358_, v_paramNames_1359_, v_lvls_1360_);
return v___x_1362_;
}
else
{
lean_dec(v_lvls_1360_);
lean_dec(v_paramNames_1359_);
return v_u_1358_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_LevelSubst_applyList(lean_object* v_00_u03c3_1363_, lean_object* v_us_1364_){
_start:
{
lean_object* v_paramNames_1365_; uint8_t v___x_1366_; 
v_paramNames_1365_ = lean_ctor_get(v_00_u03c3_1363_, 0);
v___x_1366_ = l_List_isEmpty___redArg(v_paramNames_1365_);
if (v___x_1366_ == 0)
{
lean_object* v___x_1367_; lean_object* v___x_1368_; lean_object* v___x_1369_; 
v___x_1367_ = lean_alloc_closure((void*)(l___private_Lean_Meta_InferType_0__Lean_Meta_LevelSubst_apply), 2, 1);
lean_closure_set(v___x_1367_, 0, v_00_u03c3_1363_);
v___x_1368_ = lean_box(0);
v___x_1369_ = l_List_mapTR_loop___redArg(v___x_1367_, v_us_1364_, v___x_1368_);
return v___x_1369_;
}
else
{
lean_dec_ref(v_00_u03c3_1363_);
return v_us_1364_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(lean_object* v_c_1370_, lean_object* v_us_1371_, lean_object* v_a_1372_, lean_object* v_a_1373_, lean_object* v_a_1374_, lean_object* v_a_1375_){
_start:
{
lean_object* v___x_1377_; 
lean_inc(v_c_1370_);
v___x_1377_ = l_Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0(v_c_1370_, v_a_1372_, v_a_1373_, v_a_1374_, v_a_1375_);
if (lean_obj_tag(v___x_1377_) == 0)
{
lean_object* v_a_1378_; lean_object* v___x_1380_; uint8_t v_isShared_1381_; uint8_t v_isSharedCheck_1393_; 
v_a_1378_ = lean_ctor_get(v___x_1377_, 0);
v_isSharedCheck_1393_ = !lean_is_exclusive(v___x_1377_);
if (v_isSharedCheck_1393_ == 0)
{
v___x_1380_ = v___x_1377_;
v_isShared_1381_ = v_isSharedCheck_1393_;
goto v_resetjp_1379_;
}
else
{
lean_inc(v_a_1378_);
lean_dec(v___x_1377_);
v___x_1380_ = lean_box(0);
v_isShared_1381_ = v_isSharedCheck_1393_;
goto v_resetjp_1379_;
}
v_resetjp_1379_:
{
lean_object* v_levelParams_1382_; lean_object* v_type_1383_; lean_object* v___x_1384_; lean_object* v___x_1385_; uint8_t v___x_1386_; 
v_levelParams_1382_ = lean_ctor_get(v_a_1378_, 1);
lean_inc(v_levelParams_1382_);
v_type_1383_ = lean_ctor_get(v_a_1378_, 2);
lean_inc_ref(v_type_1383_);
lean_dec(v_a_1378_);
v___x_1384_ = l_List_lengthTR___redArg(v_levelParams_1382_);
v___x_1385_ = l_List_lengthTR___redArg(v_us_1371_);
v___x_1386_ = lean_nat_dec_eq(v___x_1384_, v___x_1385_);
lean_dec(v___x_1385_);
lean_dec(v___x_1384_);
if (v___x_1386_ == 0)
{
lean_object* v___x_1387_; 
lean_dec_ref(v_type_1383_);
lean_dec(v_levelParams_1382_);
lean_del_object(v___x_1380_);
v___x_1387_ = l_Lean_Meta_throwIncorrectNumberOfLevels___redArg(v_c_1370_, v_us_1371_, v_a_1372_, v_a_1373_, v_a_1374_, v_a_1375_);
return v___x_1387_;
}
else
{
lean_object* v___x_1388_; lean_object* v___x_1389_; lean_object* v___x_1391_; 
lean_dec(v_c_1370_);
v___x_1388_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1388_, 0, v_levelParams_1382_);
lean_ctor_set(v___x_1388_, 1, v_us_1371_);
v___x_1389_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1389_, 0, v_type_1383_);
lean_ctor_set(v___x_1389_, 1, v___x_1388_);
if (v_isShared_1381_ == 0)
{
lean_ctor_set(v___x_1380_, 0, v___x_1389_);
v___x_1391_ = v___x_1380_;
goto v_reusejp_1390_;
}
else
{
lean_object* v_reuseFailAlloc_1392_; 
v_reuseFailAlloc_1392_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1392_, 0, v___x_1389_);
v___x_1391_ = v_reuseFailAlloc_1392_;
goto v_reusejp_1390_;
}
v_reusejp_1390_:
{
return v___x_1391_;
}
}
}
}
else
{
lean_object* v_a_1394_; lean_object* v___x_1396_; uint8_t v_isShared_1397_; uint8_t v_isSharedCheck_1401_; 
lean_dec(v_us_1371_);
lean_dec(v_c_1370_);
v_a_1394_ = lean_ctor_get(v___x_1377_, 0);
v_isSharedCheck_1401_ = !lean_is_exclusive(v___x_1377_);
if (v_isSharedCheck_1401_ == 0)
{
v___x_1396_ = v___x_1377_;
v_isShared_1397_ = v_isSharedCheck_1401_;
goto v_resetjp_1395_;
}
else
{
lean_inc(v_a_1394_);
lean_dec(v___x_1377_);
v___x_1396_ = lean_box(0);
v_isShared_1397_ = v_isSharedCheck_1401_;
goto v_resetjp_1395_;
}
v_resetjp_1395_:
{
lean_object* v___x_1399_; 
if (v_isShared_1397_ == 0)
{
v___x_1399_ = v___x_1396_;
goto v_reusejp_1398_;
}
else
{
lean_object* v_reuseFailAlloc_1400_; 
v_reuseFailAlloc_1400_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1400_, 0, v_a_1394_);
v___x_1399_ = v_reuseFailAlloc_1400_;
goto v_reusejp_1398_;
}
v_reusejp_1398_:
{
return v___x_1399_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy___boxed(lean_object* v_c_1402_, lean_object* v_us_1403_, lean_object* v_a_1404_, lean_object* v_a_1405_, lean_object* v_a_1406_, lean_object* v_a_1407_, lean_object* v_a_1408_){
_start:
{
lean_object* v_res_1409_; 
v_res_1409_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_c_1402_, v_us_1403_, v_a_1404_, v_a_1405_, v_a_1406_, v_a_1407_);
lean_dec(v_a_1407_);
lean_dec_ref(v_a_1406_);
lean_dec(v_a_1405_);
lean_dec_ref(v_a_1404_);
return v_res_1409_;
}
}
static lean_object* _init_l_Lean_Meta_inferProjType___lam__0___closed__1(void){
_start:
{
lean_object* v___x_1411_; lean_object* v___x_1412_; 
v___x_1411_ = ((lean_object*)(l_Lean_Meta_inferProjType___lam__0___closed__0));
v___x_1412_ = l_Lean_stringToMessageData(v___x_1411_);
return v___x_1412_;
}
}
static lean_object* _init_l_Lean_Meta_inferProjType___lam__0___closed__3(void){
_start:
{
lean_object* v___x_1414_; lean_object* v___x_1415_; 
v___x_1414_ = ((lean_object*)(l_Lean_Meta_inferProjType___lam__0___closed__2));
v___x_1415_ = l_Lean_stringToMessageData(v___x_1414_);
return v___x_1415_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___lam__0(lean_object* v_structName_1416_, lean_object* v_idx_1417_, lean_object* v_e_1418_, lean_object* v_a_1419_, lean_object* v_00_u03b1_1420_, lean_object* v_x_1421_, lean_object* v___y_1422_, lean_object* v___y_1423_, lean_object* v___y_1424_, lean_object* v___y_1425_){
_start:
{
lean_object* v___x_1427_; lean_object* v___x_1428_; lean_object* v___x_1429_; lean_object* v___x_1430_; lean_object* v___x_1431_; lean_object* v___x_1432_; lean_object* v___x_1433_; lean_object* v___x_1434_; lean_object* v___x_1435_; 
v___x_1427_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__1, &l_Lean_Meta_inferProjType___lam__0___closed__1_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__1);
v___x_1428_ = l_Lean_mkProj(v_structName_1416_, v_idx_1417_, v_e_1418_);
v___x_1429_ = l_Lean_indentExpr(v___x_1428_);
v___x_1430_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1430_, 0, v___x_1427_);
lean_ctor_set(v___x_1430_, 1, v___x_1429_);
v___x_1431_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__3, &l_Lean_Meta_inferProjType___lam__0___closed__3_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__3);
v___x_1432_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1432_, 0, v___x_1430_);
lean_ctor_set(v___x_1432_, 1, v___x_1431_);
v___x_1433_ = l_Lean_indentExpr(v_a_1419_);
v___x_1434_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1434_, 0, v___x_1432_);
lean_ctor_set(v___x_1434_, 1, v___x_1433_);
v___x_1435_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_1434_, v___y_1422_, v___y_1423_, v___y_1424_, v___y_1425_);
return v___x_1435_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___lam__0___boxed(lean_object* v_structName_1436_, lean_object* v_idx_1437_, lean_object* v_e_1438_, lean_object* v_a_1439_, lean_object* v_00_u03b1_1440_, lean_object* v_x_1441_, lean_object* v___y_1442_, lean_object* v___y_1443_, lean_object* v___y_1444_, lean_object* v___y_1445_, lean_object* v___y_1446_){
_start:
{
lean_object* v_res_1447_; 
v_res_1447_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1436_, v_idx_1437_, v_e_1438_, v_a_1439_, v_00_u03b1_1440_, v_x_1441_, v___y_1442_, v___y_1443_, v___y_1444_, v___y_1445_);
lean_dec(v___y_1445_);
lean_dec_ref(v___y_1444_);
lean_dec(v___y_1443_);
lean_dec_ref(v___y_1442_);
return v_res_1447_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg(lean_object* v_upperBound_1448_, lean_object* v_structName_1449_, lean_object* v_e_1450_, lean_object* v_idx_1451_, lean_object* v_a_1452_, lean_object* v_a_1453_, lean_object* v_b_1454_, lean_object* v___y_1455_, lean_object* v___y_1456_, lean_object* v___y_1457_, lean_object* v___y_1458_){
_start:
{
lean_object* v_a_1461_; uint8_t v___x_1465_; 
v___x_1465_ = lean_nat_dec_lt(v_a_1453_, v_upperBound_1448_);
if (v___x_1465_ == 0)
{
lean_object* v___x_1466_; 
lean_dec(v_a_1453_);
lean_dec_ref(v_a_1452_);
lean_dec(v_idx_1451_);
lean_dec_ref(v_e_1450_);
lean_dec(v_structName_1449_);
v___x_1466_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1466_, 0, v_b_1454_);
return v___x_1466_;
}
else
{
lean_object* v___x_1467_; 
lean_inc(v___y_1458_);
lean_inc_ref(v___y_1457_);
lean_inc(v___y_1456_);
lean_inc_ref(v___y_1455_);
v___x_1467_ = lean_whnf(v_b_1454_, v___y_1455_, v___y_1456_, v___y_1457_, v___y_1458_);
if (lean_obj_tag(v___x_1467_) == 0)
{
lean_object* v_a_1468_; 
v_a_1468_ = lean_ctor_get(v___x_1467_, 0);
lean_inc(v_a_1468_);
lean_dec_ref_known(v___x_1467_, 1);
if (lean_obj_tag(v_a_1468_) == 7)
{
lean_object* v_body_1469_; uint8_t v___x_1470_; 
v_body_1469_ = lean_ctor_get(v_a_1468_, 2);
lean_inc_ref(v_body_1469_);
lean_dec_ref_known(v_a_1468_, 3);
v___x_1470_ = l_Lean_Expr_hasLooseBVars(v_body_1469_);
if (v___x_1470_ == 0)
{
v_a_1461_ = v_body_1469_;
goto v___jp_1460_;
}
else
{
lean_object* v___x_1471_; lean_object* v___x_1472_; 
lean_inc_ref(v_e_1450_);
lean_inc(v_a_1453_);
lean_inc(v_structName_1449_);
v___x_1471_ = l_Lean_mkProj(v_structName_1449_, v_a_1453_, v_e_1450_);
v___x_1472_ = lean_expr_instantiate1(v_body_1469_, v___x_1471_);
lean_dec_ref(v___x_1471_);
lean_dec_ref(v_body_1469_);
v_a_1461_ = v___x_1472_;
goto v___jp_1460_;
}
}
else
{
lean_object* v___x_1473_; lean_object* v___x_1474_; lean_object* v___x_1475_; lean_object* v___x_1476_; lean_object* v___x_1477_; lean_object* v___x_1478_; lean_object* v___x_1479_; lean_object* v___x_1480_; lean_object* v___x_1481_; 
v___x_1473_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__1, &l_Lean_Meta_inferProjType___lam__0___closed__1_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__1);
lean_inc_ref(v_e_1450_);
lean_inc(v_idx_1451_);
lean_inc(v_structName_1449_);
v___x_1474_ = l_Lean_mkProj(v_structName_1449_, v_idx_1451_, v_e_1450_);
v___x_1475_ = l_Lean_indentExpr(v___x_1474_);
v___x_1476_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1476_, 0, v___x_1473_);
lean_ctor_set(v___x_1476_, 1, v___x_1475_);
v___x_1477_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__3, &l_Lean_Meta_inferProjType___lam__0___closed__3_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__3);
v___x_1478_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1478_, 0, v___x_1476_);
lean_ctor_set(v___x_1478_, 1, v___x_1477_);
lean_inc_ref(v_a_1452_);
v___x_1479_ = l_Lean_indentExpr(v_a_1452_);
v___x_1480_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1480_, 0, v___x_1478_);
lean_ctor_set(v___x_1480_, 1, v___x_1479_);
v___x_1481_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_1480_, v___y_1455_, v___y_1456_, v___y_1457_, v___y_1458_);
if (lean_obj_tag(v___x_1481_) == 0)
{
lean_dec_ref_known(v___x_1481_, 1);
v_a_1461_ = v_a_1468_;
goto v___jp_1460_;
}
else
{
lean_object* v_a_1482_; lean_object* v___x_1484_; uint8_t v_isShared_1485_; uint8_t v_isSharedCheck_1489_; 
lean_dec(v_a_1468_);
lean_dec(v_a_1453_);
lean_dec_ref(v_a_1452_);
lean_dec(v_idx_1451_);
lean_dec_ref(v_e_1450_);
lean_dec(v_structName_1449_);
v_a_1482_ = lean_ctor_get(v___x_1481_, 0);
v_isSharedCheck_1489_ = !lean_is_exclusive(v___x_1481_);
if (v_isSharedCheck_1489_ == 0)
{
v___x_1484_ = v___x_1481_;
v_isShared_1485_ = v_isSharedCheck_1489_;
goto v_resetjp_1483_;
}
else
{
lean_inc(v_a_1482_);
lean_dec(v___x_1481_);
v___x_1484_ = lean_box(0);
v_isShared_1485_ = v_isSharedCheck_1489_;
goto v_resetjp_1483_;
}
v_resetjp_1483_:
{
lean_object* v___x_1487_; 
if (v_isShared_1485_ == 0)
{
v___x_1487_ = v___x_1484_;
goto v_reusejp_1486_;
}
else
{
lean_object* v_reuseFailAlloc_1488_; 
v_reuseFailAlloc_1488_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1488_, 0, v_a_1482_);
v___x_1487_ = v_reuseFailAlloc_1488_;
goto v_reusejp_1486_;
}
v_reusejp_1486_:
{
return v___x_1487_;
}
}
}
}
}
else
{
lean_dec(v_a_1453_);
lean_dec_ref(v_a_1452_);
lean_dec(v_idx_1451_);
lean_dec_ref(v_e_1450_);
lean_dec(v_structName_1449_);
return v___x_1467_;
}
}
v___jp_1460_:
{
lean_object* v___x_1462_; lean_object* v___x_1463_; 
v___x_1462_ = lean_unsigned_to_nat(1u);
v___x_1463_ = lean_nat_add(v_a_1453_, v___x_1462_);
lean_dec(v_a_1453_);
v_a_1453_ = v___x_1463_;
v_b_1454_ = v_a_1461_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg___boxed(lean_object* v_upperBound_1490_, lean_object* v_structName_1491_, lean_object* v_e_1492_, lean_object* v_idx_1493_, lean_object* v_a_1494_, lean_object* v_a_1495_, lean_object* v_b_1496_, lean_object* v___y_1497_, lean_object* v___y_1498_, lean_object* v___y_1499_, lean_object* v___y_1500_, lean_object* v___y_1501_){
_start:
{
lean_object* v_res_1502_; 
v_res_1502_ = l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg(v_upperBound_1490_, v_structName_1491_, v_e_1492_, v_idx_1493_, v_a_1494_, v_a_1495_, v_b_1496_, v___y_1497_, v___y_1498_, v___y_1499_, v___y_1500_);
lean_dec(v___y_1500_);
lean_dec_ref(v___y_1499_);
lean_dec(v___y_1498_);
lean_dec_ref(v___y_1497_);
lean_dec(v_upperBound_1490_);
return v_res_1502_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg(lean_object* v_upperBound_1503_, lean_object* v_structName_1504_, lean_object* v_e_1505_, lean_object* v_idx_1506_, lean_object* v_a_1507_, lean_object* v_a_1508_, lean_object* v_b_1509_, lean_object* v___y_1510_, lean_object* v___y_1511_, lean_object* v___y_1512_, lean_object* v___y_1513_){
_start:
{
lean_object* v_a_1516_; uint8_t v___x_1520_; 
v___x_1520_ = lean_nat_dec_lt(v_a_1508_, v_upperBound_1503_);
if (v___x_1520_ == 0)
{
lean_object* v___x_1521_; 
lean_dec(v_a_1508_);
lean_dec_ref(v_a_1507_);
lean_dec(v_idx_1506_);
lean_dec_ref(v_e_1505_);
lean_dec(v_structName_1504_);
v___x_1521_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1521_, 0, v_b_1509_);
return v___x_1521_;
}
else
{
lean_object* v___x_1522_; 
lean_inc(v___y_1513_);
lean_inc_ref(v___y_1512_);
lean_inc(v___y_1511_);
lean_inc_ref(v___y_1510_);
v___x_1522_ = lean_whnf(v_b_1509_, v___y_1510_, v___y_1511_, v___y_1512_, v___y_1513_);
if (lean_obj_tag(v___x_1522_) == 0)
{
lean_object* v_a_1523_; 
v_a_1523_ = lean_ctor_get(v___x_1522_, 0);
lean_inc(v_a_1523_);
lean_dec_ref_known(v___x_1522_, 1);
if (lean_obj_tag(v_a_1523_) == 7)
{
lean_object* v_body_1524_; uint8_t v___x_1525_; 
v_body_1524_ = lean_ctor_get(v_a_1523_, 2);
lean_inc_ref(v_body_1524_);
lean_dec_ref_known(v_a_1523_, 3);
v___x_1525_ = l_Lean_Expr_hasLooseBVars(v_body_1524_);
if (v___x_1525_ == 0)
{
v_a_1516_ = v_body_1524_;
goto v___jp_1515_;
}
else
{
lean_object* v___x_1526_; lean_object* v___x_1527_; 
lean_inc_ref(v_e_1505_);
lean_inc(v_a_1508_);
lean_inc(v_structName_1504_);
v___x_1526_ = l_Lean_mkProj(v_structName_1504_, v_a_1508_, v_e_1505_);
v___x_1527_ = lean_expr_instantiate1(v_body_1524_, v___x_1526_);
lean_dec_ref(v___x_1526_);
lean_dec_ref(v_body_1524_);
v_a_1516_ = v___x_1527_;
goto v___jp_1515_;
}
}
else
{
lean_object* v___x_1528_; lean_object* v___x_1529_; lean_object* v___x_1530_; lean_object* v___x_1531_; lean_object* v___x_1532_; lean_object* v___x_1533_; lean_object* v___x_1534_; lean_object* v___x_1535_; lean_object* v___x_1536_; 
v___x_1528_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__1, &l_Lean_Meta_inferProjType___lam__0___closed__1_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__1);
lean_inc_ref(v_e_1505_);
lean_inc(v_idx_1506_);
lean_inc(v_structName_1504_);
v___x_1529_ = l_Lean_mkProj(v_structName_1504_, v_idx_1506_, v_e_1505_);
v___x_1530_ = l_Lean_indentExpr(v___x_1529_);
v___x_1531_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1531_, 0, v___x_1528_);
lean_ctor_set(v___x_1531_, 1, v___x_1530_);
v___x_1532_ = lean_obj_once(&l_Lean_Meta_inferProjType___lam__0___closed__3, &l_Lean_Meta_inferProjType___lam__0___closed__3_once, _init_l_Lean_Meta_inferProjType___lam__0___closed__3);
v___x_1533_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1533_, 0, v___x_1531_);
lean_ctor_set(v___x_1533_, 1, v___x_1532_);
lean_inc_ref(v_a_1507_);
v___x_1534_ = l_Lean_indentExpr(v_a_1507_);
v___x_1535_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1535_, 0, v___x_1533_);
lean_ctor_set(v___x_1535_, 1, v___x_1534_);
v___x_1536_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_1535_, v___y_1510_, v___y_1511_, v___y_1512_, v___y_1513_);
if (lean_obj_tag(v___x_1536_) == 0)
{
lean_dec_ref_known(v___x_1536_, 1);
v_a_1516_ = v_a_1523_;
goto v___jp_1515_;
}
else
{
lean_object* v_a_1537_; lean_object* v___x_1539_; uint8_t v_isShared_1540_; uint8_t v_isSharedCheck_1544_; 
lean_dec(v_a_1523_);
lean_dec(v_a_1508_);
lean_dec_ref(v_a_1507_);
lean_dec(v_idx_1506_);
lean_dec_ref(v_e_1505_);
lean_dec(v_structName_1504_);
v_a_1537_ = lean_ctor_get(v___x_1536_, 0);
v_isSharedCheck_1544_ = !lean_is_exclusive(v___x_1536_);
if (v_isSharedCheck_1544_ == 0)
{
v___x_1539_ = v___x_1536_;
v_isShared_1540_ = v_isSharedCheck_1544_;
goto v_resetjp_1538_;
}
else
{
lean_inc(v_a_1537_);
lean_dec(v___x_1536_);
v___x_1539_ = lean_box(0);
v_isShared_1540_ = v_isSharedCheck_1544_;
goto v_resetjp_1538_;
}
v_resetjp_1538_:
{
lean_object* v___x_1542_; 
if (v_isShared_1540_ == 0)
{
v___x_1542_ = v___x_1539_;
goto v_reusejp_1541_;
}
else
{
lean_object* v_reuseFailAlloc_1543_; 
v_reuseFailAlloc_1543_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1543_, 0, v_a_1537_);
v___x_1542_ = v_reuseFailAlloc_1543_;
goto v_reusejp_1541_;
}
v_reusejp_1541_:
{
return v___x_1542_;
}
}
}
}
}
else
{
lean_dec(v_a_1508_);
lean_dec_ref(v_a_1507_);
lean_dec(v_idx_1506_);
lean_dec_ref(v_e_1505_);
lean_dec(v_structName_1504_);
return v___x_1522_;
}
}
v___jp_1515_:
{
lean_object* v___x_1517_; lean_object* v___x_1518_; lean_object* v___x_1519_; 
v___x_1517_ = lean_unsigned_to_nat(1u);
v___x_1518_ = lean_nat_add(v_a_1508_, v___x_1517_);
lean_dec(v_a_1508_);
v___x_1519_ = l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg(v_upperBound_1503_, v_structName_1504_, v_e_1505_, v_idx_1506_, v_a_1507_, v___x_1518_, v_a_1516_, v___y_1510_, v___y_1511_, v___y_1512_, v___y_1513_);
return v___x_1519_;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg___boxed(lean_object* v_upperBound_1545_, lean_object* v_structName_1546_, lean_object* v_e_1547_, lean_object* v_idx_1548_, lean_object* v_a_1549_, lean_object* v_a_1550_, lean_object* v_b_1551_, lean_object* v___y_1552_, lean_object* v___y_1553_, lean_object* v___y_1554_, lean_object* v___y_1555_, lean_object* v___y_1556_){
_start:
{
lean_object* v_res_1557_; 
v_res_1557_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg(v_upperBound_1545_, v_structName_1546_, v_e_1547_, v_idx_1548_, v_a_1549_, v_a_1550_, v_b_1551_, v___y_1552_, v___y_1553_, v___y_1554_, v___y_1555_);
lean_dec(v___y_1555_);
lean_dec_ref(v___y_1554_);
lean_dec(v___y_1553_);
lean_dec_ref(v___y_1552_);
lean_dec(v_upperBound_1545_);
return v_res_1557_;
}
}
LEAN_EXPORT lean_object* l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0(lean_object* v_constName_1558_, lean_object* v___y_1559_, lean_object* v___y_1560_, lean_object* v___y_1561_, lean_object* v___y_1562_){
_start:
{
lean_object* v___x_1564_; lean_object* v_env_1565_; uint8_t v___x_1566_; lean_object* v___x_1567_; 
v___x_1564_ = lean_st_ref_get(v___y_1562_);
v_env_1565_ = lean_ctor_get(v___x_1564_, 0);
lean_inc_ref(v_env_1565_);
lean_dec(v___x_1564_);
v___x_1566_ = 0;
lean_inc(v_constName_1558_);
v___x_1567_ = l_Lean_Environment_find_x3f(v_env_1565_, v_constName_1558_, v___x_1566_);
if (lean_obj_tag(v___x_1567_) == 0)
{
lean_object* v___x_1568_; 
v___x_1568_ = l_Lean_throwUnknownConstant___at___00Lean_getConstVal___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferConstType_spec__0_spec__0___redArg(v_constName_1558_, v___y_1559_, v___y_1560_, v___y_1561_, v___y_1562_);
return v___x_1568_;
}
else
{
lean_object* v_val_1569_; lean_object* v___x_1571_; uint8_t v_isShared_1572_; uint8_t v_isSharedCheck_1576_; 
lean_dec(v_constName_1558_);
v_val_1569_ = lean_ctor_get(v___x_1567_, 0);
v_isSharedCheck_1576_ = !lean_is_exclusive(v___x_1567_);
if (v_isSharedCheck_1576_ == 0)
{
v___x_1571_ = v___x_1567_;
v_isShared_1572_ = v_isSharedCheck_1576_;
goto v_resetjp_1570_;
}
else
{
lean_inc(v_val_1569_);
lean_dec(v___x_1567_);
v___x_1571_ = lean_box(0);
v_isShared_1572_ = v_isSharedCheck_1576_;
goto v_resetjp_1570_;
}
v_resetjp_1570_:
{
lean_object* v___x_1574_; 
if (v_isShared_1572_ == 0)
{
lean_ctor_set_tag(v___x_1571_, 0);
v___x_1574_ = v___x_1571_;
goto v_reusejp_1573_;
}
else
{
lean_object* v_reuseFailAlloc_1575_; 
v_reuseFailAlloc_1575_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1575_, 0, v_val_1569_);
v___x_1574_ = v_reuseFailAlloc_1575_;
goto v_reusejp_1573_;
}
v_reusejp_1573_:
{
return v___x_1574_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0___boxed(lean_object* v_constName_1577_, lean_object* v___y_1578_, lean_object* v___y_1579_, lean_object* v___y_1580_, lean_object* v___y_1581_, lean_object* v___y_1582_){
_start:
{
lean_object* v_res_1583_; 
v_res_1583_ = l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0(v_constName_1577_, v___y_1578_, v___y_1579_, v___y_1580_, v___y_1581_);
lean_dec(v___y_1581_);
lean_dec_ref(v___y_1580_);
lean_dec(v___y_1579_);
lean_dec_ref(v___y_1578_);
return v_res_1583_;
}
}
static lean_object* _init_l_Lean_Meta_inferProjType___closed__0(void){
_start:
{
lean_object* v___x_1584_; lean_object* v_dummy_1585_; 
v___x_1584_ = lean_box(0);
v_dummy_1585_ = l_Lean_Expr_sort___override(v___x_1584_);
return v_dummy_1585_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType(lean_object* v_structName_1586_, lean_object* v_idx_1587_, lean_object* v_e_1588_, lean_object* v_a_1589_, lean_object* v_a_1590_, lean_object* v_a_1591_, lean_object* v_a_1592_){
_start:
{
lean_object* v___x_1594_; 
lean_inc(v_a_1592_);
lean_inc_ref(v_a_1591_);
lean_inc(v_a_1590_);
lean_inc_ref(v_a_1589_);
lean_inc_ref(v_e_1588_);
v___x_1594_ = lean_infer_type(v_e_1588_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
if (lean_obj_tag(v___x_1594_) == 0)
{
lean_object* v_a_1595_; lean_object* v___x_1596_; 
v_a_1595_ = lean_ctor_get(v___x_1594_, 0);
lean_inc(v_a_1595_);
lean_dec_ref_known(v___x_1594_, 1);
lean_inc(v_a_1592_);
lean_inc_ref(v_a_1591_);
lean_inc(v_a_1590_);
lean_inc_ref(v_a_1589_);
v___x_1596_ = lean_whnf(v_a_1595_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
if (lean_obj_tag(v___x_1596_) == 0)
{
lean_object* v_a_1597_; lean_object* v___x_1598_; 
v_a_1597_ = lean_ctor_get(v___x_1596_, 0);
lean_inc(v_a_1597_);
lean_dec_ref_known(v___x_1596_, 1);
v___x_1598_ = l_Lean_Expr_getAppFn(v_a_1597_);
if (lean_obj_tag(v___x_1598_) == 4)
{
lean_object* v_declName_1599_; lean_object* v_us_1600_; lean_object* v___x_1601_; lean_object* v_env_1605_; uint8_t v___x_1606_; lean_object* v___x_1607_; 
v_declName_1599_ = lean_ctor_get(v___x_1598_, 0);
lean_inc(v_declName_1599_);
v_us_1600_ = lean_ctor_get(v___x_1598_, 1);
lean_inc(v_us_1600_);
lean_dec_ref_known(v___x_1598_, 2);
v___x_1601_ = lean_st_ref_get(v_a_1592_);
v_env_1605_ = lean_ctor_get(v___x_1601_, 0);
lean_inc_ref(v_env_1605_);
lean_dec(v___x_1601_);
v___x_1606_ = 0;
v___x_1607_ = l_Lean_Environment_find_x3f(v_env_1605_, v_declName_1599_, v___x_1606_);
if (lean_obj_tag(v___x_1607_) == 0)
{
lean_object* v___x_1608_; lean_object* v___x_1609_; 
lean_dec(v_us_1600_);
v___x_1608_ = lean_box(0);
v___x_1609_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1608_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
return v___x_1609_;
}
else
{
lean_object* v_val_1610_; 
v_val_1610_ = lean_ctor_get(v___x_1607_, 0);
lean_inc(v_val_1610_);
lean_dec_ref_known(v___x_1607_, 1);
if (lean_obj_tag(v_val_1610_) == 5)
{
lean_object* v_val_1611_; lean_object* v_ctors_1612_; 
v_val_1611_ = lean_ctor_get(v_val_1610_, 0);
lean_inc_ref(v_val_1611_);
lean_dec_ref_known(v_val_1610_, 1);
v_ctors_1612_ = lean_ctor_get(v_val_1611_, 4);
lean_inc(v_ctors_1612_);
if (lean_obj_tag(v_ctors_1612_) == 1)
{
lean_object* v_tail_1613_; 
v_tail_1613_ = lean_ctor_get(v_ctors_1612_, 1);
if (lean_obj_tag(v_tail_1613_) == 0)
{
lean_object* v_toConstantVal_1614_; lean_object* v_numParams_1615_; uint8_t v_hasProjections_1616_; lean_object* v_head_1617_; lean_object* v___x_1618_; 
v_toConstantVal_1614_ = lean_ctor_get(v_val_1611_, 0);
lean_inc_ref(v_toConstantVal_1614_);
v_numParams_1615_ = lean_ctor_get(v_val_1611_, 1);
lean_inc(v_numParams_1615_);
v_hasProjections_1616_ = lean_ctor_get_uint8(v_val_1611_, sizeof(void*)*6 + 4);
lean_dec_ref(v_val_1611_);
v_head_1617_ = lean_ctor_get(v_ctors_1612_, 0);
lean_inc(v_head_1617_);
lean_dec_ref_known(v_ctors_1612_, 2);
v___x_1618_ = l_Lean_getConstInfo___at___00Lean_Meta_inferProjType_spec__0(v_head_1617_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
if (lean_obj_tag(v___x_1618_) == 0)
{
lean_object* v_a_1619_; 
v_a_1619_ = lean_ctor_get(v___x_1618_, 0);
lean_inc(v_a_1619_);
lean_dec_ref_known(v___x_1618_, 1);
if (lean_obj_tag(v_a_1619_) == 6)
{
lean_object* v_val_1620_; lean_object* v___y_1622_; lean_object* v___y_1623_; lean_object* v___y_1624_; lean_object* v___y_1625_; lean_object* v___y_1657_; lean_object* v___y_1658_; lean_object* v___y_1659_; lean_object* v___y_1660_; lean_object* v_name_1671_; uint8_t v___x_1672_; 
v_val_1620_ = lean_ctor_get(v_a_1619_, 0);
lean_inc_ref(v_val_1620_);
lean_dec_ref_known(v_a_1619_, 1);
v_name_1671_ = lean_ctor_get(v_toConstantVal_1614_, 0);
lean_inc(v_name_1671_);
lean_dec_ref(v_toConstantVal_1614_);
v___x_1672_ = lean_name_eq(v_name_1671_, v_structName_1586_);
lean_dec(v_name_1671_);
if (v___x_1672_ == 0)
{
lean_object* v___x_1673_; lean_object* v___x_1674_; lean_object* v_a_1675_; lean_object* v___x_1677_; uint8_t v_isShared_1678_; uint8_t v_isSharedCheck_1682_; 
lean_dec_ref(v_val_1620_);
lean_dec(v_numParams_1615_);
lean_dec(v_us_1600_);
v___x_1673_ = lean_box(0);
v___x_1674_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1673_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
v_a_1675_ = lean_ctor_get(v___x_1674_, 0);
v_isSharedCheck_1682_ = !lean_is_exclusive(v___x_1674_);
if (v_isSharedCheck_1682_ == 0)
{
v___x_1677_ = v___x_1674_;
v_isShared_1678_ = v_isSharedCheck_1682_;
goto v_resetjp_1676_;
}
else
{
lean_inc(v_a_1675_);
lean_dec(v___x_1674_);
v___x_1677_ = lean_box(0);
v_isShared_1678_ = v_isSharedCheck_1682_;
goto v_resetjp_1676_;
}
v_resetjp_1676_:
{
lean_object* v___x_1680_; 
if (v_isShared_1678_ == 0)
{
v___x_1680_ = v___x_1677_;
goto v_reusejp_1679_;
}
else
{
lean_object* v_reuseFailAlloc_1681_; 
v_reuseFailAlloc_1681_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1681_, 0, v_a_1675_);
v___x_1680_ = v_reuseFailAlloc_1681_;
goto v_reusejp_1679_;
}
v_reusejp_1679_:
{
return v___x_1680_;
}
}
}
else
{
v___y_1657_ = v_a_1589_;
v___y_1658_ = v_a_1590_;
v___y_1659_ = v_a_1591_;
v___y_1660_ = v_a_1592_;
goto v___jp_1656_;
}
v___jp_1621_:
{
lean_object* v_toConstantVal_1626_; lean_object* v_name_1627_; lean_object* v_nargs_1628_; lean_object* v_dummy_1629_; lean_object* v___x_1630_; lean_object* v___x_1631_; lean_object* v___x_1632_; lean_object* v___x_1633_; lean_object* v___x_1634_; lean_object* v___x_1635_; lean_object* v___x_1636_; lean_object* v___x_1637_; lean_object* v___x_1638_; 
v_toConstantVal_1626_ = lean_ctor_get(v_val_1620_, 0);
lean_inc_ref(v_toConstantVal_1626_);
lean_dec_ref(v_val_1620_);
v_name_1627_ = lean_ctor_get(v_toConstantVal_1626_, 0);
lean_inc(v_name_1627_);
lean_dec_ref(v_toConstantVal_1626_);
v_nargs_1628_ = l_Lean_Expr_getAppNumArgs(v_a_1597_);
v_dummy_1629_ = lean_obj_once(&l_Lean_Meta_inferProjType___closed__0, &l_Lean_Meta_inferProjType___closed__0_once, _init_l_Lean_Meta_inferProjType___closed__0);
lean_inc(v_nargs_1628_);
v___x_1630_ = lean_mk_array(v_nargs_1628_, v_dummy_1629_);
v___x_1631_ = lean_unsigned_to_nat(1u);
v___x_1632_ = lean_nat_sub(v_nargs_1628_, v___x_1631_);
lean_dec(v_nargs_1628_);
lean_inc(v_a_1597_);
v___x_1633_ = l___private_Lean_Expr_0__Lean_Expr_getAppArgsAux(v_a_1597_, v___x_1630_, v___x_1632_);
v___x_1634_ = l_Lean_mkConst(v_name_1627_, v_us_1600_);
v___x_1635_ = lean_unsigned_to_nat(0u);
v___x_1636_ = l_Array_toSubarray___redArg(v___x_1633_, v___x_1635_, v_numParams_1615_);
v___x_1637_ = l_Subarray_copy___redArg(v___x_1636_);
v___x_1638_ = l_Lean_Meta_inferAppType(v___x_1634_, v___x_1637_, v___y_1622_, v___y_1623_, v___y_1624_, v___y_1625_);
lean_dec_ref(v___x_1637_);
if (lean_obj_tag(v___x_1638_) == 0)
{
lean_object* v_a_1639_; lean_object* v___x_1640_; 
v_a_1639_ = lean_ctor_get(v___x_1638_, 0);
lean_inc(v_a_1639_);
lean_dec_ref_known(v___x_1638_, 1);
lean_inc(v_a_1597_);
lean_inc_ref(v_e_1588_);
lean_inc(v_structName_1586_);
lean_inc(v_idx_1587_);
v___x_1640_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg(v_idx_1587_, v_structName_1586_, v_e_1588_, v_idx_1587_, v_a_1597_, v___x_1635_, v_a_1639_, v___y_1622_, v___y_1623_, v___y_1624_, v___y_1625_);
if (lean_obj_tag(v___x_1640_) == 0)
{
lean_object* v_a_1641_; lean_object* v___x_1642_; 
v_a_1641_ = lean_ctor_get(v___x_1640_, 0);
lean_inc(v_a_1641_);
lean_dec_ref_known(v___x_1640_, 1);
lean_inc(v___y_1625_);
lean_inc_ref(v___y_1624_);
lean_inc(v___y_1623_);
lean_inc_ref(v___y_1622_);
v___x_1642_ = lean_whnf(v_a_1641_, v___y_1622_, v___y_1623_, v___y_1624_, v___y_1625_);
if (lean_obj_tag(v___x_1642_) == 0)
{
lean_object* v_a_1643_; lean_object* v___x_1645_; uint8_t v_isShared_1646_; uint8_t v_isSharedCheck_1655_; 
v_a_1643_ = lean_ctor_get(v___x_1642_, 0);
v_isSharedCheck_1655_ = !lean_is_exclusive(v___x_1642_);
if (v_isSharedCheck_1655_ == 0)
{
v___x_1645_ = v___x_1642_;
v_isShared_1646_ = v_isSharedCheck_1655_;
goto v_resetjp_1644_;
}
else
{
lean_inc(v_a_1643_);
lean_dec(v___x_1642_);
v___x_1645_ = lean_box(0);
v_isShared_1646_ = v_isSharedCheck_1655_;
goto v_resetjp_1644_;
}
v_resetjp_1644_:
{
if (lean_obj_tag(v_a_1643_) == 7)
{
lean_object* v_binderType_1647_; lean_object* v___x_1648_; lean_object* v___x_1649_; lean_object* v___x_1651_; 
lean_dec(v_a_1597_);
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
v_binderType_1647_ = lean_ctor_get(v_a_1643_, 1);
lean_inc_ref(v_binderType_1647_);
lean_dec_ref_known(v_a_1643_, 3);
v___x_1648_ = lean_expr_consume_type_annotations(v_binderType_1647_);
v___x_1649_ = l_Lean_Expr_dropInferredUniqueMarks(v___x_1648_);
lean_dec_ref(v___x_1648_);
if (v_isShared_1646_ == 0)
{
lean_ctor_set(v___x_1645_, 0, v___x_1649_);
v___x_1651_ = v___x_1645_;
goto v_reusejp_1650_;
}
else
{
lean_object* v_reuseFailAlloc_1652_; 
v_reuseFailAlloc_1652_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1652_, 0, v___x_1649_);
v___x_1651_ = v_reuseFailAlloc_1652_;
goto v_reusejp_1650_;
}
v_reusejp_1650_:
{
return v___x_1651_;
}
}
else
{
lean_object* v___x_1653_; lean_object* v___x_1654_; 
lean_del_object(v___x_1645_);
lean_dec(v_a_1643_);
v___x_1653_ = lean_box(0);
v___x_1654_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1653_, v___y_1622_, v___y_1623_, v___y_1624_, v___y_1625_);
return v___x_1654_;
}
}
}
else
{
lean_dec(v_a_1597_);
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
return v___x_1642_;
}
}
else
{
lean_dec(v_a_1597_);
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
return v___x_1640_;
}
}
else
{
lean_dec(v_a_1597_);
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
return v___x_1638_;
}
}
v___jp_1656_:
{
if (v_hasProjections_1616_ == 0)
{
lean_object* v___x_1661_; lean_object* v___x_1662_; lean_object* v_a_1663_; lean_object* v___x_1665_; uint8_t v_isShared_1666_; uint8_t v_isSharedCheck_1670_; 
lean_dec_ref(v_val_1620_);
lean_dec(v_numParams_1615_);
lean_dec(v_us_1600_);
v___x_1661_ = lean_box(0);
v___x_1662_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1661_, v___y_1657_, v___y_1658_, v___y_1659_, v___y_1660_);
v_a_1663_ = lean_ctor_get(v___x_1662_, 0);
v_isSharedCheck_1670_ = !lean_is_exclusive(v___x_1662_);
if (v_isSharedCheck_1670_ == 0)
{
v___x_1665_ = v___x_1662_;
v_isShared_1666_ = v_isSharedCheck_1670_;
goto v_resetjp_1664_;
}
else
{
lean_inc(v_a_1663_);
lean_dec(v___x_1662_);
v___x_1665_ = lean_box(0);
v_isShared_1666_ = v_isSharedCheck_1670_;
goto v_resetjp_1664_;
}
v_resetjp_1664_:
{
lean_object* v___x_1668_; 
if (v_isShared_1666_ == 0)
{
v___x_1668_ = v___x_1665_;
goto v_reusejp_1667_;
}
else
{
lean_object* v_reuseFailAlloc_1669_; 
v_reuseFailAlloc_1669_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1669_, 0, v_a_1663_);
v___x_1668_ = v_reuseFailAlloc_1669_;
goto v_reusejp_1667_;
}
v_reusejp_1667_:
{
return v___x_1668_;
}
}
}
else
{
v___y_1622_ = v___y_1657_;
v___y_1623_ = v___y_1658_;
v___y_1624_ = v___y_1659_;
v___y_1625_ = v___y_1660_;
goto v___jp_1621_;
}
}
}
else
{
lean_object* v___x_1683_; lean_object* v___x_1684_; 
lean_dec(v_a_1619_);
lean_dec(v_numParams_1615_);
lean_dec_ref(v_toConstantVal_1614_);
lean_dec(v_us_1600_);
v___x_1683_ = lean_box(0);
v___x_1684_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1683_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
return v___x_1684_;
}
}
else
{
lean_object* v_a_1685_; lean_object* v___x_1687_; uint8_t v_isShared_1688_; uint8_t v_isSharedCheck_1692_; 
lean_dec(v_numParams_1615_);
lean_dec_ref(v_toConstantVal_1614_);
lean_dec(v_us_1600_);
lean_dec(v_a_1597_);
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
v_a_1685_ = lean_ctor_get(v___x_1618_, 0);
v_isSharedCheck_1692_ = !lean_is_exclusive(v___x_1618_);
if (v_isSharedCheck_1692_ == 0)
{
v___x_1687_ = v___x_1618_;
v_isShared_1688_ = v_isSharedCheck_1692_;
goto v_resetjp_1686_;
}
else
{
lean_inc(v_a_1685_);
lean_dec(v___x_1618_);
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
lean_dec_ref_known(v_ctors_1612_, 2);
lean_dec_ref(v_val_1611_);
lean_dec(v_us_1600_);
goto v___jp_1602_;
}
}
else
{
lean_dec(v_ctors_1612_);
lean_dec_ref(v_val_1611_);
lean_dec(v_us_1600_);
goto v___jp_1602_;
}
}
else
{
lean_object* v___x_1693_; lean_object* v___x_1694_; 
lean_dec(v_val_1610_);
lean_dec(v_us_1600_);
v___x_1693_ = lean_box(0);
v___x_1694_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1693_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
return v___x_1694_;
}
}
v___jp_1602_:
{
lean_object* v___x_1603_; lean_object* v___x_1604_; 
v___x_1603_ = lean_box(0);
v___x_1604_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1603_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
return v___x_1604_;
}
}
else
{
lean_object* v___x_1695_; lean_object* v___x_1696_; 
lean_dec_ref(v___x_1598_);
v___x_1695_ = lean_box(0);
v___x_1696_ = l_Lean_Meta_inferProjType___lam__0(v_structName_1586_, v_idx_1587_, v_e_1588_, v_a_1597_, lean_box(0), v___x_1695_, v_a_1589_, v_a_1590_, v_a_1591_, v_a_1592_);
return v___x_1696_;
}
}
else
{
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
return v___x_1596_;
}
}
else
{
lean_dec_ref(v_e_1588_);
lean_dec(v_idx_1587_);
lean_dec(v_structName_1586_);
return v___x_1594_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferProjType___boxed(lean_object* v_structName_1697_, lean_object* v_idx_1698_, lean_object* v_e_1699_, lean_object* v_a_1700_, lean_object* v_a_1701_, lean_object* v_a_1702_, lean_object* v_a_1703_, lean_object* v_a_1704_){
_start:
{
lean_object* v_res_1705_; 
v_res_1705_ = l_Lean_Meta_inferProjType(v_structName_1697_, v_idx_1698_, v_e_1699_, v_a_1700_, v_a_1701_, v_a_1702_, v_a_1703_);
lean_dec(v_a_1703_);
lean_dec_ref(v_a_1702_);
lean_dec(v_a_1701_);
lean_dec_ref(v_a_1700_);
return v_res_1705_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1(lean_object* v_upperBound_1706_, lean_object* v_structName_1707_, lean_object* v_e_1708_, lean_object* v_idx_1709_, lean_object* v_a_1710_, lean_object* v_inst_1711_, lean_object* v_R_1712_, lean_object* v_a_1713_, lean_object* v_b_1714_, lean_object* v_c_1715_, lean_object* v___y_1716_, lean_object* v___y_1717_, lean_object* v___y_1718_, lean_object* v___y_1719_){
_start:
{
lean_object* v___x_1721_; 
v___x_1721_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___redArg(v_upperBound_1706_, v_structName_1707_, v_e_1708_, v_idx_1709_, v_a_1710_, v_a_1713_, v_b_1714_, v___y_1716_, v___y_1717_, v___y_1718_, v___y_1719_);
return v___x_1721_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1___boxed(lean_object* v_upperBound_1722_, lean_object* v_structName_1723_, lean_object* v_e_1724_, lean_object* v_idx_1725_, lean_object* v_a_1726_, lean_object* v_inst_1727_, lean_object* v_R_1728_, lean_object* v_a_1729_, lean_object* v_b_1730_, lean_object* v_c_1731_, lean_object* v___y_1732_, lean_object* v___y_1733_, lean_object* v___y_1734_, lean_object* v___y_1735_, lean_object* v___y_1736_){
_start:
{
lean_object* v_res_1737_; 
v_res_1737_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1(v_upperBound_1722_, v_structName_1723_, v_e_1724_, v_idx_1725_, v_a_1726_, v_inst_1727_, v_R_1728_, v_a_1729_, v_b_1730_, v_c_1731_, v___y_1732_, v___y_1733_, v___y_1734_, v___y_1735_);
lean_dec(v___y_1735_);
lean_dec_ref(v___y_1734_);
lean_dec(v___y_1733_);
lean_dec_ref(v___y_1732_);
lean_dec(v_upperBound_1722_);
return v_res_1737_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1(lean_object* v_upperBound_1738_, lean_object* v_structName_1739_, lean_object* v_e_1740_, lean_object* v_idx_1741_, lean_object* v_a_1742_, lean_object* v_inst_1743_, lean_object* v_R_1744_, lean_object* v_a_1745_, lean_object* v_b_1746_, lean_object* v_c_1747_, lean_object* v___y_1748_, lean_object* v___y_1749_, lean_object* v___y_1750_, lean_object* v___y_1751_){
_start:
{
lean_object* v___x_1753_; 
v___x_1753_ = l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___redArg(v_upperBound_1738_, v_structName_1739_, v_e_1740_, v_idx_1741_, v_a_1742_, v_a_1745_, v_b_1746_, v___y_1748_, v___y_1749_, v___y_1750_, v___y_1751_);
return v___x_1753_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1___boxed(lean_object* v_upperBound_1754_, lean_object* v_structName_1755_, lean_object* v_e_1756_, lean_object* v_idx_1757_, lean_object* v_a_1758_, lean_object* v_inst_1759_, lean_object* v_R_1760_, lean_object* v_a_1761_, lean_object* v_b_1762_, lean_object* v_c_1763_, lean_object* v___y_1764_, lean_object* v___y_1765_, lean_object* v___y_1766_, lean_object* v___y_1767_, lean_object* v___y_1768_){
_start:
{
lean_object* v_res_1769_; 
v_res_1769_ = l_WellFounded_opaqueFix_u2083___at___00WellFounded_opaqueFix_u2083___at___00Lean_Meta_inferProjType_spec__1_spec__1(v_upperBound_1754_, v_structName_1755_, v_e_1756_, v_idx_1757_, v_a_1758_, v_inst_1759_, v_R_1760_, v_a_1761_, v_b_1762_, v_c_1763_, v___y_1764_, v___y_1765_, v___y_1766_, v___y_1767_);
lean_dec(v___y_1767_);
lean_dec_ref(v___y_1766_);
lean_dec(v___y_1765_);
lean_dec_ref(v___y_1764_);
lean_dec(v_upperBound_1754_);
return v_res_1769_;
}
}
static lean_object* _init_l_Lean_Meta_throwTypeExpected___redArg___closed__1(void){
_start:
{
lean_object* v___x_1771_; lean_object* v___x_1772_; 
v___x_1771_ = ((lean_object*)(l_Lean_Meta_throwTypeExpected___redArg___closed__0));
v___x_1772_ = l_Lean_stringToMessageData(v___x_1771_);
return v___x_1772_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___redArg(lean_object* v_type_1773_, lean_object* v_a_1774_, lean_object* v_a_1775_, lean_object* v_a_1776_, lean_object* v_a_1777_){
_start:
{
lean_object* v___x_1779_; lean_object* v___x_1780_; lean_object* v___x_1781_; lean_object* v___x_1782_; 
v___x_1779_ = lean_obj_once(&l_Lean_Meta_throwTypeExpected___redArg___closed__1, &l_Lean_Meta_throwTypeExpected___redArg___closed__1_once, _init_l_Lean_Meta_throwTypeExpected___redArg___closed__1);
v___x_1780_ = l_Lean_indentExpr(v_type_1773_);
v___x_1781_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_1781_, 0, v___x_1779_);
lean_ctor_set(v___x_1781_, 1, v___x_1780_);
v___x_1782_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_1781_, v_a_1774_, v_a_1775_, v_a_1776_, v_a_1777_);
return v___x_1782_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___redArg___boxed(lean_object* v_type_1783_, lean_object* v_a_1784_, lean_object* v_a_1785_, lean_object* v_a_1786_, lean_object* v_a_1787_, lean_object* v_a_1788_){
_start:
{
lean_object* v_res_1789_; 
v_res_1789_ = l_Lean_Meta_throwTypeExpected___redArg(v_type_1783_, v_a_1784_, v_a_1785_, v_a_1786_, v_a_1787_);
lean_dec(v_a_1787_);
lean_dec_ref(v_a_1786_);
lean_dec(v_a_1785_);
lean_dec_ref(v_a_1784_);
return v_res_1789_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected(lean_object* v_00_u03b1_1790_, lean_object* v_type_1791_, lean_object* v_a_1792_, lean_object* v_a_1793_, lean_object* v_a_1794_, lean_object* v_a_1795_){
_start:
{
lean_object* v___x_1797_; 
v___x_1797_ = l_Lean_Meta_throwTypeExpected___redArg(v_type_1791_, v_a_1792_, v_a_1793_, v_a_1794_, v_a_1795_);
return v___x_1797_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwTypeExpected___boxed(lean_object* v_00_u03b1_1798_, lean_object* v_type_1799_, lean_object* v_a_1800_, lean_object* v_a_1801_, lean_object* v_a_1802_, lean_object* v_a_1803_, lean_object* v_a_1804_){
_start:
{
lean_object* v_res_1805_; 
v_res_1805_ = l_Lean_Meta_throwTypeExpected(v_00_u03b1_1798_, v_type_1799_, v_a_1800_, v_a_1801_, v_a_1802_, v_a_1803_);
lean_dec(v_a_1803_);
lean_dec_ref(v_a_1802_);
lean_dec(v_a_1801_);
lean_dec_ref(v_a_1800_);
return v_res_1805_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3___redArg(lean_object* v_x_1806_, lean_object* v_x_1807_, lean_object* v_x_1808_, lean_object* v_x_1809_){
_start:
{
lean_object* v_ks_1810_; lean_object* v_vs_1811_; lean_object* v___x_1813_; uint8_t v_isShared_1814_; uint8_t v_isSharedCheck_1835_; 
v_ks_1810_ = lean_ctor_get(v_x_1806_, 0);
v_vs_1811_ = lean_ctor_get(v_x_1806_, 1);
v_isSharedCheck_1835_ = !lean_is_exclusive(v_x_1806_);
if (v_isSharedCheck_1835_ == 0)
{
v___x_1813_ = v_x_1806_;
v_isShared_1814_ = v_isSharedCheck_1835_;
goto v_resetjp_1812_;
}
else
{
lean_inc(v_vs_1811_);
lean_inc(v_ks_1810_);
lean_dec(v_x_1806_);
v___x_1813_ = lean_box(0);
v_isShared_1814_ = v_isSharedCheck_1835_;
goto v_resetjp_1812_;
}
v_resetjp_1812_:
{
lean_object* v___x_1815_; uint8_t v___x_1816_; 
v___x_1815_ = lean_array_get_size(v_ks_1810_);
v___x_1816_ = lean_nat_dec_lt(v_x_1807_, v___x_1815_);
if (v___x_1816_ == 0)
{
lean_object* v___x_1817_; lean_object* v___x_1818_; lean_object* v___x_1820_; 
lean_dec(v_x_1807_);
v___x_1817_ = lean_array_push(v_ks_1810_, v_x_1808_);
v___x_1818_ = lean_array_push(v_vs_1811_, v_x_1809_);
if (v_isShared_1814_ == 0)
{
lean_ctor_set(v___x_1813_, 1, v___x_1818_);
lean_ctor_set(v___x_1813_, 0, v___x_1817_);
v___x_1820_ = v___x_1813_;
goto v_reusejp_1819_;
}
else
{
lean_object* v_reuseFailAlloc_1821_; 
v_reuseFailAlloc_1821_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1821_, 0, v___x_1817_);
lean_ctor_set(v_reuseFailAlloc_1821_, 1, v___x_1818_);
v___x_1820_ = v_reuseFailAlloc_1821_;
goto v_reusejp_1819_;
}
v_reusejp_1819_:
{
return v___x_1820_;
}
}
else
{
lean_object* v_k_x27_1822_; uint8_t v___x_1823_; 
v_k_x27_1822_ = lean_array_fget_borrowed(v_ks_1810_, v_x_1807_);
v___x_1823_ = l_Lean_instBEqMVarId_beq(v_x_1808_, v_k_x27_1822_);
if (v___x_1823_ == 0)
{
lean_object* v___x_1825_; 
if (v_isShared_1814_ == 0)
{
v___x_1825_ = v___x_1813_;
goto v_reusejp_1824_;
}
else
{
lean_object* v_reuseFailAlloc_1829_; 
v_reuseFailAlloc_1829_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1829_, 0, v_ks_1810_);
lean_ctor_set(v_reuseFailAlloc_1829_, 1, v_vs_1811_);
v___x_1825_ = v_reuseFailAlloc_1829_;
goto v_reusejp_1824_;
}
v_reusejp_1824_:
{
lean_object* v___x_1826_; lean_object* v___x_1827_; 
v___x_1826_ = lean_unsigned_to_nat(1u);
v___x_1827_ = lean_nat_add(v_x_1807_, v___x_1826_);
lean_dec(v_x_1807_);
v_x_1806_ = v___x_1825_;
v_x_1807_ = v___x_1827_;
goto _start;
}
}
else
{
lean_object* v___x_1830_; lean_object* v___x_1831_; lean_object* v___x_1833_; 
v___x_1830_ = lean_array_fset(v_ks_1810_, v_x_1807_, v_x_1808_);
v___x_1831_ = lean_array_fset(v_vs_1811_, v_x_1807_, v_x_1809_);
lean_dec(v_x_1807_);
if (v_isShared_1814_ == 0)
{
lean_ctor_set(v___x_1813_, 1, v___x_1831_);
lean_ctor_set(v___x_1813_, 0, v___x_1830_);
v___x_1833_ = v___x_1813_;
goto v_reusejp_1832_;
}
else
{
lean_object* v_reuseFailAlloc_1834_; 
v_reuseFailAlloc_1834_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1834_, 0, v___x_1830_);
lean_ctor_set(v_reuseFailAlloc_1834_, 1, v___x_1831_);
v___x_1833_ = v_reuseFailAlloc_1834_;
goto v_reusejp_1832_;
}
v_reusejp_1832_:
{
return v___x_1833_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2___redArg(lean_object* v_n_1836_, lean_object* v_k_1837_, lean_object* v_v_1838_){
_start:
{
lean_object* v___x_1839_; lean_object* v___x_1840_; 
v___x_1839_ = lean_unsigned_to_nat(0u);
v___x_1840_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3___redArg(v_n_1836_, v___x_1839_, v_k_1837_, v_v_1838_);
return v___x_1840_;
}
}
static lean_object* _init_l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0(void){
_start:
{
lean_object* v___x_1841_; 
v___x_1841_ = l_Lean_PersistentHashMap_mkEmptyEntries___redArg();
return v___x_1841_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(lean_object* v_x_1842_, size_t v_x_1843_, size_t v_x_1844_, lean_object* v_x_1845_, lean_object* v_x_1846_){
_start:
{
if (lean_obj_tag(v_x_1842_) == 0)
{
lean_object* v_es_1847_; size_t v___x_1848_; size_t v___x_1849_; lean_object* v_j_1850_; lean_object* v___x_1851_; uint8_t v___x_1852_; 
v_es_1847_ = lean_ctor_get(v_x_1842_, 0);
v___x_1848_ = ((size_t)31ULL);
v___x_1849_ = lean_usize_land(v_x_1843_, v___x_1848_);
v_j_1850_ = lean_usize_to_nat(v___x_1849_);
v___x_1851_ = lean_array_get_size(v_es_1847_);
v___x_1852_ = lean_nat_dec_lt(v_j_1850_, v___x_1851_);
if (v___x_1852_ == 0)
{
lean_dec(v_j_1850_);
lean_dec(v_x_1846_);
lean_dec(v_x_1845_);
return v_x_1842_;
}
else
{
lean_object* v___x_1854_; uint8_t v_isShared_1855_; uint8_t v_isSharedCheck_1891_; 
lean_inc_ref(v_es_1847_);
v_isSharedCheck_1891_ = !lean_is_exclusive(v_x_1842_);
if (v_isSharedCheck_1891_ == 0)
{
lean_object* v_unused_1892_; 
v_unused_1892_ = lean_ctor_get(v_x_1842_, 0);
lean_dec(v_unused_1892_);
v___x_1854_ = v_x_1842_;
v_isShared_1855_ = v_isSharedCheck_1891_;
goto v_resetjp_1853_;
}
else
{
lean_dec(v_x_1842_);
v___x_1854_ = lean_box(0);
v_isShared_1855_ = v_isSharedCheck_1891_;
goto v_resetjp_1853_;
}
v_resetjp_1853_:
{
lean_object* v_v_1856_; lean_object* v___x_1857_; lean_object* v_xs_x27_1858_; lean_object* v___y_1860_; 
v_v_1856_ = lean_array_fget(v_es_1847_, v_j_1850_);
v___x_1857_ = lean_box(0);
v_xs_x27_1858_ = lean_array_fset(v_es_1847_, v_j_1850_, v___x_1857_);
switch(lean_obj_tag(v_v_1856_))
{
case 0:
{
lean_object* v_key_1865_; lean_object* v_val_1866_; lean_object* v___x_1868_; uint8_t v_isShared_1869_; uint8_t v_isSharedCheck_1876_; 
v_key_1865_ = lean_ctor_get(v_v_1856_, 0);
v_val_1866_ = lean_ctor_get(v_v_1856_, 1);
v_isSharedCheck_1876_ = !lean_is_exclusive(v_v_1856_);
if (v_isSharedCheck_1876_ == 0)
{
v___x_1868_ = v_v_1856_;
v_isShared_1869_ = v_isSharedCheck_1876_;
goto v_resetjp_1867_;
}
else
{
lean_inc(v_val_1866_);
lean_inc(v_key_1865_);
lean_dec(v_v_1856_);
v___x_1868_ = lean_box(0);
v_isShared_1869_ = v_isSharedCheck_1876_;
goto v_resetjp_1867_;
}
v_resetjp_1867_:
{
uint8_t v___x_1870_; 
v___x_1870_ = l_Lean_instBEqMVarId_beq(v_x_1845_, v_key_1865_);
if (v___x_1870_ == 0)
{
lean_object* v___x_1871_; lean_object* v___x_1872_; 
lean_del_object(v___x_1868_);
v___x_1871_ = l_Lean_PersistentHashMap_mkCollisionNode___redArg(v_key_1865_, v_val_1866_, v_x_1845_, v_x_1846_);
v___x_1872_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_1872_, 0, v___x_1871_);
v___y_1860_ = v___x_1872_;
goto v___jp_1859_;
}
else
{
lean_object* v___x_1874_; 
lean_dec(v_val_1866_);
lean_dec(v_key_1865_);
if (v_isShared_1869_ == 0)
{
lean_ctor_set(v___x_1868_, 1, v_x_1846_);
lean_ctor_set(v___x_1868_, 0, v_x_1845_);
v___x_1874_ = v___x_1868_;
goto v_reusejp_1873_;
}
else
{
lean_object* v_reuseFailAlloc_1875_; 
v_reuseFailAlloc_1875_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1875_, 0, v_x_1845_);
lean_ctor_set(v_reuseFailAlloc_1875_, 1, v_x_1846_);
v___x_1874_ = v_reuseFailAlloc_1875_;
goto v_reusejp_1873_;
}
v_reusejp_1873_:
{
v___y_1860_ = v___x_1874_;
goto v___jp_1859_;
}
}
}
}
case 1:
{
lean_object* v_node_1877_; lean_object* v___x_1879_; uint8_t v_isShared_1880_; uint8_t v_isSharedCheck_1889_; 
v_node_1877_ = lean_ctor_get(v_v_1856_, 0);
v_isSharedCheck_1889_ = !lean_is_exclusive(v_v_1856_);
if (v_isSharedCheck_1889_ == 0)
{
v___x_1879_ = v_v_1856_;
v_isShared_1880_ = v_isSharedCheck_1889_;
goto v_resetjp_1878_;
}
else
{
lean_inc(v_node_1877_);
lean_dec(v_v_1856_);
v___x_1879_ = lean_box(0);
v_isShared_1880_ = v_isSharedCheck_1889_;
goto v_resetjp_1878_;
}
v_resetjp_1878_:
{
size_t v___x_1881_; size_t v___x_1882_; size_t v___x_1883_; size_t v___x_1884_; lean_object* v___x_1885_; lean_object* v___x_1887_; 
v___x_1881_ = ((size_t)5ULL);
v___x_1882_ = lean_usize_shift_right(v_x_1843_, v___x_1881_);
v___x_1883_ = ((size_t)1ULL);
v___x_1884_ = lean_usize_add(v_x_1844_, v___x_1883_);
v___x_1885_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(v_node_1877_, v___x_1882_, v___x_1884_, v_x_1845_, v_x_1846_);
if (v_isShared_1880_ == 0)
{
lean_ctor_set(v___x_1879_, 0, v___x_1885_);
v___x_1887_ = v___x_1879_;
goto v_reusejp_1886_;
}
else
{
lean_object* v_reuseFailAlloc_1888_; 
v_reuseFailAlloc_1888_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1888_, 0, v___x_1885_);
v___x_1887_ = v_reuseFailAlloc_1888_;
goto v_reusejp_1886_;
}
v_reusejp_1886_:
{
v___y_1860_ = v___x_1887_;
goto v___jp_1859_;
}
}
}
default: 
{
lean_object* v___x_1890_; 
v___x_1890_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_1890_, 0, v_x_1845_);
lean_ctor_set(v___x_1890_, 1, v_x_1846_);
v___y_1860_ = v___x_1890_;
goto v___jp_1859_;
}
}
v___jp_1859_:
{
lean_object* v___x_1861_; lean_object* v___x_1863_; 
v___x_1861_ = lean_array_fset(v_xs_x27_1858_, v_j_1850_, v___y_1860_);
lean_dec(v_j_1850_);
if (v_isShared_1855_ == 0)
{
lean_ctor_set(v___x_1854_, 0, v___x_1861_);
v___x_1863_ = v___x_1854_;
goto v_reusejp_1862_;
}
else
{
lean_object* v_reuseFailAlloc_1864_; 
v_reuseFailAlloc_1864_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_1864_, 0, v___x_1861_);
v___x_1863_ = v_reuseFailAlloc_1864_;
goto v_reusejp_1862_;
}
v_reusejp_1862_:
{
return v___x_1863_;
}
}
}
}
}
else
{
lean_object* v_ks_1893_; lean_object* v_vs_1894_; lean_object* v___x_1896_; uint8_t v_isShared_1897_; uint8_t v_isSharedCheck_1912_; 
v_ks_1893_ = lean_ctor_get(v_x_1842_, 0);
v_vs_1894_ = lean_ctor_get(v_x_1842_, 1);
v_isSharedCheck_1912_ = !lean_is_exclusive(v_x_1842_);
if (v_isSharedCheck_1912_ == 0)
{
v___x_1896_ = v_x_1842_;
v_isShared_1897_ = v_isSharedCheck_1912_;
goto v_resetjp_1895_;
}
else
{
lean_inc(v_vs_1894_);
lean_inc(v_ks_1893_);
lean_dec(v_x_1842_);
v___x_1896_ = lean_box(0);
v_isShared_1897_ = v_isSharedCheck_1912_;
goto v_resetjp_1895_;
}
v_resetjp_1895_:
{
lean_object* v___x_1899_; 
if (v_isShared_1897_ == 0)
{
v___x_1899_ = v___x_1896_;
goto v_reusejp_1898_;
}
else
{
lean_object* v_reuseFailAlloc_1911_; 
v_reuseFailAlloc_1911_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_1911_, 0, v_ks_1893_);
lean_ctor_set(v_reuseFailAlloc_1911_, 1, v_vs_1894_);
v___x_1899_ = v_reuseFailAlloc_1911_;
goto v_reusejp_1898_;
}
v_reusejp_1898_:
{
lean_object* v_newNode_1900_; size_t v___x_1901_; uint8_t v___x_1902_; 
v_newNode_1900_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2___redArg(v___x_1899_, v_x_1845_, v_x_1846_);
v___x_1901_ = ((size_t)7ULL);
v___x_1902_ = lean_usize_dec_le(v___x_1901_, v_x_1844_);
if (v___x_1902_ == 0)
{
lean_object* v___x_1903_; lean_object* v___x_1904_; uint8_t v___x_1905_; 
v___x_1903_ = l_Lean_PersistentHashMap_getCollisionNodeSize___redArg(v_newNode_1900_);
v___x_1904_ = lean_unsigned_to_nat(4u);
v___x_1905_ = lean_nat_dec_lt(v___x_1903_, v___x_1904_);
lean_dec(v___x_1903_);
if (v___x_1905_ == 0)
{
lean_object* v_ks_1906_; lean_object* v_vs_1907_; lean_object* v___x_1908_; lean_object* v___x_1909_; lean_object* v___x_1910_; 
v_ks_1906_ = lean_ctor_get(v_newNode_1900_, 0);
lean_inc_ref(v_ks_1906_);
v_vs_1907_ = lean_ctor_get(v_newNode_1900_, 1);
lean_inc_ref(v_vs_1907_);
lean_dec_ref(v_newNode_1900_);
v___x_1908_ = lean_unsigned_to_nat(0u);
v___x_1909_ = lean_obj_once(&l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0, &l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0_once, _init_l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0);
v___x_1910_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg(v_x_1844_, v_ks_1906_, v_vs_1907_, v___x_1908_, v___x_1909_);
lean_dec_ref(v_vs_1907_);
lean_dec_ref(v_ks_1906_);
return v___x_1910_;
}
else
{
return v_newNode_1900_;
}
}
else
{
return v_newNode_1900_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg(size_t v_depth_1913_, lean_object* v_keys_1914_, lean_object* v_vals_1915_, lean_object* v_i_1916_, lean_object* v_entries_1917_){
_start:
{
lean_object* v___x_1918_; uint8_t v___x_1919_; 
v___x_1918_ = lean_array_get_size(v_keys_1914_);
v___x_1919_ = lean_nat_dec_lt(v_i_1916_, v___x_1918_);
if (v___x_1919_ == 0)
{
lean_dec(v_i_1916_);
return v_entries_1917_;
}
else
{
lean_object* v_k_1920_; lean_object* v_v_1921_; uint64_t v___x_1922_; size_t v_h_1923_; size_t v___x_1924_; lean_object* v___x_1925_; size_t v___x_1926_; size_t v___x_1927_; size_t v___x_1928_; size_t v_h_1929_; lean_object* v___x_1930_; lean_object* v___x_1931_; 
v_k_1920_ = lean_array_fget_borrowed(v_keys_1914_, v_i_1916_);
v_v_1921_ = lean_array_fget_borrowed(v_vals_1915_, v_i_1916_);
v___x_1922_ = l_Lean_instHashableMVarId_hash(v_k_1920_);
v_h_1923_ = lean_uint64_to_usize(v___x_1922_);
v___x_1924_ = ((size_t)5ULL);
v___x_1925_ = lean_unsigned_to_nat(1u);
v___x_1926_ = ((size_t)1ULL);
v___x_1927_ = lean_usize_sub(v_depth_1913_, v___x_1926_);
v___x_1928_ = lean_usize_mul(v___x_1924_, v___x_1927_);
v_h_1929_ = lean_usize_shift_right(v_h_1923_, v___x_1928_);
v___x_1930_ = lean_nat_add(v_i_1916_, v___x_1925_);
lean_dec(v_i_1916_);
lean_inc(v_v_1921_);
lean_inc(v_k_1920_);
v___x_1931_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(v_entries_1917_, v_h_1929_, v_depth_1913_, v_k_1920_, v_v_1921_);
v_i_1916_ = v___x_1930_;
v_entries_1917_ = v___x_1931_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg___boxed(lean_object* v_depth_1933_, lean_object* v_keys_1934_, lean_object* v_vals_1935_, lean_object* v_i_1936_, lean_object* v_entries_1937_){
_start:
{
size_t v_depth_boxed_1938_; lean_object* v_res_1939_; 
v_depth_boxed_1938_ = lean_unbox_usize(v_depth_1933_);
lean_dec(v_depth_1933_);
v_res_1939_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg(v_depth_boxed_1938_, v_keys_1934_, v_vals_1935_, v_i_1936_, v_entries_1937_);
lean_dec_ref(v_vals_1935_);
lean_dec_ref(v_keys_1934_);
return v_res_1939_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___boxed(lean_object* v_x_1940_, lean_object* v_x_1941_, lean_object* v_x_1942_, lean_object* v_x_1943_, lean_object* v_x_1944_){
_start:
{
size_t v_x_1151__boxed_1945_; size_t v_x_1152__boxed_1946_; lean_object* v_res_1947_; 
v_x_1151__boxed_1945_ = lean_unbox_usize(v_x_1941_);
lean_dec(v_x_1941_);
v_x_1152__boxed_1946_ = lean_unbox_usize(v_x_1942_);
lean_dec(v_x_1942_);
v_res_1947_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(v_x_1940_, v_x_1151__boxed_1945_, v_x_1152__boxed_1946_, v_x_1943_, v_x_1944_);
return v_res_1947_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0___redArg(lean_object* v_x_1948_, lean_object* v_x_1949_, lean_object* v_x_1950_){
_start:
{
uint64_t v___x_1951_; size_t v___x_1952_; size_t v___x_1953_; lean_object* v___x_1954_; 
v___x_1951_ = l_Lean_instHashableMVarId_hash(v_x_1949_);
v___x_1952_ = lean_uint64_to_usize(v___x_1951_);
v___x_1953_ = ((size_t)1ULL);
v___x_1954_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(v_x_1948_, v___x_1952_, v___x_1953_, v_x_1949_, v_x_1950_);
return v___x_1954_;
}
}
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg(lean_object* v_mvarId_1955_, lean_object* v_val_1956_, lean_object* v___y_1957_){
_start:
{
lean_object* v___x_1959_; lean_object* v_mctx_1960_; lean_object* v_cache_1961_; lean_object* v_zetaDeltaFVarIds_1962_; lean_object* v_postponed_1963_; lean_object* v_diag_1964_; lean_object* v___x_1966_; uint8_t v_isShared_1967_; uint8_t v_isSharedCheck_1993_; 
v___x_1959_ = lean_st_ref_take(v___y_1957_);
v_mctx_1960_ = lean_ctor_get(v___x_1959_, 0);
v_cache_1961_ = lean_ctor_get(v___x_1959_, 1);
v_zetaDeltaFVarIds_1962_ = lean_ctor_get(v___x_1959_, 2);
v_postponed_1963_ = lean_ctor_get(v___x_1959_, 3);
v_diag_1964_ = lean_ctor_get(v___x_1959_, 4);
v_isSharedCheck_1993_ = !lean_is_exclusive(v___x_1959_);
if (v_isSharedCheck_1993_ == 0)
{
v___x_1966_ = v___x_1959_;
v_isShared_1967_ = v_isSharedCheck_1993_;
goto v_resetjp_1965_;
}
else
{
lean_inc(v_diag_1964_);
lean_inc(v_postponed_1963_);
lean_inc(v_zetaDeltaFVarIds_1962_);
lean_inc(v_cache_1961_);
lean_inc(v_mctx_1960_);
lean_dec(v___x_1959_);
v___x_1966_ = lean_box(0);
v_isShared_1967_ = v_isSharedCheck_1993_;
goto v_resetjp_1965_;
}
v_resetjp_1965_:
{
lean_object* v_depth_1968_; lean_object* v_levelAssignDepth_1969_; lean_object* v_lmvarCounter_1970_; lean_object* v_mvarCounter_1971_; lean_object* v_lDecls_1972_; lean_object* v_decls_1973_; lean_object* v_userNames_1974_; lean_object* v_lAssignment_1975_; lean_object* v_eAssignment_1976_; lean_object* v_dAssignment_1977_; lean_object* v_instanceTypedMVars_1978_; lean_object* v___x_1980_; uint8_t v_isShared_1981_; uint8_t v_isSharedCheck_1992_; 
v_depth_1968_ = lean_ctor_get(v_mctx_1960_, 0);
v_levelAssignDepth_1969_ = lean_ctor_get(v_mctx_1960_, 1);
v_lmvarCounter_1970_ = lean_ctor_get(v_mctx_1960_, 2);
v_mvarCounter_1971_ = lean_ctor_get(v_mctx_1960_, 3);
v_lDecls_1972_ = lean_ctor_get(v_mctx_1960_, 4);
v_decls_1973_ = lean_ctor_get(v_mctx_1960_, 5);
v_userNames_1974_ = lean_ctor_get(v_mctx_1960_, 6);
v_lAssignment_1975_ = lean_ctor_get(v_mctx_1960_, 7);
v_eAssignment_1976_ = lean_ctor_get(v_mctx_1960_, 8);
v_dAssignment_1977_ = lean_ctor_get(v_mctx_1960_, 9);
v_instanceTypedMVars_1978_ = lean_ctor_get(v_mctx_1960_, 10);
v_isSharedCheck_1992_ = !lean_is_exclusive(v_mctx_1960_);
if (v_isSharedCheck_1992_ == 0)
{
v___x_1980_ = v_mctx_1960_;
v_isShared_1981_ = v_isSharedCheck_1992_;
goto v_resetjp_1979_;
}
else
{
lean_inc(v_instanceTypedMVars_1978_);
lean_inc(v_dAssignment_1977_);
lean_inc(v_eAssignment_1976_);
lean_inc(v_lAssignment_1975_);
lean_inc(v_userNames_1974_);
lean_inc(v_decls_1973_);
lean_inc(v_lDecls_1972_);
lean_inc(v_mvarCounter_1971_);
lean_inc(v_lmvarCounter_1970_);
lean_inc(v_levelAssignDepth_1969_);
lean_inc(v_depth_1968_);
lean_dec(v_mctx_1960_);
v___x_1980_ = lean_box(0);
v_isShared_1981_ = v_isSharedCheck_1992_;
goto v_resetjp_1979_;
}
v_resetjp_1979_:
{
lean_object* v___x_1982_; lean_object* v___x_1983_; lean_object* v___x_1985_; 
v___x_1982_ = lean_box(0);
v___x_1983_ = l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0___redArg(v_eAssignment_1976_, v_mvarId_1955_, v_val_1956_);
if (v_isShared_1981_ == 0)
{
lean_ctor_set(v___x_1980_, 8, v___x_1983_);
v___x_1985_ = v___x_1980_;
goto v_reusejp_1984_;
}
else
{
lean_object* v_reuseFailAlloc_1991_; 
v_reuseFailAlloc_1991_ = lean_alloc_ctor(0, 11, 0);
lean_ctor_set(v_reuseFailAlloc_1991_, 0, v_depth_1968_);
lean_ctor_set(v_reuseFailAlloc_1991_, 1, v_levelAssignDepth_1969_);
lean_ctor_set(v_reuseFailAlloc_1991_, 2, v_lmvarCounter_1970_);
lean_ctor_set(v_reuseFailAlloc_1991_, 3, v_mvarCounter_1971_);
lean_ctor_set(v_reuseFailAlloc_1991_, 4, v_lDecls_1972_);
lean_ctor_set(v_reuseFailAlloc_1991_, 5, v_decls_1973_);
lean_ctor_set(v_reuseFailAlloc_1991_, 6, v_userNames_1974_);
lean_ctor_set(v_reuseFailAlloc_1991_, 7, v_lAssignment_1975_);
lean_ctor_set(v_reuseFailAlloc_1991_, 8, v___x_1983_);
lean_ctor_set(v_reuseFailAlloc_1991_, 9, v_dAssignment_1977_);
lean_ctor_set(v_reuseFailAlloc_1991_, 10, v_instanceTypedMVars_1978_);
v___x_1985_ = v_reuseFailAlloc_1991_;
goto v_reusejp_1984_;
}
v_reusejp_1984_:
{
lean_object* v___x_1987_; 
if (v_isShared_1967_ == 0)
{
lean_ctor_set(v___x_1966_, 0, v___x_1985_);
v___x_1987_ = v___x_1966_;
goto v_reusejp_1986_;
}
else
{
lean_object* v_reuseFailAlloc_1990_; 
v_reuseFailAlloc_1990_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_1990_, 0, v___x_1985_);
lean_ctor_set(v_reuseFailAlloc_1990_, 1, v_cache_1961_);
lean_ctor_set(v_reuseFailAlloc_1990_, 2, v_zetaDeltaFVarIds_1962_);
lean_ctor_set(v_reuseFailAlloc_1990_, 3, v_postponed_1963_);
lean_ctor_set(v_reuseFailAlloc_1990_, 4, v_diag_1964_);
v___x_1987_ = v_reuseFailAlloc_1990_;
goto v_reusejp_1986_;
}
v_reusejp_1986_:
{
lean_object* v___x_1988_; lean_object* v___x_1989_; 
v___x_1988_ = lean_st_ref_put(v___y_1957_, v___x_1987_);
v___x_1989_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1989_, 0, v___x_1982_);
return v___x_1989_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg___boxed(lean_object* v_mvarId_1994_, lean_object* v_val_1995_, lean_object* v___y_1996_, lean_object* v___y_1997_){
_start:
{
lean_object* v_res_1998_; 
v_res_1998_ = l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg(v_mvarId_1994_, v_val_1995_, v___y_1996_);
lean_dec(v___y_1996_);
return v_res_1998_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_getLevel(lean_object* v_type_1999_, lean_object* v_a_2000_, lean_object* v_a_2001_, lean_object* v_a_2002_, lean_object* v_a_2003_){
_start:
{
lean_object* v___x_2005_; 
lean_inc(v_a_2003_);
lean_inc_ref(v_a_2002_);
lean_inc(v_a_2001_);
lean_inc_ref(v_a_2000_);
lean_inc_ref(v_type_1999_);
v___x_2005_ = lean_infer_type(v_type_1999_, v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
if (lean_obj_tag(v___x_2005_) == 0)
{
lean_object* v_a_2006_; lean_object* v___x_2007_; 
v_a_2006_ = lean_ctor_get(v___x_2005_, 0);
lean_inc(v_a_2006_);
lean_dec_ref_known(v___x_2005_, 1);
v___x_2007_ = l_Lean_Meta_whnfD(v_a_2006_, v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
if (lean_obj_tag(v___x_2007_) == 0)
{
lean_object* v_a_2008_; lean_object* v___x_2010_; uint8_t v_isShared_2011_; uint8_t v_isSharedCheck_2042_; 
v_a_2008_ = lean_ctor_get(v___x_2007_, 0);
v_isSharedCheck_2042_ = !lean_is_exclusive(v___x_2007_);
if (v_isSharedCheck_2042_ == 0)
{
v___x_2010_ = v___x_2007_;
v_isShared_2011_ = v_isSharedCheck_2042_;
goto v_resetjp_2009_;
}
else
{
lean_inc(v_a_2008_);
lean_dec(v___x_2007_);
v___x_2010_ = lean_box(0);
v_isShared_2011_ = v_isSharedCheck_2042_;
goto v_resetjp_2009_;
}
v_resetjp_2009_:
{
switch(lean_obj_tag(v_a_2008_))
{
case 3:
{
lean_object* v_u_2012_; lean_object* v___x_2014_; 
lean_dec_ref(v_type_1999_);
v_u_2012_ = lean_ctor_get(v_a_2008_, 0);
lean_inc(v_u_2012_);
lean_dec_ref_known(v_a_2008_, 1);
if (v_isShared_2011_ == 0)
{
lean_ctor_set(v___x_2010_, 0, v_u_2012_);
v___x_2014_ = v___x_2010_;
goto v_reusejp_2013_;
}
else
{
lean_object* v_reuseFailAlloc_2015_; 
v_reuseFailAlloc_2015_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2015_, 0, v_u_2012_);
v___x_2014_ = v_reuseFailAlloc_2015_;
goto v_reusejp_2013_;
}
v_reusejp_2013_:
{
return v___x_2014_;
}
}
case 2:
{
lean_object* v_mvarId_2016_; lean_object* v___x_2017_; 
lean_del_object(v___x_2010_);
v_mvarId_2016_ = lean_ctor_get(v_a_2008_, 0);
lean_inc_n(v_mvarId_2016_, 2);
lean_dec_ref_known(v_a_2008_, 1);
v___x_2017_ = l_Lean_MVarId_isReadOnlyOrSyntheticOpaque(v_mvarId_2016_, v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
if (lean_obj_tag(v___x_2017_) == 0)
{
lean_object* v_a_2018_; uint8_t v___x_2019_; 
v_a_2018_ = lean_ctor_get(v___x_2017_, 0);
lean_inc(v_a_2018_);
lean_dec_ref_known(v___x_2017_, 1);
v___x_2019_ = lean_unbox(v_a_2018_);
lean_dec(v_a_2018_);
if (v___x_2019_ == 0)
{
lean_object* v___x_2020_; 
lean_dec_ref(v_type_1999_);
v___x_2020_ = l_Lean_Meta_mkFreshLevelMVar(v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
if (lean_obj_tag(v___x_2020_) == 0)
{
lean_object* v_a_2021_; lean_object* v___x_2022_; lean_object* v___x_2023_; lean_object* v___x_2025_; uint8_t v_isShared_2026_; uint8_t v_isSharedCheck_2030_; 
v_a_2021_ = lean_ctor_get(v___x_2020_, 0);
lean_inc_n(v_a_2021_, 2);
lean_dec_ref_known(v___x_2020_, 1);
v___x_2022_ = l_Lean_mkSort(v_a_2021_);
v___x_2023_ = l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg(v_mvarId_2016_, v___x_2022_, v_a_2001_);
v_isSharedCheck_2030_ = !lean_is_exclusive(v___x_2023_);
if (v_isSharedCheck_2030_ == 0)
{
lean_object* v_unused_2031_; 
v_unused_2031_ = lean_ctor_get(v___x_2023_, 0);
lean_dec(v_unused_2031_);
v___x_2025_ = v___x_2023_;
v_isShared_2026_ = v_isSharedCheck_2030_;
goto v_resetjp_2024_;
}
else
{
lean_dec(v___x_2023_);
v___x_2025_ = lean_box(0);
v_isShared_2026_ = v_isSharedCheck_2030_;
goto v_resetjp_2024_;
}
v_resetjp_2024_:
{
lean_object* v___x_2028_; 
if (v_isShared_2026_ == 0)
{
lean_ctor_set(v___x_2025_, 0, v_a_2021_);
v___x_2028_ = v___x_2025_;
goto v_reusejp_2027_;
}
else
{
lean_object* v_reuseFailAlloc_2029_; 
v_reuseFailAlloc_2029_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2029_, 0, v_a_2021_);
v___x_2028_ = v_reuseFailAlloc_2029_;
goto v_reusejp_2027_;
}
v_reusejp_2027_:
{
return v___x_2028_;
}
}
}
else
{
lean_dec(v_mvarId_2016_);
return v___x_2020_;
}
}
else
{
lean_object* v___x_2032_; 
lean_dec(v_mvarId_2016_);
v___x_2032_ = l_Lean_Meta_throwTypeExpected___redArg(v_type_1999_, v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
return v___x_2032_;
}
}
else
{
lean_object* v_a_2033_; lean_object* v___x_2035_; uint8_t v_isShared_2036_; uint8_t v_isSharedCheck_2040_; 
lean_dec(v_mvarId_2016_);
lean_dec_ref(v_type_1999_);
v_a_2033_ = lean_ctor_get(v___x_2017_, 0);
v_isSharedCheck_2040_ = !lean_is_exclusive(v___x_2017_);
if (v_isSharedCheck_2040_ == 0)
{
v___x_2035_ = v___x_2017_;
v_isShared_2036_ = v_isSharedCheck_2040_;
goto v_resetjp_2034_;
}
else
{
lean_inc(v_a_2033_);
lean_dec(v___x_2017_);
v___x_2035_ = lean_box(0);
v_isShared_2036_ = v_isSharedCheck_2040_;
goto v_resetjp_2034_;
}
v_resetjp_2034_:
{
lean_object* v___x_2038_; 
if (v_isShared_2036_ == 0)
{
v___x_2038_ = v___x_2035_;
goto v_reusejp_2037_;
}
else
{
lean_object* v_reuseFailAlloc_2039_; 
v_reuseFailAlloc_2039_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2039_, 0, v_a_2033_);
v___x_2038_ = v_reuseFailAlloc_2039_;
goto v_reusejp_2037_;
}
v_reusejp_2037_:
{
return v___x_2038_;
}
}
}
}
default: 
{
lean_object* v___x_2041_; 
lean_del_object(v___x_2010_);
lean_dec(v_a_2008_);
v___x_2041_ = l_Lean_Meta_throwTypeExpected___redArg(v_type_1999_, v_a_2000_, v_a_2001_, v_a_2002_, v_a_2003_);
return v___x_2041_;
}
}
}
}
else
{
lean_object* v_a_2043_; lean_object* v___x_2045_; uint8_t v_isShared_2046_; uint8_t v_isSharedCheck_2050_; 
lean_dec_ref(v_type_1999_);
v_a_2043_ = lean_ctor_get(v___x_2007_, 0);
v_isSharedCheck_2050_ = !lean_is_exclusive(v___x_2007_);
if (v_isSharedCheck_2050_ == 0)
{
v___x_2045_ = v___x_2007_;
v_isShared_2046_ = v_isSharedCheck_2050_;
goto v_resetjp_2044_;
}
else
{
lean_inc(v_a_2043_);
lean_dec(v___x_2007_);
v___x_2045_ = lean_box(0);
v_isShared_2046_ = v_isSharedCheck_2050_;
goto v_resetjp_2044_;
}
v_resetjp_2044_:
{
lean_object* v___x_2048_; 
if (v_isShared_2046_ == 0)
{
v___x_2048_ = v___x_2045_;
goto v_reusejp_2047_;
}
else
{
lean_object* v_reuseFailAlloc_2049_; 
v_reuseFailAlloc_2049_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2049_, 0, v_a_2043_);
v___x_2048_ = v_reuseFailAlloc_2049_;
goto v_reusejp_2047_;
}
v_reusejp_2047_:
{
return v___x_2048_;
}
}
}
}
else
{
lean_object* v_a_2051_; lean_object* v___x_2053_; uint8_t v_isShared_2054_; uint8_t v_isSharedCheck_2058_; 
lean_dec_ref(v_type_1999_);
v_a_2051_ = lean_ctor_get(v___x_2005_, 0);
v_isSharedCheck_2058_ = !lean_is_exclusive(v___x_2005_);
if (v_isSharedCheck_2058_ == 0)
{
v___x_2053_ = v___x_2005_;
v_isShared_2054_ = v_isSharedCheck_2058_;
goto v_resetjp_2052_;
}
else
{
lean_inc(v_a_2051_);
lean_dec(v___x_2005_);
v___x_2053_ = lean_box(0);
v_isShared_2054_ = v_isSharedCheck_2058_;
goto v_resetjp_2052_;
}
v_resetjp_2052_:
{
lean_object* v___x_2056_; 
if (v_isShared_2054_ == 0)
{
v___x_2056_ = v___x_2053_;
goto v_reusejp_2055_;
}
else
{
lean_object* v_reuseFailAlloc_2057_; 
v_reuseFailAlloc_2057_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2057_, 0, v_a_2051_);
v___x_2056_ = v_reuseFailAlloc_2057_;
goto v_reusejp_2055_;
}
v_reusejp_2055_:
{
return v___x_2056_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_getLevel___boxed(lean_object* v_type_2059_, lean_object* v_a_2060_, lean_object* v_a_2061_, lean_object* v_a_2062_, lean_object* v_a_2063_, lean_object* v_a_2064_){
_start:
{
lean_object* v_res_2065_; 
v_res_2065_ = l_Lean_Meta_getLevel(v_type_2059_, v_a_2060_, v_a_2061_, v_a_2062_, v_a_2063_);
lean_dec(v_a_2063_);
lean_dec_ref(v_a_2062_);
lean_dec(v_a_2061_);
lean_dec_ref(v_a_2060_);
return v_res_2065_;
}
}
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0(lean_object* v_mvarId_2066_, lean_object* v_val_2067_, lean_object* v___y_2068_, lean_object* v___y_2069_, lean_object* v___y_2070_, lean_object* v___y_2071_){
_start:
{
lean_object* v___x_2073_; 
v___x_2073_ = l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___redArg(v_mvarId_2066_, v_val_2067_, v___y_2069_);
return v___x_2073_;
}
}
LEAN_EXPORT lean_object* l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0___boxed(lean_object* v_mvarId_2074_, lean_object* v_val_2075_, lean_object* v___y_2076_, lean_object* v___y_2077_, lean_object* v___y_2078_, lean_object* v___y_2079_, lean_object* v___y_2080_){
_start:
{
lean_object* v_res_2081_; 
v_res_2081_ = l_Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0(v_mvarId_2074_, v_val_2075_, v___y_2076_, v___y_2077_, v___y_2078_, v___y_2079_);
lean_dec(v___y_2079_);
lean_dec_ref(v___y_2078_);
lean_dec(v___y_2077_);
lean_dec_ref(v___y_2076_);
return v_res_2081_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0(lean_object* v_00_u03b2_2082_, lean_object* v_x_2083_, lean_object* v_x_2084_, lean_object* v_x_2085_){
_start:
{
lean_object* v___x_2086_; 
v___x_2086_ = l_Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0___redArg(v_x_2083_, v_x_2084_, v_x_2085_);
return v___x_2086_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1(lean_object* v_00_u03b2_2087_, lean_object* v_x_2088_, size_t v_x_2089_, size_t v_x_2090_, lean_object* v_x_2091_, lean_object* v_x_2092_){
_start:
{
lean_object* v___x_2093_; 
v___x_2093_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg(v_x_2088_, v_x_2089_, v_x_2090_, v_x_2091_, v_x_2092_);
return v___x_2093_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___boxed(lean_object* v_00_u03b2_2094_, lean_object* v_x_2095_, lean_object* v_x_2096_, lean_object* v_x_2097_, lean_object* v_x_2098_, lean_object* v_x_2099_){
_start:
{
size_t v_x_1500__boxed_2100_; size_t v_x_1501__boxed_2101_; lean_object* v_res_2102_; 
v_x_1500__boxed_2100_ = lean_unbox_usize(v_x_2096_);
lean_dec(v_x_2096_);
v_x_1501__boxed_2101_ = lean_unbox_usize(v_x_2097_);
lean_dec(v_x_2097_);
v_res_2102_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1(v_00_u03b2_2094_, v_x_2095_, v_x_1500__boxed_2100_, v_x_1501__boxed_2101_, v_x_2098_, v_x_2099_);
return v_res_2102_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2(lean_object* v_00_u03b2_2103_, lean_object* v_n_2104_, lean_object* v_k_2105_, lean_object* v_v_2106_){
_start:
{
lean_object* v___x_2107_; 
v___x_2107_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2___redArg(v_n_2104_, v_k_2105_, v_v_2106_);
return v___x_2107_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3(lean_object* v_00_u03b2_2108_, size_t v_depth_2109_, lean_object* v_keys_2110_, lean_object* v_vals_2111_, lean_object* v_heq_2112_, lean_object* v_i_2113_, lean_object* v_entries_2114_){
_start:
{
lean_object* v___x_2115_; 
v___x_2115_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___redArg(v_depth_2109_, v_keys_2110_, v_vals_2111_, v_i_2113_, v_entries_2114_);
return v___x_2115_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3___boxed(lean_object* v_00_u03b2_2116_, lean_object* v_depth_2117_, lean_object* v_keys_2118_, lean_object* v_vals_2119_, lean_object* v_heq_2120_, lean_object* v_i_2121_, lean_object* v_entries_2122_){
_start:
{
size_t v_depth_boxed_2123_; lean_object* v_res_2124_; 
v_depth_boxed_2123_ = lean_unbox_usize(v_depth_2117_);
lean_dec(v_depth_2117_);
v_res_2124_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__3(v_00_u03b2_2116_, v_depth_boxed_2123_, v_keys_2118_, v_vals_2119_, v_heq_2120_, v_i_2121_, v_entries_2122_);
lean_dec_ref(v_vals_2119_);
lean_dec_ref(v_keys_2118_);
return v_res_2124_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3(lean_object* v_00_u03b2_2125_, lean_object* v_x_2126_, lean_object* v_x_2127_, lean_object* v_x_2128_, lean_object* v_x_2129_){
_start:
{
lean_object* v___x_2130_; 
v___x_2130_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1_spec__2_spec__3___redArg(v_x_2126_, v_x_2127_, v_x_2128_, v_x_2129_);
return v___x_2130_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0(lean_object* v_k_2131_, lean_object* v_b_2132_, lean_object* v_c_2133_, lean_object* v___y_2134_, lean_object* v___y_2135_, lean_object* v___y_2136_, lean_object* v___y_2137_){
_start:
{
lean_object* v___x_2139_; 
lean_inc(v___y_2137_);
lean_inc_ref(v___y_2136_);
lean_inc(v___y_2135_);
lean_inc_ref(v___y_2134_);
v___x_2139_ = lean_apply_7(v_k_2131_, v_b_2132_, v_c_2133_, v___y_2134_, v___y_2135_, v___y_2136_, v___y_2137_, lean_box(0));
return v___x_2139_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0___boxed(lean_object* v_k_2140_, lean_object* v_b_2141_, lean_object* v_c_2142_, lean_object* v___y_2143_, lean_object* v___y_2144_, lean_object* v___y_2145_, lean_object* v___y_2146_, lean_object* v___y_2147_){
_start:
{
lean_object* v_res_2148_; 
v_res_2148_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0(v_k_2140_, v_b_2141_, v_c_2142_, v___y_2143_, v___y_2144_, v___y_2145_, v___y_2146_);
lean_dec(v___y_2146_);
lean_dec_ref(v___y_2145_);
lean_dec(v___y_2144_);
lean_dec_ref(v___y_2143_);
return v_res_2148_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg(lean_object* v_type_2149_, lean_object* v_k_2150_, uint8_t v_cleanupAnnotations_2151_, lean_object* v___y_2152_, lean_object* v___y_2153_, lean_object* v___y_2154_, lean_object* v___y_2155_){
_start:
{
lean_object* v___f_2157_; uint8_t v___x_2158_; lean_object* v___x_2159_; lean_object* v___x_2160_; 
v___f_2157_ = lean_alloc_closure((void*)(l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0___boxed), 8, 1);
lean_closure_set(v___f_2157_, 0, v_k_2150_);
v___x_2158_ = 0;
v___x_2159_ = lean_box(0);
v___x_2160_ = l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAuxAux(lean_box(0), v___x_2158_, v___x_2159_, v_type_2149_, v___f_2157_, v_cleanupAnnotations_2151_, v___x_2158_, v___y_2152_, v___y_2153_, v___y_2154_, v___y_2155_);
if (lean_obj_tag(v___x_2160_) == 0)
{
lean_object* v_a_2161_; lean_object* v___x_2163_; uint8_t v_isShared_2164_; uint8_t v_isSharedCheck_2168_; 
v_a_2161_ = lean_ctor_get(v___x_2160_, 0);
v_isSharedCheck_2168_ = !lean_is_exclusive(v___x_2160_);
if (v_isSharedCheck_2168_ == 0)
{
v___x_2163_ = v___x_2160_;
v_isShared_2164_ = v_isSharedCheck_2168_;
goto v_resetjp_2162_;
}
else
{
lean_inc(v_a_2161_);
lean_dec(v___x_2160_);
v___x_2163_ = lean_box(0);
v_isShared_2164_ = v_isSharedCheck_2168_;
goto v_resetjp_2162_;
}
v_resetjp_2162_:
{
lean_object* v___x_2166_; 
if (v_isShared_2164_ == 0)
{
v___x_2166_ = v___x_2163_;
goto v_reusejp_2165_;
}
else
{
lean_object* v_reuseFailAlloc_2167_; 
v_reuseFailAlloc_2167_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2167_, 0, v_a_2161_);
v___x_2166_ = v_reuseFailAlloc_2167_;
goto v_reusejp_2165_;
}
v_reusejp_2165_:
{
return v___x_2166_;
}
}
}
else
{
lean_object* v_a_2169_; lean_object* v___x_2171_; uint8_t v_isShared_2172_; uint8_t v_isSharedCheck_2176_; 
v_a_2169_ = lean_ctor_get(v___x_2160_, 0);
v_isSharedCheck_2176_ = !lean_is_exclusive(v___x_2160_);
if (v_isSharedCheck_2176_ == 0)
{
v___x_2171_ = v___x_2160_;
v_isShared_2172_ = v_isSharedCheck_2176_;
goto v_resetjp_2170_;
}
else
{
lean_inc(v_a_2169_);
lean_dec(v___x_2160_);
v___x_2171_ = lean_box(0);
v_isShared_2172_ = v_isSharedCheck_2176_;
goto v_resetjp_2170_;
}
v_resetjp_2170_:
{
lean_object* v___x_2174_; 
if (v_isShared_2172_ == 0)
{
v___x_2174_ = v___x_2171_;
goto v_reusejp_2173_;
}
else
{
lean_object* v_reuseFailAlloc_2175_; 
v_reuseFailAlloc_2175_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2175_, 0, v_a_2169_);
v___x_2174_ = v_reuseFailAlloc_2175_;
goto v_reusejp_2173_;
}
v_reusejp_2173_:
{
return v___x_2174_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___boxed(lean_object* v_type_2177_, lean_object* v_k_2178_, lean_object* v_cleanupAnnotations_2179_, lean_object* v___y_2180_, lean_object* v___y_2181_, lean_object* v___y_2182_, lean_object* v___y_2183_, lean_object* v___y_2184_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_2185_; lean_object* v_res_2186_; 
v_cleanupAnnotations_boxed_2185_ = lean_unbox(v_cleanupAnnotations_2179_);
v_res_2186_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg(v_type_2177_, v_k_2178_, v_cleanupAnnotations_boxed_2185_, v___y_2180_, v___y_2181_, v___y_2182_, v___y_2183_);
lean_dec(v___y_2183_);
lean_dec_ref(v___y_2182_);
lean_dec(v___y_2181_);
lean_dec_ref(v___y_2180_);
return v_res_2186_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1(lean_object* v_00_u03b1_2187_, lean_object* v_type_2188_, lean_object* v_k_2189_, uint8_t v_cleanupAnnotations_2190_, lean_object* v___y_2191_, lean_object* v___y_2192_, lean_object* v___y_2193_, lean_object* v___y_2194_){
_start:
{
lean_object* v___x_2196_; 
v___x_2196_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg(v_type_2188_, v_k_2189_, v_cleanupAnnotations_2190_, v___y_2191_, v___y_2192_, v___y_2193_, v___y_2194_);
return v___x_2196_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___boxed(lean_object* v_00_u03b1_2197_, lean_object* v_type_2198_, lean_object* v_k_2199_, lean_object* v_cleanupAnnotations_2200_, lean_object* v___y_2201_, lean_object* v___y_2202_, lean_object* v___y_2203_, lean_object* v___y_2204_, lean_object* v___y_2205_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_2206_; lean_object* v_res_2207_; 
v_cleanupAnnotations_boxed_2206_ = lean_unbox(v_cleanupAnnotations_2200_);
v_res_2207_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1(v_00_u03b1_2197_, v_type_2198_, v_k_2199_, v_cleanupAnnotations_boxed_2206_, v___y_2201_, v___y_2202_, v___y_2203_, v___y_2204_);
lean_dec(v___y_2204_);
lean_dec_ref(v___y_2203_);
lean_dec(v___y_2202_);
lean_dec_ref(v___y_2201_);
return v_res_2207_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0(lean_object* v_as_2208_, size_t v_i_2209_, size_t v_stop_2210_, lean_object* v_b_2211_, lean_object* v___y_2212_, lean_object* v___y_2213_, lean_object* v___y_2214_, lean_object* v___y_2215_){
_start:
{
uint8_t v___x_2217_; 
v___x_2217_ = lean_usize_dec_eq(v_i_2209_, v_stop_2210_);
if (v___x_2217_ == 0)
{
size_t v___x_2218_; size_t v___x_2219_; lean_object* v___x_2220_; lean_object* v___x_2221_; 
v___x_2218_ = ((size_t)1ULL);
v___x_2219_ = lean_usize_sub(v_i_2209_, v___x_2218_);
v___x_2220_ = lean_array_uget_borrowed(v_as_2208_, v___x_2219_);
lean_inc(v___y_2215_);
lean_inc_ref(v___y_2214_);
lean_inc(v___y_2213_);
lean_inc_ref(v___y_2212_);
lean_inc(v___x_2220_);
v___x_2221_ = lean_infer_type(v___x_2220_, v___y_2212_, v___y_2213_, v___y_2214_, v___y_2215_);
if (lean_obj_tag(v___x_2221_) == 0)
{
lean_object* v_a_2222_; lean_object* v___x_2223_; 
v_a_2222_ = lean_ctor_get(v___x_2221_, 0);
lean_inc(v_a_2222_);
lean_dec_ref_known(v___x_2221_, 1);
v___x_2223_ = l_Lean_Meta_getLevel(v_a_2222_, v___y_2212_, v___y_2213_, v___y_2214_, v___y_2215_);
if (lean_obj_tag(v___x_2223_) == 0)
{
lean_object* v_a_2224_; lean_object* v___x_2225_; 
v_a_2224_ = lean_ctor_get(v___x_2223_, 0);
lean_inc(v_a_2224_);
lean_dec_ref_known(v___x_2223_, 1);
v___x_2225_ = l_Lean_mkLevelIMax_x27(v_a_2224_, v_b_2211_);
v_i_2209_ = v___x_2219_;
v_b_2211_ = v___x_2225_;
goto _start;
}
else
{
lean_dec(v_b_2211_);
return v___x_2223_;
}
}
else
{
lean_object* v_a_2227_; lean_object* v___x_2229_; uint8_t v_isShared_2230_; uint8_t v_isSharedCheck_2234_; 
lean_dec(v_b_2211_);
v_a_2227_ = lean_ctor_get(v___x_2221_, 0);
v_isSharedCheck_2234_ = !lean_is_exclusive(v___x_2221_);
if (v_isSharedCheck_2234_ == 0)
{
v___x_2229_ = v___x_2221_;
v_isShared_2230_ = v_isSharedCheck_2234_;
goto v_resetjp_2228_;
}
else
{
lean_inc(v_a_2227_);
lean_dec(v___x_2221_);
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
else
{
lean_object* v___x_2235_; 
v___x_2235_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2235_, 0, v_b_2211_);
return v___x_2235_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0___boxed(lean_object* v_as_2236_, lean_object* v_i_2237_, lean_object* v_stop_2238_, lean_object* v_b_2239_, lean_object* v___y_2240_, lean_object* v___y_2241_, lean_object* v___y_2242_, lean_object* v___y_2243_, lean_object* v___y_2244_){
_start:
{
size_t v_i_boxed_2245_; size_t v_stop_boxed_2246_; lean_object* v_res_2247_; 
v_i_boxed_2245_ = lean_unbox_usize(v_i_2237_);
lean_dec(v_i_2237_);
v_stop_boxed_2246_ = lean_unbox_usize(v_stop_2238_);
lean_dec(v_stop_2238_);
v_res_2247_ = l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0(v_as_2236_, v_i_boxed_2245_, v_stop_boxed_2246_, v_b_2239_, v___y_2240_, v___y_2241_, v___y_2242_, v___y_2243_);
lean_dec(v___y_2243_);
lean_dec_ref(v___y_2242_);
lean_dec(v___y_2241_);
lean_dec_ref(v___y_2240_);
lean_dec_ref(v_as_2236_);
return v_res_2247_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0(lean_object* v_xs_2248_, lean_object* v_e_2249_, lean_object* v___y_2250_, lean_object* v___y_2251_, lean_object* v___y_2252_, lean_object* v___y_2253_){
_start:
{
lean_object* v_a_2256_; lean_object* v___x_2260_; 
v___x_2260_ = l_Lean_Meta_getLevel(v_e_2249_, v___y_2250_, v___y_2251_, v___y_2252_, v___y_2253_);
if (lean_obj_tag(v___x_2260_) == 0)
{
lean_object* v_a_2261_; lean_object* v___x_2262_; lean_object* v___x_2263_; uint8_t v___x_2264_; 
v_a_2261_ = lean_ctor_get(v___x_2260_, 0);
lean_inc(v_a_2261_);
lean_dec_ref_known(v___x_2260_, 1);
v___x_2262_ = lean_array_get_size(v_xs_2248_);
v___x_2263_ = lean_unsigned_to_nat(0u);
v___x_2264_ = lean_nat_dec_lt(v___x_2263_, v___x_2262_);
if (v___x_2264_ == 0)
{
v_a_2256_ = v_a_2261_;
goto v___jp_2255_;
}
else
{
size_t v___x_2265_; size_t v___x_2266_; lean_object* v___x_2267_; 
v___x_2265_ = lean_usize_of_nat(v___x_2262_);
v___x_2266_ = ((size_t)0ULL);
v___x_2267_ = l___private_Init_Data_Array_Basic_0__Array_foldrMUnsafe_fold___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__0(v_xs_2248_, v___x_2265_, v___x_2266_, v_a_2261_, v___y_2250_, v___y_2251_, v___y_2252_, v___y_2253_);
if (lean_obj_tag(v___x_2267_) == 0)
{
lean_object* v_a_2268_; 
v_a_2268_ = lean_ctor_get(v___x_2267_, 0);
lean_inc(v_a_2268_);
lean_dec_ref_known(v___x_2267_, 1);
v_a_2256_ = v_a_2268_;
goto v___jp_2255_;
}
else
{
lean_object* v_a_2269_; lean_object* v___x_2271_; uint8_t v_isShared_2272_; uint8_t v_isSharedCheck_2276_; 
v_a_2269_ = lean_ctor_get(v___x_2267_, 0);
v_isSharedCheck_2276_ = !lean_is_exclusive(v___x_2267_);
if (v_isSharedCheck_2276_ == 0)
{
v___x_2271_ = v___x_2267_;
v_isShared_2272_ = v_isSharedCheck_2276_;
goto v_resetjp_2270_;
}
else
{
lean_inc(v_a_2269_);
lean_dec(v___x_2267_);
v___x_2271_ = lean_box(0);
v_isShared_2272_ = v_isSharedCheck_2276_;
goto v_resetjp_2270_;
}
v_resetjp_2270_:
{
lean_object* v___x_2274_; 
if (v_isShared_2272_ == 0)
{
v___x_2274_ = v___x_2271_;
goto v_reusejp_2273_;
}
else
{
lean_object* v_reuseFailAlloc_2275_; 
v_reuseFailAlloc_2275_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2275_, 0, v_a_2269_);
v___x_2274_ = v_reuseFailAlloc_2275_;
goto v_reusejp_2273_;
}
v_reusejp_2273_:
{
return v___x_2274_;
}
}
}
}
}
else
{
lean_object* v_a_2277_; lean_object* v___x_2279_; uint8_t v_isShared_2280_; uint8_t v_isSharedCheck_2284_; 
v_a_2277_ = lean_ctor_get(v___x_2260_, 0);
v_isSharedCheck_2284_ = !lean_is_exclusive(v___x_2260_);
if (v_isSharedCheck_2284_ == 0)
{
v___x_2279_ = v___x_2260_;
v_isShared_2280_ = v_isSharedCheck_2284_;
goto v_resetjp_2278_;
}
else
{
lean_inc(v_a_2277_);
lean_dec(v___x_2260_);
v___x_2279_ = lean_box(0);
v_isShared_2280_ = v_isSharedCheck_2284_;
goto v_resetjp_2278_;
}
v_resetjp_2278_:
{
lean_object* v___x_2282_; 
if (v_isShared_2280_ == 0)
{
v___x_2282_ = v___x_2279_;
goto v_reusejp_2281_;
}
else
{
lean_object* v_reuseFailAlloc_2283_; 
v_reuseFailAlloc_2283_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2283_, 0, v_a_2277_);
v___x_2282_ = v_reuseFailAlloc_2283_;
goto v_reusejp_2281_;
}
v_reusejp_2281_:
{
return v___x_2282_;
}
}
}
v___jp_2255_:
{
lean_object* v___x_2257_; lean_object* v___x_2258_; lean_object* v___x_2259_; 
v___x_2257_ = l_Lean_Level_normalize(v_a_2256_);
lean_dec(v_a_2256_);
v___x_2258_ = l_Lean_mkSort(v___x_2257_);
v___x_2259_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_2259_, 0, v___x_2258_);
return v___x_2259_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0___boxed(lean_object* v_xs_2285_, lean_object* v_e_2286_, lean_object* v___y_2287_, lean_object* v___y_2288_, lean_object* v___y_2289_, lean_object* v___y_2290_, lean_object* v___y_2291_){
_start:
{
lean_object* v_res_2292_; 
v_res_2292_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___lam__0(v_xs_2285_, v_e_2286_, v___y_2287_, v___y_2288_, v___y_2289_, v___y_2290_);
lean_dec(v___y_2290_);
lean_dec_ref(v___y_2289_);
lean_dec(v___y_2288_);
lean_dec_ref(v___y_2287_);
lean_dec_ref(v_xs_2285_);
return v_res_2292_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(lean_object* v_e_2294_, lean_object* v_a_2295_, lean_object* v_a_2296_, lean_object* v_a_2297_, lean_object* v_a_2298_){
_start:
{
lean_object* v___f_2300_; uint8_t v___x_2301_; lean_object* v___x_2302_; 
v___f_2300_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___closed__0));
v___x_2301_ = 0;
v___x_2302_ = l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg(v_e_2294_, v___f_2300_, v___x_2301_, v_a_2295_, v_a_2296_, v_a_2297_, v_a_2298_);
return v___x_2302_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType___boxed(lean_object* v_e_2303_, lean_object* v_a_2304_, lean_object* v_a_2305_, lean_object* v_a_2306_, lean_object* v_a_2307_, lean_object* v_a_2308_){
_start:
{
lean_object* v_res_2309_; 
v_res_2309_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(v_e_2303_, v_a_2304_, v_a_2305_, v_a_2306_, v_a_2307_);
lean_dec(v_a_2307_);
lean_dec_ref(v_a_2306_);
lean_dec(v_a_2305_);
lean_dec_ref(v_a_2304_);
return v_res_2309_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg(lean_object* v_e_2310_, lean_object* v_k_2311_, uint8_t v_cleanupAnnotations_2312_, uint8_t v_preserveNondepLet_2313_, lean_object* v___y_2314_, lean_object* v___y_2315_, lean_object* v___y_2316_, lean_object* v___y_2317_){
_start:
{
lean_object* v___f_2319_; uint8_t v___x_2320_; uint8_t v___x_2321_; lean_object* v___x_2322_; lean_object* v___x_2323_; 
v___f_2319_ = lean_alloc_closure((void*)(l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0___boxed), 8, 1);
lean_closure_set(v___f_2319_, 0, v_k_2311_);
v___x_2320_ = 1;
v___x_2321_ = 0;
v___x_2322_ = lean_box(0);
v___x_2323_ = l___private_Lean_Meta_Basic_0__Lean_Meta_lambdaTelescopeImp(lean_box(0), v_e_2310_, v___x_2320_, v___x_2320_, v_preserveNondepLet_2313_, v___x_2321_, v___x_2322_, v___f_2319_, v_cleanupAnnotations_2312_, v___y_2314_, v___y_2315_, v___y_2316_, v___y_2317_);
if (lean_obj_tag(v___x_2323_) == 0)
{
lean_object* v_a_2324_; lean_object* v___x_2326_; uint8_t v_isShared_2327_; uint8_t v_isSharedCheck_2331_; 
v_a_2324_ = lean_ctor_get(v___x_2323_, 0);
v_isSharedCheck_2331_ = !lean_is_exclusive(v___x_2323_);
if (v_isSharedCheck_2331_ == 0)
{
v___x_2326_ = v___x_2323_;
v_isShared_2327_ = v_isSharedCheck_2331_;
goto v_resetjp_2325_;
}
else
{
lean_inc(v_a_2324_);
lean_dec(v___x_2323_);
v___x_2326_ = lean_box(0);
v_isShared_2327_ = v_isSharedCheck_2331_;
goto v_resetjp_2325_;
}
v_resetjp_2325_:
{
lean_object* v___x_2329_; 
if (v_isShared_2327_ == 0)
{
v___x_2329_ = v___x_2326_;
goto v_reusejp_2328_;
}
else
{
lean_object* v_reuseFailAlloc_2330_; 
v_reuseFailAlloc_2330_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2330_, 0, v_a_2324_);
v___x_2329_ = v_reuseFailAlloc_2330_;
goto v_reusejp_2328_;
}
v_reusejp_2328_:
{
return v___x_2329_;
}
}
}
else
{
lean_object* v_a_2332_; lean_object* v___x_2334_; uint8_t v_isShared_2335_; uint8_t v_isSharedCheck_2339_; 
v_a_2332_ = lean_ctor_get(v___x_2323_, 0);
v_isSharedCheck_2339_ = !lean_is_exclusive(v___x_2323_);
if (v_isSharedCheck_2339_ == 0)
{
v___x_2334_ = v___x_2323_;
v_isShared_2335_ = v_isSharedCheck_2339_;
goto v_resetjp_2333_;
}
else
{
lean_inc(v_a_2332_);
lean_dec(v___x_2323_);
v___x_2334_ = lean_box(0);
v_isShared_2335_ = v_isSharedCheck_2339_;
goto v_resetjp_2333_;
}
v_resetjp_2333_:
{
lean_object* v___x_2337_; 
if (v_isShared_2335_ == 0)
{
v___x_2337_ = v___x_2334_;
goto v_reusejp_2336_;
}
else
{
lean_object* v_reuseFailAlloc_2338_; 
v_reuseFailAlloc_2338_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2338_, 0, v_a_2332_);
v___x_2337_ = v_reuseFailAlloc_2338_;
goto v_reusejp_2336_;
}
v_reusejp_2336_:
{
return v___x_2337_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg___boxed(lean_object* v_e_2340_, lean_object* v_k_2341_, lean_object* v_cleanupAnnotations_2342_, lean_object* v_preserveNondepLet_2343_, lean_object* v___y_2344_, lean_object* v___y_2345_, lean_object* v___y_2346_, lean_object* v___y_2347_, lean_object* v___y_2348_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_2349_; uint8_t v_preserveNondepLet_boxed_2350_; lean_object* v_res_2351_; 
v_cleanupAnnotations_boxed_2349_ = lean_unbox(v_cleanupAnnotations_2342_);
v_preserveNondepLet_boxed_2350_ = lean_unbox(v_preserveNondepLet_2343_);
v_res_2351_ = l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg(v_e_2340_, v_k_2341_, v_cleanupAnnotations_boxed_2349_, v_preserveNondepLet_boxed_2350_, v___y_2344_, v___y_2345_, v___y_2346_, v___y_2347_);
lean_dec(v___y_2347_);
lean_dec_ref(v___y_2346_);
lean_dec(v___y_2345_);
lean_dec_ref(v___y_2344_);
return v_res_2351_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0(lean_object* v_00_u03b1_2352_, lean_object* v_e_2353_, lean_object* v_k_2354_, uint8_t v_cleanupAnnotations_2355_, uint8_t v_preserveNondepLet_2356_, lean_object* v___y_2357_, lean_object* v___y_2358_, lean_object* v___y_2359_, lean_object* v___y_2360_){
_start:
{
lean_object* v___x_2362_; 
v___x_2362_ = l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg(v_e_2353_, v_k_2354_, v_cleanupAnnotations_2355_, v_preserveNondepLet_2356_, v___y_2357_, v___y_2358_, v___y_2359_, v___y_2360_);
return v___x_2362_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___boxed(lean_object* v_00_u03b1_2363_, lean_object* v_e_2364_, lean_object* v_k_2365_, lean_object* v_cleanupAnnotations_2366_, lean_object* v_preserveNondepLet_2367_, lean_object* v___y_2368_, lean_object* v___y_2369_, lean_object* v___y_2370_, lean_object* v___y_2371_, lean_object* v___y_2372_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_2373_; uint8_t v_preserveNondepLet_boxed_2374_; lean_object* v_res_2375_; 
v_cleanupAnnotations_boxed_2373_ = lean_unbox(v_cleanupAnnotations_2366_);
v_preserveNondepLet_boxed_2374_ = lean_unbox(v_preserveNondepLet_2367_);
v_res_2375_ = l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0(v_00_u03b1_2363_, v_e_2364_, v_k_2365_, v_cleanupAnnotations_boxed_2373_, v_preserveNondepLet_boxed_2374_, v___y_2368_, v___y_2369_, v___y_2370_, v___y_2371_);
lean_dec(v___y_2371_);
lean_dec_ref(v___y_2370_);
lean_dec(v___y_2369_);
lean_dec_ref(v___y_2368_);
return v_res_2375_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0(lean_object* v_xs_2376_, lean_object* v_e_2377_, lean_object* v___y_2378_, lean_object* v___y_2379_, lean_object* v___y_2380_, lean_object* v___y_2381_){
_start:
{
lean_object* v___x_2383_; 
lean_inc(v___y_2381_);
lean_inc_ref(v___y_2380_);
lean_inc(v___y_2379_);
lean_inc_ref(v___y_2378_);
v___x_2383_ = lean_infer_type(v_e_2377_, v___y_2378_, v___y_2379_, v___y_2380_, v___y_2381_);
if (lean_obj_tag(v___x_2383_) == 0)
{
lean_object* v_a_2384_; uint8_t v___x_2385_; uint8_t v___x_2386_; uint8_t v___x_2387_; lean_object* v___x_2388_; 
v_a_2384_ = lean_ctor_get(v___x_2383_, 0);
lean_inc(v_a_2384_);
lean_dec_ref_known(v___x_2383_, 1);
v___x_2385_ = 0;
v___x_2386_ = 1;
v___x_2387_ = 1;
v___x_2388_ = l_Lean_Meta_mkForallFVars(v_xs_2376_, v_a_2384_, v___x_2385_, v___x_2386_, v___x_2385_, v___x_2387_, v___y_2378_, v___y_2379_, v___y_2380_, v___y_2381_);
return v___x_2388_;
}
else
{
return v___x_2383_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0___boxed(lean_object* v_xs_2389_, lean_object* v_e_2390_, lean_object* v___y_2391_, lean_object* v___y_2392_, lean_object* v___y_2393_, lean_object* v___y_2394_, lean_object* v___y_2395_){
_start:
{
lean_object* v_res_2396_; 
v_res_2396_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___lam__0(v_xs_2389_, v_e_2390_, v___y_2391_, v___y_2392_, v___y_2393_, v___y_2394_);
lean_dec(v___y_2394_);
lean_dec_ref(v___y_2393_);
lean_dec(v___y_2392_);
lean_dec_ref(v___y_2391_);
lean_dec_ref(v_xs_2389_);
return v_res_2396_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(lean_object* v_e_2398_, lean_object* v_a_2399_, lean_object* v_a_2400_, lean_object* v_a_2401_, lean_object* v_a_2402_){
_start:
{
lean_object* v___f_2404_; uint8_t v___x_2405_; uint8_t v___x_2406_; lean_object* v___x_2407_; 
v___f_2404_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___closed__0));
v___x_2405_ = 0;
v___x_2406_ = 1;
v___x_2407_ = l_Lean_Meta_lambdaLetTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType_spec__0___redArg(v_e_2398_, v___f_2404_, v___x_2405_, v___x_2406_, v_a_2399_, v_a_2400_, v_a_2401_, v_a_2402_);
return v___x_2407_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType___boxed(lean_object* v_e_2408_, lean_object* v_a_2409_, lean_object* v_a_2410_, lean_object* v_a_2411_, lean_object* v_a_2412_, lean_object* v_a_2413_){
_start:
{
lean_object* v_res_2414_; 
v_res_2414_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(v_e_2408_, v_a_2409_, v_a_2410_, v_a_2411_, v_a_2412_);
lean_dec(v_a_2412_);
lean_dec_ref(v_a_2411_);
lean_dec(v_a_2410_);
lean_dec_ref(v_a_2409_);
return v_res_2414_;
}
}
static lean_object* _init_l_Lean_Meta_throwUnknownMVar___redArg___closed__1(void){
_start:
{
lean_object* v___x_2416_; lean_object* v___x_2417_; 
v___x_2416_ = ((lean_object*)(l_Lean_Meta_throwUnknownMVar___redArg___closed__0));
v___x_2417_ = l_Lean_stringToMessageData(v___x_2416_);
return v___x_2417_;
}
}
static lean_object* _init_l_Lean_Meta_throwUnknownMVar___redArg___closed__3(void){
_start:
{
lean_object* v___x_2419_; lean_object* v___x_2420_; 
v___x_2419_ = ((lean_object*)(l_Lean_Meta_throwUnknownMVar___redArg___closed__2));
v___x_2420_ = l_Lean_stringToMessageData(v___x_2419_);
return v___x_2420_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___redArg(lean_object* v_mvarId_2421_, lean_object* v_a_2422_, lean_object* v_a_2423_, lean_object* v_a_2424_, lean_object* v_a_2425_){
_start:
{
lean_object* v___x_2427_; lean_object* v___x_2428_; lean_object* v___x_2429_; lean_object* v___x_2430_; lean_object* v___x_2431_; lean_object* v___x_2432_; 
v___x_2427_ = lean_obj_once(&l_Lean_Meta_throwUnknownMVar___redArg___closed__1, &l_Lean_Meta_throwUnknownMVar___redArg___closed__1_once, _init_l_Lean_Meta_throwUnknownMVar___redArg___closed__1);
v___x_2428_ = l_Lean_MessageData_ofName(v_mvarId_2421_);
v___x_2429_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_2429_, 0, v___x_2427_);
lean_ctor_set(v___x_2429_, 1, v___x_2428_);
v___x_2430_ = lean_obj_once(&l_Lean_Meta_throwUnknownMVar___redArg___closed__3, &l_Lean_Meta_throwUnknownMVar___redArg___closed__3_once, _init_l_Lean_Meta_throwUnknownMVar___redArg___closed__3);
v___x_2431_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_2431_, 0, v___x_2429_);
lean_ctor_set(v___x_2431_, 1, v___x_2430_);
v___x_2432_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_2431_, v_a_2422_, v_a_2423_, v_a_2424_, v_a_2425_);
return v___x_2432_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___redArg___boxed(lean_object* v_mvarId_2433_, lean_object* v_a_2434_, lean_object* v_a_2435_, lean_object* v_a_2436_, lean_object* v_a_2437_, lean_object* v_a_2438_){
_start:
{
lean_object* v_res_2439_; 
v_res_2439_ = l_Lean_Meta_throwUnknownMVar___redArg(v_mvarId_2433_, v_a_2434_, v_a_2435_, v_a_2436_, v_a_2437_);
lean_dec(v_a_2437_);
lean_dec_ref(v_a_2436_);
lean_dec(v_a_2435_);
lean_dec_ref(v_a_2434_);
return v_res_2439_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar(lean_object* v_00_u03b1_2440_, lean_object* v_mvarId_2441_, lean_object* v_a_2442_, lean_object* v_a_2443_, lean_object* v_a_2444_, lean_object* v_a_2445_){
_start:
{
lean_object* v___x_2447_; 
v___x_2447_ = l_Lean_Meta_throwUnknownMVar___redArg(v_mvarId_2441_, v_a_2442_, v_a_2443_, v_a_2444_, v_a_2445_);
return v___x_2447_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_throwUnknownMVar___boxed(lean_object* v_00_u03b1_2448_, lean_object* v_mvarId_2449_, lean_object* v_a_2450_, lean_object* v_a_2451_, lean_object* v_a_2452_, lean_object* v_a_2453_, lean_object* v_a_2454_){
_start:
{
lean_object* v_res_2455_; 
v_res_2455_ = l_Lean_Meta_throwUnknownMVar(v_00_u03b1_2448_, v_mvarId_2449_, v_a_2450_, v_a_2451_, v_a_2452_, v_a_2453_);
lean_dec(v_a_2453_);
lean_dec_ref(v_a_2452_);
lean_dec(v_a_2451_);
lean_dec_ref(v_a_2450_);
return v_res_2455_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(lean_object* v_mvarId_2456_, lean_object* v_a_2457_, lean_object* v_a_2458_, lean_object* v_a_2459_, lean_object* v_a_2460_){
_start:
{
lean_object* v___x_2462_; lean_object* v_mctx_2463_; lean_object* v___x_2464_; 
v___x_2462_ = lean_st_ref_get(v_a_2458_);
v_mctx_2463_ = lean_ctor_get(v___x_2462_, 0);
lean_inc_ref(v_mctx_2463_);
lean_dec(v___x_2462_);
v___x_2464_ = l_Lean_MetavarContext_findDecl_x3f(v_mctx_2463_, v_mvarId_2456_);
lean_dec_ref(v_mctx_2463_);
if (lean_obj_tag(v___x_2464_) == 0)
{
lean_object* v___x_2465_; 
v___x_2465_ = l_Lean_Meta_throwUnknownMVar___redArg(v_mvarId_2456_, v_a_2457_, v_a_2458_, v_a_2459_, v_a_2460_);
return v___x_2465_;
}
else
{
lean_object* v_val_2466_; lean_object* v___x_2468_; uint8_t v_isShared_2469_; uint8_t v_isSharedCheck_2474_; 
lean_dec(v_mvarId_2456_);
v_val_2466_ = lean_ctor_get(v___x_2464_, 0);
v_isSharedCheck_2474_ = !lean_is_exclusive(v___x_2464_);
if (v_isSharedCheck_2474_ == 0)
{
v___x_2468_ = v___x_2464_;
v_isShared_2469_ = v_isSharedCheck_2474_;
goto v_resetjp_2467_;
}
else
{
lean_inc(v_val_2466_);
lean_dec(v___x_2464_);
v___x_2468_ = lean_box(0);
v_isShared_2469_ = v_isSharedCheck_2474_;
goto v_resetjp_2467_;
}
v_resetjp_2467_:
{
lean_object* v_type_2470_; lean_object* v___x_2472_; 
v_type_2470_ = lean_ctor_get(v_val_2466_, 2);
lean_inc_ref(v_type_2470_);
lean_dec(v_val_2466_);
if (v_isShared_2469_ == 0)
{
lean_ctor_set_tag(v___x_2468_, 0);
lean_ctor_set(v___x_2468_, 0, v_type_2470_);
v___x_2472_ = v___x_2468_;
goto v_reusejp_2471_;
}
else
{
lean_object* v_reuseFailAlloc_2473_; 
v_reuseFailAlloc_2473_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2473_, 0, v_type_2470_);
v___x_2472_ = v_reuseFailAlloc_2473_;
goto v_reusejp_2471_;
}
v_reusejp_2471_:
{
return v___x_2472_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType___boxed(lean_object* v_mvarId_2475_, lean_object* v_a_2476_, lean_object* v_a_2477_, lean_object* v_a_2478_, lean_object* v_a_2479_, lean_object* v_a_2480_){
_start:
{
lean_object* v_res_2481_; 
v_res_2481_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_2475_, v_a_2476_, v_a_2477_, v_a_2478_, v_a_2479_);
lean_dec(v_a_2479_);
lean_dec_ref(v_a_2478_);
lean_dec(v_a_2477_);
lean_dec_ref(v_a_2476_);
return v_res_2481_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(lean_object* v_fvarId_2482_, lean_object* v_a_2483_, lean_object* v_a_2484_, lean_object* v_a_2485_){
_start:
{
lean_object* v_lctx_2487_; lean_object* v___x_2488_; 
v_lctx_2487_ = lean_ctor_get(v_a_2483_, 2);
lean_inc(v_fvarId_2482_);
lean_inc_ref(v_lctx_2487_);
v___x_2488_ = lean_local_ctx_find(v_lctx_2487_, v_fvarId_2482_);
if (lean_obj_tag(v___x_2488_) == 0)
{
lean_object* v___x_2489_; 
v___x_2489_ = l_Lean_FVarId_throwUnknown___redArg(v_fvarId_2482_, v_a_2484_, v_a_2485_);
return v___x_2489_;
}
else
{
lean_object* v_val_2490_; lean_object* v___x_2492_; uint8_t v_isShared_2493_; uint8_t v_isSharedCheck_2498_; 
lean_dec(v_fvarId_2482_);
v_val_2490_ = lean_ctor_get(v___x_2488_, 0);
v_isSharedCheck_2498_ = !lean_is_exclusive(v___x_2488_);
if (v_isSharedCheck_2498_ == 0)
{
v___x_2492_ = v___x_2488_;
v_isShared_2493_ = v_isSharedCheck_2498_;
goto v_resetjp_2491_;
}
else
{
lean_inc(v_val_2490_);
lean_dec(v___x_2488_);
v___x_2492_ = lean_box(0);
v_isShared_2493_ = v_isSharedCheck_2498_;
goto v_resetjp_2491_;
}
v_resetjp_2491_:
{
lean_object* v___x_2494_; lean_object* v___x_2496_; 
v___x_2494_ = l_Lean_LocalDecl_type(v_val_2490_);
lean_dec(v_val_2490_);
if (v_isShared_2493_ == 0)
{
lean_ctor_set_tag(v___x_2492_, 0);
lean_ctor_set(v___x_2492_, 0, v___x_2494_);
v___x_2496_ = v___x_2492_;
goto v_reusejp_2495_;
}
else
{
lean_object* v_reuseFailAlloc_2497_; 
v_reuseFailAlloc_2497_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2497_, 0, v___x_2494_);
v___x_2496_ = v_reuseFailAlloc_2497_;
goto v_reusejp_2495_;
}
v_reusejp_2495_:
{
return v___x_2496_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg___boxed(lean_object* v_fvarId_2499_, lean_object* v_a_2500_, lean_object* v_a_2501_, lean_object* v_a_2502_, lean_object* v_a_2503_){
_start:
{
lean_object* v_res_2504_; 
v_res_2504_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_2499_, v_a_2500_, v_a_2501_, v_a_2502_);
lean_dec(v_a_2502_);
lean_dec_ref(v_a_2501_);
lean_dec_ref(v_a_2500_);
return v_res_2504_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType(lean_object* v_fvarId_2505_, lean_object* v_a_2506_, lean_object* v_a_2507_, lean_object* v_a_2508_, lean_object* v_a_2509_){
_start:
{
lean_object* v___x_2511_; 
v___x_2511_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_2505_, v_a_2506_, v_a_2508_, v_a_2509_);
return v___x_2511_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___boxed(lean_object* v_fvarId_2512_, lean_object* v_a_2513_, lean_object* v_a_2514_, lean_object* v_a_2515_, lean_object* v_a_2516_, lean_object* v_a_2517_){
_start:
{
lean_object* v_res_2518_; 
v_res_2518_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType(v_fvarId_2512_, v_a_2513_, v_a_2514_, v_a_2515_, v_a_2516_);
lean_dec(v_a_2516_);
lean_dec_ref(v_a_2515_);
lean_dec(v_a_2514_);
lean_dec_ref(v_a_2513_);
return v_res_2518_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0(lean_object* v_a_2519_, lean_object* v_b_2520_){
_start:
{
lean_object* v_expr_2521_; uint64_t v_configKey_2522_; lean_object* v_expr_2523_; uint64_t v_configKey_2524_; uint64_t v___x_2525_; uint64_t v___x_2526_; uint64_t v___x_2527_; uint64_t v___x_2528_; uint8_t v___x_2529_; 
v_expr_2521_ = lean_ctor_get(v_a_2519_, 0);
v_configKey_2522_ = lean_ctor_get_uint64(v_a_2519_, sizeof(void*)*1);
v_expr_2523_ = lean_ctor_get(v_b_2520_, 0);
v_configKey_2524_ = lean_ctor_get_uint64(v_b_2520_, sizeof(void*)*1);
v___x_2525_ = l_Lean_Expr_hash(v_expr_2521_);
v___x_2526_ = lean_uint64_mix_hash(v___x_2525_, v_configKey_2522_);
v___x_2527_ = l_Lean_Expr_hash(v_expr_2523_);
v___x_2528_ = lean_uint64_mix_hash(v___x_2527_, v_configKey_2524_);
v___x_2529_ = lean_uint64_dec_eq(v___x_2526_, v___x_2528_);
return v___x_2529_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0___boxed(lean_object* v_a_2530_, lean_object* v_b_2531_){
_start:
{
uint8_t v_res_2532_; lean_object* v_r_2533_; 
v_res_2532_ = l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___lam__0(v_a_2530_, v_b_2531_);
lean_dec_ref(v_b_2531_);
lean_dec_ref(v_a_2530_);
v_r_2533_ = lean_box(v_res_2532_);
return v_r_2533_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0(void){
_start:
{
lean_object* v___x_2534_; 
v___x_2534_ = l_instMonadEIO___redArg();
return v___x_2534_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1(void){
_start:
{
lean_object* v___x_2535_; lean_object* v___x_2536_; 
v___x_2535_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__0);
v___x_2536_ = l_StateRefT_x27_instMonad___redArg(v___x_2535_);
return v___x_2536_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4(void){
_start:
{
lean_object* v___x_2539_; 
v___x_2539_ = l_instMonadExceptOfEIO___redArg();
return v___x_2539_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5(void){
_start:
{
lean_object* v___x_2540_; lean_object* v___f_2541_; 
v___x_2540_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4);
v___f_2541_ = lean_alloc_closure((void*)(l_StateRefT_x27_instMonadExceptOf___redArg___lam__0___boxed), 4, 1);
lean_closure_set(v___f_2541_, 0, v___x_2540_);
return v___f_2541_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6(void){
_start:
{
lean_object* v___x_2542_; lean_object* v___f_2543_; 
v___x_2542_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__4);
v___f_2543_ = lean_alloc_closure((void*)(l_StateRefT_x27_instMonadExceptOf___redArg___lam__2), 5, 1);
lean_closure_set(v___f_2543_, 0, v___x_2542_);
return v___f_2543_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7(void){
_start:
{
lean_object* v___f_2544_; lean_object* v___f_2545_; lean_object* v___x_2546_; 
v___f_2544_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__6);
v___f_2545_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__5);
v___x_2546_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2546_, 0, v___f_2545_);
lean_ctor_set(v___x_2546_, 1, v___f_2544_);
return v___x_2546_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8(void){
_start:
{
lean_object* v___x_2547_; lean_object* v___f_2548_; 
v___x_2547_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7);
v___f_2548_ = lean_alloc_closure((void*)(l_ReaderT_instMonadExceptOf___redArg___lam__0___boxed), 4, 1);
lean_closure_set(v___f_2548_, 0, v___x_2547_);
return v___f_2548_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9(void){
_start:
{
lean_object* v___x_2549_; lean_object* v___f_2550_; 
v___x_2549_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__7);
v___f_2550_ = lean_alloc_closure((void*)(l_ReaderT_instMonadExceptOf___redArg___lam__2), 5, 1);
lean_closure_set(v___f_2550_, 0, v___x_2549_);
return v___f_2550_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10(void){
_start:
{
lean_object* v___f_2551_; lean_object* v___f_2552_; lean_object* v___x_2553_; 
v___f_2551_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__9);
v___f_2552_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__8);
v___x_2553_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2553_, 0, v___f_2552_);
lean_ctor_set(v___x_2553_, 1, v___f_2551_);
return v___x_2553_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache(lean_object* v_e_2556_, lean_object* v_inferType_2557_, lean_object* v_a_2558_, lean_object* v_a_2559_, lean_object* v_a_2560_, lean_object* v_a_2561_){
_start:
{
uint8_t v_cacheInferType_2602_; 
v_cacheInferType_2602_ = lean_ctor_get_uint8(v_a_2558_, sizeof(void*)*7 + 3);
if (v_cacheInferType_2602_ == 0)
{
lean_dec_ref(v_e_2556_);
goto v___jp_2563_;
}
else
{
uint8_t v___x_2603_; 
v___x_2603_ = l_Lean_Expr_hasMVar(v_e_2556_);
if (v___x_2603_ == 0)
{
lean_object* v___f_2604_; lean_object* v___x_2605_; lean_object* v___x_2606_; 
v___f_2604_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__11));
v___x_2605_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__12));
v___x_2606_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_2556_, v_a_2558_);
if (lean_obj_tag(v___x_2606_) == 0)
{
lean_object* v_a_2607_; lean_object* v___x_2609_; uint8_t v_isShared_2610_; uint8_t v_isSharedCheck_2734_; 
v_a_2607_ = lean_ctor_get(v___x_2606_, 0);
v_isSharedCheck_2734_ = !lean_is_exclusive(v___x_2606_);
if (v_isSharedCheck_2734_ == 0)
{
v___x_2609_ = v___x_2606_;
v_isShared_2610_ = v_isSharedCheck_2734_;
goto v_resetjp_2608_;
}
else
{
lean_inc(v_a_2607_);
lean_dec(v___x_2606_);
v___x_2609_ = lean_box(0);
v_isShared_2610_ = v_isSharedCheck_2734_;
goto v_resetjp_2608_;
}
v_resetjp_2608_:
{
lean_object* v___x_2688_; lean_object* v_cache_2689_; lean_object* v_inferType_2690_; lean_object* v___x_2691_; 
v___x_2688_ = lean_st_ref_get(v_a_2559_);
v_cache_2689_ = lean_ctor_get(v___x_2688_, 1);
lean_inc_ref(v_cache_2689_);
lean_dec(v___x_2688_);
v_inferType_2690_ = lean_ctor_get(v_cache_2689_, 0);
lean_inc_ref(v_inferType_2690_);
lean_dec_ref(v_cache_2689_);
lean_inc(v_a_2607_);
v___x_2691_ = l_Lean_PersistentHashMap_findEntry_x3f___redArg(v___f_2604_, v___x_2605_, v_inferType_2690_, v_a_2607_);
if (lean_obj_tag(v___x_2691_) == 1)
{
lean_object* v_val_2692_; lean_object* v_fst_2693_; lean_object* v_snd_2694_; lean_object* v_expr_2695_; uint64_t v_configKey_2696_; lean_object* v_expr_2697_; uint64_t v_configKey_2698_; uint8_t v___x_2699_; 
v_val_2692_ = lean_ctor_get(v___x_2691_, 0);
lean_inc(v_val_2692_);
lean_dec_ref_known(v___x_2691_, 1);
v_fst_2693_ = lean_ctor_get(v_val_2692_, 0);
lean_inc(v_fst_2693_);
v_snd_2694_ = lean_ctor_get(v_val_2692_, 1);
lean_inc(v_snd_2694_);
lean_dec(v_val_2692_);
v_expr_2695_ = lean_ctor_get(v_a_2607_, 0);
v_configKey_2696_ = lean_ctor_get_uint64(v_a_2607_, sizeof(void*)*1);
v_expr_2697_ = lean_ctor_get(v_fst_2693_, 0);
lean_inc_ref(v_expr_2697_);
v_configKey_2698_ = lean_ctor_get_uint64(v_fst_2693_, sizeof(void*)*1);
lean_dec(v_fst_2693_);
v___x_2699_ = lean_uint64_dec_eq(v_configKey_2696_, v_configKey_2698_);
if (v___x_2699_ == 0)
{
lean_dec_ref(v_expr_2697_);
lean_dec(v_snd_2694_);
lean_dec_ref(v_inferType_2690_);
lean_del_object(v___x_2609_);
goto v___jp_2652_;
}
else
{
size_t v___x_2700_; uint8_t v___x_2701_; 
v___x_2700_ = ((size_t)64ULL);
v___x_2701_ = lean_expr_equal_budgeted(v_expr_2695_, v_expr_2697_, v___x_2700_);
lean_dec_ref(v_expr_2697_);
switch(v___x_2701_)
{
case 0:
{
lean_dec(v_snd_2694_);
lean_dec_ref(v_inferType_2690_);
lean_del_object(v___x_2609_);
goto v___jp_2652_;
}
case 1:
{
lean_object* v___x_2703_; 
lean_dec_ref(v_inferType_2690_);
lean_dec(v_a_2607_);
lean_dec_ref(v_inferType_2557_);
if (v_isShared_2610_ == 0)
{
lean_ctor_set(v___x_2609_, 0, v_snd_2694_);
v___x_2703_ = v___x_2609_;
goto v_reusejp_2702_;
}
else
{
lean_object* v_reuseFailAlloc_2704_; 
v_reuseFailAlloc_2704_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2704_, 0, v_snd_2694_);
v___x_2703_ = v_reuseFailAlloc_2704_;
goto v_reusejp_2702_;
}
v_reusejp_2702_:
{
return v___x_2703_;
}
}
default: 
{
lean_object* v___x_2705_; lean_object* v___x_2706_; lean_object* v_cache_2707_; lean_object* v_mctx_2708_; lean_object* v_zetaDeltaFVarIds_2709_; lean_object* v_postponed_2710_; lean_object* v_diag_2711_; lean_object* v___x_2713_; uint8_t v_isShared_2714_; uint8_t v_isSharedCheck_2733_; 
lean_dec(v_snd_2694_);
lean_del_object(v___x_2609_);
lean_inc(v_a_2607_);
v___x_2705_ = l_Lean_PersistentHashMap_erase___redArg(v___f_2604_, v___x_2605_, v_inferType_2690_, v_a_2607_);
v___x_2706_ = lean_st_ref_take(v_a_2559_);
v_cache_2707_ = lean_ctor_get(v___x_2706_, 1);
v_mctx_2708_ = lean_ctor_get(v___x_2706_, 0);
v_zetaDeltaFVarIds_2709_ = lean_ctor_get(v___x_2706_, 2);
v_postponed_2710_ = lean_ctor_get(v___x_2706_, 3);
v_diag_2711_ = lean_ctor_get(v___x_2706_, 4);
v_isSharedCheck_2733_ = !lean_is_exclusive(v___x_2706_);
if (v_isSharedCheck_2733_ == 0)
{
v___x_2713_ = v___x_2706_;
v_isShared_2714_ = v_isSharedCheck_2733_;
goto v_resetjp_2712_;
}
else
{
lean_inc(v_diag_2711_);
lean_inc(v_postponed_2710_);
lean_inc(v_zetaDeltaFVarIds_2709_);
lean_inc(v_cache_2707_);
lean_inc(v_mctx_2708_);
lean_dec(v___x_2706_);
v___x_2713_ = lean_box(0);
v_isShared_2714_ = v_isSharedCheck_2733_;
goto v_resetjp_2712_;
}
v_resetjp_2712_:
{
lean_object* v_funInfo_2715_; lean_object* v_synthInstance_2716_; lean_object* v_whnf_2717_; lean_object* v_defEqTrans_2718_; lean_object* v_defEqPerm_2719_; lean_object* v_unfold_2720_; lean_object* v___x_2722_; uint8_t v_isShared_2723_; uint8_t v_isSharedCheck_2731_; 
v_funInfo_2715_ = lean_ctor_get(v_cache_2707_, 1);
v_synthInstance_2716_ = lean_ctor_get(v_cache_2707_, 2);
v_whnf_2717_ = lean_ctor_get(v_cache_2707_, 3);
v_defEqTrans_2718_ = lean_ctor_get(v_cache_2707_, 4);
v_defEqPerm_2719_ = lean_ctor_get(v_cache_2707_, 5);
v_unfold_2720_ = lean_ctor_get(v_cache_2707_, 6);
v_isSharedCheck_2731_ = !lean_is_exclusive(v_cache_2707_);
if (v_isSharedCheck_2731_ == 0)
{
lean_object* v_unused_2732_; 
v_unused_2732_ = lean_ctor_get(v_cache_2707_, 0);
lean_dec(v_unused_2732_);
v___x_2722_ = v_cache_2707_;
v_isShared_2723_ = v_isSharedCheck_2731_;
goto v_resetjp_2721_;
}
else
{
lean_inc(v_unfold_2720_);
lean_inc(v_defEqPerm_2719_);
lean_inc(v_defEqTrans_2718_);
lean_inc(v_whnf_2717_);
lean_inc(v_synthInstance_2716_);
lean_inc(v_funInfo_2715_);
lean_dec(v_cache_2707_);
v___x_2722_ = lean_box(0);
v_isShared_2723_ = v_isSharedCheck_2731_;
goto v_resetjp_2721_;
}
v_resetjp_2721_:
{
lean_object* v___x_2725_; 
if (v_isShared_2723_ == 0)
{
lean_ctor_set(v___x_2722_, 0, v___x_2705_);
v___x_2725_ = v___x_2722_;
goto v_reusejp_2724_;
}
else
{
lean_object* v_reuseFailAlloc_2730_; 
v_reuseFailAlloc_2730_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_2730_, 0, v___x_2705_);
lean_ctor_set(v_reuseFailAlloc_2730_, 1, v_funInfo_2715_);
lean_ctor_set(v_reuseFailAlloc_2730_, 2, v_synthInstance_2716_);
lean_ctor_set(v_reuseFailAlloc_2730_, 3, v_whnf_2717_);
lean_ctor_set(v_reuseFailAlloc_2730_, 4, v_defEqTrans_2718_);
lean_ctor_set(v_reuseFailAlloc_2730_, 5, v_defEqPerm_2719_);
lean_ctor_set(v_reuseFailAlloc_2730_, 6, v_unfold_2720_);
v___x_2725_ = v_reuseFailAlloc_2730_;
goto v_reusejp_2724_;
}
v_reusejp_2724_:
{
lean_object* v___x_2727_; 
if (v_isShared_2714_ == 0)
{
lean_ctor_set(v___x_2713_, 1, v___x_2725_);
v___x_2727_ = v___x_2713_;
goto v_reusejp_2726_;
}
else
{
lean_object* v_reuseFailAlloc_2729_; 
v_reuseFailAlloc_2729_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_2729_, 0, v_mctx_2708_);
lean_ctor_set(v_reuseFailAlloc_2729_, 1, v___x_2725_);
lean_ctor_set(v_reuseFailAlloc_2729_, 2, v_zetaDeltaFVarIds_2709_);
lean_ctor_set(v_reuseFailAlloc_2729_, 3, v_postponed_2710_);
lean_ctor_set(v_reuseFailAlloc_2729_, 4, v_diag_2711_);
v___x_2727_ = v_reuseFailAlloc_2729_;
goto v_reusejp_2726_;
}
v_reusejp_2726_:
{
lean_object* v___x_2728_; 
v___x_2728_ = lean_st_ref_put(v_a_2559_, v___x_2727_);
goto v___jp_2652_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_2691_);
lean_dec_ref(v_inferType_2690_);
lean_del_object(v___x_2609_);
goto v___jp_2652_;
}
v___jp_2611_:
{
lean_object* v___x_2612_; 
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
lean_inc(v_a_2559_);
lean_inc_ref(v_a_2558_);
v___x_2612_ = lean_apply_5(v_inferType_2557_, v_a_2558_, v_a_2559_, v_a_2560_, v_a_2561_, lean_box(0));
if (lean_obj_tag(v___x_2612_) == 0)
{
lean_object* v_a_2613_; uint8_t v___x_2614_; 
v_a_2613_ = lean_ctor_get(v___x_2612_, 0);
lean_inc(v_a_2613_);
v___x_2614_ = l_Lean_Expr_hasMVar(v_a_2613_);
if (v___x_2614_ == 0)
{
lean_object* v___x_2616_; uint8_t v_isShared_2617_; uint8_t v_isSharedCheck_2650_; 
v_isSharedCheck_2650_ = !lean_is_exclusive(v___x_2612_);
if (v_isSharedCheck_2650_ == 0)
{
lean_object* v_unused_2651_; 
v_unused_2651_ = lean_ctor_get(v___x_2612_, 0);
lean_dec(v_unused_2651_);
v___x_2616_ = v___x_2612_;
v_isShared_2617_ = v_isSharedCheck_2650_;
goto v_resetjp_2615_;
}
else
{
lean_dec(v___x_2612_);
v___x_2616_ = lean_box(0);
v_isShared_2617_ = v_isSharedCheck_2650_;
goto v_resetjp_2615_;
}
v_resetjp_2615_:
{
lean_object* v___x_2618_; lean_object* v_cache_2619_; lean_object* v_mctx_2620_; lean_object* v_zetaDeltaFVarIds_2621_; lean_object* v_postponed_2622_; lean_object* v_diag_2623_; lean_object* v___x_2625_; uint8_t v_isShared_2626_; uint8_t v_isSharedCheck_2649_; 
v___x_2618_ = lean_st_ref_take(v_a_2559_);
v_cache_2619_ = lean_ctor_get(v___x_2618_, 1);
v_mctx_2620_ = lean_ctor_get(v___x_2618_, 0);
v_zetaDeltaFVarIds_2621_ = lean_ctor_get(v___x_2618_, 2);
v_postponed_2622_ = lean_ctor_get(v___x_2618_, 3);
v_diag_2623_ = lean_ctor_get(v___x_2618_, 4);
v_isSharedCheck_2649_ = !lean_is_exclusive(v___x_2618_);
if (v_isSharedCheck_2649_ == 0)
{
v___x_2625_ = v___x_2618_;
v_isShared_2626_ = v_isSharedCheck_2649_;
goto v_resetjp_2624_;
}
else
{
lean_inc(v_diag_2623_);
lean_inc(v_postponed_2622_);
lean_inc(v_zetaDeltaFVarIds_2621_);
lean_inc(v_cache_2619_);
lean_inc(v_mctx_2620_);
lean_dec(v___x_2618_);
v___x_2625_ = lean_box(0);
v_isShared_2626_ = v_isSharedCheck_2649_;
goto v_resetjp_2624_;
}
v_resetjp_2624_:
{
lean_object* v_inferType_2627_; lean_object* v_funInfo_2628_; lean_object* v_synthInstance_2629_; lean_object* v_whnf_2630_; lean_object* v_defEqTrans_2631_; lean_object* v_defEqPerm_2632_; lean_object* v_unfold_2633_; lean_object* v___x_2635_; uint8_t v_isShared_2636_; uint8_t v_isSharedCheck_2648_; 
v_inferType_2627_ = lean_ctor_get(v_cache_2619_, 0);
v_funInfo_2628_ = lean_ctor_get(v_cache_2619_, 1);
v_synthInstance_2629_ = lean_ctor_get(v_cache_2619_, 2);
v_whnf_2630_ = lean_ctor_get(v_cache_2619_, 3);
v_defEqTrans_2631_ = lean_ctor_get(v_cache_2619_, 4);
v_defEqPerm_2632_ = lean_ctor_get(v_cache_2619_, 5);
v_unfold_2633_ = lean_ctor_get(v_cache_2619_, 6);
v_isSharedCheck_2648_ = !lean_is_exclusive(v_cache_2619_);
if (v_isSharedCheck_2648_ == 0)
{
v___x_2635_ = v_cache_2619_;
v_isShared_2636_ = v_isSharedCheck_2648_;
goto v_resetjp_2634_;
}
else
{
lean_inc(v_unfold_2633_);
lean_inc(v_defEqPerm_2632_);
lean_inc(v_defEqTrans_2631_);
lean_inc(v_whnf_2630_);
lean_inc(v_synthInstance_2629_);
lean_inc(v_funInfo_2628_);
lean_inc(v_inferType_2627_);
lean_dec(v_cache_2619_);
v___x_2635_ = lean_box(0);
v_isShared_2636_ = v_isSharedCheck_2648_;
goto v_resetjp_2634_;
}
v_resetjp_2634_:
{
lean_object* v___x_2637_; lean_object* v___x_2639_; 
lean_inc(v_a_2613_);
v___x_2637_ = l_Lean_PersistentHashMap_insert___redArg(v___f_2604_, v___x_2605_, v_inferType_2627_, v_a_2607_, v_a_2613_);
if (v_isShared_2636_ == 0)
{
lean_ctor_set(v___x_2635_, 0, v___x_2637_);
v___x_2639_ = v___x_2635_;
goto v_reusejp_2638_;
}
else
{
lean_object* v_reuseFailAlloc_2647_; 
v_reuseFailAlloc_2647_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_2647_, 0, v___x_2637_);
lean_ctor_set(v_reuseFailAlloc_2647_, 1, v_funInfo_2628_);
lean_ctor_set(v_reuseFailAlloc_2647_, 2, v_synthInstance_2629_);
lean_ctor_set(v_reuseFailAlloc_2647_, 3, v_whnf_2630_);
lean_ctor_set(v_reuseFailAlloc_2647_, 4, v_defEqTrans_2631_);
lean_ctor_set(v_reuseFailAlloc_2647_, 5, v_defEqPerm_2632_);
lean_ctor_set(v_reuseFailAlloc_2647_, 6, v_unfold_2633_);
v___x_2639_ = v_reuseFailAlloc_2647_;
goto v_reusejp_2638_;
}
v_reusejp_2638_:
{
lean_object* v___x_2641_; 
if (v_isShared_2626_ == 0)
{
lean_ctor_set(v___x_2625_, 1, v___x_2639_);
v___x_2641_ = v___x_2625_;
goto v_reusejp_2640_;
}
else
{
lean_object* v_reuseFailAlloc_2646_; 
v_reuseFailAlloc_2646_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_2646_, 0, v_mctx_2620_);
lean_ctor_set(v_reuseFailAlloc_2646_, 1, v___x_2639_);
lean_ctor_set(v_reuseFailAlloc_2646_, 2, v_zetaDeltaFVarIds_2621_);
lean_ctor_set(v_reuseFailAlloc_2646_, 3, v_postponed_2622_);
lean_ctor_set(v_reuseFailAlloc_2646_, 4, v_diag_2623_);
v___x_2641_ = v_reuseFailAlloc_2646_;
goto v_reusejp_2640_;
}
v_reusejp_2640_:
{
lean_object* v___x_2642_; lean_object* v___x_2644_; 
v___x_2642_ = lean_st_ref_put(v_a_2559_, v___x_2641_);
if (v_isShared_2617_ == 0)
{
v___x_2644_ = v___x_2616_;
goto v_reusejp_2643_;
}
else
{
lean_object* v_reuseFailAlloc_2645_; 
v_reuseFailAlloc_2645_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2645_, 0, v_a_2613_);
v___x_2644_ = v_reuseFailAlloc_2645_;
goto v_reusejp_2643_;
}
v_reusejp_2643_:
{
return v___x_2644_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_2613_);
lean_dec(v_a_2607_);
return v___x_2612_;
}
}
else
{
lean_dec(v_a_2607_);
return v___x_2612_;
}
}
v___jp_2652_:
{
lean_object* v___x_2653_; lean_object* v_toApplicative_2654_; lean_object* v_toFunctor_2655_; lean_object* v_toSeq_2656_; lean_object* v_toSeqLeft_2657_; lean_object* v_toSeqRight_2658_; lean_object* v___f_2659_; lean_object* v___f_2660_; lean_object* v___f_2661_; lean_object* v___f_2662_; lean_object* v___x_2663_; lean_object* v___f_2664_; lean_object* v___f_2665_; lean_object* v___f_2666_; lean_object* v___x_2667_; lean_object* v___x_2668_; lean_object* v___x_2669_; lean_object* v___x_2670_; lean_object* v___x_2671_; lean_object* v___x_2672_; lean_object* v___x_2673_; lean_object* v_toCold_2674_; lean_object* v_cancelTk_x3f_2675_; 
v___x_2653_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1);
v_toApplicative_2654_ = lean_ctor_get(v___x_2653_, 0);
v_toFunctor_2655_ = lean_ctor_get(v_toApplicative_2654_, 0);
v_toSeq_2656_ = lean_ctor_get(v_toApplicative_2654_, 2);
v_toSeqLeft_2657_ = lean_ctor_get(v_toApplicative_2654_, 3);
v_toSeqRight_2658_ = lean_ctor_get(v_toApplicative_2654_, 4);
v___f_2659_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__2));
v___f_2660_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__3));
lean_inc_ref_n(v_toFunctor_2655_, 2);
v___f_2661_ = lean_alloc_closure((void*)(l_ReaderT_instFunctorOfMonad___redArg___lam__0), 6, 1);
lean_closure_set(v___f_2661_, 0, v_toFunctor_2655_);
v___f_2662_ = lean_alloc_closure((void*)(l_ReaderT_instFunctorOfMonad___redArg___lam__1), 6, 1);
lean_closure_set(v___f_2662_, 0, v_toFunctor_2655_);
v___x_2663_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2663_, 0, v___f_2661_);
lean_ctor_set(v___x_2663_, 1, v___f_2662_);
lean_inc(v_toSeqRight_2658_);
v___f_2664_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__1), 6, 1);
lean_closure_set(v___f_2664_, 0, v_toSeqRight_2658_);
lean_inc(v_toSeqLeft_2657_);
v___f_2665_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__3), 6, 1);
lean_closure_set(v___f_2665_, 0, v_toSeqLeft_2657_);
lean_inc(v_toSeq_2656_);
v___f_2666_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__4), 6, 1);
lean_closure_set(v___f_2666_, 0, v_toSeq_2656_);
v___x_2667_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_2667_, 0, v___x_2663_);
lean_ctor_set(v___x_2667_, 1, v___f_2659_);
lean_ctor_set(v___x_2667_, 2, v___f_2666_);
lean_ctor_set(v___x_2667_, 3, v___f_2665_);
lean_ctor_set(v___x_2667_, 4, v___f_2664_);
v___x_2668_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2668_, 0, v___x_2667_);
lean_ctor_set(v___x_2668_, 1, v___f_2660_);
v___x_2669_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10);
v___x_2670_ = l_Lean_Core_instMonadRefCoreM;
v___x_2671_ = l_Lean_Core_instAddMessageContextCoreM;
v___x_2672_ = l_Lean_instAddErrorMessageContextOfAddMessageContextOfMonad___redArg(v___x_2671_, v___x_2668_);
v___x_2673_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_2673_, 0, v___x_2669_);
lean_ctor_set(v___x_2673_, 1, v___x_2670_);
lean_ctor_set(v___x_2673_, 2, v___x_2672_);
v_toCold_2674_ = lean_ctor_get(v_a_2560_, 0);
v_cancelTk_x3f_2675_ = lean_ctor_get(v_toCold_2674_, 10);
if (lean_obj_tag(v_cancelTk_x3f_2675_) == 1)
{
lean_object* v_val_2676_; uint8_t v___x_2677_; 
v_val_2676_ = lean_ctor_get(v_cancelTk_x3f_2675_, 0);
v___x_2677_ = l_IO_CancelToken_isSet(v_val_2676_);
if (v___x_2677_ == 0)
{
lean_dec_ref_known(v___x_2673_, 3);
goto v___jp_2611_;
}
else
{
lean_object* v___x_4224__overap_2678_; lean_object* v___x_2679_; 
v___x_4224__overap_2678_ = l_Lean_throwInterruptException___redArg(v___x_2673_);
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
v___x_2679_ = lean_apply_3(v___x_4224__overap_2678_, v_a_2560_, v_a_2561_, lean_box(0));
if (lean_obj_tag(v___x_2679_) == 0)
{
lean_dec_ref_known(v___x_2679_, 1);
goto v___jp_2611_;
}
else
{
lean_object* v_a_2680_; lean_object* v___x_2682_; uint8_t v_isShared_2683_; uint8_t v_isSharedCheck_2687_; 
lean_dec(v_a_2607_);
lean_dec_ref(v_inferType_2557_);
v_a_2680_ = lean_ctor_get(v___x_2679_, 0);
v_isSharedCheck_2687_ = !lean_is_exclusive(v___x_2679_);
if (v_isSharedCheck_2687_ == 0)
{
v___x_2682_ = v___x_2679_;
v_isShared_2683_ = v_isSharedCheck_2687_;
goto v_resetjp_2681_;
}
else
{
lean_inc(v_a_2680_);
lean_dec(v___x_2679_);
v___x_2682_ = lean_box(0);
v_isShared_2683_ = v_isSharedCheck_2687_;
goto v_resetjp_2681_;
}
v_resetjp_2681_:
{
lean_object* v___x_2685_; 
if (v_isShared_2683_ == 0)
{
v___x_2685_ = v___x_2682_;
goto v_reusejp_2684_;
}
else
{
lean_object* v_reuseFailAlloc_2686_; 
v_reuseFailAlloc_2686_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2686_, 0, v_a_2680_);
v___x_2685_ = v_reuseFailAlloc_2686_;
goto v_reusejp_2684_;
}
v_reusejp_2684_:
{
return v___x_2685_;
}
}
}
}
}
else
{
lean_dec_ref_known(v___x_2673_, 3);
goto v___jp_2611_;
}
}
}
}
else
{
lean_object* v_a_2735_; lean_object* v___x_2737_; uint8_t v_isShared_2738_; uint8_t v_isSharedCheck_2742_; 
lean_dec_ref(v_inferType_2557_);
v_a_2735_ = lean_ctor_get(v___x_2606_, 0);
v_isSharedCheck_2742_ = !lean_is_exclusive(v___x_2606_);
if (v_isSharedCheck_2742_ == 0)
{
v___x_2737_ = v___x_2606_;
v_isShared_2738_ = v_isSharedCheck_2742_;
goto v_resetjp_2736_;
}
else
{
lean_inc(v_a_2735_);
lean_dec(v___x_2606_);
v___x_2737_ = lean_box(0);
v_isShared_2738_ = v_isSharedCheck_2742_;
goto v_resetjp_2736_;
}
v_resetjp_2736_:
{
lean_object* v___x_2740_; 
if (v_isShared_2738_ == 0)
{
v___x_2740_ = v___x_2737_;
goto v_reusejp_2739_;
}
else
{
lean_object* v_reuseFailAlloc_2741_; 
v_reuseFailAlloc_2741_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2741_, 0, v_a_2735_);
v___x_2740_ = v_reuseFailAlloc_2741_;
goto v_reusejp_2739_;
}
v_reusejp_2739_:
{
return v___x_2740_;
}
}
}
}
else
{
lean_dec_ref(v_e_2556_);
goto v___jp_2563_;
}
}
v___jp_2563_:
{
lean_object* v___x_2564_; lean_object* v_toApplicative_2565_; lean_object* v_toFunctor_2566_; lean_object* v_toSeq_2567_; lean_object* v_toSeqLeft_2568_; lean_object* v_toSeqRight_2569_; lean_object* v___f_2570_; lean_object* v___f_2571_; lean_object* v___f_2572_; lean_object* v___f_2573_; lean_object* v___x_2574_; lean_object* v___f_2575_; lean_object* v___f_2576_; lean_object* v___f_2577_; lean_object* v___x_2578_; lean_object* v___x_2579_; lean_object* v___x_2580_; lean_object* v___x_2581_; lean_object* v___x_2582_; lean_object* v___x_2583_; lean_object* v___x_2584_; lean_object* v_toCold_2585_; lean_object* v_cancelTk_x3f_2586_; 
v___x_2564_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__1);
v_toApplicative_2565_ = lean_ctor_get(v___x_2564_, 0);
v_toFunctor_2566_ = lean_ctor_get(v_toApplicative_2565_, 0);
v_toSeq_2567_ = lean_ctor_get(v_toApplicative_2565_, 2);
v_toSeqLeft_2568_ = lean_ctor_get(v_toApplicative_2565_, 3);
v_toSeqRight_2569_ = lean_ctor_get(v_toApplicative_2565_, 4);
v___f_2570_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__2));
v___f_2571_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__3));
lean_inc_ref_n(v_toFunctor_2566_, 2);
v___f_2572_ = lean_alloc_closure((void*)(l_ReaderT_instFunctorOfMonad___redArg___lam__0), 6, 1);
lean_closure_set(v___f_2572_, 0, v_toFunctor_2566_);
v___f_2573_ = lean_alloc_closure((void*)(l_ReaderT_instFunctorOfMonad___redArg___lam__1), 6, 1);
lean_closure_set(v___f_2573_, 0, v_toFunctor_2566_);
v___x_2574_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2574_, 0, v___f_2572_);
lean_ctor_set(v___x_2574_, 1, v___f_2573_);
lean_inc(v_toSeqRight_2569_);
v___f_2575_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__1), 6, 1);
lean_closure_set(v___f_2575_, 0, v_toSeqRight_2569_);
lean_inc(v_toSeqLeft_2568_);
v___f_2576_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__3), 6, 1);
lean_closure_set(v___f_2576_, 0, v_toSeqLeft_2568_);
lean_inc(v_toSeq_2567_);
v___f_2577_ = lean_alloc_closure((void*)(l_ReaderT_instApplicativeOfMonad___redArg___lam__4), 6, 1);
lean_closure_set(v___f_2577_, 0, v_toSeq_2567_);
v___x_2578_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v___x_2578_, 0, v___x_2574_);
lean_ctor_set(v___x_2578_, 1, v___f_2570_);
lean_ctor_set(v___x_2578_, 2, v___f_2577_);
lean_ctor_set(v___x_2578_, 3, v___f_2576_);
lean_ctor_set(v___x_2578_, 4, v___f_2575_);
v___x_2579_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_2579_, 0, v___x_2578_);
lean_ctor_set(v___x_2579_, 1, v___f_2571_);
v___x_2580_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10, &l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___closed__10);
v___x_2581_ = l_Lean_Core_instMonadRefCoreM;
v___x_2582_ = l_Lean_Core_instAddMessageContextCoreM;
v___x_2583_ = l_Lean_instAddErrorMessageContextOfAddMessageContextOfMonad___redArg(v___x_2582_, v___x_2579_);
v___x_2584_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_2584_, 0, v___x_2580_);
lean_ctor_set(v___x_2584_, 1, v___x_2581_);
lean_ctor_set(v___x_2584_, 2, v___x_2583_);
v_toCold_2585_ = lean_ctor_get(v_a_2560_, 0);
v_cancelTk_x3f_2586_ = lean_ctor_get(v_toCold_2585_, 10);
if (lean_obj_tag(v_cancelTk_x3f_2586_) == 1)
{
lean_object* v_val_2587_; uint8_t v___x_2588_; 
v_val_2587_ = lean_ctor_get(v_cancelTk_x3f_2586_, 0);
v___x_2588_ = l_IO_CancelToken_isSet(v_val_2587_);
if (v___x_2588_ == 0)
{
lean_object* v___x_2589_; 
lean_dec_ref_known(v___x_2584_, 3);
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
lean_inc(v_a_2559_);
lean_inc_ref(v_a_2558_);
v___x_2589_ = lean_apply_5(v_inferType_2557_, v_a_2558_, v_a_2559_, v_a_2560_, v_a_2561_, lean_box(0));
return v___x_2589_;
}
else
{
lean_object* v___x_4199__overap_2590_; lean_object* v___x_2591_; 
v___x_4199__overap_2590_ = l_Lean_throwInterruptException___redArg(v___x_2584_);
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
v___x_2591_ = lean_apply_3(v___x_4199__overap_2590_, v_a_2560_, v_a_2561_, lean_box(0));
if (lean_obj_tag(v___x_2591_) == 0)
{
lean_object* v___x_2592_; 
lean_dec_ref_known(v___x_2591_, 1);
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
lean_inc(v_a_2559_);
lean_inc_ref(v_a_2558_);
v___x_2592_ = lean_apply_5(v_inferType_2557_, v_a_2558_, v_a_2559_, v_a_2560_, v_a_2561_, lean_box(0));
return v___x_2592_;
}
else
{
lean_object* v_a_2593_; lean_object* v___x_2595_; uint8_t v_isShared_2596_; uint8_t v_isSharedCheck_2600_; 
lean_dec_ref(v_inferType_2557_);
v_a_2593_ = lean_ctor_get(v___x_2591_, 0);
v_isSharedCheck_2600_ = !lean_is_exclusive(v___x_2591_);
if (v_isSharedCheck_2600_ == 0)
{
v___x_2595_ = v___x_2591_;
v_isShared_2596_ = v_isSharedCheck_2600_;
goto v_resetjp_2594_;
}
else
{
lean_inc(v_a_2593_);
lean_dec(v___x_2591_);
v___x_2595_ = lean_box(0);
v_isShared_2596_ = v_isSharedCheck_2600_;
goto v_resetjp_2594_;
}
v_resetjp_2594_:
{
lean_object* v___x_2598_; 
if (v_isShared_2596_ == 0)
{
v___x_2598_ = v___x_2595_;
goto v_reusejp_2597_;
}
else
{
lean_object* v_reuseFailAlloc_2599_; 
v_reuseFailAlloc_2599_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2599_, 0, v_a_2593_);
v___x_2598_ = v_reuseFailAlloc_2599_;
goto v_reusejp_2597_;
}
v_reusejp_2597_:
{
return v___x_2598_;
}
}
}
}
}
else
{
lean_object* v___x_2601_; 
lean_dec_ref_known(v___x_2584_, 3);
lean_inc(v_a_2561_);
lean_inc_ref(v_a_2560_);
lean_inc(v_a_2559_);
lean_inc_ref(v_a_2558_);
v___x_2601_ = lean_apply_5(v_inferType_2557_, v_a_2558_, v_a_2559_, v_a_2560_, v_a_2561_, lean_box(0));
return v___x_2601_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache___boxed(lean_object* v_e_2743_, lean_object* v_inferType_2744_, lean_object* v_a_2745_, lean_object* v_a_2746_, lean_object* v_a_2747_, lean_object* v_a_2748_, lean_object* v_a_2749_){
_start:
{
lean_object* v_res_2750_; 
v_res_2750_ = l___private_Lean_Meta_InferType_0__Lean_Meta_checkInferTypeCache(v_e_2743_, v_inferType_2744_, v_a_2745_, v_a_2746_, v_a_2747_, v_a_2748_);
lean_dec(v_a_2748_);
lean_dec_ref(v_a_2747_);
lean_dec(v_a_2746_);
lean_dec_ref(v_a_2745_);
return v_res_2750_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___lam__0(lean_object* v_x_2751_, lean_object* v___y_2752_, lean_object* v___y_2753_, lean_object* v___y_2754_, lean_object* v___y_2755_){
_start:
{
lean_object* v___x_2804_; uint8_t v_beta_2805_; 
v___x_2804_ = l_Lean_Meta_Context_config(v___y_2752_);
v_beta_2805_ = lean_ctor_get_uint8(v___x_2804_, 13);
if (v_beta_2805_ == 0)
{
lean_dec_ref(v___x_2804_);
goto v___jp_2757_;
}
else
{
uint8_t v_iota_2806_; 
v_iota_2806_ = lean_ctor_get_uint8(v___x_2804_, 12);
if (v_iota_2806_ == 0)
{
lean_dec_ref(v___x_2804_);
goto v___jp_2757_;
}
else
{
uint8_t v_zeta_2807_; 
v_zeta_2807_ = lean_ctor_get_uint8(v___x_2804_, 15);
if (v_zeta_2807_ == 0)
{
lean_dec_ref(v___x_2804_);
goto v___jp_2757_;
}
else
{
uint8_t v_zetaHave_2808_; 
v_zetaHave_2808_ = lean_ctor_get_uint8(v___x_2804_, 18);
if (v_zetaHave_2808_ == 0)
{
lean_dec_ref(v___x_2804_);
goto v___jp_2757_;
}
else
{
uint8_t v_zetaDelta_2809_; 
v_zetaDelta_2809_ = lean_ctor_get_uint8(v___x_2804_, 16);
if (v_zetaDelta_2809_ == 0)
{
lean_dec_ref(v___x_2804_);
goto v___jp_2757_;
}
else
{
uint8_t v_etaStruct_2810_; uint8_t v_proj_2811_; lean_object* v___x_2812_; lean_object* v___x_2813_; lean_object* v___x_2814_; uint8_t v___x_2815_; 
v_etaStruct_2810_ = lean_ctor_get_uint8(v___x_2804_, 10);
v_proj_2811_ = lean_ctor_get_uint8(v___x_2804_, 14);
lean_dec_ref(v___x_2804_);
v___x_2812_ = lean_box(v_proj_2811_);
v___x_2813_ = lean_obj_tag_nat(v___x_2812_);
lean_dec(v___x_2812_);
v___x_2814_ = lean_unsigned_to_nat(2u);
v___x_2815_ = lean_nat_dec_eq(v___x_2813_, v___x_2814_);
if (v___x_2815_ == 0)
{
goto v___jp_2757_;
}
else
{
uint8_t v___x_2816_; uint8_t v___x_2817_; 
v___x_2816_ = 0;
v___x_2817_ = l_Lean_Meta_instBEqEtaStructMode_beq(v_etaStruct_2810_, v___x_2816_);
if (v___x_2817_ == 0)
{
goto v___jp_2757_;
}
else
{
lean_object* v___x_2818_; 
v___x_2818_ = lean_apply_5(v_x_2751_, v___y_2752_, v___y_2753_, v___y_2754_, v___y_2755_, lean_box(0));
return v___x_2818_;
}
}
}
}
}
}
}
v___jp_2757_:
{
lean_object* v___x_2758_; uint8_t v_foApprox_2759_; uint8_t v_ctxApprox_2760_; uint8_t v_quasiPatternApprox_2761_; uint8_t v_constApprox_2762_; uint8_t v_isDefEqStuckEx_2763_; uint8_t v_unificationHints_2764_; uint8_t v_proofIrrelevance_2765_; uint8_t v_assignSyntheticOpaque_2766_; uint8_t v_offsetCnstrs_2767_; uint8_t v_transparency_2768_; uint8_t v_univApprox_2769_; uint8_t v_zetaUnused_2770_; uint8_t v_canUnfoldPredicateConfig_2771_; uint8_t v_stringLitToCtor_2772_; lean_object* v___x_2774_; uint8_t v_isShared_2775_; uint8_t v_isSharedCheck_2803_; 
v___x_2758_ = l_Lean_Meta_Context_config(v___y_2752_);
v_foApprox_2759_ = lean_ctor_get_uint8(v___x_2758_, 0);
v_ctxApprox_2760_ = lean_ctor_get_uint8(v___x_2758_, 1);
v_quasiPatternApprox_2761_ = lean_ctor_get_uint8(v___x_2758_, 2);
v_constApprox_2762_ = lean_ctor_get_uint8(v___x_2758_, 3);
v_isDefEqStuckEx_2763_ = lean_ctor_get_uint8(v___x_2758_, 4);
v_unificationHints_2764_ = lean_ctor_get_uint8(v___x_2758_, 5);
v_proofIrrelevance_2765_ = lean_ctor_get_uint8(v___x_2758_, 6);
v_assignSyntheticOpaque_2766_ = lean_ctor_get_uint8(v___x_2758_, 7);
v_offsetCnstrs_2767_ = lean_ctor_get_uint8(v___x_2758_, 8);
v_transparency_2768_ = lean_ctor_get_uint8(v___x_2758_, 9);
v_univApprox_2769_ = lean_ctor_get_uint8(v___x_2758_, 11);
v_zetaUnused_2770_ = lean_ctor_get_uint8(v___x_2758_, 17);
v_canUnfoldPredicateConfig_2771_ = lean_ctor_get_uint8(v___x_2758_, 19);
v_stringLitToCtor_2772_ = lean_ctor_get_uint8(v___x_2758_, 20);
v_isSharedCheck_2803_ = !lean_is_exclusive(v___x_2758_);
if (v_isSharedCheck_2803_ == 0)
{
v___x_2774_ = v___x_2758_;
v_isShared_2775_ = v_isSharedCheck_2803_;
goto v_resetjp_2773_;
}
else
{
lean_dec(v___x_2758_);
v___x_2774_ = lean_box(0);
v_isShared_2775_ = v_isSharedCheck_2803_;
goto v_resetjp_2773_;
}
v_resetjp_2773_:
{
uint8_t v___x_2776_; uint8_t v___x_2777_; uint8_t v___x_2778_; lean_object* v___x_2780_; 
v___x_2776_ = 1;
v___x_2777_ = 0;
v___x_2778_ = 2;
if (v_isShared_2775_ == 0)
{
v___x_2780_ = v___x_2774_;
goto v_reusejp_2779_;
}
else
{
lean_object* v_reuseFailAlloc_2802_; 
v_reuseFailAlloc_2802_ = lean_alloc_ctor(0, 0, 21);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 0, v_foApprox_2759_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 1, v_ctxApprox_2760_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 2, v_quasiPatternApprox_2761_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 3, v_constApprox_2762_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 4, v_isDefEqStuckEx_2763_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 5, v_unificationHints_2764_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 6, v_proofIrrelevance_2765_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 7, v_assignSyntheticOpaque_2766_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 8, v_offsetCnstrs_2767_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 9, v_transparency_2768_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 11, v_univApprox_2769_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 17, v_zetaUnused_2770_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 19, v_canUnfoldPredicateConfig_2771_);
lean_ctor_set_uint8(v_reuseFailAlloc_2802_, 20, v_stringLitToCtor_2772_);
v___x_2780_ = v_reuseFailAlloc_2802_;
goto v_reusejp_2779_;
}
v_reusejp_2779_:
{
uint8_t v_trackZetaDelta_2781_; lean_object* v_zetaDeltaSet_2782_; lean_object* v_lctx_2783_; lean_object* v_localInstances_2784_; lean_object* v_defEqCtx_x3f_2785_; lean_object* v_synthPendingDepth_2786_; lean_object* v_customCanUnfoldPredicate_x3f_2787_; uint8_t v_univApprox_2788_; uint8_t v_inTypeClassResolution_2789_; uint8_t v_cacheInferType_2790_; lean_object* v___x_2792_; uint8_t v_isShared_2793_; uint8_t v_isSharedCheck_2800_; 
lean_ctor_set_uint8(v___x_2780_, 10, v___x_2777_);
lean_ctor_set_uint8(v___x_2780_, 12, v___x_2776_);
lean_ctor_set_uint8(v___x_2780_, 13, v___x_2776_);
lean_ctor_set_uint8(v___x_2780_, 14, v___x_2778_);
lean_ctor_set_uint8(v___x_2780_, 15, v___x_2776_);
lean_ctor_set_uint8(v___x_2780_, 16, v___x_2776_);
lean_ctor_set_uint8(v___x_2780_, 18, v___x_2776_);
v_trackZetaDelta_2781_ = lean_ctor_get_uint8(v___y_2752_, sizeof(void*)*7);
v_zetaDeltaSet_2782_ = lean_ctor_get(v___y_2752_, 1);
v_lctx_2783_ = lean_ctor_get(v___y_2752_, 2);
v_localInstances_2784_ = lean_ctor_get(v___y_2752_, 3);
v_defEqCtx_x3f_2785_ = lean_ctor_get(v___y_2752_, 4);
v_synthPendingDepth_2786_ = lean_ctor_get(v___y_2752_, 5);
v_customCanUnfoldPredicate_x3f_2787_ = lean_ctor_get(v___y_2752_, 6);
v_univApprox_2788_ = lean_ctor_get_uint8(v___y_2752_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_2789_ = lean_ctor_get_uint8(v___y_2752_, sizeof(void*)*7 + 2);
v_cacheInferType_2790_ = lean_ctor_get_uint8(v___y_2752_, sizeof(void*)*7 + 3);
v_isSharedCheck_2800_ = !lean_is_exclusive(v___y_2752_);
if (v_isSharedCheck_2800_ == 0)
{
lean_object* v_unused_2801_; 
v_unused_2801_ = lean_ctor_get(v___y_2752_, 0);
lean_dec(v_unused_2801_);
v___x_2792_ = v___y_2752_;
v_isShared_2793_ = v_isSharedCheck_2800_;
goto v_resetjp_2791_;
}
else
{
lean_inc(v_customCanUnfoldPredicate_x3f_2787_);
lean_inc(v_synthPendingDepth_2786_);
lean_inc(v_defEqCtx_x3f_2785_);
lean_inc(v_localInstances_2784_);
lean_inc(v_lctx_2783_);
lean_inc(v_zetaDeltaSet_2782_);
lean_dec(v___y_2752_);
v___x_2792_ = lean_box(0);
v_isShared_2793_ = v_isSharedCheck_2800_;
goto v_resetjp_2791_;
}
v_resetjp_2791_:
{
uint64_t v___x_2794_; lean_object* v___x_2795_; lean_object* v___x_2797_; 
v___x_2794_ = l___private_Lean_Meta_Basic_0__Lean_Meta_Config_toKey(v___x_2780_);
v___x_2795_ = lean_alloc_ctor(0, 1, 8);
lean_ctor_set(v___x_2795_, 0, v___x_2780_);
lean_ctor_set_uint64(v___x_2795_, sizeof(void*)*1, v___x_2794_);
if (v_isShared_2793_ == 0)
{
lean_ctor_set(v___x_2792_, 0, v___x_2795_);
v___x_2797_ = v___x_2792_;
goto v_reusejp_2796_;
}
else
{
lean_object* v_reuseFailAlloc_2799_; 
v_reuseFailAlloc_2799_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v_reuseFailAlloc_2799_, 0, v___x_2795_);
lean_ctor_set(v_reuseFailAlloc_2799_, 1, v_zetaDeltaSet_2782_);
lean_ctor_set(v_reuseFailAlloc_2799_, 2, v_lctx_2783_);
lean_ctor_set(v_reuseFailAlloc_2799_, 3, v_localInstances_2784_);
lean_ctor_set(v_reuseFailAlloc_2799_, 4, v_defEqCtx_x3f_2785_);
lean_ctor_set(v_reuseFailAlloc_2799_, 5, v_synthPendingDepth_2786_);
lean_ctor_set(v_reuseFailAlloc_2799_, 6, v_customCanUnfoldPredicate_x3f_2787_);
lean_ctor_set_uint8(v_reuseFailAlloc_2799_, sizeof(void*)*7, v_trackZetaDelta_2781_);
lean_ctor_set_uint8(v_reuseFailAlloc_2799_, sizeof(void*)*7 + 1, v_univApprox_2788_);
lean_ctor_set_uint8(v_reuseFailAlloc_2799_, sizeof(void*)*7 + 2, v_inTypeClassResolution_2789_);
lean_ctor_set_uint8(v_reuseFailAlloc_2799_, sizeof(void*)*7 + 3, v_cacheInferType_2790_);
v___x_2797_ = v_reuseFailAlloc_2799_;
goto v_reusejp_2796_;
}
v_reusejp_2796_:
{
lean_object* v___x_2798_; 
v___x_2798_ = lean_apply_5(v_x_2751_, v___x_2797_, v___y_2753_, v___y_2754_, v___y_2755_, lean_box(0));
return v___x_2798_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___lam__0___boxed(lean_object* v_x_2819_, lean_object* v___y_2820_, lean_object* v___y_2821_, lean_object* v___y_2822_, lean_object* v___y_2823_, lean_object* v___y_2824_){
_start:
{
lean_object* v_res_2825_; 
v_res_2825_ = l_Lean_Meta_withInferTypeConfig___redArg___lam__0(v_x_2819_, v___y_2820_, v___y_2821_, v___y_2822_, v___y_2823_);
return v_res_2825_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg(lean_object* v_x_2826_, lean_object* v_a_2827_, lean_object* v_a_2828_, lean_object* v_a_2829_, lean_object* v_a_2830_){
_start:
{
lean_object* v___y_2833_; lean_object* v___x_2850_; uint8_t v_transparency_2851_; uint8_t v___x_2852_; uint8_t v___x_2853_; 
v___x_2850_ = l_Lean_Meta_Context_config(v_a_2827_);
v_transparency_2851_ = lean_ctor_get_uint8(v___x_2850_, 9);
lean_dec_ref(v___x_2850_);
v___x_2852_ = 1;
v___x_2853_ = l_Lean_Meta_TransparencyMode_lt(v_transparency_2851_, v___x_2852_);
if (v___x_2853_ == 0)
{
lean_object* v___x_2854_; 
lean_inc(v_a_2830_);
lean_inc_ref(v_a_2829_);
lean_inc(v_a_2828_);
lean_inc_ref(v_a_2827_);
v___x_2854_ = l_Lean_Meta_withInferTypeConfig___redArg___lam__0(v_x_2826_, v_a_2827_, v_a_2828_, v_a_2829_, v_a_2830_);
v___y_2833_ = v___x_2854_;
goto v___jp_2832_;
}
else
{
lean_object* v_keyedConfig_2855_; uint8_t v_trackZetaDelta_2856_; lean_object* v_zetaDeltaSet_2857_; lean_object* v_lctx_2858_; lean_object* v_localInstances_2859_; lean_object* v_defEqCtx_x3f_2860_; lean_object* v_synthPendingDepth_2861_; lean_object* v_customCanUnfoldPredicate_x3f_2862_; uint8_t v_univApprox_2863_; uint8_t v_inTypeClassResolution_2864_; uint8_t v_cacheInferType_2865_; lean_object* v___x_2866_; lean_object* v___x_2867_; lean_object* v___x_2868_; 
v_keyedConfig_2855_ = lean_ctor_get(v_a_2827_, 0);
v_trackZetaDelta_2856_ = lean_ctor_get_uint8(v_a_2827_, sizeof(void*)*7);
v_zetaDeltaSet_2857_ = lean_ctor_get(v_a_2827_, 1);
v_lctx_2858_ = lean_ctor_get(v_a_2827_, 2);
v_localInstances_2859_ = lean_ctor_get(v_a_2827_, 3);
v_defEqCtx_x3f_2860_ = lean_ctor_get(v_a_2827_, 4);
v_synthPendingDepth_2861_ = lean_ctor_get(v_a_2827_, 5);
v_customCanUnfoldPredicate_x3f_2862_ = lean_ctor_get(v_a_2827_, 6);
v_univApprox_2863_ = lean_ctor_get_uint8(v_a_2827_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_2864_ = lean_ctor_get_uint8(v_a_2827_, sizeof(void*)*7 + 2);
v_cacheInferType_2865_ = lean_ctor_get_uint8(v_a_2827_, sizeof(void*)*7 + 3);
lean_inc_ref(v_keyedConfig_2855_);
v___x_2866_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_2852_, v_keyedConfig_2855_);
lean_inc(v_customCanUnfoldPredicate_x3f_2862_);
lean_inc(v_synthPendingDepth_2861_);
lean_inc(v_defEqCtx_x3f_2860_);
lean_inc_ref(v_localInstances_2859_);
lean_inc_ref(v_lctx_2858_);
lean_inc(v_zetaDeltaSet_2857_);
v___x_2867_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_2867_, 0, v___x_2866_);
lean_ctor_set(v___x_2867_, 1, v_zetaDeltaSet_2857_);
lean_ctor_set(v___x_2867_, 2, v_lctx_2858_);
lean_ctor_set(v___x_2867_, 3, v_localInstances_2859_);
lean_ctor_set(v___x_2867_, 4, v_defEqCtx_x3f_2860_);
lean_ctor_set(v___x_2867_, 5, v_synthPendingDepth_2861_);
lean_ctor_set(v___x_2867_, 6, v_customCanUnfoldPredicate_x3f_2862_);
lean_ctor_set_uint8(v___x_2867_, sizeof(void*)*7, v_trackZetaDelta_2856_);
lean_ctor_set_uint8(v___x_2867_, sizeof(void*)*7 + 1, v_univApprox_2863_);
lean_ctor_set_uint8(v___x_2867_, sizeof(void*)*7 + 2, v_inTypeClassResolution_2864_);
lean_ctor_set_uint8(v___x_2867_, sizeof(void*)*7 + 3, v_cacheInferType_2865_);
lean_inc(v_a_2830_);
lean_inc_ref(v_a_2829_);
lean_inc(v_a_2828_);
v___x_2868_ = l_Lean_Meta_withInferTypeConfig___redArg___lam__0(v_x_2826_, v___x_2867_, v_a_2828_, v_a_2829_, v_a_2830_);
v___y_2833_ = v___x_2868_;
goto v___jp_2832_;
}
v___jp_2832_:
{
if (lean_obj_tag(v___y_2833_) == 0)
{
lean_object* v_a_2834_; lean_object* v___x_2836_; uint8_t v_isShared_2837_; uint8_t v_isSharedCheck_2841_; 
v_a_2834_ = lean_ctor_get(v___y_2833_, 0);
v_isSharedCheck_2841_ = !lean_is_exclusive(v___y_2833_);
if (v_isSharedCheck_2841_ == 0)
{
v___x_2836_ = v___y_2833_;
v_isShared_2837_ = v_isSharedCheck_2841_;
goto v_resetjp_2835_;
}
else
{
lean_inc(v_a_2834_);
lean_dec(v___y_2833_);
v___x_2836_ = lean_box(0);
v_isShared_2837_ = v_isSharedCheck_2841_;
goto v_resetjp_2835_;
}
v_resetjp_2835_:
{
lean_object* v___x_2839_; 
if (v_isShared_2837_ == 0)
{
v___x_2839_ = v___x_2836_;
goto v_reusejp_2838_;
}
else
{
lean_object* v_reuseFailAlloc_2840_; 
v_reuseFailAlloc_2840_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2840_, 0, v_a_2834_);
v___x_2839_ = v_reuseFailAlloc_2840_;
goto v_reusejp_2838_;
}
v_reusejp_2838_:
{
return v___x_2839_;
}
}
}
else
{
lean_object* v_a_2842_; lean_object* v___x_2844_; uint8_t v_isShared_2845_; uint8_t v_isSharedCheck_2849_; 
v_a_2842_ = lean_ctor_get(v___y_2833_, 0);
v_isSharedCheck_2849_ = !lean_is_exclusive(v___y_2833_);
if (v_isSharedCheck_2849_ == 0)
{
v___x_2844_ = v___y_2833_;
v_isShared_2845_ = v_isSharedCheck_2849_;
goto v_resetjp_2843_;
}
else
{
lean_inc(v_a_2842_);
lean_dec(v___y_2833_);
v___x_2844_ = lean_box(0);
v_isShared_2845_ = v_isSharedCheck_2849_;
goto v_resetjp_2843_;
}
v_resetjp_2843_:
{
lean_object* v___x_2847_; 
if (v_isShared_2845_ == 0)
{
v___x_2847_ = v___x_2844_;
goto v_reusejp_2846_;
}
else
{
lean_object* v_reuseFailAlloc_2848_; 
v_reuseFailAlloc_2848_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2848_, 0, v_a_2842_);
v___x_2847_ = v_reuseFailAlloc_2848_;
goto v_reusejp_2846_;
}
v_reusejp_2846_:
{
return v___x_2847_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___redArg___boxed(lean_object* v_x_2869_, lean_object* v_a_2870_, lean_object* v_a_2871_, lean_object* v_a_2872_, lean_object* v_a_2873_, lean_object* v_a_2874_){
_start:
{
lean_object* v_res_2875_; 
v_res_2875_ = l_Lean_Meta_withInferTypeConfig___redArg(v_x_2869_, v_a_2870_, v_a_2871_, v_a_2872_, v_a_2873_);
lean_dec(v_a_2873_);
lean_dec_ref(v_a_2872_);
lean_dec(v_a_2871_);
lean_dec_ref(v_a_2870_);
return v_res_2875_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig(lean_object* v_00_u03b1_2876_, lean_object* v_x_2877_, lean_object* v_a_2878_, lean_object* v_a_2879_, lean_object* v_a_2880_, lean_object* v_a_2881_){
_start:
{
lean_object* v___y_2884_; lean_object* v___x_2901_; uint8_t v_transparency_2902_; uint8_t v___x_2903_; uint8_t v___x_2904_; 
v___x_2901_ = l_Lean_Meta_Context_config(v_a_2878_);
v_transparency_2902_ = lean_ctor_get_uint8(v___x_2901_, 9);
lean_dec_ref(v___x_2901_);
v___x_2903_ = 1;
v___x_2904_ = l_Lean_Meta_TransparencyMode_lt(v_transparency_2902_, v___x_2903_);
if (v___x_2904_ == 0)
{
lean_object* v___x_2905_; 
lean_inc(v_a_2881_);
lean_inc_ref(v_a_2880_);
lean_inc(v_a_2879_);
lean_inc_ref(v_a_2878_);
v___x_2905_ = l_Lean_Meta_withInferTypeConfig___redArg___lam__0(v_x_2877_, v_a_2878_, v_a_2879_, v_a_2880_, v_a_2881_);
v___y_2884_ = v___x_2905_;
goto v___jp_2883_;
}
else
{
lean_object* v_keyedConfig_2906_; uint8_t v_trackZetaDelta_2907_; lean_object* v_zetaDeltaSet_2908_; lean_object* v_lctx_2909_; lean_object* v_localInstances_2910_; lean_object* v_defEqCtx_x3f_2911_; lean_object* v_synthPendingDepth_2912_; lean_object* v_customCanUnfoldPredicate_x3f_2913_; uint8_t v_univApprox_2914_; uint8_t v_inTypeClassResolution_2915_; uint8_t v_cacheInferType_2916_; lean_object* v___x_2917_; lean_object* v___x_2918_; lean_object* v___x_2919_; 
v_keyedConfig_2906_ = lean_ctor_get(v_a_2878_, 0);
v_trackZetaDelta_2907_ = lean_ctor_get_uint8(v_a_2878_, sizeof(void*)*7);
v_zetaDeltaSet_2908_ = lean_ctor_get(v_a_2878_, 1);
v_lctx_2909_ = lean_ctor_get(v_a_2878_, 2);
v_localInstances_2910_ = lean_ctor_get(v_a_2878_, 3);
v_defEqCtx_x3f_2911_ = lean_ctor_get(v_a_2878_, 4);
v_synthPendingDepth_2912_ = lean_ctor_get(v_a_2878_, 5);
v_customCanUnfoldPredicate_x3f_2913_ = lean_ctor_get(v_a_2878_, 6);
v_univApprox_2914_ = lean_ctor_get_uint8(v_a_2878_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_2915_ = lean_ctor_get_uint8(v_a_2878_, sizeof(void*)*7 + 2);
v_cacheInferType_2916_ = lean_ctor_get_uint8(v_a_2878_, sizeof(void*)*7 + 3);
lean_inc_ref(v_keyedConfig_2906_);
v___x_2917_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_2903_, v_keyedConfig_2906_);
lean_inc(v_customCanUnfoldPredicate_x3f_2913_);
lean_inc(v_synthPendingDepth_2912_);
lean_inc(v_defEqCtx_x3f_2911_);
lean_inc_ref(v_localInstances_2910_);
lean_inc_ref(v_lctx_2909_);
lean_inc(v_zetaDeltaSet_2908_);
v___x_2918_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v___x_2918_, 0, v___x_2917_);
lean_ctor_set(v___x_2918_, 1, v_zetaDeltaSet_2908_);
lean_ctor_set(v___x_2918_, 2, v_lctx_2909_);
lean_ctor_set(v___x_2918_, 3, v_localInstances_2910_);
lean_ctor_set(v___x_2918_, 4, v_defEqCtx_x3f_2911_);
lean_ctor_set(v___x_2918_, 5, v_synthPendingDepth_2912_);
lean_ctor_set(v___x_2918_, 6, v_customCanUnfoldPredicate_x3f_2913_);
lean_ctor_set_uint8(v___x_2918_, sizeof(void*)*7, v_trackZetaDelta_2907_);
lean_ctor_set_uint8(v___x_2918_, sizeof(void*)*7 + 1, v_univApprox_2914_);
lean_ctor_set_uint8(v___x_2918_, sizeof(void*)*7 + 2, v_inTypeClassResolution_2915_);
lean_ctor_set_uint8(v___x_2918_, sizeof(void*)*7 + 3, v_cacheInferType_2916_);
lean_inc(v_a_2881_);
lean_inc_ref(v_a_2880_);
lean_inc(v_a_2879_);
v___x_2919_ = l_Lean_Meta_withInferTypeConfig___redArg___lam__0(v_x_2877_, v___x_2918_, v_a_2879_, v_a_2880_, v_a_2881_);
v___y_2884_ = v___x_2919_;
goto v___jp_2883_;
}
v___jp_2883_:
{
if (lean_obj_tag(v___y_2884_) == 0)
{
lean_object* v_a_2885_; lean_object* v___x_2887_; uint8_t v_isShared_2888_; uint8_t v_isSharedCheck_2892_; 
v_a_2885_ = lean_ctor_get(v___y_2884_, 0);
v_isSharedCheck_2892_ = !lean_is_exclusive(v___y_2884_);
if (v_isSharedCheck_2892_ == 0)
{
v___x_2887_ = v___y_2884_;
v_isShared_2888_ = v_isSharedCheck_2892_;
goto v_resetjp_2886_;
}
else
{
lean_inc(v_a_2885_);
lean_dec(v___y_2884_);
v___x_2887_ = lean_box(0);
v_isShared_2888_ = v_isSharedCheck_2892_;
goto v_resetjp_2886_;
}
v_resetjp_2886_:
{
lean_object* v___x_2890_; 
if (v_isShared_2888_ == 0)
{
v___x_2890_ = v___x_2887_;
goto v_reusejp_2889_;
}
else
{
lean_object* v_reuseFailAlloc_2891_; 
v_reuseFailAlloc_2891_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2891_, 0, v_a_2885_);
v___x_2890_ = v_reuseFailAlloc_2891_;
goto v_reusejp_2889_;
}
v_reusejp_2889_:
{
return v___x_2890_;
}
}
}
else
{
lean_object* v_a_2893_; lean_object* v___x_2895_; uint8_t v_isShared_2896_; uint8_t v_isSharedCheck_2900_; 
v_a_2893_ = lean_ctor_get(v___y_2884_, 0);
v_isSharedCheck_2900_ = !lean_is_exclusive(v___y_2884_);
if (v_isSharedCheck_2900_ == 0)
{
v___x_2895_ = v___y_2884_;
v_isShared_2896_ = v_isSharedCheck_2900_;
goto v_resetjp_2894_;
}
else
{
lean_inc(v_a_2893_);
lean_dec(v___y_2884_);
v___x_2895_ = lean_box(0);
v_isShared_2896_ = v_isSharedCheck_2900_;
goto v_resetjp_2894_;
}
v_resetjp_2894_:
{
lean_object* v___x_2898_; 
if (v_isShared_2896_ == 0)
{
v___x_2898_ = v___x_2895_;
goto v_reusejp_2897_;
}
else
{
lean_object* v_reuseFailAlloc_2899_; 
v_reuseFailAlloc_2899_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_2899_, 0, v_a_2893_);
v___x_2898_ = v_reuseFailAlloc_2899_;
goto v_reusejp_2897_;
}
v_reusejp_2897_:
{
return v___x_2898_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_withInferTypeConfig___boxed(lean_object* v_00_u03b1_2920_, lean_object* v_x_2921_, lean_object* v_a_2922_, lean_object* v_a_2923_, lean_object* v_a_2924_, lean_object* v_a_2925_, lean_object* v_a_2926_){
_start:
{
lean_object* v_res_2927_; 
v_res_2927_ = l_Lean_Meta_withInferTypeConfig(v_00_u03b1_2920_, v_x_2921_, v_a_2922_, v_a_2923_, v_a_2924_, v_a_2925_);
lean_dec(v_a_2925_);
lean_dec_ref(v_a_2924_);
lean_dec(v_a_2923_);
lean_dec_ref(v_a_2922_);
return v_res_2927_;
}
}
static lean_object* _init_l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0(void){
_start:
{
lean_object* v___x_2928_; lean_object* v___x_2929_; lean_object* v___x_2930_; 
v___x_2928_ = lean_box(0);
v___x_2929_ = l_Lean_interruptExceptionId;
v___x_2930_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_2930_, 0, v___x_2929_);
lean_ctor_set(v___x_2930_, 1, v___x_2928_);
return v___x_2930_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg(){
_start:
{
lean_object* v___x_2932_; lean_object* v___x_2933_; 
v___x_2932_ = lean_obj_once(&l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0, &l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0_once, _init_l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___closed__0);
v___x_2933_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_2933_, 0, v___x_2932_);
return v___x_2933_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg___boxed(lean_object* v___y_2934_){
_start:
{
lean_object* v_res_2935_; 
v_res_2935_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
return v_res_2935_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0(lean_object* v_00_u03b1_2936_, lean_object* v___y_2937_, lean_object* v___y_2938_){
_start:
{
lean_object* v___x_2940_; 
v___x_2940_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
return v___x_2940_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___boxed(lean_object* v_00_u03b1_2941_, lean_object* v___y_2942_, lean_object* v___y_2943_, lean_object* v___y_2944_){
_start:
{
lean_object* v_res_2945_; 
v_res_2945_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0(v_00_u03b1_2941_, v___y_2942_, v___y_2943_);
lean_dec(v___y_2943_);
lean_dec_ref(v___y_2942_);
return v_res_2945_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5___redArg(lean_object* v_x_2946_, lean_object* v_x_2947_, lean_object* v_x_2948_, lean_object* v_x_2949_){
_start:
{
lean_object* v_ks_2950_; lean_object* v_vs_2951_; lean_object* v___x_2953_; uint8_t v_isShared_2954_; uint8_t v_isSharedCheck_2983_; 
v_ks_2950_ = lean_ctor_get(v_x_2946_, 0);
v_vs_2951_ = lean_ctor_get(v_x_2946_, 1);
v_isSharedCheck_2983_ = !lean_is_exclusive(v_x_2946_);
if (v_isSharedCheck_2983_ == 0)
{
v___x_2953_ = v_x_2946_;
v_isShared_2954_ = v_isSharedCheck_2983_;
goto v_resetjp_2952_;
}
else
{
lean_inc(v_vs_2951_);
lean_inc(v_ks_2950_);
lean_dec(v_x_2946_);
v___x_2953_ = lean_box(0);
v_isShared_2954_ = v_isSharedCheck_2983_;
goto v_resetjp_2952_;
}
v_resetjp_2952_:
{
lean_object* v___x_2955_; uint8_t v___x_2956_; 
v___x_2955_ = lean_array_get_size(v_ks_2950_);
v___x_2956_ = lean_nat_dec_lt(v_x_2947_, v___x_2955_);
if (v___x_2956_ == 0)
{
lean_object* v___x_2957_; lean_object* v___x_2958_; lean_object* v___x_2960_; 
lean_dec(v_x_2947_);
v___x_2957_ = lean_array_push(v_ks_2950_, v_x_2948_);
v___x_2958_ = lean_array_push(v_vs_2951_, v_x_2949_);
if (v_isShared_2954_ == 0)
{
lean_ctor_set(v___x_2953_, 1, v___x_2958_);
lean_ctor_set(v___x_2953_, 0, v___x_2957_);
v___x_2960_ = v___x_2953_;
goto v_reusejp_2959_;
}
else
{
lean_object* v_reuseFailAlloc_2961_; 
v_reuseFailAlloc_2961_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2961_, 0, v___x_2957_);
lean_ctor_set(v_reuseFailAlloc_2961_, 1, v___x_2958_);
v___x_2960_ = v_reuseFailAlloc_2961_;
goto v_reusejp_2959_;
}
v_reusejp_2959_:
{
return v___x_2960_;
}
}
else
{
lean_object* v_expr_2962_; uint64_t v_configKey_2963_; lean_object* v_k_x27_2964_; lean_object* v_expr_2965_; uint64_t v_configKey_2966_; uint64_t v___x_2967_; uint64_t v___x_2968_; uint64_t v___x_2969_; uint64_t v___x_2970_; uint8_t v___x_2971_; 
v_expr_2962_ = lean_ctor_get(v_x_2948_, 0);
v_configKey_2963_ = lean_ctor_get_uint64(v_x_2948_, sizeof(void*)*1);
v_k_x27_2964_ = lean_array_fget_borrowed(v_ks_2950_, v_x_2947_);
v_expr_2965_ = lean_ctor_get(v_k_x27_2964_, 0);
v_configKey_2966_ = lean_ctor_get_uint64(v_k_x27_2964_, sizeof(void*)*1);
v___x_2967_ = l_Lean_Expr_hash(v_expr_2962_);
v___x_2968_ = lean_uint64_mix_hash(v___x_2967_, v_configKey_2963_);
v___x_2969_ = l_Lean_Expr_hash(v_expr_2965_);
v___x_2970_ = lean_uint64_mix_hash(v___x_2969_, v_configKey_2966_);
v___x_2971_ = lean_uint64_dec_eq(v___x_2968_, v___x_2970_);
if (v___x_2971_ == 0)
{
lean_object* v___x_2973_; 
if (v_isShared_2954_ == 0)
{
v___x_2973_ = v___x_2953_;
goto v_reusejp_2972_;
}
else
{
lean_object* v_reuseFailAlloc_2977_; 
v_reuseFailAlloc_2977_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2977_, 0, v_ks_2950_);
lean_ctor_set(v_reuseFailAlloc_2977_, 1, v_vs_2951_);
v___x_2973_ = v_reuseFailAlloc_2977_;
goto v_reusejp_2972_;
}
v_reusejp_2972_:
{
lean_object* v___x_2974_; lean_object* v___x_2975_; 
v___x_2974_ = lean_unsigned_to_nat(1u);
v___x_2975_ = lean_nat_add(v_x_2947_, v___x_2974_);
lean_dec(v_x_2947_);
v_x_2946_ = v___x_2973_;
v_x_2947_ = v___x_2975_;
goto _start;
}
}
else
{
lean_object* v___x_2978_; lean_object* v___x_2979_; lean_object* v___x_2981_; 
v___x_2978_ = lean_array_fset(v_ks_2950_, v_x_2947_, v_x_2948_);
v___x_2979_ = lean_array_fset(v_vs_2951_, v_x_2947_, v_x_2949_);
lean_dec(v_x_2947_);
if (v_isShared_2954_ == 0)
{
lean_ctor_set(v___x_2953_, 1, v___x_2979_);
lean_ctor_set(v___x_2953_, 0, v___x_2978_);
v___x_2981_ = v___x_2953_;
goto v_reusejp_2980_;
}
else
{
lean_object* v_reuseFailAlloc_2982_; 
v_reuseFailAlloc_2982_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_2982_, 0, v___x_2978_);
lean_ctor_set(v_reuseFailAlloc_2982_, 1, v___x_2979_);
v___x_2981_ = v_reuseFailAlloc_2982_;
goto v_reusejp_2980_;
}
v_reusejp_2980_:
{
return v___x_2981_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2___redArg(lean_object* v_n_2984_, lean_object* v_k_2985_, lean_object* v_v_2986_){
_start:
{
lean_object* v___x_2987_; lean_object* v___x_2988_; 
v___x_2987_ = lean_unsigned_to_nat(0u);
v___x_2988_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5___redArg(v_n_2984_, v___x_2987_, v_k_2985_, v_v_2986_);
return v___x_2988_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(lean_object* v_x_2989_, size_t v_x_2990_, size_t v_x_2991_, lean_object* v_x_2992_, lean_object* v_x_2993_){
_start:
{
if (lean_obj_tag(v_x_2989_) == 0)
{
lean_object* v_es_2994_; size_t v___x_2995_; size_t v___x_2996_; lean_object* v_j_2997_; lean_object* v___x_2998_; uint8_t v___x_2999_; 
v_es_2994_ = lean_ctor_get(v_x_2989_, 0);
v___x_2995_ = ((size_t)31ULL);
v___x_2996_ = lean_usize_land(v_x_2990_, v___x_2995_);
v_j_2997_ = lean_usize_to_nat(v___x_2996_);
v___x_2998_ = lean_array_get_size(v_es_2994_);
v___x_2999_ = lean_nat_dec_lt(v_j_2997_, v___x_2998_);
if (v___x_2999_ == 0)
{
lean_dec(v_j_2997_);
lean_dec(v_x_2993_);
lean_dec_ref(v_x_2992_);
return v_x_2989_;
}
else
{
lean_object* v___x_3001_; uint8_t v_isShared_3002_; uint8_t v_isSharedCheck_3046_; 
lean_inc_ref(v_es_2994_);
v_isSharedCheck_3046_ = !lean_is_exclusive(v_x_2989_);
if (v_isSharedCheck_3046_ == 0)
{
lean_object* v_unused_3047_; 
v_unused_3047_ = lean_ctor_get(v_x_2989_, 0);
lean_dec(v_unused_3047_);
v___x_3001_ = v_x_2989_;
v_isShared_3002_ = v_isSharedCheck_3046_;
goto v_resetjp_3000_;
}
else
{
lean_dec(v_x_2989_);
v___x_3001_ = lean_box(0);
v_isShared_3002_ = v_isSharedCheck_3046_;
goto v_resetjp_3000_;
}
v_resetjp_3000_:
{
lean_object* v_v_3003_; lean_object* v___x_3004_; lean_object* v_xs_x27_3005_; lean_object* v___y_3007_; 
v_v_3003_ = lean_array_fget(v_es_2994_, v_j_2997_);
v___x_3004_ = lean_box(0);
v_xs_x27_3005_ = lean_array_fset(v_es_2994_, v_j_2997_, v___x_3004_);
switch(lean_obj_tag(v_v_3003_))
{
case 0:
{
lean_object* v_key_3012_; lean_object* v_val_3013_; lean_object* v___x_3015_; uint8_t v_isShared_3016_; uint8_t v_isSharedCheck_3031_; 
v_key_3012_ = lean_ctor_get(v_v_3003_, 0);
v_val_3013_ = lean_ctor_get(v_v_3003_, 1);
v_isSharedCheck_3031_ = !lean_is_exclusive(v_v_3003_);
if (v_isSharedCheck_3031_ == 0)
{
v___x_3015_ = v_v_3003_;
v_isShared_3016_ = v_isSharedCheck_3031_;
goto v_resetjp_3014_;
}
else
{
lean_inc(v_val_3013_);
lean_inc(v_key_3012_);
lean_dec(v_v_3003_);
v___x_3015_ = lean_box(0);
v_isShared_3016_ = v_isSharedCheck_3031_;
goto v_resetjp_3014_;
}
v_resetjp_3014_:
{
lean_object* v_expr_3017_; uint64_t v_configKey_3018_; lean_object* v_expr_3019_; uint64_t v_configKey_3020_; uint64_t v___x_3021_; uint64_t v___x_3022_; uint64_t v___x_3023_; uint64_t v___x_3024_; uint8_t v___x_3025_; 
v_expr_3017_ = lean_ctor_get(v_x_2992_, 0);
v_configKey_3018_ = lean_ctor_get_uint64(v_x_2992_, sizeof(void*)*1);
v_expr_3019_ = lean_ctor_get(v_key_3012_, 0);
v_configKey_3020_ = lean_ctor_get_uint64(v_key_3012_, sizeof(void*)*1);
v___x_3021_ = l_Lean_Expr_hash(v_expr_3017_);
v___x_3022_ = lean_uint64_mix_hash(v___x_3021_, v_configKey_3018_);
v___x_3023_ = l_Lean_Expr_hash(v_expr_3019_);
v___x_3024_ = lean_uint64_mix_hash(v___x_3023_, v_configKey_3020_);
v___x_3025_ = lean_uint64_dec_eq(v___x_3022_, v___x_3024_);
if (v___x_3025_ == 0)
{
lean_object* v___x_3026_; lean_object* v___x_3027_; 
lean_del_object(v___x_3015_);
v___x_3026_ = l_Lean_PersistentHashMap_mkCollisionNode___redArg(v_key_3012_, v_val_3013_, v_x_2992_, v_x_2993_);
v___x_3027_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3027_, 0, v___x_3026_);
v___y_3007_ = v___x_3027_;
goto v___jp_3006_;
}
else
{
lean_object* v___x_3029_; 
lean_dec(v_val_3013_);
lean_dec(v_key_3012_);
if (v_isShared_3016_ == 0)
{
lean_ctor_set(v___x_3015_, 1, v_x_2993_);
lean_ctor_set(v___x_3015_, 0, v_x_2992_);
v___x_3029_ = v___x_3015_;
goto v_reusejp_3028_;
}
else
{
lean_object* v_reuseFailAlloc_3030_; 
v_reuseFailAlloc_3030_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3030_, 0, v_x_2992_);
lean_ctor_set(v_reuseFailAlloc_3030_, 1, v_x_2993_);
v___x_3029_ = v_reuseFailAlloc_3030_;
goto v_reusejp_3028_;
}
v_reusejp_3028_:
{
v___y_3007_ = v___x_3029_;
goto v___jp_3006_;
}
}
}
}
case 1:
{
lean_object* v_node_3032_; lean_object* v___x_3034_; uint8_t v_isShared_3035_; uint8_t v_isSharedCheck_3044_; 
v_node_3032_ = lean_ctor_get(v_v_3003_, 0);
v_isSharedCheck_3044_ = !lean_is_exclusive(v_v_3003_);
if (v_isSharedCheck_3044_ == 0)
{
v___x_3034_ = v_v_3003_;
v_isShared_3035_ = v_isSharedCheck_3044_;
goto v_resetjp_3033_;
}
else
{
lean_inc(v_node_3032_);
lean_dec(v_v_3003_);
v___x_3034_ = lean_box(0);
v_isShared_3035_ = v_isSharedCheck_3044_;
goto v_resetjp_3033_;
}
v_resetjp_3033_:
{
size_t v___x_3036_; size_t v___x_3037_; size_t v___x_3038_; size_t v___x_3039_; lean_object* v___x_3040_; lean_object* v___x_3042_; 
v___x_3036_ = ((size_t)5ULL);
v___x_3037_ = lean_usize_shift_right(v_x_2990_, v___x_3036_);
v___x_3038_ = ((size_t)1ULL);
v___x_3039_ = lean_usize_add(v_x_2991_, v___x_3038_);
v___x_3040_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(v_node_3032_, v___x_3037_, v___x_3039_, v_x_2992_, v_x_2993_);
if (v_isShared_3035_ == 0)
{
lean_ctor_set(v___x_3034_, 0, v___x_3040_);
v___x_3042_ = v___x_3034_;
goto v_reusejp_3041_;
}
else
{
lean_object* v_reuseFailAlloc_3043_; 
v_reuseFailAlloc_3043_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3043_, 0, v___x_3040_);
v___x_3042_ = v_reuseFailAlloc_3043_;
goto v_reusejp_3041_;
}
v_reusejp_3041_:
{
v___y_3007_ = v___x_3042_;
goto v___jp_3006_;
}
}
}
default: 
{
lean_object* v___x_3045_; 
v___x_3045_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3045_, 0, v_x_2992_);
lean_ctor_set(v___x_3045_, 1, v_x_2993_);
v___y_3007_ = v___x_3045_;
goto v___jp_3006_;
}
}
v___jp_3006_:
{
lean_object* v___x_3008_; lean_object* v___x_3010_; 
v___x_3008_ = lean_array_fset(v_xs_x27_3005_, v_j_2997_, v___y_3007_);
lean_dec(v_j_2997_);
if (v_isShared_3002_ == 0)
{
lean_ctor_set(v___x_3001_, 0, v___x_3008_);
v___x_3010_ = v___x_3001_;
goto v_reusejp_3009_;
}
else
{
lean_object* v_reuseFailAlloc_3011_; 
v_reuseFailAlloc_3011_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3011_, 0, v___x_3008_);
v___x_3010_ = v_reuseFailAlloc_3011_;
goto v_reusejp_3009_;
}
v_reusejp_3009_:
{
return v___x_3010_;
}
}
}
}
}
else
{
lean_object* v_ks_3048_; lean_object* v_vs_3049_; lean_object* v___x_3051_; uint8_t v_isShared_3052_; uint8_t v_isSharedCheck_3067_; 
v_ks_3048_ = lean_ctor_get(v_x_2989_, 0);
v_vs_3049_ = lean_ctor_get(v_x_2989_, 1);
v_isSharedCheck_3067_ = !lean_is_exclusive(v_x_2989_);
if (v_isSharedCheck_3067_ == 0)
{
v___x_3051_ = v_x_2989_;
v_isShared_3052_ = v_isSharedCheck_3067_;
goto v_resetjp_3050_;
}
else
{
lean_inc(v_vs_3049_);
lean_inc(v_ks_3048_);
lean_dec(v_x_2989_);
v___x_3051_ = lean_box(0);
v_isShared_3052_ = v_isSharedCheck_3067_;
goto v_resetjp_3050_;
}
v_resetjp_3050_:
{
lean_object* v___x_3054_; 
if (v_isShared_3052_ == 0)
{
v___x_3054_ = v___x_3051_;
goto v_reusejp_3053_;
}
else
{
lean_object* v_reuseFailAlloc_3066_; 
v_reuseFailAlloc_3066_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3066_, 0, v_ks_3048_);
lean_ctor_set(v_reuseFailAlloc_3066_, 1, v_vs_3049_);
v___x_3054_ = v_reuseFailAlloc_3066_;
goto v_reusejp_3053_;
}
v_reusejp_3053_:
{
lean_object* v_newNode_3055_; size_t v___x_3056_; uint8_t v___x_3057_; 
v_newNode_3055_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2___redArg(v___x_3054_, v_x_2992_, v_x_2993_);
v___x_3056_ = ((size_t)7ULL);
v___x_3057_ = lean_usize_dec_le(v___x_3056_, v_x_2991_);
if (v___x_3057_ == 0)
{
lean_object* v___x_3058_; lean_object* v___x_3059_; uint8_t v___x_3060_; 
v___x_3058_ = l_Lean_PersistentHashMap_getCollisionNodeSize___redArg(v_newNode_3055_);
v___x_3059_ = lean_unsigned_to_nat(4u);
v___x_3060_ = lean_nat_dec_lt(v___x_3058_, v___x_3059_);
lean_dec(v___x_3058_);
if (v___x_3060_ == 0)
{
lean_object* v_ks_3061_; lean_object* v_vs_3062_; lean_object* v___x_3063_; lean_object* v___x_3064_; lean_object* v___x_3065_; 
v_ks_3061_ = lean_ctor_get(v_newNode_3055_, 0);
lean_inc_ref(v_ks_3061_);
v_vs_3062_ = lean_ctor_get(v_newNode_3055_, 1);
lean_inc_ref(v_vs_3062_);
lean_dec_ref(v_newNode_3055_);
v___x_3063_ = lean_unsigned_to_nat(0u);
v___x_3064_ = lean_obj_once(&l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0, &l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0_once, _init_l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00Lean_MVarId_assign___at___00Lean_Meta_getLevel_spec__0_spec__0_spec__1___redArg___closed__0);
v___x_3065_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg(v_x_2991_, v_ks_3061_, v_vs_3062_, v___x_3063_, v___x_3064_);
lean_dec_ref(v_vs_3062_);
lean_dec_ref(v_ks_3061_);
return v___x_3065_;
}
else
{
return v_newNode_3055_;
}
}
else
{
return v_newNode_3055_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg(size_t v_depth_3068_, lean_object* v_keys_3069_, lean_object* v_vals_3070_, lean_object* v_i_3071_, lean_object* v_entries_3072_){
_start:
{
lean_object* v___x_3073_; uint8_t v___x_3074_; 
v___x_3073_ = lean_array_get_size(v_keys_3069_);
v___x_3074_ = lean_nat_dec_lt(v_i_3071_, v___x_3073_);
if (v___x_3074_ == 0)
{
lean_dec(v_i_3071_);
return v_entries_3072_;
}
else
{
lean_object* v_k_3075_; lean_object* v_expr_3076_; uint64_t v_configKey_3077_; lean_object* v_v_3078_; uint64_t v___x_3079_; uint64_t v___x_3080_; size_t v_h_3081_; size_t v___x_3082_; lean_object* v___x_3083_; size_t v___x_3084_; size_t v___x_3085_; size_t v___x_3086_; size_t v_h_3087_; lean_object* v___x_3088_; lean_object* v___x_3089_; 
v_k_3075_ = lean_array_fget_borrowed(v_keys_3069_, v_i_3071_);
v_expr_3076_ = lean_ctor_get(v_k_3075_, 0);
v_configKey_3077_ = lean_ctor_get_uint64(v_k_3075_, sizeof(void*)*1);
v_v_3078_ = lean_array_fget_borrowed(v_vals_3070_, v_i_3071_);
v___x_3079_ = l_Lean_Expr_hash(v_expr_3076_);
v___x_3080_ = lean_uint64_mix_hash(v___x_3079_, v_configKey_3077_);
v_h_3081_ = lean_uint64_to_usize(v___x_3080_);
v___x_3082_ = ((size_t)5ULL);
v___x_3083_ = lean_unsigned_to_nat(1u);
v___x_3084_ = ((size_t)1ULL);
v___x_3085_ = lean_usize_sub(v_depth_3068_, v___x_3084_);
v___x_3086_ = lean_usize_mul(v___x_3082_, v___x_3085_);
v_h_3087_ = lean_usize_shift_right(v_h_3081_, v___x_3086_);
v___x_3088_ = lean_nat_add(v_i_3071_, v___x_3083_);
lean_dec(v_i_3071_);
lean_inc(v_v_3078_);
lean_inc(v_k_3075_);
v___x_3089_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(v_entries_3072_, v_h_3087_, v_depth_3068_, v_k_3075_, v_v_3078_);
v_i_3071_ = v___x_3088_;
v_entries_3072_ = v___x_3089_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg___boxed(lean_object* v_depth_3091_, lean_object* v_keys_3092_, lean_object* v_vals_3093_, lean_object* v_i_3094_, lean_object* v_entries_3095_){
_start:
{
size_t v_depth_boxed_3096_; lean_object* v_res_3097_; 
v_depth_boxed_3096_ = lean_unbox_usize(v_depth_3091_);
lean_dec(v_depth_3091_);
v_res_3097_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg(v_depth_boxed_3096_, v_keys_3092_, v_vals_3093_, v_i_3094_, v_entries_3095_);
lean_dec_ref(v_vals_3093_);
lean_dec_ref(v_keys_3092_);
return v_res_3097_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg___boxed(lean_object* v_x_3098_, lean_object* v_x_3099_, lean_object* v_x_3100_, lean_object* v_x_3101_, lean_object* v_x_3102_){
_start:
{
size_t v_x_3752__boxed_3103_; size_t v_x_3753__boxed_3104_; lean_object* v_res_3105_; 
v_x_3752__boxed_3103_ = lean_unbox_usize(v_x_3099_);
lean_dec(v_x_3099_);
v_x_3753__boxed_3104_ = lean_unbox_usize(v_x_3100_);
lean_dec(v_x_3100_);
v_res_3105_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(v_x_3098_, v_x_3752__boxed_3103_, v_x_3753__boxed_3104_, v_x_3101_, v_x_3102_);
return v_res_3105_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(lean_object* v_x_3106_, lean_object* v_x_3107_, lean_object* v_x_3108_){
_start:
{
lean_object* v_expr_3109_; uint64_t v_configKey_3110_; uint64_t v___x_3111_; uint64_t v___x_3112_; size_t v___x_3113_; size_t v___x_3114_; lean_object* v___x_3115_; 
v_expr_3109_ = lean_ctor_get(v_x_3107_, 0);
v_configKey_3110_ = lean_ctor_get_uint64(v_x_3107_, sizeof(void*)*1);
v___x_3111_ = l_Lean_Expr_hash(v_expr_3109_);
v___x_3112_ = lean_uint64_mix_hash(v___x_3111_, v_configKey_3110_);
v___x_3113_ = lean_uint64_to_usize(v___x_3112_);
v___x_3114_ = ((size_t)1ULL);
v___x_3115_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(v_x_3106_, v___x_3113_, v___x_3114_, v_x_3107_, v_x_3108_);
return v___x_3115_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg(lean_object* v_keys_3116_, lean_object* v_vals_3117_, lean_object* v_i_3118_, lean_object* v_k_3119_){
_start:
{
lean_object* v___x_3120_; uint8_t v___x_3121_; 
v___x_3120_ = lean_array_get_size(v_keys_3116_);
v___x_3121_ = lean_nat_dec_lt(v_i_3118_, v___x_3120_);
if (v___x_3121_ == 0)
{
lean_object* v___x_3122_; 
lean_dec(v_i_3118_);
v___x_3122_ = lean_box(0);
return v___x_3122_;
}
else
{
lean_object* v_expr_3123_; uint64_t v_configKey_3124_; lean_object* v_k_x27_3125_; lean_object* v_expr_3126_; uint64_t v_configKey_3127_; uint64_t v___x_3128_; uint64_t v___x_3129_; uint64_t v___x_3130_; uint64_t v___x_3131_; uint8_t v___x_3132_; 
v_expr_3123_ = lean_ctor_get(v_k_3119_, 0);
v_configKey_3124_ = lean_ctor_get_uint64(v_k_3119_, sizeof(void*)*1);
v_k_x27_3125_ = lean_array_fget_borrowed(v_keys_3116_, v_i_3118_);
v_expr_3126_ = lean_ctor_get(v_k_x27_3125_, 0);
v_configKey_3127_ = lean_ctor_get_uint64(v_k_x27_3125_, sizeof(void*)*1);
v___x_3128_ = l_Lean_Expr_hash(v_expr_3123_);
v___x_3129_ = lean_uint64_mix_hash(v___x_3128_, v_configKey_3124_);
v___x_3130_ = l_Lean_Expr_hash(v_expr_3126_);
v___x_3131_ = lean_uint64_mix_hash(v___x_3130_, v_configKey_3127_);
v___x_3132_ = lean_uint64_dec_eq(v___x_3129_, v___x_3131_);
if (v___x_3132_ == 0)
{
lean_object* v___x_3133_; lean_object* v___x_3134_; 
v___x_3133_ = lean_unsigned_to_nat(1u);
v___x_3134_ = lean_nat_add(v_i_3118_, v___x_3133_);
lean_dec(v_i_3118_);
v_i_3118_ = v___x_3134_;
goto _start;
}
else
{
lean_object* v___x_3136_; lean_object* v___x_3137_; lean_object* v___x_3138_; 
v___x_3136_ = lean_array_fget_borrowed(v_vals_3117_, v_i_3118_);
lean_dec(v_i_3118_);
lean_inc(v___x_3136_);
lean_inc(v_k_x27_3125_);
v___x_3137_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3137_, 0, v_k_x27_3125_);
lean_ctor_set(v___x_3137_, 1, v___x_3136_);
v___x_3138_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3138_, 0, v___x_3137_);
return v___x_3138_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg___boxed(lean_object* v_keys_3139_, lean_object* v_vals_3140_, lean_object* v_i_3141_, lean_object* v_k_3142_){
_start:
{
lean_object* v_res_3143_; 
v_res_3143_ = l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg(v_keys_3139_, v_vals_3140_, v_i_3141_, v_k_3142_);
lean_dec_ref(v_k_3142_);
lean_dec_ref(v_vals_3140_);
lean_dec_ref(v_keys_3139_);
return v_res_3143_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg(lean_object* v_x_3144_, size_t v_x_3145_, lean_object* v_x_3146_){
_start:
{
if (lean_obj_tag(v_x_3144_) == 0)
{
lean_object* v_es_3147_; lean_object* v___x_3148_; size_t v___x_3149_; size_t v___x_3150_; lean_object* v_j_3151_; lean_object* v___x_3152_; 
v_es_3147_ = lean_ctor_get(v_x_3144_, 0);
v___x_3148_ = lean_box(2);
v___x_3149_ = ((size_t)31ULL);
v___x_3150_ = lean_usize_land(v_x_3145_, v___x_3149_);
v_j_3151_ = lean_usize_to_nat(v___x_3150_);
v___x_3152_ = lean_array_get_borrowed(v___x_3148_, v_es_3147_, v_j_3151_);
lean_dec(v_j_3151_);
switch(lean_obj_tag(v___x_3152_))
{
case 0:
{
lean_object* v_key_3153_; lean_object* v_val_3154_; lean_object* v_expr_3155_; uint64_t v_configKey_3156_; lean_object* v_expr_3157_; uint64_t v_configKey_3158_; uint64_t v___x_3159_; uint64_t v___x_3160_; uint64_t v___x_3161_; uint64_t v___x_3162_; uint8_t v___x_3163_; 
v_key_3153_ = lean_ctor_get(v___x_3152_, 0);
v_val_3154_ = lean_ctor_get(v___x_3152_, 1);
v_expr_3155_ = lean_ctor_get(v_x_3146_, 0);
v_configKey_3156_ = lean_ctor_get_uint64(v_x_3146_, sizeof(void*)*1);
v_expr_3157_ = lean_ctor_get(v_key_3153_, 0);
v_configKey_3158_ = lean_ctor_get_uint64(v_key_3153_, sizeof(void*)*1);
v___x_3159_ = l_Lean_Expr_hash(v_expr_3155_);
v___x_3160_ = lean_uint64_mix_hash(v___x_3159_, v_configKey_3156_);
v___x_3161_ = l_Lean_Expr_hash(v_expr_3157_);
v___x_3162_ = lean_uint64_mix_hash(v___x_3161_, v_configKey_3158_);
v___x_3163_ = lean_uint64_dec_eq(v___x_3160_, v___x_3162_);
if (v___x_3163_ == 0)
{
lean_object* v___x_3164_; 
v___x_3164_ = lean_box(0);
return v___x_3164_;
}
else
{
lean_object* v___x_3165_; lean_object* v___x_3166_; 
lean_inc(v_val_3154_);
lean_inc(v_key_3153_);
v___x_3165_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_3165_, 0, v_key_3153_);
lean_ctor_set(v___x_3165_, 1, v_val_3154_);
v___x_3166_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3166_, 0, v___x_3165_);
return v___x_3166_;
}
}
case 1:
{
lean_object* v_node_3167_; size_t v___x_3168_; size_t v___x_3169_; 
v_node_3167_ = lean_ctor_get(v___x_3152_, 0);
v___x_3168_ = ((size_t)5ULL);
v___x_3169_ = lean_usize_shift_right(v_x_3145_, v___x_3168_);
v_x_3144_ = v_node_3167_;
v_x_3145_ = v___x_3169_;
goto _start;
}
default: 
{
lean_object* v___x_3171_; 
v___x_3171_ = lean_box(0);
return v___x_3171_;
}
}
}
else
{
lean_object* v_ks_3172_; lean_object* v_vs_3173_; lean_object* v___x_3174_; lean_object* v___x_3175_; 
v_ks_3172_ = lean_ctor_get(v_x_3144_, 0);
v_vs_3173_ = lean_ctor_get(v_x_3144_, 1);
v___x_3174_ = lean_unsigned_to_nat(0u);
v___x_3175_ = l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg(v_ks_3172_, v_vs_3173_, v___x_3174_, v_x_3146_);
return v___x_3175_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg___boxed(lean_object* v_x_3176_, lean_object* v_x_3177_, lean_object* v_x_3178_){
_start:
{
size_t v_x_3978__boxed_3179_; lean_object* v_res_3180_; 
v_x_3978__boxed_3179_ = lean_unbox_usize(v_x_3177_);
lean_dec(v_x_3177_);
v_res_3180_ = l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg(v_x_3176_, v_x_3978__boxed_3179_, v_x_3178_);
lean_dec_ref(v_x_3178_);
lean_dec_ref(v_x_3176_);
return v_res_3180_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(lean_object* v_x_3181_, lean_object* v_x_3182_){
_start:
{
lean_object* v_expr_3183_; uint64_t v_configKey_3184_; uint64_t v___x_3185_; uint64_t v___x_3186_; size_t v___x_3187_; lean_object* v___x_3188_; 
v_expr_3183_ = lean_ctor_get(v_x_3182_, 0);
v_configKey_3184_ = lean_ctor_get_uint64(v_x_3182_, sizeof(void*)*1);
v___x_3185_ = l_Lean_Expr_hash(v_expr_3183_);
v___x_3186_ = lean_uint64_mix_hash(v___x_3185_, v_configKey_3184_);
v___x_3187_ = lean_uint64_to_usize(v___x_3186_);
v___x_3188_ = l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg(v_x_3181_, v___x_3187_, v_x_3182_);
return v___x_3188_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg___boxed(lean_object* v_x_3189_, lean_object* v_x_3190_){
_start:
{
lean_object* v_res_3191_; 
v_res_3191_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_x_3189_, v_x_3190_);
lean_dec_ref(v_x_3190_);
lean_dec_ref(v_x_3189_);
return v_res_3191_;
}
}
LEAN_EXPORT lean_object* l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11(lean_object* v_xs_3192_, lean_object* v_v_3193_, lean_object* v_i_3194_){
_start:
{
lean_object* v___x_3195_; uint8_t v___x_3196_; 
v___x_3195_ = lean_array_get_size(v_xs_3192_);
v___x_3196_ = lean_nat_dec_lt(v_i_3194_, v___x_3195_);
if (v___x_3196_ == 0)
{
lean_object* v___x_3197_; 
lean_dec(v_i_3194_);
v___x_3197_ = lean_box(0);
return v___x_3197_;
}
else
{
lean_object* v___x_3198_; lean_object* v_expr_3199_; uint64_t v_configKey_3200_; lean_object* v_expr_3201_; uint64_t v_configKey_3202_; uint64_t v___x_3203_; uint64_t v___x_3204_; uint64_t v___x_3205_; uint64_t v___x_3206_; uint8_t v___x_3207_; 
v___x_3198_ = lean_array_fget_borrowed(v_xs_3192_, v_i_3194_);
v_expr_3199_ = lean_ctor_get(v___x_3198_, 0);
v_configKey_3200_ = lean_ctor_get_uint64(v___x_3198_, sizeof(void*)*1);
v_expr_3201_ = lean_ctor_get(v_v_3193_, 0);
v_configKey_3202_ = lean_ctor_get_uint64(v_v_3193_, sizeof(void*)*1);
v___x_3203_ = l_Lean_Expr_hash(v_expr_3199_);
v___x_3204_ = lean_uint64_mix_hash(v___x_3203_, v_configKey_3200_);
v___x_3205_ = l_Lean_Expr_hash(v_expr_3201_);
v___x_3206_ = lean_uint64_mix_hash(v___x_3205_, v_configKey_3202_);
v___x_3207_ = lean_uint64_dec_eq(v___x_3204_, v___x_3206_);
if (v___x_3207_ == 0)
{
lean_object* v___x_3208_; lean_object* v___x_3209_; 
v___x_3208_ = lean_unsigned_to_nat(1u);
v___x_3209_ = lean_nat_add(v_i_3194_, v___x_3208_);
lean_dec(v_i_3194_);
v_i_3194_ = v___x_3209_;
goto _start;
}
else
{
lean_object* v___x_3211_; 
v___x_3211_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_3211_, 0, v_i_3194_);
return v___x_3211_;
}
}
}
}
LEAN_EXPORT lean_object* l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11___boxed(lean_object* v_xs_3212_, lean_object* v_v_3213_, lean_object* v_i_3214_){
_start:
{
lean_object* v_res_3215_; 
v_res_3215_ = l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11(v_xs_3212_, v_v_3213_, v_i_3214_);
lean_dec_ref(v_v_3213_);
lean_dec_ref(v_xs_3212_);
return v_res_3215_;
}
}
LEAN_EXPORT lean_object* l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9(lean_object* v_xs_3216_, lean_object* v_v_3217_){
_start:
{
lean_object* v___x_3218_; lean_object* v___x_3219_; 
v___x_3218_ = lean_unsigned_to_nat(0u);
v___x_3219_ = l_Array_idxOfAux___at___00Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9_spec__11(v_xs_3216_, v_v_3217_, v___x_3218_);
return v___x_3219_;
}
}
LEAN_EXPORT lean_object* l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9___boxed(lean_object* v_xs_3220_, lean_object* v_v_3221_){
_start:
{
lean_object* v_res_3222_; 
v_res_3222_ = l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9(v_xs_3220_, v_v_3221_);
lean_dec_ref(v_v_3221_);
lean_dec_ref(v_xs_3220_);
return v_res_3222_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(lean_object* v_x_3223_, size_t v_x_3224_, lean_object* v_x_3225_){
_start:
{
if (lean_obj_tag(v_x_3223_) == 0)
{
lean_object* v_es_3226_; lean_object* v___x_3227_; size_t v___x_3228_; size_t v___x_3229_; lean_object* v_j_3230_; lean_object* v_entry_3231_; 
v_es_3226_ = lean_ctor_get(v_x_3223_, 0);
v___x_3227_ = lean_box(2);
v___x_3228_ = ((size_t)31ULL);
v___x_3229_ = lean_usize_land(v_x_3224_, v___x_3228_);
v_j_3230_ = lean_usize_to_nat(v___x_3229_);
v_entry_3231_ = lean_array_get(v___x_3227_, v_es_3226_, v_j_3230_);
switch(lean_obj_tag(v_entry_3231_))
{
case 0:
{
lean_object* v_key_3232_; lean_object* v_expr_3233_; uint64_t v_configKey_3234_; lean_object* v_expr_3235_; uint64_t v_configKey_3236_; uint64_t v___x_3237_; uint64_t v___x_3238_; uint64_t v___x_3239_; uint64_t v___x_3240_; uint8_t v___x_3241_; 
v_key_3232_ = lean_ctor_get(v_entry_3231_, 0);
lean_inc(v_key_3232_);
lean_dec_ref_known(v_entry_3231_, 2);
v_expr_3233_ = lean_ctor_get(v_x_3225_, 0);
v_configKey_3234_ = lean_ctor_get_uint64(v_x_3225_, sizeof(void*)*1);
v_expr_3235_ = lean_ctor_get(v_key_3232_, 0);
lean_inc_ref(v_expr_3235_);
v_configKey_3236_ = lean_ctor_get_uint64(v_key_3232_, sizeof(void*)*1);
lean_dec(v_key_3232_);
v___x_3237_ = l_Lean_Expr_hash(v_expr_3233_);
v___x_3238_ = lean_uint64_mix_hash(v___x_3237_, v_configKey_3234_);
v___x_3239_ = l_Lean_Expr_hash(v_expr_3235_);
lean_dec_ref(v_expr_3235_);
v___x_3240_ = lean_uint64_mix_hash(v___x_3239_, v_configKey_3236_);
v___x_3241_ = lean_uint64_dec_eq(v___x_3238_, v___x_3240_);
if (v___x_3241_ == 0)
{
lean_dec(v_j_3230_);
return v_x_3223_;
}
else
{
lean_object* v___x_3243_; uint8_t v_isShared_3244_; uint8_t v_isSharedCheck_3249_; 
lean_inc_ref(v_es_3226_);
v_isSharedCheck_3249_ = !lean_is_exclusive(v_x_3223_);
if (v_isSharedCheck_3249_ == 0)
{
lean_object* v_unused_3250_; 
v_unused_3250_ = lean_ctor_get(v_x_3223_, 0);
lean_dec(v_unused_3250_);
v___x_3243_ = v_x_3223_;
v_isShared_3244_ = v_isSharedCheck_3249_;
goto v_resetjp_3242_;
}
else
{
lean_dec(v_x_3223_);
v___x_3243_ = lean_box(0);
v_isShared_3244_ = v_isSharedCheck_3249_;
goto v_resetjp_3242_;
}
v_resetjp_3242_:
{
lean_object* v___x_3245_; lean_object* v___x_3247_; 
v___x_3245_ = lean_array_set(v_es_3226_, v_j_3230_, v___x_3227_);
lean_dec(v_j_3230_);
if (v_isShared_3244_ == 0)
{
lean_ctor_set(v___x_3243_, 0, v___x_3245_);
v___x_3247_ = v___x_3243_;
goto v_reusejp_3246_;
}
else
{
lean_object* v_reuseFailAlloc_3248_; 
v_reuseFailAlloc_3248_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3248_, 0, v___x_3245_);
v___x_3247_ = v_reuseFailAlloc_3248_;
goto v_reusejp_3246_;
}
v_reusejp_3246_:
{
return v___x_3247_;
}
}
}
}
case 1:
{
lean_object* v___x_3252_; uint8_t v_isShared_3253_; uint8_t v_isSharedCheck_3285_; 
lean_inc_ref(v_es_3226_);
v_isSharedCheck_3285_ = !lean_is_exclusive(v_x_3223_);
if (v_isSharedCheck_3285_ == 0)
{
lean_object* v_unused_3286_; 
v_unused_3286_ = lean_ctor_get(v_x_3223_, 0);
lean_dec(v_unused_3286_);
v___x_3252_ = v_x_3223_;
v_isShared_3253_ = v_isSharedCheck_3285_;
goto v_resetjp_3251_;
}
else
{
lean_dec(v_x_3223_);
v___x_3252_ = lean_box(0);
v_isShared_3253_ = v_isSharedCheck_3285_;
goto v_resetjp_3251_;
}
v_resetjp_3251_:
{
lean_object* v_node_3254_; lean_object* v___x_3256_; uint8_t v_isShared_3257_; uint8_t v_isSharedCheck_3284_; 
v_node_3254_ = lean_ctor_get(v_entry_3231_, 0);
v_isSharedCheck_3284_ = !lean_is_exclusive(v_entry_3231_);
if (v_isSharedCheck_3284_ == 0)
{
v___x_3256_ = v_entry_3231_;
v_isShared_3257_ = v_isSharedCheck_3284_;
goto v_resetjp_3255_;
}
else
{
lean_inc(v_node_3254_);
lean_dec(v_entry_3231_);
v___x_3256_ = lean_box(0);
v_isShared_3257_ = v_isSharedCheck_3284_;
goto v_resetjp_3255_;
}
v_resetjp_3255_:
{
size_t v___x_3258_; lean_object* v_entries_3259_; size_t v___x_3260_; lean_object* v_newNode_3261_; lean_object* v___x_3262_; 
v___x_3258_ = ((size_t)5ULL);
v_entries_3259_ = lean_array_set(v_es_3226_, v_j_3230_, v___x_3227_);
v___x_3260_ = lean_usize_shift_right(v_x_3224_, v___x_3258_);
v_newNode_3261_ = l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(v_node_3254_, v___x_3260_, v_x_3225_);
lean_inc_ref(v_newNode_3261_);
v___x_3262_ = l_Lean_PersistentHashMap_isUnaryNode___redArg(v_newNode_3261_);
if (lean_obj_tag(v___x_3262_) == 0)
{
lean_object* v___x_3264_; 
if (v_isShared_3257_ == 0)
{
lean_ctor_set(v___x_3256_, 0, v_newNode_3261_);
v___x_3264_ = v___x_3256_;
goto v_reusejp_3263_;
}
else
{
lean_object* v_reuseFailAlloc_3269_; 
v_reuseFailAlloc_3269_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3269_, 0, v_newNode_3261_);
v___x_3264_ = v_reuseFailAlloc_3269_;
goto v_reusejp_3263_;
}
v_reusejp_3263_:
{
lean_object* v___x_3265_; lean_object* v___x_3267_; 
v___x_3265_ = lean_array_set(v_entries_3259_, v_j_3230_, v___x_3264_);
lean_dec(v_j_3230_);
if (v_isShared_3253_ == 0)
{
lean_ctor_set(v___x_3252_, 0, v___x_3265_);
v___x_3267_ = v___x_3252_;
goto v_reusejp_3266_;
}
else
{
lean_object* v_reuseFailAlloc_3268_; 
v_reuseFailAlloc_3268_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3268_, 0, v___x_3265_);
v___x_3267_ = v_reuseFailAlloc_3268_;
goto v_reusejp_3266_;
}
v_reusejp_3266_:
{
return v___x_3267_;
}
}
}
else
{
lean_object* v_val_3270_; lean_object* v_fst_3271_; lean_object* v_snd_3272_; lean_object* v___x_3274_; uint8_t v_isShared_3275_; uint8_t v_isSharedCheck_3283_; 
lean_dec_ref(v_newNode_3261_);
lean_del_object(v___x_3256_);
v_val_3270_ = lean_ctor_get(v___x_3262_, 0);
lean_inc(v_val_3270_);
lean_dec_ref_known(v___x_3262_, 1);
v_fst_3271_ = lean_ctor_get(v_val_3270_, 0);
v_snd_3272_ = lean_ctor_get(v_val_3270_, 1);
v_isSharedCheck_3283_ = !lean_is_exclusive(v_val_3270_);
if (v_isSharedCheck_3283_ == 0)
{
v___x_3274_ = v_val_3270_;
v_isShared_3275_ = v_isSharedCheck_3283_;
goto v_resetjp_3273_;
}
else
{
lean_inc(v_snd_3272_);
lean_inc(v_fst_3271_);
lean_dec(v_val_3270_);
v___x_3274_ = lean_box(0);
v_isShared_3275_ = v_isSharedCheck_3283_;
goto v_resetjp_3273_;
}
v_resetjp_3273_:
{
lean_object* v___x_3277_; 
if (v_isShared_3275_ == 0)
{
v___x_3277_ = v___x_3274_;
goto v_reusejp_3276_;
}
else
{
lean_object* v_reuseFailAlloc_3282_; 
v_reuseFailAlloc_3282_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3282_, 0, v_fst_3271_);
lean_ctor_set(v_reuseFailAlloc_3282_, 1, v_snd_3272_);
v___x_3277_ = v_reuseFailAlloc_3282_;
goto v_reusejp_3276_;
}
v_reusejp_3276_:
{
lean_object* v___x_3278_; lean_object* v___x_3280_; 
v___x_3278_ = lean_array_set(v_entries_3259_, v_j_3230_, v___x_3277_);
lean_dec(v_j_3230_);
if (v_isShared_3253_ == 0)
{
lean_ctor_set(v___x_3252_, 0, v___x_3278_);
v___x_3280_ = v___x_3252_;
goto v_reusejp_3279_;
}
else
{
lean_object* v_reuseFailAlloc_3281_; 
v_reuseFailAlloc_3281_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3281_, 0, v___x_3278_);
v___x_3280_ = v_reuseFailAlloc_3281_;
goto v_reusejp_3279_;
}
v_reusejp_3279_:
{
return v___x_3280_;
}
}
}
}
}
}
}
default: 
{
lean_dec(v_j_3230_);
return v_x_3223_;
}
}
}
else
{
lean_object* v_ks_3287_; lean_object* v_vs_3288_; lean_object* v___x_3290_; uint8_t v_isShared_3291_; uint8_t v_isSharedCheck_3302_; 
v_ks_3287_ = lean_ctor_get(v_x_3223_, 0);
v_vs_3288_ = lean_ctor_get(v_x_3223_, 1);
v_isSharedCheck_3302_ = !lean_is_exclusive(v_x_3223_);
if (v_isSharedCheck_3302_ == 0)
{
v___x_3290_ = v_x_3223_;
v_isShared_3291_ = v_isSharedCheck_3302_;
goto v_resetjp_3289_;
}
else
{
lean_inc(v_vs_3288_);
lean_inc(v_ks_3287_);
lean_dec(v_x_3223_);
v___x_3290_ = lean_box(0);
v_isShared_3291_ = v_isSharedCheck_3302_;
goto v_resetjp_3289_;
}
v_resetjp_3289_:
{
lean_object* v___x_3292_; 
v___x_3292_ = l_Array_finIdxOf_x3f___at___00Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5_spec__9(v_ks_3287_, v_x_3225_);
if (lean_obj_tag(v___x_3292_) == 0)
{
lean_object* v___x_3294_; 
if (v_isShared_3291_ == 0)
{
v___x_3294_ = v___x_3290_;
goto v_reusejp_3293_;
}
else
{
lean_object* v_reuseFailAlloc_3295_; 
v_reuseFailAlloc_3295_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3295_, 0, v_ks_3287_);
lean_ctor_set(v_reuseFailAlloc_3295_, 1, v_vs_3288_);
v___x_3294_ = v_reuseFailAlloc_3295_;
goto v_reusejp_3293_;
}
v_reusejp_3293_:
{
return v___x_3294_;
}
}
else
{
lean_object* v_val_3296_; lean_object* v_keys_x27_3297_; lean_object* v_vals_x27_3298_; lean_object* v___x_3300_; 
v_val_3296_ = lean_ctor_get(v___x_3292_, 0);
lean_inc_n(v_val_3296_, 2);
lean_dec_ref_known(v___x_3292_, 1);
v_keys_x27_3297_ = l_Array_eraseIdx___redArg(v_ks_3287_, v_val_3296_);
v_vals_x27_3298_ = l_Array_eraseIdx___redArg(v_vs_3288_, v_val_3296_);
if (v_isShared_3291_ == 0)
{
lean_ctor_set(v___x_3290_, 1, v_vals_x27_3298_);
lean_ctor_set(v___x_3290_, 0, v_keys_x27_3297_);
v___x_3300_ = v___x_3290_;
goto v_reusejp_3299_;
}
else
{
lean_object* v_reuseFailAlloc_3301_; 
v_reuseFailAlloc_3301_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_3301_, 0, v_keys_x27_3297_);
lean_ctor_set(v_reuseFailAlloc_3301_, 1, v_vals_x27_3298_);
v___x_3300_ = v_reuseFailAlloc_3301_;
goto v_reusejp_3299_;
}
v_reusejp_3299_:
{
return v___x_3300_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg___boxed(lean_object* v_x_3303_, lean_object* v_x_3304_, lean_object* v_x_3305_){
_start:
{
size_t v_x_4099__boxed_3306_; lean_object* v_res_3307_; 
v_x_4099__boxed_3306_ = lean_unbox_usize(v_x_3304_);
lean_dec(v_x_3304_);
v_res_3307_ = l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(v_x_3303_, v_x_4099__boxed_3306_, v_x_3305_);
lean_dec_ref(v_x_3305_);
return v_res_3307_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(lean_object* v_x_3308_, lean_object* v_x_3309_){
_start:
{
lean_object* v_expr_3310_; uint64_t v_configKey_3311_; uint64_t v___x_3312_; uint64_t v___x_3313_; size_t v_h_3314_; lean_object* v___x_3315_; 
v_expr_3310_ = lean_ctor_get(v_x_3309_, 0);
v_configKey_3311_ = lean_ctor_get_uint64(v_x_3309_, sizeof(void*)*1);
v___x_3312_ = l_Lean_Expr_hash(v_expr_3310_);
v___x_3313_ = lean_uint64_mix_hash(v___x_3312_, v_configKey_3311_);
v_h_3314_ = lean_uint64_to_usize(v___x_3313_);
v___x_3315_ = l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(v_x_3308_, v_h_3314_, v_x_3309_);
return v___x_3315_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg___boxed(lean_object* v_x_3316_, lean_object* v_x_3317_){
_start:
{
lean_object* v_res_3318_; 
v_res_3318_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_x_3316_, v_x_3317_);
lean_dec_ref(v_x_3317_);
return v_res_3318_;
}
}
static lean_object* _init_l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1(void){
_start:
{
lean_object* v___x_3320_; lean_object* v___x_3321_; 
v___x_3320_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__0));
v___x_3321_ = l_Lean_stringToMessageData(v___x_3320_);
return v___x_3321_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer(lean_object* v_e_3322_, lean_object* v_a_3323_, lean_object* v_a_3324_, lean_object* v_a_3325_, lean_object* v_a_3326_){
_start:
{
switch(lean_obj_tag(v_e_3322_))
{
case 0:
{
lean_object* v_deBruijnIndex_3360_; lean_object* v___x_3361_; lean_object* v___x_3362_; lean_object* v___x_3363_; lean_object* v___x_3364_; lean_object* v___x_3365_; 
v_deBruijnIndex_3360_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_deBruijnIndex_3360_);
lean_dec_ref_known(v_e_3322_, 1);
v___x_3361_ = lean_obj_once(&l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1, &l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1_once, _init_l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___closed__1);
v___x_3362_ = l_Lean_mkBVar(v_deBruijnIndex_3360_);
v___x_3363_ = l_Lean_MessageData_ofExpr(v___x_3362_);
v___x_3364_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_3364_, 0, v___x_3361_);
lean_ctor_set(v___x_3364_, 1, v___x_3363_);
v___x_3365_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_3364_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3365_;
}
case 1:
{
lean_object* v_fvarId_3366_; lean_object* v___x_3367_; 
v_fvarId_3366_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_fvarId_3366_);
lean_dec_ref_known(v_e_3322_, 1);
v___x_3367_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_3366_, v_a_3323_, v_a_3325_, v_a_3326_);
return v___x_3367_;
}
case 2:
{
lean_object* v_mvarId_3368_; lean_object* v___x_3369_; 
v_mvarId_3368_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_mvarId_3368_);
lean_dec_ref_known(v_e_3322_, 1);
v___x_3369_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_3368_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3369_;
}
case 3:
{
lean_object* v_u_3370_; lean_object* v___x_3371_; lean_object* v___x_3372_; lean_object* v___x_3373_; 
v_u_3370_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_u_3370_);
lean_dec_ref_known(v_e_3322_, 1);
v___x_3371_ = l_Lean_Level_succ___override(v_u_3370_);
v___x_3372_ = l_Lean_mkSort(v___x_3371_);
v___x_3373_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3373_, 0, v___x_3372_);
return v___x_3373_;
}
case 4:
{
lean_object* v_declName_3374_; lean_object* v_us_3375_; 
v_declName_3374_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_declName_3374_);
v_us_3375_ = lean_ctor_get(v_e_3322_, 1);
lean_inc(v_us_3375_);
if (lean_obj_tag(v_us_3375_) == 0)
{
lean_object* v___x_3392_; 
lean_dec_ref_known(v_e_3322_, 2);
v___x_3392_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(v_declName_3374_, v_us_3375_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3392_;
}
else
{
uint8_t v_cacheInferType_3393_; 
v_cacheInferType_3393_ = lean_ctor_get_uint8(v_a_3323_, sizeof(void*)*7 + 3);
if (v_cacheInferType_3393_ == 0)
{
lean_dec_ref_known(v_e_3322_, 2);
goto v___jp_3376_;
}
else
{
uint8_t v___x_3394_; 
v___x_3394_ = l_Lean_Expr_hasMVar(v_e_3322_);
if (v___x_3394_ == 0)
{
lean_object* v___x_3395_; 
v___x_3395_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_3322_, v_a_3323_);
if (lean_obj_tag(v___x_3395_) == 0)
{
lean_object* v_a_3396_; lean_object* v___x_3398_; uint8_t v_isShared_3399_; uint8_t v_isSharedCheck_3501_; 
v_a_3396_ = lean_ctor_get(v___x_3395_, 0);
v_isSharedCheck_3501_ = !lean_is_exclusive(v___x_3395_);
if (v_isSharedCheck_3501_ == 0)
{
v___x_3398_ = v___x_3395_;
v_isShared_3399_ = v_isSharedCheck_3501_;
goto v_resetjp_3397_;
}
else
{
lean_inc(v_a_3396_);
lean_dec(v___x_3395_);
v___x_3398_ = lean_box(0);
v_isShared_3399_ = v_isSharedCheck_3501_;
goto v_resetjp_3397_;
}
v_resetjp_3397_:
{
lean_object* v___x_3455_; lean_object* v_cache_3456_; lean_object* v_inferType_3457_; lean_object* v___x_3458_; 
v___x_3455_ = lean_st_ref_get(v_a_3324_);
v_cache_3456_ = lean_ctor_get(v___x_3455_, 1);
lean_inc_ref(v_cache_3456_);
lean_dec(v___x_3455_);
v_inferType_3457_ = lean_ctor_get(v_cache_3456_, 0);
lean_inc_ref(v_inferType_3457_);
lean_dec_ref(v_cache_3456_);
v___x_3458_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_inferType_3457_, v_a_3396_);
if (lean_obj_tag(v___x_3458_) == 1)
{
lean_object* v_val_3459_; lean_object* v_fst_3460_; lean_object* v_snd_3461_; lean_object* v_expr_3462_; uint64_t v_configKey_3463_; lean_object* v_expr_3464_; uint64_t v_configKey_3465_; uint8_t v___x_3466_; 
v_val_3459_ = lean_ctor_get(v___x_3458_, 0);
lean_inc(v_val_3459_);
lean_dec_ref_known(v___x_3458_, 1);
v_fst_3460_ = lean_ctor_get(v_val_3459_, 0);
lean_inc(v_fst_3460_);
v_snd_3461_ = lean_ctor_get(v_val_3459_, 1);
lean_inc(v_snd_3461_);
lean_dec(v_val_3459_);
v_expr_3462_ = lean_ctor_get(v_a_3396_, 0);
v_configKey_3463_ = lean_ctor_get_uint64(v_a_3396_, sizeof(void*)*1);
v_expr_3464_ = lean_ctor_get(v_fst_3460_, 0);
lean_inc_ref(v_expr_3464_);
v_configKey_3465_ = lean_ctor_get_uint64(v_fst_3460_, sizeof(void*)*1);
lean_dec(v_fst_3460_);
v___x_3466_ = lean_uint64_dec_eq(v_configKey_3463_, v_configKey_3465_);
if (v___x_3466_ == 0)
{
lean_dec_ref(v_expr_3464_);
lean_dec(v_snd_3461_);
lean_dec_ref(v_inferType_3457_);
lean_del_object(v___x_3398_);
goto v___jp_3441_;
}
else
{
size_t v___x_3467_; uint8_t v___x_3468_; 
v___x_3467_ = ((size_t)64ULL);
v___x_3468_ = lean_expr_equal_budgeted(v_expr_3462_, v_expr_3464_, v___x_3467_);
lean_dec_ref(v_expr_3464_);
switch(v___x_3468_)
{
case 0:
{
lean_dec(v_snd_3461_);
lean_dec_ref(v_inferType_3457_);
lean_del_object(v___x_3398_);
goto v___jp_3441_;
}
case 1:
{
lean_object* v___x_3470_; 
lean_dec_ref(v_inferType_3457_);
lean_dec(v_a_3396_);
lean_dec(v_us_3375_);
lean_dec(v_declName_3374_);
if (v_isShared_3399_ == 0)
{
lean_ctor_set(v___x_3398_, 0, v_snd_3461_);
v___x_3470_ = v___x_3398_;
goto v_reusejp_3469_;
}
else
{
lean_object* v_reuseFailAlloc_3471_; 
v_reuseFailAlloc_3471_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3471_, 0, v_snd_3461_);
v___x_3470_ = v_reuseFailAlloc_3471_;
goto v_reusejp_3469_;
}
v_reusejp_3469_:
{
return v___x_3470_;
}
}
default: 
{
lean_object* v___x_3472_; lean_object* v___x_3473_; lean_object* v_cache_3474_; lean_object* v_mctx_3475_; lean_object* v_zetaDeltaFVarIds_3476_; lean_object* v_postponed_3477_; lean_object* v_diag_3478_; lean_object* v___x_3480_; uint8_t v_isShared_3481_; uint8_t v_isSharedCheck_3500_; 
lean_dec(v_snd_3461_);
lean_del_object(v___x_3398_);
v___x_3472_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_inferType_3457_, v_a_3396_);
v___x_3473_ = lean_st_ref_take(v_a_3324_);
v_cache_3474_ = lean_ctor_get(v___x_3473_, 1);
v_mctx_3475_ = lean_ctor_get(v___x_3473_, 0);
v_zetaDeltaFVarIds_3476_ = lean_ctor_get(v___x_3473_, 2);
v_postponed_3477_ = lean_ctor_get(v___x_3473_, 3);
v_diag_3478_ = lean_ctor_get(v___x_3473_, 4);
v_isSharedCheck_3500_ = !lean_is_exclusive(v___x_3473_);
if (v_isSharedCheck_3500_ == 0)
{
v___x_3480_ = v___x_3473_;
v_isShared_3481_ = v_isSharedCheck_3500_;
goto v_resetjp_3479_;
}
else
{
lean_inc(v_diag_3478_);
lean_inc(v_postponed_3477_);
lean_inc(v_zetaDeltaFVarIds_3476_);
lean_inc(v_cache_3474_);
lean_inc(v_mctx_3475_);
lean_dec(v___x_3473_);
v___x_3480_ = lean_box(0);
v_isShared_3481_ = v_isSharedCheck_3500_;
goto v_resetjp_3479_;
}
v_resetjp_3479_:
{
lean_object* v_funInfo_3482_; lean_object* v_synthInstance_3483_; lean_object* v_whnf_3484_; lean_object* v_defEqTrans_3485_; lean_object* v_defEqPerm_3486_; lean_object* v_unfold_3487_; lean_object* v___x_3489_; uint8_t v_isShared_3490_; uint8_t v_isSharedCheck_3498_; 
v_funInfo_3482_ = lean_ctor_get(v_cache_3474_, 1);
v_synthInstance_3483_ = lean_ctor_get(v_cache_3474_, 2);
v_whnf_3484_ = lean_ctor_get(v_cache_3474_, 3);
v_defEqTrans_3485_ = lean_ctor_get(v_cache_3474_, 4);
v_defEqPerm_3486_ = lean_ctor_get(v_cache_3474_, 5);
v_unfold_3487_ = lean_ctor_get(v_cache_3474_, 6);
v_isSharedCheck_3498_ = !lean_is_exclusive(v_cache_3474_);
if (v_isSharedCheck_3498_ == 0)
{
lean_object* v_unused_3499_; 
v_unused_3499_ = lean_ctor_get(v_cache_3474_, 0);
lean_dec(v_unused_3499_);
v___x_3489_ = v_cache_3474_;
v_isShared_3490_ = v_isSharedCheck_3498_;
goto v_resetjp_3488_;
}
else
{
lean_inc(v_unfold_3487_);
lean_inc(v_defEqPerm_3486_);
lean_inc(v_defEqTrans_3485_);
lean_inc(v_whnf_3484_);
lean_inc(v_synthInstance_3483_);
lean_inc(v_funInfo_3482_);
lean_dec(v_cache_3474_);
v___x_3489_ = lean_box(0);
v_isShared_3490_ = v_isSharedCheck_3498_;
goto v_resetjp_3488_;
}
v_resetjp_3488_:
{
lean_object* v___x_3492_; 
if (v_isShared_3490_ == 0)
{
lean_ctor_set(v___x_3489_, 0, v___x_3472_);
v___x_3492_ = v___x_3489_;
goto v_reusejp_3491_;
}
else
{
lean_object* v_reuseFailAlloc_3497_; 
v_reuseFailAlloc_3497_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3497_, 0, v___x_3472_);
lean_ctor_set(v_reuseFailAlloc_3497_, 1, v_funInfo_3482_);
lean_ctor_set(v_reuseFailAlloc_3497_, 2, v_synthInstance_3483_);
lean_ctor_set(v_reuseFailAlloc_3497_, 3, v_whnf_3484_);
lean_ctor_set(v_reuseFailAlloc_3497_, 4, v_defEqTrans_3485_);
lean_ctor_set(v_reuseFailAlloc_3497_, 5, v_defEqPerm_3486_);
lean_ctor_set(v_reuseFailAlloc_3497_, 6, v_unfold_3487_);
v___x_3492_ = v_reuseFailAlloc_3497_;
goto v_reusejp_3491_;
}
v_reusejp_3491_:
{
lean_object* v___x_3494_; 
if (v_isShared_3481_ == 0)
{
lean_ctor_set(v___x_3480_, 1, v___x_3492_);
v___x_3494_ = v___x_3480_;
goto v_reusejp_3493_;
}
else
{
lean_object* v_reuseFailAlloc_3496_; 
v_reuseFailAlloc_3496_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3496_, 0, v_mctx_3475_);
lean_ctor_set(v_reuseFailAlloc_3496_, 1, v___x_3492_);
lean_ctor_set(v_reuseFailAlloc_3496_, 2, v_zetaDeltaFVarIds_3476_);
lean_ctor_set(v_reuseFailAlloc_3496_, 3, v_postponed_3477_);
lean_ctor_set(v_reuseFailAlloc_3496_, 4, v_diag_3478_);
v___x_3494_ = v_reuseFailAlloc_3496_;
goto v_reusejp_3493_;
}
v_reusejp_3493_:
{
lean_object* v___x_3495_; 
v___x_3495_ = lean_st_ref_put(v_a_3324_, v___x_3494_);
goto v___jp_3441_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_3458_);
lean_dec_ref(v_inferType_3457_);
lean_del_object(v___x_3398_);
goto v___jp_3441_;
}
v___jp_3400_:
{
lean_object* v___x_3401_; 
v___x_3401_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(v_declName_3374_, v_us_3375_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
if (lean_obj_tag(v___x_3401_) == 0)
{
lean_object* v_a_3402_; uint8_t v___x_3403_; 
v_a_3402_ = lean_ctor_get(v___x_3401_, 0);
v___x_3403_ = l_Lean_Expr_hasMVar(v_a_3402_);
if (v___x_3403_ == 0)
{
lean_object* v___x_3405_; uint8_t v_isShared_3406_; uint8_t v_isSharedCheck_3439_; 
lean_inc(v_a_3402_);
v_isSharedCheck_3439_ = !lean_is_exclusive(v___x_3401_);
if (v_isSharedCheck_3439_ == 0)
{
lean_object* v_unused_3440_; 
v_unused_3440_ = lean_ctor_get(v___x_3401_, 0);
lean_dec(v_unused_3440_);
v___x_3405_ = v___x_3401_;
v_isShared_3406_ = v_isSharedCheck_3439_;
goto v_resetjp_3404_;
}
else
{
lean_dec(v___x_3401_);
v___x_3405_ = lean_box(0);
v_isShared_3406_ = v_isSharedCheck_3439_;
goto v_resetjp_3404_;
}
v_resetjp_3404_:
{
lean_object* v___x_3407_; lean_object* v_cache_3408_; lean_object* v_mctx_3409_; lean_object* v_zetaDeltaFVarIds_3410_; lean_object* v_postponed_3411_; lean_object* v_diag_3412_; lean_object* v___x_3414_; uint8_t v_isShared_3415_; uint8_t v_isSharedCheck_3438_; 
v___x_3407_ = lean_st_ref_take(v_a_3324_);
v_cache_3408_ = lean_ctor_get(v___x_3407_, 1);
v_mctx_3409_ = lean_ctor_get(v___x_3407_, 0);
v_zetaDeltaFVarIds_3410_ = lean_ctor_get(v___x_3407_, 2);
v_postponed_3411_ = lean_ctor_get(v___x_3407_, 3);
v_diag_3412_ = lean_ctor_get(v___x_3407_, 4);
v_isSharedCheck_3438_ = !lean_is_exclusive(v___x_3407_);
if (v_isSharedCheck_3438_ == 0)
{
v___x_3414_ = v___x_3407_;
v_isShared_3415_ = v_isSharedCheck_3438_;
goto v_resetjp_3413_;
}
else
{
lean_inc(v_diag_3412_);
lean_inc(v_postponed_3411_);
lean_inc(v_zetaDeltaFVarIds_3410_);
lean_inc(v_cache_3408_);
lean_inc(v_mctx_3409_);
lean_dec(v___x_3407_);
v___x_3414_ = lean_box(0);
v_isShared_3415_ = v_isSharedCheck_3438_;
goto v_resetjp_3413_;
}
v_resetjp_3413_:
{
lean_object* v_inferType_3416_; lean_object* v_funInfo_3417_; lean_object* v_synthInstance_3418_; lean_object* v_whnf_3419_; lean_object* v_defEqTrans_3420_; lean_object* v_defEqPerm_3421_; lean_object* v_unfold_3422_; lean_object* v___x_3424_; uint8_t v_isShared_3425_; uint8_t v_isSharedCheck_3437_; 
v_inferType_3416_ = lean_ctor_get(v_cache_3408_, 0);
v_funInfo_3417_ = lean_ctor_get(v_cache_3408_, 1);
v_synthInstance_3418_ = lean_ctor_get(v_cache_3408_, 2);
v_whnf_3419_ = lean_ctor_get(v_cache_3408_, 3);
v_defEqTrans_3420_ = lean_ctor_get(v_cache_3408_, 4);
v_defEqPerm_3421_ = lean_ctor_get(v_cache_3408_, 5);
v_unfold_3422_ = lean_ctor_get(v_cache_3408_, 6);
v_isSharedCheck_3437_ = !lean_is_exclusive(v_cache_3408_);
if (v_isSharedCheck_3437_ == 0)
{
v___x_3424_ = v_cache_3408_;
v_isShared_3425_ = v_isSharedCheck_3437_;
goto v_resetjp_3423_;
}
else
{
lean_inc(v_unfold_3422_);
lean_inc(v_defEqPerm_3421_);
lean_inc(v_defEqTrans_3420_);
lean_inc(v_whnf_3419_);
lean_inc(v_synthInstance_3418_);
lean_inc(v_funInfo_3417_);
lean_inc(v_inferType_3416_);
lean_dec(v_cache_3408_);
v___x_3424_ = lean_box(0);
v_isShared_3425_ = v_isSharedCheck_3437_;
goto v_resetjp_3423_;
}
v_resetjp_3423_:
{
lean_object* v___x_3426_; lean_object* v___x_3428_; 
lean_inc(v_a_3402_);
v___x_3426_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_inferType_3416_, v_a_3396_, v_a_3402_);
if (v_isShared_3425_ == 0)
{
lean_ctor_set(v___x_3424_, 0, v___x_3426_);
v___x_3428_ = v___x_3424_;
goto v_reusejp_3427_;
}
else
{
lean_object* v_reuseFailAlloc_3436_; 
v_reuseFailAlloc_3436_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3436_, 0, v___x_3426_);
lean_ctor_set(v_reuseFailAlloc_3436_, 1, v_funInfo_3417_);
lean_ctor_set(v_reuseFailAlloc_3436_, 2, v_synthInstance_3418_);
lean_ctor_set(v_reuseFailAlloc_3436_, 3, v_whnf_3419_);
lean_ctor_set(v_reuseFailAlloc_3436_, 4, v_defEqTrans_3420_);
lean_ctor_set(v_reuseFailAlloc_3436_, 5, v_defEqPerm_3421_);
lean_ctor_set(v_reuseFailAlloc_3436_, 6, v_unfold_3422_);
v___x_3428_ = v_reuseFailAlloc_3436_;
goto v_reusejp_3427_;
}
v_reusejp_3427_:
{
lean_object* v___x_3430_; 
if (v_isShared_3415_ == 0)
{
lean_ctor_set(v___x_3414_, 1, v___x_3428_);
v___x_3430_ = v___x_3414_;
goto v_reusejp_3429_;
}
else
{
lean_object* v_reuseFailAlloc_3435_; 
v_reuseFailAlloc_3435_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3435_, 0, v_mctx_3409_);
lean_ctor_set(v_reuseFailAlloc_3435_, 1, v___x_3428_);
lean_ctor_set(v_reuseFailAlloc_3435_, 2, v_zetaDeltaFVarIds_3410_);
lean_ctor_set(v_reuseFailAlloc_3435_, 3, v_postponed_3411_);
lean_ctor_set(v_reuseFailAlloc_3435_, 4, v_diag_3412_);
v___x_3430_ = v_reuseFailAlloc_3435_;
goto v_reusejp_3429_;
}
v_reusejp_3429_:
{
lean_object* v___x_3431_; lean_object* v___x_3433_; 
v___x_3431_ = lean_st_ref_put(v_a_3324_, v___x_3430_);
if (v_isShared_3406_ == 0)
{
v___x_3433_ = v___x_3405_;
goto v_reusejp_3432_;
}
else
{
lean_object* v_reuseFailAlloc_3434_; 
v_reuseFailAlloc_3434_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3434_, 0, v_a_3402_);
v___x_3433_ = v_reuseFailAlloc_3434_;
goto v_reusejp_3432_;
}
v_reusejp_3432_:
{
return v___x_3433_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_3396_);
return v___x_3401_;
}
}
else
{
lean_dec(v_a_3396_);
return v___x_3401_;
}
}
v___jp_3441_:
{
lean_object* v_toCold_3442_; lean_object* v_cancelTk_x3f_3443_; 
v_toCold_3442_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3443_ = lean_ctor_get(v_toCold_3442_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3443_) == 1)
{
lean_object* v_val_3444_; uint8_t v___x_3445_; 
v_val_3444_ = lean_ctor_get(v_cancelTk_x3f_3443_, 0);
v___x_3445_ = l_IO_CancelToken_isSet(v_val_3444_);
if (v___x_3445_ == 0)
{
goto v___jp_3400_;
}
else
{
lean_object* v___x_3446_; lean_object* v_a_3447_; lean_object* v___x_3449_; uint8_t v_isShared_3450_; uint8_t v_isSharedCheck_3454_; 
lean_dec(v_a_3396_);
lean_dec(v_us_3375_);
lean_dec(v_declName_3374_);
v___x_3446_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3447_ = lean_ctor_get(v___x_3446_, 0);
v_isSharedCheck_3454_ = !lean_is_exclusive(v___x_3446_);
if (v_isSharedCheck_3454_ == 0)
{
v___x_3449_ = v___x_3446_;
v_isShared_3450_ = v_isSharedCheck_3454_;
goto v_resetjp_3448_;
}
else
{
lean_inc(v_a_3447_);
lean_dec(v___x_3446_);
v___x_3449_ = lean_box(0);
v_isShared_3450_ = v_isSharedCheck_3454_;
goto v_resetjp_3448_;
}
v_resetjp_3448_:
{
lean_object* v___x_3452_; 
if (v_isShared_3450_ == 0)
{
v___x_3452_ = v___x_3449_;
goto v_reusejp_3451_;
}
else
{
lean_object* v_reuseFailAlloc_3453_; 
v_reuseFailAlloc_3453_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3453_, 0, v_a_3447_);
v___x_3452_ = v_reuseFailAlloc_3453_;
goto v_reusejp_3451_;
}
v_reusejp_3451_:
{
return v___x_3452_;
}
}
}
}
else
{
goto v___jp_3400_;
}
}
}
}
else
{
lean_object* v_a_3502_; lean_object* v___x_3504_; uint8_t v_isShared_3505_; uint8_t v_isSharedCheck_3509_; 
lean_dec(v_us_3375_);
lean_dec(v_declName_3374_);
v_a_3502_ = lean_ctor_get(v___x_3395_, 0);
v_isSharedCheck_3509_ = !lean_is_exclusive(v___x_3395_);
if (v_isSharedCheck_3509_ == 0)
{
v___x_3504_ = v___x_3395_;
v_isShared_3505_ = v_isSharedCheck_3509_;
goto v_resetjp_3503_;
}
else
{
lean_inc(v_a_3502_);
lean_dec(v___x_3395_);
v___x_3504_ = lean_box(0);
v_isShared_3505_ = v_isSharedCheck_3509_;
goto v_resetjp_3503_;
}
v_resetjp_3503_:
{
lean_object* v___x_3507_; 
if (v_isShared_3505_ == 0)
{
v___x_3507_ = v___x_3504_;
goto v_reusejp_3506_;
}
else
{
lean_object* v_reuseFailAlloc_3508_; 
v_reuseFailAlloc_3508_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3508_, 0, v_a_3502_);
v___x_3507_ = v_reuseFailAlloc_3508_;
goto v_reusejp_3506_;
}
v_reusejp_3506_:
{
return v___x_3507_;
}
}
}
}
else
{
lean_dec_ref_known(v_e_3322_, 2);
goto v___jp_3376_;
}
}
}
v___jp_3376_:
{
lean_object* v_toCold_3377_; lean_object* v_cancelTk_x3f_3378_; 
v_toCold_3377_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3378_ = lean_ctor_get(v_toCold_3377_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3378_) == 1)
{
lean_object* v_val_3379_; uint8_t v___x_3380_; 
v_val_3379_ = lean_ctor_get(v_cancelTk_x3f_3378_, 0);
v___x_3380_ = l_IO_CancelToken_isSet(v_val_3379_);
if (v___x_3380_ == 0)
{
lean_object* v___x_3381_; 
v___x_3381_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(v_declName_3374_, v_us_3375_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3381_;
}
else
{
lean_object* v___x_3382_; lean_object* v_a_3383_; lean_object* v___x_3385_; uint8_t v_isShared_3386_; uint8_t v_isSharedCheck_3390_; 
lean_dec(v_us_3375_);
lean_dec(v_declName_3374_);
v___x_3382_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3383_ = lean_ctor_get(v___x_3382_, 0);
v_isSharedCheck_3390_ = !lean_is_exclusive(v___x_3382_);
if (v_isSharedCheck_3390_ == 0)
{
v___x_3385_ = v___x_3382_;
v_isShared_3386_ = v_isSharedCheck_3390_;
goto v_resetjp_3384_;
}
else
{
lean_inc(v_a_3383_);
lean_dec(v___x_3382_);
v___x_3385_ = lean_box(0);
v_isShared_3386_ = v_isSharedCheck_3390_;
goto v_resetjp_3384_;
}
v_resetjp_3384_:
{
lean_object* v___x_3388_; 
if (v_isShared_3386_ == 0)
{
v___x_3388_ = v___x_3385_;
goto v_reusejp_3387_;
}
else
{
lean_object* v_reuseFailAlloc_3389_; 
v_reuseFailAlloc_3389_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3389_, 0, v_a_3383_);
v___x_3388_ = v_reuseFailAlloc_3389_;
goto v_reusejp_3387_;
}
v_reusejp_3387_:
{
return v___x_3388_;
}
}
}
}
else
{
lean_object* v___x_3391_; 
v___x_3391_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstType(v_declName_3374_, v_us_3375_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3391_;
}
}
}
case 5:
{
lean_object* v_fn_3510_; uint8_t v_cacheInferType_3511_; lean_object* v_nargs_3512_; lean_object* v___x_3513_; lean_object* v_dummy_3514_; lean_object* v___x_3515_; lean_object* v___x_3516_; lean_object* v___x_3517_; lean_object* v___x_3518_; 
v_fn_3510_ = lean_ctor_get(v_e_3322_, 0);
v_cacheInferType_3511_ = lean_ctor_get_uint8(v_a_3323_, sizeof(void*)*7 + 3);
v_nargs_3512_ = l_Lean_Expr_getAppNumArgs(v_e_3322_);
v___x_3513_ = l_Lean_Expr_getAppFn(v_fn_3510_);
v_dummy_3514_ = lean_obj_once(&l_Lean_Meta_inferProjType___closed__0, &l_Lean_Meta_inferProjType___closed__0_once, _init_l_Lean_Meta_inferProjType___closed__0);
lean_inc(v_nargs_3512_);
v___x_3515_ = lean_mk_array(v_nargs_3512_, v_dummy_3514_);
v___x_3516_ = lean_unsigned_to_nat(1u);
v___x_3517_ = lean_nat_sub(v_nargs_3512_, v___x_3516_);
lean_dec(v_nargs_3512_);
lean_inc_ref(v_e_3322_);
v___x_3518_ = l___private_Lean_Expr_0__Lean_Expr_getAppArgsAux(v_e_3322_, v___x_3515_, v___x_3517_);
if (v_cacheInferType_3511_ == 0)
{
lean_dec_ref_known(v_e_3322_, 2);
goto v___jp_3519_;
}
else
{
uint8_t v___x_3535_; 
v___x_3535_ = l_Lean_Expr_hasMVar(v_e_3322_);
if (v___x_3535_ == 0)
{
lean_object* v___x_3536_; 
v___x_3536_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_3322_, v_a_3323_);
if (lean_obj_tag(v___x_3536_) == 0)
{
lean_object* v_a_3537_; lean_object* v___x_3539_; uint8_t v_isShared_3540_; uint8_t v_isSharedCheck_3642_; 
v_a_3537_ = lean_ctor_get(v___x_3536_, 0);
v_isSharedCheck_3642_ = !lean_is_exclusive(v___x_3536_);
if (v_isSharedCheck_3642_ == 0)
{
v___x_3539_ = v___x_3536_;
v_isShared_3540_ = v_isSharedCheck_3642_;
goto v_resetjp_3538_;
}
else
{
lean_inc(v_a_3537_);
lean_dec(v___x_3536_);
v___x_3539_ = lean_box(0);
v_isShared_3540_ = v_isSharedCheck_3642_;
goto v_resetjp_3538_;
}
v_resetjp_3538_:
{
lean_object* v___x_3596_; lean_object* v_cache_3597_; lean_object* v_inferType_3598_; lean_object* v___x_3599_; 
v___x_3596_ = lean_st_ref_get(v_a_3324_);
v_cache_3597_ = lean_ctor_get(v___x_3596_, 1);
lean_inc_ref(v_cache_3597_);
lean_dec(v___x_3596_);
v_inferType_3598_ = lean_ctor_get(v_cache_3597_, 0);
lean_inc_ref(v_inferType_3598_);
lean_dec_ref(v_cache_3597_);
v___x_3599_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_inferType_3598_, v_a_3537_);
if (lean_obj_tag(v___x_3599_) == 1)
{
lean_object* v_val_3600_; lean_object* v_fst_3601_; lean_object* v_snd_3602_; lean_object* v_expr_3603_; uint64_t v_configKey_3604_; lean_object* v_expr_3605_; uint64_t v_configKey_3606_; uint8_t v___x_3607_; 
v_val_3600_ = lean_ctor_get(v___x_3599_, 0);
lean_inc(v_val_3600_);
lean_dec_ref_known(v___x_3599_, 1);
v_fst_3601_ = lean_ctor_get(v_val_3600_, 0);
lean_inc(v_fst_3601_);
v_snd_3602_ = lean_ctor_get(v_val_3600_, 1);
lean_inc(v_snd_3602_);
lean_dec(v_val_3600_);
v_expr_3603_ = lean_ctor_get(v_a_3537_, 0);
v_configKey_3604_ = lean_ctor_get_uint64(v_a_3537_, sizeof(void*)*1);
v_expr_3605_ = lean_ctor_get(v_fst_3601_, 0);
lean_inc_ref(v_expr_3605_);
v_configKey_3606_ = lean_ctor_get_uint64(v_fst_3601_, sizeof(void*)*1);
lean_dec(v_fst_3601_);
v___x_3607_ = lean_uint64_dec_eq(v_configKey_3604_, v_configKey_3606_);
if (v___x_3607_ == 0)
{
lean_dec_ref(v_expr_3605_);
lean_dec(v_snd_3602_);
lean_dec_ref(v_inferType_3598_);
lean_del_object(v___x_3539_);
goto v___jp_3582_;
}
else
{
size_t v___x_3608_; uint8_t v___x_3609_; 
v___x_3608_ = ((size_t)64ULL);
v___x_3609_ = lean_expr_equal_budgeted(v_expr_3603_, v_expr_3605_, v___x_3608_);
lean_dec_ref(v_expr_3605_);
switch(v___x_3609_)
{
case 0:
{
lean_dec(v_snd_3602_);
lean_dec_ref(v_inferType_3598_);
lean_del_object(v___x_3539_);
goto v___jp_3582_;
}
case 1:
{
lean_object* v___x_3611_; 
lean_dec_ref(v_inferType_3598_);
lean_dec(v_a_3537_);
lean_dec_ref(v___x_3518_);
lean_dec_ref(v___x_3513_);
if (v_isShared_3540_ == 0)
{
lean_ctor_set(v___x_3539_, 0, v_snd_3602_);
v___x_3611_ = v___x_3539_;
goto v_reusejp_3610_;
}
else
{
lean_object* v_reuseFailAlloc_3612_; 
v_reuseFailAlloc_3612_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3612_, 0, v_snd_3602_);
v___x_3611_ = v_reuseFailAlloc_3612_;
goto v_reusejp_3610_;
}
v_reusejp_3610_:
{
return v___x_3611_;
}
}
default: 
{
lean_object* v___x_3613_; lean_object* v___x_3614_; lean_object* v_cache_3615_; lean_object* v_mctx_3616_; lean_object* v_zetaDeltaFVarIds_3617_; lean_object* v_postponed_3618_; lean_object* v_diag_3619_; lean_object* v___x_3621_; uint8_t v_isShared_3622_; uint8_t v_isSharedCheck_3641_; 
lean_dec(v_snd_3602_);
lean_del_object(v___x_3539_);
v___x_3613_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_inferType_3598_, v_a_3537_);
v___x_3614_ = lean_st_ref_take(v_a_3324_);
v_cache_3615_ = lean_ctor_get(v___x_3614_, 1);
v_mctx_3616_ = lean_ctor_get(v___x_3614_, 0);
v_zetaDeltaFVarIds_3617_ = lean_ctor_get(v___x_3614_, 2);
v_postponed_3618_ = lean_ctor_get(v___x_3614_, 3);
v_diag_3619_ = lean_ctor_get(v___x_3614_, 4);
v_isSharedCheck_3641_ = !lean_is_exclusive(v___x_3614_);
if (v_isSharedCheck_3641_ == 0)
{
v___x_3621_ = v___x_3614_;
v_isShared_3622_ = v_isSharedCheck_3641_;
goto v_resetjp_3620_;
}
else
{
lean_inc(v_diag_3619_);
lean_inc(v_postponed_3618_);
lean_inc(v_zetaDeltaFVarIds_3617_);
lean_inc(v_cache_3615_);
lean_inc(v_mctx_3616_);
lean_dec(v___x_3614_);
v___x_3621_ = lean_box(0);
v_isShared_3622_ = v_isSharedCheck_3641_;
goto v_resetjp_3620_;
}
v_resetjp_3620_:
{
lean_object* v_funInfo_3623_; lean_object* v_synthInstance_3624_; lean_object* v_whnf_3625_; lean_object* v_defEqTrans_3626_; lean_object* v_defEqPerm_3627_; lean_object* v_unfold_3628_; lean_object* v___x_3630_; uint8_t v_isShared_3631_; uint8_t v_isSharedCheck_3639_; 
v_funInfo_3623_ = lean_ctor_get(v_cache_3615_, 1);
v_synthInstance_3624_ = lean_ctor_get(v_cache_3615_, 2);
v_whnf_3625_ = lean_ctor_get(v_cache_3615_, 3);
v_defEqTrans_3626_ = lean_ctor_get(v_cache_3615_, 4);
v_defEqPerm_3627_ = lean_ctor_get(v_cache_3615_, 5);
v_unfold_3628_ = lean_ctor_get(v_cache_3615_, 6);
v_isSharedCheck_3639_ = !lean_is_exclusive(v_cache_3615_);
if (v_isSharedCheck_3639_ == 0)
{
lean_object* v_unused_3640_; 
v_unused_3640_ = lean_ctor_get(v_cache_3615_, 0);
lean_dec(v_unused_3640_);
v___x_3630_ = v_cache_3615_;
v_isShared_3631_ = v_isSharedCheck_3639_;
goto v_resetjp_3629_;
}
else
{
lean_inc(v_unfold_3628_);
lean_inc(v_defEqPerm_3627_);
lean_inc(v_defEqTrans_3626_);
lean_inc(v_whnf_3625_);
lean_inc(v_synthInstance_3624_);
lean_inc(v_funInfo_3623_);
lean_dec(v_cache_3615_);
v___x_3630_ = lean_box(0);
v_isShared_3631_ = v_isSharedCheck_3639_;
goto v_resetjp_3629_;
}
v_resetjp_3629_:
{
lean_object* v___x_3633_; 
if (v_isShared_3631_ == 0)
{
lean_ctor_set(v___x_3630_, 0, v___x_3613_);
v___x_3633_ = v___x_3630_;
goto v_reusejp_3632_;
}
else
{
lean_object* v_reuseFailAlloc_3638_; 
v_reuseFailAlloc_3638_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3638_, 0, v___x_3613_);
lean_ctor_set(v_reuseFailAlloc_3638_, 1, v_funInfo_3623_);
lean_ctor_set(v_reuseFailAlloc_3638_, 2, v_synthInstance_3624_);
lean_ctor_set(v_reuseFailAlloc_3638_, 3, v_whnf_3625_);
lean_ctor_set(v_reuseFailAlloc_3638_, 4, v_defEqTrans_3626_);
lean_ctor_set(v_reuseFailAlloc_3638_, 5, v_defEqPerm_3627_);
lean_ctor_set(v_reuseFailAlloc_3638_, 6, v_unfold_3628_);
v___x_3633_ = v_reuseFailAlloc_3638_;
goto v_reusejp_3632_;
}
v_reusejp_3632_:
{
lean_object* v___x_3635_; 
if (v_isShared_3622_ == 0)
{
lean_ctor_set(v___x_3621_, 1, v___x_3633_);
v___x_3635_ = v___x_3621_;
goto v_reusejp_3634_;
}
else
{
lean_object* v_reuseFailAlloc_3637_; 
v_reuseFailAlloc_3637_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3637_, 0, v_mctx_3616_);
lean_ctor_set(v_reuseFailAlloc_3637_, 1, v___x_3633_);
lean_ctor_set(v_reuseFailAlloc_3637_, 2, v_zetaDeltaFVarIds_3617_);
lean_ctor_set(v_reuseFailAlloc_3637_, 3, v_postponed_3618_);
lean_ctor_set(v_reuseFailAlloc_3637_, 4, v_diag_3619_);
v___x_3635_ = v_reuseFailAlloc_3637_;
goto v_reusejp_3634_;
}
v_reusejp_3634_:
{
lean_object* v___x_3636_; 
v___x_3636_ = lean_st_ref_put(v_a_3324_, v___x_3635_);
goto v___jp_3582_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_3599_);
lean_dec_ref(v_inferType_3598_);
lean_del_object(v___x_3539_);
goto v___jp_3582_;
}
v___jp_3541_:
{
lean_object* v___x_3542_; 
v___x_3542_ = l_Lean_Meta_inferAppType(v___x_3513_, v___x_3518_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
lean_dec_ref(v___x_3518_);
if (lean_obj_tag(v___x_3542_) == 0)
{
lean_object* v_a_3543_; uint8_t v___x_3544_; 
v_a_3543_ = lean_ctor_get(v___x_3542_, 0);
v___x_3544_ = l_Lean_Expr_hasMVar(v_a_3543_);
if (v___x_3544_ == 0)
{
lean_object* v___x_3546_; uint8_t v_isShared_3547_; uint8_t v_isSharedCheck_3580_; 
lean_inc(v_a_3543_);
v_isSharedCheck_3580_ = !lean_is_exclusive(v___x_3542_);
if (v_isSharedCheck_3580_ == 0)
{
lean_object* v_unused_3581_; 
v_unused_3581_ = lean_ctor_get(v___x_3542_, 0);
lean_dec(v_unused_3581_);
v___x_3546_ = v___x_3542_;
v_isShared_3547_ = v_isSharedCheck_3580_;
goto v_resetjp_3545_;
}
else
{
lean_dec(v___x_3542_);
v___x_3546_ = lean_box(0);
v_isShared_3547_ = v_isSharedCheck_3580_;
goto v_resetjp_3545_;
}
v_resetjp_3545_:
{
lean_object* v___x_3548_; lean_object* v_cache_3549_; lean_object* v_mctx_3550_; lean_object* v_zetaDeltaFVarIds_3551_; lean_object* v_postponed_3552_; lean_object* v_diag_3553_; lean_object* v___x_3555_; uint8_t v_isShared_3556_; uint8_t v_isSharedCheck_3579_; 
v___x_3548_ = lean_st_ref_take(v_a_3324_);
v_cache_3549_ = lean_ctor_get(v___x_3548_, 1);
v_mctx_3550_ = lean_ctor_get(v___x_3548_, 0);
v_zetaDeltaFVarIds_3551_ = lean_ctor_get(v___x_3548_, 2);
v_postponed_3552_ = lean_ctor_get(v___x_3548_, 3);
v_diag_3553_ = lean_ctor_get(v___x_3548_, 4);
v_isSharedCheck_3579_ = !lean_is_exclusive(v___x_3548_);
if (v_isSharedCheck_3579_ == 0)
{
v___x_3555_ = v___x_3548_;
v_isShared_3556_ = v_isSharedCheck_3579_;
goto v_resetjp_3554_;
}
else
{
lean_inc(v_diag_3553_);
lean_inc(v_postponed_3552_);
lean_inc(v_zetaDeltaFVarIds_3551_);
lean_inc(v_cache_3549_);
lean_inc(v_mctx_3550_);
lean_dec(v___x_3548_);
v___x_3555_ = lean_box(0);
v_isShared_3556_ = v_isSharedCheck_3579_;
goto v_resetjp_3554_;
}
v_resetjp_3554_:
{
lean_object* v_inferType_3557_; lean_object* v_funInfo_3558_; lean_object* v_synthInstance_3559_; lean_object* v_whnf_3560_; lean_object* v_defEqTrans_3561_; lean_object* v_defEqPerm_3562_; lean_object* v_unfold_3563_; lean_object* v___x_3565_; uint8_t v_isShared_3566_; uint8_t v_isSharedCheck_3578_; 
v_inferType_3557_ = lean_ctor_get(v_cache_3549_, 0);
v_funInfo_3558_ = lean_ctor_get(v_cache_3549_, 1);
v_synthInstance_3559_ = lean_ctor_get(v_cache_3549_, 2);
v_whnf_3560_ = lean_ctor_get(v_cache_3549_, 3);
v_defEqTrans_3561_ = lean_ctor_get(v_cache_3549_, 4);
v_defEqPerm_3562_ = lean_ctor_get(v_cache_3549_, 5);
v_unfold_3563_ = lean_ctor_get(v_cache_3549_, 6);
v_isSharedCheck_3578_ = !lean_is_exclusive(v_cache_3549_);
if (v_isSharedCheck_3578_ == 0)
{
v___x_3565_ = v_cache_3549_;
v_isShared_3566_ = v_isSharedCheck_3578_;
goto v_resetjp_3564_;
}
else
{
lean_inc(v_unfold_3563_);
lean_inc(v_defEqPerm_3562_);
lean_inc(v_defEqTrans_3561_);
lean_inc(v_whnf_3560_);
lean_inc(v_synthInstance_3559_);
lean_inc(v_funInfo_3558_);
lean_inc(v_inferType_3557_);
lean_dec(v_cache_3549_);
v___x_3565_ = lean_box(0);
v_isShared_3566_ = v_isSharedCheck_3578_;
goto v_resetjp_3564_;
}
v_resetjp_3564_:
{
lean_object* v___x_3567_; lean_object* v___x_3569_; 
lean_inc(v_a_3543_);
v___x_3567_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_inferType_3557_, v_a_3537_, v_a_3543_);
if (v_isShared_3566_ == 0)
{
lean_ctor_set(v___x_3565_, 0, v___x_3567_);
v___x_3569_ = v___x_3565_;
goto v_reusejp_3568_;
}
else
{
lean_object* v_reuseFailAlloc_3577_; 
v_reuseFailAlloc_3577_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3577_, 0, v___x_3567_);
lean_ctor_set(v_reuseFailAlloc_3577_, 1, v_funInfo_3558_);
lean_ctor_set(v_reuseFailAlloc_3577_, 2, v_synthInstance_3559_);
lean_ctor_set(v_reuseFailAlloc_3577_, 3, v_whnf_3560_);
lean_ctor_set(v_reuseFailAlloc_3577_, 4, v_defEqTrans_3561_);
lean_ctor_set(v_reuseFailAlloc_3577_, 5, v_defEqPerm_3562_);
lean_ctor_set(v_reuseFailAlloc_3577_, 6, v_unfold_3563_);
v___x_3569_ = v_reuseFailAlloc_3577_;
goto v_reusejp_3568_;
}
v_reusejp_3568_:
{
lean_object* v___x_3571_; 
if (v_isShared_3556_ == 0)
{
lean_ctor_set(v___x_3555_, 1, v___x_3569_);
v___x_3571_ = v___x_3555_;
goto v_reusejp_3570_;
}
else
{
lean_object* v_reuseFailAlloc_3576_; 
v_reuseFailAlloc_3576_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3576_, 0, v_mctx_3550_);
lean_ctor_set(v_reuseFailAlloc_3576_, 1, v___x_3569_);
lean_ctor_set(v_reuseFailAlloc_3576_, 2, v_zetaDeltaFVarIds_3551_);
lean_ctor_set(v_reuseFailAlloc_3576_, 3, v_postponed_3552_);
lean_ctor_set(v_reuseFailAlloc_3576_, 4, v_diag_3553_);
v___x_3571_ = v_reuseFailAlloc_3576_;
goto v_reusejp_3570_;
}
v_reusejp_3570_:
{
lean_object* v___x_3572_; lean_object* v___x_3574_; 
v___x_3572_ = lean_st_ref_put(v_a_3324_, v___x_3571_);
if (v_isShared_3547_ == 0)
{
v___x_3574_ = v___x_3546_;
goto v_reusejp_3573_;
}
else
{
lean_object* v_reuseFailAlloc_3575_; 
v_reuseFailAlloc_3575_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3575_, 0, v_a_3543_);
v___x_3574_ = v_reuseFailAlloc_3575_;
goto v_reusejp_3573_;
}
v_reusejp_3573_:
{
return v___x_3574_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_3537_);
return v___x_3542_;
}
}
else
{
lean_dec(v_a_3537_);
return v___x_3542_;
}
}
v___jp_3582_:
{
lean_object* v_toCold_3583_; lean_object* v_cancelTk_x3f_3584_; 
v_toCold_3583_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3584_ = lean_ctor_get(v_toCold_3583_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3584_) == 1)
{
lean_object* v_val_3585_; uint8_t v___x_3586_; 
v_val_3585_ = lean_ctor_get(v_cancelTk_x3f_3584_, 0);
v___x_3586_ = l_IO_CancelToken_isSet(v_val_3585_);
if (v___x_3586_ == 0)
{
goto v___jp_3541_;
}
else
{
lean_object* v___x_3587_; lean_object* v_a_3588_; lean_object* v___x_3590_; uint8_t v_isShared_3591_; uint8_t v_isSharedCheck_3595_; 
lean_dec(v_a_3537_);
lean_dec_ref(v___x_3518_);
lean_dec_ref(v___x_3513_);
v___x_3587_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3588_ = lean_ctor_get(v___x_3587_, 0);
v_isSharedCheck_3595_ = !lean_is_exclusive(v___x_3587_);
if (v_isSharedCheck_3595_ == 0)
{
v___x_3590_ = v___x_3587_;
v_isShared_3591_ = v_isSharedCheck_3595_;
goto v_resetjp_3589_;
}
else
{
lean_inc(v_a_3588_);
lean_dec(v___x_3587_);
v___x_3590_ = lean_box(0);
v_isShared_3591_ = v_isSharedCheck_3595_;
goto v_resetjp_3589_;
}
v_resetjp_3589_:
{
lean_object* v___x_3593_; 
if (v_isShared_3591_ == 0)
{
v___x_3593_ = v___x_3590_;
goto v_reusejp_3592_;
}
else
{
lean_object* v_reuseFailAlloc_3594_; 
v_reuseFailAlloc_3594_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3594_, 0, v_a_3588_);
v___x_3593_ = v_reuseFailAlloc_3594_;
goto v_reusejp_3592_;
}
v_reusejp_3592_:
{
return v___x_3593_;
}
}
}
}
else
{
goto v___jp_3541_;
}
}
}
}
else
{
lean_object* v_a_3643_; lean_object* v___x_3645_; uint8_t v_isShared_3646_; uint8_t v_isSharedCheck_3650_; 
lean_dec_ref(v___x_3518_);
lean_dec_ref(v___x_3513_);
v_a_3643_ = lean_ctor_get(v___x_3536_, 0);
v_isSharedCheck_3650_ = !lean_is_exclusive(v___x_3536_);
if (v_isSharedCheck_3650_ == 0)
{
v___x_3645_ = v___x_3536_;
v_isShared_3646_ = v_isSharedCheck_3650_;
goto v_resetjp_3644_;
}
else
{
lean_inc(v_a_3643_);
lean_dec(v___x_3536_);
v___x_3645_ = lean_box(0);
v_isShared_3646_ = v_isSharedCheck_3650_;
goto v_resetjp_3644_;
}
v_resetjp_3644_:
{
lean_object* v___x_3648_; 
if (v_isShared_3646_ == 0)
{
v___x_3648_ = v___x_3645_;
goto v_reusejp_3647_;
}
else
{
lean_object* v_reuseFailAlloc_3649_; 
v_reuseFailAlloc_3649_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3649_, 0, v_a_3643_);
v___x_3648_ = v_reuseFailAlloc_3649_;
goto v_reusejp_3647_;
}
v_reusejp_3647_:
{
return v___x_3648_;
}
}
}
}
else
{
lean_dec_ref_known(v_e_3322_, 2);
goto v___jp_3519_;
}
}
v___jp_3519_:
{
lean_object* v_toCold_3520_; lean_object* v_cancelTk_x3f_3521_; 
v_toCold_3520_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3521_ = lean_ctor_get(v_toCold_3520_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3521_) == 1)
{
lean_object* v_val_3522_; uint8_t v___x_3523_; 
v_val_3522_ = lean_ctor_get(v_cancelTk_x3f_3521_, 0);
v___x_3523_ = l_IO_CancelToken_isSet(v_val_3522_);
if (v___x_3523_ == 0)
{
lean_object* v___x_3524_; 
v___x_3524_ = l_Lean_Meta_inferAppType(v___x_3513_, v___x_3518_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
lean_dec_ref(v___x_3518_);
return v___x_3524_;
}
else
{
lean_object* v___x_3525_; lean_object* v_a_3526_; lean_object* v___x_3528_; uint8_t v_isShared_3529_; uint8_t v_isSharedCheck_3533_; 
lean_dec_ref(v___x_3518_);
lean_dec_ref(v___x_3513_);
v___x_3525_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3526_ = lean_ctor_get(v___x_3525_, 0);
v_isSharedCheck_3533_ = !lean_is_exclusive(v___x_3525_);
if (v_isSharedCheck_3533_ == 0)
{
v___x_3528_ = v___x_3525_;
v_isShared_3529_ = v_isSharedCheck_3533_;
goto v_resetjp_3527_;
}
else
{
lean_inc(v_a_3526_);
lean_dec(v___x_3525_);
v___x_3528_ = lean_box(0);
v_isShared_3529_ = v_isSharedCheck_3533_;
goto v_resetjp_3527_;
}
v_resetjp_3527_:
{
lean_object* v___x_3531_; 
if (v_isShared_3529_ == 0)
{
v___x_3531_ = v___x_3528_;
goto v_reusejp_3530_;
}
else
{
lean_object* v_reuseFailAlloc_3532_; 
v_reuseFailAlloc_3532_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3532_, 0, v_a_3526_);
v___x_3531_ = v_reuseFailAlloc_3532_;
goto v_reusejp_3530_;
}
v_reusejp_3530_:
{
return v___x_3531_;
}
}
}
}
else
{
lean_object* v___x_3534_; 
v___x_3534_ = l_Lean_Meta_inferAppType(v___x_3513_, v___x_3518_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
lean_dec_ref(v___x_3518_);
return v___x_3534_;
}
}
}
case 7:
{
uint8_t v_cacheInferType_3651_; 
v_cacheInferType_3651_ = lean_ctor_get_uint8(v_a_3323_, sizeof(void*)*7 + 3);
if (v_cacheInferType_3651_ == 0)
{
goto v___jp_3328_;
}
else
{
uint8_t v___x_3652_; 
v___x_3652_ = l_Lean_Expr_hasMVar(v_e_3322_);
if (v___x_3652_ == 0)
{
lean_object* v___x_3653_; 
lean_inc_ref(v_e_3322_);
v___x_3653_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_3322_, v_a_3323_);
if (lean_obj_tag(v___x_3653_) == 0)
{
lean_object* v_a_3654_; lean_object* v___x_3656_; uint8_t v_isShared_3657_; uint8_t v_isSharedCheck_3759_; 
v_a_3654_ = lean_ctor_get(v___x_3653_, 0);
v_isSharedCheck_3759_ = !lean_is_exclusive(v___x_3653_);
if (v_isSharedCheck_3759_ == 0)
{
v___x_3656_ = v___x_3653_;
v_isShared_3657_ = v_isSharedCheck_3759_;
goto v_resetjp_3655_;
}
else
{
lean_inc(v_a_3654_);
lean_dec(v___x_3653_);
v___x_3656_ = lean_box(0);
v_isShared_3657_ = v_isSharedCheck_3759_;
goto v_resetjp_3655_;
}
v_resetjp_3655_:
{
lean_object* v___x_3713_; lean_object* v_cache_3714_; lean_object* v_inferType_3715_; lean_object* v___x_3716_; 
v___x_3713_ = lean_st_ref_get(v_a_3324_);
v_cache_3714_ = lean_ctor_get(v___x_3713_, 1);
lean_inc_ref(v_cache_3714_);
lean_dec(v___x_3713_);
v_inferType_3715_ = lean_ctor_get(v_cache_3714_, 0);
lean_inc_ref(v_inferType_3715_);
lean_dec_ref(v_cache_3714_);
v___x_3716_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_inferType_3715_, v_a_3654_);
if (lean_obj_tag(v___x_3716_) == 1)
{
lean_object* v_val_3717_; lean_object* v_fst_3718_; lean_object* v_snd_3719_; lean_object* v_expr_3720_; uint64_t v_configKey_3721_; lean_object* v_expr_3722_; uint64_t v_configKey_3723_; uint8_t v___x_3724_; 
v_val_3717_ = lean_ctor_get(v___x_3716_, 0);
lean_inc(v_val_3717_);
lean_dec_ref_known(v___x_3716_, 1);
v_fst_3718_ = lean_ctor_get(v_val_3717_, 0);
lean_inc(v_fst_3718_);
v_snd_3719_ = lean_ctor_get(v_val_3717_, 1);
lean_inc(v_snd_3719_);
lean_dec(v_val_3717_);
v_expr_3720_ = lean_ctor_get(v_a_3654_, 0);
v_configKey_3721_ = lean_ctor_get_uint64(v_a_3654_, sizeof(void*)*1);
v_expr_3722_ = lean_ctor_get(v_fst_3718_, 0);
lean_inc_ref(v_expr_3722_);
v_configKey_3723_ = lean_ctor_get_uint64(v_fst_3718_, sizeof(void*)*1);
lean_dec(v_fst_3718_);
v___x_3724_ = lean_uint64_dec_eq(v_configKey_3721_, v_configKey_3723_);
if (v___x_3724_ == 0)
{
lean_dec_ref(v_expr_3722_);
lean_dec(v_snd_3719_);
lean_dec_ref(v_inferType_3715_);
lean_del_object(v___x_3656_);
goto v___jp_3699_;
}
else
{
size_t v___x_3725_; uint8_t v___x_3726_; 
v___x_3725_ = ((size_t)64ULL);
v___x_3726_ = lean_expr_equal_budgeted(v_expr_3720_, v_expr_3722_, v___x_3725_);
lean_dec_ref(v_expr_3722_);
switch(v___x_3726_)
{
case 0:
{
lean_dec(v_snd_3719_);
lean_dec_ref(v_inferType_3715_);
lean_del_object(v___x_3656_);
goto v___jp_3699_;
}
case 1:
{
lean_object* v___x_3728_; 
lean_dec_ref(v_inferType_3715_);
lean_dec(v_a_3654_);
lean_dec_ref_known(v_e_3322_, 3);
if (v_isShared_3657_ == 0)
{
lean_ctor_set(v___x_3656_, 0, v_snd_3719_);
v___x_3728_ = v___x_3656_;
goto v_reusejp_3727_;
}
else
{
lean_object* v_reuseFailAlloc_3729_; 
v_reuseFailAlloc_3729_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3729_, 0, v_snd_3719_);
v___x_3728_ = v_reuseFailAlloc_3729_;
goto v_reusejp_3727_;
}
v_reusejp_3727_:
{
return v___x_3728_;
}
}
default: 
{
lean_object* v___x_3730_; lean_object* v___x_3731_; lean_object* v_cache_3732_; lean_object* v_mctx_3733_; lean_object* v_zetaDeltaFVarIds_3734_; lean_object* v_postponed_3735_; lean_object* v_diag_3736_; lean_object* v___x_3738_; uint8_t v_isShared_3739_; uint8_t v_isSharedCheck_3758_; 
lean_dec(v_snd_3719_);
lean_del_object(v___x_3656_);
v___x_3730_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_inferType_3715_, v_a_3654_);
v___x_3731_ = lean_st_ref_take(v_a_3324_);
v_cache_3732_ = lean_ctor_get(v___x_3731_, 1);
v_mctx_3733_ = lean_ctor_get(v___x_3731_, 0);
v_zetaDeltaFVarIds_3734_ = lean_ctor_get(v___x_3731_, 2);
v_postponed_3735_ = lean_ctor_get(v___x_3731_, 3);
v_diag_3736_ = lean_ctor_get(v___x_3731_, 4);
v_isSharedCheck_3758_ = !lean_is_exclusive(v___x_3731_);
if (v_isSharedCheck_3758_ == 0)
{
v___x_3738_ = v___x_3731_;
v_isShared_3739_ = v_isSharedCheck_3758_;
goto v_resetjp_3737_;
}
else
{
lean_inc(v_diag_3736_);
lean_inc(v_postponed_3735_);
lean_inc(v_zetaDeltaFVarIds_3734_);
lean_inc(v_cache_3732_);
lean_inc(v_mctx_3733_);
lean_dec(v___x_3731_);
v___x_3738_ = lean_box(0);
v_isShared_3739_ = v_isSharedCheck_3758_;
goto v_resetjp_3737_;
}
v_resetjp_3737_:
{
lean_object* v_funInfo_3740_; lean_object* v_synthInstance_3741_; lean_object* v_whnf_3742_; lean_object* v_defEqTrans_3743_; lean_object* v_defEqPerm_3744_; lean_object* v_unfold_3745_; lean_object* v___x_3747_; uint8_t v_isShared_3748_; uint8_t v_isSharedCheck_3756_; 
v_funInfo_3740_ = lean_ctor_get(v_cache_3732_, 1);
v_synthInstance_3741_ = lean_ctor_get(v_cache_3732_, 2);
v_whnf_3742_ = lean_ctor_get(v_cache_3732_, 3);
v_defEqTrans_3743_ = lean_ctor_get(v_cache_3732_, 4);
v_defEqPerm_3744_ = lean_ctor_get(v_cache_3732_, 5);
v_unfold_3745_ = lean_ctor_get(v_cache_3732_, 6);
v_isSharedCheck_3756_ = !lean_is_exclusive(v_cache_3732_);
if (v_isSharedCheck_3756_ == 0)
{
lean_object* v_unused_3757_; 
v_unused_3757_ = lean_ctor_get(v_cache_3732_, 0);
lean_dec(v_unused_3757_);
v___x_3747_ = v_cache_3732_;
v_isShared_3748_ = v_isSharedCheck_3756_;
goto v_resetjp_3746_;
}
else
{
lean_inc(v_unfold_3745_);
lean_inc(v_defEqPerm_3744_);
lean_inc(v_defEqTrans_3743_);
lean_inc(v_whnf_3742_);
lean_inc(v_synthInstance_3741_);
lean_inc(v_funInfo_3740_);
lean_dec(v_cache_3732_);
v___x_3747_ = lean_box(0);
v_isShared_3748_ = v_isSharedCheck_3756_;
goto v_resetjp_3746_;
}
v_resetjp_3746_:
{
lean_object* v___x_3750_; 
if (v_isShared_3748_ == 0)
{
lean_ctor_set(v___x_3747_, 0, v___x_3730_);
v___x_3750_ = v___x_3747_;
goto v_reusejp_3749_;
}
else
{
lean_object* v_reuseFailAlloc_3755_; 
v_reuseFailAlloc_3755_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3755_, 0, v___x_3730_);
lean_ctor_set(v_reuseFailAlloc_3755_, 1, v_funInfo_3740_);
lean_ctor_set(v_reuseFailAlloc_3755_, 2, v_synthInstance_3741_);
lean_ctor_set(v_reuseFailAlloc_3755_, 3, v_whnf_3742_);
lean_ctor_set(v_reuseFailAlloc_3755_, 4, v_defEqTrans_3743_);
lean_ctor_set(v_reuseFailAlloc_3755_, 5, v_defEqPerm_3744_);
lean_ctor_set(v_reuseFailAlloc_3755_, 6, v_unfold_3745_);
v___x_3750_ = v_reuseFailAlloc_3755_;
goto v_reusejp_3749_;
}
v_reusejp_3749_:
{
lean_object* v___x_3752_; 
if (v_isShared_3739_ == 0)
{
lean_ctor_set(v___x_3738_, 1, v___x_3750_);
v___x_3752_ = v___x_3738_;
goto v_reusejp_3751_;
}
else
{
lean_object* v_reuseFailAlloc_3754_; 
v_reuseFailAlloc_3754_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3754_, 0, v_mctx_3733_);
lean_ctor_set(v_reuseFailAlloc_3754_, 1, v___x_3750_);
lean_ctor_set(v_reuseFailAlloc_3754_, 2, v_zetaDeltaFVarIds_3734_);
lean_ctor_set(v_reuseFailAlloc_3754_, 3, v_postponed_3735_);
lean_ctor_set(v_reuseFailAlloc_3754_, 4, v_diag_3736_);
v___x_3752_ = v_reuseFailAlloc_3754_;
goto v_reusejp_3751_;
}
v_reusejp_3751_:
{
lean_object* v___x_3753_; 
v___x_3753_ = lean_st_ref_put(v_a_3324_, v___x_3752_);
goto v___jp_3699_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_3716_);
lean_dec_ref(v_inferType_3715_);
lean_del_object(v___x_3656_);
goto v___jp_3699_;
}
v___jp_3658_:
{
lean_object* v___x_3659_; 
v___x_3659_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
if (lean_obj_tag(v___x_3659_) == 0)
{
lean_object* v_a_3660_; uint8_t v___x_3661_; 
v_a_3660_ = lean_ctor_get(v___x_3659_, 0);
v___x_3661_ = l_Lean_Expr_hasMVar(v_a_3660_);
if (v___x_3661_ == 0)
{
lean_object* v___x_3663_; uint8_t v_isShared_3664_; uint8_t v_isSharedCheck_3697_; 
lean_inc(v_a_3660_);
v_isSharedCheck_3697_ = !lean_is_exclusive(v___x_3659_);
if (v_isSharedCheck_3697_ == 0)
{
lean_object* v_unused_3698_; 
v_unused_3698_ = lean_ctor_get(v___x_3659_, 0);
lean_dec(v_unused_3698_);
v___x_3663_ = v___x_3659_;
v_isShared_3664_ = v_isSharedCheck_3697_;
goto v_resetjp_3662_;
}
else
{
lean_dec(v___x_3659_);
v___x_3663_ = lean_box(0);
v_isShared_3664_ = v_isSharedCheck_3697_;
goto v_resetjp_3662_;
}
v_resetjp_3662_:
{
lean_object* v___x_3665_; lean_object* v_cache_3666_; lean_object* v_mctx_3667_; lean_object* v_zetaDeltaFVarIds_3668_; lean_object* v_postponed_3669_; lean_object* v_diag_3670_; lean_object* v___x_3672_; uint8_t v_isShared_3673_; uint8_t v_isSharedCheck_3696_; 
v___x_3665_ = lean_st_ref_take(v_a_3324_);
v_cache_3666_ = lean_ctor_get(v___x_3665_, 1);
v_mctx_3667_ = lean_ctor_get(v___x_3665_, 0);
v_zetaDeltaFVarIds_3668_ = lean_ctor_get(v___x_3665_, 2);
v_postponed_3669_ = lean_ctor_get(v___x_3665_, 3);
v_diag_3670_ = lean_ctor_get(v___x_3665_, 4);
v_isSharedCheck_3696_ = !lean_is_exclusive(v___x_3665_);
if (v_isSharedCheck_3696_ == 0)
{
v___x_3672_ = v___x_3665_;
v_isShared_3673_ = v_isSharedCheck_3696_;
goto v_resetjp_3671_;
}
else
{
lean_inc(v_diag_3670_);
lean_inc(v_postponed_3669_);
lean_inc(v_zetaDeltaFVarIds_3668_);
lean_inc(v_cache_3666_);
lean_inc(v_mctx_3667_);
lean_dec(v___x_3665_);
v___x_3672_ = lean_box(0);
v_isShared_3673_ = v_isSharedCheck_3696_;
goto v_resetjp_3671_;
}
v_resetjp_3671_:
{
lean_object* v_inferType_3674_; lean_object* v_funInfo_3675_; lean_object* v_synthInstance_3676_; lean_object* v_whnf_3677_; lean_object* v_defEqTrans_3678_; lean_object* v_defEqPerm_3679_; lean_object* v_unfold_3680_; lean_object* v___x_3682_; uint8_t v_isShared_3683_; uint8_t v_isSharedCheck_3695_; 
v_inferType_3674_ = lean_ctor_get(v_cache_3666_, 0);
v_funInfo_3675_ = lean_ctor_get(v_cache_3666_, 1);
v_synthInstance_3676_ = lean_ctor_get(v_cache_3666_, 2);
v_whnf_3677_ = lean_ctor_get(v_cache_3666_, 3);
v_defEqTrans_3678_ = lean_ctor_get(v_cache_3666_, 4);
v_defEqPerm_3679_ = lean_ctor_get(v_cache_3666_, 5);
v_unfold_3680_ = lean_ctor_get(v_cache_3666_, 6);
v_isSharedCheck_3695_ = !lean_is_exclusive(v_cache_3666_);
if (v_isSharedCheck_3695_ == 0)
{
v___x_3682_ = v_cache_3666_;
v_isShared_3683_ = v_isSharedCheck_3695_;
goto v_resetjp_3681_;
}
else
{
lean_inc(v_unfold_3680_);
lean_inc(v_defEqPerm_3679_);
lean_inc(v_defEqTrans_3678_);
lean_inc(v_whnf_3677_);
lean_inc(v_synthInstance_3676_);
lean_inc(v_funInfo_3675_);
lean_inc(v_inferType_3674_);
lean_dec(v_cache_3666_);
v___x_3682_ = lean_box(0);
v_isShared_3683_ = v_isSharedCheck_3695_;
goto v_resetjp_3681_;
}
v_resetjp_3681_:
{
lean_object* v___x_3684_; lean_object* v___x_3686_; 
lean_inc(v_a_3660_);
v___x_3684_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_inferType_3674_, v_a_3654_, v_a_3660_);
if (v_isShared_3683_ == 0)
{
lean_ctor_set(v___x_3682_, 0, v___x_3684_);
v___x_3686_ = v___x_3682_;
goto v_reusejp_3685_;
}
else
{
lean_object* v_reuseFailAlloc_3694_; 
v_reuseFailAlloc_3694_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3694_, 0, v___x_3684_);
lean_ctor_set(v_reuseFailAlloc_3694_, 1, v_funInfo_3675_);
lean_ctor_set(v_reuseFailAlloc_3694_, 2, v_synthInstance_3676_);
lean_ctor_set(v_reuseFailAlloc_3694_, 3, v_whnf_3677_);
lean_ctor_set(v_reuseFailAlloc_3694_, 4, v_defEqTrans_3678_);
lean_ctor_set(v_reuseFailAlloc_3694_, 5, v_defEqPerm_3679_);
lean_ctor_set(v_reuseFailAlloc_3694_, 6, v_unfold_3680_);
v___x_3686_ = v_reuseFailAlloc_3694_;
goto v_reusejp_3685_;
}
v_reusejp_3685_:
{
lean_object* v___x_3688_; 
if (v_isShared_3673_ == 0)
{
lean_ctor_set(v___x_3672_, 1, v___x_3686_);
v___x_3688_ = v___x_3672_;
goto v_reusejp_3687_;
}
else
{
lean_object* v_reuseFailAlloc_3693_; 
v_reuseFailAlloc_3693_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3693_, 0, v_mctx_3667_);
lean_ctor_set(v_reuseFailAlloc_3693_, 1, v___x_3686_);
lean_ctor_set(v_reuseFailAlloc_3693_, 2, v_zetaDeltaFVarIds_3668_);
lean_ctor_set(v_reuseFailAlloc_3693_, 3, v_postponed_3669_);
lean_ctor_set(v_reuseFailAlloc_3693_, 4, v_diag_3670_);
v___x_3688_ = v_reuseFailAlloc_3693_;
goto v_reusejp_3687_;
}
v_reusejp_3687_:
{
lean_object* v___x_3689_; lean_object* v___x_3691_; 
v___x_3689_ = lean_st_ref_put(v_a_3324_, v___x_3688_);
if (v_isShared_3664_ == 0)
{
v___x_3691_ = v___x_3663_;
goto v_reusejp_3690_;
}
else
{
lean_object* v_reuseFailAlloc_3692_; 
v_reuseFailAlloc_3692_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3692_, 0, v_a_3660_);
v___x_3691_ = v_reuseFailAlloc_3692_;
goto v_reusejp_3690_;
}
v_reusejp_3690_:
{
return v___x_3691_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_3654_);
return v___x_3659_;
}
}
else
{
lean_dec(v_a_3654_);
return v___x_3659_;
}
}
v___jp_3699_:
{
lean_object* v_toCold_3700_; lean_object* v_cancelTk_x3f_3701_; 
v_toCold_3700_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3701_ = lean_ctor_get(v_toCold_3700_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3701_) == 1)
{
lean_object* v_val_3702_; uint8_t v___x_3703_; 
v_val_3702_ = lean_ctor_get(v_cancelTk_x3f_3701_, 0);
v___x_3703_ = l_IO_CancelToken_isSet(v_val_3702_);
if (v___x_3703_ == 0)
{
goto v___jp_3658_;
}
else
{
lean_object* v___x_3704_; lean_object* v_a_3705_; lean_object* v___x_3707_; uint8_t v_isShared_3708_; uint8_t v_isSharedCheck_3712_; 
lean_dec(v_a_3654_);
lean_dec_ref_known(v_e_3322_, 3);
v___x_3704_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3705_ = lean_ctor_get(v___x_3704_, 0);
v_isSharedCheck_3712_ = !lean_is_exclusive(v___x_3704_);
if (v_isSharedCheck_3712_ == 0)
{
v___x_3707_ = v___x_3704_;
v_isShared_3708_ = v_isSharedCheck_3712_;
goto v_resetjp_3706_;
}
else
{
lean_inc(v_a_3705_);
lean_dec(v___x_3704_);
v___x_3707_ = lean_box(0);
v_isShared_3708_ = v_isSharedCheck_3712_;
goto v_resetjp_3706_;
}
v_resetjp_3706_:
{
lean_object* v___x_3710_; 
if (v_isShared_3708_ == 0)
{
v___x_3710_ = v___x_3707_;
goto v_reusejp_3709_;
}
else
{
lean_object* v_reuseFailAlloc_3711_; 
v_reuseFailAlloc_3711_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3711_, 0, v_a_3705_);
v___x_3710_ = v_reuseFailAlloc_3711_;
goto v_reusejp_3709_;
}
v_reusejp_3709_:
{
return v___x_3710_;
}
}
}
}
else
{
goto v___jp_3658_;
}
}
}
}
else
{
lean_object* v_a_3760_; lean_object* v___x_3762_; uint8_t v_isShared_3763_; uint8_t v_isSharedCheck_3767_; 
lean_dec_ref_known(v_e_3322_, 3);
v_a_3760_ = lean_ctor_get(v___x_3653_, 0);
v_isSharedCheck_3767_ = !lean_is_exclusive(v___x_3653_);
if (v_isSharedCheck_3767_ == 0)
{
v___x_3762_ = v___x_3653_;
v_isShared_3763_ = v_isSharedCheck_3767_;
goto v_resetjp_3761_;
}
else
{
lean_inc(v_a_3760_);
lean_dec(v___x_3653_);
v___x_3762_ = lean_box(0);
v_isShared_3763_ = v_isSharedCheck_3767_;
goto v_resetjp_3761_;
}
v_resetjp_3761_:
{
lean_object* v___x_3765_; 
if (v_isShared_3763_ == 0)
{
v___x_3765_ = v___x_3762_;
goto v_reusejp_3764_;
}
else
{
lean_object* v_reuseFailAlloc_3766_; 
v_reuseFailAlloc_3766_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3766_, 0, v_a_3760_);
v___x_3765_ = v_reuseFailAlloc_3766_;
goto v_reusejp_3764_;
}
v_reusejp_3764_:
{
return v___x_3765_;
}
}
}
}
else
{
goto v___jp_3328_;
}
}
}
case 9:
{
lean_object* v_a_3768_; lean_object* v___x_3769_; lean_object* v___x_3770_; 
v_a_3768_ = lean_ctor_get(v_e_3322_, 0);
lean_inc_ref(v_a_3768_);
lean_dec_ref_known(v_e_3322_, 1);
v___x_3769_ = l_Lean_Literal_type(v_a_3768_);
lean_dec_ref(v_a_3768_);
v___x_3770_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_3770_, 0, v___x_3769_);
return v___x_3770_;
}
case 10:
{
lean_object* v_expr_3771_; 
v_expr_3771_ = lean_ctor_get(v_e_3322_, 1);
lean_inc_ref(v_expr_3771_);
lean_dec_ref_known(v_e_3322_, 2);
v_e_3322_ = v_expr_3771_;
goto _start;
}
case 11:
{
lean_object* v_typeName_3773_; lean_object* v_idx_3774_; lean_object* v_struct_3775_; uint8_t v_cacheInferType_3792_; 
v_typeName_3773_ = lean_ctor_get(v_e_3322_, 0);
lean_inc(v_typeName_3773_);
v_idx_3774_ = lean_ctor_get(v_e_3322_, 1);
lean_inc(v_idx_3774_);
v_struct_3775_ = lean_ctor_get(v_e_3322_, 2);
lean_inc_ref(v_struct_3775_);
v_cacheInferType_3792_ = lean_ctor_get_uint8(v_a_3323_, sizeof(void*)*7 + 3);
if (v_cacheInferType_3792_ == 0)
{
lean_dec_ref_known(v_e_3322_, 3);
goto v___jp_3776_;
}
else
{
uint8_t v___x_3793_; 
v___x_3793_ = l_Lean_Expr_hasMVar(v_e_3322_);
if (v___x_3793_ == 0)
{
lean_object* v___x_3794_; 
v___x_3794_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_3322_, v_a_3323_);
if (lean_obj_tag(v___x_3794_) == 0)
{
lean_object* v_a_3795_; lean_object* v___x_3797_; uint8_t v_isShared_3798_; uint8_t v_isSharedCheck_3900_; 
v_a_3795_ = lean_ctor_get(v___x_3794_, 0);
v_isSharedCheck_3900_ = !lean_is_exclusive(v___x_3794_);
if (v_isSharedCheck_3900_ == 0)
{
v___x_3797_ = v___x_3794_;
v_isShared_3798_ = v_isSharedCheck_3900_;
goto v_resetjp_3796_;
}
else
{
lean_inc(v_a_3795_);
lean_dec(v___x_3794_);
v___x_3797_ = lean_box(0);
v_isShared_3798_ = v_isSharedCheck_3900_;
goto v_resetjp_3796_;
}
v_resetjp_3796_:
{
lean_object* v___x_3854_; lean_object* v_cache_3855_; lean_object* v_inferType_3856_; lean_object* v___x_3857_; 
v___x_3854_ = lean_st_ref_get(v_a_3324_);
v_cache_3855_ = lean_ctor_get(v___x_3854_, 1);
lean_inc_ref(v_cache_3855_);
lean_dec(v___x_3854_);
v_inferType_3856_ = lean_ctor_get(v_cache_3855_, 0);
lean_inc_ref(v_inferType_3856_);
lean_dec_ref(v_cache_3855_);
v___x_3857_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_inferType_3856_, v_a_3795_);
if (lean_obj_tag(v___x_3857_) == 1)
{
lean_object* v_val_3858_; lean_object* v_fst_3859_; lean_object* v_snd_3860_; lean_object* v_expr_3861_; uint64_t v_configKey_3862_; lean_object* v_expr_3863_; uint64_t v_configKey_3864_; uint8_t v___x_3865_; 
v_val_3858_ = lean_ctor_get(v___x_3857_, 0);
lean_inc(v_val_3858_);
lean_dec_ref_known(v___x_3857_, 1);
v_fst_3859_ = lean_ctor_get(v_val_3858_, 0);
lean_inc(v_fst_3859_);
v_snd_3860_ = lean_ctor_get(v_val_3858_, 1);
lean_inc(v_snd_3860_);
lean_dec(v_val_3858_);
v_expr_3861_ = lean_ctor_get(v_a_3795_, 0);
v_configKey_3862_ = lean_ctor_get_uint64(v_a_3795_, sizeof(void*)*1);
v_expr_3863_ = lean_ctor_get(v_fst_3859_, 0);
lean_inc_ref(v_expr_3863_);
v_configKey_3864_ = lean_ctor_get_uint64(v_fst_3859_, sizeof(void*)*1);
lean_dec(v_fst_3859_);
v___x_3865_ = lean_uint64_dec_eq(v_configKey_3862_, v_configKey_3864_);
if (v___x_3865_ == 0)
{
lean_dec_ref(v_expr_3863_);
lean_dec(v_snd_3860_);
lean_dec_ref(v_inferType_3856_);
lean_del_object(v___x_3797_);
goto v___jp_3840_;
}
else
{
size_t v___x_3866_; uint8_t v___x_3867_; 
v___x_3866_ = ((size_t)64ULL);
v___x_3867_ = lean_expr_equal_budgeted(v_expr_3861_, v_expr_3863_, v___x_3866_);
lean_dec_ref(v_expr_3863_);
switch(v___x_3867_)
{
case 0:
{
lean_dec(v_snd_3860_);
lean_dec_ref(v_inferType_3856_);
lean_del_object(v___x_3797_);
goto v___jp_3840_;
}
case 1:
{
lean_object* v___x_3869_; 
lean_dec_ref(v_inferType_3856_);
lean_dec(v_a_3795_);
lean_dec_ref(v_struct_3775_);
lean_dec(v_idx_3774_);
lean_dec(v_typeName_3773_);
if (v_isShared_3798_ == 0)
{
lean_ctor_set(v___x_3797_, 0, v_snd_3860_);
v___x_3869_ = v___x_3797_;
goto v_reusejp_3868_;
}
else
{
lean_object* v_reuseFailAlloc_3870_; 
v_reuseFailAlloc_3870_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3870_, 0, v_snd_3860_);
v___x_3869_ = v_reuseFailAlloc_3870_;
goto v_reusejp_3868_;
}
v_reusejp_3868_:
{
return v___x_3869_;
}
}
default: 
{
lean_object* v___x_3871_; lean_object* v___x_3872_; lean_object* v_cache_3873_; lean_object* v_mctx_3874_; lean_object* v_zetaDeltaFVarIds_3875_; lean_object* v_postponed_3876_; lean_object* v_diag_3877_; lean_object* v___x_3879_; uint8_t v_isShared_3880_; uint8_t v_isSharedCheck_3899_; 
lean_dec(v_snd_3860_);
lean_del_object(v___x_3797_);
v___x_3871_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_inferType_3856_, v_a_3795_);
v___x_3872_ = lean_st_ref_take(v_a_3324_);
v_cache_3873_ = lean_ctor_get(v___x_3872_, 1);
v_mctx_3874_ = lean_ctor_get(v___x_3872_, 0);
v_zetaDeltaFVarIds_3875_ = lean_ctor_get(v___x_3872_, 2);
v_postponed_3876_ = lean_ctor_get(v___x_3872_, 3);
v_diag_3877_ = lean_ctor_get(v___x_3872_, 4);
v_isSharedCheck_3899_ = !lean_is_exclusive(v___x_3872_);
if (v_isSharedCheck_3899_ == 0)
{
v___x_3879_ = v___x_3872_;
v_isShared_3880_ = v_isSharedCheck_3899_;
goto v_resetjp_3878_;
}
else
{
lean_inc(v_diag_3877_);
lean_inc(v_postponed_3876_);
lean_inc(v_zetaDeltaFVarIds_3875_);
lean_inc(v_cache_3873_);
lean_inc(v_mctx_3874_);
lean_dec(v___x_3872_);
v___x_3879_ = lean_box(0);
v_isShared_3880_ = v_isSharedCheck_3899_;
goto v_resetjp_3878_;
}
v_resetjp_3878_:
{
lean_object* v_funInfo_3881_; lean_object* v_synthInstance_3882_; lean_object* v_whnf_3883_; lean_object* v_defEqTrans_3884_; lean_object* v_defEqPerm_3885_; lean_object* v_unfold_3886_; lean_object* v___x_3888_; uint8_t v_isShared_3889_; uint8_t v_isSharedCheck_3897_; 
v_funInfo_3881_ = lean_ctor_get(v_cache_3873_, 1);
v_synthInstance_3882_ = lean_ctor_get(v_cache_3873_, 2);
v_whnf_3883_ = lean_ctor_get(v_cache_3873_, 3);
v_defEqTrans_3884_ = lean_ctor_get(v_cache_3873_, 4);
v_defEqPerm_3885_ = lean_ctor_get(v_cache_3873_, 5);
v_unfold_3886_ = lean_ctor_get(v_cache_3873_, 6);
v_isSharedCheck_3897_ = !lean_is_exclusive(v_cache_3873_);
if (v_isSharedCheck_3897_ == 0)
{
lean_object* v_unused_3898_; 
v_unused_3898_ = lean_ctor_get(v_cache_3873_, 0);
lean_dec(v_unused_3898_);
v___x_3888_ = v_cache_3873_;
v_isShared_3889_ = v_isSharedCheck_3897_;
goto v_resetjp_3887_;
}
else
{
lean_inc(v_unfold_3886_);
lean_inc(v_defEqPerm_3885_);
lean_inc(v_defEqTrans_3884_);
lean_inc(v_whnf_3883_);
lean_inc(v_synthInstance_3882_);
lean_inc(v_funInfo_3881_);
lean_dec(v_cache_3873_);
v___x_3888_ = lean_box(0);
v_isShared_3889_ = v_isSharedCheck_3897_;
goto v_resetjp_3887_;
}
v_resetjp_3887_:
{
lean_object* v___x_3891_; 
if (v_isShared_3889_ == 0)
{
lean_ctor_set(v___x_3888_, 0, v___x_3871_);
v___x_3891_ = v___x_3888_;
goto v_reusejp_3890_;
}
else
{
lean_object* v_reuseFailAlloc_3896_; 
v_reuseFailAlloc_3896_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3896_, 0, v___x_3871_);
lean_ctor_set(v_reuseFailAlloc_3896_, 1, v_funInfo_3881_);
lean_ctor_set(v_reuseFailAlloc_3896_, 2, v_synthInstance_3882_);
lean_ctor_set(v_reuseFailAlloc_3896_, 3, v_whnf_3883_);
lean_ctor_set(v_reuseFailAlloc_3896_, 4, v_defEqTrans_3884_);
lean_ctor_set(v_reuseFailAlloc_3896_, 5, v_defEqPerm_3885_);
lean_ctor_set(v_reuseFailAlloc_3896_, 6, v_unfold_3886_);
v___x_3891_ = v_reuseFailAlloc_3896_;
goto v_reusejp_3890_;
}
v_reusejp_3890_:
{
lean_object* v___x_3893_; 
if (v_isShared_3880_ == 0)
{
lean_ctor_set(v___x_3879_, 1, v___x_3891_);
v___x_3893_ = v___x_3879_;
goto v_reusejp_3892_;
}
else
{
lean_object* v_reuseFailAlloc_3895_; 
v_reuseFailAlloc_3895_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3895_, 0, v_mctx_3874_);
lean_ctor_set(v_reuseFailAlloc_3895_, 1, v___x_3891_);
lean_ctor_set(v_reuseFailAlloc_3895_, 2, v_zetaDeltaFVarIds_3875_);
lean_ctor_set(v_reuseFailAlloc_3895_, 3, v_postponed_3876_);
lean_ctor_set(v_reuseFailAlloc_3895_, 4, v_diag_3877_);
v___x_3893_ = v_reuseFailAlloc_3895_;
goto v_reusejp_3892_;
}
v_reusejp_3892_:
{
lean_object* v___x_3894_; 
v___x_3894_ = lean_st_ref_put(v_a_3324_, v___x_3893_);
goto v___jp_3840_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_3857_);
lean_dec_ref(v_inferType_3856_);
lean_del_object(v___x_3797_);
goto v___jp_3840_;
}
v___jp_3799_:
{
lean_object* v___x_3800_; 
v___x_3800_ = l_Lean_Meta_inferProjType(v_typeName_3773_, v_idx_3774_, v_struct_3775_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
if (lean_obj_tag(v___x_3800_) == 0)
{
lean_object* v_a_3801_; uint8_t v___x_3802_; 
v_a_3801_ = lean_ctor_get(v___x_3800_, 0);
v___x_3802_ = l_Lean_Expr_hasMVar(v_a_3801_);
if (v___x_3802_ == 0)
{
lean_object* v___x_3804_; uint8_t v_isShared_3805_; uint8_t v_isSharedCheck_3838_; 
lean_inc(v_a_3801_);
v_isSharedCheck_3838_ = !lean_is_exclusive(v___x_3800_);
if (v_isSharedCheck_3838_ == 0)
{
lean_object* v_unused_3839_; 
v_unused_3839_ = lean_ctor_get(v___x_3800_, 0);
lean_dec(v_unused_3839_);
v___x_3804_ = v___x_3800_;
v_isShared_3805_ = v_isSharedCheck_3838_;
goto v_resetjp_3803_;
}
else
{
lean_dec(v___x_3800_);
v___x_3804_ = lean_box(0);
v_isShared_3805_ = v_isSharedCheck_3838_;
goto v_resetjp_3803_;
}
v_resetjp_3803_:
{
lean_object* v___x_3806_; lean_object* v_cache_3807_; lean_object* v_mctx_3808_; lean_object* v_zetaDeltaFVarIds_3809_; lean_object* v_postponed_3810_; lean_object* v_diag_3811_; lean_object* v___x_3813_; uint8_t v_isShared_3814_; uint8_t v_isSharedCheck_3837_; 
v___x_3806_ = lean_st_ref_take(v_a_3324_);
v_cache_3807_ = lean_ctor_get(v___x_3806_, 1);
v_mctx_3808_ = lean_ctor_get(v___x_3806_, 0);
v_zetaDeltaFVarIds_3809_ = lean_ctor_get(v___x_3806_, 2);
v_postponed_3810_ = lean_ctor_get(v___x_3806_, 3);
v_diag_3811_ = lean_ctor_get(v___x_3806_, 4);
v_isSharedCheck_3837_ = !lean_is_exclusive(v___x_3806_);
if (v_isSharedCheck_3837_ == 0)
{
v___x_3813_ = v___x_3806_;
v_isShared_3814_ = v_isSharedCheck_3837_;
goto v_resetjp_3812_;
}
else
{
lean_inc(v_diag_3811_);
lean_inc(v_postponed_3810_);
lean_inc(v_zetaDeltaFVarIds_3809_);
lean_inc(v_cache_3807_);
lean_inc(v_mctx_3808_);
lean_dec(v___x_3806_);
v___x_3813_ = lean_box(0);
v_isShared_3814_ = v_isSharedCheck_3837_;
goto v_resetjp_3812_;
}
v_resetjp_3812_:
{
lean_object* v_inferType_3815_; lean_object* v_funInfo_3816_; lean_object* v_synthInstance_3817_; lean_object* v_whnf_3818_; lean_object* v_defEqTrans_3819_; lean_object* v_defEqPerm_3820_; lean_object* v_unfold_3821_; lean_object* v___x_3823_; uint8_t v_isShared_3824_; uint8_t v_isSharedCheck_3836_; 
v_inferType_3815_ = lean_ctor_get(v_cache_3807_, 0);
v_funInfo_3816_ = lean_ctor_get(v_cache_3807_, 1);
v_synthInstance_3817_ = lean_ctor_get(v_cache_3807_, 2);
v_whnf_3818_ = lean_ctor_get(v_cache_3807_, 3);
v_defEqTrans_3819_ = lean_ctor_get(v_cache_3807_, 4);
v_defEqPerm_3820_ = lean_ctor_get(v_cache_3807_, 5);
v_unfold_3821_ = lean_ctor_get(v_cache_3807_, 6);
v_isSharedCheck_3836_ = !lean_is_exclusive(v_cache_3807_);
if (v_isSharedCheck_3836_ == 0)
{
v___x_3823_ = v_cache_3807_;
v_isShared_3824_ = v_isSharedCheck_3836_;
goto v_resetjp_3822_;
}
else
{
lean_inc(v_unfold_3821_);
lean_inc(v_defEqPerm_3820_);
lean_inc(v_defEqTrans_3819_);
lean_inc(v_whnf_3818_);
lean_inc(v_synthInstance_3817_);
lean_inc(v_funInfo_3816_);
lean_inc(v_inferType_3815_);
lean_dec(v_cache_3807_);
v___x_3823_ = lean_box(0);
v_isShared_3824_ = v_isSharedCheck_3836_;
goto v_resetjp_3822_;
}
v_resetjp_3822_:
{
lean_object* v___x_3825_; lean_object* v___x_3827_; 
lean_inc(v_a_3801_);
v___x_3825_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_inferType_3815_, v_a_3795_, v_a_3801_);
if (v_isShared_3824_ == 0)
{
lean_ctor_set(v___x_3823_, 0, v___x_3825_);
v___x_3827_ = v___x_3823_;
goto v_reusejp_3826_;
}
else
{
lean_object* v_reuseFailAlloc_3835_; 
v_reuseFailAlloc_3835_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3835_, 0, v___x_3825_);
lean_ctor_set(v_reuseFailAlloc_3835_, 1, v_funInfo_3816_);
lean_ctor_set(v_reuseFailAlloc_3835_, 2, v_synthInstance_3817_);
lean_ctor_set(v_reuseFailAlloc_3835_, 3, v_whnf_3818_);
lean_ctor_set(v_reuseFailAlloc_3835_, 4, v_defEqTrans_3819_);
lean_ctor_set(v_reuseFailAlloc_3835_, 5, v_defEqPerm_3820_);
lean_ctor_set(v_reuseFailAlloc_3835_, 6, v_unfold_3821_);
v___x_3827_ = v_reuseFailAlloc_3835_;
goto v_reusejp_3826_;
}
v_reusejp_3826_:
{
lean_object* v___x_3829_; 
if (v_isShared_3814_ == 0)
{
lean_ctor_set(v___x_3813_, 1, v___x_3827_);
v___x_3829_ = v___x_3813_;
goto v_reusejp_3828_;
}
else
{
lean_object* v_reuseFailAlloc_3834_; 
v_reuseFailAlloc_3834_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3834_, 0, v_mctx_3808_);
lean_ctor_set(v_reuseFailAlloc_3834_, 1, v___x_3827_);
lean_ctor_set(v_reuseFailAlloc_3834_, 2, v_zetaDeltaFVarIds_3809_);
lean_ctor_set(v_reuseFailAlloc_3834_, 3, v_postponed_3810_);
lean_ctor_set(v_reuseFailAlloc_3834_, 4, v_diag_3811_);
v___x_3829_ = v_reuseFailAlloc_3834_;
goto v_reusejp_3828_;
}
v_reusejp_3828_:
{
lean_object* v___x_3830_; lean_object* v___x_3832_; 
v___x_3830_ = lean_st_ref_put(v_a_3324_, v___x_3829_);
if (v_isShared_3805_ == 0)
{
v___x_3832_ = v___x_3804_;
goto v_reusejp_3831_;
}
else
{
lean_object* v_reuseFailAlloc_3833_; 
v_reuseFailAlloc_3833_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3833_, 0, v_a_3801_);
v___x_3832_ = v_reuseFailAlloc_3833_;
goto v_reusejp_3831_;
}
v_reusejp_3831_:
{
return v___x_3832_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_3795_);
return v___x_3800_;
}
}
else
{
lean_dec(v_a_3795_);
return v___x_3800_;
}
}
v___jp_3840_:
{
lean_object* v_toCold_3841_; lean_object* v_cancelTk_x3f_3842_; 
v_toCold_3841_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3842_ = lean_ctor_get(v_toCold_3841_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3842_) == 1)
{
lean_object* v_val_3843_; uint8_t v___x_3844_; 
v_val_3843_ = lean_ctor_get(v_cancelTk_x3f_3842_, 0);
v___x_3844_ = l_IO_CancelToken_isSet(v_val_3843_);
if (v___x_3844_ == 0)
{
goto v___jp_3799_;
}
else
{
lean_object* v___x_3845_; lean_object* v_a_3846_; lean_object* v___x_3848_; uint8_t v_isShared_3849_; uint8_t v_isSharedCheck_3853_; 
lean_dec(v_a_3795_);
lean_dec_ref(v_struct_3775_);
lean_dec(v_idx_3774_);
lean_dec(v_typeName_3773_);
v___x_3845_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3846_ = lean_ctor_get(v___x_3845_, 0);
v_isSharedCheck_3853_ = !lean_is_exclusive(v___x_3845_);
if (v_isSharedCheck_3853_ == 0)
{
v___x_3848_ = v___x_3845_;
v_isShared_3849_ = v_isSharedCheck_3853_;
goto v_resetjp_3847_;
}
else
{
lean_inc(v_a_3846_);
lean_dec(v___x_3845_);
v___x_3848_ = lean_box(0);
v_isShared_3849_ = v_isSharedCheck_3853_;
goto v_resetjp_3847_;
}
v_resetjp_3847_:
{
lean_object* v___x_3851_; 
if (v_isShared_3849_ == 0)
{
v___x_3851_ = v___x_3848_;
goto v_reusejp_3850_;
}
else
{
lean_object* v_reuseFailAlloc_3852_; 
v_reuseFailAlloc_3852_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3852_, 0, v_a_3846_);
v___x_3851_ = v_reuseFailAlloc_3852_;
goto v_reusejp_3850_;
}
v_reusejp_3850_:
{
return v___x_3851_;
}
}
}
}
else
{
goto v___jp_3799_;
}
}
}
}
else
{
lean_object* v_a_3901_; lean_object* v___x_3903_; uint8_t v_isShared_3904_; uint8_t v_isSharedCheck_3908_; 
lean_dec_ref(v_struct_3775_);
lean_dec(v_idx_3774_);
lean_dec(v_typeName_3773_);
v_a_3901_ = lean_ctor_get(v___x_3794_, 0);
v_isSharedCheck_3908_ = !lean_is_exclusive(v___x_3794_);
if (v_isSharedCheck_3908_ == 0)
{
v___x_3903_ = v___x_3794_;
v_isShared_3904_ = v_isSharedCheck_3908_;
goto v_resetjp_3902_;
}
else
{
lean_inc(v_a_3901_);
lean_dec(v___x_3794_);
v___x_3903_ = lean_box(0);
v_isShared_3904_ = v_isSharedCheck_3908_;
goto v_resetjp_3902_;
}
v_resetjp_3902_:
{
lean_object* v___x_3906_; 
if (v_isShared_3904_ == 0)
{
v___x_3906_ = v___x_3903_;
goto v_reusejp_3905_;
}
else
{
lean_object* v_reuseFailAlloc_3907_; 
v_reuseFailAlloc_3907_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3907_, 0, v_a_3901_);
v___x_3906_ = v_reuseFailAlloc_3907_;
goto v_reusejp_3905_;
}
v_reusejp_3905_:
{
return v___x_3906_;
}
}
}
}
else
{
lean_dec_ref_known(v_e_3322_, 3);
goto v___jp_3776_;
}
}
v___jp_3776_:
{
lean_object* v_toCold_3777_; lean_object* v_cancelTk_x3f_3778_; 
v_toCold_3777_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3778_ = lean_ctor_get(v_toCold_3777_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3778_) == 1)
{
lean_object* v_val_3779_; uint8_t v___x_3780_; 
v_val_3779_ = lean_ctor_get(v_cancelTk_x3f_3778_, 0);
v___x_3780_ = l_IO_CancelToken_isSet(v_val_3779_);
if (v___x_3780_ == 0)
{
lean_object* v___x_3781_; 
v___x_3781_ = l_Lean_Meta_inferProjType(v_typeName_3773_, v_idx_3774_, v_struct_3775_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3781_;
}
else
{
lean_object* v___x_3782_; lean_object* v_a_3783_; lean_object* v___x_3785_; uint8_t v_isShared_3786_; uint8_t v_isSharedCheck_3790_; 
lean_dec_ref(v_struct_3775_);
lean_dec(v_idx_3774_);
lean_dec(v_typeName_3773_);
v___x_3782_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3783_ = lean_ctor_get(v___x_3782_, 0);
v_isSharedCheck_3790_ = !lean_is_exclusive(v___x_3782_);
if (v_isSharedCheck_3790_ == 0)
{
v___x_3785_ = v___x_3782_;
v_isShared_3786_ = v_isSharedCheck_3790_;
goto v_resetjp_3784_;
}
else
{
lean_inc(v_a_3783_);
lean_dec(v___x_3782_);
v___x_3785_ = lean_box(0);
v_isShared_3786_ = v_isSharedCheck_3790_;
goto v_resetjp_3784_;
}
v_resetjp_3784_:
{
lean_object* v___x_3788_; 
if (v_isShared_3786_ == 0)
{
v___x_3788_ = v___x_3785_;
goto v_reusejp_3787_;
}
else
{
lean_object* v_reuseFailAlloc_3789_; 
v_reuseFailAlloc_3789_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3789_, 0, v_a_3783_);
v___x_3788_ = v_reuseFailAlloc_3789_;
goto v_reusejp_3787_;
}
v_reusejp_3787_:
{
return v___x_3788_;
}
}
}
}
else
{
lean_object* v___x_3791_; 
v___x_3791_ = l_Lean_Meta_inferProjType(v_typeName_3773_, v_idx_3774_, v_struct_3775_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3791_;
}
}
}
default: 
{
uint8_t v_cacheInferType_3909_; 
v_cacheInferType_3909_ = lean_ctor_get_uint8(v_a_3323_, sizeof(void*)*7 + 3);
if (v_cacheInferType_3909_ == 0)
{
goto v___jp_3344_;
}
else
{
uint8_t v___x_3910_; 
v___x_3910_ = l_Lean_Expr_hasMVar(v_e_3322_);
if (v___x_3910_ == 0)
{
lean_object* v___x_3911_; 
lean_inc_ref(v_e_3322_);
v___x_3911_ = l_Lean_Meta_mkExprConfigCacheKey___redArg(v_e_3322_, v_a_3323_);
if (lean_obj_tag(v___x_3911_) == 0)
{
lean_object* v_a_3912_; lean_object* v___x_3914_; uint8_t v_isShared_3915_; uint8_t v_isSharedCheck_4017_; 
v_a_3912_ = lean_ctor_get(v___x_3911_, 0);
v_isSharedCheck_4017_ = !lean_is_exclusive(v___x_3911_);
if (v_isSharedCheck_4017_ == 0)
{
v___x_3914_ = v___x_3911_;
v_isShared_3915_ = v_isSharedCheck_4017_;
goto v_resetjp_3913_;
}
else
{
lean_inc(v_a_3912_);
lean_dec(v___x_3911_);
v___x_3914_ = lean_box(0);
v_isShared_3915_ = v_isSharedCheck_4017_;
goto v_resetjp_3913_;
}
v_resetjp_3913_:
{
lean_object* v___x_3971_; lean_object* v_cache_3972_; lean_object* v_inferType_3973_; lean_object* v___x_3974_; 
v___x_3971_ = lean_st_ref_get(v_a_3324_);
v_cache_3972_ = lean_ctor_get(v___x_3971_, 1);
lean_inc_ref(v_cache_3972_);
lean_dec(v___x_3971_);
v_inferType_3973_ = lean_ctor_get(v_cache_3972_, 0);
lean_inc_ref(v_inferType_3973_);
lean_dec_ref(v_cache_3972_);
v___x_3974_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_inferType_3973_, v_a_3912_);
if (lean_obj_tag(v___x_3974_) == 1)
{
lean_object* v_val_3975_; lean_object* v_fst_3976_; lean_object* v_snd_3977_; lean_object* v_expr_3978_; uint64_t v_configKey_3979_; lean_object* v_expr_3980_; uint64_t v_configKey_3981_; uint8_t v___x_3982_; 
v_val_3975_ = lean_ctor_get(v___x_3974_, 0);
lean_inc(v_val_3975_);
lean_dec_ref_known(v___x_3974_, 1);
v_fst_3976_ = lean_ctor_get(v_val_3975_, 0);
lean_inc(v_fst_3976_);
v_snd_3977_ = lean_ctor_get(v_val_3975_, 1);
lean_inc(v_snd_3977_);
lean_dec(v_val_3975_);
v_expr_3978_ = lean_ctor_get(v_a_3912_, 0);
v_configKey_3979_ = lean_ctor_get_uint64(v_a_3912_, sizeof(void*)*1);
v_expr_3980_ = lean_ctor_get(v_fst_3976_, 0);
lean_inc_ref(v_expr_3980_);
v_configKey_3981_ = lean_ctor_get_uint64(v_fst_3976_, sizeof(void*)*1);
lean_dec(v_fst_3976_);
v___x_3982_ = lean_uint64_dec_eq(v_configKey_3979_, v_configKey_3981_);
if (v___x_3982_ == 0)
{
lean_dec_ref(v_expr_3980_);
lean_dec(v_snd_3977_);
lean_dec_ref(v_inferType_3973_);
lean_del_object(v___x_3914_);
goto v___jp_3957_;
}
else
{
size_t v___x_3983_; uint8_t v___x_3984_; 
v___x_3983_ = ((size_t)64ULL);
v___x_3984_ = lean_expr_equal_budgeted(v_expr_3978_, v_expr_3980_, v___x_3983_);
lean_dec_ref(v_expr_3980_);
switch(v___x_3984_)
{
case 0:
{
lean_dec(v_snd_3977_);
lean_dec_ref(v_inferType_3973_);
lean_del_object(v___x_3914_);
goto v___jp_3957_;
}
case 1:
{
lean_object* v___x_3986_; 
lean_dec_ref(v_inferType_3973_);
lean_dec(v_a_3912_);
lean_dec_ref(v_e_3322_);
if (v_isShared_3915_ == 0)
{
lean_ctor_set(v___x_3914_, 0, v_snd_3977_);
v___x_3986_ = v___x_3914_;
goto v_reusejp_3985_;
}
else
{
lean_object* v_reuseFailAlloc_3987_; 
v_reuseFailAlloc_3987_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3987_, 0, v_snd_3977_);
v___x_3986_ = v_reuseFailAlloc_3987_;
goto v_reusejp_3985_;
}
v_reusejp_3985_:
{
return v___x_3986_;
}
}
default: 
{
lean_object* v___x_3988_; lean_object* v___x_3989_; lean_object* v_cache_3990_; lean_object* v_mctx_3991_; lean_object* v_zetaDeltaFVarIds_3992_; lean_object* v_postponed_3993_; lean_object* v_diag_3994_; lean_object* v___x_3996_; uint8_t v_isShared_3997_; uint8_t v_isSharedCheck_4016_; 
lean_dec(v_snd_3977_);
lean_del_object(v___x_3914_);
v___x_3988_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_inferType_3973_, v_a_3912_);
v___x_3989_ = lean_st_ref_take(v_a_3324_);
v_cache_3990_ = lean_ctor_get(v___x_3989_, 1);
v_mctx_3991_ = lean_ctor_get(v___x_3989_, 0);
v_zetaDeltaFVarIds_3992_ = lean_ctor_get(v___x_3989_, 2);
v_postponed_3993_ = lean_ctor_get(v___x_3989_, 3);
v_diag_3994_ = lean_ctor_get(v___x_3989_, 4);
v_isSharedCheck_4016_ = !lean_is_exclusive(v___x_3989_);
if (v_isSharedCheck_4016_ == 0)
{
v___x_3996_ = v___x_3989_;
v_isShared_3997_ = v_isSharedCheck_4016_;
goto v_resetjp_3995_;
}
else
{
lean_inc(v_diag_3994_);
lean_inc(v_postponed_3993_);
lean_inc(v_zetaDeltaFVarIds_3992_);
lean_inc(v_cache_3990_);
lean_inc(v_mctx_3991_);
lean_dec(v___x_3989_);
v___x_3996_ = lean_box(0);
v_isShared_3997_ = v_isSharedCheck_4016_;
goto v_resetjp_3995_;
}
v_resetjp_3995_:
{
lean_object* v_funInfo_3998_; lean_object* v_synthInstance_3999_; lean_object* v_whnf_4000_; lean_object* v_defEqTrans_4001_; lean_object* v_defEqPerm_4002_; lean_object* v_unfold_4003_; lean_object* v___x_4005_; uint8_t v_isShared_4006_; uint8_t v_isSharedCheck_4014_; 
v_funInfo_3998_ = lean_ctor_get(v_cache_3990_, 1);
v_synthInstance_3999_ = lean_ctor_get(v_cache_3990_, 2);
v_whnf_4000_ = lean_ctor_get(v_cache_3990_, 3);
v_defEqTrans_4001_ = lean_ctor_get(v_cache_3990_, 4);
v_defEqPerm_4002_ = lean_ctor_get(v_cache_3990_, 5);
v_unfold_4003_ = lean_ctor_get(v_cache_3990_, 6);
v_isSharedCheck_4014_ = !lean_is_exclusive(v_cache_3990_);
if (v_isSharedCheck_4014_ == 0)
{
lean_object* v_unused_4015_; 
v_unused_4015_ = lean_ctor_get(v_cache_3990_, 0);
lean_dec(v_unused_4015_);
v___x_4005_ = v_cache_3990_;
v_isShared_4006_ = v_isSharedCheck_4014_;
goto v_resetjp_4004_;
}
else
{
lean_inc(v_unfold_4003_);
lean_inc(v_defEqPerm_4002_);
lean_inc(v_defEqTrans_4001_);
lean_inc(v_whnf_4000_);
lean_inc(v_synthInstance_3999_);
lean_inc(v_funInfo_3998_);
lean_dec(v_cache_3990_);
v___x_4005_ = lean_box(0);
v_isShared_4006_ = v_isSharedCheck_4014_;
goto v_resetjp_4004_;
}
v_resetjp_4004_:
{
lean_object* v___x_4008_; 
if (v_isShared_4006_ == 0)
{
lean_ctor_set(v___x_4005_, 0, v___x_3988_);
v___x_4008_ = v___x_4005_;
goto v_reusejp_4007_;
}
else
{
lean_object* v_reuseFailAlloc_4013_; 
v_reuseFailAlloc_4013_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_4013_, 0, v___x_3988_);
lean_ctor_set(v_reuseFailAlloc_4013_, 1, v_funInfo_3998_);
lean_ctor_set(v_reuseFailAlloc_4013_, 2, v_synthInstance_3999_);
lean_ctor_set(v_reuseFailAlloc_4013_, 3, v_whnf_4000_);
lean_ctor_set(v_reuseFailAlloc_4013_, 4, v_defEqTrans_4001_);
lean_ctor_set(v_reuseFailAlloc_4013_, 5, v_defEqPerm_4002_);
lean_ctor_set(v_reuseFailAlloc_4013_, 6, v_unfold_4003_);
v___x_4008_ = v_reuseFailAlloc_4013_;
goto v_reusejp_4007_;
}
v_reusejp_4007_:
{
lean_object* v___x_4010_; 
if (v_isShared_3997_ == 0)
{
lean_ctor_set(v___x_3996_, 1, v___x_4008_);
v___x_4010_ = v___x_3996_;
goto v_reusejp_4009_;
}
else
{
lean_object* v_reuseFailAlloc_4012_; 
v_reuseFailAlloc_4012_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_4012_, 0, v_mctx_3991_);
lean_ctor_set(v_reuseFailAlloc_4012_, 1, v___x_4008_);
lean_ctor_set(v_reuseFailAlloc_4012_, 2, v_zetaDeltaFVarIds_3992_);
lean_ctor_set(v_reuseFailAlloc_4012_, 3, v_postponed_3993_);
lean_ctor_set(v_reuseFailAlloc_4012_, 4, v_diag_3994_);
v___x_4010_ = v_reuseFailAlloc_4012_;
goto v_reusejp_4009_;
}
v_reusejp_4009_:
{
lean_object* v___x_4011_; 
v___x_4011_ = lean_st_ref_put(v_a_3324_, v___x_4010_);
goto v___jp_3957_;
}
}
}
}
}
}
}
}
else
{
lean_dec(v___x_3974_);
lean_dec_ref(v_inferType_3973_);
lean_del_object(v___x_3914_);
goto v___jp_3957_;
}
v___jp_3916_:
{
lean_object* v___x_3917_; 
v___x_3917_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
if (lean_obj_tag(v___x_3917_) == 0)
{
lean_object* v_a_3918_; uint8_t v___x_3919_; 
v_a_3918_ = lean_ctor_get(v___x_3917_, 0);
v___x_3919_ = l_Lean_Expr_hasMVar(v_a_3918_);
if (v___x_3919_ == 0)
{
lean_object* v___x_3921_; uint8_t v_isShared_3922_; uint8_t v_isSharedCheck_3955_; 
lean_inc(v_a_3918_);
v_isSharedCheck_3955_ = !lean_is_exclusive(v___x_3917_);
if (v_isSharedCheck_3955_ == 0)
{
lean_object* v_unused_3956_; 
v_unused_3956_ = lean_ctor_get(v___x_3917_, 0);
lean_dec(v_unused_3956_);
v___x_3921_ = v___x_3917_;
v_isShared_3922_ = v_isSharedCheck_3955_;
goto v_resetjp_3920_;
}
else
{
lean_dec(v___x_3917_);
v___x_3921_ = lean_box(0);
v_isShared_3922_ = v_isSharedCheck_3955_;
goto v_resetjp_3920_;
}
v_resetjp_3920_:
{
lean_object* v___x_3923_; lean_object* v_cache_3924_; lean_object* v_mctx_3925_; lean_object* v_zetaDeltaFVarIds_3926_; lean_object* v_postponed_3927_; lean_object* v_diag_3928_; lean_object* v___x_3930_; uint8_t v_isShared_3931_; uint8_t v_isSharedCheck_3954_; 
v___x_3923_ = lean_st_ref_take(v_a_3324_);
v_cache_3924_ = lean_ctor_get(v___x_3923_, 1);
v_mctx_3925_ = lean_ctor_get(v___x_3923_, 0);
v_zetaDeltaFVarIds_3926_ = lean_ctor_get(v___x_3923_, 2);
v_postponed_3927_ = lean_ctor_get(v___x_3923_, 3);
v_diag_3928_ = lean_ctor_get(v___x_3923_, 4);
v_isSharedCheck_3954_ = !lean_is_exclusive(v___x_3923_);
if (v_isSharedCheck_3954_ == 0)
{
v___x_3930_ = v___x_3923_;
v_isShared_3931_ = v_isSharedCheck_3954_;
goto v_resetjp_3929_;
}
else
{
lean_inc(v_diag_3928_);
lean_inc(v_postponed_3927_);
lean_inc(v_zetaDeltaFVarIds_3926_);
lean_inc(v_cache_3924_);
lean_inc(v_mctx_3925_);
lean_dec(v___x_3923_);
v___x_3930_ = lean_box(0);
v_isShared_3931_ = v_isSharedCheck_3954_;
goto v_resetjp_3929_;
}
v_resetjp_3929_:
{
lean_object* v_inferType_3932_; lean_object* v_funInfo_3933_; lean_object* v_synthInstance_3934_; lean_object* v_whnf_3935_; lean_object* v_defEqTrans_3936_; lean_object* v_defEqPerm_3937_; lean_object* v_unfold_3938_; lean_object* v___x_3940_; uint8_t v_isShared_3941_; uint8_t v_isSharedCheck_3953_; 
v_inferType_3932_ = lean_ctor_get(v_cache_3924_, 0);
v_funInfo_3933_ = lean_ctor_get(v_cache_3924_, 1);
v_synthInstance_3934_ = lean_ctor_get(v_cache_3924_, 2);
v_whnf_3935_ = lean_ctor_get(v_cache_3924_, 3);
v_defEqTrans_3936_ = lean_ctor_get(v_cache_3924_, 4);
v_defEqPerm_3937_ = lean_ctor_get(v_cache_3924_, 5);
v_unfold_3938_ = lean_ctor_get(v_cache_3924_, 6);
v_isSharedCheck_3953_ = !lean_is_exclusive(v_cache_3924_);
if (v_isSharedCheck_3953_ == 0)
{
v___x_3940_ = v_cache_3924_;
v_isShared_3941_ = v_isSharedCheck_3953_;
goto v_resetjp_3939_;
}
else
{
lean_inc(v_unfold_3938_);
lean_inc(v_defEqPerm_3937_);
lean_inc(v_defEqTrans_3936_);
lean_inc(v_whnf_3935_);
lean_inc(v_synthInstance_3934_);
lean_inc(v_funInfo_3933_);
lean_inc(v_inferType_3932_);
lean_dec(v_cache_3924_);
v___x_3940_ = lean_box(0);
v_isShared_3941_ = v_isSharedCheck_3953_;
goto v_resetjp_3939_;
}
v_resetjp_3939_:
{
lean_object* v___x_3942_; lean_object* v___x_3944_; 
lean_inc(v_a_3918_);
v___x_3942_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_inferType_3932_, v_a_3912_, v_a_3918_);
if (v_isShared_3941_ == 0)
{
lean_ctor_set(v___x_3940_, 0, v___x_3942_);
v___x_3944_ = v___x_3940_;
goto v_reusejp_3943_;
}
else
{
lean_object* v_reuseFailAlloc_3952_; 
v_reuseFailAlloc_3952_ = lean_alloc_ctor(0, 7, 0);
lean_ctor_set(v_reuseFailAlloc_3952_, 0, v___x_3942_);
lean_ctor_set(v_reuseFailAlloc_3952_, 1, v_funInfo_3933_);
lean_ctor_set(v_reuseFailAlloc_3952_, 2, v_synthInstance_3934_);
lean_ctor_set(v_reuseFailAlloc_3952_, 3, v_whnf_3935_);
lean_ctor_set(v_reuseFailAlloc_3952_, 4, v_defEqTrans_3936_);
lean_ctor_set(v_reuseFailAlloc_3952_, 5, v_defEqPerm_3937_);
lean_ctor_set(v_reuseFailAlloc_3952_, 6, v_unfold_3938_);
v___x_3944_ = v_reuseFailAlloc_3952_;
goto v_reusejp_3943_;
}
v_reusejp_3943_:
{
lean_object* v___x_3946_; 
if (v_isShared_3931_ == 0)
{
lean_ctor_set(v___x_3930_, 1, v___x_3944_);
v___x_3946_ = v___x_3930_;
goto v_reusejp_3945_;
}
else
{
lean_object* v_reuseFailAlloc_3951_; 
v_reuseFailAlloc_3951_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_3951_, 0, v_mctx_3925_);
lean_ctor_set(v_reuseFailAlloc_3951_, 1, v___x_3944_);
lean_ctor_set(v_reuseFailAlloc_3951_, 2, v_zetaDeltaFVarIds_3926_);
lean_ctor_set(v_reuseFailAlloc_3951_, 3, v_postponed_3927_);
lean_ctor_set(v_reuseFailAlloc_3951_, 4, v_diag_3928_);
v___x_3946_ = v_reuseFailAlloc_3951_;
goto v_reusejp_3945_;
}
v_reusejp_3945_:
{
lean_object* v___x_3947_; lean_object* v___x_3949_; 
v___x_3947_ = lean_st_ref_put(v_a_3324_, v___x_3946_);
if (v_isShared_3922_ == 0)
{
v___x_3949_ = v___x_3921_;
goto v_reusejp_3948_;
}
else
{
lean_object* v_reuseFailAlloc_3950_; 
v_reuseFailAlloc_3950_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3950_, 0, v_a_3918_);
v___x_3949_ = v_reuseFailAlloc_3950_;
goto v_reusejp_3948_;
}
v_reusejp_3948_:
{
return v___x_3949_;
}
}
}
}
}
}
}
else
{
lean_dec(v_a_3912_);
return v___x_3917_;
}
}
else
{
lean_dec(v_a_3912_);
return v___x_3917_;
}
}
v___jp_3957_:
{
lean_object* v_toCold_3958_; lean_object* v_cancelTk_x3f_3959_; 
v_toCold_3958_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3959_ = lean_ctor_get(v_toCold_3958_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3959_) == 1)
{
lean_object* v_val_3960_; uint8_t v___x_3961_; 
v_val_3960_ = lean_ctor_get(v_cancelTk_x3f_3959_, 0);
v___x_3961_ = l_IO_CancelToken_isSet(v_val_3960_);
if (v___x_3961_ == 0)
{
goto v___jp_3916_;
}
else
{
lean_object* v___x_3962_; lean_object* v_a_3963_; lean_object* v___x_3965_; uint8_t v_isShared_3966_; uint8_t v_isSharedCheck_3970_; 
lean_dec(v_a_3912_);
lean_dec_ref(v_e_3322_);
v___x_3962_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3963_ = lean_ctor_get(v___x_3962_, 0);
v_isSharedCheck_3970_ = !lean_is_exclusive(v___x_3962_);
if (v_isSharedCheck_3970_ == 0)
{
v___x_3965_ = v___x_3962_;
v_isShared_3966_ = v_isSharedCheck_3970_;
goto v_resetjp_3964_;
}
else
{
lean_inc(v_a_3963_);
lean_dec(v___x_3962_);
v___x_3965_ = lean_box(0);
v_isShared_3966_ = v_isSharedCheck_3970_;
goto v_resetjp_3964_;
}
v_resetjp_3964_:
{
lean_object* v___x_3968_; 
if (v_isShared_3966_ == 0)
{
v___x_3968_ = v___x_3965_;
goto v_reusejp_3967_;
}
else
{
lean_object* v_reuseFailAlloc_3969_; 
v_reuseFailAlloc_3969_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3969_, 0, v_a_3963_);
v___x_3968_ = v_reuseFailAlloc_3969_;
goto v_reusejp_3967_;
}
v_reusejp_3967_:
{
return v___x_3968_;
}
}
}
}
else
{
goto v___jp_3916_;
}
}
}
}
else
{
lean_object* v_a_4018_; lean_object* v___x_4020_; uint8_t v_isShared_4021_; uint8_t v_isSharedCheck_4025_; 
lean_dec_ref(v_e_3322_);
v_a_4018_ = lean_ctor_get(v___x_3911_, 0);
v_isSharedCheck_4025_ = !lean_is_exclusive(v___x_3911_);
if (v_isSharedCheck_4025_ == 0)
{
v___x_4020_ = v___x_3911_;
v_isShared_4021_ = v_isSharedCheck_4025_;
goto v_resetjp_4019_;
}
else
{
lean_inc(v_a_4018_);
lean_dec(v___x_3911_);
v___x_4020_ = lean_box(0);
v_isShared_4021_ = v_isSharedCheck_4025_;
goto v_resetjp_4019_;
}
v_resetjp_4019_:
{
lean_object* v___x_4023_; 
if (v_isShared_4021_ == 0)
{
v___x_4023_ = v___x_4020_;
goto v_reusejp_4022_;
}
else
{
lean_object* v_reuseFailAlloc_4024_; 
v_reuseFailAlloc_4024_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4024_, 0, v_a_4018_);
v___x_4023_ = v_reuseFailAlloc_4024_;
goto v_reusejp_4022_;
}
v_reusejp_4022_:
{
return v___x_4023_;
}
}
}
}
else
{
goto v___jp_3344_;
}
}
}
}
v___jp_3328_:
{
lean_object* v_toCold_3329_; lean_object* v_cancelTk_x3f_3330_; 
v_toCold_3329_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3330_ = lean_ctor_get(v_toCold_3329_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3330_) == 1)
{
lean_object* v_val_3331_; uint8_t v___x_3332_; 
v_val_3331_ = lean_ctor_get(v_cancelTk_x3f_3330_, 0);
v___x_3332_ = l_IO_CancelToken_isSet(v_val_3331_);
if (v___x_3332_ == 0)
{
lean_object* v___x_3333_; 
v___x_3333_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3333_;
}
else
{
lean_object* v___x_3334_; lean_object* v_a_3335_; lean_object* v___x_3337_; uint8_t v_isShared_3338_; uint8_t v_isSharedCheck_3342_; 
lean_dec_ref(v_e_3322_);
v___x_3334_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3335_ = lean_ctor_get(v___x_3334_, 0);
v_isSharedCheck_3342_ = !lean_is_exclusive(v___x_3334_);
if (v_isSharedCheck_3342_ == 0)
{
v___x_3337_ = v___x_3334_;
v_isShared_3338_ = v_isSharedCheck_3342_;
goto v_resetjp_3336_;
}
else
{
lean_inc(v_a_3335_);
lean_dec(v___x_3334_);
v___x_3337_ = lean_box(0);
v_isShared_3338_ = v_isSharedCheck_3342_;
goto v_resetjp_3336_;
}
v_resetjp_3336_:
{
lean_object* v___x_3340_; 
if (v_isShared_3338_ == 0)
{
v___x_3340_ = v___x_3337_;
goto v_reusejp_3339_;
}
else
{
lean_object* v_reuseFailAlloc_3341_; 
v_reuseFailAlloc_3341_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3341_, 0, v_a_3335_);
v___x_3340_ = v_reuseFailAlloc_3341_;
goto v_reusejp_3339_;
}
v_reusejp_3339_:
{
return v___x_3340_;
}
}
}
}
else
{
lean_object* v___x_3343_; 
v___x_3343_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferForallType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3343_;
}
}
v___jp_3344_:
{
lean_object* v_toCold_3345_; lean_object* v_cancelTk_x3f_3346_; 
v_toCold_3345_ = lean_ctor_get(v_a_3325_, 0);
v_cancelTk_x3f_3346_ = lean_ctor_get(v_toCold_3345_, 10);
if (lean_obj_tag(v_cancelTk_x3f_3346_) == 1)
{
lean_object* v_val_3347_; uint8_t v___x_3348_; 
v_val_3347_ = lean_ctor_get(v_cancelTk_x3f_3346_, 0);
v___x_3348_ = l_IO_CancelToken_isSet(v_val_3347_);
if (v___x_3348_ == 0)
{
lean_object* v___x_3349_; 
v___x_3349_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3349_;
}
else
{
lean_object* v___x_3350_; lean_object* v_a_3351_; lean_object* v___x_3353_; uint8_t v_isShared_3354_; uint8_t v_isSharedCheck_3358_; 
lean_dec_ref(v_e_3322_);
v___x_3350_ = l_Lean_throwInterruptException___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__0___redArg();
v_a_3351_ = lean_ctor_get(v___x_3350_, 0);
v_isSharedCheck_3358_ = !lean_is_exclusive(v___x_3350_);
if (v_isSharedCheck_3358_ == 0)
{
v___x_3353_ = v___x_3350_;
v_isShared_3354_ = v_isSharedCheck_3358_;
goto v_resetjp_3352_;
}
else
{
lean_inc(v_a_3351_);
lean_dec(v___x_3350_);
v___x_3353_ = lean_box(0);
v_isShared_3354_ = v_isSharedCheck_3358_;
goto v_resetjp_3352_;
}
v_resetjp_3352_:
{
lean_object* v___x_3356_; 
if (v_isShared_3354_ == 0)
{
v___x_3356_ = v___x_3353_;
goto v_reusejp_3355_;
}
else
{
lean_object* v_reuseFailAlloc_3357_; 
v_reuseFailAlloc_3357_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_3357_, 0, v_a_3351_);
v___x_3356_ = v_reuseFailAlloc_3357_;
goto v_reusejp_3355_;
}
v_reusejp_3355_:
{
return v___x_3356_;
}
}
}
}
else
{
lean_object* v___x_3359_; 
v___x_3359_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferLambdaType(v_e_3322_, v_a_3323_, v_a_3324_, v_a_3325_, v_a_3326_);
return v___x_3359_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer___boxed(lean_object* v_e_4026_, lean_object* v_a_4027_, lean_object* v_a_4028_, lean_object* v_a_4029_, lean_object* v_a_4030_, lean_object* v_a_4031_){
_start:
{
lean_object* v_res_4032_; 
v_res_4032_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer(v_e_4026_, v_a_4027_, v_a_4028_, v_a_4029_, v_a_4030_);
lean_dec(v_a_4030_);
lean_dec_ref(v_a_4029_);
lean_dec(v_a_4028_);
lean_dec_ref(v_a_4027_);
return v_res_4032_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1(lean_object* v_00_u03b2_4033_, lean_object* v_x_4034_, lean_object* v_x_4035_, lean_object* v_x_4036_){
_start:
{
lean_object* v___x_4037_; 
v___x_4037_ = l_Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1___redArg(v_x_4034_, v_x_4035_, v_x_4036_);
return v___x_4037_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2(lean_object* v_00_u03b2_4038_, lean_object* v_x_4039_, lean_object* v_x_4040_){
_start:
{
lean_object* v___x_4041_; 
v___x_4041_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___redArg(v_x_4039_, v_x_4040_);
return v___x_4041_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2___boxed(lean_object* v_00_u03b2_4042_, lean_object* v_x_4043_, lean_object* v_x_4044_){
_start:
{
lean_object* v_res_4045_; 
v_res_4045_ = l_Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2(v_00_u03b2_4042_, v_x_4043_, v_x_4044_);
lean_dec_ref(v_x_4044_);
lean_dec_ref(v_x_4043_);
return v_res_4045_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3(lean_object* v_00_u03b2_4046_, lean_object* v_x_4047_, lean_object* v_x_4048_){
_start:
{
lean_object* v___x_4049_; 
v___x_4049_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___redArg(v_x_4047_, v_x_4048_);
return v___x_4049_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3___boxed(lean_object* v_00_u03b2_4050_, lean_object* v_x_4051_, lean_object* v_x_4052_){
_start:
{
lean_object* v_res_4053_; 
v_res_4053_ = l_Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3(v_00_u03b2_4050_, v_x_4051_, v_x_4052_);
lean_dec_ref(v_x_4052_);
return v_res_4053_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1(lean_object* v_00_u03b2_4054_, lean_object* v_x_4055_, size_t v_x_4056_, size_t v_x_4057_, lean_object* v_x_4058_, lean_object* v_x_4059_){
_start:
{
lean_object* v___x_4060_; 
v___x_4060_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___redArg(v_x_4055_, v_x_4056_, v_x_4057_, v_x_4058_, v_x_4059_);
return v___x_4060_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1___boxed(lean_object* v_00_u03b2_4061_, lean_object* v_x_4062_, lean_object* v_x_4063_, lean_object* v_x_4064_, lean_object* v_x_4065_, lean_object* v_x_4066_){
_start:
{
size_t v_x_5606__boxed_4067_; size_t v_x_5607__boxed_4068_; lean_object* v_res_4069_; 
v_x_5606__boxed_4067_ = lean_unbox_usize(v_x_4063_);
lean_dec(v_x_4063_);
v_x_5607__boxed_4068_ = lean_unbox_usize(v_x_4064_);
lean_dec(v_x_4064_);
v_res_4069_ = l_Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1(v_00_u03b2_4061_, v_x_4062_, v_x_5606__boxed_4067_, v_x_5607__boxed_4068_, v_x_4065_, v_x_4066_);
return v_res_4069_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3(lean_object* v_00_u03b2_4070_, lean_object* v_x_4071_, size_t v_x_4072_, lean_object* v_x_4073_){
_start:
{
lean_object* v___x_4074_; 
v___x_4074_ = l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___redArg(v_x_4071_, v_x_4072_, v_x_4073_);
return v___x_4074_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3___boxed(lean_object* v_00_u03b2_4075_, lean_object* v_x_4076_, lean_object* v_x_4077_, lean_object* v_x_4078_){
_start:
{
size_t v_x_5623__boxed_4079_; lean_object* v_res_4080_; 
v_x_5623__boxed_4079_ = lean_unbox_usize(v_x_4077_);
lean_dec(v_x_4077_);
v_res_4080_ = l_Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3(v_00_u03b2_4075_, v_x_4076_, v_x_5623__boxed_4079_, v_x_4078_);
lean_dec_ref(v_x_4078_);
lean_dec_ref(v_x_4076_);
return v_res_4080_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5(lean_object* v_00_u03b2_4081_, lean_object* v_x_4082_, size_t v_x_4083_, lean_object* v_x_4084_){
_start:
{
lean_object* v___x_4085_; 
v___x_4085_ = l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___redArg(v_x_4082_, v_x_4083_, v_x_4084_);
return v___x_4085_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5___boxed(lean_object* v_00_u03b2_4086_, lean_object* v_x_4087_, lean_object* v_x_4088_, lean_object* v_x_4089_){
_start:
{
size_t v_x_5634__boxed_4090_; lean_object* v_res_4091_; 
v_x_5634__boxed_4090_ = lean_unbox_usize(v_x_4088_);
lean_dec(v_x_4088_);
v_res_4091_ = l_Lean_PersistentHashMap_eraseAux___at___00Lean_PersistentHashMap_erase___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__3_spec__5(v_00_u03b2_4086_, v_x_4087_, v_x_5634__boxed_4090_, v_x_4089_);
lean_dec_ref(v_x_4089_);
return v_res_4091_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2(lean_object* v_00_u03b2_4092_, lean_object* v_n_4093_, lean_object* v_k_4094_, lean_object* v_v_4095_){
_start:
{
lean_object* v___x_4096_; 
v___x_4096_ = l_Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2___redArg(v_n_4093_, v_k_4094_, v_v_4095_);
return v___x_4096_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3(lean_object* v_00_u03b2_4097_, size_t v_depth_4098_, lean_object* v_keys_4099_, lean_object* v_vals_4100_, lean_object* v_heq_4101_, lean_object* v_i_4102_, lean_object* v_entries_4103_){
_start:
{
lean_object* v___x_4104_; 
v___x_4104_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___redArg(v_depth_4098_, v_keys_4099_, v_vals_4100_, v_i_4102_, v_entries_4103_);
return v___x_4104_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3___boxed(lean_object* v_00_u03b2_4105_, lean_object* v_depth_4106_, lean_object* v_keys_4107_, lean_object* v_vals_4108_, lean_object* v_heq_4109_, lean_object* v_i_4110_, lean_object* v_entries_4111_){
_start:
{
size_t v_depth_boxed_4112_; lean_object* v_res_4113_; 
v_depth_boxed_4112_ = lean_unbox_usize(v_depth_4106_);
lean_dec(v_depth_4106_);
v_res_4113_ = l___private_Lean_Data_PersistentHashMap_0__Lean_PersistentHashMap_insertAux_traverse___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__3(v_00_u03b2_4105_, v_depth_boxed_4112_, v_keys_4107_, v_vals_4108_, v_heq_4109_, v_i_4110_, v_entries_4111_);
lean_dec_ref(v_vals_4108_);
lean_dec_ref(v_keys_4107_);
return v_res_4113_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6(lean_object* v_00_u03b2_4114_, lean_object* v_keys_4115_, lean_object* v_vals_4116_, lean_object* v_heq_4117_, lean_object* v_i_4118_, lean_object* v_k_4119_){
_start:
{
lean_object* v___x_4120_; 
v___x_4120_ = l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___redArg(v_keys_4115_, v_vals_4116_, v_i_4118_, v_k_4119_);
return v___x_4120_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6___boxed(lean_object* v_00_u03b2_4121_, lean_object* v_keys_4122_, lean_object* v_vals_4123_, lean_object* v_heq_4124_, lean_object* v_i_4125_, lean_object* v_k_4126_){
_start:
{
lean_object* v_res_4127_; 
v_res_4127_ = l_Lean_PersistentHashMap_findEntryAtAux___at___00Lean_PersistentHashMap_findEntryAux___at___00Lean_PersistentHashMap_findEntry_x3f___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__2_spec__3_spec__6(v_00_u03b2_4121_, v_keys_4122_, v_vals_4123_, v_heq_4124_, v_i_4125_, v_k_4126_);
lean_dec_ref(v_k_4126_);
lean_dec_ref(v_vals_4123_);
lean_dec_ref(v_keys_4122_);
return v_res_4127_;
}
}
LEAN_EXPORT lean_object* l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5(lean_object* v_00_u03b2_4128_, lean_object* v_x_4129_, lean_object* v_x_4130_, lean_object* v_x_4131_, lean_object* v_x_4132_){
_start:
{
lean_object* v___x_4133_; 
v___x_4133_ = l_Lean_PersistentHashMap_insertAtCollisionNodeAux___at___00Lean_PersistentHashMap_insertAtCollisionNode___at___00Lean_PersistentHashMap_insertAux___at___00Lean_PersistentHashMap_insert___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer_spec__1_spec__1_spec__2_spec__5___redArg(v_x_4129_, v_x_4130_, v_x_4131_, v_x_4132_);
return v___x_4133_;
}
}
static lean_object* _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3(void){
_start:
{
lean_object* v___x_4139_; lean_object* v___x_4140_; 
v___x_4139_ = l_Lean_maxRecDepthErrorMessage;
v___x_4140_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v___x_4140_, 0, v___x_4139_);
return v___x_4140_;
}
}
static lean_object* _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4(void){
_start:
{
lean_object* v___x_4141_; lean_object* v___x_4142_; 
v___x_4141_ = lean_obj_once(&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3, &l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3_once, _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__3);
v___x_4142_ = l_Lean_MessageData_ofFormat(v___x_4141_);
return v___x_4142_;
}
}
static lean_object* _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5(void){
_start:
{
lean_object* v___x_4143_; lean_object* v___x_4144_; lean_object* v___x_4145_; 
v___x_4143_ = lean_obj_once(&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4, &l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4_once, _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__4);
v___x_4144_ = ((lean_object*)(l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__2));
v___x_4145_ = lean_alloc_ctor(8, 2, 0);
lean_ctor_set(v___x_4145_, 0, v___x_4144_);
lean_ctor_set(v___x_4145_, 1, v___x_4143_);
return v___x_4145_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg(lean_object* v_ref_4146_){
_start:
{
lean_object* v___x_4148_; lean_object* v___x_4149_; lean_object* v___x_4150_; 
v___x_4148_ = lean_obj_once(&l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5, &l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5_once, _init_l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___closed__5);
v___x_4149_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_4149_, 0, v_ref_4146_);
lean_ctor_set(v___x_4149_, 1, v___x_4148_);
v___x_4150_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_4150_, 0, v___x_4149_);
return v___x_4150_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg___boxed(lean_object* v_ref_4151_, lean_object* v___y_4152_){
_start:
{
lean_object* v_res_4153_; 
v_res_4153_ = l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg(v_ref_4151_);
return v_res_4153_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0(lean_object* v_00_u03b1_4154_, lean_object* v_ref_4155_, lean_object* v___y_4156_, lean_object* v___y_4157_, lean_object* v___y_4158_, lean_object* v___y_4159_){
_start:
{
lean_object* v___x_4161_; 
v___x_4161_ = l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg(v_ref_4155_);
return v___x_4161_;
}
}
LEAN_EXPORT lean_object* l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___boxed(lean_object* v_00_u03b1_4162_, lean_object* v_ref_4163_, lean_object* v___y_4164_, lean_object* v___y_4165_, lean_object* v___y_4166_, lean_object* v___y_4167_, lean_object* v___y_4168_){
_start:
{
lean_object* v_res_4169_; 
v_res_4169_ = l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0(v_00_u03b1_4162_, v_ref_4163_, v___y_4164_, v___y_4165_, v___y_4166_, v___y_4167_);
lean_dec(v___y_4167_);
lean_dec_ref(v___y_4166_);
lean_dec(v___y_4165_);
lean_dec_ref(v___y_4164_);
return v_res_4169_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___lam__0(lean_object* v_e_4170_, lean_object* v___y_4171_, lean_object* v___y_4172_, lean_object* v___y_4173_, lean_object* v___y_4174_){
_start:
{
lean_object* v___x_4223_; uint8_t v_beta_4224_; 
v___x_4223_ = l_Lean_Meta_Context_config(v___y_4171_);
v_beta_4224_ = lean_ctor_get_uint8(v___x_4223_, 13);
if (v_beta_4224_ == 0)
{
lean_dec_ref(v___x_4223_);
goto v___jp_4176_;
}
else
{
uint8_t v_iota_4225_; 
v_iota_4225_ = lean_ctor_get_uint8(v___x_4223_, 12);
if (v_iota_4225_ == 0)
{
lean_dec_ref(v___x_4223_);
goto v___jp_4176_;
}
else
{
uint8_t v_zeta_4226_; 
v_zeta_4226_ = lean_ctor_get_uint8(v___x_4223_, 15);
if (v_zeta_4226_ == 0)
{
lean_dec_ref(v___x_4223_);
goto v___jp_4176_;
}
else
{
uint8_t v_zetaHave_4227_; 
v_zetaHave_4227_ = lean_ctor_get_uint8(v___x_4223_, 18);
if (v_zetaHave_4227_ == 0)
{
lean_dec_ref(v___x_4223_);
goto v___jp_4176_;
}
else
{
uint8_t v_zetaDelta_4228_; 
v_zetaDelta_4228_ = lean_ctor_get_uint8(v___x_4223_, 16);
if (v_zetaDelta_4228_ == 0)
{
lean_dec_ref(v___x_4223_);
goto v___jp_4176_;
}
else
{
uint8_t v_etaStruct_4229_; uint8_t v_proj_4230_; lean_object* v___x_4231_; lean_object* v___x_4232_; lean_object* v___x_4233_; uint8_t v___x_4234_; 
v_etaStruct_4229_ = lean_ctor_get_uint8(v___x_4223_, 10);
v_proj_4230_ = lean_ctor_get_uint8(v___x_4223_, 14);
lean_dec_ref(v___x_4223_);
v___x_4231_ = lean_box(v_proj_4230_);
v___x_4232_ = lean_obj_tag_nat(v___x_4231_);
lean_dec(v___x_4231_);
v___x_4233_ = lean_unsigned_to_nat(2u);
v___x_4234_ = lean_nat_dec_eq(v___x_4232_, v___x_4233_);
if (v___x_4234_ == 0)
{
goto v___jp_4176_;
}
else
{
uint8_t v___x_4235_; uint8_t v___x_4236_; 
v___x_4235_ = 0;
v___x_4236_ = l_Lean_Meta_instBEqEtaStructMode_beq(v_etaStruct_4229_, v___x_4235_);
if (v___x_4236_ == 0)
{
goto v___jp_4176_;
}
else
{
lean_object* v___x_4237_; 
v___x_4237_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer(v_e_4170_, v___y_4171_, v___y_4172_, v___y_4173_, v___y_4174_);
lean_dec_ref(v___y_4171_);
return v___x_4237_;
}
}
}
}
}
}
}
v___jp_4176_:
{
lean_object* v___x_4177_; uint8_t v_foApprox_4178_; uint8_t v_ctxApprox_4179_; uint8_t v_quasiPatternApprox_4180_; uint8_t v_constApprox_4181_; uint8_t v_isDefEqStuckEx_4182_; uint8_t v_unificationHints_4183_; uint8_t v_proofIrrelevance_4184_; uint8_t v_assignSyntheticOpaque_4185_; uint8_t v_offsetCnstrs_4186_; uint8_t v_transparency_4187_; uint8_t v_univApprox_4188_; uint8_t v_zetaUnused_4189_; uint8_t v_canUnfoldPredicateConfig_4190_; uint8_t v_stringLitToCtor_4191_; lean_object* v___x_4193_; uint8_t v_isShared_4194_; uint8_t v_isSharedCheck_4222_; 
v___x_4177_ = l_Lean_Meta_Context_config(v___y_4171_);
v_foApprox_4178_ = lean_ctor_get_uint8(v___x_4177_, 0);
v_ctxApprox_4179_ = lean_ctor_get_uint8(v___x_4177_, 1);
v_quasiPatternApprox_4180_ = lean_ctor_get_uint8(v___x_4177_, 2);
v_constApprox_4181_ = lean_ctor_get_uint8(v___x_4177_, 3);
v_isDefEqStuckEx_4182_ = lean_ctor_get_uint8(v___x_4177_, 4);
v_unificationHints_4183_ = lean_ctor_get_uint8(v___x_4177_, 5);
v_proofIrrelevance_4184_ = lean_ctor_get_uint8(v___x_4177_, 6);
v_assignSyntheticOpaque_4185_ = lean_ctor_get_uint8(v___x_4177_, 7);
v_offsetCnstrs_4186_ = lean_ctor_get_uint8(v___x_4177_, 8);
v_transparency_4187_ = lean_ctor_get_uint8(v___x_4177_, 9);
v_univApprox_4188_ = lean_ctor_get_uint8(v___x_4177_, 11);
v_zetaUnused_4189_ = lean_ctor_get_uint8(v___x_4177_, 17);
v_canUnfoldPredicateConfig_4190_ = lean_ctor_get_uint8(v___x_4177_, 19);
v_stringLitToCtor_4191_ = lean_ctor_get_uint8(v___x_4177_, 20);
v_isSharedCheck_4222_ = !lean_is_exclusive(v___x_4177_);
if (v_isSharedCheck_4222_ == 0)
{
v___x_4193_ = v___x_4177_;
v_isShared_4194_ = v_isSharedCheck_4222_;
goto v_resetjp_4192_;
}
else
{
lean_dec(v___x_4177_);
v___x_4193_ = lean_box(0);
v_isShared_4194_ = v_isSharedCheck_4222_;
goto v_resetjp_4192_;
}
v_resetjp_4192_:
{
uint8_t v___x_4195_; uint8_t v___x_4196_; uint8_t v___x_4197_; lean_object* v___x_4199_; 
v___x_4195_ = 1;
v___x_4196_ = 0;
v___x_4197_ = 2;
if (v_isShared_4194_ == 0)
{
v___x_4199_ = v___x_4193_;
goto v_reusejp_4198_;
}
else
{
lean_object* v_reuseFailAlloc_4221_; 
v_reuseFailAlloc_4221_ = lean_alloc_ctor(0, 0, 21);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 0, v_foApprox_4178_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 1, v_ctxApprox_4179_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 2, v_quasiPatternApprox_4180_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 3, v_constApprox_4181_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 4, v_isDefEqStuckEx_4182_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 5, v_unificationHints_4183_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 6, v_proofIrrelevance_4184_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 7, v_assignSyntheticOpaque_4185_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 8, v_offsetCnstrs_4186_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 9, v_transparency_4187_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 11, v_univApprox_4188_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 17, v_zetaUnused_4189_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 19, v_canUnfoldPredicateConfig_4190_);
lean_ctor_set_uint8(v_reuseFailAlloc_4221_, 20, v_stringLitToCtor_4191_);
v___x_4199_ = v_reuseFailAlloc_4221_;
goto v_reusejp_4198_;
}
v_reusejp_4198_:
{
uint8_t v_trackZetaDelta_4200_; lean_object* v_zetaDeltaSet_4201_; lean_object* v_lctx_4202_; lean_object* v_localInstances_4203_; lean_object* v_defEqCtx_x3f_4204_; lean_object* v_synthPendingDepth_4205_; lean_object* v_customCanUnfoldPredicate_x3f_4206_; uint8_t v_univApprox_4207_; uint8_t v_inTypeClassResolution_4208_; uint8_t v_cacheInferType_4209_; lean_object* v___x_4211_; uint8_t v_isShared_4212_; uint8_t v_isSharedCheck_4219_; 
lean_ctor_set_uint8(v___x_4199_, 10, v___x_4196_);
lean_ctor_set_uint8(v___x_4199_, 12, v___x_4195_);
lean_ctor_set_uint8(v___x_4199_, 13, v___x_4195_);
lean_ctor_set_uint8(v___x_4199_, 14, v___x_4197_);
lean_ctor_set_uint8(v___x_4199_, 15, v___x_4195_);
lean_ctor_set_uint8(v___x_4199_, 16, v___x_4195_);
lean_ctor_set_uint8(v___x_4199_, 18, v___x_4195_);
v_trackZetaDelta_4200_ = lean_ctor_get_uint8(v___y_4171_, sizeof(void*)*7);
v_zetaDeltaSet_4201_ = lean_ctor_get(v___y_4171_, 1);
v_lctx_4202_ = lean_ctor_get(v___y_4171_, 2);
v_localInstances_4203_ = lean_ctor_get(v___y_4171_, 3);
v_defEqCtx_x3f_4204_ = lean_ctor_get(v___y_4171_, 4);
v_synthPendingDepth_4205_ = lean_ctor_get(v___y_4171_, 5);
v_customCanUnfoldPredicate_x3f_4206_ = lean_ctor_get(v___y_4171_, 6);
v_univApprox_4207_ = lean_ctor_get_uint8(v___y_4171_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_4208_ = lean_ctor_get_uint8(v___y_4171_, sizeof(void*)*7 + 2);
v_cacheInferType_4209_ = lean_ctor_get_uint8(v___y_4171_, sizeof(void*)*7 + 3);
v_isSharedCheck_4219_ = !lean_is_exclusive(v___y_4171_);
if (v_isSharedCheck_4219_ == 0)
{
lean_object* v_unused_4220_; 
v_unused_4220_ = lean_ctor_get(v___y_4171_, 0);
lean_dec(v_unused_4220_);
v___x_4211_ = v___y_4171_;
v_isShared_4212_ = v_isSharedCheck_4219_;
goto v_resetjp_4210_;
}
else
{
lean_inc(v_customCanUnfoldPredicate_x3f_4206_);
lean_inc(v_synthPendingDepth_4205_);
lean_inc(v_defEqCtx_x3f_4204_);
lean_inc(v_localInstances_4203_);
lean_inc(v_lctx_4202_);
lean_inc(v_zetaDeltaSet_4201_);
lean_dec(v___y_4171_);
v___x_4211_ = lean_box(0);
v_isShared_4212_ = v_isSharedCheck_4219_;
goto v_resetjp_4210_;
}
v_resetjp_4210_:
{
uint64_t v___x_4213_; lean_object* v___x_4214_; lean_object* v___x_4216_; 
v___x_4213_ = l___private_Lean_Meta_Basic_0__Lean_Meta_Config_toKey(v___x_4199_);
v___x_4214_ = lean_alloc_ctor(0, 1, 8);
lean_ctor_set(v___x_4214_, 0, v___x_4199_);
lean_ctor_set_uint64(v___x_4214_, sizeof(void*)*1, v___x_4213_);
if (v_isShared_4212_ == 0)
{
lean_ctor_set(v___x_4211_, 0, v___x_4214_);
v___x_4216_ = v___x_4211_;
goto v_reusejp_4215_;
}
else
{
lean_object* v_reuseFailAlloc_4218_; 
v_reuseFailAlloc_4218_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v_reuseFailAlloc_4218_, 0, v___x_4214_);
lean_ctor_set(v_reuseFailAlloc_4218_, 1, v_zetaDeltaSet_4201_);
lean_ctor_set(v_reuseFailAlloc_4218_, 2, v_lctx_4202_);
lean_ctor_set(v_reuseFailAlloc_4218_, 3, v_localInstances_4203_);
lean_ctor_set(v_reuseFailAlloc_4218_, 4, v_defEqCtx_x3f_4204_);
lean_ctor_set(v_reuseFailAlloc_4218_, 5, v_synthPendingDepth_4205_);
lean_ctor_set(v_reuseFailAlloc_4218_, 6, v_customCanUnfoldPredicate_x3f_4206_);
lean_ctor_set_uint8(v_reuseFailAlloc_4218_, sizeof(void*)*7, v_trackZetaDelta_4200_);
lean_ctor_set_uint8(v_reuseFailAlloc_4218_, sizeof(void*)*7 + 1, v_univApprox_4207_);
lean_ctor_set_uint8(v_reuseFailAlloc_4218_, sizeof(void*)*7 + 2, v_inTypeClassResolution_4208_);
lean_ctor_set_uint8(v_reuseFailAlloc_4218_, sizeof(void*)*7 + 3, v_cacheInferType_4209_);
v___x_4216_ = v_reuseFailAlloc_4218_;
goto v_reusejp_4215_;
}
v_reusejp_4215_:
{
lean_object* v___x_4217_; 
v___x_4217_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferTypeImp_infer(v_e_4170_, v___x_4216_, v___y_4172_, v___y_4173_, v___y_4174_);
lean_dec_ref(v___x_4216_);
return v___x_4217_;
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___lam__0___boxed(lean_object* v_e_4238_, lean_object* v___y_4239_, lean_object* v___y_4240_, lean_object* v___y_4241_, lean_object* v___y_4242_, lean_object* v___y_4243_){
_start:
{
lean_object* v_res_4244_; 
v_res_4244_ = l_Lean_Meta_inferTypeImp___lam__0(v_e_4238_, v___y_4239_, v___y_4240_, v___y_4241_, v___y_4242_);
lean_dec(v___y_4242_);
lean_dec_ref(v___y_4241_);
lean_dec(v___y_4240_);
return v_res_4244_;
}
}
LEAN_EXPORT lean_object* lean_infer_type(lean_object* v_e_4245_, lean_object* v_a_4246_, lean_object* v_a_4247_, lean_object* v_a_4248_, lean_object* v_a_4249_){
_start:
{
lean_object* v___y_4252_; lean_object* v_toCold_4269_; lean_object* v_currRecDepth_4270_; lean_object* v_ref_4271_; uint16_t v_optionFlags_4272_; uint8_t v_suppressElabErrors_4273_; uint8_t v_checkDeprecated_4274_; uint8_t v_isRecordingDeps_4275_; lean_object* v___x_4277_; uint8_t v_isShared_4278_; uint8_t v_isSharedCheck_4315_; 
v_toCold_4269_ = lean_ctor_get(v_a_4248_, 0);
v_currRecDepth_4270_ = lean_ctor_get(v_a_4248_, 1);
v_ref_4271_ = lean_ctor_get(v_a_4248_, 2);
v_optionFlags_4272_ = lean_ctor_get_uint16(v_a_4248_, sizeof(void*)*3);
v_suppressElabErrors_4273_ = lean_ctor_get_uint8(v_a_4248_, sizeof(void*)*3 + 2);
v_checkDeprecated_4274_ = lean_ctor_get_uint8(v_a_4248_, sizeof(void*)*3 + 3);
v_isRecordingDeps_4275_ = lean_ctor_get_uint8(v_a_4248_, sizeof(void*)*3 + 4);
v_isSharedCheck_4315_ = !lean_is_exclusive(v_a_4248_);
if (v_isSharedCheck_4315_ == 0)
{
v___x_4277_ = v_a_4248_;
v_isShared_4278_ = v_isSharedCheck_4315_;
goto v_resetjp_4276_;
}
else
{
lean_inc(v_ref_4271_);
lean_inc(v_currRecDepth_4270_);
lean_inc(v_toCold_4269_);
lean_dec(v_a_4248_);
v___x_4277_ = lean_box(0);
v_isShared_4278_ = v_isSharedCheck_4315_;
goto v_resetjp_4276_;
}
v___jp_4251_:
{
if (lean_obj_tag(v___y_4252_) == 0)
{
lean_object* v_a_4253_; lean_object* v___x_4255_; uint8_t v_isShared_4256_; uint8_t v_isSharedCheck_4260_; 
v_a_4253_ = lean_ctor_get(v___y_4252_, 0);
v_isSharedCheck_4260_ = !lean_is_exclusive(v___y_4252_);
if (v_isSharedCheck_4260_ == 0)
{
v___x_4255_ = v___y_4252_;
v_isShared_4256_ = v_isSharedCheck_4260_;
goto v_resetjp_4254_;
}
else
{
lean_inc(v_a_4253_);
lean_dec(v___y_4252_);
v___x_4255_ = lean_box(0);
v_isShared_4256_ = v_isSharedCheck_4260_;
goto v_resetjp_4254_;
}
v_resetjp_4254_:
{
lean_object* v___x_4258_; 
if (v_isShared_4256_ == 0)
{
v___x_4258_ = v___x_4255_;
goto v_reusejp_4257_;
}
else
{
lean_object* v_reuseFailAlloc_4259_; 
v_reuseFailAlloc_4259_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4259_, 0, v_a_4253_);
v___x_4258_ = v_reuseFailAlloc_4259_;
goto v_reusejp_4257_;
}
v_reusejp_4257_:
{
return v___x_4258_;
}
}
}
else
{
lean_object* v_a_4261_; lean_object* v___x_4263_; uint8_t v_isShared_4264_; uint8_t v_isSharedCheck_4268_; 
v_a_4261_ = lean_ctor_get(v___y_4252_, 0);
v_isSharedCheck_4268_ = !lean_is_exclusive(v___y_4252_);
if (v_isSharedCheck_4268_ == 0)
{
v___x_4263_ = v___y_4252_;
v_isShared_4264_ = v_isSharedCheck_4268_;
goto v_resetjp_4262_;
}
else
{
lean_inc(v_a_4261_);
lean_dec(v___y_4252_);
v___x_4263_ = lean_box(0);
v_isShared_4264_ = v_isSharedCheck_4268_;
goto v_resetjp_4262_;
}
v_resetjp_4262_:
{
lean_object* v___x_4266_; 
if (v_isShared_4264_ == 0)
{
v___x_4266_ = v___x_4263_;
goto v_reusejp_4265_;
}
else
{
lean_object* v_reuseFailAlloc_4267_; 
v_reuseFailAlloc_4267_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4267_, 0, v_a_4261_);
v___x_4266_ = v_reuseFailAlloc_4267_;
goto v_reusejp_4265_;
}
v_reusejp_4265_:
{
return v___x_4266_;
}
}
}
}
v_resetjp_4276_:
{
lean_object* v_maxRecDepth_4279_; lean_object* v___x_4311_; uint8_t v___x_4312_; 
v_maxRecDepth_4279_ = lean_ctor_get(v_toCold_4269_, 3);
v___x_4311_ = lean_unsigned_to_nat(0u);
v___x_4312_ = lean_nat_dec_eq(v_maxRecDepth_4279_, v___x_4311_);
if (v___x_4312_ == 0)
{
uint8_t v___x_4313_; 
v___x_4313_ = lean_nat_dec_eq(v_currRecDepth_4270_, v_maxRecDepth_4279_);
if (v___x_4313_ == 0)
{
goto v___jp_4280_;
}
else
{
lean_object* v___x_4314_; 
lean_del_object(v___x_4277_);
lean_dec(v_currRecDepth_4270_);
lean_dec_ref(v_toCold_4269_);
lean_dec(v_a_4249_);
lean_dec(v_a_4247_);
lean_dec_ref(v_a_4246_);
lean_dec_ref(v_e_4245_);
v___x_4314_ = l_Lean_throwMaxRecDepthAt___at___00Lean_Meta_inferTypeImp_spec__0___redArg(v_ref_4271_);
return v___x_4314_;
}
}
else
{
goto v___jp_4280_;
}
v___jp_4280_:
{
lean_object* v___x_4281_; uint8_t v_transparency_4282_; lean_object* v___x_4283_; lean_object* v___x_4284_; lean_object* v___x_4286_; 
v___x_4281_ = l_Lean_Meta_Context_config(v_a_4246_);
v_transparency_4282_ = lean_ctor_get_uint8(v___x_4281_, 9);
lean_dec_ref(v___x_4281_);
v___x_4283_ = lean_unsigned_to_nat(1u);
v___x_4284_ = lean_nat_add(v_currRecDepth_4270_, v___x_4283_);
lean_dec(v_currRecDepth_4270_);
if (v_isShared_4278_ == 0)
{
lean_ctor_set(v___x_4277_, 1, v___x_4284_);
v___x_4286_ = v___x_4277_;
goto v_reusejp_4285_;
}
else
{
lean_object* v_reuseFailAlloc_4310_; 
v_reuseFailAlloc_4310_ = lean_alloc_ctor(0, 3, 5);
lean_ctor_set(v_reuseFailAlloc_4310_, 0, v_toCold_4269_);
lean_ctor_set(v_reuseFailAlloc_4310_, 1, v___x_4284_);
lean_ctor_set(v_reuseFailAlloc_4310_, 2, v_ref_4271_);
lean_ctor_set_uint16(v_reuseFailAlloc_4310_, sizeof(void*)*3, v_optionFlags_4272_);
lean_ctor_set_uint8(v_reuseFailAlloc_4310_, sizeof(void*)*3 + 2, v_suppressElabErrors_4273_);
lean_ctor_set_uint8(v_reuseFailAlloc_4310_, sizeof(void*)*3 + 3, v_checkDeprecated_4274_);
lean_ctor_set_uint8(v_reuseFailAlloc_4310_, sizeof(void*)*3 + 4, v_isRecordingDeps_4275_);
v___x_4286_ = v_reuseFailAlloc_4310_;
goto v_reusejp_4285_;
}
v_reusejp_4285_:
{
uint8_t v___x_4287_; uint8_t v___x_4288_; 
v___x_4287_ = 1;
v___x_4288_ = l_Lean_Meta_TransparencyMode_lt(v_transparency_4282_, v___x_4287_);
if (v___x_4288_ == 0)
{
lean_object* v___x_4289_; 
v___x_4289_ = l_Lean_Meta_inferTypeImp___lam__0(v_e_4245_, v_a_4246_, v_a_4247_, v___x_4286_, v_a_4249_);
lean_dec(v_a_4249_);
lean_dec_ref(v___x_4286_);
lean_dec(v_a_4247_);
v___y_4252_ = v___x_4289_;
goto v___jp_4251_;
}
else
{
lean_object* v_keyedConfig_4290_; uint8_t v_trackZetaDelta_4291_; lean_object* v_zetaDeltaSet_4292_; lean_object* v_lctx_4293_; lean_object* v_localInstances_4294_; lean_object* v_defEqCtx_x3f_4295_; lean_object* v_synthPendingDepth_4296_; lean_object* v_customCanUnfoldPredicate_x3f_4297_; uint8_t v_univApprox_4298_; uint8_t v_inTypeClassResolution_4299_; uint8_t v_cacheInferType_4300_; lean_object* v___x_4302_; uint8_t v_isShared_4303_; uint8_t v_isSharedCheck_4309_; 
v_keyedConfig_4290_ = lean_ctor_get(v_a_4246_, 0);
v_trackZetaDelta_4291_ = lean_ctor_get_uint8(v_a_4246_, sizeof(void*)*7);
v_zetaDeltaSet_4292_ = lean_ctor_get(v_a_4246_, 1);
v_lctx_4293_ = lean_ctor_get(v_a_4246_, 2);
v_localInstances_4294_ = lean_ctor_get(v_a_4246_, 3);
v_defEqCtx_x3f_4295_ = lean_ctor_get(v_a_4246_, 4);
v_synthPendingDepth_4296_ = lean_ctor_get(v_a_4246_, 5);
v_customCanUnfoldPredicate_x3f_4297_ = lean_ctor_get(v_a_4246_, 6);
v_univApprox_4298_ = lean_ctor_get_uint8(v_a_4246_, sizeof(void*)*7 + 1);
v_inTypeClassResolution_4299_ = lean_ctor_get_uint8(v_a_4246_, sizeof(void*)*7 + 2);
v_cacheInferType_4300_ = lean_ctor_get_uint8(v_a_4246_, sizeof(void*)*7 + 3);
v_isSharedCheck_4309_ = !lean_is_exclusive(v_a_4246_);
if (v_isSharedCheck_4309_ == 0)
{
v___x_4302_ = v_a_4246_;
v_isShared_4303_ = v_isSharedCheck_4309_;
goto v_resetjp_4301_;
}
else
{
lean_inc(v_customCanUnfoldPredicate_x3f_4297_);
lean_inc(v_synthPendingDepth_4296_);
lean_inc(v_defEqCtx_x3f_4295_);
lean_inc(v_localInstances_4294_);
lean_inc(v_lctx_4293_);
lean_inc(v_zetaDeltaSet_4292_);
lean_inc(v_keyedConfig_4290_);
lean_dec(v_a_4246_);
v___x_4302_ = lean_box(0);
v_isShared_4303_ = v_isSharedCheck_4309_;
goto v_resetjp_4301_;
}
v_resetjp_4301_:
{
lean_object* v___x_4304_; lean_object* v___x_4306_; 
v___x_4304_ = l_Lean_Meta_ConfigWithKey_setTransparency(v___x_4287_, v_keyedConfig_4290_);
if (v_isShared_4303_ == 0)
{
lean_ctor_set(v___x_4302_, 0, v___x_4304_);
v___x_4306_ = v___x_4302_;
goto v_reusejp_4305_;
}
else
{
lean_object* v_reuseFailAlloc_4308_; 
v_reuseFailAlloc_4308_ = lean_alloc_ctor(0, 7, 4);
lean_ctor_set(v_reuseFailAlloc_4308_, 0, v___x_4304_);
lean_ctor_set(v_reuseFailAlloc_4308_, 1, v_zetaDeltaSet_4292_);
lean_ctor_set(v_reuseFailAlloc_4308_, 2, v_lctx_4293_);
lean_ctor_set(v_reuseFailAlloc_4308_, 3, v_localInstances_4294_);
lean_ctor_set(v_reuseFailAlloc_4308_, 4, v_defEqCtx_x3f_4295_);
lean_ctor_set(v_reuseFailAlloc_4308_, 5, v_synthPendingDepth_4296_);
lean_ctor_set(v_reuseFailAlloc_4308_, 6, v_customCanUnfoldPredicate_x3f_4297_);
lean_ctor_set_uint8(v_reuseFailAlloc_4308_, sizeof(void*)*7, v_trackZetaDelta_4291_);
lean_ctor_set_uint8(v_reuseFailAlloc_4308_, sizeof(void*)*7 + 1, v_univApprox_4298_);
lean_ctor_set_uint8(v_reuseFailAlloc_4308_, sizeof(void*)*7 + 2, v_inTypeClassResolution_4299_);
lean_ctor_set_uint8(v_reuseFailAlloc_4308_, sizeof(void*)*7 + 3, v_cacheInferType_4300_);
v___x_4306_ = v_reuseFailAlloc_4308_;
goto v_reusejp_4305_;
}
v_reusejp_4305_:
{
lean_object* v___x_4307_; 
v___x_4307_ = l_Lean_Meta_inferTypeImp___lam__0(v_e_4245_, v___x_4306_, v_a_4247_, v___x_4286_, v_a_4249_);
lean_dec(v_a_4249_);
lean_dec_ref(v___x_4286_);
lean_dec(v_a_4247_);
v___y_4252_ = v___x_4307_;
goto v___jp_4251_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferTypeImp___boxed(lean_object* v_e_4316_, lean_object* v_a_4317_, lean_object* v_a_4318_, lean_object* v_a_4319_, lean_object* v_a_4320_, lean_object* v_a_4321_){
_start:
{
lean_object* v_res_4322_; 
v_res_4322_ = lean_infer_type(v_e_4316_, v_a_4317_, v_a_4318_, v_a_4319_, v_a_4320_);
return v_res_4322_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(lean_object* v_x_4323_){
_start:
{
switch(lean_obj_tag(v_x_4323_))
{
case 0:
{
uint8_t v___x_4324_; 
v___x_4324_ = 1;
return v___x_4324_;
}
case 2:
{
lean_object* v_a_4325_; lean_object* v_a_4326_; uint8_t v___x_4327_; 
v_a_4325_ = lean_ctor_get(v_x_4323_, 0);
v_a_4326_ = lean_ctor_get(v_x_4323_, 1);
v___x_4327_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(v_a_4325_);
if (v___x_4327_ == 0)
{
return v___x_4327_;
}
else
{
v_x_4323_ = v_a_4326_;
goto _start;
}
}
case 3:
{
lean_object* v_a_4329_; 
v_a_4329_ = lean_ctor_get(v_x_4323_, 1);
v_x_4323_ = v_a_4329_;
goto _start;
}
default: 
{
uint8_t v___x_4331_; 
v___x_4331_ = 0;
return v___x_4331_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero___boxed(lean_object* v_x_4332_){
_start:
{
uint8_t v_res_4333_; lean_object* v_r_4334_; 
v_res_4333_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(v_x_4332_);
lean_dec(v_x_4332_);
v_r_4334_ = lean_box(v_res_4333_);
return v_r_4334_;
}
}
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(lean_object* v_l_4335_, lean_object* v___y_4336_){
_start:
{
lean_object* v___x_4338_; lean_object* v_mctx_4339_; lean_object* v___x_4340_; lean_object* v_fst_4341_; lean_object* v_snd_4342_; lean_object* v___x_4343_; lean_object* v_cache_4344_; lean_object* v_zetaDeltaFVarIds_4345_; lean_object* v_postponed_4346_; lean_object* v_diag_4347_; lean_object* v___x_4349_; uint8_t v_isShared_4350_; uint8_t v_isSharedCheck_4356_; 
v___x_4338_ = lean_st_ref_get(v___y_4336_);
v_mctx_4339_ = lean_ctor_get(v___x_4338_, 0);
lean_inc_ref(v_mctx_4339_);
lean_dec(v___x_4338_);
v___x_4340_ = lean_instantiate_level_mvars(v_mctx_4339_, v_l_4335_);
v_fst_4341_ = lean_ctor_get(v___x_4340_, 0);
lean_inc(v_fst_4341_);
v_snd_4342_ = lean_ctor_get(v___x_4340_, 1);
lean_inc(v_snd_4342_);
lean_dec_ref(v___x_4340_);
v___x_4343_ = lean_st_ref_take(v___y_4336_);
v_cache_4344_ = lean_ctor_get(v___x_4343_, 1);
v_zetaDeltaFVarIds_4345_ = lean_ctor_get(v___x_4343_, 2);
v_postponed_4346_ = lean_ctor_get(v___x_4343_, 3);
v_diag_4347_ = lean_ctor_get(v___x_4343_, 4);
v_isSharedCheck_4356_ = !lean_is_exclusive(v___x_4343_);
if (v_isSharedCheck_4356_ == 0)
{
lean_object* v_unused_4357_; 
v_unused_4357_ = lean_ctor_get(v___x_4343_, 0);
lean_dec(v_unused_4357_);
v___x_4349_ = v___x_4343_;
v_isShared_4350_ = v_isSharedCheck_4356_;
goto v_resetjp_4348_;
}
else
{
lean_inc(v_diag_4347_);
lean_inc(v_postponed_4346_);
lean_inc(v_zetaDeltaFVarIds_4345_);
lean_inc(v_cache_4344_);
lean_dec(v___x_4343_);
v___x_4349_ = lean_box(0);
v_isShared_4350_ = v_isSharedCheck_4356_;
goto v_resetjp_4348_;
}
v_resetjp_4348_:
{
lean_object* v___x_4352_; 
if (v_isShared_4350_ == 0)
{
lean_ctor_set(v___x_4349_, 0, v_fst_4341_);
v___x_4352_ = v___x_4349_;
goto v_reusejp_4351_;
}
else
{
lean_object* v_reuseFailAlloc_4355_; 
v_reuseFailAlloc_4355_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_4355_, 0, v_fst_4341_);
lean_ctor_set(v_reuseFailAlloc_4355_, 1, v_cache_4344_);
lean_ctor_set(v_reuseFailAlloc_4355_, 2, v_zetaDeltaFVarIds_4345_);
lean_ctor_set(v_reuseFailAlloc_4355_, 3, v_postponed_4346_);
lean_ctor_set(v_reuseFailAlloc_4355_, 4, v_diag_4347_);
v___x_4352_ = v_reuseFailAlloc_4355_;
goto v_reusejp_4351_;
}
v_reusejp_4351_:
{
lean_object* v___x_4353_; lean_object* v___x_4354_; 
v___x_4353_ = lean_st_ref_put(v___y_4336_, v___x_4352_);
v___x_4354_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4354_, 0, v_snd_4342_);
return v___x_4354_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg___boxed(lean_object* v_l_4358_, lean_object* v___y_4359_, lean_object* v___y_4360_){
_start:
{
lean_object* v_res_4361_; 
v_res_4361_ = l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(v_l_4358_, v___y_4359_);
lean_dec(v___y_4359_);
return v_res_4361_;
}
}
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0(lean_object* v_l_4362_, lean_object* v___y_4363_, lean_object* v___y_4364_, lean_object* v___y_4365_, lean_object* v___y_4366_){
_start:
{
lean_object* v___x_4368_; 
v___x_4368_ = l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(v_l_4362_, v___y_4364_);
return v___x_4368_;
}
}
LEAN_EXPORT lean_object* l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___boxed(lean_object* v_l_4369_, lean_object* v___y_4370_, lean_object* v___y_4371_, lean_object* v___y_4372_, lean_object* v___y_4373_, lean_object* v___y_4374_){
_start:
{
lean_object* v_res_4375_; 
v_res_4375_ = l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0(v_l_4369_, v___y_4370_, v___y_4371_, v___y_4372_, v___y_4373_);
lean_dec(v___y_4373_);
lean_dec_ref(v___y_4372_);
lean_dec(v___y_4371_);
lean_dec_ref(v___y_4370_);
return v_res_4375_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(lean_object* v_00_u03c3_4376_, lean_object* v_x_4377_, lean_object* v_x_4378_, lean_object* v_a_4379_, lean_object* v_a_4380_, lean_object* v_a_4381_, lean_object* v_a_4382_){
_start:
{
lean_object* v___y_4389_; 
switch(lean_obj_tag(v_x_4377_))
{
case 3:
{
lean_object* v_u_4410_; lean_object* v___x_4411_; uint8_t v___x_4412_; 
v_u_4410_ = lean_ctor_get(v_x_4377_, 0);
lean_inc(v_u_4410_);
lean_dec_ref_known(v_x_4377_, 1);
v___x_4411_ = lean_unsigned_to_nat(0u);
v___x_4412_ = lean_nat_dec_eq(v_x_4378_, v___x_4411_);
lean_dec(v_x_4378_);
if (v___x_4412_ == 0)
{
lean_dec(v_u_4410_);
lean_dec_ref(v_00_u03c3_4376_);
goto v___jp_4384_;
}
else
{
lean_object* v_paramNames_4413_; lean_object* v_lvls_4414_; uint8_t v___x_4415_; 
v_paramNames_4413_ = lean_ctor_get(v_00_u03c3_4376_, 0);
lean_inc(v_paramNames_4413_);
v_lvls_4414_ = lean_ctor_get(v_00_u03c3_4376_, 1);
lean_inc(v_lvls_4414_);
lean_dec_ref(v_00_u03c3_4376_);
v___x_4415_ = l_List_isEmpty___redArg(v_paramNames_4413_);
if (v___x_4415_ == 0)
{
lean_object* v___x_4416_; 
v___x_4416_ = l_Lean_Level_instantiateParams(v_u_4410_, v_paramNames_4413_, v_lvls_4414_);
v___y_4389_ = v___x_4416_;
goto v___jp_4388_;
}
else
{
lean_dec(v_lvls_4414_);
lean_dec(v_paramNames_4413_);
v___y_4389_ = v_u_4410_;
goto v___jp_4388_;
}
}
}
case 7:
{
lean_object* v_body_4417_; lean_object* v_zero_4418_; uint8_t v_isZero_4419_; 
v_body_4417_ = lean_ctor_get(v_x_4377_, 2);
lean_inc_ref(v_body_4417_);
lean_dec_ref_known(v_x_4377_, 3);
v_zero_4418_ = lean_unsigned_to_nat(0u);
v_isZero_4419_ = lean_nat_dec_eq(v_x_4378_, v_zero_4418_);
if (v_isZero_4419_ == 1)
{
uint8_t v___x_4420_; lean_object* v___x_4421_; lean_object* v___x_4422_; 
lean_dec_ref(v_body_4417_);
lean_dec(v_x_4378_);
lean_dec_ref(v_00_u03c3_4376_);
v___x_4420_ = 0;
v___x_4421_ = lean_box(v___x_4420_);
v___x_4422_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4422_, 0, v___x_4421_);
return v___x_4422_;
}
else
{
lean_object* v_one_4423_; lean_object* v_n_4424_; 
v_one_4423_ = lean_unsigned_to_nat(1u);
v_n_4424_ = lean_nat_sub(v_x_4378_, v_one_4423_);
lean_dec(v_x_4378_);
v_x_4377_ = v_body_4417_;
v_x_4378_ = v_n_4424_;
goto _start;
}
}
case 8:
{
lean_object* v_body_4426_; 
v_body_4426_ = lean_ctor_get(v_x_4377_, 3);
lean_inc_ref(v_body_4426_);
lean_dec_ref_known(v_x_4377_, 4);
v_x_4377_ = v_body_4426_;
goto _start;
}
case 10:
{
lean_object* v_expr_4428_; 
v_expr_4428_ = lean_ctor_get(v_x_4377_, 1);
lean_inc_ref(v_expr_4428_);
lean_dec_ref_known(v_x_4377_, 2);
v_x_4377_ = v_expr_4428_;
goto _start;
}
default: 
{
lean_dec(v_x_4378_);
lean_dec_ref(v_x_4377_);
lean_dec_ref(v_00_u03c3_4376_);
goto v___jp_4384_;
}
}
v___jp_4384_:
{
uint8_t v___x_4385_; lean_object* v___x_4386_; lean_object* v___x_4387_; 
v___x_4385_ = 2;
v___x_4386_ = lean_box(v___x_4385_);
v___x_4387_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4387_, 0, v___x_4386_);
return v___x_4387_;
}
v___jp_4388_:
{
lean_object* v___x_4390_; 
v___x_4390_ = l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(v___y_4389_, v_a_4380_);
if (lean_obj_tag(v___x_4390_) == 0)
{
lean_object* v_a_4391_; lean_object* v___x_4393_; uint8_t v_isShared_4394_; uint8_t v_isSharedCheck_4401_; 
v_a_4391_ = lean_ctor_get(v___x_4390_, 0);
v_isSharedCheck_4401_ = !lean_is_exclusive(v___x_4390_);
if (v_isSharedCheck_4401_ == 0)
{
v___x_4393_ = v___x_4390_;
v_isShared_4394_ = v_isSharedCheck_4401_;
goto v_resetjp_4392_;
}
else
{
lean_inc(v_a_4391_);
lean_dec(v___x_4390_);
v___x_4393_ = lean_box(0);
v_isShared_4394_ = v_isSharedCheck_4401_;
goto v_resetjp_4392_;
}
v_resetjp_4392_:
{
uint8_t v___x_4395_; uint8_t v___x_4396_; lean_object* v___x_4397_; lean_object* v___x_4399_; 
v___x_4395_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(v_a_4391_);
lean_dec(v_a_4391_);
v___x_4396_ = l_Lean_Bool_toLBool(v___x_4395_);
v___x_4397_ = lean_box(v___x_4396_);
if (v_isShared_4394_ == 0)
{
lean_ctor_set(v___x_4393_, 0, v___x_4397_);
v___x_4399_ = v___x_4393_;
goto v_reusejp_4398_;
}
else
{
lean_object* v_reuseFailAlloc_4400_; 
v_reuseFailAlloc_4400_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4400_, 0, v___x_4397_);
v___x_4399_ = v_reuseFailAlloc_4400_;
goto v_reusejp_4398_;
}
v_reusejp_4398_:
{
return v___x_4399_;
}
}
}
else
{
lean_object* v_a_4402_; lean_object* v___x_4404_; uint8_t v_isShared_4405_; uint8_t v_isSharedCheck_4409_; 
v_a_4402_ = lean_ctor_get(v___x_4390_, 0);
v_isSharedCheck_4409_ = !lean_is_exclusive(v___x_4390_);
if (v_isSharedCheck_4409_ == 0)
{
v___x_4404_ = v___x_4390_;
v_isShared_4405_ = v_isSharedCheck_4409_;
goto v_resetjp_4403_;
}
else
{
lean_inc(v_a_4402_);
lean_dec(v___x_4390_);
v___x_4404_ = lean_box(0);
v_isShared_4405_ = v_isSharedCheck_4409_;
goto v_resetjp_4403_;
}
v_resetjp_4403_:
{
lean_object* v___x_4407_; 
if (v_isShared_4405_ == 0)
{
v___x_4407_ = v___x_4404_;
goto v_reusejp_4406_;
}
else
{
lean_object* v_reuseFailAlloc_4408_; 
v_reuseFailAlloc_4408_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4408_, 0, v_a_4402_);
v___x_4407_ = v_reuseFailAlloc_4408_;
goto v_reusejp_4406_;
}
v_reusejp_4406_:
{
return v___x_4407_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp___boxed(lean_object* v_00_u03c3_4430_, lean_object* v_x_4431_, lean_object* v_x_4432_, lean_object* v_a_4433_, lean_object* v_a_4434_, lean_object* v_a_4435_, lean_object* v_a_4436_, lean_object* v_a_4437_){
_start:
{
lean_object* v_res_4438_; 
v_res_4438_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v_00_u03c3_4430_, v_x_4431_, v_x_4432_, v_a_4433_, v_a_4434_, v_a_4435_, v_a_4436_);
lean_dec(v_a_4436_);
lean_dec_ref(v_a_4435_);
lean_dec(v_a_4434_);
lean_dec_ref(v_a_4433_);
return v_res_4438_;
}
}
LEAN_EXPORT lean_object* l_List_mapTR_loop___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp_spec__0(lean_object* v_00_u03c3_4439_, lean_object* v_a_4440_, lean_object* v_a_4441_){
_start:
{
if (lean_obj_tag(v_a_4440_) == 0)
{
lean_object* v___x_4442_; 
lean_dec_ref(v_00_u03c3_4439_);
v___x_4442_ = l_List_reverse___redArg(v_a_4441_);
return v___x_4442_;
}
else
{
lean_object* v_head_4443_; lean_object* v_tail_4444_; lean_object* v___x_4446_; uint8_t v_isShared_4447_; uint8_t v_isSharedCheck_4458_; 
v_head_4443_ = lean_ctor_get(v_a_4440_, 0);
v_tail_4444_ = lean_ctor_get(v_a_4440_, 1);
v_isSharedCheck_4458_ = !lean_is_exclusive(v_a_4440_);
if (v_isSharedCheck_4458_ == 0)
{
v___x_4446_ = v_a_4440_;
v_isShared_4447_ = v_isSharedCheck_4458_;
goto v_resetjp_4445_;
}
else
{
lean_inc(v_tail_4444_);
lean_inc(v_head_4443_);
lean_dec(v_a_4440_);
v___x_4446_ = lean_box(0);
v_isShared_4447_ = v_isSharedCheck_4458_;
goto v_resetjp_4445_;
}
v_resetjp_4445_:
{
lean_object* v___y_4449_; lean_object* v_paramNames_4454_; lean_object* v_lvls_4455_; uint8_t v___x_4456_; 
v_paramNames_4454_ = lean_ctor_get(v_00_u03c3_4439_, 0);
v_lvls_4455_ = lean_ctor_get(v_00_u03c3_4439_, 1);
v___x_4456_ = l_List_isEmpty___redArg(v_paramNames_4454_);
if (v___x_4456_ == 0)
{
lean_object* v___x_4457_; 
lean_inc(v_lvls_4455_);
lean_inc(v_paramNames_4454_);
v___x_4457_ = l_Lean_Level_instantiateParams(v_head_4443_, v_paramNames_4454_, v_lvls_4455_);
v___y_4449_ = v___x_4457_;
goto v___jp_4448_;
}
else
{
v___y_4449_ = v_head_4443_;
goto v___jp_4448_;
}
v___jp_4448_:
{
lean_object* v___x_4451_; 
if (v_isShared_4447_ == 0)
{
lean_ctor_set(v___x_4446_, 1, v_a_4441_);
lean_ctor_set(v___x_4446_, 0, v___y_4449_);
v___x_4451_ = v___x_4446_;
goto v_reusejp_4450_;
}
else
{
lean_object* v_reuseFailAlloc_4453_; 
v_reuseFailAlloc_4453_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v_reuseFailAlloc_4453_, 0, v___y_4449_);
lean_ctor_set(v_reuseFailAlloc_4453_, 1, v_a_4441_);
v___x_4451_ = v_reuseFailAlloc_4453_;
goto v_reusejp_4450_;
}
v_reusejp_4450_:
{
v_a_4440_ = v_tail_4444_;
v_a_4441_ = v___x_4451_;
goto _start;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp(lean_object* v_00_u03c3_4461_, lean_object* v_x_4462_, lean_object* v_x_4463_, lean_object* v_a_4464_, lean_object* v_a_4465_, lean_object* v_a_4466_, lean_object* v_a_4467_){
_start:
{
switch(lean_obj_tag(v_x_4462_))
{
case 4:
{
lean_object* v_declName_4469_; lean_object* v_us_4470_; lean_object* v___y_4472_; lean_object* v_paramNames_4486_; uint8_t v___x_4487_; 
v_declName_4469_ = lean_ctor_get(v_x_4462_, 0);
lean_inc(v_declName_4469_);
v_us_4470_ = lean_ctor_get(v_x_4462_, 1);
lean_inc(v_us_4470_);
lean_dec_ref_known(v_x_4462_, 2);
v_paramNames_4486_ = lean_ctor_get(v_00_u03c3_4461_, 0);
v___x_4487_ = l_List_isEmpty___redArg(v_paramNames_4486_);
if (v___x_4487_ == 0)
{
lean_object* v___x_4488_; lean_object* v___x_4489_; 
v___x_4488_ = lean_box(0);
v___x_4489_ = l_List_mapTR_loop___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp_spec__0(v_00_u03c3_4461_, v_us_4470_, v___x_4488_);
v___y_4472_ = v___x_4489_;
goto v___jp_4471_;
}
else
{
lean_dec_ref(v_00_u03c3_4461_);
v___y_4472_ = v_us_4470_;
goto v___jp_4471_;
}
v___jp_4471_:
{
lean_object* v___x_4473_; 
v___x_4473_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_4469_, v___y_4472_, v_a_4464_, v_a_4465_, v_a_4466_, v_a_4467_);
if (lean_obj_tag(v___x_4473_) == 0)
{
lean_object* v_a_4474_; lean_object* v_fst_4475_; lean_object* v_snd_4476_; lean_object* v___x_4477_; 
v_a_4474_ = lean_ctor_get(v___x_4473_, 0);
lean_inc(v_a_4474_);
lean_dec_ref_known(v___x_4473_, 1);
v_fst_4475_ = lean_ctor_get(v_a_4474_, 0);
lean_inc(v_fst_4475_);
v_snd_4476_ = lean_ctor_get(v_a_4474_, 1);
lean_inc(v_snd_4476_);
lean_dec(v_a_4474_);
v___x_4477_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v_snd_4476_, v_fst_4475_, v_x_4463_, v_a_4464_, v_a_4465_, v_a_4466_, v_a_4467_);
return v___x_4477_;
}
else
{
lean_object* v_a_4478_; lean_object* v___x_4480_; uint8_t v_isShared_4481_; uint8_t v_isSharedCheck_4485_; 
lean_dec(v_x_4463_);
v_a_4478_ = lean_ctor_get(v___x_4473_, 0);
v_isSharedCheck_4485_ = !lean_is_exclusive(v___x_4473_);
if (v_isSharedCheck_4485_ == 0)
{
v___x_4480_ = v___x_4473_;
v_isShared_4481_ = v_isSharedCheck_4485_;
goto v_resetjp_4479_;
}
else
{
lean_inc(v_a_4478_);
lean_dec(v___x_4473_);
v___x_4480_ = lean_box(0);
v_isShared_4481_ = v_isSharedCheck_4485_;
goto v_resetjp_4479_;
}
v_resetjp_4479_:
{
lean_object* v___x_4483_; 
if (v_isShared_4481_ == 0)
{
v___x_4483_ = v___x_4480_;
goto v_reusejp_4482_;
}
else
{
lean_object* v_reuseFailAlloc_4484_; 
v_reuseFailAlloc_4484_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4484_, 0, v_a_4478_);
v___x_4483_ = v_reuseFailAlloc_4484_;
goto v_reusejp_4482_;
}
v_reusejp_4482_:
{
return v___x_4483_;
}
}
}
}
}
case 1:
{
lean_object* v_fvarId_4490_; lean_object* v___x_4491_; 
lean_dec_ref(v_00_u03c3_4461_);
v_fvarId_4490_ = lean_ctor_get(v_x_4462_, 0);
lean_inc(v_fvarId_4490_);
lean_dec_ref_known(v_x_4462_, 1);
v___x_4491_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_4490_, v_a_4464_, v_a_4466_, v_a_4467_);
if (lean_obj_tag(v___x_4491_) == 0)
{
lean_object* v_a_4492_; lean_object* v___x_4493_; lean_object* v___x_4494_; 
v_a_4492_ = lean_ctor_get(v___x_4491_, 0);
lean_inc(v_a_4492_);
lean_dec_ref_known(v___x_4491_, 1);
v___x_4493_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4494_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v___x_4493_, v_a_4492_, v_x_4463_, v_a_4464_, v_a_4465_, v_a_4466_, v_a_4467_);
return v___x_4494_;
}
else
{
lean_object* v_a_4495_; lean_object* v___x_4497_; uint8_t v_isShared_4498_; uint8_t v_isSharedCheck_4502_; 
lean_dec(v_x_4463_);
v_a_4495_ = lean_ctor_get(v___x_4491_, 0);
v_isSharedCheck_4502_ = !lean_is_exclusive(v___x_4491_);
if (v_isSharedCheck_4502_ == 0)
{
v___x_4497_ = v___x_4491_;
v_isShared_4498_ = v_isSharedCheck_4502_;
goto v_resetjp_4496_;
}
else
{
lean_inc(v_a_4495_);
lean_dec(v___x_4491_);
v___x_4497_ = lean_box(0);
v_isShared_4498_ = v_isSharedCheck_4502_;
goto v_resetjp_4496_;
}
v_resetjp_4496_:
{
lean_object* v___x_4500_; 
if (v_isShared_4498_ == 0)
{
v___x_4500_ = v___x_4497_;
goto v_reusejp_4499_;
}
else
{
lean_object* v_reuseFailAlloc_4501_; 
v_reuseFailAlloc_4501_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4501_, 0, v_a_4495_);
v___x_4500_ = v_reuseFailAlloc_4501_;
goto v_reusejp_4499_;
}
v_reusejp_4499_:
{
return v___x_4500_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_4503_; lean_object* v___x_4504_; 
lean_dec_ref(v_00_u03c3_4461_);
v_mvarId_4503_ = lean_ctor_get(v_x_4462_, 0);
lean_inc(v_mvarId_4503_);
lean_dec_ref_known(v_x_4462_, 1);
v___x_4504_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_4503_, v_a_4464_, v_a_4465_, v_a_4466_, v_a_4467_);
if (lean_obj_tag(v___x_4504_) == 0)
{
lean_object* v_a_4505_; lean_object* v___x_4506_; lean_object* v___x_4507_; 
v_a_4505_ = lean_ctor_get(v___x_4504_, 0);
lean_inc(v_a_4505_);
lean_dec_ref_known(v___x_4504_, 1);
v___x_4506_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4507_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v___x_4506_, v_a_4505_, v_x_4463_, v_a_4464_, v_a_4465_, v_a_4466_, v_a_4467_);
return v___x_4507_;
}
else
{
lean_object* v_a_4508_; lean_object* v___x_4510_; uint8_t v_isShared_4511_; uint8_t v_isSharedCheck_4515_; 
lean_dec(v_x_4463_);
v_a_4508_ = lean_ctor_get(v___x_4504_, 0);
v_isSharedCheck_4515_ = !lean_is_exclusive(v___x_4504_);
if (v_isSharedCheck_4515_ == 0)
{
v___x_4510_ = v___x_4504_;
v_isShared_4511_ = v_isSharedCheck_4515_;
goto v_resetjp_4509_;
}
else
{
lean_inc(v_a_4508_);
lean_dec(v___x_4504_);
v___x_4510_ = lean_box(0);
v_isShared_4511_ = v_isSharedCheck_4515_;
goto v_resetjp_4509_;
}
v_resetjp_4509_:
{
lean_object* v___x_4513_; 
if (v_isShared_4511_ == 0)
{
v___x_4513_ = v___x_4510_;
goto v_reusejp_4512_;
}
else
{
lean_object* v_reuseFailAlloc_4514_; 
v_reuseFailAlloc_4514_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4514_, 0, v_a_4508_);
v___x_4513_ = v_reuseFailAlloc_4514_;
goto v_reusejp_4512_;
}
v_reusejp_4512_:
{
return v___x_4513_;
}
}
}
}
case 5:
{
lean_object* v_fn_4516_; lean_object* v___x_4517_; lean_object* v___x_4518_; 
v_fn_4516_ = lean_ctor_get(v_x_4462_, 0);
lean_inc_ref(v_fn_4516_);
lean_dec_ref_known(v_x_4462_, 2);
v___x_4517_ = lean_unsigned_to_nat(1u);
v___x_4518_ = lean_nat_add(v_x_4463_, v___x_4517_);
lean_dec(v_x_4463_);
v_x_4462_ = v_fn_4516_;
v_x_4463_ = v___x_4518_;
goto _start;
}
case 10:
{
lean_object* v_expr_4520_; 
v_expr_4520_ = lean_ctor_get(v_x_4462_, 1);
lean_inc_ref(v_expr_4520_);
lean_dec_ref_known(v_x_4462_, 2);
v_x_4462_ = v_expr_4520_;
goto _start;
}
case 8:
{
lean_object* v_body_4522_; 
v_body_4522_ = lean_ctor_get(v_x_4462_, 3);
lean_inc_ref(v_body_4522_);
lean_dec_ref_known(v_x_4462_, 4);
v_x_4462_ = v_body_4522_;
goto _start;
}
case 6:
{
lean_object* v_body_4524_; lean_object* v_zero_4525_; uint8_t v_isZero_4526_; 
v_body_4524_ = lean_ctor_get(v_x_4462_, 2);
lean_inc_ref(v_body_4524_);
lean_dec_ref_known(v_x_4462_, 3);
v_zero_4525_ = lean_unsigned_to_nat(0u);
v_isZero_4526_ = lean_nat_dec_eq(v_x_4463_, v_zero_4525_);
if (v_isZero_4526_ == 1)
{
uint8_t v___x_4527_; lean_object* v___x_4528_; lean_object* v___x_4529_; 
lean_dec_ref(v_body_4524_);
lean_dec(v_x_4463_);
lean_dec_ref(v_00_u03c3_4461_);
v___x_4527_ = 0;
v___x_4528_ = lean_box(v___x_4527_);
v___x_4529_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4529_, 0, v___x_4528_);
return v___x_4529_;
}
else
{
lean_object* v_one_4530_; lean_object* v_n_4531_; 
v_one_4530_ = lean_unsigned_to_nat(1u);
v_n_4531_ = lean_nat_sub(v_x_4463_, v_one_4530_);
lean_dec(v_x_4463_);
v_x_4462_ = v_body_4524_;
v_x_4463_ = v_n_4531_;
goto _start;
}
}
default: 
{
uint8_t v___x_4533_; lean_object* v___x_4534_; lean_object* v___x_4535_; 
lean_dec(v_x_4463_);
lean_dec_ref(v_x_4462_);
lean_dec_ref(v_00_u03c3_4461_);
v___x_4533_ = 2;
v___x_4534_ = lean_box(v___x_4533_);
v___x_4535_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4535_, 0, v___x_4534_);
return v___x_4535_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___boxed(lean_object* v_00_u03c3_4536_, lean_object* v_x_4537_, lean_object* v_x_4538_, lean_object* v_a_4539_, lean_object* v_a_4540_, lean_object* v_a_4541_, lean_object* v_a_4542_, lean_object* v_a_4543_){
_start:
{
lean_object* v_res_4544_; 
v_res_4544_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp(v_00_u03c3_4536_, v_x_4537_, v_x_4538_, v_a_4539_, v_a_4540_, v_a_4541_, v_a_4542_);
lean_dec(v_a_4542_);
lean_dec_ref(v_a_4541_);
lean_dec(v_a_4540_);
lean_dec_ref(v_a_4539_);
return v_res_4544_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore(lean_object* v_00_u03c3_4545_, lean_object* v_x_4546_, lean_object* v_a_4547_, lean_object* v_a_4548_, lean_object* v_a_4549_, lean_object* v_a_4550_){
_start:
{
switch(lean_obj_tag(v_x_4546_))
{
case 1:
{
lean_object* v_fvarId_4552_; lean_object* v___x_4553_; 
lean_dec_ref(v_00_u03c3_4545_);
v_fvarId_4552_ = lean_ctor_get(v_x_4546_, 0);
lean_inc(v_fvarId_4552_);
lean_dec_ref_known(v_x_4546_, 1);
v___x_4553_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_4552_, v_a_4547_, v_a_4549_, v_a_4550_);
if (lean_obj_tag(v___x_4553_) == 0)
{
lean_object* v_a_4554_; lean_object* v___x_4555_; lean_object* v___x_4556_; lean_object* v___x_4557_; 
v_a_4554_ = lean_ctor_get(v___x_4553_, 0);
lean_inc(v_a_4554_);
lean_dec_ref_known(v___x_4553_, 1);
v___x_4555_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4556_ = lean_unsigned_to_nat(0u);
v___x_4557_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v___x_4555_, v_a_4554_, v___x_4556_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
return v___x_4557_;
}
else
{
lean_object* v_a_4558_; lean_object* v___x_4560_; uint8_t v_isShared_4561_; uint8_t v_isSharedCheck_4565_; 
v_a_4558_ = lean_ctor_get(v___x_4553_, 0);
v_isSharedCheck_4565_ = !lean_is_exclusive(v___x_4553_);
if (v_isSharedCheck_4565_ == 0)
{
v___x_4560_ = v___x_4553_;
v_isShared_4561_ = v_isSharedCheck_4565_;
goto v_resetjp_4559_;
}
else
{
lean_inc(v_a_4558_);
lean_dec(v___x_4553_);
v___x_4560_ = lean_box(0);
v_isShared_4561_ = v_isSharedCheck_4565_;
goto v_resetjp_4559_;
}
v_resetjp_4559_:
{
lean_object* v___x_4563_; 
if (v_isShared_4561_ == 0)
{
v___x_4563_ = v___x_4560_;
goto v_reusejp_4562_;
}
else
{
lean_object* v_reuseFailAlloc_4564_; 
v_reuseFailAlloc_4564_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4564_, 0, v_a_4558_);
v___x_4563_ = v_reuseFailAlloc_4564_;
goto v_reusejp_4562_;
}
v_reusejp_4562_:
{
return v___x_4563_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_4566_; lean_object* v___x_4567_; 
lean_dec_ref(v_00_u03c3_4545_);
v_mvarId_4566_ = lean_ctor_get(v_x_4546_, 0);
lean_inc(v_mvarId_4566_);
lean_dec_ref_known(v_x_4546_, 1);
v___x_4567_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_4566_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
if (lean_obj_tag(v___x_4567_) == 0)
{
lean_object* v_a_4568_; lean_object* v___x_4569_; lean_object* v___x_4570_; lean_object* v___x_4571_; 
v_a_4568_ = lean_ctor_get(v___x_4567_, 0);
lean_inc(v_a_4568_);
lean_dec_ref_known(v___x_4567_, 1);
v___x_4569_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4570_ = lean_unsigned_to_nat(0u);
v___x_4571_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v___x_4569_, v_a_4568_, v___x_4570_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
return v___x_4571_;
}
else
{
lean_object* v_a_4572_; lean_object* v___x_4574_; uint8_t v_isShared_4575_; uint8_t v_isSharedCheck_4579_; 
v_a_4572_ = lean_ctor_get(v___x_4567_, 0);
v_isSharedCheck_4579_ = !lean_is_exclusive(v___x_4567_);
if (v_isSharedCheck_4579_ == 0)
{
v___x_4574_ = v___x_4567_;
v_isShared_4575_ = v_isSharedCheck_4579_;
goto v_resetjp_4573_;
}
else
{
lean_inc(v_a_4572_);
lean_dec(v___x_4567_);
v___x_4574_ = lean_box(0);
v_isShared_4575_ = v_isSharedCheck_4579_;
goto v_resetjp_4573_;
}
v_resetjp_4573_:
{
lean_object* v___x_4577_; 
if (v_isShared_4575_ == 0)
{
v___x_4577_ = v___x_4574_;
goto v_reusejp_4576_;
}
else
{
lean_object* v_reuseFailAlloc_4578_; 
v_reuseFailAlloc_4578_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4578_, 0, v_a_4572_);
v___x_4577_ = v_reuseFailAlloc_4578_;
goto v_reusejp_4576_;
}
v_reusejp_4576_:
{
return v___x_4577_;
}
}
}
}
case 3:
{
uint8_t v___x_4580_; lean_object* v___x_4581_; lean_object* v___x_4582_; 
lean_dec_ref_known(v_x_4546_, 1);
lean_dec_ref(v_00_u03c3_4545_);
v___x_4580_ = 0;
v___x_4581_ = lean_box(v___x_4580_);
v___x_4582_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4582_, 0, v___x_4581_);
return v___x_4582_;
}
case 4:
{
lean_object* v_declName_4583_; lean_object* v_us_4584_; lean_object* v___y_4586_; lean_object* v_paramNames_4601_; uint8_t v___x_4602_; 
v_declName_4583_ = lean_ctor_get(v_x_4546_, 0);
lean_inc(v_declName_4583_);
v_us_4584_ = lean_ctor_get(v_x_4546_, 1);
lean_inc(v_us_4584_);
lean_dec_ref_known(v_x_4546_, 2);
v_paramNames_4601_ = lean_ctor_get(v_00_u03c3_4545_, 0);
v___x_4602_ = l_List_isEmpty___redArg(v_paramNames_4601_);
if (v___x_4602_ == 0)
{
lean_object* v___x_4603_; lean_object* v___x_4604_; 
v___x_4603_ = lean_box(0);
v___x_4604_ = l_List_mapTR_loop___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp_spec__0(v_00_u03c3_4545_, v_us_4584_, v___x_4603_);
v___y_4586_ = v___x_4604_;
goto v___jp_4585_;
}
else
{
lean_dec_ref(v_00_u03c3_4545_);
v___y_4586_ = v_us_4584_;
goto v___jp_4585_;
}
v___jp_4585_:
{
lean_object* v___x_4587_; 
v___x_4587_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_4583_, v___y_4586_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
if (lean_obj_tag(v___x_4587_) == 0)
{
lean_object* v_a_4588_; lean_object* v_fst_4589_; lean_object* v_snd_4590_; lean_object* v___x_4591_; lean_object* v___x_4592_; 
v_a_4588_ = lean_ctor_get(v___x_4587_, 0);
lean_inc(v_a_4588_);
lean_dec_ref_known(v___x_4587_, 1);
v_fst_4589_ = lean_ctor_get(v_a_4588_, 0);
lean_inc(v_fst_4589_);
v_snd_4590_ = lean_ctor_get(v_a_4588_, 1);
lean_inc(v_snd_4590_);
lean_dec(v_a_4588_);
v___x_4591_ = lean_unsigned_to_nat(0u);
v___x_4592_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp(v_snd_4590_, v_fst_4589_, v___x_4591_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
return v___x_4592_;
}
else
{
lean_object* v_a_4593_; lean_object* v___x_4595_; uint8_t v_isShared_4596_; uint8_t v_isSharedCheck_4600_; 
v_a_4593_ = lean_ctor_get(v___x_4587_, 0);
v_isSharedCheck_4600_ = !lean_is_exclusive(v___x_4587_);
if (v_isSharedCheck_4600_ == 0)
{
v___x_4595_ = v___x_4587_;
v_isShared_4596_ = v_isSharedCheck_4600_;
goto v_resetjp_4594_;
}
else
{
lean_inc(v_a_4593_);
lean_dec(v___x_4587_);
v___x_4595_ = lean_box(0);
v_isShared_4596_ = v_isSharedCheck_4600_;
goto v_resetjp_4594_;
}
v_resetjp_4594_:
{
lean_object* v___x_4598_; 
if (v_isShared_4596_ == 0)
{
v___x_4598_ = v___x_4595_;
goto v_reusejp_4597_;
}
else
{
lean_object* v_reuseFailAlloc_4599_; 
v_reuseFailAlloc_4599_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4599_, 0, v_a_4593_);
v___x_4598_ = v_reuseFailAlloc_4599_;
goto v_reusejp_4597_;
}
v_reusejp_4597_:
{
return v___x_4598_;
}
}
}
}
}
case 5:
{
lean_object* v_fn_4605_; lean_object* v___x_4606_; lean_object* v___x_4607_; 
v_fn_4605_ = lean_ctor_get(v_x_4546_, 0);
lean_inc_ref(v_fn_4605_);
lean_dec_ref_known(v_x_4546_, 2);
v___x_4606_ = lean_unsigned_to_nat(1u);
v___x_4607_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp(v_00_u03c3_4545_, v_fn_4605_, v___x_4606_, v_a_4547_, v_a_4548_, v_a_4549_, v_a_4550_);
return v___x_4607_;
}
case 6:
{
uint8_t v___x_4608_; lean_object* v___x_4609_; lean_object* v___x_4610_; 
lean_dec_ref_known(v_x_4546_, 3);
lean_dec_ref(v_00_u03c3_4545_);
v___x_4608_ = 0;
v___x_4609_ = lean_box(v___x_4608_);
v___x_4610_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4610_, 0, v___x_4609_);
return v___x_4610_;
}
case 7:
{
lean_object* v_body_4611_; 
v_body_4611_ = lean_ctor_get(v_x_4546_, 2);
lean_inc_ref(v_body_4611_);
lean_dec_ref_known(v_x_4546_, 3);
v_x_4546_ = v_body_4611_;
goto _start;
}
case 8:
{
lean_object* v_body_4613_; 
v_body_4613_ = lean_ctor_get(v_x_4546_, 3);
lean_inc_ref(v_body_4613_);
lean_dec_ref_known(v_x_4546_, 4);
v_x_4546_ = v_body_4613_;
goto _start;
}
case 9:
{
uint8_t v___x_4615_; lean_object* v___x_4616_; lean_object* v___x_4617_; 
lean_dec_ref_known(v_x_4546_, 1);
lean_dec_ref(v_00_u03c3_4545_);
v___x_4615_ = 0;
v___x_4616_ = lean_box(v___x_4615_);
v___x_4617_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4617_, 0, v___x_4616_);
return v___x_4617_;
}
case 10:
{
lean_object* v_expr_4618_; 
v_expr_4618_ = lean_ctor_get(v_x_4546_, 1);
lean_inc_ref(v_expr_4618_);
lean_dec_ref_known(v_x_4546_, 2);
v_x_4546_ = v_expr_4618_;
goto _start;
}
default: 
{
uint8_t v___x_4620_; lean_object* v___x_4621_; lean_object* v___x_4622_; 
lean_dec_ref(v_x_4546_);
lean_dec_ref(v_00_u03c3_4545_);
v___x_4620_ = 2;
v___x_4621_ = lean_box(v___x_4620_);
v___x_4622_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4622_, 0, v___x_4621_);
return v___x_4622_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore___boxed(lean_object* v_00_u03c3_4623_, lean_object* v_x_4624_, lean_object* v_a_4625_, lean_object* v_a_4626_, lean_object* v_a_4627_, lean_object* v_a_4628_, lean_object* v_a_4629_){
_start:
{
lean_object* v_res_4630_; 
v_res_4630_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore(v_00_u03c3_4623_, v_x_4624_, v_a_4625_, v_a_4626_, v_a_4627_, v_a_4628_);
lean_dec(v_a_4628_);
lean_dec_ref(v_a_4627_);
lean_dec(v_a_4626_);
lean_dec_ref(v_a_4625_);
return v_res_4630_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isPropQuick(lean_object* v_e_4631_, lean_object* v_a_4632_, lean_object* v_a_4633_, lean_object* v_a_4634_, lean_object* v_a_4635_){
_start:
{
lean_object* v___x_4637_; lean_object* v___x_4638_; 
v___x_4637_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4638_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore(v___x_4637_, v_e_4631_, v_a_4632_, v_a_4633_, v_a_4634_, v_a_4635_);
return v___x_4638_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isPropQuick___boxed(lean_object* v_e_4639_, lean_object* v_a_4640_, lean_object* v_a_4641_, lean_object* v_a_4642_, lean_object* v_a_4643_, lean_object* v_a_4644_){
_start:
{
lean_object* v_res_4645_; 
v_res_4645_ = l_Lean_Meta_isPropQuick(v_e_4639_, v_a_4640_, v_a_4641_, v_a_4642_, v_a_4643_);
lean_dec(v_a_4643_);
lean_dec_ref(v_a_4642_);
lean_dec(v_a_4641_);
lean_dec_ref(v_a_4640_);
return v_res_4645_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProp(lean_object* v_e_4646_, lean_object* v_a_4647_, lean_object* v_a_4648_, lean_object* v_a_4649_, lean_object* v_a_4650_){
_start:
{
lean_object* v___x_4652_; 
lean_inc_ref(v_e_4646_);
v___x_4652_ = l_Lean_Meta_isPropQuick(v_e_4646_, v_a_4647_, v_a_4648_, v_a_4649_, v_a_4650_);
if (lean_obj_tag(v___x_4652_) == 0)
{
lean_object* v_a_4653_; lean_object* v___x_4655_; uint8_t v_isShared_4656_; uint8_t v_isSharedCheck_4709_; 
v_a_4653_ = lean_ctor_get(v___x_4652_, 0);
v_isSharedCheck_4709_ = !lean_is_exclusive(v___x_4652_);
if (v_isSharedCheck_4709_ == 0)
{
v___x_4655_ = v___x_4652_;
v_isShared_4656_ = v_isSharedCheck_4709_;
goto v_resetjp_4654_;
}
else
{
lean_inc(v_a_4653_);
lean_dec(v___x_4652_);
v___x_4655_ = lean_box(0);
v_isShared_4656_ = v_isSharedCheck_4709_;
goto v_resetjp_4654_;
}
v_resetjp_4654_:
{
uint8_t v___x_4657_; 
v___x_4657_ = lean_unbox(v_a_4653_);
lean_dec(v_a_4653_);
switch(v___x_4657_)
{
case 0:
{
uint8_t v___x_4658_; lean_object* v___x_4659_; lean_object* v___x_4661_; 
lean_dec_ref(v_e_4646_);
v___x_4658_ = 0;
v___x_4659_ = lean_box(v___x_4658_);
if (v_isShared_4656_ == 0)
{
lean_ctor_set(v___x_4655_, 0, v___x_4659_);
v___x_4661_ = v___x_4655_;
goto v_reusejp_4660_;
}
else
{
lean_object* v_reuseFailAlloc_4662_; 
v_reuseFailAlloc_4662_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4662_, 0, v___x_4659_);
v___x_4661_ = v_reuseFailAlloc_4662_;
goto v_reusejp_4660_;
}
v_reusejp_4660_:
{
return v___x_4661_;
}
}
case 1:
{
uint8_t v___x_4663_; lean_object* v___x_4664_; lean_object* v___x_4666_; 
lean_dec_ref(v_e_4646_);
v___x_4663_ = 1;
v___x_4664_ = lean_box(v___x_4663_);
if (v_isShared_4656_ == 0)
{
lean_ctor_set(v___x_4655_, 0, v___x_4664_);
v___x_4666_ = v___x_4655_;
goto v_reusejp_4665_;
}
else
{
lean_object* v_reuseFailAlloc_4667_; 
v_reuseFailAlloc_4667_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4667_, 0, v___x_4664_);
v___x_4666_ = v_reuseFailAlloc_4667_;
goto v_reusejp_4665_;
}
v_reusejp_4665_:
{
return v___x_4666_;
}
}
default: 
{
lean_object* v___x_4668_; 
lean_del_object(v___x_4655_);
lean_inc(v_a_4650_);
lean_inc_ref(v_a_4649_);
lean_inc(v_a_4648_);
lean_inc_ref(v_a_4647_);
v___x_4668_ = lean_infer_type(v_e_4646_, v_a_4647_, v_a_4648_, v_a_4649_, v_a_4650_);
if (lean_obj_tag(v___x_4668_) == 0)
{
lean_object* v_a_4669_; lean_object* v___x_4670_; 
v_a_4669_ = lean_ctor_get(v___x_4668_, 0);
lean_inc(v_a_4669_);
lean_dec_ref_known(v___x_4668_, 1);
v___x_4670_ = l_Lean_Meta_whnfD(v_a_4669_, v_a_4647_, v_a_4648_, v_a_4649_, v_a_4650_);
if (lean_obj_tag(v___x_4670_) == 0)
{
lean_object* v_a_4671_; lean_object* v___x_4673_; uint8_t v_isShared_4674_; uint8_t v_isSharedCheck_4692_; 
v_a_4671_ = lean_ctor_get(v___x_4670_, 0);
v_isSharedCheck_4692_ = !lean_is_exclusive(v___x_4670_);
if (v_isSharedCheck_4692_ == 0)
{
v___x_4673_ = v___x_4670_;
v_isShared_4674_ = v_isSharedCheck_4692_;
goto v_resetjp_4672_;
}
else
{
lean_inc(v_a_4671_);
lean_dec(v___x_4670_);
v___x_4673_ = lean_box(0);
v_isShared_4674_ = v_isSharedCheck_4692_;
goto v_resetjp_4672_;
}
v_resetjp_4672_:
{
if (lean_obj_tag(v_a_4671_) == 3)
{
lean_object* v_u_4675_; lean_object* v___x_4676_; lean_object* v_a_4677_; lean_object* v___x_4679_; uint8_t v_isShared_4680_; uint8_t v_isSharedCheck_4686_; 
lean_del_object(v___x_4673_);
v_u_4675_ = lean_ctor_get(v_a_4671_, 0);
lean_inc(v_u_4675_);
lean_dec_ref_known(v_a_4671_, 1);
v___x_4676_ = l_Lean_instantiateLevelMVars___at___00__private_Lean_Meta_InferType_0__Lean_Meta_isArrowProp_spec__0___redArg(v_u_4675_, v_a_4648_);
v_a_4677_ = lean_ctor_get(v___x_4676_, 0);
v_isSharedCheck_4686_ = !lean_is_exclusive(v___x_4676_);
if (v_isSharedCheck_4686_ == 0)
{
v___x_4679_ = v___x_4676_;
v_isShared_4680_ = v_isSharedCheck_4686_;
goto v_resetjp_4678_;
}
else
{
lean_inc(v_a_4677_);
lean_dec(v___x_4676_);
v___x_4679_ = lean_box(0);
v_isShared_4680_ = v_isSharedCheck_4686_;
goto v_resetjp_4678_;
}
v_resetjp_4678_:
{
uint8_t v___x_4681_; lean_object* v___x_4682_; lean_object* v___x_4684_; 
v___x_4681_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isAlwaysZero(v_a_4677_);
lean_dec(v_a_4677_);
v___x_4682_ = lean_box(v___x_4681_);
if (v_isShared_4680_ == 0)
{
lean_ctor_set(v___x_4679_, 0, v___x_4682_);
v___x_4684_ = v___x_4679_;
goto v_reusejp_4683_;
}
else
{
lean_object* v_reuseFailAlloc_4685_; 
v_reuseFailAlloc_4685_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4685_, 0, v___x_4682_);
v___x_4684_ = v_reuseFailAlloc_4685_;
goto v_reusejp_4683_;
}
v_reusejp_4683_:
{
return v___x_4684_;
}
}
}
else
{
uint8_t v___x_4687_; lean_object* v___x_4688_; lean_object* v___x_4690_; 
lean_dec(v_a_4671_);
v___x_4687_ = 0;
v___x_4688_ = lean_box(v___x_4687_);
if (v_isShared_4674_ == 0)
{
lean_ctor_set(v___x_4673_, 0, v___x_4688_);
v___x_4690_ = v___x_4673_;
goto v_reusejp_4689_;
}
else
{
lean_object* v_reuseFailAlloc_4691_; 
v_reuseFailAlloc_4691_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4691_, 0, v___x_4688_);
v___x_4690_ = v_reuseFailAlloc_4691_;
goto v_reusejp_4689_;
}
v_reusejp_4689_:
{
return v___x_4690_;
}
}
}
}
else
{
lean_object* v_a_4693_; lean_object* v___x_4695_; uint8_t v_isShared_4696_; uint8_t v_isSharedCheck_4700_; 
v_a_4693_ = lean_ctor_get(v___x_4670_, 0);
v_isSharedCheck_4700_ = !lean_is_exclusive(v___x_4670_);
if (v_isSharedCheck_4700_ == 0)
{
v___x_4695_ = v___x_4670_;
v_isShared_4696_ = v_isSharedCheck_4700_;
goto v_resetjp_4694_;
}
else
{
lean_inc(v_a_4693_);
lean_dec(v___x_4670_);
v___x_4695_ = lean_box(0);
v_isShared_4696_ = v_isSharedCheck_4700_;
goto v_resetjp_4694_;
}
v_resetjp_4694_:
{
lean_object* v___x_4698_; 
if (v_isShared_4696_ == 0)
{
v___x_4698_ = v___x_4695_;
goto v_reusejp_4697_;
}
else
{
lean_object* v_reuseFailAlloc_4699_; 
v_reuseFailAlloc_4699_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4699_, 0, v_a_4693_);
v___x_4698_ = v_reuseFailAlloc_4699_;
goto v_reusejp_4697_;
}
v_reusejp_4697_:
{
return v___x_4698_;
}
}
}
}
else
{
lean_object* v_a_4701_; lean_object* v___x_4703_; uint8_t v_isShared_4704_; uint8_t v_isSharedCheck_4708_; 
v_a_4701_ = lean_ctor_get(v___x_4668_, 0);
v_isSharedCheck_4708_ = !lean_is_exclusive(v___x_4668_);
if (v_isSharedCheck_4708_ == 0)
{
v___x_4703_ = v___x_4668_;
v_isShared_4704_ = v_isSharedCheck_4708_;
goto v_resetjp_4702_;
}
else
{
lean_inc(v_a_4701_);
lean_dec(v___x_4668_);
v___x_4703_ = lean_box(0);
v_isShared_4704_ = v_isSharedCheck_4708_;
goto v_resetjp_4702_;
}
v_resetjp_4702_:
{
lean_object* v___x_4706_; 
if (v_isShared_4704_ == 0)
{
v___x_4706_ = v___x_4703_;
goto v_reusejp_4705_;
}
else
{
lean_object* v_reuseFailAlloc_4707_; 
v_reuseFailAlloc_4707_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4707_, 0, v_a_4701_);
v___x_4706_ = v_reuseFailAlloc_4707_;
goto v_reusejp_4705_;
}
v_reusejp_4705_:
{
return v___x_4706_;
}
}
}
}
}
}
}
else
{
lean_object* v_a_4710_; lean_object* v___x_4712_; uint8_t v_isShared_4713_; uint8_t v_isSharedCheck_4717_; 
lean_dec_ref(v_e_4646_);
v_a_4710_ = lean_ctor_get(v___x_4652_, 0);
v_isSharedCheck_4717_ = !lean_is_exclusive(v___x_4652_);
if (v_isSharedCheck_4717_ == 0)
{
v___x_4712_ = v___x_4652_;
v_isShared_4713_ = v_isSharedCheck_4717_;
goto v_resetjp_4711_;
}
else
{
lean_inc(v_a_4710_);
lean_dec(v___x_4652_);
v___x_4712_ = lean_box(0);
v_isShared_4713_ = v_isSharedCheck_4717_;
goto v_resetjp_4711_;
}
v_resetjp_4711_:
{
lean_object* v___x_4715_; 
if (v_isShared_4713_ == 0)
{
v___x_4715_ = v___x_4712_;
goto v_reusejp_4714_;
}
else
{
lean_object* v_reuseFailAlloc_4716_; 
v_reuseFailAlloc_4716_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4716_, 0, v_a_4710_);
v___x_4715_ = v_reuseFailAlloc_4716_;
goto v_reusejp_4714_;
}
v_reusejp_4714_:
{
return v___x_4715_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProp___boxed(lean_object* v_e_4718_, lean_object* v_a_4719_, lean_object* v_a_4720_, lean_object* v_a_4721_, lean_object* v_a_4722_, lean_object* v_a_4723_){
_start:
{
lean_object* v_res_4724_; 
v_res_4724_ = l_Lean_Meta_isProp(v_e_4718_, v_a_4719_, v_a_4720_, v_a_4721_, v_a_4722_);
lean_dec(v_a_4722_);
lean_dec_ref(v_a_4721_);
lean_dec(v_a_4720_);
lean_dec_ref(v_a_4719_);
return v_res_4724_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorIdx___impl(lean_object* v_x_4725_){
_start:
{
lean_object* v___x_4726_; 
v___x_4726_ = lean_obj_tag_nat(v_x_4725_);
return v___x_4726_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorIdx___impl___boxed(lean_object* v_x_4727_){
_start:
{
lean_object* v_res_4728_; 
v_res_4728_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorIdx___impl(v_x_4727_);
lean_dec(v_x_4727_);
return v_res_4728_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(lean_object* v_t_4729_, lean_object* v_k_4730_){
_start:
{
if (lean_obj_tag(v_t_4729_) == 3)
{
lean_object* v_idx_4731_; lean_object* v_numArgs_4732_; lean_object* v___x_4733_; 
v_idx_4731_ = lean_ctor_get(v_t_4729_, 0);
lean_inc(v_idx_4731_);
v_numArgs_4732_ = lean_ctor_get(v_t_4729_, 1);
lean_inc(v_numArgs_4732_);
lean_dec_ref_known(v_t_4729_, 2);
v___x_4733_ = lean_apply_2(v_k_4730_, v_idx_4731_, v_numArgs_4732_);
return v___x_4733_;
}
else
{
lean_dec(v_t_4729_);
return v_k_4730_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim(lean_object* v_motive_4734_, lean_object* v_ctorIdx_4735_, lean_object* v_t_4736_, lean_object* v_h_4737_, lean_object* v_k_4738_){
_start:
{
lean_object* v___x_4739_; 
v___x_4739_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4736_, v_k_4738_);
return v___x_4739_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___boxed(lean_object* v_motive_4740_, lean_object* v_ctorIdx_4741_, lean_object* v_t_4742_, lean_object* v_h_4743_, lean_object* v_k_4744_){
_start:
{
lean_object* v_res_4745_; 
v_res_4745_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim(v_motive_4740_, v_ctorIdx_4741_, v_t_4742_, v_h_4743_, v_k_4744_);
lean_dec(v_ctorIdx_4741_);
return v_res_4745_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_false_elim___redArg(lean_object* v_t_4746_, lean_object* v_false_4747_){
_start:
{
lean_object* v___x_4748_; 
v___x_4748_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4746_, v_false_4747_);
return v___x_4748_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_false_elim(lean_object* v_motive_4749_, lean_object* v_t_4750_, lean_object* v_h_4751_, lean_object* v_false_4752_){
_start:
{
lean_object* v___x_4753_; 
v___x_4753_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4750_, v_false_4752_);
return v___x_4753_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_true_elim___redArg(lean_object* v_t_4754_, lean_object* v_true_4755_){
_start:
{
lean_object* v___x_4756_; 
v___x_4756_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4754_, v_true_4755_);
return v___x_4756_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_true_elim(lean_object* v_motive_4757_, lean_object* v_t_4758_, lean_object* v_h_4759_, lean_object* v_true_4760_){
_start:
{
lean_object* v___x_4761_; 
v___x_4761_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4758_, v_true_4760_);
return v___x_4761_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_undef_elim___redArg(lean_object* v_t_4762_, lean_object* v_undef_4763_){
_start:
{
lean_object* v___x_4764_; 
v___x_4764_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4762_, v_undef_4763_);
return v___x_4764_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_undef_elim(lean_object* v_motive_4765_, lean_object* v_t_4766_, lean_object* v_h_4767_, lean_object* v_undef_4768_){
_start:
{
lean_object* v___x_4769_; 
v___x_4769_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4766_, v_undef_4768_);
return v___x_4769_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_bvar_elim___redArg(lean_object* v_t_4770_, lean_object* v_bvar_4771_){
_start:
{
lean_object* v___x_4772_; 
v___x_4772_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4770_, v_bvar_4771_);
return v___x_4772_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_bvar_elim(lean_object* v_motive_4773_, lean_object* v_t_4774_, lean_object* v_h_4775_, lean_object* v_bvar_4776_){
_start:
{
lean_object* v___x_4777_; 
v___x_4777_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_ctorElim___redArg(v_t_4774_, v_bvar_4776_);
return v___x_4777_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult(uint8_t v_x_4778_){
_start:
{
switch(v_x_4778_)
{
case 0:
{
lean_object* v___x_4779_; 
v___x_4779_ = lean_box(0);
return v___x_4779_;
}
case 1:
{
lean_object* v___x_4780_; 
v___x_4780_ = lean_box(1);
return v___x_4780_;
}
default: 
{
lean_object* v___x_4781_; 
v___x_4781_ = lean_box(2);
return v___x_4781_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult___boxed(lean_object* v_x_4782_){
_start:
{
uint8_t v_x_25__boxed_4783_; lean_object* v_res_4784_; 
v_x_25__boxed_4783_ = lean_unbox(v_x_4782_);
v_res_4784_ = l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult(v_x_25__boxed_4783_);
return v_res_4784_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool(lean_object* v_x_4785_){
_start:
{
switch(lean_obj_tag(v_x_4785_))
{
case 0:
{
uint8_t v___x_4786_; 
v___x_4786_ = 0;
return v___x_4786_;
}
case 1:
{
uint8_t v___x_4787_; 
v___x_4787_ = 1;
return v___x_4787_;
}
default: 
{
uint8_t v___x_4788_; 
v___x_4788_ = 2;
return v___x_4788_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool___boxed(lean_object* v_x_4789_){
_start:
{
uint8_t v_res_4790_; lean_object* v_r_4791_; 
v_res_4790_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool(v_x_4789_);
lean_dec(v_x_4789_);
v_r_4791_ = lean_box(v_res_4790_);
return v_r_4791_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp(lean_object* v_00_u03c3_4793_, lean_object* v_e_4794_, lean_object* v_numArgs_4795_){
_start:
{
lean_object* v___y_4797_; 
switch(lean_obj_tag(v_e_4794_))
{
case 3:
{
lean_object* v_u_4803_; lean_object* v___x_4804_; uint8_t v___x_4805_; 
v_u_4803_ = lean_ctor_get(v_e_4794_, 0);
lean_inc(v_u_4803_);
lean_dec_ref_known(v_e_4794_, 1);
v___x_4804_ = lean_unsigned_to_nat(0u);
v___x_4805_ = lean_nat_dec_eq(v_numArgs_4795_, v___x_4804_);
lean_dec(v_numArgs_4795_);
if (v___x_4805_ == 0)
{
lean_object* v___x_4806_; 
lean_dec(v_u_4803_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4806_ = lean_box(2);
return v___x_4806_;
}
else
{
lean_object* v_paramNames_4807_; lean_object* v_lvls_4808_; uint8_t v___x_4809_; 
v_paramNames_4807_ = lean_ctor_get(v_00_u03c3_4793_, 0);
lean_inc(v_paramNames_4807_);
v_lvls_4808_ = lean_ctor_get(v_00_u03c3_4793_, 1);
lean_inc(v_lvls_4808_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4809_ = l_List_isEmpty___redArg(v_paramNames_4807_);
if (v___x_4809_ == 0)
{
lean_object* v___x_4810_; 
v___x_4810_ = l_Lean_Level_instantiateParams(v_u_4803_, v_paramNames_4807_, v_lvls_4808_);
v___y_4797_ = v___x_4810_;
goto v___jp_4796_;
}
else
{
lean_dec(v_lvls_4808_);
lean_dec(v_paramNames_4807_);
v___y_4797_ = v_u_4803_;
goto v___jp_4796_;
}
}
}
case 7:
{
lean_object* v_body_4811_; lean_object* v_zero_4812_; uint8_t v_isZero_4813_; 
v_body_4811_ = lean_ctor_get(v_e_4794_, 2);
lean_inc_ref(v_body_4811_);
lean_dec_ref_known(v_e_4794_, 3);
v_zero_4812_ = lean_unsigned_to_nat(0u);
v_isZero_4813_ = lean_nat_dec_eq(v_numArgs_4795_, v_zero_4812_);
if (v_isZero_4813_ == 0)
{
lean_object* v_one_4814_; lean_object* v_n_4815_; 
v_one_4814_ = lean_unsigned_to_nat(1u);
v_n_4815_ = lean_nat_sub(v_numArgs_4795_, v_one_4814_);
lean_dec(v_numArgs_4795_);
v_e_4794_ = v_body_4811_;
v_numArgs_4795_ = v_n_4815_;
goto _start;
}
else
{
lean_object* v___x_4817_; 
lean_dec_ref(v_body_4811_);
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4817_ = lean_box(2);
return v___x_4817_;
}
}
case 10:
{
lean_object* v_expr_4818_; 
v_expr_4818_ = lean_ctor_get(v_e_4794_, 1);
lean_inc_ref(v_expr_4818_);
lean_dec_ref_known(v_e_4794_, 2);
v_e_4794_ = v_expr_4818_;
goto _start;
}
case 5:
{
lean_object* v_fn_4820_; 
v_fn_4820_ = lean_ctor_get(v_e_4794_, 0);
if (lean_obj_tag(v_fn_4820_) == 4)
{
lean_object* v_declName_4821_; 
v_declName_4821_ = lean_ctor_get(v_fn_4820_, 0);
lean_inc(v_declName_4821_);
if (lean_obj_tag(v_declName_4821_) == 1)
{
lean_object* v_pre_4822_; 
v_pre_4822_ = lean_ctor_get(v_declName_4821_, 0);
if (lean_obj_tag(v_pre_4822_) == 0)
{
lean_object* v_arg_4823_; lean_object* v_str_4824_; lean_object* v___x_4825_; uint8_t v___x_4826_; 
v_arg_4823_ = lean_ctor_get(v_e_4794_, 1);
lean_inc_ref(v_arg_4823_);
lean_dec_ref_known(v_e_4794_, 2);
v_str_4824_ = lean_ctor_get(v_declName_4821_, 1);
lean_inc_ref(v_str_4824_);
lean_dec_ref_known(v_declName_4821_, 2);
v___x_4825_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp___closed__0));
v___x_4826_ = lean_string_dec_eq(v_str_4824_, v___x_4825_);
lean_dec_ref(v_str_4824_);
if (v___x_4826_ == 0)
{
lean_object* v___x_4827_; 
lean_dec_ref(v_arg_4823_);
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4827_ = lean_box(2);
return v___x_4827_;
}
else
{
v_e_4794_ = v_arg_4823_;
goto _start;
}
}
else
{
lean_object* v___x_4829_; 
lean_dec_ref_known(v_declName_4821_, 2);
lean_dec_ref_known(v_e_4794_, 2);
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4829_ = lean_box(2);
return v___x_4829_;
}
}
else
{
lean_object* v___x_4830_; 
lean_dec(v_declName_4821_);
lean_dec_ref_known(v_e_4794_, 2);
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4830_ = lean_box(2);
return v___x_4830_;
}
}
else
{
lean_object* v___x_4831_; 
lean_dec_ref_known(v_e_4794_, 2);
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4831_ = lean_box(2);
return v___x_4831_;
}
}
default: 
{
lean_object* v___x_4832_; 
lean_dec(v_numArgs_4795_);
lean_dec_ref(v_e_4794_);
lean_dec_ref(v_00_u03c3_4793_);
v___x_4832_ = lean_box(2);
return v___x_4832_;
}
}
v___jp_4796_:
{
uint8_t v___x_4798_; 
v___x_4798_ = l_Lean_Level_isNeverZero(v___y_4797_);
if (v___x_4798_ == 0)
{
uint8_t v___x_4799_; 
v___x_4799_ = l_Lean_Level_isZero(v___y_4797_);
lean_dec(v___y_4797_);
if (v___x_4799_ == 0)
{
lean_object* v___x_4800_; 
v___x_4800_ = lean_box(2);
return v___x_4800_;
}
else
{
lean_object* v___x_4801_; 
v___x_4801_ = lean_box(1);
return v___x_4801_;
}
}
else
{
lean_object* v___x_4802_; 
lean_dec(v___y_4797_);
v___x_4802_ = lean_box(0);
return v___x_4802_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_processResult(lean_object* v_00_u03c3_4833_, lean_object* v_r_4834_, lean_object* v_binderType_4835_){
_start:
{
if (lean_obj_tag(v_r_4834_) == 3)
{
lean_object* v_idx_4836_; lean_object* v_numArgs_4837_; lean_object* v___x_4839_; uint8_t v_isShared_4840_; uint8_t v_isSharedCheck_4849_; 
v_idx_4836_ = lean_ctor_get(v_r_4834_, 0);
v_numArgs_4837_ = lean_ctor_get(v_r_4834_, 1);
v_isSharedCheck_4849_ = !lean_is_exclusive(v_r_4834_);
if (v_isSharedCheck_4849_ == 0)
{
v___x_4839_ = v_r_4834_;
v_isShared_4840_ = v_isSharedCheck_4849_;
goto v_resetjp_4838_;
}
else
{
lean_inc(v_numArgs_4837_);
lean_inc(v_idx_4836_);
lean_dec(v_r_4834_);
v___x_4839_ = lean_box(0);
v_isShared_4840_ = v_isSharedCheck_4849_;
goto v_resetjp_4838_;
}
v_resetjp_4838_:
{
lean_object* v_zero_4841_; uint8_t v_isZero_4842_; 
v_zero_4841_ = lean_unsigned_to_nat(0u);
v_isZero_4842_ = lean_nat_dec_eq(v_idx_4836_, v_zero_4841_);
if (v_isZero_4842_ == 1)
{
lean_object* v___x_4843_; 
lean_del_object(v___x_4839_);
lean_dec(v_idx_4836_);
v___x_4843_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_checkProp(v_00_u03c3_4833_, v_binderType_4835_, v_numArgs_4837_);
return v___x_4843_;
}
else
{
lean_object* v_one_4844_; lean_object* v_n_4845_; lean_object* v___x_4847_; 
lean_dec_ref(v_binderType_4835_);
lean_dec_ref(v_00_u03c3_4833_);
v_one_4844_ = lean_unsigned_to_nat(1u);
v_n_4845_ = lean_nat_sub(v_idx_4836_, v_one_4844_);
lean_dec(v_idx_4836_);
if (v_isShared_4840_ == 0)
{
lean_ctor_set(v___x_4839_, 0, v_n_4845_);
v___x_4847_ = v___x_4839_;
goto v_reusejp_4846_;
}
else
{
lean_object* v_reuseFailAlloc_4848_; 
v_reuseFailAlloc_4848_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v_reuseFailAlloc_4848_, 0, v_n_4845_);
lean_ctor_set(v_reuseFailAlloc_4848_, 1, v_numArgs_4837_);
v___x_4847_ = v_reuseFailAlloc_4848_;
goto v_reusejp_4846_;
}
v_reusejp_4846_:
{
return v___x_4847_;
}
}
}
}
else
{
lean_dec_ref(v_binderType_4835_);
lean_dec_ref(v_00_u03c3_4833_);
return v_r_4834_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(lean_object* v_00_u03c3_4850_, lean_object* v_x_4851_, lean_object* v_x_4852_, lean_object* v_a_4853_, lean_object* v_a_4854_, lean_object* v_a_4855_, lean_object* v_a_4856_){
_start:
{
lean_object* v_type_4859_; lean_object* v___y_4860_; lean_object* v___y_4861_; lean_object* v___y_4862_; lean_object* v___y_4863_; 
switch(lean_obj_tag(v_x_4851_))
{
case 7:
{
lean_object* v_binderType_4891_; lean_object* v_body_4892_; lean_object* v_zero_4893_; uint8_t v_isZero_4894_; 
v_binderType_4891_ = lean_ctor_get(v_x_4851_, 1);
v_body_4892_ = lean_ctor_get(v_x_4851_, 2);
v_zero_4893_ = lean_unsigned_to_nat(0u);
v_isZero_4894_ = lean_nat_dec_eq(v_x_4852_, v_zero_4893_);
if (v_isZero_4894_ == 1)
{
v_type_4859_ = v_x_4851_;
v___y_4860_ = v_a_4853_;
v___y_4861_ = v_a_4854_;
v___y_4862_ = v_a_4855_;
v___y_4863_ = v_a_4856_;
goto v___jp_4858_;
}
else
{
lean_object* v_one_4895_; lean_object* v_n_4896_; lean_object* v___x_4897_; 
lean_inc_ref(v_body_4892_);
lean_inc_ref(v_binderType_4891_);
lean_dec_ref_known(v_x_4851_, 3);
v_one_4895_ = lean_unsigned_to_nat(1u);
v_n_4896_ = lean_nat_sub(v_x_4852_, v_one_4895_);
lean_inc_ref(v_00_u03c3_4850_);
v___x_4897_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(v_00_u03c3_4850_, v_body_4892_, v_n_4896_, v_a_4853_, v_a_4854_, v_a_4855_, v_a_4856_);
lean_dec(v_n_4896_);
if (lean_obj_tag(v___x_4897_) == 0)
{
lean_object* v_a_4898_; lean_object* v___x_4900_; uint8_t v_isShared_4901_; uint8_t v_isSharedCheck_4906_; 
v_a_4898_ = lean_ctor_get(v___x_4897_, 0);
v_isSharedCheck_4906_ = !lean_is_exclusive(v___x_4897_);
if (v_isSharedCheck_4906_ == 0)
{
v___x_4900_ = v___x_4897_;
v_isShared_4901_ = v_isSharedCheck_4906_;
goto v_resetjp_4899_;
}
else
{
lean_inc(v_a_4898_);
lean_dec(v___x_4897_);
v___x_4900_ = lean_box(0);
v_isShared_4901_ = v_isSharedCheck_4906_;
goto v_resetjp_4899_;
}
v_resetjp_4899_:
{
lean_object* v___x_4902_; lean_object* v___x_4904_; 
v___x_4902_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_processResult(v_00_u03c3_4850_, v_a_4898_, v_binderType_4891_);
if (v_isShared_4901_ == 0)
{
lean_ctor_set(v___x_4900_, 0, v___x_4902_);
v___x_4904_ = v___x_4900_;
goto v_reusejp_4903_;
}
else
{
lean_object* v_reuseFailAlloc_4905_; 
v_reuseFailAlloc_4905_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4905_, 0, v___x_4902_);
v___x_4904_ = v_reuseFailAlloc_4905_;
goto v_reusejp_4903_;
}
v_reusejp_4903_:
{
return v___x_4904_;
}
}
}
else
{
lean_dec_ref(v_binderType_4891_);
lean_dec_ref(v_00_u03c3_4850_);
return v___x_4897_;
}
}
}
case 8:
{
lean_object* v_type_4907_; lean_object* v_body_4908_; lean_object* v___x_4909_; 
v_type_4907_ = lean_ctor_get(v_x_4851_, 1);
lean_inc_ref(v_type_4907_);
v_body_4908_ = lean_ctor_get(v_x_4851_, 3);
lean_inc_ref(v_body_4908_);
lean_dec_ref_known(v_x_4851_, 4);
lean_inc_ref(v_00_u03c3_4850_);
v___x_4909_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(v_00_u03c3_4850_, v_body_4908_, v_x_4852_, v_a_4853_, v_a_4854_, v_a_4855_, v_a_4856_);
if (lean_obj_tag(v___x_4909_) == 0)
{
lean_object* v_a_4910_; lean_object* v___x_4912_; uint8_t v_isShared_4913_; uint8_t v_isSharedCheck_4918_; 
v_a_4910_ = lean_ctor_get(v___x_4909_, 0);
v_isSharedCheck_4918_ = !lean_is_exclusive(v___x_4909_);
if (v_isSharedCheck_4918_ == 0)
{
v___x_4912_ = v___x_4909_;
v_isShared_4913_ = v_isSharedCheck_4918_;
goto v_resetjp_4911_;
}
else
{
lean_inc(v_a_4910_);
lean_dec(v___x_4909_);
v___x_4912_ = lean_box(0);
v_isShared_4913_ = v_isSharedCheck_4918_;
goto v_resetjp_4911_;
}
v_resetjp_4911_:
{
lean_object* v___x_4914_; lean_object* v___x_4916_; 
v___x_4914_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27_processResult(v_00_u03c3_4850_, v_a_4910_, v_type_4907_);
if (v_isShared_4913_ == 0)
{
lean_ctor_set(v___x_4912_, 0, v___x_4914_);
v___x_4916_ = v___x_4912_;
goto v_reusejp_4915_;
}
else
{
lean_object* v_reuseFailAlloc_4917_; 
v_reuseFailAlloc_4917_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4917_, 0, v___x_4914_);
v___x_4916_ = v_reuseFailAlloc_4917_;
goto v_reusejp_4915_;
}
v_reusejp_4915_:
{
return v___x_4916_;
}
}
}
else
{
lean_dec_ref(v_type_4907_);
lean_dec_ref(v_00_u03c3_4850_);
return v___x_4909_;
}
}
case 10:
{
lean_object* v_expr_4919_; 
v_expr_4919_ = lean_ctor_get(v_x_4851_, 1);
lean_inc_ref(v_expr_4919_);
lean_dec_ref_known(v_x_4851_, 2);
v_x_4851_ = v_expr_4919_;
goto _start;
}
case 0:
{
lean_object* v_deBruijnIndex_4921_; lean_object* v___x_4922_; uint8_t v___x_4923_; 
lean_dec_ref(v_00_u03c3_4850_);
v_deBruijnIndex_4921_ = lean_ctor_get(v_x_4851_, 0);
lean_inc(v_deBruijnIndex_4921_);
lean_dec_ref_known(v_x_4851_, 1);
v___x_4922_ = lean_unsigned_to_nat(0u);
v___x_4923_ = lean_nat_dec_eq(v_x_4852_, v___x_4922_);
if (v___x_4923_ == 0)
{
lean_dec(v_deBruijnIndex_4921_);
goto v___jp_4888_;
}
else
{
lean_object* v___x_4924_; lean_object* v___x_4925_; 
v___x_4924_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v___x_4924_, 0, v_deBruijnIndex_4921_);
lean_ctor_set(v___x_4924_, 1, v___x_4922_);
v___x_4925_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4925_, 0, v___x_4924_);
return v___x_4925_;
}
}
default: 
{
lean_object* v___x_4926_; uint8_t v___x_4927_; 
v___x_4926_ = lean_unsigned_to_nat(0u);
v___x_4927_ = lean_nat_dec_eq(v_x_4852_, v___x_4926_);
if (v___x_4927_ == 0)
{
lean_dec_ref(v_x_4851_);
lean_dec_ref(v_00_u03c3_4850_);
goto v___jp_4888_;
}
else
{
v_type_4859_ = v_x_4851_;
v___y_4860_ = v_a_4853_;
v___y_4861_ = v_a_4854_;
v___y_4862_ = v_a_4855_;
v___y_4863_ = v_a_4856_;
goto v___jp_4858_;
}
}
}
v___jp_4858_:
{
lean_object* v___x_4864_; 
v___x_4864_ = l_Lean_Expr_getAppFn(v_type_4859_);
if (lean_obj_tag(v___x_4864_) == 0)
{
lean_object* v_deBruijnIndex_4865_; lean_object* v___x_4866_; lean_object* v___x_4867_; lean_object* v___x_4868_; 
lean_dec_ref(v_00_u03c3_4850_);
v_deBruijnIndex_4865_ = lean_ctor_get(v___x_4864_, 0);
lean_inc(v_deBruijnIndex_4865_);
lean_dec_ref_known(v___x_4864_, 1);
v___x_4866_ = l_Lean_Expr_getAppNumArgs(v_type_4859_);
lean_dec_ref(v_type_4859_);
v___x_4867_ = lean_alloc_ctor(3, 2, 0);
lean_ctor_set(v___x_4867_, 0, v_deBruijnIndex_4865_);
lean_ctor_set(v___x_4867_, 1, v___x_4866_);
v___x_4868_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4868_, 0, v___x_4867_);
return v___x_4868_;
}
else
{
lean_object* v___x_4869_; 
lean_dec_ref(v___x_4864_);
v___x_4869_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickCore(v_00_u03c3_4850_, v_type_4859_, v___y_4860_, v___y_4861_, v___y_4862_, v___y_4863_);
if (lean_obj_tag(v___x_4869_) == 0)
{
lean_object* v_a_4870_; lean_object* v___x_4872_; uint8_t v_isShared_4873_; uint8_t v_isSharedCheck_4879_; 
v_a_4870_ = lean_ctor_get(v___x_4869_, 0);
v_isSharedCheck_4879_ = !lean_is_exclusive(v___x_4869_);
if (v_isSharedCheck_4879_ == 0)
{
v___x_4872_ = v___x_4869_;
v_isShared_4873_ = v_isSharedCheck_4879_;
goto v_resetjp_4871_;
}
else
{
lean_inc(v_a_4870_);
lean_dec(v___x_4869_);
v___x_4872_ = lean_box(0);
v_isShared_4873_ = v_isSharedCheck_4879_;
goto v_resetjp_4871_;
}
v_resetjp_4871_:
{
uint8_t v___x_4874_; lean_object* v___x_4875_; lean_object* v___x_4877_; 
v___x_4874_ = lean_unbox(v_a_4870_);
lean_dec(v_a_4870_);
v___x_4875_ = l___private_Lean_Meta_InferType_0__Lean_Meta_toArrowPropResult(v___x_4874_);
if (v_isShared_4873_ == 0)
{
lean_ctor_set(v___x_4872_, 0, v___x_4875_);
v___x_4877_ = v___x_4872_;
goto v_reusejp_4876_;
}
else
{
lean_object* v_reuseFailAlloc_4878_; 
v_reuseFailAlloc_4878_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4878_, 0, v___x_4875_);
v___x_4877_ = v_reuseFailAlloc_4878_;
goto v_reusejp_4876_;
}
v_reusejp_4876_:
{
return v___x_4877_;
}
}
}
else
{
lean_object* v_a_4880_; lean_object* v___x_4882_; uint8_t v_isShared_4883_; uint8_t v_isSharedCheck_4887_; 
v_a_4880_ = lean_ctor_get(v___x_4869_, 0);
v_isSharedCheck_4887_ = !lean_is_exclusive(v___x_4869_);
if (v_isSharedCheck_4887_ == 0)
{
v___x_4882_ = v___x_4869_;
v_isShared_4883_ = v_isSharedCheck_4887_;
goto v_resetjp_4881_;
}
else
{
lean_inc(v_a_4880_);
lean_dec(v___x_4869_);
v___x_4882_ = lean_box(0);
v_isShared_4883_ = v_isSharedCheck_4887_;
goto v_resetjp_4881_;
}
v_resetjp_4881_:
{
lean_object* v___x_4885_; 
if (v_isShared_4883_ == 0)
{
v___x_4885_ = v___x_4882_;
goto v_reusejp_4884_;
}
else
{
lean_object* v_reuseFailAlloc_4886_; 
v_reuseFailAlloc_4886_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4886_, 0, v_a_4880_);
v___x_4885_ = v_reuseFailAlloc_4886_;
goto v_reusejp_4884_;
}
v_reusejp_4884_:
{
return v___x_4885_;
}
}
}
}
}
v___jp_4888_:
{
lean_object* v___x_4889_; lean_object* v___x_4890_; 
v___x_4889_ = lean_box(2);
v___x_4890_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_4890_, 0, v___x_4889_);
return v___x_4890_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27___boxed(lean_object* v_00_u03c3_4928_, lean_object* v_x_4929_, lean_object* v_x_4930_, lean_object* v_a_4931_, lean_object* v_a_4932_, lean_object* v_a_4933_, lean_object* v_a_4934_, lean_object* v_a_4935_){
_start:
{
lean_object* v_res_4936_; 
v_res_4936_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(v_00_u03c3_4928_, v_x_4929_, v_x_4930_, v_a_4931_, v_a_4932_, v_a_4933_, v_a_4934_);
lean_dec(v_a_4934_);
lean_dec_ref(v_a_4933_);
lean_dec(v_a_4932_);
lean_dec_ref(v_a_4931_);
lean_dec(v_x_4930_);
return v_res_4936_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(lean_object* v_00_u03c3_4937_, lean_object* v_e_4938_, lean_object* v_n_4939_, lean_object* v_a_4940_, lean_object* v_a_4941_, lean_object* v_a_4942_, lean_object* v_a_4943_){
_start:
{
lean_object* v___x_4945_; 
v___x_4945_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition_x27(v_00_u03c3_4937_, v_e_4938_, v_n_4939_, v_a_4940_, v_a_4941_, v_a_4942_, v_a_4943_);
if (lean_obj_tag(v___x_4945_) == 0)
{
lean_object* v_a_4946_; lean_object* v___x_4948_; uint8_t v_isShared_4949_; uint8_t v_isSharedCheck_4955_; 
v_a_4946_ = lean_ctor_get(v___x_4945_, 0);
v_isSharedCheck_4955_ = !lean_is_exclusive(v___x_4945_);
if (v_isSharedCheck_4955_ == 0)
{
v___x_4948_ = v___x_4945_;
v_isShared_4949_ = v_isSharedCheck_4955_;
goto v_resetjp_4947_;
}
else
{
lean_inc(v_a_4946_);
lean_dec(v___x_4945_);
v___x_4948_ = lean_box(0);
v_isShared_4949_ = v_isSharedCheck_4955_;
goto v_resetjp_4947_;
}
v_resetjp_4947_:
{
uint8_t v___x_4950_; lean_object* v___x_4951_; lean_object* v___x_4953_; 
v___x_4950_ = l___private_Lean_Meta_InferType_0__Lean_Meta_ArrowPropResult_toLBool(v_a_4946_);
lean_dec(v_a_4946_);
v___x_4951_ = lean_box(v___x_4950_);
if (v_isShared_4949_ == 0)
{
lean_ctor_set(v___x_4948_, 0, v___x_4951_);
v___x_4953_ = v___x_4948_;
goto v_reusejp_4952_;
}
else
{
lean_object* v_reuseFailAlloc_4954_; 
v_reuseFailAlloc_4954_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4954_, 0, v___x_4951_);
v___x_4953_ = v_reuseFailAlloc_4954_;
goto v_reusejp_4952_;
}
v_reusejp_4952_:
{
return v___x_4953_;
}
}
}
else
{
lean_object* v_a_4956_; lean_object* v___x_4958_; uint8_t v_isShared_4959_; uint8_t v_isSharedCheck_4963_; 
v_a_4956_ = lean_ctor_get(v___x_4945_, 0);
v_isSharedCheck_4963_ = !lean_is_exclusive(v___x_4945_);
if (v_isSharedCheck_4963_ == 0)
{
v___x_4958_ = v___x_4945_;
v_isShared_4959_ = v_isSharedCheck_4963_;
goto v_resetjp_4957_;
}
else
{
lean_inc(v_a_4956_);
lean_dec(v___x_4945_);
v___x_4958_ = lean_box(0);
v_isShared_4959_ = v_isSharedCheck_4963_;
goto v_resetjp_4957_;
}
v_resetjp_4957_:
{
lean_object* v___x_4961_; 
if (v_isShared_4959_ == 0)
{
v___x_4961_ = v___x_4958_;
goto v_reusejp_4960_;
}
else
{
lean_object* v_reuseFailAlloc_4962_; 
v_reuseFailAlloc_4962_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4962_, 0, v_a_4956_);
v___x_4961_ = v_reuseFailAlloc_4962_;
goto v_reusejp_4960_;
}
v_reusejp_4960_:
{
return v___x_4961_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition___boxed(lean_object* v_00_u03c3_4964_, lean_object* v_e_4965_, lean_object* v_n_4966_, lean_object* v_a_4967_, lean_object* v_a_4968_, lean_object* v_a_4969_, lean_object* v_a_4970_, lean_object* v_a_4971_){
_start:
{
lean_object* v_res_4972_; 
v_res_4972_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v_00_u03c3_4964_, v_e_4965_, v_n_4966_, v_a_4967_, v_a_4968_, v_a_4969_, v_a_4970_);
lean_dec(v_a_4970_);
lean_dec_ref(v_a_4969_);
lean_dec(v_a_4968_);
lean_dec_ref(v_a_4967_);
lean_dec(v_n_4966_);
return v_res_4972_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProofQuick(lean_object* v_x_4973_, lean_object* v_a_4974_, lean_object* v_a_4975_, lean_object* v_a_4976_, lean_object* v_a_4977_){
_start:
{
switch(lean_obj_tag(v_x_4973_))
{
case 1:
{
lean_object* v_fvarId_4979_; lean_object* v___x_4980_; 
v_fvarId_4979_ = lean_ctor_get(v_x_4973_, 0);
lean_inc(v_fvarId_4979_);
lean_dec_ref_known(v_x_4973_, 1);
v___x_4980_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_4979_, v_a_4974_, v_a_4976_, v_a_4977_);
if (lean_obj_tag(v___x_4980_) == 0)
{
lean_object* v_a_4981_; lean_object* v___x_4982_; lean_object* v___x_4983_; lean_object* v___x_4984_; 
v_a_4981_ = lean_ctor_get(v___x_4980_, 0);
lean_inc(v_a_4981_);
lean_dec_ref_known(v___x_4980_, 1);
v___x_4982_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4983_ = lean_unsigned_to_nat(0u);
v___x_4984_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v___x_4982_, v_a_4981_, v___x_4983_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
return v___x_4984_;
}
else
{
lean_object* v_a_4985_; lean_object* v___x_4987_; uint8_t v_isShared_4988_; uint8_t v_isSharedCheck_4992_; 
v_a_4985_ = lean_ctor_get(v___x_4980_, 0);
v_isSharedCheck_4992_ = !lean_is_exclusive(v___x_4980_);
if (v_isSharedCheck_4992_ == 0)
{
v___x_4987_ = v___x_4980_;
v_isShared_4988_ = v_isSharedCheck_4992_;
goto v_resetjp_4986_;
}
else
{
lean_inc(v_a_4985_);
lean_dec(v___x_4980_);
v___x_4987_ = lean_box(0);
v_isShared_4988_ = v_isSharedCheck_4992_;
goto v_resetjp_4986_;
}
v_resetjp_4986_:
{
lean_object* v___x_4990_; 
if (v_isShared_4988_ == 0)
{
v___x_4990_ = v___x_4987_;
goto v_reusejp_4989_;
}
else
{
lean_object* v_reuseFailAlloc_4991_; 
v_reuseFailAlloc_4991_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_4991_, 0, v_a_4985_);
v___x_4990_ = v_reuseFailAlloc_4991_;
goto v_reusejp_4989_;
}
v_reusejp_4989_:
{
return v___x_4990_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_4993_; lean_object* v___x_4994_; 
v_mvarId_4993_ = lean_ctor_get(v_x_4973_, 0);
lean_inc(v_mvarId_4993_);
lean_dec_ref_known(v_x_4973_, 1);
v___x_4994_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_4993_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
if (lean_obj_tag(v___x_4994_) == 0)
{
lean_object* v_a_4995_; lean_object* v___x_4996_; lean_object* v___x_4997_; lean_object* v___x_4998_; 
v_a_4995_ = lean_ctor_get(v___x_4994_, 0);
lean_inc(v_a_4995_);
lean_dec_ref_known(v___x_4994_, 1);
v___x_4996_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_4997_ = lean_unsigned_to_nat(0u);
v___x_4998_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v___x_4996_, v_a_4995_, v___x_4997_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
return v___x_4998_;
}
else
{
lean_object* v_a_4999_; lean_object* v___x_5001_; uint8_t v_isShared_5002_; uint8_t v_isSharedCheck_5006_; 
v_a_4999_ = lean_ctor_get(v___x_4994_, 0);
v_isSharedCheck_5006_ = !lean_is_exclusive(v___x_4994_);
if (v_isSharedCheck_5006_ == 0)
{
v___x_5001_ = v___x_4994_;
v_isShared_5002_ = v_isSharedCheck_5006_;
goto v_resetjp_5000_;
}
else
{
lean_inc(v_a_4999_);
lean_dec(v___x_4994_);
v___x_5001_ = lean_box(0);
v_isShared_5002_ = v_isSharedCheck_5006_;
goto v_resetjp_5000_;
}
v_resetjp_5000_:
{
lean_object* v___x_5004_; 
if (v_isShared_5002_ == 0)
{
v___x_5004_ = v___x_5001_;
goto v_reusejp_5003_;
}
else
{
lean_object* v_reuseFailAlloc_5005_; 
v_reuseFailAlloc_5005_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5005_, 0, v_a_4999_);
v___x_5004_ = v_reuseFailAlloc_5005_;
goto v_reusejp_5003_;
}
v_reusejp_5003_:
{
return v___x_5004_;
}
}
}
}
case 3:
{
uint8_t v___x_5007_; lean_object* v___x_5008_; lean_object* v___x_5009_; 
lean_dec_ref_known(v_x_4973_, 1);
v___x_5007_ = 0;
v___x_5008_ = lean_box(v___x_5007_);
v___x_5009_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5009_, 0, v___x_5008_);
return v___x_5009_;
}
case 4:
{
lean_object* v_declName_5010_; lean_object* v_us_5011_; lean_object* v___x_5012_; 
v_declName_5010_ = lean_ctor_get(v_x_4973_, 0);
lean_inc(v_declName_5010_);
v_us_5011_ = lean_ctor_get(v_x_4973_, 1);
lean_inc(v_us_5011_);
lean_dec_ref_known(v_x_4973_, 2);
v___x_5012_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_5010_, v_us_5011_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
if (lean_obj_tag(v___x_5012_) == 0)
{
lean_object* v_a_5013_; lean_object* v_fst_5014_; lean_object* v_snd_5015_; lean_object* v___x_5016_; lean_object* v___x_5017_; 
v_a_5013_ = lean_ctor_get(v___x_5012_, 0);
lean_inc(v_a_5013_);
lean_dec_ref_known(v___x_5012_, 1);
v_fst_5014_ = lean_ctor_get(v_a_5013_, 0);
lean_inc(v_fst_5014_);
v_snd_5015_ = lean_ctor_get(v_a_5013_, 1);
lean_inc(v_snd_5015_);
lean_dec(v_a_5013_);
v___x_5016_ = lean_unsigned_to_nat(0u);
v___x_5017_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v_snd_5015_, v_fst_5014_, v___x_5016_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
return v___x_5017_;
}
else
{
lean_object* v_a_5018_; lean_object* v___x_5020_; uint8_t v_isShared_5021_; uint8_t v_isSharedCheck_5025_; 
v_a_5018_ = lean_ctor_get(v___x_5012_, 0);
v_isSharedCheck_5025_ = !lean_is_exclusive(v___x_5012_);
if (v_isSharedCheck_5025_ == 0)
{
v___x_5020_ = v___x_5012_;
v_isShared_5021_ = v_isSharedCheck_5025_;
goto v_resetjp_5019_;
}
else
{
lean_inc(v_a_5018_);
lean_dec(v___x_5012_);
v___x_5020_ = lean_box(0);
v_isShared_5021_ = v_isSharedCheck_5025_;
goto v_resetjp_5019_;
}
v_resetjp_5019_:
{
lean_object* v___x_5023_; 
if (v_isShared_5021_ == 0)
{
v___x_5023_ = v___x_5020_;
goto v_reusejp_5022_;
}
else
{
lean_object* v_reuseFailAlloc_5024_; 
v_reuseFailAlloc_5024_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5024_, 0, v_a_5018_);
v___x_5023_ = v_reuseFailAlloc_5024_;
goto v_reusejp_5022_;
}
v_reusejp_5022_:
{
return v___x_5023_;
}
}
}
}
case 5:
{
lean_object* v_fn_5026_; lean_object* v___x_5027_; lean_object* v___x_5028_; 
v_fn_5026_ = lean_ctor_get(v_x_4973_, 0);
lean_inc_ref(v_fn_5026_);
lean_dec_ref_known(v_x_4973_, 2);
v___x_5027_ = lean_unsigned_to_nat(1u);
v___x_5028_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp(v_fn_5026_, v___x_5027_, v_a_4974_, v_a_4975_, v_a_4976_, v_a_4977_);
return v___x_5028_;
}
case 6:
{
lean_object* v_body_5029_; 
v_body_5029_ = lean_ctor_get(v_x_4973_, 2);
lean_inc_ref(v_body_5029_);
lean_dec_ref_known(v_x_4973_, 3);
v_x_4973_ = v_body_5029_;
goto _start;
}
case 7:
{
uint8_t v___x_5031_; lean_object* v___x_5032_; lean_object* v___x_5033_; 
lean_dec_ref_known(v_x_4973_, 3);
v___x_5031_ = 0;
v___x_5032_ = lean_box(v___x_5031_);
v___x_5033_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5033_, 0, v___x_5032_);
return v___x_5033_;
}
case 8:
{
lean_object* v_body_5034_; 
v_body_5034_ = lean_ctor_get(v_x_4973_, 3);
lean_inc_ref(v_body_5034_);
lean_dec_ref_known(v_x_4973_, 4);
v_x_4973_ = v_body_5034_;
goto _start;
}
case 9:
{
uint8_t v___x_5036_; lean_object* v___x_5037_; lean_object* v___x_5038_; 
lean_dec_ref_known(v_x_4973_, 1);
v___x_5036_ = 0;
v___x_5037_ = lean_box(v___x_5036_);
v___x_5038_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5038_, 0, v___x_5037_);
return v___x_5038_;
}
case 10:
{
lean_object* v_expr_5039_; 
v_expr_5039_ = lean_ctor_get(v_x_4973_, 1);
lean_inc_ref(v_expr_5039_);
lean_dec_ref_known(v_x_4973_, 2);
v_x_4973_ = v_expr_5039_;
goto _start;
}
default: 
{
uint8_t v___x_5041_; lean_object* v___x_5042_; lean_object* v___x_5043_; 
lean_dec_ref(v_x_4973_);
v___x_5041_ = 2;
v___x_5042_ = lean_box(v___x_5041_);
v___x_5043_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5043_, 0, v___x_5042_);
return v___x_5043_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp(lean_object* v_x_5044_, lean_object* v_x_5045_, lean_object* v_a_5046_, lean_object* v_a_5047_, lean_object* v_a_5048_, lean_object* v_a_5049_){
_start:
{
switch(lean_obj_tag(v_x_5044_))
{
case 4:
{
lean_object* v_declName_5051_; lean_object* v_us_5052_; lean_object* v___x_5053_; 
v_declName_5051_ = lean_ctor_get(v_x_5044_, 0);
lean_inc(v_declName_5051_);
v_us_5052_ = lean_ctor_get(v_x_5044_, 1);
lean_inc(v_us_5052_);
lean_dec_ref_known(v_x_5044_, 2);
v___x_5053_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_5051_, v_us_5052_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
if (lean_obj_tag(v___x_5053_) == 0)
{
lean_object* v_a_5054_; lean_object* v_fst_5055_; lean_object* v_snd_5056_; lean_object* v___x_5057_; 
v_a_5054_ = lean_ctor_get(v___x_5053_, 0);
lean_inc(v_a_5054_);
lean_dec_ref_known(v___x_5053_, 1);
v_fst_5055_ = lean_ctor_get(v_a_5054_, 0);
lean_inc(v_fst_5055_);
v_snd_5056_ = lean_ctor_get(v_a_5054_, 1);
lean_inc(v_snd_5056_);
lean_dec(v_a_5054_);
v___x_5057_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v_snd_5056_, v_fst_5055_, v_x_5045_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
lean_dec(v_x_5045_);
return v___x_5057_;
}
else
{
lean_object* v_a_5058_; lean_object* v___x_5060_; uint8_t v_isShared_5061_; uint8_t v_isSharedCheck_5065_; 
lean_dec(v_x_5045_);
v_a_5058_ = lean_ctor_get(v___x_5053_, 0);
v_isSharedCheck_5065_ = !lean_is_exclusive(v___x_5053_);
if (v_isSharedCheck_5065_ == 0)
{
v___x_5060_ = v___x_5053_;
v_isShared_5061_ = v_isSharedCheck_5065_;
goto v_resetjp_5059_;
}
else
{
lean_inc(v_a_5058_);
lean_dec(v___x_5053_);
v___x_5060_ = lean_box(0);
v_isShared_5061_ = v_isSharedCheck_5065_;
goto v_resetjp_5059_;
}
v_resetjp_5059_:
{
lean_object* v___x_5063_; 
if (v_isShared_5061_ == 0)
{
v___x_5063_ = v___x_5060_;
goto v_reusejp_5062_;
}
else
{
lean_object* v_reuseFailAlloc_5064_; 
v_reuseFailAlloc_5064_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5064_, 0, v_a_5058_);
v___x_5063_ = v_reuseFailAlloc_5064_;
goto v_reusejp_5062_;
}
v_reusejp_5062_:
{
return v___x_5063_;
}
}
}
}
case 1:
{
lean_object* v_fvarId_5066_; lean_object* v___x_5067_; 
v_fvarId_5066_ = lean_ctor_get(v_x_5044_, 0);
lean_inc(v_fvarId_5066_);
lean_dec_ref_known(v_x_5044_, 1);
v___x_5067_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_5066_, v_a_5046_, v_a_5048_, v_a_5049_);
if (lean_obj_tag(v___x_5067_) == 0)
{
lean_object* v_a_5068_; lean_object* v___x_5069_; lean_object* v___x_5070_; 
v_a_5068_ = lean_ctor_get(v___x_5067_, 0);
lean_inc(v_a_5068_);
lean_dec_ref_known(v___x_5067_, 1);
v___x_5069_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_5070_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v___x_5069_, v_a_5068_, v_x_5045_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
lean_dec(v_x_5045_);
return v___x_5070_;
}
else
{
lean_object* v_a_5071_; lean_object* v___x_5073_; uint8_t v_isShared_5074_; uint8_t v_isSharedCheck_5078_; 
lean_dec(v_x_5045_);
v_a_5071_ = lean_ctor_get(v___x_5067_, 0);
v_isSharedCheck_5078_ = !lean_is_exclusive(v___x_5067_);
if (v_isSharedCheck_5078_ == 0)
{
v___x_5073_ = v___x_5067_;
v_isShared_5074_ = v_isSharedCheck_5078_;
goto v_resetjp_5072_;
}
else
{
lean_inc(v_a_5071_);
lean_dec(v___x_5067_);
v___x_5073_ = lean_box(0);
v_isShared_5074_ = v_isSharedCheck_5078_;
goto v_resetjp_5072_;
}
v_resetjp_5072_:
{
lean_object* v___x_5076_; 
if (v_isShared_5074_ == 0)
{
v___x_5076_ = v___x_5073_;
goto v_reusejp_5075_;
}
else
{
lean_object* v_reuseFailAlloc_5077_; 
v_reuseFailAlloc_5077_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5077_, 0, v_a_5071_);
v___x_5076_ = v_reuseFailAlloc_5077_;
goto v_reusejp_5075_;
}
v_reusejp_5075_:
{
return v___x_5076_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_5079_; lean_object* v___x_5080_; 
v_mvarId_5079_ = lean_ctor_get(v_x_5044_, 0);
lean_inc(v_mvarId_5079_);
lean_dec_ref_known(v_x_5044_, 1);
v___x_5080_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_5079_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
if (lean_obj_tag(v___x_5080_) == 0)
{
lean_object* v_a_5081_; lean_object* v___x_5082_; lean_object* v___x_5083_; 
v_a_5081_ = lean_ctor_get(v___x_5080_, 0);
lean_inc(v_a_5081_);
lean_dec_ref_known(v___x_5080_, 1);
v___x_5082_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_isPropQuickApp___closed__0));
v___x_5083_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowProposition(v___x_5082_, v_a_5081_, v_x_5045_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
lean_dec(v_x_5045_);
return v___x_5083_;
}
else
{
lean_object* v_a_5084_; lean_object* v___x_5086_; uint8_t v_isShared_5087_; uint8_t v_isSharedCheck_5091_; 
lean_dec(v_x_5045_);
v_a_5084_ = lean_ctor_get(v___x_5080_, 0);
v_isSharedCheck_5091_ = !lean_is_exclusive(v___x_5080_);
if (v_isSharedCheck_5091_ == 0)
{
v___x_5086_ = v___x_5080_;
v_isShared_5087_ = v_isSharedCheck_5091_;
goto v_resetjp_5085_;
}
else
{
lean_inc(v_a_5084_);
lean_dec(v___x_5080_);
v___x_5086_ = lean_box(0);
v_isShared_5087_ = v_isSharedCheck_5091_;
goto v_resetjp_5085_;
}
v_resetjp_5085_:
{
lean_object* v___x_5089_; 
if (v_isShared_5087_ == 0)
{
v___x_5089_ = v___x_5086_;
goto v_reusejp_5088_;
}
else
{
lean_object* v_reuseFailAlloc_5090_; 
v_reuseFailAlloc_5090_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5090_, 0, v_a_5084_);
v___x_5089_ = v_reuseFailAlloc_5090_;
goto v_reusejp_5088_;
}
v_reusejp_5088_:
{
return v___x_5089_;
}
}
}
}
case 5:
{
lean_object* v_fn_5092_; lean_object* v___x_5093_; lean_object* v___x_5094_; 
v_fn_5092_ = lean_ctor_get(v_x_5044_, 0);
lean_inc_ref(v_fn_5092_);
lean_dec_ref_known(v_x_5044_, 2);
v___x_5093_ = lean_unsigned_to_nat(1u);
v___x_5094_ = lean_nat_add(v_x_5045_, v___x_5093_);
lean_dec(v_x_5045_);
v_x_5044_ = v_fn_5092_;
v_x_5045_ = v___x_5094_;
goto _start;
}
case 10:
{
lean_object* v_expr_5096_; 
v_expr_5096_ = lean_ctor_get(v_x_5044_, 1);
lean_inc_ref(v_expr_5096_);
lean_dec_ref_known(v_x_5044_, 2);
v_x_5044_ = v_expr_5096_;
goto _start;
}
case 8:
{
lean_object* v_body_5098_; 
v_body_5098_ = lean_ctor_get(v_x_5044_, 3);
lean_inc_ref(v_body_5098_);
lean_dec_ref_known(v_x_5044_, 4);
v_x_5044_ = v_body_5098_;
goto _start;
}
case 6:
{
lean_object* v_body_5100_; lean_object* v_zero_5101_; uint8_t v_isZero_5102_; 
v_body_5100_ = lean_ctor_get(v_x_5044_, 2);
lean_inc_ref(v_body_5100_);
lean_dec_ref_known(v_x_5044_, 3);
v_zero_5101_ = lean_unsigned_to_nat(0u);
v_isZero_5102_ = lean_nat_dec_eq(v_x_5045_, v_zero_5101_);
if (v_isZero_5102_ == 1)
{
lean_object* v___x_5103_; 
lean_dec(v_x_5045_);
v___x_5103_ = l_Lean_Meta_isProofQuick(v_body_5100_, v_a_5046_, v_a_5047_, v_a_5048_, v_a_5049_);
return v___x_5103_;
}
else
{
lean_object* v_one_5104_; lean_object* v_n_5105_; 
v_one_5104_ = lean_unsigned_to_nat(1u);
v_n_5105_ = lean_nat_sub(v_x_5045_, v_one_5104_);
lean_dec(v_x_5045_);
v_x_5044_ = v_body_5100_;
v_x_5045_ = v_n_5105_;
goto _start;
}
}
default: 
{
uint8_t v___x_5107_; lean_object* v___x_5108_; lean_object* v___x_5109_; 
lean_dec(v_x_5045_);
lean_dec_ref(v_x_5044_);
v___x_5107_ = 2;
v___x_5108_ = lean_box(v___x_5107_);
v___x_5109_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5109_, 0, v___x_5108_);
return v___x_5109_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp___boxed(lean_object* v_x_5110_, lean_object* v_x_5111_, lean_object* v_a_5112_, lean_object* v_a_5113_, lean_object* v_a_5114_, lean_object* v_a_5115_, lean_object* v_a_5116_){
_start:
{
lean_object* v_res_5117_; 
v_res_5117_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isProofQuickApp(v_x_5110_, v_x_5111_, v_a_5112_, v_a_5113_, v_a_5114_, v_a_5115_);
lean_dec(v_a_5115_);
lean_dec_ref(v_a_5114_);
lean_dec(v_a_5113_);
lean_dec_ref(v_a_5112_);
return v_res_5117_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProofQuick___boxed(lean_object* v_x_5118_, lean_object* v_a_5119_, lean_object* v_a_5120_, lean_object* v_a_5121_, lean_object* v_a_5122_, lean_object* v_a_5123_){
_start:
{
lean_object* v_res_5124_; 
v_res_5124_ = l_Lean_Meta_isProofQuick(v_x_5118_, v_a_5119_, v_a_5120_, v_a_5121_, v_a_5122_);
lean_dec(v_a_5122_);
lean_dec_ref(v_a_5121_);
lean_dec(v_a_5120_);
lean_dec_ref(v_a_5119_);
return v_res_5124_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProof(lean_object* v_e_5125_, lean_object* v_a_5126_, lean_object* v_a_5127_, lean_object* v_a_5128_, lean_object* v_a_5129_){
_start:
{
lean_object* v___x_5131_; 
lean_inc_ref(v_e_5125_);
v___x_5131_ = l_Lean_Meta_isProofQuick(v_e_5125_, v_a_5126_, v_a_5127_, v_a_5128_, v_a_5129_);
if (lean_obj_tag(v___x_5131_) == 0)
{
lean_object* v_a_5132_; lean_object* v___x_5134_; uint8_t v_isShared_5135_; uint8_t v_isSharedCheck_5158_; 
v_a_5132_ = lean_ctor_get(v___x_5131_, 0);
v_isSharedCheck_5158_ = !lean_is_exclusive(v___x_5131_);
if (v_isSharedCheck_5158_ == 0)
{
v___x_5134_ = v___x_5131_;
v_isShared_5135_ = v_isSharedCheck_5158_;
goto v_resetjp_5133_;
}
else
{
lean_inc(v_a_5132_);
lean_dec(v___x_5131_);
v___x_5134_ = lean_box(0);
v_isShared_5135_ = v_isSharedCheck_5158_;
goto v_resetjp_5133_;
}
v_resetjp_5133_:
{
uint8_t v___x_5136_; 
v___x_5136_ = lean_unbox(v_a_5132_);
lean_dec(v_a_5132_);
switch(v___x_5136_)
{
case 0:
{
uint8_t v___x_5137_; lean_object* v___x_5138_; lean_object* v___x_5140_; 
lean_dec_ref(v_e_5125_);
v___x_5137_ = 0;
v___x_5138_ = lean_box(v___x_5137_);
if (v_isShared_5135_ == 0)
{
lean_ctor_set(v___x_5134_, 0, v___x_5138_);
v___x_5140_ = v___x_5134_;
goto v_reusejp_5139_;
}
else
{
lean_object* v_reuseFailAlloc_5141_; 
v_reuseFailAlloc_5141_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5141_, 0, v___x_5138_);
v___x_5140_ = v_reuseFailAlloc_5141_;
goto v_reusejp_5139_;
}
v_reusejp_5139_:
{
return v___x_5140_;
}
}
case 1:
{
uint8_t v___x_5142_; lean_object* v___x_5143_; lean_object* v___x_5145_; 
lean_dec_ref(v_e_5125_);
v___x_5142_ = 1;
v___x_5143_ = lean_box(v___x_5142_);
if (v_isShared_5135_ == 0)
{
lean_ctor_set(v___x_5134_, 0, v___x_5143_);
v___x_5145_ = v___x_5134_;
goto v_reusejp_5144_;
}
else
{
lean_object* v_reuseFailAlloc_5146_; 
v_reuseFailAlloc_5146_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5146_, 0, v___x_5143_);
v___x_5145_ = v_reuseFailAlloc_5146_;
goto v_reusejp_5144_;
}
v_reusejp_5144_:
{
return v___x_5145_;
}
}
default: 
{
lean_object* v___x_5147_; 
lean_del_object(v___x_5134_);
lean_inc(v_a_5129_);
lean_inc_ref(v_a_5128_);
lean_inc(v_a_5127_);
lean_inc_ref(v_a_5126_);
v___x_5147_ = lean_infer_type(v_e_5125_, v_a_5126_, v_a_5127_, v_a_5128_, v_a_5129_);
if (lean_obj_tag(v___x_5147_) == 0)
{
lean_object* v_a_5148_; lean_object* v___x_5149_; 
v_a_5148_ = lean_ctor_get(v___x_5147_, 0);
lean_inc(v_a_5148_);
lean_dec_ref_known(v___x_5147_, 1);
v___x_5149_ = l_Lean_Meta_isProp(v_a_5148_, v_a_5126_, v_a_5127_, v_a_5128_, v_a_5129_);
return v___x_5149_;
}
else
{
lean_object* v_a_5150_; lean_object* v___x_5152_; uint8_t v_isShared_5153_; uint8_t v_isSharedCheck_5157_; 
v_a_5150_ = lean_ctor_get(v___x_5147_, 0);
v_isSharedCheck_5157_ = !lean_is_exclusive(v___x_5147_);
if (v_isSharedCheck_5157_ == 0)
{
v___x_5152_ = v___x_5147_;
v_isShared_5153_ = v_isSharedCheck_5157_;
goto v_resetjp_5151_;
}
else
{
lean_inc(v_a_5150_);
lean_dec(v___x_5147_);
v___x_5152_ = lean_box(0);
v_isShared_5153_ = v_isSharedCheck_5157_;
goto v_resetjp_5151_;
}
v_resetjp_5151_:
{
lean_object* v___x_5155_; 
if (v_isShared_5153_ == 0)
{
v___x_5155_ = v___x_5152_;
goto v_reusejp_5154_;
}
else
{
lean_object* v_reuseFailAlloc_5156_; 
v_reuseFailAlloc_5156_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5156_, 0, v_a_5150_);
v___x_5155_ = v_reuseFailAlloc_5156_;
goto v_reusejp_5154_;
}
v_reusejp_5154_:
{
return v___x_5155_;
}
}
}
}
}
}
}
else
{
lean_object* v_a_5159_; lean_object* v___x_5161_; uint8_t v_isShared_5162_; uint8_t v_isSharedCheck_5166_; 
lean_dec_ref(v_e_5125_);
v_a_5159_ = lean_ctor_get(v___x_5131_, 0);
v_isSharedCheck_5166_ = !lean_is_exclusive(v___x_5131_);
if (v_isSharedCheck_5166_ == 0)
{
v___x_5161_ = v___x_5131_;
v_isShared_5162_ = v_isSharedCheck_5166_;
goto v_resetjp_5160_;
}
else
{
lean_inc(v_a_5159_);
lean_dec(v___x_5131_);
v___x_5161_ = lean_box(0);
v_isShared_5162_ = v_isSharedCheck_5166_;
goto v_resetjp_5160_;
}
v_resetjp_5160_:
{
lean_object* v___x_5164_; 
if (v_isShared_5162_ == 0)
{
v___x_5164_ = v___x_5161_;
goto v_reusejp_5163_;
}
else
{
lean_object* v_reuseFailAlloc_5165_; 
v_reuseFailAlloc_5165_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5165_, 0, v_a_5159_);
v___x_5164_ = v_reuseFailAlloc_5165_;
goto v_reusejp_5163_;
}
v_reusejp_5163_:
{
return v___x_5164_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isProof___boxed(lean_object* v_e_5167_, lean_object* v_a_5168_, lean_object* v_a_5169_, lean_object* v_a_5170_, lean_object* v_a_5171_, lean_object* v_a_5172_){
_start:
{
lean_object* v_res_5173_; 
v_res_5173_ = l_Lean_Meta_isProof(v_e_5167_, v_a_5168_, v_a_5169_, v_a_5170_, v_a_5171_);
lean_dec(v_a_5171_);
lean_dec_ref(v_a_5170_);
lean_dec(v_a_5169_);
lean_dec_ref(v_a_5168_);
return v_res_5173_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(lean_object* v_x_5174_, lean_object* v_x_5175_){
_start:
{
switch(lean_obj_tag(v_x_5174_))
{
case 3:
{
lean_object* v___x_5181_; uint8_t v___x_5182_; 
v___x_5181_ = lean_unsigned_to_nat(0u);
v___x_5182_ = lean_nat_dec_eq(v_x_5175_, v___x_5181_);
lean_dec(v_x_5175_);
if (v___x_5182_ == 0)
{
goto v___jp_5177_;
}
else
{
uint8_t v___x_5183_; lean_object* v___x_5184_; lean_object* v___x_5185_; 
v___x_5183_ = 1;
v___x_5184_ = lean_box(v___x_5183_);
v___x_5185_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5185_, 0, v___x_5184_);
return v___x_5185_;
}
}
case 7:
{
lean_object* v_body_5186_; lean_object* v_zero_5187_; uint8_t v_isZero_5188_; 
v_body_5186_ = lean_ctor_get(v_x_5174_, 2);
v_zero_5187_ = lean_unsigned_to_nat(0u);
v_isZero_5188_ = lean_nat_dec_eq(v_x_5175_, v_zero_5187_);
if (v_isZero_5188_ == 1)
{
uint8_t v___x_5189_; lean_object* v___x_5190_; lean_object* v___x_5191_; 
lean_dec(v_x_5175_);
v___x_5189_ = 0;
v___x_5190_ = lean_box(v___x_5189_);
v___x_5191_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5191_, 0, v___x_5190_);
return v___x_5191_;
}
else
{
lean_object* v_one_5192_; lean_object* v_n_5193_; 
v_one_5192_ = lean_unsigned_to_nat(1u);
v_n_5193_ = lean_nat_sub(v_x_5175_, v_one_5192_);
lean_dec(v_x_5175_);
v_x_5174_ = v_body_5186_;
v_x_5175_ = v_n_5193_;
goto _start;
}
}
case 8:
{
lean_object* v_body_5195_; 
v_body_5195_ = lean_ctor_get(v_x_5174_, 3);
v_x_5174_ = v_body_5195_;
goto _start;
}
case 10:
{
lean_object* v_expr_5197_; 
v_expr_5197_ = lean_ctor_get(v_x_5174_, 1);
v_x_5174_ = v_expr_5197_;
goto _start;
}
default: 
{
lean_dec(v_x_5175_);
goto v___jp_5177_;
}
}
v___jp_5177_:
{
uint8_t v___x_5178_; lean_object* v___x_5179_; lean_object* v___x_5180_; 
v___x_5178_ = 2;
v___x_5179_ = lean_box(v___x_5178_);
v___x_5180_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5180_, 0, v___x_5179_);
return v___x_5180_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg___boxed(lean_object* v_x_5199_, lean_object* v_x_5200_, lean_object* v_a_5201_){
_start:
{
lean_object* v_res_5202_; 
v_res_5202_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_x_5199_, v_x_5200_);
lean_dec_ref(v_x_5199_);
return v_res_5202_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType(lean_object* v_x_5203_, lean_object* v_x_5204_, lean_object* v_a_5205_, lean_object* v_a_5206_, lean_object* v_a_5207_, lean_object* v_a_5208_){
_start:
{
lean_object* v___x_5210_; 
v___x_5210_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_x_5203_, v_x_5204_);
return v___x_5210_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___boxed(lean_object* v_x_5211_, lean_object* v_x_5212_, lean_object* v_a_5213_, lean_object* v_a_5214_, lean_object* v_a_5215_, lean_object* v_a_5216_, lean_object* v_a_5217_){
_start:
{
lean_object* v_res_5218_; 
v_res_5218_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType(v_x_5211_, v_x_5212_, v_a_5213_, v_a_5214_, v_a_5215_, v_a_5216_);
lean_dec(v_a_5216_);
lean_dec_ref(v_a_5215_);
lean_dec(v_a_5214_);
lean_dec_ref(v_a_5213_);
lean_dec_ref(v_x_5211_);
return v_res_5218_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp(lean_object* v_x_5219_, lean_object* v_x_5220_, lean_object* v_a_5221_, lean_object* v_a_5222_, lean_object* v_a_5223_, lean_object* v_a_5224_){
_start:
{
switch(lean_obj_tag(v_x_5219_))
{
case 4:
{
lean_object* v_declName_5226_; lean_object* v_us_5227_; lean_object* v___x_5228_; 
v_declName_5226_ = lean_ctor_get(v_x_5219_, 0);
lean_inc(v_declName_5226_);
v_us_5227_ = lean_ctor_get(v_x_5219_, 1);
lean_inc(v_us_5227_);
lean_dec_ref_known(v_x_5219_, 2);
v___x_5228_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_5226_, v_us_5227_, v_a_5221_, v_a_5222_, v_a_5223_, v_a_5224_);
if (lean_obj_tag(v___x_5228_) == 0)
{
lean_object* v_a_5229_; lean_object* v_fst_5230_; lean_object* v___x_5231_; 
v_a_5229_ = lean_ctor_get(v___x_5228_, 0);
lean_inc(v_a_5229_);
lean_dec_ref_known(v___x_5228_, 1);
v_fst_5230_ = lean_ctor_get(v_a_5229_, 0);
lean_inc(v_fst_5230_);
lean_dec(v_a_5229_);
v___x_5231_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_fst_5230_, v_x_5220_);
lean_dec(v_fst_5230_);
return v___x_5231_;
}
else
{
lean_object* v_a_5232_; lean_object* v___x_5234_; uint8_t v_isShared_5235_; uint8_t v_isSharedCheck_5239_; 
lean_dec(v_x_5220_);
v_a_5232_ = lean_ctor_get(v___x_5228_, 0);
v_isSharedCheck_5239_ = !lean_is_exclusive(v___x_5228_);
if (v_isSharedCheck_5239_ == 0)
{
v___x_5234_ = v___x_5228_;
v_isShared_5235_ = v_isSharedCheck_5239_;
goto v_resetjp_5233_;
}
else
{
lean_inc(v_a_5232_);
lean_dec(v___x_5228_);
v___x_5234_ = lean_box(0);
v_isShared_5235_ = v_isSharedCheck_5239_;
goto v_resetjp_5233_;
}
v_resetjp_5233_:
{
lean_object* v___x_5237_; 
if (v_isShared_5235_ == 0)
{
v___x_5237_ = v___x_5234_;
goto v_reusejp_5236_;
}
else
{
lean_object* v_reuseFailAlloc_5238_; 
v_reuseFailAlloc_5238_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5238_, 0, v_a_5232_);
v___x_5237_ = v_reuseFailAlloc_5238_;
goto v_reusejp_5236_;
}
v_reusejp_5236_:
{
return v___x_5237_;
}
}
}
}
case 1:
{
lean_object* v_fvarId_5240_; lean_object* v___x_5241_; 
v_fvarId_5240_ = lean_ctor_get(v_x_5219_, 0);
lean_inc(v_fvarId_5240_);
lean_dec_ref_known(v_x_5219_, 1);
v___x_5241_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_5240_, v_a_5221_, v_a_5223_, v_a_5224_);
if (lean_obj_tag(v___x_5241_) == 0)
{
lean_object* v_a_5242_; lean_object* v___x_5243_; 
v_a_5242_ = lean_ctor_get(v___x_5241_, 0);
lean_inc(v_a_5242_);
lean_dec_ref_known(v___x_5241_, 1);
v___x_5243_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_a_5242_, v_x_5220_);
lean_dec(v_a_5242_);
return v___x_5243_;
}
else
{
lean_object* v_a_5244_; lean_object* v___x_5246_; uint8_t v_isShared_5247_; uint8_t v_isSharedCheck_5251_; 
lean_dec(v_x_5220_);
v_a_5244_ = lean_ctor_get(v___x_5241_, 0);
v_isSharedCheck_5251_ = !lean_is_exclusive(v___x_5241_);
if (v_isSharedCheck_5251_ == 0)
{
v___x_5246_ = v___x_5241_;
v_isShared_5247_ = v_isSharedCheck_5251_;
goto v_resetjp_5245_;
}
else
{
lean_inc(v_a_5244_);
lean_dec(v___x_5241_);
v___x_5246_ = lean_box(0);
v_isShared_5247_ = v_isSharedCheck_5251_;
goto v_resetjp_5245_;
}
v_resetjp_5245_:
{
lean_object* v___x_5249_; 
if (v_isShared_5247_ == 0)
{
v___x_5249_ = v___x_5246_;
goto v_reusejp_5248_;
}
else
{
lean_object* v_reuseFailAlloc_5250_; 
v_reuseFailAlloc_5250_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5250_, 0, v_a_5244_);
v___x_5249_ = v_reuseFailAlloc_5250_;
goto v_reusejp_5248_;
}
v_reusejp_5248_:
{
return v___x_5249_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_5252_; lean_object* v___x_5253_; 
v_mvarId_5252_ = lean_ctor_get(v_x_5219_, 0);
lean_inc(v_mvarId_5252_);
lean_dec_ref_known(v_x_5219_, 1);
v___x_5253_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_5252_, v_a_5221_, v_a_5222_, v_a_5223_, v_a_5224_);
if (lean_obj_tag(v___x_5253_) == 0)
{
lean_object* v_a_5254_; lean_object* v___x_5255_; 
v_a_5254_ = lean_ctor_get(v___x_5253_, 0);
lean_inc(v_a_5254_);
lean_dec_ref_known(v___x_5253_, 1);
v___x_5255_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_a_5254_, v_x_5220_);
lean_dec(v_a_5254_);
return v___x_5255_;
}
else
{
lean_object* v_a_5256_; lean_object* v___x_5258_; uint8_t v_isShared_5259_; uint8_t v_isSharedCheck_5263_; 
lean_dec(v_x_5220_);
v_a_5256_ = lean_ctor_get(v___x_5253_, 0);
v_isSharedCheck_5263_ = !lean_is_exclusive(v___x_5253_);
if (v_isSharedCheck_5263_ == 0)
{
v___x_5258_ = v___x_5253_;
v_isShared_5259_ = v_isSharedCheck_5263_;
goto v_resetjp_5257_;
}
else
{
lean_inc(v_a_5256_);
lean_dec(v___x_5253_);
v___x_5258_ = lean_box(0);
v_isShared_5259_ = v_isSharedCheck_5263_;
goto v_resetjp_5257_;
}
v_resetjp_5257_:
{
lean_object* v___x_5261_; 
if (v_isShared_5259_ == 0)
{
v___x_5261_ = v___x_5258_;
goto v_reusejp_5260_;
}
else
{
lean_object* v_reuseFailAlloc_5262_; 
v_reuseFailAlloc_5262_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5262_, 0, v_a_5256_);
v___x_5261_ = v_reuseFailAlloc_5262_;
goto v_reusejp_5260_;
}
v_reusejp_5260_:
{
return v___x_5261_;
}
}
}
}
case 5:
{
lean_object* v_fn_5264_; lean_object* v___x_5265_; lean_object* v___x_5266_; 
v_fn_5264_ = lean_ctor_get(v_x_5219_, 0);
lean_inc_ref(v_fn_5264_);
lean_dec_ref_known(v_x_5219_, 2);
v___x_5265_ = lean_unsigned_to_nat(1u);
v___x_5266_ = lean_nat_add(v_x_5220_, v___x_5265_);
lean_dec(v_x_5220_);
v_x_5219_ = v_fn_5264_;
v_x_5220_ = v___x_5266_;
goto _start;
}
case 10:
{
lean_object* v_expr_5268_; 
v_expr_5268_ = lean_ctor_get(v_x_5219_, 1);
lean_inc_ref(v_expr_5268_);
lean_dec_ref_known(v_x_5219_, 2);
v_x_5219_ = v_expr_5268_;
goto _start;
}
case 8:
{
lean_object* v_body_5270_; 
v_body_5270_ = lean_ctor_get(v_x_5219_, 3);
lean_inc_ref(v_body_5270_);
lean_dec_ref_known(v_x_5219_, 4);
v_x_5219_ = v_body_5270_;
goto _start;
}
case 6:
{
lean_object* v_body_5272_; lean_object* v_zero_5273_; uint8_t v_isZero_5274_; 
v_body_5272_ = lean_ctor_get(v_x_5219_, 2);
lean_inc_ref(v_body_5272_);
lean_dec_ref_known(v_x_5219_, 3);
v_zero_5273_ = lean_unsigned_to_nat(0u);
v_isZero_5274_ = lean_nat_dec_eq(v_x_5220_, v_zero_5273_);
if (v_isZero_5274_ == 1)
{
uint8_t v___x_5275_; lean_object* v___x_5276_; lean_object* v___x_5277_; 
lean_dec_ref(v_body_5272_);
lean_dec(v_x_5220_);
v___x_5275_ = 0;
v___x_5276_ = lean_box(v___x_5275_);
v___x_5277_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5277_, 0, v___x_5276_);
return v___x_5277_;
}
else
{
lean_object* v_one_5278_; lean_object* v_n_5279_; 
v_one_5278_ = lean_unsigned_to_nat(1u);
v_n_5279_ = lean_nat_sub(v_x_5220_, v_one_5278_);
lean_dec(v_x_5220_);
v_x_5219_ = v_body_5272_;
v_x_5220_ = v_n_5279_;
goto _start;
}
}
default: 
{
uint8_t v___x_5281_; lean_object* v___x_5282_; lean_object* v___x_5283_; 
lean_dec(v_x_5220_);
lean_dec_ref(v_x_5219_);
v___x_5281_ = 2;
v___x_5282_ = lean_box(v___x_5281_);
v___x_5283_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5283_, 0, v___x_5282_);
return v___x_5283_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp___boxed(lean_object* v_x_5284_, lean_object* v_x_5285_, lean_object* v_a_5286_, lean_object* v_a_5287_, lean_object* v_a_5288_, lean_object* v_a_5289_, lean_object* v_a_5290_){
_start:
{
lean_object* v_res_5291_; 
v_res_5291_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp(v_x_5284_, v_x_5285_, v_a_5286_, v_a_5287_, v_a_5288_, v_a_5289_);
lean_dec(v_a_5289_);
lean_dec_ref(v_a_5288_);
lean_dec(v_a_5287_);
lean_dec_ref(v_a_5286_);
return v_res_5291_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeQuick(lean_object* v_x_5292_, lean_object* v_a_5293_, lean_object* v_a_5294_, lean_object* v_a_5295_, lean_object* v_a_5296_){
_start:
{
switch(lean_obj_tag(v_x_5292_))
{
case 1:
{
lean_object* v_fvarId_5298_; lean_object* v___x_5299_; 
v_fvarId_5298_ = lean_ctor_get(v_x_5292_, 0);
lean_inc(v_fvarId_5298_);
lean_dec_ref_known(v_x_5292_, 1);
v___x_5299_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferFVarType___redArg(v_fvarId_5298_, v_a_5293_, v_a_5295_, v_a_5296_);
if (lean_obj_tag(v___x_5299_) == 0)
{
lean_object* v_a_5300_; lean_object* v___x_5301_; lean_object* v___x_5302_; 
v_a_5300_ = lean_ctor_get(v___x_5299_, 0);
lean_inc(v_a_5300_);
lean_dec_ref_known(v___x_5299_, 1);
v___x_5301_ = lean_unsigned_to_nat(0u);
v___x_5302_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_a_5300_, v___x_5301_);
lean_dec(v_a_5300_);
return v___x_5302_;
}
else
{
lean_object* v_a_5303_; lean_object* v___x_5305_; uint8_t v_isShared_5306_; uint8_t v_isSharedCheck_5310_; 
v_a_5303_ = lean_ctor_get(v___x_5299_, 0);
v_isSharedCheck_5310_ = !lean_is_exclusive(v___x_5299_);
if (v_isSharedCheck_5310_ == 0)
{
v___x_5305_ = v___x_5299_;
v_isShared_5306_ = v_isSharedCheck_5310_;
goto v_resetjp_5304_;
}
else
{
lean_inc(v_a_5303_);
lean_dec(v___x_5299_);
v___x_5305_ = lean_box(0);
v_isShared_5306_ = v_isSharedCheck_5310_;
goto v_resetjp_5304_;
}
v_resetjp_5304_:
{
lean_object* v___x_5308_; 
if (v_isShared_5306_ == 0)
{
v___x_5308_ = v___x_5305_;
goto v_reusejp_5307_;
}
else
{
lean_object* v_reuseFailAlloc_5309_; 
v_reuseFailAlloc_5309_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5309_, 0, v_a_5303_);
v___x_5308_ = v_reuseFailAlloc_5309_;
goto v_reusejp_5307_;
}
v_reusejp_5307_:
{
return v___x_5308_;
}
}
}
}
case 2:
{
lean_object* v_mvarId_5311_; lean_object* v___x_5312_; 
v_mvarId_5311_ = lean_ctor_get(v_x_5292_, 0);
lean_inc(v_mvarId_5311_);
lean_dec_ref_known(v_x_5292_, 1);
v___x_5312_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferMVarType(v_mvarId_5311_, v_a_5293_, v_a_5294_, v_a_5295_, v_a_5296_);
if (lean_obj_tag(v___x_5312_) == 0)
{
lean_object* v_a_5313_; lean_object* v___x_5314_; lean_object* v___x_5315_; 
v_a_5313_ = lean_ctor_get(v___x_5312_, 0);
lean_inc(v_a_5313_);
lean_dec_ref_known(v___x_5312_, 1);
v___x_5314_ = lean_unsigned_to_nat(0u);
v___x_5315_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_a_5313_, v___x_5314_);
lean_dec(v_a_5313_);
return v___x_5315_;
}
else
{
lean_object* v_a_5316_; lean_object* v___x_5318_; uint8_t v_isShared_5319_; uint8_t v_isSharedCheck_5323_; 
v_a_5316_ = lean_ctor_get(v___x_5312_, 0);
v_isSharedCheck_5323_ = !lean_is_exclusive(v___x_5312_);
if (v_isSharedCheck_5323_ == 0)
{
v___x_5318_ = v___x_5312_;
v_isShared_5319_ = v_isSharedCheck_5323_;
goto v_resetjp_5317_;
}
else
{
lean_inc(v_a_5316_);
lean_dec(v___x_5312_);
v___x_5318_ = lean_box(0);
v_isShared_5319_ = v_isSharedCheck_5323_;
goto v_resetjp_5317_;
}
v_resetjp_5317_:
{
lean_object* v___x_5321_; 
if (v_isShared_5319_ == 0)
{
v___x_5321_ = v___x_5318_;
goto v_reusejp_5320_;
}
else
{
lean_object* v_reuseFailAlloc_5322_; 
v_reuseFailAlloc_5322_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5322_, 0, v_a_5316_);
v___x_5321_ = v_reuseFailAlloc_5322_;
goto v_reusejp_5320_;
}
v_reusejp_5320_:
{
return v___x_5321_;
}
}
}
}
case 3:
{
uint8_t v___x_5324_; lean_object* v___x_5325_; lean_object* v___x_5326_; 
lean_dec_ref_known(v_x_5292_, 1);
v___x_5324_ = 1;
v___x_5325_ = lean_box(v___x_5324_);
v___x_5326_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5326_, 0, v___x_5325_);
return v___x_5326_;
}
case 4:
{
lean_object* v_declName_5327_; lean_object* v_us_5328_; lean_object* v___x_5329_; 
v_declName_5327_ = lean_ctor_get(v_x_5292_, 0);
lean_inc(v_declName_5327_);
v_us_5328_ = lean_ctor_get(v_x_5292_, 1);
lean_inc(v_us_5328_);
lean_dec_ref_known(v_x_5292_, 2);
v___x_5329_ = l___private_Lean_Meta_InferType_0__Lean_Meta_inferConstTypeLazy(v_declName_5327_, v_us_5328_, v_a_5293_, v_a_5294_, v_a_5295_, v_a_5296_);
if (lean_obj_tag(v___x_5329_) == 0)
{
lean_object* v_a_5330_; lean_object* v_fst_5331_; lean_object* v___x_5332_; lean_object* v___x_5333_; 
v_a_5330_ = lean_ctor_get(v___x_5329_, 0);
lean_inc(v_a_5330_);
lean_dec_ref_known(v___x_5329_, 1);
v_fst_5331_ = lean_ctor_get(v_a_5330_, 0);
lean_inc(v_fst_5331_);
lean_dec(v_a_5330_);
v___x_5332_ = lean_unsigned_to_nat(0u);
v___x_5333_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isArrowType___redArg(v_fst_5331_, v___x_5332_);
lean_dec(v_fst_5331_);
return v___x_5333_;
}
else
{
lean_object* v_a_5334_; lean_object* v___x_5336_; uint8_t v_isShared_5337_; uint8_t v_isSharedCheck_5341_; 
v_a_5334_ = lean_ctor_get(v___x_5329_, 0);
v_isSharedCheck_5341_ = !lean_is_exclusive(v___x_5329_);
if (v_isSharedCheck_5341_ == 0)
{
v___x_5336_ = v___x_5329_;
v_isShared_5337_ = v_isSharedCheck_5341_;
goto v_resetjp_5335_;
}
else
{
lean_inc(v_a_5334_);
lean_dec(v___x_5329_);
v___x_5336_ = lean_box(0);
v_isShared_5337_ = v_isSharedCheck_5341_;
goto v_resetjp_5335_;
}
v_resetjp_5335_:
{
lean_object* v___x_5339_; 
if (v_isShared_5337_ == 0)
{
v___x_5339_ = v___x_5336_;
goto v_reusejp_5338_;
}
else
{
lean_object* v_reuseFailAlloc_5340_; 
v_reuseFailAlloc_5340_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5340_, 0, v_a_5334_);
v___x_5339_ = v_reuseFailAlloc_5340_;
goto v_reusejp_5338_;
}
v_reusejp_5338_:
{
return v___x_5339_;
}
}
}
}
case 5:
{
lean_object* v_fn_5342_; lean_object* v___x_5343_; lean_object* v___x_5344_; 
v_fn_5342_ = lean_ctor_get(v_x_5292_, 0);
lean_inc_ref(v_fn_5342_);
lean_dec_ref_known(v_x_5292_, 2);
v___x_5343_ = lean_unsigned_to_nat(1u);
v___x_5344_ = l___private_Lean_Meta_InferType_0__Lean_Meta_isTypeQuickApp(v_fn_5342_, v___x_5343_, v_a_5293_, v_a_5294_, v_a_5295_, v_a_5296_);
return v___x_5344_;
}
case 6:
{
uint8_t v___x_5345_; lean_object* v___x_5346_; lean_object* v___x_5347_; 
lean_dec_ref_known(v_x_5292_, 3);
v___x_5345_ = 0;
v___x_5346_ = lean_box(v___x_5345_);
v___x_5347_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5347_, 0, v___x_5346_);
return v___x_5347_;
}
case 7:
{
uint8_t v___x_5348_; lean_object* v___x_5349_; lean_object* v___x_5350_; 
lean_dec_ref_known(v_x_5292_, 3);
v___x_5348_ = 1;
v___x_5349_ = lean_box(v___x_5348_);
v___x_5350_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5350_, 0, v___x_5349_);
return v___x_5350_;
}
case 8:
{
lean_object* v_body_5351_; 
v_body_5351_ = lean_ctor_get(v_x_5292_, 3);
lean_inc_ref(v_body_5351_);
lean_dec_ref_known(v_x_5292_, 4);
v_x_5292_ = v_body_5351_;
goto _start;
}
case 9:
{
uint8_t v___x_5353_; lean_object* v___x_5354_; lean_object* v___x_5355_; 
lean_dec_ref_known(v_x_5292_, 1);
v___x_5353_ = 0;
v___x_5354_ = lean_box(v___x_5353_);
v___x_5355_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5355_, 0, v___x_5354_);
return v___x_5355_;
}
case 10:
{
lean_object* v_expr_5356_; 
v_expr_5356_ = lean_ctor_get(v_x_5292_, 1);
lean_inc_ref(v_expr_5356_);
lean_dec_ref_known(v_x_5292_, 2);
v_x_5292_ = v_expr_5356_;
goto _start;
}
default: 
{
uint8_t v___x_5358_; lean_object* v___x_5359_; lean_object* v___x_5360_; 
lean_dec_ref(v_x_5292_);
v___x_5358_ = 2;
v___x_5359_ = lean_box(v___x_5358_);
v___x_5360_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5360_, 0, v___x_5359_);
return v___x_5360_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeQuick___boxed(lean_object* v_x_5361_, lean_object* v_a_5362_, lean_object* v_a_5363_, lean_object* v_a_5364_, lean_object* v_a_5365_, lean_object* v_a_5366_){
_start:
{
lean_object* v_res_5367_; 
v_res_5367_ = l_Lean_Meta_isTypeQuick(v_x_5361_, v_a_5362_, v_a_5363_, v_a_5364_, v_a_5365_);
lean_dec(v_a_5365_);
lean_dec_ref(v_a_5364_);
lean_dec(v_a_5363_);
lean_dec_ref(v_a_5362_);
return v_res_5367_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isType(lean_object* v_e_5368_, lean_object* v_a_5369_, lean_object* v_a_5370_, lean_object* v_a_5371_, lean_object* v_a_5372_){
_start:
{
lean_object* v___x_5374_; 
lean_inc_ref(v_e_5368_);
v___x_5374_ = l_Lean_Meta_isTypeQuick(v_e_5368_, v_a_5369_, v_a_5370_, v_a_5371_, v_a_5372_);
if (lean_obj_tag(v___x_5374_) == 0)
{
lean_object* v_a_5375_; lean_object* v___x_5377_; uint8_t v_isShared_5378_; uint8_t v_isSharedCheck_5424_; 
v_a_5375_ = lean_ctor_get(v___x_5374_, 0);
v_isSharedCheck_5424_ = !lean_is_exclusive(v___x_5374_);
if (v_isSharedCheck_5424_ == 0)
{
v___x_5377_ = v___x_5374_;
v_isShared_5378_ = v_isSharedCheck_5424_;
goto v_resetjp_5376_;
}
else
{
lean_inc(v_a_5375_);
lean_dec(v___x_5374_);
v___x_5377_ = lean_box(0);
v_isShared_5378_ = v_isSharedCheck_5424_;
goto v_resetjp_5376_;
}
v_resetjp_5376_:
{
uint8_t v___x_5379_; 
v___x_5379_ = lean_unbox(v_a_5375_);
lean_dec(v_a_5375_);
switch(v___x_5379_)
{
case 0:
{
uint8_t v___x_5380_; lean_object* v___x_5381_; lean_object* v___x_5383_; 
lean_dec_ref(v_e_5368_);
v___x_5380_ = 0;
v___x_5381_ = lean_box(v___x_5380_);
if (v_isShared_5378_ == 0)
{
lean_ctor_set(v___x_5377_, 0, v___x_5381_);
v___x_5383_ = v___x_5377_;
goto v_reusejp_5382_;
}
else
{
lean_object* v_reuseFailAlloc_5384_; 
v_reuseFailAlloc_5384_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5384_, 0, v___x_5381_);
v___x_5383_ = v_reuseFailAlloc_5384_;
goto v_reusejp_5382_;
}
v_reusejp_5382_:
{
return v___x_5383_;
}
}
case 1:
{
uint8_t v___x_5385_; lean_object* v___x_5386_; lean_object* v___x_5388_; 
lean_dec_ref(v_e_5368_);
v___x_5385_ = 1;
v___x_5386_ = lean_box(v___x_5385_);
if (v_isShared_5378_ == 0)
{
lean_ctor_set(v___x_5377_, 0, v___x_5386_);
v___x_5388_ = v___x_5377_;
goto v_reusejp_5387_;
}
else
{
lean_object* v_reuseFailAlloc_5389_; 
v_reuseFailAlloc_5389_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5389_, 0, v___x_5386_);
v___x_5388_ = v_reuseFailAlloc_5389_;
goto v_reusejp_5387_;
}
v_reusejp_5387_:
{
return v___x_5388_;
}
}
default: 
{
lean_object* v___x_5390_; 
lean_del_object(v___x_5377_);
lean_inc(v_a_5372_);
lean_inc_ref(v_a_5371_);
lean_inc(v_a_5370_);
lean_inc_ref(v_a_5369_);
v___x_5390_ = lean_infer_type(v_e_5368_, v_a_5369_, v_a_5370_, v_a_5371_, v_a_5372_);
if (lean_obj_tag(v___x_5390_) == 0)
{
lean_object* v_a_5391_; lean_object* v___x_5392_; 
v_a_5391_ = lean_ctor_get(v___x_5390_, 0);
lean_inc(v_a_5391_);
lean_dec_ref_known(v___x_5390_, 1);
v___x_5392_ = l_Lean_Meta_whnfD(v_a_5391_, v_a_5369_, v_a_5370_, v_a_5371_, v_a_5372_);
if (lean_obj_tag(v___x_5392_) == 0)
{
lean_object* v_a_5393_; lean_object* v___x_5395_; uint8_t v_isShared_5396_; uint8_t v_isSharedCheck_5407_; 
v_a_5393_ = lean_ctor_get(v___x_5392_, 0);
v_isSharedCheck_5407_ = !lean_is_exclusive(v___x_5392_);
if (v_isSharedCheck_5407_ == 0)
{
v___x_5395_ = v___x_5392_;
v_isShared_5396_ = v_isSharedCheck_5407_;
goto v_resetjp_5394_;
}
else
{
lean_inc(v_a_5393_);
lean_dec(v___x_5392_);
v___x_5395_ = lean_box(0);
v_isShared_5396_ = v_isSharedCheck_5407_;
goto v_resetjp_5394_;
}
v_resetjp_5394_:
{
if (lean_obj_tag(v_a_5393_) == 3)
{
uint8_t v___x_5397_; lean_object* v___x_5398_; lean_object* v___x_5400_; 
lean_dec_ref_known(v_a_5393_, 1);
v___x_5397_ = 1;
v___x_5398_ = lean_box(v___x_5397_);
if (v_isShared_5396_ == 0)
{
lean_ctor_set(v___x_5395_, 0, v___x_5398_);
v___x_5400_ = v___x_5395_;
goto v_reusejp_5399_;
}
else
{
lean_object* v_reuseFailAlloc_5401_; 
v_reuseFailAlloc_5401_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5401_, 0, v___x_5398_);
v___x_5400_ = v_reuseFailAlloc_5401_;
goto v_reusejp_5399_;
}
v_reusejp_5399_:
{
return v___x_5400_;
}
}
else
{
uint8_t v___x_5402_; lean_object* v___x_5403_; lean_object* v___x_5405_; 
lean_dec(v_a_5393_);
v___x_5402_ = 0;
v___x_5403_ = lean_box(v___x_5402_);
if (v_isShared_5396_ == 0)
{
lean_ctor_set(v___x_5395_, 0, v___x_5403_);
v___x_5405_ = v___x_5395_;
goto v_reusejp_5404_;
}
else
{
lean_object* v_reuseFailAlloc_5406_; 
v_reuseFailAlloc_5406_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5406_, 0, v___x_5403_);
v___x_5405_ = v_reuseFailAlloc_5406_;
goto v_reusejp_5404_;
}
v_reusejp_5404_:
{
return v___x_5405_;
}
}
}
}
else
{
lean_object* v_a_5408_; lean_object* v___x_5410_; uint8_t v_isShared_5411_; uint8_t v_isSharedCheck_5415_; 
v_a_5408_ = lean_ctor_get(v___x_5392_, 0);
v_isSharedCheck_5415_ = !lean_is_exclusive(v___x_5392_);
if (v_isSharedCheck_5415_ == 0)
{
v___x_5410_ = v___x_5392_;
v_isShared_5411_ = v_isSharedCheck_5415_;
goto v_resetjp_5409_;
}
else
{
lean_inc(v_a_5408_);
lean_dec(v___x_5392_);
v___x_5410_ = lean_box(0);
v_isShared_5411_ = v_isSharedCheck_5415_;
goto v_resetjp_5409_;
}
v_resetjp_5409_:
{
lean_object* v___x_5413_; 
if (v_isShared_5411_ == 0)
{
v___x_5413_ = v___x_5410_;
goto v_reusejp_5412_;
}
else
{
lean_object* v_reuseFailAlloc_5414_; 
v_reuseFailAlloc_5414_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5414_, 0, v_a_5408_);
v___x_5413_ = v_reuseFailAlloc_5414_;
goto v_reusejp_5412_;
}
v_reusejp_5412_:
{
return v___x_5413_;
}
}
}
}
else
{
lean_object* v_a_5416_; lean_object* v___x_5418_; uint8_t v_isShared_5419_; uint8_t v_isSharedCheck_5423_; 
v_a_5416_ = lean_ctor_get(v___x_5390_, 0);
v_isSharedCheck_5423_ = !lean_is_exclusive(v___x_5390_);
if (v_isSharedCheck_5423_ == 0)
{
v___x_5418_ = v___x_5390_;
v_isShared_5419_ = v_isSharedCheck_5423_;
goto v_resetjp_5417_;
}
else
{
lean_inc(v_a_5416_);
lean_dec(v___x_5390_);
v___x_5418_ = lean_box(0);
v_isShared_5419_ = v_isSharedCheck_5423_;
goto v_resetjp_5417_;
}
v_resetjp_5417_:
{
lean_object* v___x_5421_; 
if (v_isShared_5419_ == 0)
{
v___x_5421_ = v___x_5418_;
goto v_reusejp_5420_;
}
else
{
lean_object* v_reuseFailAlloc_5422_; 
v_reuseFailAlloc_5422_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5422_, 0, v_a_5416_);
v___x_5421_ = v_reuseFailAlloc_5422_;
goto v_reusejp_5420_;
}
v_reusejp_5420_:
{
return v___x_5421_;
}
}
}
}
}
}
}
else
{
lean_object* v_a_5425_; lean_object* v___x_5427_; uint8_t v_isShared_5428_; uint8_t v_isSharedCheck_5432_; 
lean_dec_ref(v_e_5368_);
v_a_5425_ = lean_ctor_get(v___x_5374_, 0);
v_isSharedCheck_5432_ = !lean_is_exclusive(v___x_5374_);
if (v_isSharedCheck_5432_ == 0)
{
v___x_5427_ = v___x_5374_;
v_isShared_5428_ = v_isSharedCheck_5432_;
goto v_resetjp_5426_;
}
else
{
lean_inc(v_a_5425_);
lean_dec(v___x_5374_);
v___x_5427_ = lean_box(0);
v_isShared_5428_ = v_isSharedCheck_5432_;
goto v_resetjp_5426_;
}
v_resetjp_5426_:
{
lean_object* v___x_5430_; 
if (v_isShared_5428_ == 0)
{
v___x_5430_ = v___x_5427_;
goto v_reusejp_5429_;
}
else
{
lean_object* v_reuseFailAlloc_5431_; 
v_reuseFailAlloc_5431_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5431_, 0, v_a_5425_);
v___x_5430_ = v_reuseFailAlloc_5431_;
goto v_reusejp_5429_;
}
v_reusejp_5429_:
{
return v___x_5430_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isType___boxed(lean_object* v_e_5433_, lean_object* v_a_5434_, lean_object* v_a_5435_, lean_object* v_a_5436_, lean_object* v_a_5437_, lean_object* v_a_5438_){
_start:
{
lean_object* v_res_5439_; 
v_res_5439_ = l_Lean_Meta_isType(v_e_5433_, v_a_5434_, v_a_5435_, v_a_5436_, v_a_5437_);
lean_dec(v_a_5437_);
lean_dec_ref(v_a_5436_);
lean_dec(v_a_5435_);
lean_dec_ref(v_a_5434_);
return v_res_5439_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevelQuick(lean_object* v_x_5440_){
_start:
{
switch(lean_obj_tag(v_x_5440_))
{
case 7:
{
lean_object* v_body_5441_; 
v_body_5441_ = lean_ctor_get(v_x_5440_, 2);
v_x_5440_ = v_body_5441_;
goto _start;
}
case 3:
{
lean_object* v_u_5443_; lean_object* v___x_5444_; 
v_u_5443_ = lean_ctor_get(v_x_5440_, 0);
lean_inc(v_u_5443_);
v___x_5444_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_5444_, 0, v_u_5443_);
return v___x_5444_;
}
default: 
{
lean_object* v___x_5445_; 
v___x_5445_ = lean_box(0);
return v___x_5445_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevelQuick___boxed(lean_object* v_x_5446_){
_start:
{
lean_object* v_res_5447_; 
v_res_5447_ = l_Lean_Meta_typeFormerTypeLevelQuick(v_x_5446_);
lean_dec_ref(v_x_5446_);
return v_res_5447_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0___boxed(lean_object* v_xs_5448_, lean_object* v_body_5449_, lean_object* v_x_5450_, lean_object* v___y_5451_, lean_object* v___y_5452_, lean_object* v___y_5453_, lean_object* v___y_5454_, lean_object* v___y_5455_){
_start:
{
lean_object* v_res_5456_; 
v_res_5456_ = l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0(v_xs_5448_, v_body_5449_, v_x_5450_, v___y_5451_, v___y_5452_, v___y_5453_, v___y_5454_);
lean_dec(v___y_5454_);
lean_dec_ref(v___y_5453_);
lean_dec(v___y_5452_);
lean_dec_ref(v___y_5451_);
return v_res_5456_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go(lean_object* v_type_5459_, lean_object* v_xs_5460_, lean_object* v_a_5461_, lean_object* v_a_5462_, lean_object* v_a_5463_, lean_object* v_a_5464_){
_start:
{
lean_object* v_l_5467_; 
switch(lean_obj_tag(v_type_5459_))
{
case 3:
{
lean_object* v_u_5470_; 
lean_dec_ref(v_xs_5460_);
v_u_5470_ = lean_ctor_get(v_type_5459_, 0);
lean_inc(v_u_5470_);
lean_dec_ref_known(v_type_5459_, 1);
v_l_5467_ = v_u_5470_;
goto v___jp_5466_;
}
case 7:
{
lean_object* v_binderName_5471_; lean_object* v_binderType_5472_; lean_object* v_body_5473_; uint8_t v_binderInfo_5474_; lean_object* v___f_5475_; lean_object* v___x_5476_; lean_object* v___x_5477_; 
v_binderName_5471_ = lean_ctor_get(v_type_5459_, 0);
lean_inc(v_binderName_5471_);
v_binderType_5472_ = lean_ctor_get(v_type_5459_, 1);
lean_inc_ref(v_binderType_5472_);
v_body_5473_ = lean_ctor_get(v_type_5459_, 2);
lean_inc_ref(v_body_5473_);
v_binderInfo_5474_ = lean_ctor_get_uint8(v_type_5459_, sizeof(void*)*3 + 8);
lean_dec_ref_known(v_type_5459_, 3);
lean_inc_ref(v_xs_5460_);
v___f_5475_ = lean_alloc_closure((void*)(l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0___boxed), 8, 2);
lean_closure_set(v___f_5475_, 0, v_xs_5460_);
lean_closure_set(v___f_5475_, 1, v_body_5473_);
v___x_5476_ = lean_expr_instantiate_rev(v_binderType_5472_, v_xs_5460_);
lean_dec_ref(v_xs_5460_);
lean_dec_ref(v_binderType_5472_);
v___x_5477_ = l_Lean_Meta_withLocalDeclNoLocalInstanceUpdate___redArg(v_binderName_5471_, v_binderInfo_5474_, v___x_5476_, v___f_5475_, v_a_5461_, v_a_5462_, v_a_5463_, v_a_5464_);
return v___x_5477_;
}
default: 
{
lean_object* v___x_5478_; lean_object* v___x_5479_; 
v___x_5478_ = lean_expr_instantiate_rev(v_type_5459_, v_xs_5460_);
lean_dec_ref(v_xs_5460_);
lean_dec_ref(v_type_5459_);
v___x_5479_ = l_Lean_Meta_whnfD(v___x_5478_, v_a_5461_, v_a_5462_, v_a_5463_, v_a_5464_);
if (lean_obj_tag(v___x_5479_) == 0)
{
lean_object* v_a_5480_; lean_object* v___x_5482_; uint8_t v_isShared_5483_; uint8_t v_isSharedCheck_5491_; 
v_a_5480_ = lean_ctor_get(v___x_5479_, 0);
v_isSharedCheck_5491_ = !lean_is_exclusive(v___x_5479_);
if (v_isSharedCheck_5491_ == 0)
{
v___x_5482_ = v___x_5479_;
v_isShared_5483_ = v_isSharedCheck_5491_;
goto v_resetjp_5481_;
}
else
{
lean_inc(v_a_5480_);
lean_dec(v___x_5479_);
v___x_5482_ = lean_box(0);
v_isShared_5483_ = v_isSharedCheck_5491_;
goto v_resetjp_5481_;
}
v_resetjp_5481_:
{
switch(lean_obj_tag(v_a_5480_))
{
case 3:
{
lean_object* v_u_5484_; 
lean_del_object(v___x_5482_);
v_u_5484_ = lean_ctor_get(v_a_5480_, 0);
lean_inc(v_u_5484_);
lean_dec_ref_known(v_a_5480_, 1);
v_l_5467_ = v_u_5484_;
goto v___jp_5466_;
}
case 7:
{
lean_object* v___x_5485_; 
lean_del_object(v___x_5482_);
v___x_5485_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___closed__0));
v_type_5459_ = v_a_5480_;
v_xs_5460_ = v___x_5485_;
goto _start;
}
default: 
{
lean_object* v___x_5487_; lean_object* v___x_5489_; 
lean_dec(v_a_5480_);
v___x_5487_ = lean_box(0);
if (v_isShared_5483_ == 0)
{
lean_ctor_set(v___x_5482_, 0, v___x_5487_);
v___x_5489_ = v___x_5482_;
goto v_reusejp_5488_;
}
else
{
lean_object* v_reuseFailAlloc_5490_; 
v_reuseFailAlloc_5490_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5490_, 0, v___x_5487_);
v___x_5489_ = v_reuseFailAlloc_5490_;
goto v_reusejp_5488_;
}
v_reusejp_5488_:
{
return v___x_5489_;
}
}
}
}
}
else
{
lean_object* v_a_5492_; lean_object* v___x_5494_; uint8_t v_isShared_5495_; uint8_t v_isSharedCheck_5499_; 
v_a_5492_ = lean_ctor_get(v___x_5479_, 0);
v_isSharedCheck_5499_ = !lean_is_exclusive(v___x_5479_);
if (v_isSharedCheck_5499_ == 0)
{
v___x_5494_ = v___x_5479_;
v_isShared_5495_ = v_isSharedCheck_5499_;
goto v_resetjp_5493_;
}
else
{
lean_inc(v_a_5492_);
lean_dec(v___x_5479_);
v___x_5494_ = lean_box(0);
v_isShared_5495_ = v_isSharedCheck_5499_;
goto v_resetjp_5493_;
}
v_resetjp_5493_:
{
lean_object* v___x_5497_; 
if (v_isShared_5495_ == 0)
{
v___x_5497_ = v___x_5494_;
goto v_reusejp_5496_;
}
else
{
lean_object* v_reuseFailAlloc_5498_; 
v_reuseFailAlloc_5498_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5498_, 0, v_a_5492_);
v___x_5497_ = v_reuseFailAlloc_5498_;
goto v_reusejp_5496_;
}
v_reusejp_5496_:
{
return v___x_5497_;
}
}
}
}
}
v___jp_5466_:
{
lean_object* v___x_5468_; lean_object* v___x_5469_; 
v___x_5468_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_5468_, 0, v_l_5467_);
v___x_5469_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5469_, 0, v___x_5468_);
return v___x_5469_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___lam__0(lean_object* v_xs_5500_, lean_object* v_body_5501_, lean_object* v_x_5502_, lean_object* v___y_5503_, lean_object* v___y_5504_, lean_object* v___y_5505_, lean_object* v___y_5506_){
_start:
{
lean_object* v___x_5508_; lean_object* v___x_5509_; 
v___x_5508_ = lean_array_push(v_xs_5500_, v_x_5502_);
v___x_5509_ = l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go(v_body_5501_, v___x_5508_, v___y_5503_, v___y_5504_, v___y_5505_, v___y_5506_);
return v___x_5509_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___boxed(lean_object* v_type_5510_, lean_object* v_xs_5511_, lean_object* v_a_5512_, lean_object* v_a_5513_, lean_object* v_a_5514_, lean_object* v_a_5515_, lean_object* v_a_5516_){
_start:
{
lean_object* v_res_5517_; 
v_res_5517_ = l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go(v_type_5510_, v_xs_5511_, v_a_5512_, v_a_5513_, v_a_5514_, v_a_5515_);
lean_dec(v_a_5515_);
lean_dec_ref(v_a_5514_);
lean_dec(v_a_5513_);
lean_dec_ref(v_a_5512_);
return v_res_5517_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___lam__0(lean_object* v_a_5518_, lean_object* v_cache_5519_, lean_object* v_a_x3f_5520_){
_start:
{
lean_object* v___x_5522_; lean_object* v_mctx_5523_; lean_object* v_zetaDeltaFVarIds_5524_; lean_object* v_postponed_5525_; lean_object* v_diag_5526_; lean_object* v___x_5528_; uint8_t v_isShared_5529_; uint8_t v_isSharedCheck_5536_; 
v___x_5522_ = lean_st_ref_take(v_a_5518_);
v_mctx_5523_ = lean_ctor_get(v___x_5522_, 0);
v_zetaDeltaFVarIds_5524_ = lean_ctor_get(v___x_5522_, 2);
v_postponed_5525_ = lean_ctor_get(v___x_5522_, 3);
v_diag_5526_ = lean_ctor_get(v___x_5522_, 4);
v_isSharedCheck_5536_ = !lean_is_exclusive(v___x_5522_);
if (v_isSharedCheck_5536_ == 0)
{
lean_object* v_unused_5537_; 
v_unused_5537_ = lean_ctor_get(v___x_5522_, 1);
lean_dec(v_unused_5537_);
v___x_5528_ = v___x_5522_;
v_isShared_5529_ = v_isSharedCheck_5536_;
goto v_resetjp_5527_;
}
else
{
lean_inc(v_diag_5526_);
lean_inc(v_postponed_5525_);
lean_inc(v_zetaDeltaFVarIds_5524_);
lean_inc(v_mctx_5523_);
lean_dec(v___x_5522_);
v___x_5528_ = lean_box(0);
v_isShared_5529_ = v_isSharedCheck_5536_;
goto v_resetjp_5527_;
}
v_resetjp_5527_:
{
lean_object* v___x_5530_; lean_object* v___x_5532_; 
v___x_5530_ = lean_box(0);
if (v_isShared_5529_ == 0)
{
lean_ctor_set(v___x_5528_, 1, v_cache_5519_);
v___x_5532_ = v___x_5528_;
goto v_reusejp_5531_;
}
else
{
lean_object* v_reuseFailAlloc_5535_; 
v_reuseFailAlloc_5535_ = lean_alloc_ctor(0, 5, 0);
lean_ctor_set(v_reuseFailAlloc_5535_, 0, v_mctx_5523_);
lean_ctor_set(v_reuseFailAlloc_5535_, 1, v_cache_5519_);
lean_ctor_set(v_reuseFailAlloc_5535_, 2, v_zetaDeltaFVarIds_5524_);
lean_ctor_set(v_reuseFailAlloc_5535_, 3, v_postponed_5525_);
lean_ctor_set(v_reuseFailAlloc_5535_, 4, v_diag_5526_);
v___x_5532_ = v_reuseFailAlloc_5535_;
goto v_reusejp_5531_;
}
v_reusejp_5531_:
{
lean_object* v___x_5533_; lean_object* v___x_5534_; 
v___x_5533_ = lean_st_ref_put(v_a_5518_, v___x_5532_);
v___x_5534_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5534_, 0, v___x_5530_);
return v___x_5534_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___lam__0___boxed(lean_object* v_a_5538_, lean_object* v_cache_5539_, lean_object* v_a_x3f_5540_, lean_object* v___y_5541_){
_start:
{
lean_object* v_res_5542_; 
v_res_5542_ = l_Lean_Meta_typeFormerTypeLevel___lam__0(v_a_5538_, v_cache_5539_, v_a_x3f_5540_);
lean_dec(v_a_x3f_5540_);
lean_dec(v_a_5538_);
return v_res_5542_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel(lean_object* v_type_5543_, lean_object* v_a_5544_, lean_object* v_a_5545_, lean_object* v_a_5546_, lean_object* v_a_5547_){
_start:
{
lean_object* v___x_5549_; 
v___x_5549_ = l_Lean_Meta_typeFormerTypeLevelQuick(v_type_5543_);
if (lean_obj_tag(v___x_5549_) == 0)
{
lean_object* v___x_5550_; lean_object* v___x_5551_; lean_object* v_cache_5552_; lean_object* v___x_5553_; 
v___x_5550_ = ((lean_object*)(l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go___closed__0));
v___x_5551_ = lean_st_ref_get(v_a_5545_);
v_cache_5552_ = lean_ctor_get(v___x_5551_, 1);
lean_inc_ref(v_cache_5552_);
lean_dec(v___x_5551_);
v___x_5553_ = l___private_Lean_Meta_InferType_0__Lean_Meta_typeFormerTypeLevel_go(v_type_5543_, v___x_5550_, v_a_5544_, v_a_5545_, v_a_5546_, v_a_5547_);
if (lean_obj_tag(v___x_5553_) == 0)
{
lean_object* v_a_5554_; lean_object* v___x_5556_; uint8_t v_isShared_5557_; uint8_t v_isSharedCheck_5570_; 
v_a_5554_ = lean_ctor_get(v___x_5553_, 0);
v_isSharedCheck_5570_ = !lean_is_exclusive(v___x_5553_);
if (v_isSharedCheck_5570_ == 0)
{
v___x_5556_ = v___x_5553_;
v_isShared_5557_ = v_isSharedCheck_5570_;
goto v_resetjp_5555_;
}
else
{
lean_inc(v_a_5554_);
lean_dec(v___x_5553_);
v___x_5556_ = lean_box(0);
v_isShared_5557_ = v_isSharedCheck_5570_;
goto v_resetjp_5555_;
}
v_resetjp_5555_:
{
lean_object* v___x_5559_; 
lean_inc(v_a_5554_);
if (v_isShared_5557_ == 0)
{
lean_ctor_set_tag(v___x_5556_, 1);
v___x_5559_ = v___x_5556_;
goto v_reusejp_5558_;
}
else
{
lean_object* v_reuseFailAlloc_5569_; 
v_reuseFailAlloc_5569_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5569_, 0, v_a_5554_);
v___x_5559_ = v_reuseFailAlloc_5569_;
goto v_reusejp_5558_;
}
v_reusejp_5558_:
{
lean_object* v___x_5560_; lean_object* v___x_5562_; uint8_t v_isShared_5563_; uint8_t v_isSharedCheck_5567_; 
v___x_5560_ = l_Lean_Meta_typeFormerTypeLevel___lam__0(v_a_5545_, v_cache_5552_, v___x_5559_);
lean_dec_ref(v___x_5559_);
v_isSharedCheck_5567_ = !lean_is_exclusive(v___x_5560_);
if (v_isSharedCheck_5567_ == 0)
{
lean_object* v_unused_5568_; 
v_unused_5568_ = lean_ctor_get(v___x_5560_, 0);
lean_dec(v_unused_5568_);
v___x_5562_ = v___x_5560_;
v_isShared_5563_ = v_isSharedCheck_5567_;
goto v_resetjp_5561_;
}
else
{
lean_dec(v___x_5560_);
v___x_5562_ = lean_box(0);
v_isShared_5563_ = v_isSharedCheck_5567_;
goto v_resetjp_5561_;
}
v_resetjp_5561_:
{
lean_object* v___x_5565_; 
if (v_isShared_5563_ == 0)
{
lean_ctor_set(v___x_5562_, 0, v_a_5554_);
v___x_5565_ = v___x_5562_;
goto v_reusejp_5564_;
}
else
{
lean_object* v_reuseFailAlloc_5566_; 
v_reuseFailAlloc_5566_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5566_, 0, v_a_5554_);
v___x_5565_ = v_reuseFailAlloc_5566_;
goto v_reusejp_5564_;
}
v_reusejp_5564_:
{
return v___x_5565_;
}
}
}
}
}
else
{
lean_object* v_a_5571_; lean_object* v___x_5572_; lean_object* v___x_5573_; lean_object* v___x_5575_; uint8_t v_isShared_5576_; uint8_t v_isSharedCheck_5580_; 
v_a_5571_ = lean_ctor_get(v___x_5553_, 0);
lean_inc(v_a_5571_);
lean_dec_ref_known(v___x_5553_, 1);
v___x_5572_ = lean_box(0);
v___x_5573_ = l_Lean_Meta_typeFormerTypeLevel___lam__0(v_a_5545_, v_cache_5552_, v___x_5572_);
v_isSharedCheck_5580_ = !lean_is_exclusive(v___x_5573_);
if (v_isSharedCheck_5580_ == 0)
{
lean_object* v_unused_5581_; 
v_unused_5581_ = lean_ctor_get(v___x_5573_, 0);
lean_dec(v_unused_5581_);
v___x_5575_ = v___x_5573_;
v_isShared_5576_ = v_isSharedCheck_5580_;
goto v_resetjp_5574_;
}
else
{
lean_dec(v___x_5573_);
v___x_5575_ = lean_box(0);
v_isShared_5576_ = v_isSharedCheck_5580_;
goto v_resetjp_5574_;
}
v_resetjp_5574_:
{
lean_object* v___x_5578_; 
if (v_isShared_5576_ == 0)
{
lean_ctor_set_tag(v___x_5575_, 1);
lean_ctor_set(v___x_5575_, 0, v_a_5571_);
v___x_5578_ = v___x_5575_;
goto v_reusejp_5577_;
}
else
{
lean_object* v_reuseFailAlloc_5579_; 
v_reuseFailAlloc_5579_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5579_, 0, v_a_5571_);
v___x_5578_ = v_reuseFailAlloc_5579_;
goto v_reusejp_5577_;
}
v_reusejp_5577_:
{
return v___x_5578_;
}
}
}
}
else
{
lean_object* v___x_5582_; 
lean_dec_ref(v_type_5543_);
v___x_5582_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5582_, 0, v___x_5549_);
return v___x_5582_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_typeFormerTypeLevel___boxed(lean_object* v_type_5583_, lean_object* v_a_5584_, lean_object* v_a_5585_, lean_object* v_a_5586_, lean_object* v_a_5587_, lean_object* v_a_5588_){
_start:
{
lean_object* v_res_5589_; 
v_res_5589_ = l_Lean_Meta_typeFormerTypeLevel(v_type_5583_, v_a_5584_, v_a_5585_, v_a_5586_, v_a_5587_);
lean_dec(v_a_5587_);
lean_dec_ref(v_a_5586_);
lean_dec(v_a_5585_);
lean_dec_ref(v_a_5584_);
return v_res_5589_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormerType(lean_object* v_type_5590_, lean_object* v_a_5591_, lean_object* v_a_5592_, lean_object* v_a_5593_, lean_object* v_a_5594_){
_start:
{
lean_object* v___x_5596_; 
v___x_5596_ = l_Lean_Meta_typeFormerTypeLevel(v_type_5590_, v_a_5591_, v_a_5592_, v_a_5593_, v_a_5594_);
if (lean_obj_tag(v___x_5596_) == 0)
{
lean_object* v_a_5597_; lean_object* v___x_5599_; uint8_t v_isShared_5600_; uint8_t v_isSharedCheck_5611_; 
v_a_5597_ = lean_ctor_get(v___x_5596_, 0);
v_isSharedCheck_5611_ = !lean_is_exclusive(v___x_5596_);
if (v_isSharedCheck_5611_ == 0)
{
v___x_5599_ = v___x_5596_;
v_isShared_5600_ = v_isSharedCheck_5611_;
goto v_resetjp_5598_;
}
else
{
lean_inc(v_a_5597_);
lean_dec(v___x_5596_);
v___x_5599_ = lean_box(0);
v_isShared_5600_ = v_isSharedCheck_5611_;
goto v_resetjp_5598_;
}
v_resetjp_5598_:
{
if (lean_obj_tag(v_a_5597_) == 0)
{
uint8_t v___x_5601_; lean_object* v___x_5602_; lean_object* v___x_5604_; 
v___x_5601_ = 0;
v___x_5602_ = lean_box(v___x_5601_);
if (v_isShared_5600_ == 0)
{
lean_ctor_set(v___x_5599_, 0, v___x_5602_);
v___x_5604_ = v___x_5599_;
goto v_reusejp_5603_;
}
else
{
lean_object* v_reuseFailAlloc_5605_; 
v_reuseFailAlloc_5605_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5605_, 0, v___x_5602_);
v___x_5604_ = v_reuseFailAlloc_5605_;
goto v_reusejp_5603_;
}
v_reusejp_5603_:
{
return v___x_5604_;
}
}
else
{
uint8_t v___x_5606_; lean_object* v___x_5607_; lean_object* v___x_5609_; 
lean_dec_ref_known(v_a_5597_, 1);
v___x_5606_ = 1;
v___x_5607_ = lean_box(v___x_5606_);
if (v_isShared_5600_ == 0)
{
lean_ctor_set(v___x_5599_, 0, v___x_5607_);
v___x_5609_ = v___x_5599_;
goto v_reusejp_5608_;
}
else
{
lean_object* v_reuseFailAlloc_5610_; 
v_reuseFailAlloc_5610_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5610_, 0, v___x_5607_);
v___x_5609_ = v_reuseFailAlloc_5610_;
goto v_reusejp_5608_;
}
v_reusejp_5608_:
{
return v___x_5609_;
}
}
}
}
else
{
lean_object* v_a_5612_; lean_object* v___x_5614_; uint8_t v_isShared_5615_; uint8_t v_isSharedCheck_5619_; 
v_a_5612_ = lean_ctor_get(v___x_5596_, 0);
v_isSharedCheck_5619_ = !lean_is_exclusive(v___x_5596_);
if (v_isSharedCheck_5619_ == 0)
{
v___x_5614_ = v___x_5596_;
v_isShared_5615_ = v_isSharedCheck_5619_;
goto v_resetjp_5613_;
}
else
{
lean_inc(v_a_5612_);
lean_dec(v___x_5596_);
v___x_5614_ = lean_box(0);
v_isShared_5615_ = v_isSharedCheck_5619_;
goto v_resetjp_5613_;
}
v_resetjp_5613_:
{
lean_object* v___x_5617_; 
if (v_isShared_5615_ == 0)
{
v___x_5617_ = v___x_5614_;
goto v_reusejp_5616_;
}
else
{
lean_object* v_reuseFailAlloc_5618_; 
v_reuseFailAlloc_5618_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5618_, 0, v_a_5612_);
v___x_5617_ = v_reuseFailAlloc_5618_;
goto v_reusejp_5616_;
}
v_reusejp_5616_:
{
return v___x_5617_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormerType___boxed(lean_object* v_type_5620_, lean_object* v_a_5621_, lean_object* v_a_5622_, lean_object* v_a_5623_, lean_object* v_a_5624_, lean_object* v_a_5625_){
_start:
{
lean_object* v_res_5626_; 
v_res_5626_ = l_Lean_Meta_isTypeFormerType(v_type_5620_, v_a_5621_, v_a_5622_, v_a_5623_, v_a_5624_);
lean_dec(v_a_5624_);
lean_dec_ref(v_a_5623_);
lean_dec(v_a_5622_);
lean_dec_ref(v_a_5621_);
return v_res_5626_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isPropFormerType(lean_object* v_type_5627_, lean_object* v_a_5628_, lean_object* v_a_5629_, lean_object* v_a_5630_, lean_object* v_a_5631_){
_start:
{
lean_object* v___x_5633_; 
v___x_5633_ = l_Lean_Meta_typeFormerTypeLevel(v_type_5627_, v_a_5628_, v_a_5629_, v_a_5630_, v_a_5631_);
if (lean_obj_tag(v___x_5633_) == 0)
{
lean_object* v_a_5634_; lean_object* v___x_5636_; uint8_t v_isShared_5637_; uint8_t v_isSharedCheck_5649_; 
v_a_5634_ = lean_ctor_get(v___x_5633_, 0);
v_isSharedCheck_5649_ = !lean_is_exclusive(v___x_5633_);
if (v_isSharedCheck_5649_ == 0)
{
v___x_5636_ = v___x_5633_;
v_isShared_5637_ = v_isSharedCheck_5649_;
goto v_resetjp_5635_;
}
else
{
lean_inc(v_a_5634_);
lean_dec(v___x_5633_);
v___x_5636_ = lean_box(0);
v_isShared_5637_ = v_isSharedCheck_5649_;
goto v_resetjp_5635_;
}
v_resetjp_5635_:
{
if (lean_obj_tag(v_a_5634_) == 1)
{
lean_object* v_val_5638_; uint8_t v___x_5639_; lean_object* v___x_5640_; lean_object* v___x_5642_; 
v_val_5638_ = lean_ctor_get(v_a_5634_, 0);
lean_inc(v_val_5638_);
lean_dec_ref_known(v_a_5634_, 1);
v___x_5639_ = l_Lean_Level_isAlwaysZero(v_val_5638_);
lean_dec(v_val_5638_);
v___x_5640_ = lean_box(v___x_5639_);
if (v_isShared_5637_ == 0)
{
lean_ctor_set(v___x_5636_, 0, v___x_5640_);
v___x_5642_ = v___x_5636_;
goto v_reusejp_5641_;
}
else
{
lean_object* v_reuseFailAlloc_5643_; 
v_reuseFailAlloc_5643_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5643_, 0, v___x_5640_);
v___x_5642_ = v_reuseFailAlloc_5643_;
goto v_reusejp_5641_;
}
v_reusejp_5641_:
{
return v___x_5642_;
}
}
else
{
uint8_t v___x_5644_; lean_object* v___x_5645_; lean_object* v___x_5647_; 
lean_dec(v_a_5634_);
v___x_5644_ = 0;
v___x_5645_ = lean_box(v___x_5644_);
if (v_isShared_5637_ == 0)
{
lean_ctor_set(v___x_5636_, 0, v___x_5645_);
v___x_5647_ = v___x_5636_;
goto v_reusejp_5646_;
}
else
{
lean_object* v_reuseFailAlloc_5648_; 
v_reuseFailAlloc_5648_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5648_, 0, v___x_5645_);
v___x_5647_ = v_reuseFailAlloc_5648_;
goto v_reusejp_5646_;
}
v_reusejp_5646_:
{
return v___x_5647_;
}
}
}
}
else
{
lean_object* v_a_5650_; lean_object* v___x_5652_; uint8_t v_isShared_5653_; uint8_t v_isSharedCheck_5657_; 
v_a_5650_ = lean_ctor_get(v___x_5633_, 0);
v_isSharedCheck_5657_ = !lean_is_exclusive(v___x_5633_);
if (v_isSharedCheck_5657_ == 0)
{
v___x_5652_ = v___x_5633_;
v_isShared_5653_ = v_isSharedCheck_5657_;
goto v_resetjp_5651_;
}
else
{
lean_inc(v_a_5650_);
lean_dec(v___x_5633_);
v___x_5652_ = lean_box(0);
v_isShared_5653_ = v_isSharedCheck_5657_;
goto v_resetjp_5651_;
}
v_resetjp_5651_:
{
lean_object* v___x_5655_; 
if (v_isShared_5653_ == 0)
{
v___x_5655_ = v___x_5652_;
goto v_reusejp_5654_;
}
else
{
lean_object* v_reuseFailAlloc_5656_; 
v_reuseFailAlloc_5656_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5656_, 0, v_a_5650_);
v___x_5655_ = v_reuseFailAlloc_5656_;
goto v_reusejp_5654_;
}
v_reusejp_5654_:
{
return v___x_5655_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isPropFormerType___boxed(lean_object* v_type_5658_, lean_object* v_a_5659_, lean_object* v_a_5660_, lean_object* v_a_5661_, lean_object* v_a_5662_, lean_object* v_a_5663_){
_start:
{
lean_object* v_res_5664_; 
v_res_5664_ = l_Lean_Meta_isPropFormerType(v_type_5658_, v_a_5659_, v_a_5660_, v_a_5661_, v_a_5662_);
lean_dec(v_a_5662_);
lean_dec_ref(v_a_5661_);
lean_dec(v_a_5660_);
lean_dec_ref(v_a_5659_);
return v_res_5664_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormer(lean_object* v_e_5665_, lean_object* v_a_5666_, lean_object* v_a_5667_, lean_object* v_a_5668_, lean_object* v_a_5669_){
_start:
{
lean_object* v___x_5671_; 
lean_inc(v_a_5669_);
lean_inc_ref(v_a_5668_);
lean_inc(v_a_5667_);
lean_inc_ref(v_a_5666_);
v___x_5671_ = lean_infer_type(v_e_5665_, v_a_5666_, v_a_5667_, v_a_5668_, v_a_5669_);
if (lean_obj_tag(v___x_5671_) == 0)
{
lean_object* v_a_5672_; lean_object* v___x_5673_; 
v_a_5672_ = lean_ctor_get(v___x_5671_, 0);
lean_inc(v_a_5672_);
lean_dec_ref_known(v___x_5671_, 1);
v___x_5673_ = l_Lean_Meta_isTypeFormerType(v_a_5672_, v_a_5666_, v_a_5667_, v_a_5668_, v_a_5669_);
return v___x_5673_;
}
else
{
lean_object* v_a_5674_; lean_object* v___x_5676_; uint8_t v_isShared_5677_; uint8_t v_isSharedCheck_5681_; 
v_a_5674_ = lean_ctor_get(v___x_5671_, 0);
v_isSharedCheck_5681_ = !lean_is_exclusive(v___x_5671_);
if (v_isSharedCheck_5681_ == 0)
{
v___x_5676_ = v___x_5671_;
v_isShared_5677_ = v_isSharedCheck_5681_;
goto v_resetjp_5675_;
}
else
{
lean_inc(v_a_5674_);
lean_dec(v___x_5671_);
v___x_5676_ = lean_box(0);
v_isShared_5677_ = v_isSharedCheck_5681_;
goto v_resetjp_5675_;
}
v_resetjp_5675_:
{
lean_object* v___x_5679_; 
if (v_isShared_5677_ == 0)
{
v___x_5679_ = v___x_5676_;
goto v_reusejp_5678_;
}
else
{
lean_object* v_reuseFailAlloc_5680_; 
v_reuseFailAlloc_5680_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5680_, 0, v_a_5674_);
v___x_5679_ = v_reuseFailAlloc_5680_;
goto v_reusejp_5678_;
}
v_reusejp_5678_:
{
return v___x_5679_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_isTypeFormer___boxed(lean_object* v_e_5682_, lean_object* v_a_5683_, lean_object* v_a_5684_, lean_object* v_a_5685_, lean_object* v_a_5686_, lean_object* v_a_5687_){
_start:
{
lean_object* v_res_5688_; 
v_res_5688_ = l_Lean_Meta_isTypeFormer(v_e_5682_, v_a_5683_, v_a_5684_, v_a_5685_, v_a_5686_);
lean_dec(v_a_5686_);
lean_dec_ref(v_a_5685_);
lean_dec(v_a_5684_);
lean_dec_ref(v_a_5683_);
return v_res_5688_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg(lean_object* v_type_5689_, lean_object* v_maxFVars_x3f_5690_, lean_object* v_k_5691_, uint8_t v_cleanupAnnotations_5692_, uint8_t v_whnfType_5693_, lean_object* v___y_5694_, lean_object* v___y_5695_, lean_object* v___y_5696_, lean_object* v___y_5697_){
_start:
{
lean_object* v___f_5699_; lean_object* v___x_5700_; 
v___f_5699_ = lean_alloc_closure((void*)(l_Lean_Meta_forallTelescope___at___00__private_Lean_Meta_InferType_0__Lean_Meta_inferForallType_spec__1___redArg___lam__0___boxed), 8, 1);
lean_closure_set(v___f_5699_, 0, v_k_5691_);
v___x_5700_ = l___private_Lean_Meta_Basic_0__Lean_Meta_forallTelescopeReducingAux(lean_box(0), v_type_5689_, v_maxFVars_x3f_5690_, v___f_5699_, v_cleanupAnnotations_5692_, v_whnfType_5693_, v___y_5694_, v___y_5695_, v___y_5696_, v___y_5697_);
if (lean_obj_tag(v___x_5700_) == 0)
{
lean_object* v_a_5701_; lean_object* v___x_5703_; uint8_t v_isShared_5704_; uint8_t v_isSharedCheck_5708_; 
v_a_5701_ = lean_ctor_get(v___x_5700_, 0);
v_isSharedCheck_5708_ = !lean_is_exclusive(v___x_5700_);
if (v_isSharedCheck_5708_ == 0)
{
v___x_5703_ = v___x_5700_;
v_isShared_5704_ = v_isSharedCheck_5708_;
goto v_resetjp_5702_;
}
else
{
lean_inc(v_a_5701_);
lean_dec(v___x_5700_);
v___x_5703_ = lean_box(0);
v_isShared_5704_ = v_isSharedCheck_5708_;
goto v_resetjp_5702_;
}
v_resetjp_5702_:
{
lean_object* v___x_5706_; 
if (v_isShared_5704_ == 0)
{
v___x_5706_ = v___x_5703_;
goto v_reusejp_5705_;
}
else
{
lean_object* v_reuseFailAlloc_5707_; 
v_reuseFailAlloc_5707_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5707_, 0, v_a_5701_);
v___x_5706_ = v_reuseFailAlloc_5707_;
goto v_reusejp_5705_;
}
v_reusejp_5705_:
{
return v___x_5706_;
}
}
}
else
{
lean_object* v_a_5709_; lean_object* v___x_5711_; uint8_t v_isShared_5712_; uint8_t v_isSharedCheck_5716_; 
v_a_5709_ = lean_ctor_get(v___x_5700_, 0);
v_isSharedCheck_5716_ = !lean_is_exclusive(v___x_5700_);
if (v_isSharedCheck_5716_ == 0)
{
v___x_5711_ = v___x_5700_;
v_isShared_5712_ = v_isSharedCheck_5716_;
goto v_resetjp_5710_;
}
else
{
lean_inc(v_a_5709_);
lean_dec(v___x_5700_);
v___x_5711_ = lean_box(0);
v_isShared_5712_ = v_isSharedCheck_5716_;
goto v_resetjp_5710_;
}
v_resetjp_5710_:
{
lean_object* v___x_5714_; 
if (v_isShared_5712_ == 0)
{
v___x_5714_ = v___x_5711_;
goto v_reusejp_5713_;
}
else
{
lean_object* v_reuseFailAlloc_5715_; 
v_reuseFailAlloc_5715_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5715_, 0, v_a_5709_);
v___x_5714_ = v_reuseFailAlloc_5715_;
goto v_reusejp_5713_;
}
v_reusejp_5713_:
{
return v___x_5714_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg___boxed(lean_object* v_type_5717_, lean_object* v_maxFVars_x3f_5718_, lean_object* v_k_5719_, lean_object* v_cleanupAnnotations_5720_, lean_object* v_whnfType_5721_, lean_object* v___y_5722_, lean_object* v___y_5723_, lean_object* v___y_5724_, lean_object* v___y_5725_, lean_object* v___y_5726_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_5727_; uint8_t v_whnfType_boxed_5728_; lean_object* v_res_5729_; 
v_cleanupAnnotations_boxed_5727_ = lean_unbox(v_cleanupAnnotations_5720_);
v_whnfType_boxed_5728_ = lean_unbox(v_whnfType_5721_);
v_res_5729_ = l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg(v_type_5717_, v_maxFVars_x3f_5718_, v_k_5719_, v_cleanupAnnotations_boxed_5727_, v_whnfType_boxed_5728_, v___y_5722_, v___y_5723_, v___y_5724_, v___y_5725_);
lean_dec(v___y_5725_);
lean_dec_ref(v___y_5724_);
lean_dec(v___y_5723_);
lean_dec_ref(v___y_5722_);
return v_res_5729_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4(lean_object* v_00_u03b1_5730_, lean_object* v_type_5731_, lean_object* v_maxFVars_x3f_5732_, lean_object* v_k_5733_, uint8_t v_cleanupAnnotations_5734_, uint8_t v_whnfType_5735_, lean_object* v___y_5736_, lean_object* v___y_5737_, lean_object* v___y_5738_, lean_object* v___y_5739_){
_start:
{
lean_object* v___x_5741_; 
v___x_5741_ = l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg(v_type_5731_, v_maxFVars_x3f_5732_, v_k_5733_, v_cleanupAnnotations_5734_, v_whnfType_5735_, v___y_5736_, v___y_5737_, v___y_5738_, v___y_5739_);
return v___x_5741_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___boxed(lean_object* v_00_u03b1_5742_, lean_object* v_type_5743_, lean_object* v_maxFVars_x3f_5744_, lean_object* v_k_5745_, lean_object* v_cleanupAnnotations_5746_, lean_object* v_whnfType_5747_, lean_object* v___y_5748_, lean_object* v___y_5749_, lean_object* v___y_5750_, lean_object* v___y_5751_, lean_object* v___y_5752_){
_start:
{
uint8_t v_cleanupAnnotations_boxed_5753_; uint8_t v_whnfType_boxed_5754_; lean_object* v_res_5755_; 
v_cleanupAnnotations_boxed_5753_ = lean_unbox(v_cleanupAnnotations_5746_);
v_whnfType_boxed_5754_ = lean_unbox(v_whnfType_5747_);
v_res_5755_ = l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4(v_00_u03b1_5742_, v_type_5743_, v_maxFVars_x3f_5744_, v_k_5745_, v_cleanupAnnotations_boxed_5753_, v_whnfType_boxed_5754_, v___y_5748_, v___y_5749_, v___y_5750_, v___y_5751_);
lean_dec(v___y_5751_);
lean_dec_ref(v___y_5750_);
lean_dec(v___y_5749_);
lean_dec_ref(v___y_5748_);
return v_res_5755_;
}
}
LEAN_EXPORT uint8_t l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0(lean_object* v_a_5756_, lean_object* v_as_5757_, size_t v_i_5758_, size_t v_stop_5759_){
_start:
{
uint8_t v___x_5760_; 
v___x_5760_ = lean_usize_dec_eq(v_i_5758_, v_stop_5759_);
if (v___x_5760_ == 0)
{
lean_object* v___x_5761_; uint8_t v___x_5762_; 
v___x_5761_ = lean_array_uget_borrowed(v_as_5757_, v_i_5758_);
v___x_5762_ = lean_expr_eqv(v_a_5756_, v___x_5761_);
if (v___x_5762_ == 0)
{
size_t v___x_5763_; size_t v___x_5764_; 
v___x_5763_ = ((size_t)1ULL);
v___x_5764_ = lean_usize_add(v_i_5758_, v___x_5763_);
v_i_5758_ = v___x_5764_;
goto _start;
}
else
{
return v___x_5762_;
}
}
else
{
uint8_t v___x_5766_; 
v___x_5766_ = 0;
return v___x_5766_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0___boxed(lean_object* v_a_5767_, lean_object* v_as_5768_, lean_object* v_i_5769_, lean_object* v_stop_5770_){
_start:
{
size_t v_i_boxed_5771_; size_t v_stop_boxed_5772_; uint8_t v_res_5773_; lean_object* v_r_5774_; 
v_i_boxed_5771_ = lean_unbox_usize(v_i_5769_);
lean_dec(v_i_5769_);
v_stop_boxed_5772_ = lean_unbox_usize(v_stop_5770_);
lean_dec(v_stop_5770_);
v_res_5773_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0(v_a_5767_, v_as_5768_, v_i_boxed_5771_, v_stop_boxed_5772_);
lean_dec_ref(v_as_5768_);
lean_dec_ref(v_a_5767_);
v_r_5774_ = lean_box(v_res_5773_);
return v_r_5774_;
}
}
LEAN_EXPORT uint8_t l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0(lean_object* v_as_5775_, lean_object* v_a_5776_){
_start:
{
lean_object* v___x_5777_; lean_object* v___x_5778_; uint8_t v___x_5779_; 
v___x_5777_ = lean_unsigned_to_nat(0u);
v___x_5778_ = lean_array_get_size(v_as_5775_);
v___x_5779_ = lean_nat_dec_lt(v___x_5777_, v___x_5778_);
if (v___x_5779_ == 0)
{
return v___x_5779_;
}
else
{
size_t v___x_5780_; size_t v___x_5781_; uint8_t v___x_5782_; 
v___x_5780_ = ((size_t)0ULL);
v___x_5781_ = lean_usize_of_nat(v___x_5778_);
v___x_5782_ = l___private_Init_Data_Array_Basic_0__Array_anyMUnsafe_any___at___00Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0_spec__0(v_a_5776_, v_as_5775_, v___x_5780_, v___x_5781_);
return v___x_5782_;
}
}
}
LEAN_EXPORT lean_object* l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0___boxed(lean_object* v_as_5783_, lean_object* v_a_5784_){
_start:
{
uint8_t v_res_5785_; lean_object* v_r_5786_; 
v_res_5785_ = l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0(v_as_5783_, v_a_5784_);
lean_dec_ref(v_a_5784_);
lean_dec_ref(v_as_5783_);
v_r_5786_ = lean_box(v_res_5785_);
return v_r_5786_;
}
}
LEAN_EXPORT uint8_t l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(lean_object* v_xs_5787_, lean_object* v_e_5788_){
_start:
{
uint8_t v___x_5789_; lean_object* v_d_5791_; lean_object* v_b_5792_; 
v___x_5789_ = l_Lean_Expr_hasFVar(v_e_5788_);
if (v___x_5789_ == 0)
{
lean_dec_ref(v_e_5788_);
return v___x_5789_;
}
else
{
switch(lean_obj_tag(v_e_5788_))
{
case 7:
{
lean_object* v_binderType_5795_; lean_object* v_body_5796_; 
v_binderType_5795_ = lean_ctor_get(v_e_5788_, 1);
lean_inc_ref(v_binderType_5795_);
v_body_5796_ = lean_ctor_get(v_e_5788_, 2);
lean_inc_ref(v_body_5796_);
lean_dec_ref_known(v_e_5788_, 3);
v_d_5791_ = v_binderType_5795_;
v_b_5792_ = v_body_5796_;
goto v___jp_5790_;
}
case 6:
{
lean_object* v_binderType_5797_; lean_object* v_body_5798_; 
v_binderType_5797_ = lean_ctor_get(v_e_5788_, 1);
lean_inc_ref(v_binderType_5797_);
v_body_5798_ = lean_ctor_get(v_e_5788_, 2);
lean_inc_ref(v_body_5798_);
lean_dec_ref_known(v_e_5788_, 3);
v_d_5791_ = v_binderType_5797_;
v_b_5792_ = v_body_5798_;
goto v___jp_5790_;
}
case 10:
{
lean_object* v_expr_5799_; 
v_expr_5799_ = lean_ctor_get(v_e_5788_, 1);
lean_inc_ref(v_expr_5799_);
lean_dec_ref_known(v_e_5788_, 2);
v_e_5788_ = v_expr_5799_;
goto _start;
}
case 8:
{
lean_object* v_type_5801_; lean_object* v_value_5802_; lean_object* v_body_5803_; uint8_t v___x_5804_; 
v_type_5801_ = lean_ctor_get(v_e_5788_, 1);
lean_inc_ref(v_type_5801_);
v_value_5802_ = lean_ctor_get(v_e_5788_, 2);
lean_inc_ref(v_value_5802_);
v_body_5803_ = lean_ctor_get(v_e_5788_, 3);
lean_inc_ref(v_body_5803_);
lean_dec_ref_known(v_e_5788_, 4);
v___x_5804_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5787_, v_type_5801_);
if (v___x_5804_ == 0)
{
uint8_t v___x_5805_; 
v___x_5805_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5787_, v_value_5802_);
if (v___x_5805_ == 0)
{
v_e_5788_ = v_body_5803_;
goto _start;
}
else
{
lean_dec_ref(v_body_5803_);
return v___x_5789_;
}
}
else
{
lean_dec_ref(v_body_5803_);
lean_dec_ref(v_value_5802_);
return v___x_5789_;
}
}
case 5:
{
lean_object* v_fn_5807_; lean_object* v_arg_5808_; uint8_t v___x_5809_; 
v_fn_5807_ = lean_ctor_get(v_e_5788_, 0);
lean_inc_ref(v_fn_5807_);
v_arg_5808_ = lean_ctor_get(v_e_5788_, 1);
lean_inc_ref(v_arg_5808_);
lean_dec_ref_known(v_e_5788_, 2);
v___x_5809_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5787_, v_fn_5807_);
if (v___x_5809_ == 0)
{
v_e_5788_ = v_arg_5808_;
goto _start;
}
else
{
lean_dec_ref(v_arg_5808_);
return v___x_5789_;
}
}
case 11:
{
lean_object* v_struct_5811_; 
v_struct_5811_ = lean_ctor_get(v_e_5788_, 2);
lean_inc_ref(v_struct_5811_);
lean_dec_ref_known(v_e_5788_, 3);
v_e_5788_ = v_struct_5811_;
goto _start;
}
case 1:
{
lean_object* v_fvarId_5813_; lean_object* v___x_5814_; uint8_t v___x_5815_; 
v_fvarId_5813_ = lean_ctor_get(v_e_5788_, 0);
lean_inc(v_fvarId_5813_);
lean_dec_ref_known(v_e_5788_, 1);
v___x_5814_ = l_Lean_Expr_fvar___override(v_fvarId_5813_);
v___x_5815_ = l_Array_contains___at___00Lean_Meta_arrowDomainsN_spec__0(v_xs_5787_, v___x_5814_);
lean_dec_ref(v___x_5814_);
return v___x_5815_;
}
default: 
{
uint8_t v___x_5816_; 
lean_dec_ref(v_e_5788_);
v___x_5816_ = 0;
return v___x_5816_;
}
}
}
v___jp_5790_:
{
uint8_t v___x_5793_; 
v___x_5793_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5787_, v_d_5791_);
if (v___x_5793_ == 0)
{
v_e_5788_ = v_b_5792_;
goto _start;
}
else
{
lean_dec_ref(v_b_5792_);
return v___x_5789_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2___boxed(lean_object* v_xs_5817_, lean_object* v_e_5818_){
_start:
{
uint8_t v_res_5819_; lean_object* v_r_5820_; 
v_res_5819_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5817_, v_e_5818_);
lean_dec_ref(v_xs_5817_);
v_r_5820_ = lean_box(v_res_5819_);
return v_r_5820_;
}
}
static lean_object* _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1(void){
_start:
{
lean_object* v___x_5822_; lean_object* v___x_5823_; 
v___x_5822_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__0));
v___x_5823_ = l_Lean_stringToMessageData(v___x_5822_);
return v___x_5823_;
}
}
static lean_object* _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3(void){
_start:
{
lean_object* v___x_5825_; lean_object* v___x_5826_; 
v___x_5825_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__2));
v___x_5826_ = l_Lean_stringToMessageData(v___x_5825_);
return v___x_5826_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3(lean_object* v_xs_5827_, lean_object* v_type_5828_, lean_object* v_as_5829_, size_t v_sz_5830_, size_t v_i_5831_, lean_object* v_b_5832_, lean_object* v___y_5833_, lean_object* v___y_5834_, lean_object* v___y_5835_, lean_object* v___y_5836_){
_start:
{
lean_object* v_a_5839_; uint8_t v___x_5843_; 
v___x_5843_ = lean_usize_dec_lt(v_i_5831_, v_sz_5830_);
if (v___x_5843_ == 0)
{
lean_object* v___x_5844_; 
lean_dec_ref(v_type_5828_);
v___x_5844_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5844_, 0, v_b_5832_);
return v___x_5844_;
}
else
{
lean_object* v___x_5845_; lean_object* v_a_5846_; uint8_t v___x_5847_; 
v___x_5845_ = lean_box(0);
v_a_5846_ = lean_array_uget_borrowed(v_as_5829_, v_i_5831_);
lean_inc(v_a_5846_);
v___x_5847_ = l___private_Lean_Expr_0__Lean_Expr_hasAnyFVar_visit___at___00Lean_Meta_arrowDomainsN_spec__2(v_xs_5827_, v_a_5846_);
if (v___x_5847_ == 0)
{
v_a_5839_ = v___x_5845_;
goto v___jp_5838_;
}
else
{
lean_object* v___x_5848_; lean_object* v___x_5849_; lean_object* v___x_5850_; lean_object* v___x_5851_; lean_object* v___x_5852_; lean_object* v___x_5853_; lean_object* v___x_5854_; lean_object* v___x_5855_; 
v___x_5848_ = lean_obj_once(&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1, &l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1_once, _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__1);
lean_inc(v_a_5846_);
v___x_5849_ = l_Lean_MessageData_ofExpr(v_a_5846_);
v___x_5850_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5850_, 0, v___x_5848_);
lean_ctor_set(v___x_5850_, 1, v___x_5849_);
v___x_5851_ = lean_obj_once(&l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3, &l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3_once, _init_l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___closed__3);
v___x_5852_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5852_, 0, v___x_5850_);
lean_ctor_set(v___x_5852_, 1, v___x_5851_);
lean_inc_ref(v_type_5828_);
v___x_5853_ = l_Lean_MessageData_ofExpr(v_type_5828_);
v___x_5854_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5854_, 0, v___x_5852_);
lean_ctor_set(v___x_5854_, 1, v___x_5853_);
v___x_5855_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_5854_, v___y_5833_, v___y_5834_, v___y_5835_, v___y_5836_);
if (lean_obj_tag(v___x_5855_) == 0)
{
lean_dec_ref_known(v___x_5855_, 1);
v_a_5839_ = v___x_5845_;
goto v___jp_5838_;
}
else
{
lean_dec_ref(v_type_5828_);
return v___x_5855_;
}
}
}
v___jp_5838_:
{
size_t v___x_5840_; size_t v___x_5841_; 
v___x_5840_ = ((size_t)1ULL);
v___x_5841_ = lean_usize_add(v_i_5831_, v___x_5840_);
v_i_5831_ = v___x_5841_;
v_b_5832_ = v_a_5839_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3___boxed(lean_object* v_xs_5856_, lean_object* v_type_5857_, lean_object* v_as_5858_, lean_object* v_sz_5859_, lean_object* v_i_5860_, lean_object* v_b_5861_, lean_object* v___y_5862_, lean_object* v___y_5863_, lean_object* v___y_5864_, lean_object* v___y_5865_, lean_object* v___y_5866_){
_start:
{
size_t v_sz_boxed_5867_; size_t v_i_boxed_5868_; lean_object* v_res_5869_; 
v_sz_boxed_5867_ = lean_unbox_usize(v_sz_5859_);
lean_dec(v_sz_5859_);
v_i_boxed_5868_ = lean_unbox_usize(v_i_5860_);
lean_dec(v_i_5860_);
v_res_5869_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3(v_xs_5856_, v_type_5857_, v_as_5858_, v_sz_boxed_5867_, v_i_boxed_5868_, v_b_5861_, v___y_5862_, v___y_5863_, v___y_5864_, v___y_5865_);
lean_dec(v___y_5865_);
lean_dec_ref(v___y_5864_);
lean_dec(v___y_5863_);
lean_dec_ref(v___y_5862_);
lean_dec_ref(v_as_5858_);
lean_dec_ref(v_xs_5856_);
return v_res_5869_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1(size_t v_sz_5870_, size_t v_i_5871_, lean_object* v_bs_5872_, lean_object* v___y_5873_, lean_object* v___y_5874_, lean_object* v___y_5875_, lean_object* v___y_5876_){
_start:
{
uint8_t v___x_5878_; 
v___x_5878_ = lean_usize_dec_lt(v_i_5871_, v_sz_5870_);
if (v___x_5878_ == 0)
{
lean_object* v___x_5879_; 
v___x_5879_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_5879_, 0, v_bs_5872_);
return v___x_5879_;
}
else
{
lean_object* v_v_5880_; lean_object* v___x_5881_; lean_object* v_bs_x27_5882_; lean_object* v___x_5883_; 
v_v_5880_ = lean_array_uget(v_bs_5872_, v_i_5871_);
v___x_5881_ = lean_unsigned_to_nat(0u);
v_bs_x27_5882_ = lean_array_uset(v_bs_5872_, v_i_5871_, v___x_5881_);
lean_inc(v___y_5876_);
lean_inc_ref(v___y_5875_);
lean_inc(v___y_5874_);
lean_inc_ref(v___y_5873_);
v___x_5883_ = lean_infer_type(v_v_5880_, v___y_5873_, v___y_5874_, v___y_5875_, v___y_5876_);
if (lean_obj_tag(v___x_5883_) == 0)
{
lean_object* v_a_5884_; size_t v___x_5885_; size_t v___x_5886_; lean_object* v___x_5887_; 
v_a_5884_ = lean_ctor_get(v___x_5883_, 0);
lean_inc(v_a_5884_);
lean_dec_ref_known(v___x_5883_, 1);
v___x_5885_ = ((size_t)1ULL);
v___x_5886_ = lean_usize_add(v_i_5871_, v___x_5885_);
v___x_5887_ = lean_array_uset(v_bs_x27_5882_, v_i_5871_, v_a_5884_);
v_i_5871_ = v___x_5886_;
v_bs_5872_ = v___x_5887_;
goto _start;
}
else
{
lean_object* v_a_5889_; lean_object* v___x_5891_; uint8_t v_isShared_5892_; uint8_t v_isSharedCheck_5896_; 
lean_dec_ref(v_bs_x27_5882_);
v_a_5889_ = lean_ctor_get(v___x_5883_, 0);
v_isSharedCheck_5896_ = !lean_is_exclusive(v___x_5883_);
if (v_isSharedCheck_5896_ == 0)
{
v___x_5891_ = v___x_5883_;
v_isShared_5892_ = v_isSharedCheck_5896_;
goto v_resetjp_5890_;
}
else
{
lean_inc(v_a_5889_);
lean_dec(v___x_5883_);
v___x_5891_ = lean_box(0);
v_isShared_5892_ = v_isSharedCheck_5896_;
goto v_resetjp_5890_;
}
v_resetjp_5890_:
{
lean_object* v___x_5894_; 
if (v_isShared_5892_ == 0)
{
v___x_5894_ = v___x_5891_;
goto v_reusejp_5893_;
}
else
{
lean_object* v_reuseFailAlloc_5895_; 
v_reuseFailAlloc_5895_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5895_, 0, v_a_5889_);
v___x_5894_ = v_reuseFailAlloc_5895_;
goto v_reusejp_5893_;
}
v_reusejp_5893_:
{
return v___x_5894_;
}
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1___boxed(lean_object* v_sz_5897_, lean_object* v_i_5898_, lean_object* v_bs_5899_, lean_object* v___y_5900_, lean_object* v___y_5901_, lean_object* v___y_5902_, lean_object* v___y_5903_, lean_object* v___y_5904_){
_start:
{
size_t v_sz_boxed_5905_; size_t v_i_boxed_5906_; lean_object* v_res_5907_; 
v_sz_boxed_5905_ = lean_unbox_usize(v_sz_5897_);
lean_dec(v_sz_5897_);
v_i_boxed_5906_ = lean_unbox_usize(v_i_5898_);
lean_dec(v_i_5898_);
v_res_5907_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1(v_sz_boxed_5905_, v_i_boxed_5906_, v_bs_5899_, v___y_5900_, v___y_5901_, v___y_5902_, v___y_5903_);
lean_dec(v___y_5903_);
lean_dec_ref(v___y_5902_);
lean_dec(v___y_5901_);
lean_dec_ref(v___y_5900_);
return v_res_5907_;
}
}
static lean_object* _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__1(void){
_start:
{
lean_object* v___x_5909_; lean_object* v___x_5910_; 
v___x_5909_ = ((lean_object*)(l_Lean_Meta_arrowDomainsN___lam__0___closed__0));
v___x_5910_ = l_Lean_stringToMessageData(v___x_5909_);
return v___x_5910_;
}
}
static lean_object* _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__3(void){
_start:
{
lean_object* v___x_5912_; lean_object* v___x_5913_; 
v___x_5912_ = ((lean_object*)(l_Lean_Meta_arrowDomainsN___lam__0___closed__2));
v___x_5913_ = l_Lean_stringToMessageData(v___x_5912_);
return v___x_5913_;
}
}
static lean_object* _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__5(void){
_start:
{
lean_object* v___x_5915_; lean_object* v___x_5916_; 
v___x_5915_ = ((lean_object*)(l_Lean_Meta_arrowDomainsN___lam__0___closed__4));
v___x_5916_ = l_Lean_stringToMessageData(v___x_5915_);
return v___x_5916_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___lam__0(lean_object* v_type_5917_, lean_object* v_n_5918_, lean_object* v_xs_5919_, lean_object* v_x_5920_, lean_object* v___y_5921_, lean_object* v___y_5922_, lean_object* v___y_5923_, lean_object* v___y_5924_){
_start:
{
lean_object* v___x_5950_; uint8_t v___x_5951_; 
v___x_5950_ = lean_array_get_size(v_xs_5919_);
v___x_5951_ = lean_nat_dec_eq(v___x_5950_, v_n_5918_);
if (v___x_5951_ == 0)
{
lean_object* v___x_5952_; lean_object* v___x_5953_; lean_object* v___x_5954_; lean_object* v___x_5955_; lean_object* v___x_5956_; lean_object* v___x_5957_; lean_object* v___x_5958_; lean_object* v___x_5959_; lean_object* v___x_5960_; lean_object* v___x_5961_; lean_object* v___x_5962_; lean_object* v___x_5963_; lean_object* v_a_5964_; lean_object* v___x_5966_; uint8_t v_isShared_5967_; uint8_t v_isSharedCheck_5971_; 
lean_dec_ref(v_xs_5919_);
v___x_5952_ = lean_obj_once(&l_Lean_Meta_arrowDomainsN___lam__0___closed__1, &l_Lean_Meta_arrowDomainsN___lam__0___closed__1_once, _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__1);
v___x_5953_ = l_Lean_MessageData_ofExpr(v_type_5917_);
v___x_5954_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5954_, 0, v___x_5952_);
lean_ctor_set(v___x_5954_, 1, v___x_5953_);
v___x_5955_ = lean_obj_once(&l_Lean_Meta_arrowDomainsN___lam__0___closed__3, &l_Lean_Meta_arrowDomainsN___lam__0___closed__3_once, _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__3);
v___x_5956_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5956_, 0, v___x_5954_);
lean_ctor_set(v___x_5956_, 1, v___x_5955_);
v___x_5957_ = l_Nat_reprFast(v_n_5918_);
v___x_5958_ = lean_alloc_ctor(3, 1, 0);
lean_ctor_set(v___x_5958_, 0, v___x_5957_);
v___x_5959_ = l_Lean_MessageData_ofFormat(v___x_5958_);
v___x_5960_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5960_, 0, v___x_5956_);
lean_ctor_set(v___x_5960_, 1, v___x_5959_);
v___x_5961_ = lean_obj_once(&l_Lean_Meta_arrowDomainsN___lam__0___closed__5, &l_Lean_Meta_arrowDomainsN___lam__0___closed__5_once, _init_l_Lean_Meta_arrowDomainsN___lam__0___closed__5);
v___x_5962_ = lean_alloc_ctor(7, 2, 0);
lean_ctor_set(v___x_5962_, 0, v___x_5960_);
lean_ctor_set(v___x_5962_, 1, v___x_5961_);
v___x_5963_ = l_Lean_throwError___at___00Lean_Meta_throwFunctionExpected_spec__0___redArg(v___x_5962_, v___y_5921_, v___y_5922_, v___y_5923_, v___y_5924_);
v_a_5964_ = lean_ctor_get(v___x_5963_, 0);
v_isSharedCheck_5971_ = !lean_is_exclusive(v___x_5963_);
if (v_isSharedCheck_5971_ == 0)
{
v___x_5966_ = v___x_5963_;
v_isShared_5967_ = v_isSharedCheck_5971_;
goto v_resetjp_5965_;
}
else
{
lean_inc(v_a_5964_);
lean_dec(v___x_5963_);
v___x_5966_ = lean_box(0);
v_isShared_5967_ = v_isSharedCheck_5971_;
goto v_resetjp_5965_;
}
v_resetjp_5965_:
{
lean_object* v___x_5969_; 
if (v_isShared_5967_ == 0)
{
v___x_5969_ = v___x_5966_;
goto v_reusejp_5968_;
}
else
{
lean_object* v_reuseFailAlloc_5970_; 
v_reuseFailAlloc_5970_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5970_, 0, v_a_5964_);
v___x_5969_ = v_reuseFailAlloc_5970_;
goto v_reusejp_5968_;
}
v_reusejp_5968_:
{
return v___x_5969_;
}
}
}
else
{
lean_dec(v_n_5918_);
goto v___jp_5926_;
}
v___jp_5926_:
{
size_t v_sz_5927_; size_t v___x_5928_; lean_object* v___x_5929_; 
v_sz_5927_ = lean_array_size(v_xs_5919_);
v___x_5928_ = ((size_t)0ULL);
lean_inc_ref(v_xs_5919_);
v___x_5929_ = l___private_Init_Data_Array_Basic_0__Array_mapMUnsafe_map___at___00Lean_Meta_arrowDomainsN_spec__1(v_sz_5927_, v___x_5928_, v_xs_5919_, v___y_5921_, v___y_5922_, v___y_5923_, v___y_5924_);
if (lean_obj_tag(v___x_5929_) == 0)
{
lean_object* v_a_5930_; lean_object* v___x_5931_; size_t v_sz_5932_; lean_object* v___x_5933_; 
v_a_5930_ = lean_ctor_get(v___x_5929_, 0);
lean_inc(v_a_5930_);
lean_dec_ref_known(v___x_5929_, 1);
v___x_5931_ = lean_box(0);
v_sz_5932_ = lean_array_size(v_a_5930_);
v___x_5933_ = l___private_Init_Data_Array_Basic_0__Array_forIn_x27Unsafe_loop___at___00Lean_Meta_arrowDomainsN_spec__3(v_xs_5919_, v_type_5917_, v_a_5930_, v_sz_5932_, v___x_5928_, v___x_5931_, v___y_5921_, v___y_5922_, v___y_5923_, v___y_5924_);
lean_dec_ref(v_xs_5919_);
if (lean_obj_tag(v___x_5933_) == 0)
{
lean_object* v___x_5935_; uint8_t v_isShared_5936_; uint8_t v_isSharedCheck_5940_; 
v_isSharedCheck_5940_ = !lean_is_exclusive(v___x_5933_);
if (v_isSharedCheck_5940_ == 0)
{
lean_object* v_unused_5941_; 
v_unused_5941_ = lean_ctor_get(v___x_5933_, 0);
lean_dec(v_unused_5941_);
v___x_5935_ = v___x_5933_;
v_isShared_5936_ = v_isSharedCheck_5940_;
goto v_resetjp_5934_;
}
else
{
lean_dec(v___x_5933_);
v___x_5935_ = lean_box(0);
v_isShared_5936_ = v_isSharedCheck_5940_;
goto v_resetjp_5934_;
}
v_resetjp_5934_:
{
lean_object* v___x_5938_; 
if (v_isShared_5936_ == 0)
{
lean_ctor_set(v___x_5935_, 0, v_a_5930_);
v___x_5938_ = v___x_5935_;
goto v_reusejp_5937_;
}
else
{
lean_object* v_reuseFailAlloc_5939_; 
v_reuseFailAlloc_5939_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5939_, 0, v_a_5930_);
v___x_5938_ = v_reuseFailAlloc_5939_;
goto v_reusejp_5937_;
}
v_reusejp_5937_:
{
return v___x_5938_;
}
}
}
else
{
lean_object* v_a_5942_; lean_object* v___x_5944_; uint8_t v_isShared_5945_; uint8_t v_isSharedCheck_5949_; 
lean_dec(v_a_5930_);
v_a_5942_ = lean_ctor_get(v___x_5933_, 0);
v_isSharedCheck_5949_ = !lean_is_exclusive(v___x_5933_);
if (v_isSharedCheck_5949_ == 0)
{
v___x_5944_ = v___x_5933_;
v_isShared_5945_ = v_isSharedCheck_5949_;
goto v_resetjp_5943_;
}
else
{
lean_inc(v_a_5942_);
lean_dec(v___x_5933_);
v___x_5944_ = lean_box(0);
v_isShared_5945_ = v_isSharedCheck_5949_;
goto v_resetjp_5943_;
}
v_resetjp_5943_:
{
lean_object* v___x_5947_; 
if (v_isShared_5945_ == 0)
{
v___x_5947_ = v___x_5944_;
goto v_reusejp_5946_;
}
else
{
lean_object* v_reuseFailAlloc_5948_; 
v_reuseFailAlloc_5948_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_5948_, 0, v_a_5942_);
v___x_5947_ = v_reuseFailAlloc_5948_;
goto v_reusejp_5946_;
}
v_reusejp_5946_:
{
return v___x_5947_;
}
}
}
}
else
{
lean_dec_ref(v_xs_5919_);
lean_dec_ref(v_type_5917_);
return v___x_5929_;
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___lam__0___boxed(lean_object* v_type_5972_, lean_object* v_n_5973_, lean_object* v_xs_5974_, lean_object* v_x_5975_, lean_object* v___y_5976_, lean_object* v___y_5977_, lean_object* v___y_5978_, lean_object* v___y_5979_, lean_object* v___y_5980_){
_start:
{
lean_object* v_res_5981_; 
v_res_5981_ = l_Lean_Meta_arrowDomainsN___lam__0(v_type_5972_, v_n_5973_, v_xs_5974_, v_x_5975_, v___y_5976_, v___y_5977_, v___y_5978_, v___y_5979_);
lean_dec(v___y_5979_);
lean_dec_ref(v___y_5978_);
lean_dec(v___y_5977_);
lean_dec_ref(v___y_5976_);
lean_dec_ref(v_x_5975_);
return v_res_5981_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN(lean_object* v_n_5982_, lean_object* v_type_5983_, lean_object* v_a_5984_, lean_object* v_a_5985_, lean_object* v_a_5986_, lean_object* v_a_5987_){
_start:
{
lean_object* v___f_5989_; lean_object* v___x_5990_; uint8_t v___x_5991_; lean_object* v___x_5992_; 
lean_inc(v_n_5982_);
lean_inc_ref(v_type_5983_);
v___f_5989_ = lean_alloc_closure((void*)(l_Lean_Meta_arrowDomainsN___lam__0___boxed), 9, 2);
lean_closure_set(v___f_5989_, 0, v_type_5983_);
lean_closure_set(v___f_5989_, 1, v_n_5982_);
v___x_5990_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_5990_, 0, v_n_5982_);
v___x_5991_ = 0;
v___x_5992_ = l_Lean_Meta_forallBoundedTelescope___at___00Lean_Meta_arrowDomainsN_spec__4___redArg(v_type_5983_, v___x_5990_, v___f_5989_, v___x_5991_, v___x_5991_, v_a_5984_, v_a_5985_, v_a_5986_, v_a_5987_);
return v___x_5992_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_arrowDomainsN___boxed(lean_object* v_n_5993_, lean_object* v_type_5994_, lean_object* v_a_5995_, lean_object* v_a_5996_, lean_object* v_a_5997_, lean_object* v_a_5998_, lean_object* v_a_5999_){
_start:
{
lean_object* v_res_6000_; 
v_res_6000_ = l_Lean_Meta_arrowDomainsN(v_n_5993_, v_type_5994_, v_a_5995_, v_a_5996_, v_a_5997_, v_a_5998_);
lean_dec(v_a_5998_);
lean_dec_ref(v_a_5997_);
lean_dec(v_a_5996_);
lean_dec_ref(v_a_5995_);
return v_res_6000_;
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferArgumentTypesN(lean_object* v_n_6001_, lean_object* v_e_6002_, lean_object* v_a_6003_, lean_object* v_a_6004_, lean_object* v_a_6005_, lean_object* v_a_6006_){
_start:
{
lean_object* v___x_6008_; 
lean_inc(v_a_6006_);
lean_inc_ref(v_a_6005_);
lean_inc(v_a_6004_);
lean_inc_ref(v_a_6003_);
v___x_6008_ = lean_infer_type(v_e_6002_, v_a_6003_, v_a_6004_, v_a_6005_, v_a_6006_);
if (lean_obj_tag(v___x_6008_) == 0)
{
lean_object* v_a_6009_; lean_object* v___x_6010_; 
v_a_6009_ = lean_ctor_get(v___x_6008_, 0);
lean_inc(v_a_6009_);
lean_dec_ref_known(v___x_6008_, 1);
v___x_6010_ = l_Lean_Meta_arrowDomainsN(v_n_6001_, v_a_6009_, v_a_6003_, v_a_6004_, v_a_6005_, v_a_6006_);
return v___x_6010_;
}
else
{
lean_object* v_a_6011_; lean_object* v___x_6013_; uint8_t v_isShared_6014_; uint8_t v_isSharedCheck_6018_; 
lean_dec(v_n_6001_);
v_a_6011_ = lean_ctor_get(v___x_6008_, 0);
v_isSharedCheck_6018_ = !lean_is_exclusive(v___x_6008_);
if (v_isSharedCheck_6018_ == 0)
{
v___x_6013_ = v___x_6008_;
v_isShared_6014_ = v_isSharedCheck_6018_;
goto v_resetjp_6012_;
}
else
{
lean_inc(v_a_6011_);
lean_dec(v___x_6008_);
v___x_6013_ = lean_box(0);
v_isShared_6014_ = v_isSharedCheck_6018_;
goto v_resetjp_6012_;
}
v_resetjp_6012_:
{
lean_object* v___x_6016_; 
if (v_isShared_6014_ == 0)
{
v___x_6016_ = v___x_6013_;
goto v_reusejp_6015_;
}
else
{
lean_object* v_reuseFailAlloc_6017_; 
v_reuseFailAlloc_6017_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_6017_, 0, v_a_6011_);
v___x_6016_ = v_reuseFailAlloc_6017_;
goto v_reusejp_6015_;
}
v_reusejp_6015_:
{
return v___x_6016_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Meta_inferArgumentTypesN___boxed(lean_object* v_n_6019_, lean_object* v_e_6020_, lean_object* v_a_6021_, lean_object* v_a_6022_, lean_object* v_a_6023_, lean_object* v_a_6024_, lean_object* v_a_6025_){
_start:
{
lean_object* v_res_6026_; 
v_res_6026_ = l_Lean_Meta_inferArgumentTypesN(v_n_6019_, v_e_6020_, v_a_6021_, v_a_6022_, v_a_6023_, v_a_6024_);
lean_dec(v_a_6024_);
lean_dec_ref(v_a_6023_);
lean_dec(v_a_6022_);
lean_dec_ref(v_a_6021_);
return v_res_6026_;
}
}
lean_object* runtime_initialize_Lean_Data_LBool(uint8_t builtin);
lean_object* runtime_initialize_Lean_Meta_Basic(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin);
lean_object* runtime_initialize_Init_Data_Range_Polymorphic_Iterators(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Meta_InferType(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Data_LBool(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Meta_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Init_Data_Range_Polymorphic_Iterators(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Meta_InferType(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Data_LBool(uint8_t builtin);
lean_object* initialize_Lean_Meta_Basic(uint8_t builtin);
lean_object* initialize_Lean_Compiler_BorrowedAnnotation(uint8_t builtin);
lean_object* initialize_Init_Data_Range_Polymorphic_Iterators(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Meta_InferType(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Data_LBool(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Meta_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_BorrowedAnnotation(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init_Data_Range_Polymorphic_Iterators(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Meta_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Meta_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Meta_InferType(builtin);
}
#ifdef __cplusplus
}
#endif
