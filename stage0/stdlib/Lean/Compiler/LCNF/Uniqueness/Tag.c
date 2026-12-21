// Lean compiler output
// Module: Lean.Compiler.LCNF.Uniqueness.Tag
// Imports: public import Lean.Compiler.LCNF.CompilerM public import Lean.Compiler.LCNF.Uniqueness.Contract import Lean.Compiler.LCNF.InferType import Lean.Compiler.LCNF.MonoTypes import Init.Data.String.Basic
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
lean_object* lean_nat_add(lean_object*, lean_object*);
uint8_t l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(lean_object*);
lean_object* lean_array_push(lean_object*, lean_object*);
lean_object* lean_array_set(lean_object*, lean_object*, lean_object*);
lean_object* lean_array_get_size(lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
lean_object* lean_mk_empty_array_with_capacity(lean_object*);
lean_object* lean_array_get(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_getType(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Name_toStringWithToken___at___00Lean_Name_toString_spec__0(lean_object*, uint8_t);
lean_object* lean_string_append(lean_object*, lean_object*);
size_t lean_usize_of_nat(lean_object*);
uint8_t lean_usize_dec_eq(size_t, size_t);
lean_object* lean_array_uget_borrowed(lean_object*, size_t);
lean_object* l_Nat_reprFast(lean_object*);
size_t lean_usize_add(size_t, size_t);
lean_object* lean_string_utf8_byte_size(lean_object*);
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
lean_object* l_Lean_Name_mkStr1(lean_object*);
lean_object* l_Lean_Compiler_LCNF_mkAuxLetDecl(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
lean_object* l_Lean_Compiler_LCNF_InferType_Pure_getLevel_x3f(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Level_dec(lean_object*);
lean_object* l_Lean_Compiler_LCNF_getBinderName(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_mkLetDecl(uint8_t, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
uint8_t lean_nat_dec_le(lean_object*, lean_object*);
uint32_t lean_string_utf8_get_fast(lean_object*, lean_object*);
lean_object* lean_string_utf8_next_fast(lean_object*, lean_object*);
uint8_t lean_uint32_dec_eq(uint32_t, uint32_t);
lean_object* lean_string_push(lean_object*, uint32_t);
lean_object* lean_nat_mul(lean_object*, lean_object*);
lean_object* lean_uint32_to_nat(uint32_t);
lean_object* lean_nat_sub(lean_object*, lean_object*);
uint8_t lean_string_dec_eq(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_findLetValue_x3f___redArg(uint8_t, lean_object*, lean_object*);
uint8_t lean_string_memcmp(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
lean_object* l_String_Slice_Pos_nextn(lean_object*, lean_object*, lean_object*);
lean_object* l_String_Slice_toString(lean_object*);
lean_object* l_String_toName(lean_object*);
lean_object* l_Lean_Compiler_LCNF_findLetDecl_x3f___redArg(uint8_t, lean_object*, lean_object*);
lean_object* lean_st_ref_get(lean_object*);
lean_object* l_Lean_Environment_find_x3f(lean_object*, lean_object*, uint8_t);
lean_object* l_Lean_Compiler_LCNF_LetDecl_updateValue___redArg(uint8_t, lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(lean_object*, lean_object*, lean_object*);
lean_object* lean_array_get_borrowed(lean_object*, lean_object*, lean_object*);
uint8_t l_Lean_Name_isAnonymous(lean_object*);
uint8_t l_Lean_Name_hasMacroScopes(lean_object*);
lean_object* lean_mk_array(lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_hasTrivialStructure_x3f(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(lean_object*, lean_object*, lean_object*);
lean_object* l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_binderLabel___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "argument "};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_binderLabel___closed__0_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel___boxed(lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 1, .m_capacity = 1, .m_length = 0, .m_data = ""};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0_value;
static const lean_array_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*3 + 0, .m_other = 3, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__2_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__2_value;
LEAN_EXPORT const lean_object* l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__2_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofParam(lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 7, .m_capacity = 7, .m_length = 6, .m_data = "result"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult___closed__0_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult(lean_object*);
static const lean_string_object l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "."};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__0 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__0_value;
static const lean_string_object l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "#"};
static const lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__1 = (const lean_object*)&l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__1_value;
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "uniq:"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__0_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "/"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__1_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_toString(lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)(((size_t)(0) << 1) | 1))}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__1_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__1_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 0, .m_other = 2, .m_tag = 0}, .m_objs = {((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0_value),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__2_value)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__3_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f(lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0(lean_object*, size_t, size_t, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3;
static lean_once_cell_t l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4_once = LEAN_ONCE_CELL_INITIALIZER;
static lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "_x"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__0 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__0_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__0_value),LEAN_SCALAR_PTR_LITERAL(181, 1, 28, 251, 11, 9, 217, 106)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__1 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__1_value;
static const lean_string_object l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "dbgTraceIfShared"};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2_value;
static const lean_ctor_object l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_ctor_object) + sizeof(void*)*2 + 8, .m_other = 2, .m_tag = 1}, .m_objs = {((lean_object*)(((size_t)(0) << 1) | 1)),((lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2_value),LEAN_SCALAR_PTR_LITERAL(83, 217, 201, 13, 52, 163, 132, 43)}};
static const lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__3 = (const lean_object*)&l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__3_value;
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_array_object l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = sizeof(lean_array_object) + sizeof(void*)*0, .m_other = 0, .m_tag = 246}, .m_size = 0, .m_capacity = 0, .m_data = {}};
static const lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___closed__0 = (const lean_object*)&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_pushMarker_x3f(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_pushMarker_x3f___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel(lean_object* v_binder_2_, lean_object* v_index_3_){
_start:
{
uint8_t v___x_10_; 
v___x_10_ = l_Lean_Name_isAnonymous(v_binder_2_);
if (v___x_10_ == 0)
{
uint8_t v___x_11_; 
v___x_11_ = l_Lean_Name_hasMacroScopes(v_binder_2_);
if (v___x_11_ == 0)
{
uint8_t v___x_12_; lean_object* v___x_13_; 
v___x_12_ = 1;
v___x_13_ = l_Lean_Name_toStringWithToken___at___00Lean_Name_toString_spec__0(v_binder_2_, v___x_12_);
return v___x_13_;
}
else
{
lean_dec(v_binder_2_);
goto v___jp_4_;
}
}
else
{
lean_dec(v_binder_2_);
goto v___jp_4_;
}
v___jp_4_:
{
lean_object* v___x_5_; lean_object* v___x_6_; lean_object* v___x_7_; lean_object* v___x_8_; lean_object* v___x_9_; 
v___x_5_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_binderLabel___closed__0));
v___x_6_ = lean_unsigned_to_nat(1u);
v___x_7_ = lean_nat_add(v_index_3_, v___x_6_);
v___x_8_ = l_Nat_reprFast(v___x_7_);
v___x_9_ = lean_string_append(v___x_5_, v___x_8_);
lean_dec_ref(v___x_8_);
return v___x_9_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_binderLabel___boxed(lean_object* v_binder_14_, lean_object* v_index_15_){
_start:
{
lean_object* v_res_16_; 
v_res_16_ = l_Lean_Compiler_LCNF_Uniqueness_binderLabel(v_binder_14_, v_index_15_);
lean_dec(v_index_15_);
return v_res_16_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofParam(lean_object* v_declName_26_, lean_object* v_label_27_){
_start:
{
lean_object* v___x_28_; lean_object* v___x_29_; 
v___x_28_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1));
v___x_29_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_29_, 0, v_declName_26_);
lean_ctor_set(v___x_29_, 1, v_label_27_);
lean_ctor_set(v___x_29_, 2, v___x_28_);
return v___x_29_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult(lean_object* v_declName_31_){
_start:
{
lean_object* v___x_32_; lean_object* v___x_33_; lean_object* v___x_34_; 
v___x_32_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult___closed__0));
v___x_33_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__1));
v___x_34_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_34_, 0, v_declName_31_);
lean_ctor_set(v___x_34_, 1, v___x_32_);
lean_ctor_set(v___x_34_, 2, v___x_33_);
return v___x_34_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0(lean_object* v_as_37_, size_t v_i_38_, size_t v_stop_39_, lean_object* v_b_40_){
_start:
{
uint8_t v___x_41_; 
v___x_41_ = lean_usize_dec_eq(v_i_38_, v_stop_39_);
if (v___x_41_ == 0)
{
lean_object* v___x_42_; lean_object* v___y_44_; lean_object* v___x_51_; lean_object* v___x_52_; uint8_t v___x_53_; 
v___x_42_ = lean_array_uget_borrowed(v_as_37_, v_i_38_);
v___x_51_ = lean_string_utf8_byte_size(v_b_40_);
v___x_52_ = lean_unsigned_to_nat(0u);
v___x_53_ = lean_nat_dec_eq(v___x_51_, v___x_52_);
if (v___x_53_ == 0)
{
lean_object* v___x_54_; 
v___x_54_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__0));
v___y_44_ = v___x_54_;
goto v___jp_43_;
}
else
{
lean_object* v___x_55_; 
v___x_55_ = ((lean_object*)(l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___closed__1));
v___y_44_ = v___x_55_;
goto v___jp_43_;
}
v___jp_43_:
{
lean_object* v___x_45_; lean_object* v___x_46_; lean_object* v___x_47_; size_t v___x_48_; size_t v___x_49_; 
v___x_45_ = lean_string_append(v_b_40_, v___y_44_);
lean_inc(v___x_42_);
v___x_46_ = l_Nat_reprFast(v___x_42_);
v___x_47_ = lean_string_append(v___x_45_, v___x_46_);
lean_dec_ref(v___x_46_);
v___x_48_ = ((size_t)1ULL);
v___x_49_ = lean_usize_add(v_i_38_, v___x_48_);
v_i_38_ = v___x_49_;
v_b_40_ = v___x_47_;
goto _start;
}
}
else
{
return v_b_40_;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0___boxed(lean_object* v_as_56_, lean_object* v_i_57_, lean_object* v_stop_58_, lean_object* v_b_59_){
_start:
{
size_t v_i_boxed_60_; size_t v_stop_boxed_61_; lean_object* v_res_62_; 
v_i_boxed_60_ = lean_unbox_usize(v_i_57_);
lean_dec(v_i_57_);
v_stop_boxed_61_ = lean_unbox_usize(v_stop_58_);
lean_dec(v_stop_58_);
v_res_62_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0(v_as_56_, v_i_boxed_60_, v_stop_boxed_61_, v_b_59_);
lean_dec_ref(v_as_56_);
return v_res_62_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_toString(lean_object* v_t_65_){
_start:
{
lean_object* v_decl_66_; lean_object* v_label_67_; lean_object* v_path_68_; lean_object* v___y_70_; lean_object* v___x_79_; lean_object* v___x_80_; lean_object* v___x_81_; uint8_t v___x_82_; 
v_decl_66_ = lean_ctor_get(v_t_65_, 0);
lean_inc(v_decl_66_);
v_label_67_ = lean_ctor_get(v_t_65_, 1);
lean_inc_ref(v_label_67_);
v_path_68_ = lean_ctor_get(v_t_65_, 2);
lean_inc_ref(v_path_68_);
lean_dec_ref(v_t_65_);
v___x_79_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0));
v___x_80_ = lean_unsigned_to_nat(0u);
v___x_81_ = lean_array_get_size(v_path_68_);
v___x_82_ = lean_nat_dec_lt(v___x_80_, v___x_81_);
if (v___x_82_ == 0)
{
lean_dec_ref(v_path_68_);
v___y_70_ = v___x_79_;
goto v___jp_69_;
}
else
{
size_t v___x_83_; size_t v___x_84_; lean_object* v___x_85_; 
v___x_83_ = ((size_t)0ULL);
v___x_84_ = lean_usize_of_nat(v___x_81_);
v___x_85_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_toString_spec__0(v_path_68_, v___x_83_, v___x_84_, v___x_79_);
lean_dec_ref(v_path_68_);
v___y_70_ = v___x_85_;
goto v___jp_69_;
}
v___jp_69_:
{
lean_object* v___x_71_; uint8_t v___x_72_; lean_object* v___x_73_; lean_object* v___x_74_; lean_object* v___x_75_; lean_object* v___x_76_; lean_object* v___x_77_; lean_object* v___x_78_; 
v___x_71_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__0));
v___x_72_ = 1;
v___x_73_ = l_Lean_Name_toStringWithToken___at___00Lean_Name_toString_spec__0(v_decl_66_, v___x_72_);
v___x_74_ = lean_string_append(v___x_71_, v___x_73_);
lean_dec_ref(v___x_73_);
v___x_75_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__1));
v___x_76_ = lean_string_append(v___x_74_, v___x_75_);
v___x_77_ = lean_string_append(v___x_76_, v_label_67_);
lean_dec_ref(v_label_67_);
v___x_78_ = lean_string_append(v___x_77_, v___y_70_);
lean_dec_ref(v___y_70_);
return v___x_78_;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg(lean_object* v___x_86_, lean_object* v___x_87_, lean_object* v_snd_88_, lean_object* v_a_89_, lean_object* v_b_90_){
_start:
{
uint8_t v_decide_91_; 
v_decide_91_ = lean_nat_dec_eq(v_a_89_, v___x_87_);
if (v_decide_91_ == 0)
{
lean_object* v_snd_92_; lean_object* v_snd_93_; lean_object* v_fst_94_; lean_object* v___x_96_; uint8_t v_isShared_97_; uint8_t v_isSharedCheck_173_; 
v_snd_92_ = lean_ctor_get(v_b_90_, 1);
lean_inc(v_snd_92_);
v_snd_93_ = lean_ctor_get(v_snd_92_, 1);
lean_inc(v_snd_93_);
v_fst_94_ = lean_ctor_get(v_b_90_, 0);
v_isSharedCheck_173_ = !lean_is_exclusive(v_b_90_);
if (v_isSharedCheck_173_ == 0)
{
lean_object* v_unused_174_; 
v_unused_174_ = lean_ctor_get(v_b_90_, 1);
lean_dec(v_unused_174_);
v___x_96_ = v_b_90_;
v_isShared_97_ = v_isSharedCheck_173_;
goto v_resetjp_95_;
}
else
{
lean_inc(v_fst_94_);
lean_dec(v_b_90_);
v___x_96_ = lean_box(0);
v_isShared_97_ = v_isSharedCheck_173_;
goto v_resetjp_95_;
}
v_resetjp_95_:
{
lean_object* v_fst_98_; lean_object* v___x_100_; uint8_t v_isShared_101_; uint8_t v_isSharedCheck_171_; 
v_fst_98_ = lean_ctor_get(v_snd_92_, 0);
v_isSharedCheck_171_ = !lean_is_exclusive(v_snd_92_);
if (v_isSharedCheck_171_ == 0)
{
lean_object* v_unused_172_; 
v_unused_172_ = lean_ctor_get(v_snd_92_, 1);
lean_dec(v_unused_172_);
v___x_100_ = v_snd_92_;
v_isShared_101_ = v_isSharedCheck_171_;
goto v_resetjp_99_;
}
else
{
lean_inc(v_fst_98_);
lean_dec(v_snd_92_);
v___x_100_ = lean_box(0);
v_isShared_101_ = v_isSharedCheck_171_;
goto v_resetjp_99_;
}
v_resetjp_99_:
{
lean_object* v_fst_102_; lean_object* v_snd_103_; lean_object* v___x_105_; uint8_t v_isShared_106_; uint8_t v_isSharedCheck_170_; 
v_fst_102_ = lean_ctor_get(v_snd_93_, 0);
v_snd_103_ = lean_ctor_get(v_snd_93_, 1);
v_isSharedCheck_170_ = !lean_is_exclusive(v_snd_93_);
if (v_isSharedCheck_170_ == 0)
{
v___x_105_ = v_snd_93_;
v_isShared_106_ = v_isSharedCheck_170_;
goto v_resetjp_104_;
}
else
{
lean_inc(v_snd_103_);
lean_inc(v_fst_102_);
lean_dec(v_snd_93_);
v___x_105_ = lean_box(0);
v_isShared_106_ = v_isSharedCheck_170_;
goto v_resetjp_104_;
}
v_resetjp_104_:
{
lean_object* v___x_107_; uint8_t v___x_108_; uint32_t v___x_109_; lean_object* v___x_110_; uint8_t v___x_111_; 
v___x_107_ = lean_unsigned_to_nat(5u);
v___x_108_ = lean_nat_dec_le(v___x_107_, v___x_86_);
v___x_109_ = lean_string_utf8_get_fast(v_snd_88_, v_a_89_);
v___x_110_ = lean_string_utf8_next_fast(v_snd_88_, v_a_89_);
lean_dec(v_a_89_);
v___x_111_ = lean_unbox(v_snd_103_);
lean_dec(v_snd_103_);
if (v___x_111_ == 0)
{
uint32_t v___x_112_; uint8_t v___x_113_; 
v___x_112_ = 35;
v___x_113_ = lean_uint32_dec_eq(v___x_109_, v___x_112_);
if (v___x_113_ == 0)
{
lean_object* v___x_114_; lean_object* v___x_115_; lean_object* v___x_117_; 
v___x_114_ = lean_string_push(v_fst_94_, v___x_109_);
v___x_115_ = lean_box(v___x_113_);
if (v_isShared_106_ == 0)
{
lean_ctor_set(v___x_105_, 1, v___x_115_);
v___x_117_ = v___x_105_;
goto v_reusejp_116_;
}
else
{
lean_object* v_reuseFailAlloc_125_; 
v_reuseFailAlloc_125_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_125_, 0, v_fst_102_);
lean_ctor_set(v_reuseFailAlloc_125_, 1, v___x_115_);
v___x_117_ = v_reuseFailAlloc_125_;
goto v_reusejp_116_;
}
v_reusejp_116_:
{
lean_object* v___x_119_; 
if (v_isShared_101_ == 0)
{
lean_ctor_set(v___x_100_, 1, v___x_117_);
v___x_119_ = v___x_100_;
goto v_reusejp_118_;
}
else
{
lean_object* v_reuseFailAlloc_124_; 
v_reuseFailAlloc_124_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_124_, 0, v_fst_98_);
lean_ctor_set(v_reuseFailAlloc_124_, 1, v___x_117_);
v___x_119_ = v_reuseFailAlloc_124_;
goto v_reusejp_118_;
}
v_reusejp_118_:
{
lean_object* v___x_121_; 
if (v_isShared_97_ == 0)
{
lean_ctor_set(v___x_96_, 1, v___x_119_);
lean_ctor_set(v___x_96_, 0, v___x_114_);
v___x_121_ = v___x_96_;
goto v_reusejp_120_;
}
else
{
lean_object* v_reuseFailAlloc_123_; 
v_reuseFailAlloc_123_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_123_, 0, v___x_114_);
lean_ctor_set(v_reuseFailAlloc_123_, 1, v___x_119_);
v___x_121_ = v_reuseFailAlloc_123_;
goto v_reusejp_120_;
}
v_reusejp_120_:
{
v_a_89_ = v___x_110_;
v_b_90_ = v___x_121_;
goto _start;
}
}
}
}
else
{
lean_object* v___x_126_; lean_object* v___x_127_; lean_object* v___x_129_; 
lean_dec(v_fst_102_);
v___x_126_ = lean_unsigned_to_nat(0u);
v___x_127_ = lean_box(v___x_108_);
if (v_isShared_106_ == 0)
{
lean_ctor_set(v___x_105_, 1, v___x_127_);
lean_ctor_set(v___x_105_, 0, v___x_126_);
v___x_129_ = v___x_105_;
goto v_reusejp_128_;
}
else
{
lean_object* v_reuseFailAlloc_137_; 
v_reuseFailAlloc_137_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_137_, 0, v___x_126_);
lean_ctor_set(v_reuseFailAlloc_137_, 1, v___x_127_);
v___x_129_ = v_reuseFailAlloc_137_;
goto v_reusejp_128_;
}
v_reusejp_128_:
{
lean_object* v___x_131_; 
if (v_isShared_101_ == 0)
{
lean_ctor_set(v___x_100_, 1, v___x_129_);
v___x_131_ = v___x_100_;
goto v_reusejp_130_;
}
else
{
lean_object* v_reuseFailAlloc_136_; 
v_reuseFailAlloc_136_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_136_, 0, v_fst_98_);
lean_ctor_set(v_reuseFailAlloc_136_, 1, v___x_129_);
v___x_131_ = v_reuseFailAlloc_136_;
goto v_reusejp_130_;
}
v_reusejp_130_:
{
lean_object* v___x_133_; 
if (v_isShared_97_ == 0)
{
lean_ctor_set(v___x_96_, 1, v___x_131_);
v___x_133_ = v___x_96_;
goto v_reusejp_132_;
}
else
{
lean_object* v_reuseFailAlloc_135_; 
v_reuseFailAlloc_135_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_135_, 0, v_fst_94_);
lean_ctor_set(v_reuseFailAlloc_135_, 1, v___x_131_);
v___x_133_ = v_reuseFailAlloc_135_;
goto v_reusejp_132_;
}
v_reusejp_132_:
{
v_a_89_ = v___x_110_;
v_b_90_ = v___x_133_;
goto _start;
}
}
}
}
}
else
{
uint32_t v___x_138_; uint8_t v___x_139_; 
v___x_138_ = 46;
v___x_139_ = lean_uint32_dec_eq(v___x_109_, v___x_138_);
if (v___x_139_ == 0)
{
lean_object* v___x_140_; lean_object* v___x_141_; lean_object* v___x_142_; lean_object* v___x_143_; lean_object* v___x_144_; lean_object* v___x_145_; lean_object* v___x_146_; lean_object* v___x_148_; 
v___x_140_ = lean_unsigned_to_nat(10u);
v___x_141_ = lean_nat_mul(v_fst_102_, v___x_140_);
lean_dec(v_fst_102_);
v___x_142_ = lean_uint32_to_nat(v___x_109_);
v___x_143_ = lean_unsigned_to_nat(48u);
v___x_144_ = lean_nat_sub(v___x_142_, v___x_143_);
lean_dec(v___x_142_);
v___x_145_ = lean_nat_add(v___x_141_, v___x_144_);
lean_dec(v___x_144_);
lean_dec(v___x_141_);
v___x_146_ = lean_box(v___x_108_);
if (v_isShared_106_ == 0)
{
lean_ctor_set(v___x_105_, 1, v___x_146_);
lean_ctor_set(v___x_105_, 0, v___x_145_);
v___x_148_ = v___x_105_;
goto v_reusejp_147_;
}
else
{
lean_object* v_reuseFailAlloc_156_; 
v_reuseFailAlloc_156_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_156_, 0, v___x_145_);
lean_ctor_set(v_reuseFailAlloc_156_, 1, v___x_146_);
v___x_148_ = v_reuseFailAlloc_156_;
goto v_reusejp_147_;
}
v_reusejp_147_:
{
lean_object* v___x_150_; 
if (v_isShared_101_ == 0)
{
lean_ctor_set(v___x_100_, 1, v___x_148_);
v___x_150_ = v___x_100_;
goto v_reusejp_149_;
}
else
{
lean_object* v_reuseFailAlloc_155_; 
v_reuseFailAlloc_155_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_155_, 0, v_fst_98_);
lean_ctor_set(v_reuseFailAlloc_155_, 1, v___x_148_);
v___x_150_ = v_reuseFailAlloc_155_;
goto v_reusejp_149_;
}
v_reusejp_149_:
{
lean_object* v___x_152_; 
if (v_isShared_97_ == 0)
{
lean_ctor_set(v___x_96_, 1, v___x_150_);
v___x_152_ = v___x_96_;
goto v_reusejp_151_;
}
else
{
lean_object* v_reuseFailAlloc_154_; 
v_reuseFailAlloc_154_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_154_, 0, v_fst_94_);
lean_ctor_set(v_reuseFailAlloc_154_, 1, v___x_150_);
v___x_152_ = v_reuseFailAlloc_154_;
goto v_reusejp_151_;
}
v_reusejp_151_:
{
v_a_89_ = v___x_110_;
v_b_90_ = v___x_152_;
goto _start;
}
}
}
}
else
{
lean_object* v___x_157_; lean_object* v___x_158_; lean_object* v___x_159_; lean_object* v___x_161_; 
v___x_157_ = lean_array_push(v_fst_98_, v_fst_102_);
v___x_158_ = lean_unsigned_to_nat(0u);
v___x_159_ = lean_box(v___x_108_);
if (v_isShared_106_ == 0)
{
lean_ctor_set(v___x_105_, 1, v___x_159_);
lean_ctor_set(v___x_105_, 0, v___x_158_);
v___x_161_ = v___x_105_;
goto v_reusejp_160_;
}
else
{
lean_object* v_reuseFailAlloc_169_; 
v_reuseFailAlloc_169_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_169_, 0, v___x_158_);
lean_ctor_set(v_reuseFailAlloc_169_, 1, v___x_159_);
v___x_161_ = v_reuseFailAlloc_169_;
goto v_reusejp_160_;
}
v_reusejp_160_:
{
lean_object* v___x_163_; 
if (v_isShared_101_ == 0)
{
lean_ctor_set(v___x_100_, 1, v___x_161_);
lean_ctor_set(v___x_100_, 0, v___x_157_);
v___x_163_ = v___x_100_;
goto v_reusejp_162_;
}
else
{
lean_object* v_reuseFailAlloc_168_; 
v_reuseFailAlloc_168_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_168_, 0, v___x_157_);
lean_ctor_set(v_reuseFailAlloc_168_, 1, v___x_161_);
v___x_163_ = v_reuseFailAlloc_168_;
goto v_reusejp_162_;
}
v_reusejp_162_:
{
lean_object* v___x_165_; 
if (v_isShared_97_ == 0)
{
lean_ctor_set(v___x_96_, 1, v___x_163_);
v___x_165_ = v___x_96_;
goto v_reusejp_164_;
}
else
{
lean_object* v_reuseFailAlloc_167_; 
v_reuseFailAlloc_167_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_167_, 0, v_fst_94_);
lean_ctor_set(v_reuseFailAlloc_167_, 1, v___x_163_);
v___x_165_ = v_reuseFailAlloc_167_;
goto v_reusejp_164_;
}
v_reusejp_164_:
{
v_a_89_ = v___x_110_;
v_b_90_ = v___x_165_;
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
else
{
lean_dec(v_a_89_);
return v_b_90_;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg___boxed(lean_object* v___x_175_, lean_object* v___x_176_, lean_object* v_snd_177_, lean_object* v_a_178_, lean_object* v_b_179_){
_start:
{
lean_object* v_res_180_; 
v_res_180_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg(v___x_175_, v___x_176_, v_snd_177_, v_a_178_, v_b_179_);
lean_dec_ref(v_snd_177_);
lean_dec(v___x_176_);
lean_dec(v___x_175_);
return v_res_180_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg(lean_object* v___x_181_, lean_object* v___x_182_, lean_object* v_a_183_, lean_object* v_b_184_){
_start:
{
uint8_t v_decide_185_; 
v_decide_185_ = lean_nat_dec_eq(v_a_183_, v___x_181_);
if (v_decide_185_ == 0)
{
lean_object* v_fst_186_; lean_object* v_snd_187_; lean_object* v___x_189_; uint8_t v_isShared_190_; uint8_t v_isSharedCheck_210_; 
v_fst_186_ = lean_ctor_get(v_b_184_, 0);
v_snd_187_ = lean_ctor_get(v_b_184_, 1);
v_isSharedCheck_210_ = !lean_is_exclusive(v_b_184_);
if (v_isSharedCheck_210_ == 0)
{
v___x_189_ = v_b_184_;
v_isShared_190_ = v_isSharedCheck_210_;
goto v_resetjp_188_;
}
else
{
lean_inc(v_snd_187_);
lean_inc(v_fst_186_);
lean_dec(v_b_184_);
v___x_189_ = lean_box(0);
v_isShared_190_ = v_isSharedCheck_210_;
goto v_resetjp_188_;
}
v_resetjp_188_:
{
uint32_t v___x_191_; lean_object* v___x_192_; lean_object* v___y_194_; uint32_t v___x_201_; uint8_t v___x_202_; 
v___x_191_ = lean_string_utf8_get_fast(v___x_182_, v_a_183_);
v___x_192_ = lean_string_utf8_next_fast(v___x_182_, v_a_183_);
lean_dec(v_a_183_);
v___x_201_ = 47;
v___x_202_ = lean_uint32_dec_eq(v___x_191_, v___x_201_);
if (v___x_202_ == 0)
{
lean_object* v___x_203_; lean_object* v___x_204_; 
lean_del_object(v___x_189_);
v___x_203_ = lean_string_push(v_snd_187_, v___x_191_);
v___x_204_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_204_, 0, v_fst_186_);
lean_ctor_set(v___x_204_, 1, v___x_203_);
v_a_183_ = v___x_192_;
v_b_184_ = v___x_204_;
goto _start;
}
else
{
if (lean_obj_tag(v_fst_186_) == 0)
{
v___y_194_ = v_snd_187_;
goto v___jp_193_;
}
else
{
lean_object* v_val_206_; lean_object* v___x_207_; lean_object* v___x_208_; lean_object* v___x_209_; 
v_val_206_ = lean_ctor_get(v_fst_186_, 0);
lean_inc(v_val_206_);
lean_dec_ref_known(v_fst_186_, 1);
v___x_207_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__1));
v___x_208_ = lean_string_append(v_val_206_, v___x_207_);
v___x_209_ = lean_string_append(v___x_208_, v_snd_187_);
lean_dec(v_snd_187_);
v___y_194_ = v___x_209_;
goto v___jp_193_;
}
}
v___jp_193_:
{
lean_object* v___x_195_; lean_object* v___x_196_; lean_object* v___x_198_; 
v___x_195_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_195_, 0, v___y_194_);
v___x_196_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_instInhabitedTag_default___closed__0));
if (v_isShared_190_ == 0)
{
lean_ctor_set(v___x_189_, 1, v___x_196_);
lean_ctor_set(v___x_189_, 0, v___x_195_);
v___x_198_ = v___x_189_;
goto v_reusejp_197_;
}
else
{
lean_object* v_reuseFailAlloc_200_; 
v_reuseFailAlloc_200_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_200_, 0, v___x_195_);
lean_ctor_set(v_reuseFailAlloc_200_, 1, v___x_196_);
v___x_198_ = v_reuseFailAlloc_200_;
goto v_reusejp_197_;
}
v_reusejp_197_:
{
v_a_183_ = v___x_192_;
v_b_184_ = v___x_198_;
goto _start;
}
}
}
}
else
{
lean_dec(v_a_183_);
return v_b_184_;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg___boxed(lean_object* v___x_211_, lean_object* v___x_212_, lean_object* v_a_213_, lean_object* v_b_214_){
_start:
{
lean_object* v_res_215_; 
v_res_215_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg(v___x_211_, v___x_212_, v_a_213_, v_b_214_);
lean_dec_ref(v___x_212_);
lean_dec(v___x_211_);
return v_res_215_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f(lean_object* v_s_229_){
_start:
{
lean_object* v___x_230_; lean_object* v___x_231_; uint8_t v___x_232_; 
v___x_230_ = lean_string_utf8_byte_size(v_s_229_);
v___x_231_ = lean_unsigned_to_nat(5u);
v___x_232_ = lean_nat_dec_le(v___x_231_, v___x_230_);
if (v___x_232_ == 0)
{
lean_object* v___x_233_; 
lean_dec_ref(v_s_229_);
v___x_233_ = lean_box(0);
return v___x_233_;
}
else
{
lean_object* v___x_234_; lean_object* v___x_235_; uint8_t v___x_236_; 
v___x_234_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_toString___closed__0));
v___x_235_ = lean_unsigned_to_nat(0u);
v___x_236_ = lean_string_memcmp(v_s_229_, v___x_234_, v___x_235_, v___x_235_, v___x_231_);
if (v___x_236_ == 0)
{
lean_object* v___x_237_; 
lean_dec_ref(v_s_229_);
v___x_237_ = lean_box(0);
return v___x_237_;
}
else
{
lean_object* v___x_238_; lean_object* v___x_239_; lean_object* v___x_240_; lean_object* v___x_241_; lean_object* v___x_242_; lean_object* v___x_243_; lean_object* v___x_244_; lean_object* v___x_245_; lean_object* v_fst_246_; lean_object* v_snd_247_; lean_object* v___x_248_; lean_object* v___x_249_; lean_object* v___x_250_; lean_object* v_fst_251_; lean_object* v_snd_252_; lean_object* v___y_254_; lean_object* v_snd_265_; lean_object* v_snd_266_; uint8_t v___x_267_; 
v___x_238_ = lean_box(0);
v___x_239_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__0));
lean_inc_ref(v_s_229_);
v___x_240_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_240_, 0, v_s_229_);
lean_ctor_set(v___x_240_, 1, v___x_235_);
lean_ctor_set(v___x_240_, 2, v___x_230_);
v___x_241_ = l_String_Slice_Pos_nextn(v___x_240_, v___x_235_, v___x_231_);
lean_dec_ref_known(v___x_240_, 3);
v___x_242_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_242_, 0, v_s_229_);
lean_ctor_set(v___x_242_, 1, v___x_241_);
lean_ctor_set(v___x_242_, 2, v___x_230_);
v___x_243_ = l_String_Slice_toString(v___x_242_);
lean_dec_ref_known(v___x_242_, 3);
v___x_244_ = lean_string_utf8_byte_size(v___x_243_);
v___x_245_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg(v___x_244_, v___x_243_, v___x_235_, v___x_239_);
lean_dec_ref(v___x_243_);
v_fst_246_ = lean_ctor_get(v___x_245_, 0);
lean_inc(v_fst_246_);
v_snd_247_ = lean_ctor_get(v___x_245_, 1);
lean_inc(v_snd_247_);
lean_dec_ref(v___x_245_);
v___x_248_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f___closed__3));
v___x_249_ = lean_string_utf8_byte_size(v_snd_247_);
v___x_250_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg(v___x_230_, v___x_249_, v_snd_247_, v___x_235_, v___x_248_);
lean_dec(v_snd_247_);
v_fst_251_ = lean_ctor_get(v___x_250_, 0);
lean_inc(v_fst_251_);
v_snd_252_ = lean_ctor_get(v___x_250_, 1);
lean_inc(v_snd_252_);
lean_dec_ref(v___x_250_);
v_snd_265_ = lean_ctor_get(v_snd_252_, 1);
v_snd_266_ = lean_ctor_get(v_snd_265_, 1);
v___x_267_ = lean_unbox(v_snd_266_);
if (v___x_267_ == 0)
{
lean_object* v_fst_268_; 
v_fst_268_ = lean_ctor_get(v_snd_252_, 0);
lean_inc(v_fst_268_);
lean_dec(v_snd_252_);
v___y_254_ = v_fst_268_;
goto v___jp_253_;
}
else
{
lean_object* v_fst_269_; lean_object* v_fst_270_; lean_object* v___x_271_; 
lean_inc(v_snd_265_);
v_fst_269_ = lean_ctor_get(v_snd_252_, 0);
lean_inc(v_fst_269_);
lean_dec(v_snd_252_);
v_fst_270_ = lean_ctor_get(v_snd_265_, 0);
lean_inc(v_fst_270_);
lean_dec(v_snd_265_);
v___x_271_ = lean_array_push(v_fst_269_, v_fst_270_);
v___y_254_ = v___x_271_;
goto v___jp_253_;
}
v___jp_253_:
{
if (lean_obj_tag(v_fst_246_) == 0)
{
lean_dec_ref(v___y_254_);
lean_dec(v_fst_251_);
return v___x_238_;
}
else
{
lean_object* v_val_255_; lean_object* v___x_257_; uint8_t v_isShared_258_; uint8_t v_isSharedCheck_264_; 
v_val_255_ = lean_ctor_get(v_fst_246_, 0);
v_isSharedCheck_264_ = !lean_is_exclusive(v_fst_246_);
if (v_isSharedCheck_264_ == 0)
{
v___x_257_ = v_fst_246_;
v_isShared_258_ = v_isSharedCheck_264_;
goto v_resetjp_256_;
}
else
{
lean_inc(v_val_255_);
lean_dec(v_fst_246_);
v___x_257_ = lean_box(0);
v_isShared_258_ = v_isSharedCheck_264_;
goto v_resetjp_256_;
}
v_resetjp_256_:
{
lean_object* v___x_259_; lean_object* v___x_260_; lean_object* v___x_262_; 
v___x_259_ = l_String_toName(v_val_255_);
v___x_260_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_260_, 0, v___x_259_);
lean_ctor_set(v___x_260_, 1, v_fst_251_);
lean_ctor_set(v___x_260_, 2, v___y_254_);
if (v_isShared_258_ == 0)
{
lean_ctor_set(v___x_257_, 0, v___x_260_);
v___x_262_ = v___x_257_;
goto v_reusejp_261_;
}
else
{
lean_object* v_reuseFailAlloc_263_; 
v_reuseFailAlloc_263_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_263_, 0, v___x_260_);
v___x_262_ = v_reuseFailAlloc_263_;
goto v_reusejp_261_;
}
v_reusejp_261_:
{
return v___x_262_;
}
}
}
}
}
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0(lean_object* v___x_272_, lean_object* v___x_273_, lean_object* v___x_274_, lean_object* v_inst_275_, lean_object* v_R_276_, lean_object* v_a_277_, lean_object* v_b_278_, lean_object* v_c_279_){
_start:
{
lean_object* v___x_280_; 
v___x_280_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___redArg(v___x_273_, v___x_274_, v_a_277_, v_b_278_);
return v___x_280_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0___boxed(lean_object* v___x_281_, lean_object* v___x_282_, lean_object* v___x_283_, lean_object* v_inst_284_, lean_object* v_R_285_, lean_object* v_a_286_, lean_object* v_b_287_, lean_object* v_c_288_){
_start:
{
lean_object* v_res_289_; 
v_res_289_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__0(v___x_281_, v___x_282_, v___x_283_, v_inst_284_, v_R_285_, v_a_286_, v_b_287_, v_c_288_);
lean_dec_ref(v___x_283_);
lean_dec(v___x_282_);
lean_dec_ref(v___x_281_);
return v_res_289_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1(lean_object* v___x_290_, lean_object* v___x_291_, lean_object* v___x_292_, lean_object* v_snd_293_, lean_object* v_inst_294_, lean_object* v_R_295_, lean_object* v_a_296_, lean_object* v_b_297_, lean_object* v_c_298_){
_start:
{
lean_object* v___x_299_; 
v___x_299_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___redArg(v___x_290_, v___x_292_, v_snd_293_, v_a_296_, v_b_297_);
return v___x_299_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1___boxed(lean_object* v___x_300_, lean_object* v___x_301_, lean_object* v___x_302_, lean_object* v_snd_303_, lean_object* v_inst_304_, lean_object* v_R_305_, lean_object* v_a_306_, lean_object* v_b_307_, lean_object* v_c_308_){
_start:
{
lean_object* v_res_309_; 
v_res_309_ = l_WellFounded_opaqueFix_u2083___at___00Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f_spec__1(v___x_300_, v___x_301_, v___x_302_, v_snd_303_, v_inst_304_, v_R_305_, v_a_306_, v_b_307_, v_c_308_);
lean_dec_ref(v_snd_303_);
lean_dec(v___x_302_);
lean_dec_ref(v___x_301_);
lean_dec(v___x_300_);
return v_res_309_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0(lean_object* v_as_310_, size_t v_i_311_, size_t v_stop_312_, lean_object* v_b_313_){
_start:
{
lean_object* v___y_315_; uint8_t v___x_319_; 
v___x_319_ = lean_usize_dec_eq(v_i_311_, v_stop_312_);
if (v___x_319_ == 0)
{
if (lean_obj_tag(v_b_313_) == 2)
{
lean_object* v_kids_320_; lean_object* v___x_321_; lean_object* v___x_322_; uint8_t v___x_323_; 
v_kids_320_ = lean_ctor_get(v_b_313_, 0);
v___x_321_ = lean_array_uget_borrowed(v_as_310_, v_i_311_);
v___x_322_ = lean_array_get_size(v_kids_320_);
v___x_323_ = lean_nat_dec_lt(v___x_321_, v___x_322_);
if (v___x_323_ == 0)
{
lean_object* v___x_324_; 
v___x_324_ = lean_box(0);
v___y_315_ = v___x_324_;
goto v___jp_314_;
}
else
{
lean_object* v___x_325_; 
v___x_325_ = lean_array_fget_borrowed(v_kids_320_, v___x_321_);
v___y_315_ = v___x_325_;
goto v___jp_314_;
}
}
else
{
lean_object* v___x_326_; 
v___x_326_ = lean_box(0);
v___y_315_ = v___x_326_;
goto v___jp_314_;
}
}
else
{
lean_inc(v_b_313_);
return v_b_313_;
}
v___jp_314_:
{
size_t v___x_316_; size_t v___x_317_; 
v___x_316_ = ((size_t)1ULL);
v___x_317_ = lean_usize_add(v_i_311_, v___x_316_);
v_i_311_ = v___x_317_;
v_b_313_ = v___y_315_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0___boxed(lean_object* v_as_327_, lean_object* v_i_328_, lean_object* v_stop_329_, lean_object* v_b_330_){
_start:
{
size_t v_i_boxed_331_; size_t v_stop_boxed_332_; lean_object* v_res_333_; 
v_i_boxed_331_ = lean_unbox_usize(v_i_328_);
lean_dec(v_i_328_);
v_stop_boxed_332_ = lean_unbox_usize(v_stop_329_);
lean_dec(v_stop_329_);
v_res_333_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0(v_as_327_, v_i_boxed_331_, v_stop_boxed_332_, v_b_330_);
lean_dec(v_b_330_);
lean_dec_ref(v_as_327_);
return v_res_333_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg(lean_object* v_val_334_, lean_object* v___x_335_, lean_object* v___x_336_, lean_object* v_n_337_, lean_object* v_j_338_, lean_object* v_a_339_){
_start:
{
lean_object* v_zero_340_; uint8_t v_isZero_341_; 
v_zero_340_ = lean_unsigned_to_nat(0u);
v_isZero_341_ = lean_nat_dec_eq(v_j_338_, v_zero_340_);
if (v_isZero_341_ == 1)
{
lean_dec(v_j_338_);
return v_a_339_;
}
else
{
lean_object* v_binderNames_342_; lean_object* v___x_343_; lean_object* v_one_344_; lean_object* v_n_345_; lean_object* v___x_346_; lean_object* v___x_347_; lean_object* v___x_348_; uint8_t v___x_349_; 
v_binderNames_342_ = lean_ctor_get(v_val_334_, 1);
v___x_343_ = lean_box(0);
v_one_344_ = lean_unsigned_to_nat(1u);
v_n_345_ = lean_nat_sub(v_j_338_, v_one_344_);
v___x_346_ = lean_nat_sub(v_n_337_, v_j_338_);
lean_dec(v_j_338_);
v___x_347_ = lean_array_get_borrowed(v___x_343_, v_binderNames_342_, v___x_346_);
lean_inc(v___x_347_);
v___x_348_ = l_Lean_Compiler_LCNF_Uniqueness_binderLabel(v___x_347_, v___x_346_);
v___x_349_ = lean_string_dec_eq(v___x_348_, v___x_335_);
lean_dec_ref(v___x_348_);
if (v___x_349_ == 0)
{
lean_dec(v___x_346_);
v_j_338_ = v_n_345_;
goto _start;
}
else
{
lean_object* v___x_351_; lean_object* v___x_352_; lean_object* v___x_353_; 
lean_dec(v_a_339_);
v___x_351_ = lean_box(0);
v___x_352_ = lean_array_get_borrowed(v___x_351_, v___x_336_, v___x_346_);
lean_dec(v___x_346_);
lean_inc(v___x_352_);
v___x_353_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_353_, 0, v___x_352_);
v_j_338_ = v_n_345_;
v_a_339_ = v___x_353_;
goto _start;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg___boxed(lean_object* v_val_355_, lean_object* v___x_356_, lean_object* v___x_357_, lean_object* v_n_358_, lean_object* v_j_359_, lean_object* v_a_360_){
_start:
{
lean_object* v_res_361_; 
v_res_361_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg(v_val_355_, v___x_356_, v___x_357_, v_n_358_, v_j_359_, v_a_360_);
lean_dec(v_n_358_);
lean_dec_ref(v___x_357_);
lean_dec_ref(v___x_356_);
lean_dec_ref(v_val_355_);
return v_res_361_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f(lean_object* v_t_362_, lean_object* v_a_363_, lean_object* v_a_364_){
_start:
{
lean_object* v_decl_366_; lean_object* v_label_367_; lean_object* v_path_368_; lean_object* v___x_369_; 
v_decl_366_ = lean_ctor_get(v_t_362_, 0);
lean_inc(v_decl_366_);
v_label_367_ = lean_ctor_get(v_t_362_, 1);
lean_inc_ref(v_label_367_);
v_path_368_ = lean_ctor_get(v_t_362_, 2);
lean_inc_ref(v_path_368_);
lean_dec_ref(v_t_362_);
v___x_369_ = l_Lean_Compiler_LCNF_Uniqueness_getContract_x3f(v_decl_366_, v_a_363_, v_a_364_);
if (lean_obj_tag(v___x_369_) == 0)
{
lean_object* v_a_370_; lean_object* v___x_372_; uint8_t v_isShared_373_; uint8_t v_isSharedCheck_406_; 
v_a_370_ = lean_ctor_get(v___x_369_, 0);
v_isSharedCheck_406_ = !lean_is_exclusive(v___x_369_);
if (v_isSharedCheck_406_ == 0)
{
v___x_372_ = v___x_369_;
v_isShared_373_ = v_isSharedCheck_406_;
goto v_resetjp_371_;
}
else
{
lean_inc(v_a_370_);
lean_dec(v___x_369_);
v___x_372_ = lean_box(0);
v_isShared_373_ = v_isSharedCheck_406_;
goto v_resetjp_371_;
}
v_resetjp_371_:
{
lean_object* v___y_375_; lean_object* v_val_381_; 
if (lean_obj_tag(v_a_370_) == 1)
{
lean_object* v_val_388_; lean_object* v___x_390_; uint8_t v_isShared_391_; uint8_t v_isSharedCheck_403_; 
v_val_388_ = lean_ctor_get(v_a_370_, 0);
v_isSharedCheck_403_ = !lean_is_exclusive(v_a_370_);
if (v_isSharedCheck_403_ == 0)
{
v___x_390_ = v_a_370_;
v_isShared_391_ = v_isSharedCheck_403_;
goto v_resetjp_389_;
}
else
{
lean_inc(v_val_388_);
lean_dec(v_a_370_);
v___x_390_ = lean_box(0);
v_isShared_391_ = v_isSharedCheck_403_;
goto v_resetjp_389_;
}
v_resetjp_389_:
{
lean_object* v___x_392_; uint8_t v___x_393_; 
v___x_392_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_Tag_ofResult___closed__0));
v___x_393_ = lean_string_dec_eq(v_label_367_, v___x_392_);
if (v___x_393_ == 0)
{
lean_object* v_params_394_; lean_object* v___x_395_; lean_object* v___x_396_; lean_object* v___x_397_; 
v_params_394_ = lean_ctor_get(v_val_388_, 0);
lean_inc_ref(v_params_394_);
v___x_395_ = lean_array_get_size(v_params_394_);
v___x_396_ = lean_box(0);
v___x_397_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg(v_val_388_, v_label_367_, v_params_394_, v___x_395_, v___x_395_, v___x_396_);
lean_dec_ref(v_params_394_);
lean_dec_ref(v_label_367_);
lean_dec(v_val_388_);
if (lean_obj_tag(v___x_397_) == 0)
{
lean_object* v___x_399_; 
lean_del_object(v___x_372_);
lean_dec_ref(v_path_368_);
if (v_isShared_391_ == 0)
{
lean_ctor_set_tag(v___x_390_, 0);
lean_ctor_set(v___x_390_, 0, v___x_397_);
v___x_399_ = v___x_390_;
goto v_reusejp_398_;
}
else
{
lean_object* v_reuseFailAlloc_400_; 
v_reuseFailAlloc_400_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_400_, 0, v___x_397_);
v___x_399_ = v_reuseFailAlloc_400_;
goto v_reusejp_398_;
}
v_reusejp_398_:
{
return v___x_399_;
}
}
else
{
lean_object* v_val_401_; 
lean_del_object(v___x_390_);
v_val_401_ = lean_ctor_get(v___x_397_, 0);
lean_inc(v_val_401_);
lean_dec_ref_known(v___x_397_, 1);
v_val_381_ = v_val_401_;
goto v___jp_380_;
}
}
else
{
lean_object* v_result_402_; 
lean_del_object(v___x_390_);
lean_dec_ref(v_label_367_);
v_result_402_ = lean_ctor_get(v_val_388_, 3);
lean_inc(v_result_402_);
lean_dec(v_val_388_);
v_val_381_ = v_result_402_;
goto v___jp_380_;
}
}
}
else
{
lean_object* v___x_404_; lean_object* v___x_405_; 
lean_del_object(v___x_372_);
lean_dec(v_a_370_);
lean_dec_ref(v_path_368_);
lean_dec_ref(v_label_367_);
v___x_404_ = lean_box(0);
v___x_405_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_405_, 0, v___x_404_);
return v___x_405_;
}
v___jp_374_:
{
lean_object* v___x_376_; lean_object* v___x_378_; 
v___x_376_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_376_, 0, v___y_375_);
if (v_isShared_373_ == 0)
{
lean_ctor_set(v___x_372_, 0, v___x_376_);
v___x_378_ = v___x_372_;
goto v_reusejp_377_;
}
else
{
lean_object* v_reuseFailAlloc_379_; 
v_reuseFailAlloc_379_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_379_, 0, v___x_376_);
v___x_378_ = v_reuseFailAlloc_379_;
goto v_reusejp_377_;
}
v_reusejp_377_:
{
return v___x_378_;
}
}
v___jp_380_:
{
lean_object* v___x_382_; lean_object* v___x_383_; uint8_t v___x_384_; 
v___x_382_ = lean_unsigned_to_nat(0u);
v___x_383_ = lean_array_get_size(v_path_368_);
v___x_384_ = lean_nat_dec_lt(v___x_382_, v___x_383_);
if (v___x_384_ == 0)
{
lean_dec_ref(v_path_368_);
v___y_375_ = v_val_381_;
goto v___jp_374_;
}
else
{
size_t v___x_385_; size_t v___x_386_; lean_object* v___x_387_; 
v___x_385_ = ((size_t)0ULL);
v___x_386_ = lean_usize_of_nat(v___x_383_);
v___x_387_ = l___private_Init_Data_Array_Basic_0__Array_foldlMUnsafe_fold___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__0(v_path_368_, v___x_385_, v___x_386_, v_val_381_);
lean_dec(v_val_381_);
lean_dec_ref(v_path_368_);
v___y_375_ = v___x_387_;
goto v___jp_374_;
}
}
}
}
else
{
lean_object* v_a_407_; lean_object* v___x_409_; uint8_t v_isShared_410_; uint8_t v_isSharedCheck_414_; 
lean_dec_ref(v_path_368_);
lean_dec_ref(v_label_367_);
v_a_407_ = lean_ctor_get(v___x_369_, 0);
v_isSharedCheck_414_ = !lean_is_exclusive(v___x_369_);
if (v_isSharedCheck_414_ == 0)
{
v___x_409_ = v___x_369_;
v_isShared_410_ = v_isSharedCheck_414_;
goto v_resetjp_408_;
}
else
{
lean_inc(v_a_407_);
lean_dec(v___x_369_);
v___x_409_ = lean_box(0);
v_isShared_410_ = v_isSharedCheck_414_;
goto v_resetjp_408_;
}
v_resetjp_408_:
{
lean_object* v___x_412_; 
if (v_isShared_410_ == 0)
{
v___x_412_ = v___x_409_;
goto v_reusejp_411_;
}
else
{
lean_object* v_reuseFailAlloc_413_; 
v_reuseFailAlloc_413_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_413_, 0, v_a_407_);
v___x_412_ = v_reuseFailAlloc_413_;
goto v_reusejp_411_;
}
v_reusejp_411_:
{
return v___x_412_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f___boxed(lean_object* v_t_415_, lean_object* v_a_416_, lean_object* v_a_417_, lean_object* v_a_418_){
_start:
{
lean_object* v_res_419_; 
v_res_419_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f(v_t_415_, v_a_416_, v_a_417_);
lean_dec(v_a_417_);
lean_dec_ref(v_a_416_);
return v_res_419_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1(lean_object* v_val_420_, lean_object* v___x_421_, lean_object* v___x_422_, lean_object* v_n_423_, lean_object* v_j_424_, lean_object* v_a_425_, lean_object* v_a_426_){
_start:
{
lean_object* v___x_427_; 
v___x_427_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___redArg(v_val_420_, v___x_421_, v___x_422_, v_n_423_, v_j_424_, v_a_426_);
return v___x_427_;
}
}
LEAN_EXPORT lean_object* l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1___boxed(lean_object* v_val_428_, lean_object* v___x_429_, lean_object* v___x_430_, lean_object* v_n_431_, lean_object* v_j_432_, lean_object* v_a_433_, lean_object* v_a_434_){
_start:
{
lean_object* v_res_435_; 
v_res_435_ = l___private_Init_Data_Nat_Fold_0__Nat_foldTR_loop___at___00Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f_spec__1(v_val_428_, v___x_429_, v___x_430_, v_n_431_, v_j_432_, v_a_433_, v_a_434_);
lean_dec(v_n_431_);
lean_dec_ref(v___x_430_);
lean_dec_ref(v___x_429_);
lean_dec_ref(v_val_428_);
return v_res_435_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0(void){
_start:
{
lean_object* v___x_436_; 
v___x_436_ = l_Lean_PersistentHashMap_mkEmptyEntriesArray___redArg();
return v___x_436_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1(void){
_start:
{
lean_object* v___x_437_; lean_object* v___x_438_; 
v___x_437_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0, &l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__0);
v___x_438_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_438_, 0, v___x_437_);
return v___x_438_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2(void){
_start:
{
lean_object* v___x_439_; lean_object* v___x_440_; lean_object* v___x_441_; 
v___x_439_ = lean_unsigned_to_nat(32u);
v___x_440_ = lean_mk_empty_array_with_capacity(v___x_439_);
v___x_441_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_441_, 0, v___x_440_);
return v___x_441_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3(void){
_start:
{
size_t v___x_442_; lean_object* v___x_443_; lean_object* v___x_444_; lean_object* v___x_445_; lean_object* v___x_446_; lean_object* v___x_447_; 
v___x_442_ = ((size_t)5ULL);
v___x_443_ = lean_unsigned_to_nat(0u);
v___x_444_ = lean_unsigned_to_nat(32u);
v___x_445_ = lean_mk_empty_array_with_capacity(v___x_444_);
v___x_446_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2, &l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__2);
v___x_447_ = lean_alloc_ctor(0, 4, sizeof(size_t)*1);
lean_ctor_set(v___x_447_, 0, v___x_446_);
lean_ctor_set(v___x_447_, 1, v___x_445_);
lean_ctor_set(v___x_447_, 2, v___x_443_);
lean_ctor_set(v___x_447_, 3, v___x_443_);
lean_ctor_set_usize(v___x_447_, 4, v___x_442_);
return v___x_447_;
}
}
static lean_object* _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4(void){
_start:
{
lean_object* v___x_448_; lean_object* v___x_449_; lean_object* v___x_450_; lean_object* v___x_451_; 
v___x_448_ = lean_box(1);
v___x_449_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3, &l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__3);
v___x_450_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1, &l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__1);
v___x_451_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_451_, 0, v___x_450_);
lean_ctor_set(v___x_451_, 1, v___x_449_);
lean_ctor_set(v___x_451_, 2, v___x_448_);
return v___x_451_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel(lean_object* v_type_452_, lean_object* v_a_453_, lean_object* v_a_454_, lean_object* v_a_455_, lean_object* v_a_456_){
_start:
{
lean_object* v___x_458_; lean_object* v___x_459_; 
v___x_458_ = lean_obj_once(&l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4, &l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4_once, _init_l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___closed__4);
v___x_459_ = l_Lean_Compiler_LCNF_InferType_Pure_getLevel_x3f(v_type_452_, v___x_458_, v_a_453_, v_a_454_, v_a_455_, v_a_456_);
if (lean_obj_tag(v___x_459_) == 0)
{
lean_object* v_a_460_; lean_object* v___x_462_; uint8_t v_isShared_463_; uint8_t v_isSharedCheck_478_; 
v_a_460_ = lean_ctor_get(v___x_459_, 0);
v_isSharedCheck_478_ = !lean_is_exclusive(v___x_459_);
if (v_isSharedCheck_478_ == 0)
{
v___x_462_ = v___x_459_;
v_isShared_463_ = v_isSharedCheck_478_;
goto v_resetjp_461_;
}
else
{
lean_inc(v_a_460_);
lean_dec(v___x_459_);
v___x_462_ = lean_box(0);
v_isShared_463_ = v_isSharedCheck_478_;
goto v_resetjp_461_;
}
v_resetjp_461_:
{
if (lean_obj_tag(v_a_460_) == 0)
{
lean_object* v___x_464_; lean_object* v___x_466_; 
v___x_464_ = lean_box(0);
if (v_isShared_463_ == 0)
{
lean_ctor_set(v___x_462_, 0, v___x_464_);
v___x_466_ = v___x_462_;
goto v_reusejp_465_;
}
else
{
lean_object* v_reuseFailAlloc_467_; 
v_reuseFailAlloc_467_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_467_, 0, v___x_464_);
v___x_466_ = v_reuseFailAlloc_467_;
goto v_reusejp_465_;
}
v_reusejp_465_:
{
return v___x_466_;
}
}
else
{
lean_object* v_val_468_; lean_object* v___x_469_; 
v_val_468_ = lean_ctor_get(v_a_460_, 0);
lean_inc(v_val_468_);
lean_dec_ref_known(v_a_460_, 1);
v___x_469_ = l_Lean_Level_dec(v_val_468_);
lean_dec(v_val_468_);
if (lean_obj_tag(v___x_469_) == 0)
{
lean_object* v___x_470_; lean_object* v___x_472_; 
v___x_470_ = lean_box(0);
if (v_isShared_463_ == 0)
{
lean_ctor_set(v___x_462_, 0, v___x_470_);
v___x_472_ = v___x_462_;
goto v_reusejp_471_;
}
else
{
lean_object* v_reuseFailAlloc_473_; 
v_reuseFailAlloc_473_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_473_, 0, v___x_470_);
v___x_472_ = v_reuseFailAlloc_473_;
goto v_reusejp_471_;
}
v_reusejp_471_:
{
return v___x_472_;
}
}
else
{
lean_object* v_val_474_; lean_object* v___x_476_; 
v_val_474_ = lean_ctor_get(v___x_469_, 0);
lean_inc(v_val_474_);
lean_dec_ref_known(v___x_469_, 1);
if (v_isShared_463_ == 0)
{
lean_ctor_set(v___x_462_, 0, v_val_474_);
v___x_476_ = v___x_462_;
goto v_reusejp_475_;
}
else
{
lean_object* v_reuseFailAlloc_477_; 
v_reuseFailAlloc_477_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_477_, 0, v_val_474_);
v___x_476_ = v_reuseFailAlloc_477_;
goto v_reusejp_475_;
}
v_reusejp_475_:
{
return v___x_476_;
}
}
}
}
}
else
{
lean_object* v_a_479_; lean_object* v___x_481_; uint8_t v_isShared_482_; uint8_t v_isSharedCheck_486_; 
v_a_479_ = lean_ctor_get(v___x_459_, 0);
v_isSharedCheck_486_ = !lean_is_exclusive(v___x_459_);
if (v_isSharedCheck_486_ == 0)
{
v___x_481_ = v___x_459_;
v_isShared_482_ = v_isSharedCheck_486_;
goto v_resetjp_480_;
}
else
{
lean_inc(v_a_479_);
lean_dec(v___x_459_);
v___x_481_ = lean_box(0);
v_isShared_482_ = v_isSharedCheck_486_;
goto v_resetjp_480_;
}
v_resetjp_480_:
{
lean_object* v___x_484_; 
if (v_isShared_482_ == 0)
{
v___x_484_ = v___x_481_;
goto v_reusejp_483_;
}
else
{
lean_object* v_reuseFailAlloc_485_; 
v_reuseFailAlloc_485_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_485_, 0, v_a_479_);
v___x_484_ = v_reuseFailAlloc_485_;
goto v_reusejp_483_;
}
v_reusejp_483_:
{
return v___x_484_;
}
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel___boxed(lean_object* v_type_487_, lean_object* v_a_488_, lean_object* v_a_489_, lean_object* v_a_490_, lean_object* v_a_491_, lean_object* v_a_492_){
_start:
{
lean_object* v_res_493_; 
v_res_493_ = l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel(v_type_487_, v_a_488_, v_a_489_, v_a_490_, v_a_491_);
lean_dec(v_a_491_);
lean_dec_ref(v_a_490_);
lean_dec(v_a_489_);
lean_dec_ref(v_a_488_);
return v_res_493_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(lean_object* v_tag_500_, lean_object* v_y_501_, lean_object* v_type_502_, lean_object* v_a_503_, lean_object* v_a_504_, lean_object* v_a_505_, lean_object* v_a_506_){
_start:
{
uint8_t v___x_508_; lean_object* v___x_509_; lean_object* v___x_510_; lean_object* v___x_511_; lean_object* v___x_512_; lean_object* v___x_513_; 
v___x_508_ = 0;
v___x_509_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_toString(v_tag_500_);
v___x_510_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_510_, 0, v___x_509_);
v___x_511_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_511_, 0, v___x_510_);
v___x_512_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__1));
v___x_513_ = l_Lean_Compiler_LCNF_mkAuxLetDecl(v___x_508_, v___x_511_, v___x_512_, v_a_503_, v_a_504_, v_a_505_, v_a_506_);
if (lean_obj_tag(v___x_513_) == 0)
{
lean_object* v_a_514_; lean_object* v___x_515_; 
v_a_514_ = lean_ctor_get(v___x_513_, 0);
lean_inc(v_a_514_);
lean_dec_ref_known(v___x_513_, 1);
lean_inc_ref(v_type_502_);
v___x_515_ = l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_typeLevel(v_type_502_, v_a_503_, v_a_504_, v_a_505_, v_a_506_);
if (lean_obj_tag(v___x_515_) == 0)
{
lean_object* v_a_516_; lean_object* v___x_518_; uint8_t v_isShared_519_; uint8_t v_isSharedCheck_537_; 
v_a_516_ = lean_ctor_get(v___x_515_, 0);
v_isSharedCheck_537_ = !lean_is_exclusive(v___x_515_);
if (v_isSharedCheck_537_ == 0)
{
v___x_518_ = v___x_515_;
v_isShared_519_ = v_isSharedCheck_537_;
goto v_resetjp_517_;
}
else
{
lean_inc(v_a_516_);
lean_dec(v___x_515_);
v___x_518_ = lean_box(0);
v_isShared_519_ = v_isSharedCheck_537_;
goto v_resetjp_517_;
}
v_resetjp_517_:
{
lean_object* v_fvarId_520_; lean_object* v___x_521_; lean_object* v___x_522_; lean_object* v___x_523_; lean_object* v___x_524_; lean_object* v___x_525_; lean_object* v___x_526_; lean_object* v___x_527_; lean_object* v___x_528_; lean_object* v___x_529_; lean_object* v___x_530_; lean_object* v___x_531_; lean_object* v___x_532_; lean_object* v___x_533_; lean_object* v___x_535_; 
v_fvarId_520_ = lean_ctor_get(v_a_514_, 0);
v___x_521_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__3));
v___x_522_ = lean_box(0);
v___x_523_ = lean_alloc_ctor(1, 2, 0);
lean_ctor_set(v___x_523_, 0, v_a_516_);
lean_ctor_set(v___x_523_, 1, v___x_522_);
v___x_524_ = lean_alloc_ctor(2, 1, 0);
lean_ctor_set(v___x_524_, 0, v_type_502_);
lean_inc(v_fvarId_520_);
v___x_525_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_525_, 0, v_fvarId_520_);
v___x_526_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_526_, 0, v_y_501_);
v___x_527_ = lean_unsigned_to_nat(3u);
v___x_528_ = lean_mk_empty_array_with_capacity(v___x_527_);
v___x_529_ = lean_array_push(v___x_528_, v___x_524_);
v___x_530_ = lean_array_push(v___x_529_, v___x_525_);
v___x_531_ = lean_array_push(v___x_530_, v___x_526_);
v___x_532_ = lean_alloc_ctor(3, 3, 0);
lean_ctor_set(v___x_532_, 0, v___x_521_);
lean_ctor_set(v___x_532_, 1, v___x_523_);
lean_ctor_set(v___x_532_, 2, v___x_531_);
v___x_533_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_533_, 0, v_a_514_);
lean_ctor_set(v___x_533_, 1, v___x_532_);
if (v_isShared_519_ == 0)
{
lean_ctor_set(v___x_518_, 0, v___x_533_);
v___x_535_ = v___x_518_;
goto v_reusejp_534_;
}
else
{
lean_object* v_reuseFailAlloc_536_; 
v_reuseFailAlloc_536_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_536_, 0, v___x_533_);
v___x_535_ = v_reuseFailAlloc_536_;
goto v_reusejp_534_;
}
v_reusejp_534_:
{
return v___x_535_;
}
}
}
else
{
lean_object* v_a_538_; lean_object* v___x_540_; uint8_t v_isShared_541_; uint8_t v_isSharedCheck_545_; 
lean_dec(v_a_514_);
lean_dec_ref(v_type_502_);
lean_dec(v_y_501_);
v_a_538_ = lean_ctor_get(v___x_515_, 0);
v_isSharedCheck_545_ = !lean_is_exclusive(v___x_515_);
if (v_isSharedCheck_545_ == 0)
{
v___x_540_ = v___x_515_;
v_isShared_541_ = v_isSharedCheck_545_;
goto v_resetjp_539_;
}
else
{
lean_inc(v_a_538_);
lean_dec(v___x_515_);
v___x_540_ = lean_box(0);
v_isShared_541_ = v_isSharedCheck_545_;
goto v_resetjp_539_;
}
v_resetjp_539_:
{
lean_object* v___x_543_; 
if (v_isShared_541_ == 0)
{
v___x_543_ = v___x_540_;
goto v_reusejp_542_;
}
else
{
lean_object* v_reuseFailAlloc_544_; 
v_reuseFailAlloc_544_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_544_, 0, v_a_538_);
v___x_543_ = v_reuseFailAlloc_544_;
goto v_reusejp_542_;
}
v_reusejp_542_:
{
return v___x_543_;
}
}
}
}
else
{
lean_object* v_a_546_; lean_object* v___x_548_; uint8_t v_isShared_549_; uint8_t v_isSharedCheck_553_; 
lean_dec_ref(v_type_502_);
lean_dec(v_y_501_);
v_a_546_ = lean_ctor_get(v___x_513_, 0);
v_isSharedCheck_553_ = !lean_is_exclusive(v___x_513_);
if (v_isSharedCheck_553_ == 0)
{
v___x_548_ = v___x_513_;
v_isShared_549_ = v_isSharedCheck_553_;
goto v_resetjp_547_;
}
else
{
lean_inc(v_a_546_);
lean_dec(v___x_513_);
v___x_548_ = lean_box(0);
v_isShared_549_ = v_isSharedCheck_553_;
goto v_resetjp_547_;
}
v_resetjp_547_:
{
lean_object* v___x_551_; 
if (v_isShared_549_ == 0)
{
v___x_551_ = v___x_548_;
goto v_reusejp_550_;
}
else
{
lean_object* v_reuseFailAlloc_552_; 
v_reuseFailAlloc_552_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_552_, 0, v_a_546_);
v___x_551_ = v_reuseFailAlloc_552_;
goto v_reusejp_550_;
}
v_reusejp_550_:
{
return v___x_551_;
}
}
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___boxed(lean_object* v_tag_554_, lean_object* v_y_555_, lean_object* v_type_556_, lean_object* v_a_557_, lean_object* v_a_558_, lean_object* v_a_559_, lean_object* v_a_560_, lean_object* v_a_561_){
_start:
{
lean_object* v_res_562_; 
v_res_562_ = l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(v_tag_554_, v_y_555_, v_type_556_, v_a_557_, v_a_558_, v_a_559_, v_a_560_);
lean_dec(v_a_560_);
lean_dec_ref(v_a_559_);
lean_dec(v_a_558_);
lean_dec_ref(v_a_557_);
return v_res_562_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg(lean_object* v_val_563_, lean_object* v_kids_564_, lean_object* v_upperBound_565_, lean_object* v_val_566_, lean_object* v_val_567_, lean_object* v_a_568_, lean_object* v_b_569_){
_start:
{
lean_object* v_a_572_; lean_object* v___y_577_; lean_object* v___y_578_; lean_object* v_val_588_; uint8_t v___x_593_; 
v___x_593_ = lean_nat_dec_lt(v_a_568_, v_upperBound_565_);
if (v___x_593_ == 0)
{
lean_object* v___x_594_; 
lean_dec(v_a_568_);
lean_dec_ref(v_val_563_);
v___x_594_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_594_, 0, v_b_569_);
return v___x_594_;
}
else
{
lean_object* v___x_595_; uint8_t v___x_596_; 
v___x_595_ = lean_array_get_size(v_val_566_);
v___x_596_ = lean_nat_dec_lt(v_a_568_, v___x_595_);
if (v___x_596_ == 0)
{
v_a_572_ = v_b_569_;
goto v___jp_571_;
}
else
{
lean_object* v___x_597_; 
v___x_597_ = lean_array_fget_borrowed(v_val_566_, v_a_568_);
switch(lean_obj_tag(v___x_597_))
{
case 0:
{
lean_object* v_i_598_; 
v_i_598_ = lean_ctor_get(v___x_597_, 0);
lean_inc(v_i_598_);
v_val_588_ = v_i_598_;
goto v___jp_587_;
}
case 1:
{
lean_object* v_k_599_; lean_object* v_numParams_600_; lean_object* v___x_601_; 
v_k_599_ = lean_ctor_get(v___x_597_, 0);
v_numParams_600_ = lean_ctor_get(v_val_567_, 0);
v___x_601_ = lean_nat_add(v_numParams_600_, v_k_599_);
v_val_588_ = v___x_601_;
goto v___jp_587_;
}
default: 
{
v_a_572_ = v_b_569_;
goto v___jp_571_;
}
}
}
}
v___jp_571_:
{
lean_object* v___x_573_; lean_object* v___x_574_; 
v___x_573_ = lean_unsigned_to_nat(1u);
v___x_574_ = lean_nat_add(v_a_568_, v___x_573_);
lean_dec(v_a_568_);
v_a_568_ = v___x_574_;
v_b_569_ = v_a_572_;
goto _start;
}
v___jp_576_:
{
uint8_t v___x_579_; 
v___x_579_ = l_Lean_Compiler_LCNF_Uniqueness_TShape_hasMark(v___y_578_);
if (v___x_579_ == 0)
{
lean_dec(v___y_577_);
v_a_572_ = v_b_569_;
goto v___jp_571_;
}
else
{
lean_object* v_decl_580_; lean_object* v_label_581_; lean_object* v_path_582_; lean_object* v___x_583_; lean_object* v___x_584_; lean_object* v___x_585_; lean_object* v___x_586_; 
v_decl_580_ = lean_ctor_get(v_val_563_, 0);
v_label_581_ = lean_ctor_get(v_val_563_, 1);
v_path_582_ = lean_ctor_get(v_val_563_, 2);
lean_inc_ref(v_path_582_);
v___x_583_ = lean_array_push(v_path_582_, v___y_577_);
lean_inc_ref(v_label_581_);
lean_inc(v_decl_580_);
v___x_584_ = lean_alloc_ctor(0, 3, 0);
lean_ctor_set(v___x_584_, 0, v_decl_580_);
lean_ctor_set(v___x_584_, 1, v_label_581_);
lean_ctor_set(v___x_584_, 2, v___x_583_);
v___x_585_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v___x_585_, 0, v___x_584_);
v___x_586_ = lean_array_set(v_b_569_, v_a_568_, v___x_585_);
v_a_572_ = v___x_586_;
goto v___jp_571_;
}
}
v___jp_587_:
{
lean_object* v___x_589_; uint8_t v___x_590_; 
v___x_589_ = lean_array_get_size(v_kids_564_);
v___x_590_ = lean_nat_dec_lt(v_val_588_, v___x_589_);
if (v___x_590_ == 0)
{
lean_object* v___x_591_; 
v___x_591_ = lean_box(0);
v___y_577_ = v_val_588_;
v___y_578_ = v___x_591_;
goto v___jp_576_;
}
else
{
lean_object* v___x_592_; 
v___x_592_ = lean_array_fget_borrowed(v_kids_564_, v_val_588_);
v___y_577_ = v_val_588_;
v___y_578_ = v___x_592_;
goto v___jp_576_;
}
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg___boxed(lean_object* v_val_602_, lean_object* v_kids_603_, lean_object* v_upperBound_604_, lean_object* v_val_605_, lean_object* v_val_606_, lean_object* v_a_607_, lean_object* v_b_608_, lean_object* v___y_609_){
_start:
{
lean_object* v_res_610_; 
v_res_610_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg(v_val_602_, v_kids_603_, v_upperBound_604_, v_val_605_, v_val_606_, v_a_607_, v_b_608_);
lean_dec_ref(v_val_606_);
lean_dec_ref(v_val_605_);
lean_dec(v_upperBound_604_);
lean_dec_ref(v_kids_603_);
return v_res_610_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg(lean_object* v_upperBound_611_, lean_object* v_fieldTags_612_, lean_object* v___x_613_, lean_object* v_a_614_, lean_object* v_b_615_, lean_object* v___y_616_, lean_object* v___y_617_, lean_object* v___y_618_, lean_object* v___y_619_){
_start:
{
lean_object* v_a_622_; uint8_t v___x_626_; 
v___x_626_ = lean_nat_dec_lt(v_a_614_, v_upperBound_611_);
if (v___x_626_ == 0)
{
lean_object* v___x_627_; 
lean_dec(v_a_614_);
v___x_627_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_627_, 0, v_b_615_);
return v___x_627_;
}
else
{
lean_object* v_fst_628_; lean_object* v_snd_629_; lean_object* v___x_631_; uint8_t v_isShared_632_; uint8_t v_isSharedCheck_715_; 
v_fst_628_ = lean_ctor_get(v_b_615_, 0);
v_snd_629_ = lean_ctor_get(v_b_615_, 1);
v_isSharedCheck_715_ = !lean_is_exclusive(v_b_615_);
if (v_isSharedCheck_715_ == 0)
{
v___x_631_ = v_b_615_;
v_isShared_632_ = v_isSharedCheck_715_;
goto v_resetjp_630_;
}
else
{
lean_inc(v_snd_629_);
lean_inc(v_fst_628_);
lean_dec(v_b_615_);
v___x_631_ = lean_box(0);
v_isShared_632_ = v_isSharedCheck_715_;
goto v_resetjp_630_;
}
v_resetjp_630_:
{
lean_object* v___x_633_; lean_object* v___x_634_; 
v___x_633_ = lean_box(0);
v___x_634_ = lean_array_get(v___x_633_, v_fieldTags_612_, v_a_614_);
if (lean_obj_tag(v___x_634_) == 1)
{
lean_object* v_val_635_; lean_object* v___x_637_; uint8_t v_isShared_638_; uint8_t v_isSharedCheck_711_; 
v_val_635_ = lean_ctor_get(v___x_634_, 0);
v_isSharedCheck_711_ = !lean_is_exclusive(v___x_634_);
if (v_isSharedCheck_711_ == 0)
{
v___x_637_ = v___x_634_;
v_isShared_638_ = v_isSharedCheck_711_;
goto v_resetjp_636_;
}
else
{
lean_inc(v_val_635_);
lean_dec(v___x_634_);
v___x_637_ = lean_box(0);
v_isShared_638_ = v_isSharedCheck_711_;
goto v_resetjp_636_;
}
v_resetjp_636_:
{
lean_object* v___x_639_; lean_object* v___x_640_; lean_object* v___x_641_; 
v___x_639_ = lean_box(0);
v___x_640_ = lean_nat_add(v___x_613_, v_a_614_);
v___x_641_ = lean_array_get(v___x_639_, v_snd_629_, v___x_640_);
if (lean_obj_tag(v___x_641_) == 1)
{
lean_object* v_fvarId_642_; lean_object* v___x_644_; uint8_t v_isShared_645_; uint8_t v_isSharedCheck_707_; 
lean_del_object(v___x_631_);
v_fvarId_642_ = lean_ctor_get(v___x_641_, 0);
v_isSharedCheck_707_ = !lean_is_exclusive(v___x_641_);
if (v_isSharedCheck_707_ == 0)
{
v___x_644_ = v___x_641_;
v_isShared_645_ = v_isSharedCheck_707_;
goto v_resetjp_643_;
}
else
{
lean_inc(v_fvarId_642_);
lean_dec(v___x_641_);
v___x_644_ = lean_box(0);
v_isShared_645_ = v_isSharedCheck_707_;
goto v_resetjp_643_;
}
v_resetjp_643_:
{
uint8_t v___x_646_; lean_object* v___x_647_; 
v___x_646_ = 0;
lean_inc(v_fvarId_642_);
v___x_647_ = l_Lean_Compiler_LCNF_getType(v_fvarId_642_, v___y_616_, v___y_617_, v___y_618_, v___y_619_);
if (lean_obj_tag(v___x_647_) == 0)
{
lean_object* v_a_648_; lean_object* v___x_649_; 
v_a_648_ = lean_ctor_get(v___x_647_, 0);
lean_inc_n(v_a_648_, 2);
lean_dec_ref_known(v___x_647_, 1);
lean_inc(v_fvarId_642_);
v___x_649_ = l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue(v_val_635_, v_fvarId_642_, v_a_648_, v___y_616_, v___y_617_, v___y_618_, v___y_619_);
if (lean_obj_tag(v___x_649_) == 0)
{
lean_object* v_a_650_; lean_object* v_fst_651_; lean_object* v_snd_652_; lean_object* v___x_654_; uint8_t v_isShared_655_; uint8_t v_isSharedCheck_690_; 
v_a_650_ = lean_ctor_get(v___x_649_, 0);
lean_inc(v_a_650_);
lean_dec_ref_known(v___x_649_, 1);
v_fst_651_ = lean_ctor_get(v_a_650_, 0);
v_snd_652_ = lean_ctor_get(v_a_650_, 1);
v_isSharedCheck_690_ = !lean_is_exclusive(v_a_650_);
if (v_isSharedCheck_690_ == 0)
{
v___x_654_ = v_a_650_;
v_isShared_655_ = v_isSharedCheck_690_;
goto v_resetjp_653_;
}
else
{
lean_inc(v_snd_652_);
lean_inc(v_fst_651_);
lean_dec(v_a_650_);
v___x_654_ = lean_box(0);
v_isShared_655_ = v_isSharedCheck_690_;
goto v_resetjp_653_;
}
v_resetjp_653_:
{
lean_object* v___x_656_; 
v___x_656_ = l_Lean_Compiler_LCNF_getBinderName(v_fvarId_642_, v___y_616_, v___y_617_, v___y_618_, v___y_619_);
if (lean_obj_tag(v___x_656_) == 0)
{
lean_object* v_a_657_; lean_object* v___x_658_; 
v_a_657_ = lean_ctor_get(v___x_656_, 0);
lean_inc(v_a_657_);
lean_dec_ref_known(v___x_656_, 1);
v___x_658_ = l_Lean_Compiler_LCNF_mkLetDecl(v___x_646_, v_a_657_, v_a_648_, v_snd_652_, v___y_616_, v___y_617_, v___y_618_, v___y_619_);
if (lean_obj_tag(v___x_658_) == 0)
{
lean_object* v_a_659_; lean_object* v_fvarId_660_; lean_object* v___x_662_; 
v_a_659_ = lean_ctor_get(v___x_658_, 0);
lean_inc(v_a_659_);
lean_dec_ref_known(v___x_658_, 1);
v_fvarId_660_ = lean_ctor_get(v_a_659_, 0);
lean_inc(v_fvarId_660_);
if (v_isShared_638_ == 0)
{
lean_ctor_set_tag(v___x_637_, 0);
lean_ctor_set(v___x_637_, 0, v_fst_651_);
v___x_662_ = v___x_637_;
goto v_reusejp_661_;
}
else
{
lean_object* v_reuseFailAlloc_673_; 
v_reuseFailAlloc_673_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_673_, 0, v_fst_651_);
v___x_662_ = v_reuseFailAlloc_673_;
goto v_reusejp_661_;
}
v_reusejp_661_:
{
lean_object* v___x_663_; lean_object* v___x_664_; lean_object* v___x_665_; lean_object* v___x_667_; 
v___x_663_ = lean_array_push(v_fst_628_, v___x_662_);
v___x_664_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_664_, 0, v_a_659_);
v___x_665_ = lean_array_push(v___x_663_, v___x_664_);
if (v_isShared_645_ == 0)
{
lean_ctor_set(v___x_644_, 0, v_fvarId_660_);
v___x_667_ = v___x_644_;
goto v_reusejp_666_;
}
else
{
lean_object* v_reuseFailAlloc_672_; 
v_reuseFailAlloc_672_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_672_, 0, v_fvarId_660_);
v___x_667_ = v_reuseFailAlloc_672_;
goto v_reusejp_666_;
}
v_reusejp_666_:
{
lean_object* v___x_668_; lean_object* v___x_670_; 
v___x_668_ = lean_array_set(v_snd_629_, v___x_640_, v___x_667_);
lean_dec(v___x_640_);
if (v_isShared_655_ == 0)
{
lean_ctor_set(v___x_654_, 1, v___x_668_);
lean_ctor_set(v___x_654_, 0, v___x_665_);
v___x_670_ = v___x_654_;
goto v_reusejp_669_;
}
else
{
lean_object* v_reuseFailAlloc_671_; 
v_reuseFailAlloc_671_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_671_, 0, v___x_665_);
lean_ctor_set(v_reuseFailAlloc_671_, 1, v___x_668_);
v___x_670_ = v_reuseFailAlloc_671_;
goto v_reusejp_669_;
}
v_reusejp_669_:
{
v_a_622_ = v___x_670_;
goto v___jp_621_;
}
}
}
}
else
{
lean_object* v_a_674_; lean_object* v___x_676_; uint8_t v_isShared_677_; uint8_t v_isSharedCheck_681_; 
lean_del_object(v___x_654_);
lean_dec(v_fst_651_);
lean_del_object(v___x_644_);
lean_dec(v___x_640_);
lean_del_object(v___x_637_);
lean_dec(v_snd_629_);
lean_dec(v_fst_628_);
lean_dec(v_a_614_);
v_a_674_ = lean_ctor_get(v___x_658_, 0);
v_isSharedCheck_681_ = !lean_is_exclusive(v___x_658_);
if (v_isSharedCheck_681_ == 0)
{
v___x_676_ = v___x_658_;
v_isShared_677_ = v_isSharedCheck_681_;
goto v_resetjp_675_;
}
else
{
lean_inc(v_a_674_);
lean_dec(v___x_658_);
v___x_676_ = lean_box(0);
v_isShared_677_ = v_isSharedCheck_681_;
goto v_resetjp_675_;
}
v_resetjp_675_:
{
lean_object* v___x_679_; 
if (v_isShared_677_ == 0)
{
v___x_679_ = v___x_676_;
goto v_reusejp_678_;
}
else
{
lean_object* v_reuseFailAlloc_680_; 
v_reuseFailAlloc_680_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_680_, 0, v_a_674_);
v___x_679_ = v_reuseFailAlloc_680_;
goto v_reusejp_678_;
}
v_reusejp_678_:
{
return v___x_679_;
}
}
}
}
else
{
lean_object* v_a_682_; lean_object* v___x_684_; uint8_t v_isShared_685_; uint8_t v_isSharedCheck_689_; 
lean_del_object(v___x_654_);
lean_dec(v_snd_652_);
lean_dec(v_fst_651_);
lean_dec(v_a_648_);
lean_del_object(v___x_644_);
lean_dec(v___x_640_);
lean_del_object(v___x_637_);
lean_dec(v_snd_629_);
lean_dec(v_fst_628_);
lean_dec(v_a_614_);
v_a_682_ = lean_ctor_get(v___x_656_, 0);
v_isSharedCheck_689_ = !lean_is_exclusive(v___x_656_);
if (v_isSharedCheck_689_ == 0)
{
v___x_684_ = v___x_656_;
v_isShared_685_ = v_isSharedCheck_689_;
goto v_resetjp_683_;
}
else
{
lean_inc(v_a_682_);
lean_dec(v___x_656_);
v___x_684_ = lean_box(0);
v_isShared_685_ = v_isSharedCheck_689_;
goto v_resetjp_683_;
}
v_resetjp_683_:
{
lean_object* v___x_687_; 
if (v_isShared_685_ == 0)
{
v___x_687_ = v___x_684_;
goto v_reusejp_686_;
}
else
{
lean_object* v_reuseFailAlloc_688_; 
v_reuseFailAlloc_688_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_688_, 0, v_a_682_);
v___x_687_ = v_reuseFailAlloc_688_;
goto v_reusejp_686_;
}
v_reusejp_686_:
{
return v___x_687_;
}
}
}
}
}
else
{
lean_object* v_a_691_; lean_object* v___x_693_; uint8_t v_isShared_694_; uint8_t v_isSharedCheck_698_; 
lean_dec(v_a_648_);
lean_del_object(v___x_644_);
lean_dec(v_fvarId_642_);
lean_dec(v___x_640_);
lean_del_object(v___x_637_);
lean_dec(v_snd_629_);
lean_dec(v_fst_628_);
lean_dec(v_a_614_);
v_a_691_ = lean_ctor_get(v___x_649_, 0);
v_isSharedCheck_698_ = !lean_is_exclusive(v___x_649_);
if (v_isSharedCheck_698_ == 0)
{
v___x_693_ = v___x_649_;
v_isShared_694_ = v_isSharedCheck_698_;
goto v_resetjp_692_;
}
else
{
lean_inc(v_a_691_);
lean_dec(v___x_649_);
v___x_693_ = lean_box(0);
v_isShared_694_ = v_isSharedCheck_698_;
goto v_resetjp_692_;
}
v_resetjp_692_:
{
lean_object* v___x_696_; 
if (v_isShared_694_ == 0)
{
v___x_696_ = v___x_693_;
goto v_reusejp_695_;
}
else
{
lean_object* v_reuseFailAlloc_697_; 
v_reuseFailAlloc_697_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_697_, 0, v_a_691_);
v___x_696_ = v_reuseFailAlloc_697_;
goto v_reusejp_695_;
}
v_reusejp_695_:
{
return v___x_696_;
}
}
}
}
else
{
lean_object* v_a_699_; lean_object* v___x_701_; uint8_t v_isShared_702_; uint8_t v_isSharedCheck_706_; 
lean_del_object(v___x_644_);
lean_dec(v_fvarId_642_);
lean_dec(v___x_640_);
lean_del_object(v___x_637_);
lean_dec(v_val_635_);
lean_dec(v_snd_629_);
lean_dec(v_fst_628_);
lean_dec(v_a_614_);
v_a_699_ = lean_ctor_get(v___x_647_, 0);
v_isSharedCheck_706_ = !lean_is_exclusive(v___x_647_);
if (v_isSharedCheck_706_ == 0)
{
v___x_701_ = v___x_647_;
v_isShared_702_ = v_isSharedCheck_706_;
goto v_resetjp_700_;
}
else
{
lean_inc(v_a_699_);
lean_dec(v___x_647_);
v___x_701_ = lean_box(0);
v_isShared_702_ = v_isSharedCheck_706_;
goto v_resetjp_700_;
}
v_resetjp_700_:
{
lean_object* v___x_704_; 
if (v_isShared_702_ == 0)
{
v___x_704_ = v___x_701_;
goto v_reusejp_703_;
}
else
{
lean_object* v_reuseFailAlloc_705_; 
v_reuseFailAlloc_705_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_705_, 0, v_a_699_);
v___x_704_ = v_reuseFailAlloc_705_;
goto v_reusejp_703_;
}
v_reusejp_703_:
{
return v___x_704_;
}
}
}
}
}
else
{
lean_object* v___x_709_; 
lean_dec(v___x_641_);
lean_dec(v___x_640_);
lean_del_object(v___x_637_);
lean_dec(v_val_635_);
if (v_isShared_632_ == 0)
{
v___x_709_ = v___x_631_;
goto v_reusejp_708_;
}
else
{
lean_object* v_reuseFailAlloc_710_; 
v_reuseFailAlloc_710_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_710_, 0, v_fst_628_);
lean_ctor_set(v_reuseFailAlloc_710_, 1, v_snd_629_);
v___x_709_ = v_reuseFailAlloc_710_;
goto v_reusejp_708_;
}
v_reusejp_708_:
{
v_a_622_ = v___x_709_;
goto v___jp_621_;
}
}
}
}
else
{
lean_object* v___x_713_; 
lean_dec(v___x_634_);
if (v_isShared_632_ == 0)
{
v___x_713_ = v___x_631_;
goto v_reusejp_712_;
}
else
{
lean_object* v_reuseFailAlloc_714_; 
v_reuseFailAlloc_714_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v_reuseFailAlloc_714_, 0, v_fst_628_);
lean_ctor_set(v_reuseFailAlloc_714_, 1, v_snd_629_);
v___x_713_ = v_reuseFailAlloc_714_;
goto v_reusejp_712_;
}
v_reusejp_712_:
{
v_a_622_ = v___x_713_;
goto v___jp_621_;
}
}
}
}
v___jp_621_:
{
lean_object* v___x_623_; lean_object* v___x_624_; 
v___x_623_ = lean_unsigned_to_nat(1u);
v___x_624_ = lean_nat_add(v_a_614_, v___x_623_);
lean_dec(v_a_614_);
v_a_614_ = v___x_624_;
v_b_615_ = v_a_622_;
goto _start;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg___boxed(lean_object* v_upperBound_716_, lean_object* v_fieldTags_717_, lean_object* v___x_718_, lean_object* v_a_719_, lean_object* v_b_720_, lean_object* v___y_721_, lean_object* v___y_722_, lean_object* v___y_723_, lean_object* v___y_724_, lean_object* v___y_725_){
_start:
{
lean_object* v_res_726_; 
v_res_726_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg(v_upperBound_716_, v_fieldTags_717_, v___x_718_, v_a_719_, v_b_720_, v___y_721_, v___y_722_, v___y_723_, v___y_724_);
lean_dec(v___y_724_);
lean_dec_ref(v___y_723_);
lean_dec(v___y_722_);
lean_dec_ref(v___y_721_);
lean_dec(v___x_718_);
lean_dec_ref(v_fieldTags_717_);
lean_dec(v_upperBound_716_);
return v_res_726_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore(lean_object* v_decl_729_, lean_object* v_a_730_, lean_object* v_a_731_, lean_object* v_a_732_, lean_object* v_a_733_){
_start:
{
lean_object* v_value_744_; 
v_value_744_ = lean_ctor_get(v_decl_729_, 3);
if (lean_obj_tag(v_value_744_) == 3)
{
lean_object* v_declName_745_; 
v_declName_745_ = lean_ctor_get(v_value_744_, 0);
if (lean_obj_tag(v_declName_745_) == 1)
{
lean_object* v_pre_746_; 
v_pre_746_ = lean_ctor_get(v_declName_745_, 0);
if (lean_obj_tag(v_pre_746_) == 0)
{
lean_object* v_args_747_; lean_object* v_str_748_; lean_object* v___x_749_; uint8_t v___x_750_; 
v_args_747_ = lean_ctor_get(v_value_744_, 2);
v_str_748_ = lean_ctor_get(v_declName_745_, 1);
v___x_749_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2));
v___x_750_ = lean_string_dec_eq(v_str_748_, v___x_749_);
if (v___x_750_ == 0)
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
else
{
lean_object* v___x_751_; lean_object* v___x_752_; uint8_t v___x_753_; 
v___x_751_ = lean_array_get_size(v_args_747_);
v___x_752_ = lean_unsigned_to_nat(3u);
v___x_753_ = lean_nat_dec_eq(v___x_751_, v___x_752_);
if (v___x_753_ == 0)
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
else
{
lean_object* v___x_754_; lean_object* v___x_755_; 
v___x_754_ = lean_unsigned_to_nat(1u);
v___x_755_ = lean_array_fget_borrowed(v_args_747_, v___x_754_);
if (lean_obj_tag(v___x_755_) == 1)
{
lean_object* v_fvarId_756_; lean_object* v___x_757_; lean_object* v___x_758_; 
v_fvarId_756_ = lean_ctor_get(v___x_755_, 0);
v___x_757_ = lean_unsigned_to_nat(2u);
v___x_758_ = lean_array_fget_borrowed(v_args_747_, v___x_757_);
if (lean_obj_tag(v___x_758_) == 1)
{
lean_object* v_fvarId_759_; uint8_t v___x_760_; lean_object* v___x_761_; 
v_fvarId_759_ = lean_ctor_get(v___x_758_, 0);
v___x_760_ = 0;
v___x_761_ = l_Lean_Compiler_LCNF_findLetValue_x3f___redArg(v___x_760_, v_fvarId_756_, v_a_731_);
if (lean_obj_tag(v___x_761_) == 0)
{
lean_object* v_a_762_; lean_object* v___x_764_; uint8_t v_isShared_765_; uint8_t v_isSharedCheck_954_; 
v_a_762_ = lean_ctor_get(v___x_761_, 0);
v_isSharedCheck_954_ = !lean_is_exclusive(v___x_761_);
if (v_isSharedCheck_954_ == 0)
{
v___x_764_ = v___x_761_;
v_isShared_765_ = v_isSharedCheck_954_;
goto v_resetjp_763_;
}
else
{
lean_inc(v_a_762_);
lean_dec(v___x_761_);
v___x_764_ = lean_box(0);
v_isShared_765_ = v_isSharedCheck_954_;
goto v_resetjp_763_;
}
v_resetjp_763_:
{
if (lean_obj_tag(v_a_762_) == 1)
{
lean_object* v_val_766_; 
v_val_766_ = lean_ctor_get(v_a_762_, 0);
lean_inc(v_val_766_);
lean_dec_ref_known(v_a_762_, 1);
if (lean_obj_tag(v_val_766_) == 0)
{
lean_object* v_value_767_; 
v_value_767_ = lean_ctor_get(v_val_766_, 0);
lean_inc_ref(v_value_767_);
lean_dec_ref_known(v_val_766_, 1);
if (lean_obj_tag(v_value_767_) == 1)
{
lean_object* v_val_768_; lean_object* v___x_769_; 
v_val_768_ = lean_ctor_get(v_value_767_, 0);
lean_inc_ref(v_val_768_);
lean_dec_ref_known(v_value_767_, 1);
v___x_769_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_parse_x3f(v_val_768_);
if (lean_obj_tag(v___x_769_) == 1)
{
lean_object* v_val_770_; lean_object* v___x_771_; 
lean_del_object(v___x_764_);
v_val_770_ = lean_ctor_get(v___x_769_, 0);
v___x_771_ = l_Lean_Compiler_LCNF_findLetDecl_x3f___redArg(v___x_760_, v_fvarId_759_, v_a_731_);
if (lean_obj_tag(v___x_771_) == 0)
{
lean_object* v_a_772_; lean_object* v___x_774_; uint8_t v_isShared_775_; uint8_t v_isSharedCheck_941_; 
v_a_772_ = lean_ctor_get(v___x_771_, 0);
v_isSharedCheck_941_ = !lean_is_exclusive(v___x_771_);
if (v_isSharedCheck_941_ == 0)
{
v___x_774_ = v___x_771_;
v_isShared_775_ = v_isSharedCheck_941_;
goto v_resetjp_773_;
}
else
{
lean_inc(v_a_772_);
lean_dec(v___x_771_);
v___x_774_ = lean_box(0);
v_isShared_775_ = v_isSharedCheck_941_;
goto v_resetjp_773_;
}
v_resetjp_773_:
{
if (lean_obj_tag(v_a_772_) == 1)
{
lean_object* v_val_776_; lean_object* v_value_777_; 
v_val_776_ = lean_ctor_get(v_a_772_, 0);
lean_inc(v_val_776_);
lean_dec_ref_known(v_a_772_, 1);
v_value_777_ = lean_ctor_get(v_val_776_, 3);
lean_inc(v_value_777_);
lean_dec(v_val_776_);
if (lean_obj_tag(v_value_777_) == 3)
{
lean_object* v_declName_778_; lean_object* v_us_779_; lean_object* v_args_780_; lean_object* v___x_782_; uint8_t v_isShared_783_; uint8_t v_isSharedCheck_932_; 
v_declName_778_ = lean_ctor_get(v_value_777_, 0);
v_us_779_ = lean_ctor_get(v_value_777_, 1);
v_args_780_ = lean_ctor_get(v_value_777_, 2);
v_isSharedCheck_932_ = !lean_is_exclusive(v_value_777_);
if (v_isSharedCheck_932_ == 0)
{
v___x_782_ = v_value_777_;
v_isShared_783_ = v_isSharedCheck_932_;
goto v_resetjp_781_;
}
else
{
lean_inc(v_args_780_);
lean_inc(v_us_779_);
lean_inc(v_declName_778_);
lean_dec(v_value_777_);
v___x_782_ = lean_box(0);
v_isShared_783_ = v_isSharedCheck_932_;
goto v_resetjp_781_;
}
v_resetjp_781_:
{
lean_object* v___x_784_; lean_object* v_env_785_; uint8_t v___x_786_; lean_object* v___x_787_; 
v___x_784_ = lean_st_ref_get(v_a_733_);
v_env_785_ = lean_ctor_get(v___x_784_, 0);
lean_inc_ref(v_env_785_);
lean_dec(v___x_784_);
v___x_786_ = 0;
lean_inc(v_declName_778_);
v___x_787_ = l_Lean_Environment_find_x3f(v_env_785_, v_declName_778_, v___x_786_);
if (lean_obj_tag(v___x_787_) == 1)
{
lean_object* v_val_788_; lean_object* v___x_790_; uint8_t v_isShared_791_; uint8_t v_isSharedCheck_931_; 
v_val_788_ = lean_ctor_get(v___x_787_, 0);
v_isSharedCheck_931_ = !lean_is_exclusive(v___x_787_);
if (v_isSharedCheck_931_ == 0)
{
v___x_790_ = v___x_787_;
v_isShared_791_ = v_isSharedCheck_931_;
goto v_resetjp_789_;
}
else
{
lean_inc(v_val_788_);
lean_dec(v___x_787_);
v___x_790_ = lean_box(0);
v_isShared_791_ = v_isSharedCheck_931_;
goto v_resetjp_789_;
}
v_resetjp_789_:
{
if (lean_obj_tag(v_val_788_) == 6)
{
lean_object* v_val_792_; lean_object* v___x_794_; uint8_t v_isShared_795_; uint8_t v_isSharedCheck_930_; 
v_val_792_ = lean_ctor_get(v_val_788_, 0);
v_isSharedCheck_930_ = !lean_is_exclusive(v_val_788_);
if (v_isSharedCheck_930_ == 0)
{
v___x_794_ = v_val_788_;
v_isShared_795_ = v_isSharedCheck_930_;
goto v_resetjp_793_;
}
else
{
lean_inc(v_val_792_);
lean_dec(v_val_788_);
v___x_794_ = lean_box(0);
v_isShared_795_ = v_isSharedCheck_930_;
goto v_resetjp_793_;
}
v_resetjp_793_:
{
lean_object* v_induct_796_; lean_object* v_numParams_797_; lean_object* v_numFields_798_; lean_object* v_fieldTags_800_; lean_object* v___y_801_; lean_object* v___y_802_; lean_object* v___y_803_; lean_object* v___y_804_; lean_object* v___x_847_; lean_object* v___x_848_; uint8_t v___x_849_; 
v_induct_796_ = lean_ctor_get(v_val_792_, 1);
lean_inc(v_induct_796_);
v_numParams_797_ = lean_ctor_get(v_val_792_, 3);
lean_inc(v_numParams_797_);
v_numFields_798_ = lean_ctor_get(v_val_792_, 4);
lean_inc(v_numFields_798_);
lean_dec_ref(v_val_792_);
v___x_847_ = lean_array_get_size(v_args_780_);
v___x_848_ = lean_nat_add(v_numParams_797_, v_numFields_798_);
v___x_849_ = lean_nat_dec_eq(v___x_847_, v___x_848_);
lean_dec(v___x_848_);
if (v___x_849_ == 0)
{
lean_object* v___x_850_; lean_object* v___x_852_; 
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_dec(v_induct_796_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v___x_850_ = lean_box(0);
if (v_isShared_775_ == 0)
{
lean_ctor_set(v___x_774_, 0, v___x_850_);
v___x_852_ = v___x_774_;
goto v_reusejp_851_;
}
else
{
lean_object* v_reuseFailAlloc_853_; 
v_reuseFailAlloc_853_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_853_, 0, v___x_850_);
v___x_852_ = v_reuseFailAlloc_853_;
goto v_reusejp_851_;
}
v_reusejp_851_:
{
return v___x_852_;
}
}
else
{
lean_object* v___x_854_; 
lean_del_object(v___x_774_);
lean_inc(v_val_770_);
v___x_854_ = l_Lean_Compiler_LCNF_Uniqueness_Tag_shape_x3f(v_val_770_, v_a_732_, v_a_733_);
if (lean_obj_tag(v___x_854_) == 0)
{
lean_object* v_a_855_; lean_object* v___x_857_; uint8_t v_isShared_858_; uint8_t v_isSharedCheck_921_; 
v_a_855_ = lean_ctor_get(v___x_854_, 0);
v_isSharedCheck_921_ = !lean_is_exclusive(v___x_854_);
if (v_isSharedCheck_921_ == 0)
{
v___x_857_ = v___x_854_;
v_isShared_858_ = v_isSharedCheck_921_;
goto v_resetjp_856_;
}
else
{
lean_inc(v_a_855_);
lean_dec(v___x_854_);
v___x_857_ = lean_box(0);
v_isShared_858_ = v_isSharedCheck_921_;
goto v_resetjp_856_;
}
v_resetjp_856_:
{
if (lean_obj_tag(v_a_855_) == 1)
{
lean_object* v_val_859_; lean_object* v___x_860_; lean_object* v___x_861_; lean_object* v___x_862_; 
lean_del_object(v___x_857_);
v_val_859_ = lean_ctor_get(v_a_855_, 0);
lean_inc(v_val_859_);
lean_dec_ref_known(v_a_855_, 1);
v___x_860_ = lean_box(0);
lean_inc(v_numFields_798_);
v___x_861_ = lean_mk_array(v_numFields_798_, v___x_860_);
lean_inc(v_induct_796_);
v___x_862_ = l_Lean_Compiler_LCNF_hasTrivialStructure_x3f(v_induct_796_, v_a_732_, v_a_733_);
if (lean_obj_tag(v___x_862_) == 0)
{
lean_object* v_a_863_; lean_object* v___x_865_; uint8_t v_isShared_866_; uint8_t v_isSharedCheck_908_; 
v_a_863_ = lean_ctor_get(v___x_862_, 0);
v_isSharedCheck_908_ = !lean_is_exclusive(v___x_862_);
if (v_isSharedCheck_908_ == 0)
{
v___x_865_ = v___x_862_;
v_isShared_866_ = v_isSharedCheck_908_;
goto v_resetjp_864_;
}
else
{
lean_inc(v_a_863_);
lean_dec(v___x_862_);
v___x_865_ = lean_box(0);
v_isShared_866_ = v_isSharedCheck_908_;
goto v_resetjp_864_;
}
v_resetjp_864_:
{
if (lean_obj_tag(v_a_863_) == 1)
{
lean_object* v_val_867_; lean_object* v_fieldIdx_868_; lean_object* v___x_869_; 
lean_del_object(v___x_865_);
lean_dec(v_val_859_);
lean_dec(v_induct_796_);
v_val_867_ = lean_ctor_get(v_a_863_, 0);
lean_inc(v_val_867_);
lean_dec_ref_known(v_a_863_, 1);
v_fieldIdx_868_ = lean_ctor_get(v_val_867_, 2);
lean_inc(v_fieldIdx_868_);
lean_dec(v_val_867_);
v___x_869_ = lean_array_set(v___x_861_, v_fieldIdx_868_, v___x_769_);
lean_dec(v_fieldIdx_868_);
v_fieldTags_800_ = v___x_869_;
v___y_801_ = v_a_730_;
v___y_802_ = v_a_731_;
v___y_803_ = v_a_732_;
v___y_804_ = v_a_733_;
goto v___jp_799_;
}
else
{
lean_inc(v_val_770_);
lean_dec(v_a_863_);
lean_dec_ref_known(v___x_769_, 1);
if (lean_obj_tag(v_val_859_) == 2)
{
lean_object* v_kids_870_; lean_object* v___x_871_; 
lean_del_object(v___x_865_);
v_kids_870_ = lean_ctor_get(v_val_859_, 0);
lean_inc_ref(v_kids_870_);
lean_dec_ref_known(v_val_859_, 1);
v___x_871_ = l_Lean_Compiler_LCNF_Uniqueness_getLayout_x3f(v_induct_796_, v_a_732_, v_a_733_);
if (lean_obj_tag(v___x_871_) == 0)
{
lean_object* v_a_872_; lean_object* v___x_874_; uint8_t v_isShared_875_; uint8_t v_isSharedCheck_896_; 
v_a_872_ = lean_ctor_get(v___x_871_, 0);
v_isSharedCheck_896_ = !lean_is_exclusive(v___x_871_);
if (v_isSharedCheck_896_ == 0)
{
v___x_874_ = v___x_871_;
v_isShared_875_ = v_isSharedCheck_896_;
goto v_resetjp_873_;
}
else
{
lean_inc(v_a_872_);
lean_dec(v___x_871_);
v___x_874_ = lean_box(0);
v_isShared_875_ = v_isSharedCheck_896_;
goto v_resetjp_873_;
}
v_resetjp_873_:
{
if (lean_obj_tag(v_a_872_) == 1)
{
lean_object* v_val_876_; lean_object* v___x_877_; 
v_val_876_ = lean_ctor_get(v_a_872_, 0);
lean_inc(v_val_876_);
lean_dec_ref_known(v_a_872_, 1);
v___x_877_ = l_Lean_Compiler_LCNF_Uniqueness_IndLayout_fields_x3f(v_val_876_, v_declName_778_);
if (lean_obj_tag(v___x_877_) == 1)
{
lean_object* v_val_878_; lean_object* v___x_879_; lean_object* v___x_880_; 
lean_del_object(v___x_874_);
v_val_878_ = lean_ctor_get(v___x_877_, 0);
lean_inc(v_val_878_);
lean_dec_ref_known(v___x_877_, 1);
v___x_879_ = lean_unsigned_to_nat(0u);
v___x_880_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg(v_val_770_, v_kids_870_, v_numFields_798_, v_val_878_, v_val_876_, v___x_879_, v___x_861_);
lean_dec(v_val_876_);
lean_dec(v_val_878_);
lean_dec_ref(v_kids_870_);
if (lean_obj_tag(v___x_880_) == 0)
{
lean_object* v_a_881_; 
v_a_881_ = lean_ctor_get(v___x_880_, 0);
lean_inc(v_a_881_);
lean_dec_ref_known(v___x_880_, 1);
v_fieldTags_800_ = v_a_881_;
v___y_801_ = v_a_730_;
v___y_802_ = v_a_731_;
v___y_803_ = v_a_732_;
v___y_804_ = v_a_733_;
goto v___jp_799_;
}
else
{
lean_object* v_a_882_; lean_object* v___x_884_; uint8_t v_isShared_885_; uint8_t v_isSharedCheck_889_; 
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref(v_decl_729_);
v_a_882_ = lean_ctor_get(v___x_880_, 0);
v_isSharedCheck_889_ = !lean_is_exclusive(v___x_880_);
if (v_isSharedCheck_889_ == 0)
{
v___x_884_ = v___x_880_;
v_isShared_885_ = v_isSharedCheck_889_;
goto v_resetjp_883_;
}
else
{
lean_inc(v_a_882_);
lean_dec(v___x_880_);
v___x_884_ = lean_box(0);
v_isShared_885_ = v_isSharedCheck_889_;
goto v_resetjp_883_;
}
v_resetjp_883_:
{
lean_object* v___x_887_; 
if (v_isShared_885_ == 0)
{
v___x_887_ = v___x_884_;
goto v_reusejp_886_;
}
else
{
lean_object* v_reuseFailAlloc_888_; 
v_reuseFailAlloc_888_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_888_, 0, v_a_882_);
v___x_887_ = v_reuseFailAlloc_888_;
goto v_reusejp_886_;
}
v_reusejp_886_:
{
return v___x_887_;
}
}
}
}
else
{
lean_object* v___x_891_; 
lean_dec(v___x_877_);
lean_dec(v_val_876_);
lean_dec_ref(v_kids_870_);
lean_dec_ref(v___x_861_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec(v_val_770_);
lean_dec_ref(v_decl_729_);
if (v_isShared_875_ == 0)
{
lean_ctor_set(v___x_874_, 0, v___x_860_);
v___x_891_ = v___x_874_;
goto v_reusejp_890_;
}
else
{
lean_object* v_reuseFailAlloc_892_; 
v_reuseFailAlloc_892_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_892_, 0, v___x_860_);
v___x_891_ = v_reuseFailAlloc_892_;
goto v_reusejp_890_;
}
v_reusejp_890_:
{
return v___x_891_;
}
}
}
else
{
lean_object* v___x_894_; 
lean_dec(v_a_872_);
lean_dec_ref(v_kids_870_);
lean_dec_ref(v___x_861_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec(v_val_770_);
lean_dec_ref(v_decl_729_);
if (v_isShared_875_ == 0)
{
lean_ctor_set(v___x_874_, 0, v___x_860_);
v___x_894_ = v___x_874_;
goto v_reusejp_893_;
}
else
{
lean_object* v_reuseFailAlloc_895_; 
v_reuseFailAlloc_895_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_895_, 0, v___x_860_);
v___x_894_ = v_reuseFailAlloc_895_;
goto v_reusejp_893_;
}
v_reusejp_893_:
{
return v___x_894_;
}
}
}
}
else
{
lean_object* v_a_897_; lean_object* v___x_899_; uint8_t v_isShared_900_; uint8_t v_isSharedCheck_904_; 
lean_dec_ref(v_kids_870_);
lean_dec_ref(v___x_861_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec(v_val_770_);
lean_dec_ref(v_decl_729_);
v_a_897_ = lean_ctor_get(v___x_871_, 0);
v_isSharedCheck_904_ = !lean_is_exclusive(v___x_871_);
if (v_isSharedCheck_904_ == 0)
{
v___x_899_ = v___x_871_;
v_isShared_900_ = v_isSharedCheck_904_;
goto v_resetjp_898_;
}
else
{
lean_inc(v_a_897_);
lean_dec(v___x_871_);
v___x_899_ = lean_box(0);
v_isShared_900_ = v_isSharedCheck_904_;
goto v_resetjp_898_;
}
v_resetjp_898_:
{
lean_object* v___x_902_; 
if (v_isShared_900_ == 0)
{
v___x_902_ = v___x_899_;
goto v_reusejp_901_;
}
else
{
lean_object* v_reuseFailAlloc_903_; 
v_reuseFailAlloc_903_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_903_, 0, v_a_897_);
v___x_902_ = v_reuseFailAlloc_903_;
goto v_reusejp_901_;
}
v_reusejp_901_:
{
return v___x_902_;
}
}
}
}
else
{
lean_object* v___x_906_; 
lean_dec_ref(v___x_861_);
lean_dec(v_val_859_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_dec(v_induct_796_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec(v_val_770_);
lean_dec_ref(v_decl_729_);
if (v_isShared_866_ == 0)
{
lean_ctor_set(v___x_865_, 0, v___x_860_);
v___x_906_ = v___x_865_;
goto v_reusejp_905_;
}
else
{
lean_object* v_reuseFailAlloc_907_; 
v_reuseFailAlloc_907_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_907_, 0, v___x_860_);
v___x_906_ = v_reuseFailAlloc_907_;
goto v_reusejp_905_;
}
v_reusejp_905_:
{
return v___x_906_;
}
}
}
}
}
else
{
lean_object* v_a_909_; lean_object* v___x_911_; uint8_t v_isShared_912_; uint8_t v_isSharedCheck_916_; 
lean_dec_ref(v___x_861_);
lean_dec(v_val_859_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_dec(v_induct_796_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v_a_909_ = lean_ctor_get(v___x_862_, 0);
v_isSharedCheck_916_ = !lean_is_exclusive(v___x_862_);
if (v_isSharedCheck_916_ == 0)
{
v___x_911_ = v___x_862_;
v_isShared_912_ = v_isSharedCheck_916_;
goto v_resetjp_910_;
}
else
{
lean_inc(v_a_909_);
lean_dec(v___x_862_);
v___x_911_ = lean_box(0);
v_isShared_912_ = v_isSharedCheck_916_;
goto v_resetjp_910_;
}
v_resetjp_910_:
{
lean_object* v___x_914_; 
if (v_isShared_912_ == 0)
{
v___x_914_ = v___x_911_;
goto v_reusejp_913_;
}
else
{
lean_object* v_reuseFailAlloc_915_; 
v_reuseFailAlloc_915_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_915_, 0, v_a_909_);
v___x_914_ = v_reuseFailAlloc_915_;
goto v_reusejp_913_;
}
v_reusejp_913_:
{
return v___x_914_;
}
}
}
}
else
{
lean_object* v___x_917_; lean_object* v___x_919_; 
lean_dec(v_a_855_);
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_dec(v_induct_796_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v___x_917_ = lean_box(0);
if (v_isShared_858_ == 0)
{
lean_ctor_set(v___x_857_, 0, v___x_917_);
v___x_919_ = v___x_857_;
goto v_reusejp_918_;
}
else
{
lean_object* v_reuseFailAlloc_920_; 
v_reuseFailAlloc_920_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_920_, 0, v___x_917_);
v___x_919_ = v_reuseFailAlloc_920_;
goto v_reusejp_918_;
}
v_reusejp_918_:
{
return v___x_919_;
}
}
}
}
else
{
lean_object* v_a_922_; lean_object* v___x_924_; uint8_t v_isShared_925_; uint8_t v_isSharedCheck_929_; 
lean_dec(v_numFields_798_);
lean_dec(v_numParams_797_);
lean_dec(v_induct_796_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v_a_922_ = lean_ctor_get(v___x_854_, 0);
v_isSharedCheck_929_ = !lean_is_exclusive(v___x_854_);
if (v_isSharedCheck_929_ == 0)
{
v___x_924_ = v___x_854_;
v_isShared_925_ = v_isSharedCheck_929_;
goto v_resetjp_923_;
}
else
{
lean_inc(v_a_922_);
lean_dec(v___x_854_);
v___x_924_ = lean_box(0);
v_isShared_925_ = v_isSharedCheck_929_;
goto v_resetjp_923_;
}
v_resetjp_923_:
{
lean_object* v___x_927_; 
if (v_isShared_925_ == 0)
{
v___x_927_ = v___x_924_;
goto v_reusejp_926_;
}
else
{
lean_object* v_reuseFailAlloc_928_; 
v_reuseFailAlloc_928_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_928_, 0, v_a_922_);
v___x_927_ = v_reuseFailAlloc_928_;
goto v_reusejp_926_;
}
v_reusejp_926_:
{
return v___x_927_;
}
}
}
}
v___jp_799_:
{
lean_object* v___x_805_; lean_object* v___x_806_; lean_object* v___x_807_; lean_object* v___x_808_; 
v___x_805_ = lean_unsigned_to_nat(0u);
v___x_806_ = ((lean_object*)(l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___closed__0));
v___x_807_ = lean_alloc_ctor(0, 2, 0);
lean_ctor_set(v___x_807_, 0, v___x_806_);
lean_ctor_set(v___x_807_, 1, v_args_780_);
v___x_808_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg(v_numFields_798_, v_fieldTags_800_, v_numParams_797_, v___x_805_, v___x_807_, v___y_801_, v___y_802_, v___y_803_, v___y_804_);
lean_dec(v_numParams_797_);
lean_dec_ref(v_fieldTags_800_);
lean_dec(v_numFields_798_);
if (lean_obj_tag(v___x_808_) == 0)
{
lean_object* v_a_809_; lean_object* v_fst_810_; lean_object* v_snd_811_; lean_object* v___x_813_; 
v_a_809_ = lean_ctor_get(v___x_808_, 0);
lean_inc(v_a_809_);
lean_dec_ref_known(v___x_808_, 1);
v_fst_810_ = lean_ctor_get(v_a_809_, 0);
lean_inc(v_fst_810_);
v_snd_811_ = lean_ctor_get(v_a_809_, 1);
lean_inc(v_snd_811_);
lean_dec(v_a_809_);
if (v_isShared_783_ == 0)
{
lean_ctor_set(v___x_782_, 2, v_snd_811_);
v___x_813_ = v___x_782_;
goto v_reusejp_812_;
}
else
{
lean_object* v_reuseFailAlloc_838_; 
v_reuseFailAlloc_838_ = lean_alloc_ctor(3, 3, 0);
lean_ctor_set(v_reuseFailAlloc_838_, 0, v_declName_778_);
lean_ctor_set(v_reuseFailAlloc_838_, 1, v_us_779_);
lean_ctor_set(v_reuseFailAlloc_838_, 2, v_snd_811_);
v___x_813_ = v_reuseFailAlloc_838_;
goto v_reusejp_812_;
}
v_reusejp_812_:
{
lean_object* v___x_814_; 
v___x_814_ = l_Lean_Compiler_LCNF_LetDecl_updateValue___redArg(v___x_760_, v_decl_729_, v___x_813_, v___y_802_);
if (lean_obj_tag(v___x_814_) == 0)
{
lean_object* v_a_815_; lean_object* v___x_817_; uint8_t v_isShared_818_; uint8_t v_isSharedCheck_829_; 
v_a_815_ = lean_ctor_get(v___x_814_, 0);
v_isSharedCheck_829_ = !lean_is_exclusive(v___x_814_);
if (v_isSharedCheck_829_ == 0)
{
v___x_817_ = v___x_814_;
v_isShared_818_ = v_isSharedCheck_829_;
goto v_resetjp_816_;
}
else
{
lean_inc(v_a_815_);
lean_dec(v___x_814_);
v___x_817_ = lean_box(0);
v_isShared_818_ = v_isSharedCheck_829_;
goto v_resetjp_816_;
}
v_resetjp_816_:
{
lean_object* v___x_820_; 
if (v_isShared_795_ == 0)
{
lean_ctor_set_tag(v___x_794_, 0);
lean_ctor_set(v___x_794_, 0, v_a_815_);
v___x_820_ = v___x_794_;
goto v_reusejp_819_;
}
else
{
lean_object* v_reuseFailAlloc_828_; 
v_reuseFailAlloc_828_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_828_, 0, v_a_815_);
v___x_820_ = v_reuseFailAlloc_828_;
goto v_reusejp_819_;
}
v_reusejp_819_:
{
lean_object* v___x_821_; lean_object* v___x_823_; 
v___x_821_ = lean_array_push(v_fst_810_, v___x_820_);
if (v_isShared_791_ == 0)
{
lean_ctor_set(v___x_790_, 0, v___x_821_);
v___x_823_ = v___x_790_;
goto v_reusejp_822_;
}
else
{
lean_object* v_reuseFailAlloc_827_; 
v_reuseFailAlloc_827_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_827_, 0, v___x_821_);
v___x_823_ = v_reuseFailAlloc_827_;
goto v_reusejp_822_;
}
v_reusejp_822_:
{
lean_object* v___x_825_; 
if (v_isShared_818_ == 0)
{
lean_ctor_set(v___x_817_, 0, v___x_823_);
v___x_825_ = v___x_817_;
goto v_reusejp_824_;
}
else
{
lean_object* v_reuseFailAlloc_826_; 
v_reuseFailAlloc_826_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_826_, 0, v___x_823_);
v___x_825_ = v_reuseFailAlloc_826_;
goto v_reusejp_824_;
}
v_reusejp_824_:
{
return v___x_825_;
}
}
}
}
}
else
{
lean_object* v_a_830_; lean_object* v___x_832_; uint8_t v_isShared_833_; uint8_t v_isSharedCheck_837_; 
lean_dec(v_fst_810_);
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
v_a_830_ = lean_ctor_get(v___x_814_, 0);
v_isSharedCheck_837_ = !lean_is_exclusive(v___x_814_);
if (v_isSharedCheck_837_ == 0)
{
v___x_832_ = v___x_814_;
v_isShared_833_ = v_isSharedCheck_837_;
goto v_resetjp_831_;
}
else
{
lean_inc(v_a_830_);
lean_dec(v___x_814_);
v___x_832_ = lean_box(0);
v_isShared_833_ = v_isSharedCheck_837_;
goto v_resetjp_831_;
}
v_resetjp_831_:
{
lean_object* v___x_835_; 
if (v_isShared_833_ == 0)
{
v___x_835_ = v___x_832_;
goto v_reusejp_834_;
}
else
{
lean_object* v_reuseFailAlloc_836_; 
v_reuseFailAlloc_836_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_836_, 0, v_a_830_);
v___x_835_ = v_reuseFailAlloc_836_;
goto v_reusejp_834_;
}
v_reusejp_834_:
{
return v___x_835_;
}
}
}
}
}
else
{
lean_object* v_a_839_; lean_object* v___x_841_; uint8_t v_isShared_842_; uint8_t v_isSharedCheck_846_; 
lean_del_object(v___x_794_);
lean_del_object(v___x_790_);
lean_del_object(v___x_782_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_dec_ref(v_decl_729_);
v_a_839_ = lean_ctor_get(v___x_808_, 0);
v_isSharedCheck_846_ = !lean_is_exclusive(v___x_808_);
if (v_isSharedCheck_846_ == 0)
{
v___x_841_ = v___x_808_;
v_isShared_842_ = v_isSharedCheck_846_;
goto v_resetjp_840_;
}
else
{
lean_inc(v_a_839_);
lean_dec(v___x_808_);
v___x_841_ = lean_box(0);
v_isShared_842_ = v_isSharedCheck_846_;
goto v_resetjp_840_;
}
v_resetjp_840_:
{
lean_object* v___x_844_; 
if (v_isShared_842_ == 0)
{
v___x_844_ = v___x_841_;
goto v_reusejp_843_;
}
else
{
lean_object* v_reuseFailAlloc_845_; 
v_reuseFailAlloc_845_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_845_, 0, v_a_839_);
v___x_844_ = v_reuseFailAlloc_845_;
goto v_reusejp_843_;
}
v_reusejp_843_:
{
return v___x_844_;
}
}
}
}
}
}
else
{
lean_del_object(v___x_790_);
lean_dec(v_val_788_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_del_object(v___x_774_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
goto v___jp_735_;
}
}
}
else
{
lean_dec(v___x_787_);
lean_del_object(v___x_782_);
lean_dec_ref(v_args_780_);
lean_dec(v_us_779_);
lean_dec(v_declName_778_);
lean_del_object(v___x_774_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
goto v___jp_735_;
}
}
}
else
{
lean_object* v___x_933_; lean_object* v___x_935_; 
lean_dec(v_value_777_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v___x_933_ = lean_box(0);
if (v_isShared_775_ == 0)
{
lean_ctor_set(v___x_774_, 0, v___x_933_);
v___x_935_ = v___x_774_;
goto v_reusejp_934_;
}
else
{
lean_object* v_reuseFailAlloc_936_; 
v_reuseFailAlloc_936_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_936_, 0, v___x_933_);
v___x_935_ = v_reuseFailAlloc_936_;
goto v_reusejp_934_;
}
v_reusejp_934_:
{
return v___x_935_;
}
}
}
else
{
lean_object* v___x_937_; lean_object* v___x_939_; 
lean_dec(v_a_772_);
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v___x_937_ = lean_box(0);
if (v_isShared_775_ == 0)
{
lean_ctor_set(v___x_774_, 0, v___x_937_);
v___x_939_ = v___x_774_;
goto v_reusejp_938_;
}
else
{
lean_object* v_reuseFailAlloc_940_; 
v_reuseFailAlloc_940_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_940_, 0, v___x_937_);
v___x_939_ = v_reuseFailAlloc_940_;
goto v_reusejp_938_;
}
v_reusejp_938_:
{
return v___x_939_;
}
}
}
}
else
{
lean_object* v_a_942_; lean_object* v___x_944_; uint8_t v_isShared_945_; uint8_t v_isSharedCheck_949_; 
lean_dec_ref_known(v___x_769_, 1);
lean_dec_ref(v_decl_729_);
v_a_942_ = lean_ctor_get(v___x_771_, 0);
v_isSharedCheck_949_ = !lean_is_exclusive(v___x_771_);
if (v_isSharedCheck_949_ == 0)
{
v___x_944_ = v___x_771_;
v_isShared_945_ = v_isSharedCheck_949_;
goto v_resetjp_943_;
}
else
{
lean_inc(v_a_942_);
lean_dec(v___x_771_);
v___x_944_ = lean_box(0);
v_isShared_945_ = v_isSharedCheck_949_;
goto v_resetjp_943_;
}
v_resetjp_943_:
{
lean_object* v___x_947_; 
if (v_isShared_945_ == 0)
{
v___x_947_ = v___x_944_;
goto v_reusejp_946_;
}
else
{
lean_object* v_reuseFailAlloc_948_; 
v_reuseFailAlloc_948_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_948_, 0, v_a_942_);
v___x_947_ = v_reuseFailAlloc_948_;
goto v_reusejp_946_;
}
v_reusejp_946_:
{
return v___x_947_;
}
}
}
}
else
{
lean_object* v___x_950_; lean_object* v___x_952_; 
lean_dec(v___x_769_);
lean_dec_ref(v_decl_729_);
v___x_950_ = lean_box(0);
if (v_isShared_765_ == 0)
{
lean_ctor_set(v___x_764_, 0, v___x_950_);
v___x_952_ = v___x_764_;
goto v_reusejp_951_;
}
else
{
lean_object* v_reuseFailAlloc_953_; 
v_reuseFailAlloc_953_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v_reuseFailAlloc_953_, 0, v___x_950_);
v___x_952_ = v_reuseFailAlloc_953_;
goto v_reusejp_951_;
}
v_reusejp_951_:
{
return v___x_952_;
}
}
}
else
{
lean_dec_ref(v_value_767_);
lean_del_object(v___x_764_);
lean_dec_ref(v_decl_729_);
goto v___jp_738_;
}
}
else
{
lean_dec(v_val_766_);
lean_del_object(v___x_764_);
lean_dec_ref(v_decl_729_);
goto v___jp_738_;
}
}
else
{
lean_del_object(v___x_764_);
lean_dec(v_a_762_);
lean_dec_ref(v_decl_729_);
goto v___jp_738_;
}
}
}
else
{
lean_object* v_a_955_; lean_object* v___x_957_; uint8_t v_isShared_958_; uint8_t v_isSharedCheck_962_; 
lean_dec_ref(v_decl_729_);
v_a_955_ = lean_ctor_get(v___x_761_, 0);
v_isSharedCheck_962_ = !lean_is_exclusive(v___x_761_);
if (v_isSharedCheck_962_ == 0)
{
v___x_957_ = v___x_761_;
v_isShared_958_ = v_isSharedCheck_962_;
goto v_resetjp_956_;
}
else
{
lean_inc(v_a_955_);
lean_dec(v___x_761_);
v___x_957_ = lean_box(0);
v_isShared_958_ = v_isSharedCheck_962_;
goto v_resetjp_956_;
}
v_resetjp_956_:
{
lean_object* v___x_960_; 
if (v_isShared_958_ == 0)
{
v___x_960_ = v___x_957_;
goto v_reusejp_959_;
}
else
{
lean_object* v_reuseFailAlloc_961_; 
v_reuseFailAlloc_961_ = lean_alloc_ctor(1, 1, 0);
lean_ctor_set(v_reuseFailAlloc_961_, 0, v_a_955_);
v___x_960_ = v_reuseFailAlloc_961_;
goto v_reusejp_959_;
}
v_reusejp_959_:
{
return v___x_960_;
}
}
}
}
else
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
}
else
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
}
}
}
else
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
}
else
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
}
else
{
lean_dec_ref(v_decl_729_);
goto v___jp_741_;
}
v___jp_735_:
{
lean_object* v___x_736_; lean_object* v___x_737_; 
v___x_736_ = lean_box(0);
v___x_737_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_737_, 0, v___x_736_);
return v___x_737_;
}
v___jp_738_:
{
lean_object* v___x_739_; lean_object* v___x_740_; 
v___x_739_ = lean_box(0);
v___x_740_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_740_, 0, v___x_739_);
return v___x_740_;
}
v___jp_741_:
{
lean_object* v___x_742_; lean_object* v___x_743_; 
v___x_742_ = lean_box(0);
v___x_743_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_743_, 0, v___x_742_);
return v___x_743_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore___boxed(lean_object* v_decl_963_, lean_object* v_a_964_, lean_object* v_a_965_, lean_object* v_a_966_, lean_object* v_a_967_, lean_object* v_a_968_){
_start:
{
lean_object* v_res_969_; 
v_res_969_ = l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore(v_decl_963_, v_a_964_, v_a_965_, v_a_966_, v_a_967_);
lean_dec(v_a_967_);
lean_dec_ref(v_a_966_);
lean_dec(v_a_965_);
lean_dec_ref(v_a_964_);
return v_res_969_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0(lean_object* v_upperBound_970_, lean_object* v_fieldTags_971_, lean_object* v___x_972_, lean_object* v_inst_973_, lean_object* v_R_974_, lean_object* v_a_975_, lean_object* v_b_976_, lean_object* v_c_977_, lean_object* v___y_978_, lean_object* v___y_979_, lean_object* v___y_980_, lean_object* v___y_981_){
_start:
{
lean_object* v___x_983_; 
v___x_983_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___redArg(v_upperBound_970_, v_fieldTags_971_, v___x_972_, v_a_975_, v_b_976_, v___y_978_, v___y_979_, v___y_980_, v___y_981_);
return v___x_983_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0___boxed(lean_object* v_upperBound_984_, lean_object* v_fieldTags_985_, lean_object* v___x_986_, lean_object* v_inst_987_, lean_object* v_R_988_, lean_object* v_a_989_, lean_object* v_b_990_, lean_object* v_c_991_, lean_object* v___y_992_, lean_object* v___y_993_, lean_object* v___y_994_, lean_object* v___y_995_, lean_object* v___y_996_){
_start:
{
lean_object* v_res_997_; 
v_res_997_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__0(v_upperBound_984_, v_fieldTags_985_, v___x_986_, v_inst_987_, v_R_988_, v_a_989_, v_b_990_, v_c_991_, v___y_992_, v___y_993_, v___y_994_, v___y_995_);
lean_dec(v___y_995_);
lean_dec_ref(v___y_994_);
lean_dec(v___y_993_);
lean_dec_ref(v___y_992_);
lean_dec(v___x_986_);
lean_dec_ref(v_fieldTags_985_);
lean_dec(v_upperBound_984_);
return v_res_997_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1(lean_object* v_val_998_, lean_object* v_kids_999_, lean_object* v_upperBound_1000_, lean_object* v_val_1001_, lean_object* v_val_1002_, lean_object* v_inst_1003_, lean_object* v_R_1004_, lean_object* v_a_1005_, lean_object* v_b_1006_, lean_object* v_c_1007_, lean_object* v___y_1008_, lean_object* v___y_1009_, lean_object* v___y_1010_, lean_object* v___y_1011_){
_start:
{
lean_object* v___x_1013_; 
v___x_1013_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___redArg(v_val_998_, v_kids_999_, v_upperBound_1000_, v_val_1001_, v_val_1002_, v_a_1005_, v_b_1006_);
return v___x_1013_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1___boxed(lean_object* v_val_1014_, lean_object* v_kids_1015_, lean_object* v_upperBound_1016_, lean_object* v_val_1017_, lean_object* v_val_1018_, lean_object* v_inst_1019_, lean_object* v_R_1020_, lean_object* v_a_1021_, lean_object* v_b_1022_, lean_object* v_c_1023_, lean_object* v___y_1024_, lean_object* v___y_1025_, lean_object* v___y_1026_, lean_object* v___y_1027_, lean_object* v___y_1028_){
_start:
{
lean_object* v_res_1029_; 
v_res_1029_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore_spec__1(v_val_1014_, v_kids_1015_, v_upperBound_1016_, v_val_1017_, v_val_1018_, v_inst_1019_, v_R_1020_, v_a_1021_, v_b_1022_, v_c_1023_, v___y_1024_, v___y_1025_, v___y_1026_, v___y_1027_);
lean_dec(v___y_1027_);
lean_dec_ref(v___y_1026_);
lean_dec(v___y_1025_);
lean_dec_ref(v___y_1024_);
lean_dec_ref(v_val_1018_);
lean_dec_ref(v_val_1017_);
lean_dec(v_upperBound_1016_);
lean_dec_ref(v_kids_1015_);
return v_res_1029_;
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_pushMarker_x3f(lean_object* v_decl_1030_, lean_object* v_a_1031_, lean_object* v_a_1032_, lean_object* v_a_1033_, lean_object* v_a_1034_){
_start:
{
lean_object* v_value_1039_; 
v_value_1039_ = lean_ctor_get(v_decl_1030_, 3);
if (lean_obj_tag(v_value_1039_) == 3)
{
lean_object* v_declName_1040_; 
v_declName_1040_ = lean_ctor_get(v_value_1039_, 0);
if (lean_obj_tag(v_declName_1040_) == 1)
{
lean_object* v_pre_1041_; 
v_pre_1041_ = lean_ctor_get(v_declName_1040_, 0);
if (lean_obj_tag(v_pre_1041_) == 0)
{
lean_object* v_str_1042_; lean_object* v___x_1043_; uint8_t v___x_1044_; 
v_str_1042_ = lean_ctor_get(v_declName_1040_, 1);
v___x_1043_ = ((lean_object*)(l_Lean_Compiler_LCNF_Uniqueness_mkMarkerValue___closed__2));
v___x_1044_ = lean_string_dec_eq(v_str_1042_, v___x_1043_);
if (v___x_1044_ == 0)
{
lean_dec_ref(v_decl_1030_);
goto v___jp_1036_;
}
else
{
lean_object* v___x_1045_; 
v___x_1045_ = l___private_Lean_Compiler_LCNF_Uniqueness_Tag_0__Lean_Compiler_LCNF_Uniqueness_pushMarkerCore(v_decl_1030_, v_a_1031_, v_a_1032_, v_a_1033_, v_a_1034_);
return v___x_1045_;
}
}
else
{
lean_dec_ref(v_decl_1030_);
goto v___jp_1036_;
}
}
else
{
lean_dec_ref(v_decl_1030_);
goto v___jp_1036_;
}
}
else
{
lean_dec_ref(v_decl_1030_);
goto v___jp_1036_;
}
v___jp_1036_:
{
lean_object* v___x_1037_; lean_object* v___x_1038_; 
v___x_1037_ = lean_box(0);
v___x_1038_ = lean_alloc_ctor(0, 1, 0);
lean_ctor_set(v___x_1038_, 0, v___x_1037_);
return v___x_1038_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Compiler_LCNF_Uniqueness_pushMarker_x3f___boxed(lean_object* v_decl_1046_, lean_object* v_a_1047_, lean_object* v_a_1048_, lean_object* v_a_1049_, lean_object* v_a_1050_, lean_object* v_a_1051_){
_start:
{
lean_object* v_res_1052_; 
v_res_1052_ = l_Lean_Compiler_LCNF_Uniqueness_pushMarker_x3f(v_decl_1046_, v_a_1047_, v_a_1048_, v_a_1049_, v_a_1050_);
lean_dec(v_a_1050_);
lean_dec_ref(v_a_1049_);
lean_dec(v_a_1048_);
lean_dec_ref(v_a_1047_);
return v_res_1052_;
}
}
lean_object* runtime_initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_InferType(uint8_t builtin);
lean_object* runtime_initialize_Lean_Compiler_LCNF_MonoTypes(uint8_t builtin);
lean_object* runtime_initialize_Init_Data_String_Basic(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Tag(uint8_t builtin) {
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
res = runtime_initialize_Lean_Compiler_LCNF_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_MonoTypes(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Init_Data_String_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Compiler_LCNF_Uniqueness_Tag(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Compiler_LCNF_CompilerM(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Contract(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_InferType(uint8_t builtin);
lean_object* initialize_Lean_Compiler_LCNF_MonoTypes(uint8_t builtin);
lean_object* initialize_Init_Data_String_Basic(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Compiler_LCNF_Uniqueness_Tag(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Compiler_LCNF_CompilerM(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_Uniqueness_Contract(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_InferType(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Lean_Compiler_LCNF_MonoTypes(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init_Data_String_Basic(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Compiler_LCNF_Uniqueness_Tag(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Compiler_LCNF_Uniqueness_Tag(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Compiler_LCNF_Uniqueness_Tag(builtin);
}
#ifdef __cplusplus
}
#endif
