// Lean compiler output
// Module: Lean.Server.Completion.CompletionItemCompression
// Imports: public import Lean.Data.Lsp.LanguageFeatures import Init.Omega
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
uint8_t lean_nat_dec_eq(lean_object*, lean_object*);
uint32_t lean_string_utf8_get_fast(lean_object*, lean_object*);
lean_object* lean_string_utf8_next_fast(lean_object*, lean_object*);
lean_object* l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(lean_object*, uint32_t);
lean_object* lean_string_append(lean_object*, lean_object*);
lean_object* lean_nat_add(lean_object*, lean_object*);
lean_object* lean_array_get_size(lean_object*);
lean_object* lean_nat_sub(lean_object*, lean_object*);
uint8_t lean_nat_dec_lt(lean_object*, lean_object*);
lean_object* lean_array_fget_borrowed(lean_object*, lean_object*);
lean_object* l_Lean_Name_toString(lean_object*, uint8_t);
uint8_t l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(lean_object*);
lean_object* lean_string_utf8_byte_size(lean_object*);
lean_object* l_Nat_reprFast(lean_object*);
lean_object* lean_obj_tag_nat(lean_object*);
lean_object* l_WellFounded_opaqueFix_u2083___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "]"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "\""};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "\"c"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "\"f"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = ","};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "["};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "}"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "{\"kind\":\""};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "\",\"value\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "plaintext"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = "markdown"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 14, .m_capacity = 14, .m_length = 13, .m_data = "{\"character\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = ",\"line\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 8, .m_capacity = 8, .m_length = 7, .m_data = "{\"end\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = ",\"start\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = ",\"replace\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = "{\"insert\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 12, .m_capacity = 12, .m_length = 11, .m_data = ",\"newText\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast(lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 2, .m_capacity = 2, .m_length = 1, .m_data = "1"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = ",\"tags\":["};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__0 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__0_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = ",\"data\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__1 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__1_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 13, .m_capacity = 13, .m_length = 12, .m_data = ",\"sortText\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__2 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__2_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 13, .m_capacity = 13, .m_length = 12, .m_data = ",\"textEdit\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__3 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__3_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 9, .m_capacity = 9, .m_length = 8, .m_data = ",\"kind\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__4 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__4_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__5_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 18, .m_capacity = 18, .m_length = 17, .m_data = ",\"documentation\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__5 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__5_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__6_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = ",\"detail\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__6 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__6_value;
static const lean_string_object l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__7_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 10, .m_capacity = 10, .m_length = 9, .m_data = "{\"label\":"};
static const lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__7 = (const lean_object*)&l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__7_value;
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast(lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg___boxed(lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast___boxed(lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___boxed(lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*, lean_object*);
static const lean_string_object l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__0_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 17, .m_capacity = 17, .m_length = 16, .m_data = "{\"isIncomplete\":"};
static const lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__0 = (const lean_object*)&l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__0_value;
static const lean_string_object l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__1_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 11, .m_capacity = 11, .m_length = 10, .m_data = ",\"items\":["};
static const lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__1 = (const lean_object*)&l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__1_value;
static const lean_string_object l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__2_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 3, .m_capacity = 3, .m_length = 2, .m_data = "]}"};
static const lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__2 = (const lean_object*)&l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__2_value;
static const lean_string_object l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__3_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 6, .m_capacity = 6, .m_length = 5, .m_data = "false"};
static const lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__3 = (const lean_object*)&l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__3_value;
static const lean_string_object l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__4_value = {.m_header = {.m_rc = 0, .m_cs_sz = 0, .m_other = 0, .m_tag = 249}, .m_size = 5, .m_capacity = 5, .m_length = 4, .m_data = "true"};
static const lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__4 = (const lean_object*)&l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__4_value;
LEAN_EXPORT lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast(lean_object*);
LEAN_EXPORT lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___boxed(lean_object*);
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0(lean_object* v___x_1_, lean_object* v___x_2_, lean_object* v_it_3_, lean_object* v_acc_4_, lean_object* v_hP_5_, lean_object* v_recur_6_){
_start:
{
uint8_t v_decide_7_; 
v_decide_7_ = lean_nat_dec_eq(v_it_3_, v___x_1_);
if (v_decide_7_ == 0)
{
uint32_t v___x_8_; lean_object* v___x_9_; lean_object* v___x_10_; lean_object* v___x_11_; 
v___x_8_ = lean_string_utf8_get_fast(v___x_2_, v_it_3_);
v___x_9_ = lean_string_utf8_next_fast(v___x_2_, v_it_3_);
v___x_10_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_4_, v___x_8_);
v___x_11_ = lean_apply_4(v_recur_6_, v___x_9_, v___x_10_, lean_box(0), lean_box(0));
return v___x_11_;
}
else
{
lean_dec_ref(v_recur_6_);
return v_acc_4_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed(lean_object* v___x_12_, lean_object* v___x_13_, lean_object* v_it_14_, lean_object* v_acc_15_, lean_object* v_hP_16_, lean_object* v_recur_17_){
_start:
{
lean_object* v_res_18_; 
v_res_18_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0(v___x_12_, v___x_13_, v_it_14_, v_acc_15_, v_hP_16_, v_recur_17_);
lean_dec(v_it_14_);
lean_dec_ref(v___x_13_);
lean_dec(v___x_12_);
return v_res_18_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2(lean_object* v___x_19_, lean_object* v_uri_20_, lean_object* v_it_21_, lean_object* v_acc_22_, lean_object* v_hP_23_, lean_object* v_recur_24_){
_start:
{
uint8_t v_decide_25_; 
v_decide_25_ = lean_nat_dec_eq(v_it_21_, v___x_19_);
if (v_decide_25_ == 0)
{
uint32_t v___x_26_; lean_object* v___x_27_; lean_object* v___x_28_; lean_object* v___x_29_; 
v___x_26_ = lean_string_utf8_get_fast(v_uri_20_, v_it_21_);
v___x_27_ = lean_string_utf8_next_fast(v_uri_20_, v_it_21_);
v___x_28_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_22_, v___x_26_);
v___x_29_ = lean_apply_4(v_recur_24_, v___x_27_, v___x_28_, lean_box(0), lean_box(0));
return v___x_29_;
}
else
{
lean_dec_ref(v_recur_24_);
return v_acc_22_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2___boxed(lean_object* v___x_30_, lean_object* v_uri_31_, lean_object* v_it_32_, lean_object* v_acc_33_, lean_object* v_hP_34_, lean_object* v_recur_35_){
_start:
{
lean_object* v_res_36_; 
v_res_36_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2(v___x_30_, v_uri_31_, v_it_32_, v_acc_33_, v_hP_34_, v_recur_35_);
lean_dec(v_it_32_);
lean_dec_ref(v_uri_31_);
lean_dec(v___x_30_);
return v_res_36_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast(lean_object* v_acc_43_, lean_object* v_data_44_){
_start:
{
lean_object* v_acc_46_; lean_object* v___y_50_; lean_object* v___y_54_; lean_object* v_uri_57_; lean_object* v_pos_58_; lean_object* v_cPos_x3f_59_; lean_object* v_id_x3f_60_; lean_object* v___y_62_; lean_object* v_acc_63_; lean_object* v___y_89_; lean_object* v___x_103_; lean_object* v_acc_104_; lean_object* v___x_105_; lean_object* v_acc_106_; uint8_t v___x_107_; 
v_uri_57_ = lean_ctor_get(v_data_44_, 0);
lean_inc_ref(v_uri_57_);
v_pos_58_ = lean_ctor_get(v_data_44_, 1);
lean_inc_ref(v_pos_58_);
v_cPos_x3f_59_ = lean_ctor_get(v_data_44_, 2);
lean_inc(v_cPos_x3f_59_);
v_id_x3f_60_ = lean_ctor_get(v_data_44_, 3);
lean_inc(v_id_x3f_60_);
lean_dec_ref(v_data_44_);
v___x_103_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5));
v_acc_104_ = lean_string_append(v_acc_43_, v___x_103_);
v___x_105_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_106_ = lean_string_append(v_acc_104_, v___x_105_);
v___x_107_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_uri_57_);
if (v___x_107_ == 0)
{
lean_object* v___x_108_; lean_object* v___x_109_; 
v___x_108_ = lean_string_append(v_acc_106_, v_uri_57_);
lean_dec_ref(v_uri_57_);
v___x_109_ = lean_string_append(v___x_108_, v___x_105_);
v___y_89_ = v___x_109_;
goto v___jp_88_;
}
else
{
lean_object* v___x_110_; lean_object* v___f_111_; lean_object* v___x_112_; lean_object* v___x_113_; lean_object* v___x_114_; 
v___x_110_ = lean_string_utf8_byte_size(v_uri_57_);
v___f_111_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2___boxed), 6, 2);
lean_closure_set(v___f_111_, 0, v___x_110_);
lean_closure_set(v___f_111_, 1, v_uri_57_);
v___x_112_ = lean_unsigned_to_nat(0u);
v___x_113_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_111_, v___x_112_, v_acc_106_, lean_box(0));
v___x_114_ = lean_string_append(v___x_113_, v___x_105_);
v___y_89_ = v___x_114_;
goto v___jp_88_;
}
v___jp_45_:
{
lean_object* v___x_47_; lean_object* v___x_48_; 
v___x_47_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0));
v___x_48_ = lean_string_append(v_acc_46_, v___x_47_);
return v___x_48_;
}
v___jp_49_:
{
lean_object* v___x_51_; lean_object* v_acc_52_; 
v___x_51_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_52_ = lean_string_append(v___y_50_, v___x_51_);
v_acc_46_ = v_acc_52_;
goto v___jp_45_;
}
v___jp_53_:
{
lean_object* v___x_55_; lean_object* v_acc_56_; 
v___x_55_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_56_ = lean_string_append(v___y_54_, v___x_55_);
v_acc_46_ = v_acc_56_;
goto v___jp_45_;
}
v___jp_61_:
{
if (lean_obj_tag(v_id_x3f_60_) == 1)
{
lean_object* v_val_64_; lean_object* v_acc_65_; 
v_val_64_ = lean_ctor_get(v_id_x3f_60_, 0);
lean_inc(v_val_64_);
lean_dec_ref_known(v_id_x3f_60_, 1);
v_acc_65_ = lean_string_append(v_acc_63_, v___y_62_);
if (lean_obj_tag(v_val_64_) == 0)
{
lean_object* v_declName_66_; lean_object* v___x_67_; lean_object* v_acc_68_; uint8_t v___x_69_; lean_object* v___x_70_; uint8_t v___x_71_; 
v_declName_66_ = lean_ctor_get(v_val_64_, 0);
lean_inc(v_declName_66_);
lean_dec_ref_known(v_val_64_, 1);
v___x_67_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2));
v_acc_68_ = lean_string_append(v_acc_65_, v___x_67_);
v___x_69_ = 1;
v___x_70_ = l_Lean_Name_toString(v_declName_66_, v___x_69_);
v___x_71_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_70_);
if (v___x_71_ == 0)
{
lean_object* v___x_72_; 
v___x_72_ = lean_string_append(v_acc_68_, v___x_70_);
lean_dec_ref(v___x_70_);
v___y_50_ = v___x_72_;
goto v___jp_49_;
}
else
{
lean_object* v___x_73_; lean_object* v___f_74_; lean_object* v___x_75_; lean_object* v___x_76_; 
v___x_73_ = lean_string_utf8_byte_size(v___x_70_);
v___f_74_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_74_, 0, v___x_73_);
lean_closure_set(v___f_74_, 1, v___x_70_);
v___x_75_ = lean_unsigned_to_nat(0u);
v___x_76_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_74_, v___x_75_, v_acc_68_, lean_box(0));
v___y_50_ = v___x_76_;
goto v___jp_49_;
}
}
else
{
lean_object* v_id_77_; lean_object* v___x_78_; lean_object* v_acc_79_; uint8_t v___x_80_; lean_object* v___x_81_; uint8_t v___x_82_; 
v_id_77_ = lean_ctor_get(v_val_64_, 0);
lean_inc(v_id_77_);
lean_dec_ref_known(v_val_64_, 1);
v___x_78_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3));
v_acc_79_ = lean_string_append(v_acc_65_, v___x_78_);
v___x_80_ = 1;
v___x_81_ = l_Lean_Name_toString(v_id_77_, v___x_80_);
v___x_82_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_81_);
if (v___x_82_ == 0)
{
lean_object* v___x_83_; 
v___x_83_ = lean_string_append(v_acc_79_, v___x_81_);
lean_dec_ref(v___x_81_);
v___y_54_ = v___x_83_;
goto v___jp_53_;
}
else
{
lean_object* v___x_84_; lean_object* v___f_85_; lean_object* v___x_86_; lean_object* v___x_87_; 
v___x_84_ = lean_string_utf8_byte_size(v___x_81_);
v___f_85_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_85_, 0, v___x_84_);
lean_closure_set(v___f_85_, 1, v___x_81_);
v___x_86_ = lean_unsigned_to_nat(0u);
v___x_87_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_85_, v___x_86_, v_acc_79_, lean_box(0));
v___y_54_ = v___x_87_;
goto v___jp_53_;
}
}
}
else
{
lean_dec(v_id_x3f_60_);
v_acc_46_ = v_acc_63_;
goto v___jp_45_;
}
}
v___jp_88_:
{
lean_object* v_line_90_; lean_object* v_character_91_; lean_object* v___x_92_; lean_object* v___x_93_; lean_object* v___x_94_; lean_object* v_acc_95_; lean_object* v___x_96_; lean_object* v___x_97_; lean_object* v_acc_98_; 
v_line_90_ = lean_ctor_get(v_pos_58_, 0);
lean_inc(v_line_90_);
v_character_91_ = lean_ctor_get(v_pos_58_, 1);
lean_inc(v_character_91_);
lean_dec_ref(v_pos_58_);
v___x_92_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4));
v___x_93_ = lean_string_append(v___y_89_, v___x_92_);
v___x_94_ = l_Nat_reprFast(v_line_90_);
v_acc_95_ = lean_string_append(v___x_93_, v___x_94_);
lean_dec_ref(v___x_94_);
v___x_96_ = lean_string_append(v_acc_95_, v___x_92_);
v___x_97_ = l_Nat_reprFast(v_character_91_);
v_acc_98_ = lean_string_append(v___x_96_, v___x_97_);
lean_dec_ref(v___x_97_);
if (lean_obj_tag(v_cPos_x3f_59_) == 1)
{
lean_object* v_val_99_; lean_object* v___x_100_; lean_object* v___x_101_; lean_object* v_acc_102_; 
v_val_99_ = lean_ctor_get(v_cPos_x3f_59_, 0);
lean_inc(v_val_99_);
lean_dec_ref_known(v_cPos_x3f_59_, 1);
v___x_100_ = lean_string_append(v_acc_98_, v___x_92_);
v___x_101_ = l_Nat_reprFast(v_val_99_);
v_acc_102_ = lean_string_append(v___x_100_, v___x_101_);
lean_dec_ref(v___x_101_);
v___y_62_ = v___x_92_;
v_acc_63_ = v_acc_102_;
goto v___jp_61_;
}
else
{
lean_dec(v_cPos_x3f_59_);
v___y_62_ = v___x_92_;
v_acc_63_ = v_acc_98_;
goto v___jp_61_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0(lean_object* v___x_115_, lean_object* v_value_116_, lean_object* v_it_117_, lean_object* v_acc_118_, lean_object* v_hP_119_, lean_object* v_recur_120_){
_start:
{
uint8_t v_decide_121_; 
v_decide_121_ = lean_nat_dec_eq(v_it_117_, v___x_115_);
if (v_decide_121_ == 0)
{
uint32_t v___x_122_; lean_object* v___x_123_; lean_object* v___x_124_; lean_object* v___x_125_; 
v___x_122_ = lean_string_utf8_get_fast(v_value_116_, v_it_117_);
v___x_123_ = lean_string_utf8_next_fast(v_value_116_, v_it_117_);
v___x_124_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_118_, v___x_122_);
v___x_125_ = lean_apply_4(v_recur_120_, v___x_123_, v___x_124_, lean_box(0), lean_box(0));
return v___x_125_;
}
else
{
lean_dec_ref(v_recur_120_);
return v_acc_118_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0___boxed(lean_object* v___x_126_, lean_object* v_value_127_, lean_object* v_it_128_, lean_object* v_acc_129_, lean_object* v_hP_130_, lean_object* v_recur_131_){
_start:
{
lean_object* v_res_132_; 
v_res_132_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0(v___x_126_, v_value_127_, v_it_128_, v_acc_129_, v_hP_130_, v_recur_131_);
lean_dec(v_it_128_);
lean_dec_ref(v_value_127_);
lean_dec(v___x_126_);
return v_res_132_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast(lean_object* v_acc_138_, lean_object* v_c_139_){
_start:
{
lean_object* v___y_141_; uint8_t v_kind_144_; lean_object* v_value_145_; lean_object* v___y_147_; 
v_kind_144_ = lean_ctor_get_uint8(v_c_139_, sizeof(void*)*1);
v_value_145_ = lean_ctor_get(v_c_139_, 0);
lean_inc_ref(v_value_145_);
lean_dec_ref(v_c_139_);
if (v_kind_144_ == 0)
{
lean_object* v___x_163_; 
v___x_163_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3));
v___y_147_ = v___x_163_;
goto v___jp_146_;
}
else
{
lean_object* v___x_164_; 
v___x_164_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4));
v___y_147_ = v___x_164_;
goto v___jp_146_;
}
v___jp_140_:
{
lean_object* v___x_142_; lean_object* v___x_143_; 
v___x_142_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_143_ = lean_string_append(v___y_141_, v___x_142_);
return v___x_143_;
}
v___jp_146_:
{
lean_object* v___x_148_; lean_object* v___x_149_; lean_object* v___x_150_; lean_object* v___x_151_; lean_object* v_acc_152_; lean_object* v___x_153_; lean_object* v_acc_154_; uint8_t v___x_155_; 
v___x_148_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1));
v___x_149_ = lean_string_append(v_acc_138_, v___x_148_);
v___x_150_ = lean_string_append(v___x_149_, v___y_147_);
v___x_151_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2));
v_acc_152_ = lean_string_append(v___x_150_, v___x_151_);
v___x_153_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_154_ = lean_string_append(v_acc_152_, v___x_153_);
v___x_155_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_value_145_);
if (v___x_155_ == 0)
{
lean_object* v___x_156_; lean_object* v___x_157_; 
v___x_156_ = lean_string_append(v_acc_154_, v_value_145_);
lean_dec_ref(v_value_145_);
v___x_157_ = lean_string_append(v___x_156_, v___x_153_);
v___y_141_ = v___x_157_;
goto v___jp_140_;
}
else
{
lean_object* v___x_158_; lean_object* v___f_159_; lean_object* v___x_160_; lean_object* v___x_161_; lean_object* v___x_162_; 
v___x_158_ = lean_string_utf8_byte_size(v_value_145_);
v___f_159_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_159_, 0, v___x_158_);
lean_closure_set(v___f_159_, 1, v_value_145_);
v___x_160_ = lean_unsigned_to_nat(0u);
v___x_161_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_159_, v___x_160_, v_acc_154_, lean_box(0));
v___x_162_ = lean_string_append(v___x_161_, v___x_153_);
v___y_141_ = v___x_162_;
goto v___jp_140_;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast(lean_object* v_acc_167_, lean_object* v_p_168_){
_start:
{
lean_object* v_line_169_; lean_object* v_character_170_; lean_object* v___x_171_; lean_object* v___x_172_; lean_object* v___x_173_; lean_object* v___x_174_; lean_object* v___x_175_; lean_object* v___x_176_; lean_object* v___x_177_; lean_object* v___x_178_; lean_object* v___x_179_; lean_object* v___x_180_; 
v_line_169_ = lean_ctor_get(v_p_168_, 0);
lean_inc(v_line_169_);
v_character_170_ = lean_ctor_get(v_p_168_, 1);
lean_inc(v_character_170_);
lean_dec_ref(v_p_168_);
v___x_171_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_172_ = lean_string_append(v_acc_167_, v___x_171_);
v___x_173_ = l_Nat_reprFast(v_character_170_);
v___x_174_ = lean_string_append(v___x_172_, v___x_173_);
lean_dec_ref(v___x_173_);
v___x_175_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_176_ = lean_string_append(v___x_174_, v___x_175_);
v___x_177_ = l_Nat_reprFast(v_line_169_);
v___x_178_ = lean_string_append(v___x_176_, v___x_177_);
lean_dec_ref(v___x_177_);
v___x_179_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_180_ = lean_string_append(v___x_178_, v___x_179_);
return v___x_180_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast(lean_object* v_acc_183_, lean_object* v_range_184_){
_start:
{
lean_object* v_end_185_; lean_object* v_start_186_; lean_object* v_line_187_; lean_object* v_character_188_; lean_object* v_line_189_; lean_object* v_character_190_; lean_object* v___x_191_; lean_object* v_acc_192_; lean_object* v___x_193_; lean_object* v___x_194_; lean_object* v___x_195_; lean_object* v___x_196_; lean_object* v___x_197_; lean_object* v___x_198_; lean_object* v___x_199_; lean_object* v___x_200_; lean_object* v___x_201_; lean_object* v_acc_202_; lean_object* v___x_203_; lean_object* v_acc_204_; lean_object* v___x_205_; lean_object* v___x_206_; lean_object* v___x_207_; lean_object* v___x_208_; lean_object* v___x_209_; lean_object* v___x_210_; lean_object* v_acc_211_; lean_object* v___x_212_; 
v_end_185_ = lean_ctor_get(v_range_184_, 1);
lean_inc_ref(v_end_185_);
v_start_186_ = lean_ctor_get(v_range_184_, 0);
lean_inc_ref(v_start_186_);
lean_dec_ref(v_range_184_);
v_line_187_ = lean_ctor_get(v_end_185_, 0);
lean_inc(v_line_187_);
v_character_188_ = lean_ctor_get(v_end_185_, 1);
lean_inc(v_character_188_);
lean_dec_ref(v_end_185_);
v_line_189_ = lean_ctor_get(v_start_186_, 0);
lean_inc(v_line_189_);
v_character_190_ = lean_ctor_get(v_start_186_, 1);
lean_inc(v_character_190_);
lean_dec_ref(v_start_186_);
v___x_191_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_192_ = lean_string_append(v_acc_183_, v___x_191_);
v___x_193_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_194_ = lean_string_append(v_acc_192_, v___x_193_);
v___x_195_ = l_Nat_reprFast(v_character_188_);
v___x_196_ = lean_string_append(v___x_194_, v___x_195_);
lean_dec_ref(v___x_195_);
v___x_197_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_198_ = lean_string_append(v___x_196_, v___x_197_);
v___x_199_ = l_Nat_reprFast(v_line_187_);
v___x_200_ = lean_string_append(v___x_198_, v___x_199_);
lean_dec_ref(v___x_199_);
v___x_201_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_202_ = lean_string_append(v___x_200_, v___x_201_);
v___x_203_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_204_ = lean_string_append(v_acc_202_, v___x_203_);
v___x_205_ = lean_string_append(v_acc_204_, v___x_193_);
v___x_206_ = l_Nat_reprFast(v_character_190_);
v___x_207_ = lean_string_append(v___x_205_, v___x_206_);
lean_dec_ref(v___x_206_);
v___x_208_ = lean_string_append(v___x_207_, v___x_197_);
v___x_209_ = l_Nat_reprFast(v_line_189_);
v___x_210_ = lean_string_append(v___x_208_, v___x_209_);
lean_dec_ref(v___x_209_);
v_acc_211_ = lean_string_append(v___x_210_, v___x_201_);
v___x_212_ = lean_string_append(v_acc_211_, v___x_201_);
return v___x_212_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0(lean_object* v___x_213_, lean_object* v_newText_214_, lean_object* v_it_215_, lean_object* v_acc_216_, lean_object* v_hP_217_, lean_object* v_recur_218_){
_start:
{
uint8_t v_decide_219_; 
v_decide_219_ = lean_nat_dec_eq(v_it_215_, v___x_213_);
if (v_decide_219_ == 0)
{
uint32_t v___x_220_; lean_object* v___x_221_; lean_object* v___x_222_; lean_object* v___x_223_; 
v___x_220_ = lean_string_utf8_get_fast(v_newText_214_, v_it_215_);
v___x_221_ = lean_string_utf8_next_fast(v_newText_214_, v_it_215_);
v___x_222_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_216_, v___x_220_);
v___x_223_ = lean_apply_4(v_recur_218_, v___x_221_, v___x_222_, lean_box(0), lean_box(0));
return v___x_223_;
}
else
{
lean_dec_ref(v_recur_218_);
return v_acc_216_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0___boxed(lean_object* v___x_224_, lean_object* v_newText_225_, lean_object* v_it_226_, lean_object* v_acc_227_, lean_object* v_hP_228_, lean_object* v_recur_229_){
_start:
{
lean_object* v_res_230_; 
v_res_230_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0(v___x_224_, v_newText_225_, v_it_226_, v_acc_227_, v_hP_228_, v_recur_229_);
lean_dec(v_it_226_);
lean_dec_ref(v_newText_225_);
lean_dec(v___x_224_);
return v_res_230_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast(lean_object* v_acc_234_, lean_object* v_edit_235_){
_start:
{
lean_object* v_newText_236_; lean_object* v_insert_237_; lean_object* v_replace_238_; lean_object* v___y_240_; lean_object* v_end_272_; lean_object* v_start_273_; lean_object* v_line_274_; lean_object* v_character_275_; lean_object* v_line_276_; lean_object* v_character_277_; lean_object* v___x_278_; lean_object* v_acc_279_; lean_object* v___x_280_; lean_object* v_acc_281_; lean_object* v___x_282_; lean_object* v___x_283_; lean_object* v___x_284_; lean_object* v___x_285_; lean_object* v___x_286_; lean_object* v___x_287_; lean_object* v___x_288_; lean_object* v___x_289_; lean_object* v___x_290_; lean_object* v_acc_291_; lean_object* v___x_292_; lean_object* v_acc_293_; lean_object* v___x_294_; lean_object* v___x_295_; lean_object* v___x_296_; lean_object* v___x_297_; lean_object* v___x_298_; lean_object* v___x_299_; lean_object* v_acc_300_; lean_object* v_acc_301_; lean_object* v___x_302_; lean_object* v_acc_303_; lean_object* v___x_304_; lean_object* v_acc_305_; uint8_t v___x_306_; 
v_newText_236_ = lean_ctor_get(v_edit_235_, 0);
lean_inc_ref(v_newText_236_);
v_insert_237_ = lean_ctor_get(v_edit_235_, 1);
lean_inc_ref(v_insert_237_);
v_replace_238_ = lean_ctor_get(v_edit_235_, 2);
lean_inc_ref(v_replace_238_);
lean_dec_ref(v_edit_235_);
v_end_272_ = lean_ctor_get(v_insert_237_, 1);
lean_inc_ref(v_end_272_);
v_start_273_ = lean_ctor_get(v_insert_237_, 0);
lean_inc_ref(v_start_273_);
lean_dec_ref(v_insert_237_);
v_line_274_ = lean_ctor_get(v_end_272_, 0);
lean_inc(v_line_274_);
v_character_275_ = lean_ctor_get(v_end_272_, 1);
lean_inc(v_character_275_);
lean_dec_ref(v_end_272_);
v_line_276_ = lean_ctor_get(v_start_273_, 0);
lean_inc(v_line_276_);
v_character_277_ = lean_ctor_get(v_start_273_, 1);
lean_inc(v_character_277_);
lean_dec_ref(v_start_273_);
v___x_278_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1));
v_acc_279_ = lean_string_append(v_acc_234_, v___x_278_);
v___x_280_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_281_ = lean_string_append(v_acc_279_, v___x_280_);
v___x_282_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_283_ = lean_string_append(v_acc_281_, v___x_282_);
v___x_284_ = l_Nat_reprFast(v_character_275_);
v___x_285_ = lean_string_append(v___x_283_, v___x_284_);
lean_dec_ref(v___x_284_);
v___x_286_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_287_ = lean_string_append(v___x_285_, v___x_286_);
v___x_288_ = l_Nat_reprFast(v_line_274_);
v___x_289_ = lean_string_append(v___x_287_, v___x_288_);
lean_dec_ref(v___x_288_);
v___x_290_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_291_ = lean_string_append(v___x_289_, v___x_290_);
v___x_292_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_293_ = lean_string_append(v_acc_291_, v___x_292_);
v___x_294_ = lean_string_append(v_acc_293_, v___x_282_);
v___x_295_ = l_Nat_reprFast(v_character_277_);
v___x_296_ = lean_string_append(v___x_294_, v___x_295_);
lean_dec_ref(v___x_295_);
v___x_297_ = lean_string_append(v___x_296_, v___x_286_);
v___x_298_ = l_Nat_reprFast(v_line_276_);
v___x_299_ = lean_string_append(v___x_297_, v___x_298_);
lean_dec_ref(v___x_298_);
v_acc_300_ = lean_string_append(v___x_299_, v___x_290_);
v_acc_301_ = lean_string_append(v_acc_300_, v___x_290_);
v___x_302_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2));
v_acc_303_ = lean_string_append(v_acc_301_, v___x_302_);
v___x_304_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_305_ = lean_string_append(v_acc_303_, v___x_304_);
v___x_306_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_newText_236_);
if (v___x_306_ == 0)
{
lean_object* v___x_307_; lean_object* v___x_308_; 
v___x_307_ = lean_string_append(v_acc_305_, v_newText_236_);
lean_dec_ref(v_newText_236_);
v___x_308_ = lean_string_append(v___x_307_, v___x_304_);
v___y_240_ = v___x_308_;
goto v___jp_239_;
}
else
{
lean_object* v___x_309_; lean_object* v___f_310_; lean_object* v___x_311_; lean_object* v___x_312_; lean_object* v___x_313_; 
v___x_309_ = lean_string_utf8_byte_size(v_newText_236_);
v___f_310_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_310_, 0, v___x_309_);
lean_closure_set(v___f_310_, 1, v_newText_236_);
v___x_311_ = lean_unsigned_to_nat(0u);
v___x_312_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_310_, v___x_311_, v_acc_305_, lean_box(0));
v___x_313_ = lean_string_append(v___x_312_, v___x_304_);
v___y_240_ = v___x_313_;
goto v___jp_239_;
}
v___jp_239_:
{
lean_object* v_end_241_; lean_object* v_start_242_; lean_object* v_line_243_; lean_object* v_character_244_; lean_object* v_line_245_; lean_object* v_character_246_; lean_object* v___x_247_; lean_object* v_acc_248_; lean_object* v___x_249_; lean_object* v_acc_250_; lean_object* v___x_251_; lean_object* v___x_252_; lean_object* v___x_253_; lean_object* v___x_254_; lean_object* v___x_255_; lean_object* v___x_256_; lean_object* v___x_257_; lean_object* v___x_258_; lean_object* v___x_259_; lean_object* v_acc_260_; lean_object* v___x_261_; lean_object* v_acc_262_; lean_object* v___x_263_; lean_object* v___x_264_; lean_object* v___x_265_; lean_object* v___x_266_; lean_object* v___x_267_; lean_object* v___x_268_; lean_object* v_acc_269_; lean_object* v_acc_270_; lean_object* v___x_271_; 
v_end_241_ = lean_ctor_get(v_replace_238_, 1);
lean_inc_ref(v_end_241_);
v_start_242_ = lean_ctor_get(v_replace_238_, 0);
lean_inc_ref(v_start_242_);
lean_dec_ref(v_replace_238_);
v_line_243_ = lean_ctor_get(v_end_241_, 0);
lean_inc(v_line_243_);
v_character_244_ = lean_ctor_get(v_end_241_, 1);
lean_inc(v_character_244_);
lean_dec_ref(v_end_241_);
v_line_245_ = lean_ctor_get(v_start_242_, 0);
lean_inc(v_line_245_);
v_character_246_ = lean_ctor_get(v_start_242_, 1);
lean_inc(v_character_246_);
lean_dec_ref(v_start_242_);
v___x_247_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0));
v_acc_248_ = lean_string_append(v___y_240_, v___x_247_);
v___x_249_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_250_ = lean_string_append(v_acc_248_, v___x_249_);
v___x_251_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_252_ = lean_string_append(v_acc_250_, v___x_251_);
v___x_253_ = l_Nat_reprFast(v_character_244_);
v___x_254_ = lean_string_append(v___x_252_, v___x_253_);
lean_dec_ref(v___x_253_);
v___x_255_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_256_ = lean_string_append(v___x_254_, v___x_255_);
v___x_257_ = l_Nat_reprFast(v_line_243_);
v___x_258_ = lean_string_append(v___x_256_, v___x_257_);
lean_dec_ref(v___x_257_);
v___x_259_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_260_ = lean_string_append(v___x_258_, v___x_259_);
v___x_261_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_262_ = lean_string_append(v_acc_260_, v___x_261_);
v___x_263_ = lean_string_append(v_acc_262_, v___x_251_);
v___x_264_ = l_Nat_reprFast(v_character_246_);
v___x_265_ = lean_string_append(v___x_263_, v___x_264_);
lean_dec_ref(v___x_264_);
v___x_266_ = lean_string_append(v___x_265_, v___x_255_);
v___x_267_ = l_Nat_reprFast(v_line_245_);
v___x_268_ = lean_string_append(v___x_266_, v___x_267_);
lean_dec_ref(v___x_267_);
v_acc_269_ = lean_string_append(v___x_268_, v___x_259_);
v_acc_270_ = lean_string_append(v_acc_269_, v___x_259_);
v___x_271_ = lean_string_append(v_acc_270_, v___x_259_);
return v___x_271_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast(lean_object* v_acc_315_, lean_object* v_tags_316_, lean_object* v_i_317_){
_start:
{
lean_object* v___x_318_; uint8_t v___x_319_; 
v___x_318_ = lean_array_get_size(v_tags_316_);
v___x_319_ = lean_nat_dec_lt(v_i_317_, v___x_318_);
if (v___x_319_ == 0)
{
lean_dec(v_i_317_);
return v_acc_315_;
}
else
{
lean_object* v___x_320_; lean_object* v___y_322_; lean_object* v___x_325_; lean_object* v_acc_326_; lean_object* v___x_327_; uint8_t v___x_328_; 
v___x_320_ = lean_unsigned_to_nat(1u);
v___x_325_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0));
v_acc_326_ = lean_string_append(v_acc_315_, v___x_325_);
v___x_327_ = lean_nat_sub(v___x_318_, v___x_320_);
v___x_328_ = lean_nat_dec_lt(v_i_317_, v___x_327_);
lean_dec(v___x_327_);
if (v___x_328_ == 0)
{
v___y_322_ = v_acc_326_;
goto v___jp_321_;
}
else
{
lean_object* v___x_329_; lean_object* v___x_330_; 
v___x_329_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4));
v___x_330_ = lean_string_append(v_acc_326_, v___x_329_);
v___y_322_ = v___x_330_;
goto v___jp_321_;
}
v___jp_321_:
{
lean_object* v___x_323_; 
v___x_323_ = lean_nat_add(v_i_317_, v___x_320_);
lean_dec(v_i_317_);
v_acc_315_ = v___y_322_;
v_i_317_ = v___x_323_;
goto _start;
}
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___boxed(lean_object* v_acc_331_, lean_object* v_tags_332_, lean_object* v_i_333_){
_start:
{
lean_object* v_res_334_; 
v_res_334_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast(v_acc_331_, v_tags_332_, v_i_333_);
lean_dec_ref(v_tags_332_);
return v_res_334_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3(lean_object* v___x_335_, lean_object* v_val_336_, lean_object* v_it_337_, lean_object* v_acc_338_, lean_object* v_hP_339_, lean_object* v_recur_340_){
_start:
{
uint8_t v_decide_341_; 
v_decide_341_ = lean_nat_dec_eq(v_it_337_, v___x_335_);
if (v_decide_341_ == 0)
{
uint32_t v___x_342_; lean_object* v___x_343_; lean_object* v___x_344_; lean_object* v___x_345_; 
v___x_342_ = lean_string_utf8_get_fast(v_val_336_, v_it_337_);
v___x_343_ = lean_string_utf8_next_fast(v_val_336_, v_it_337_);
v___x_344_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_338_, v___x_342_);
v___x_345_ = lean_apply_4(v_recur_340_, v___x_343_, v___x_344_, lean_box(0), lean_box(0));
return v___x_345_;
}
else
{
lean_dec_ref(v_recur_340_);
return v_acc_338_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3___boxed(lean_object* v___x_346_, lean_object* v_val_347_, lean_object* v_it_348_, lean_object* v_acc_349_, lean_object* v_hP_350_, lean_object* v_recur_351_){
_start:
{
lean_object* v_res_352_; 
v_res_352_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3(v___x_346_, v_val_347_, v_it_348_, v_acc_349_, v_hP_350_, v_recur_351_);
lean_dec(v_it_348_);
lean_dec_ref(v_val_347_);
lean_dec(v___x_346_);
return v_res_352_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4(lean_object* v___x_353_, lean_object* v_label_354_, lean_object* v_it_355_, lean_object* v_acc_356_, lean_object* v_hP_357_, lean_object* v_recur_358_){
_start:
{
uint8_t v_decide_359_; 
v_decide_359_ = lean_nat_dec_eq(v_it_355_, v___x_353_);
if (v_decide_359_ == 0)
{
uint32_t v___x_360_; lean_object* v___x_361_; lean_object* v___x_362_; lean_object* v___x_363_; 
v___x_360_ = lean_string_utf8_get_fast(v_label_354_, v_it_355_);
v___x_361_ = lean_string_utf8_next_fast(v_label_354_, v_it_355_);
v___x_362_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_acc_356_, v___x_360_);
v___x_363_ = lean_apply_4(v_recur_358_, v___x_361_, v___x_362_, lean_box(0), lean_box(0));
return v___x_363_;
}
else
{
lean_dec_ref(v_recur_358_);
return v_acc_356_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4___boxed(lean_object* v___x_364_, lean_object* v_label_365_, lean_object* v_it_366_, lean_object* v_acc_367_, lean_object* v_hP_368_, lean_object* v_recur_369_){
_start:
{
lean_object* v_res_370_; 
v_res_370_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4(v___x_364_, v_label_365_, v_it_366_, v_acc_367_, v_hP_368_, v_recur_369_);
lean_dec(v_it_366_);
lean_dec_ref(v_label_365_);
lean_dec(v___x_364_);
return v_res_370_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast(lean_object* v_acc_379_, lean_object* v_item_380_){
_start:
{
lean_object* v_acc_382_; lean_object* v_acc_386_; lean_object* v_label_389_; lean_object* v_detail_x3f_390_; lean_object* v_documentation_x3f_391_; lean_object* v_kind_x3f_392_; lean_object* v_textEdit_x3f_393_; lean_object* v_sortText_x3f_394_; lean_object* v_data_x3f_395_; lean_object* v_tags_x3f_396_; lean_object* v_acc_398_; lean_object* v_acc_411_; lean_object* v___y_415_; lean_object* v___y_419_; lean_object* v___y_423_; lean_object* v_id_x3f_424_; lean_object* v_acc_425_; lean_object* v_pos_451_; lean_object* v_cPos_x3f_452_; lean_object* v_id_x3f_453_; lean_object* v___y_454_; lean_object* v_acc_469_; lean_object* v_acc_490_; lean_object* v_replace_505_; lean_object* v___y_506_; lean_object* v_acc_539_; lean_object* v_acc_589_; lean_object* v___y_599_; lean_object* v___y_603_; lean_object* v_value_604_; lean_object* v___y_605_; lean_object* v_acc_622_; lean_object* v___y_631_; lean_object* v___x_645_; lean_object* v_acc_646_; lean_object* v___x_647_; lean_object* v_acc_648_; uint8_t v___x_649_; 
v_label_389_ = lean_ctor_get(v_item_380_, 0);
lean_inc_ref(v_label_389_);
v_detail_x3f_390_ = lean_ctor_get(v_item_380_, 1);
lean_inc(v_detail_x3f_390_);
v_documentation_x3f_391_ = lean_ctor_get(v_item_380_, 2);
lean_inc(v_documentation_x3f_391_);
v_kind_x3f_392_ = lean_ctor_get(v_item_380_, 3);
lean_inc(v_kind_x3f_392_);
v_textEdit_x3f_393_ = lean_ctor_get(v_item_380_, 4);
lean_inc(v_textEdit_x3f_393_);
v_sortText_x3f_394_ = lean_ctor_get(v_item_380_, 5);
lean_inc(v_sortText_x3f_394_);
v_data_x3f_395_ = lean_ctor_get(v_item_380_, 6);
lean_inc(v_data_x3f_395_);
v_tags_x3f_396_ = lean_ctor_get(v_item_380_, 7);
lean_inc(v_tags_x3f_396_);
lean_dec_ref(v_item_380_);
v___x_645_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__7));
v_acc_646_ = lean_string_append(v_acc_379_, v___x_645_);
v___x_647_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_648_ = lean_string_append(v_acc_646_, v___x_647_);
v___x_649_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_label_389_);
if (v___x_649_ == 0)
{
lean_object* v___x_650_; lean_object* v___x_651_; 
v___x_650_ = lean_string_append(v_acc_648_, v_label_389_);
lean_dec_ref(v_label_389_);
v___x_651_ = lean_string_append(v___x_650_, v___x_647_);
v___y_631_ = v___x_651_;
goto v___jp_630_;
}
else
{
lean_object* v___x_652_; lean_object* v___f_653_; lean_object* v___x_654_; lean_object* v___x_655_; lean_object* v___x_656_; 
v___x_652_ = lean_string_utf8_byte_size(v_label_389_);
v___f_653_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__4___boxed), 6, 2);
lean_closure_set(v___f_653_, 0, v___x_652_);
lean_closure_set(v___f_653_, 1, v_label_389_);
v___x_654_ = lean_unsigned_to_nat(0u);
v___x_655_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_653_, v___x_654_, v_acc_648_, lean_box(0));
v___x_656_ = lean_string_append(v___x_655_, v___x_647_);
v___y_631_ = v___x_656_;
goto v___jp_630_;
}
v___jp_381_:
{
lean_object* v___x_383_; lean_object* v___x_384_; 
v___x_383_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_384_ = lean_string_append(v_acc_382_, v___x_383_);
return v___x_384_;
}
v___jp_385_:
{
lean_object* v___x_387_; lean_object* v_acc_388_; 
v___x_387_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0));
v_acc_388_ = lean_string_append(v_acc_386_, v___x_387_);
v_acc_382_ = v_acc_388_;
goto v___jp_381_;
}
v___jp_397_:
{
if (lean_obj_tag(v_tags_x3f_396_) == 1)
{
lean_object* v_val_399_; lean_object* v___x_400_; lean_object* v___x_401_; uint8_t v___x_402_; 
v_val_399_ = lean_ctor_get(v_tags_x3f_396_, 0);
lean_inc(v_val_399_);
lean_dec_ref_known(v_tags_x3f_396_, 1);
v___x_400_ = lean_unsigned_to_nat(0u);
v___x_401_ = lean_array_get_size(v_val_399_);
v___x_402_ = lean_nat_dec_lt(v___x_400_, v___x_401_);
if (v___x_402_ == 0)
{
lean_dec(v_val_399_);
v_acc_382_ = v_acc_398_;
goto v___jp_381_;
}
else
{
lean_object* v___x_403_; lean_object* v_acc_404_; lean_object* v___x_405_; uint8_t v___x_406_; 
v___x_403_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__0));
v_acc_404_ = lean_string_append(v_acc_398_, v___x_403_);
v___x_405_ = lean_unsigned_to_nat(1u);
v___x_406_ = lean_nat_dec_eq(v___x_401_, v___x_405_);
if (v___x_406_ == 0)
{
lean_object* v_acc_407_; 
v_acc_407_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast(v_acc_404_, v_val_399_, v___x_400_);
lean_dec(v_val_399_);
v_acc_386_ = v_acc_407_;
goto v___jp_385_;
}
else
{
lean_object* v___x_408_; lean_object* v_acc_409_; 
lean_dec(v_val_399_);
v___x_408_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0));
v_acc_409_ = lean_string_append(v_acc_404_, v___x_408_);
v_acc_386_ = v_acc_409_;
goto v___jp_385_;
}
}
}
else
{
lean_dec(v_tags_x3f_396_);
v_acc_382_ = v_acc_398_;
goto v___jp_381_;
}
}
v___jp_410_:
{
lean_object* v___x_412_; lean_object* v___x_413_; 
v___x_412_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0));
v___x_413_ = lean_string_append(v_acc_411_, v___x_412_);
v_acc_398_ = v___x_413_;
goto v___jp_397_;
}
v___jp_414_:
{
lean_object* v___x_416_; lean_object* v_acc_417_; 
v___x_416_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_417_ = lean_string_append(v___y_415_, v___x_416_);
v_acc_411_ = v_acc_417_;
goto v___jp_410_;
}
v___jp_418_:
{
lean_object* v___x_420_; lean_object* v_acc_421_; 
v___x_420_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_421_ = lean_string_append(v___y_419_, v___x_420_);
v_acc_411_ = v_acc_421_;
goto v___jp_410_;
}
v___jp_422_:
{
if (lean_obj_tag(v_id_x3f_424_) == 1)
{
lean_object* v_val_426_; lean_object* v_acc_427_; 
v_val_426_ = lean_ctor_get(v_id_x3f_424_, 0);
lean_inc(v_val_426_);
lean_dec_ref_known(v_id_x3f_424_, 1);
v_acc_427_ = lean_string_append(v_acc_425_, v___y_423_);
if (lean_obj_tag(v_val_426_) == 0)
{
lean_object* v_declName_428_; lean_object* v___x_429_; lean_object* v_acc_430_; uint8_t v___x_431_; lean_object* v___x_432_; uint8_t v___x_433_; 
v_declName_428_ = lean_ctor_get(v_val_426_, 0);
lean_inc(v_declName_428_);
lean_dec_ref_known(v_val_426_, 1);
v___x_429_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2));
v_acc_430_ = lean_string_append(v_acc_427_, v___x_429_);
v___x_431_ = 1;
v___x_432_ = l_Lean_Name_toString(v_declName_428_, v___x_431_);
v___x_433_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_432_);
if (v___x_433_ == 0)
{
lean_object* v___x_434_; 
v___x_434_ = lean_string_append(v_acc_430_, v___x_432_);
lean_dec_ref(v___x_432_);
v___y_419_ = v___x_434_;
goto v___jp_418_;
}
else
{
lean_object* v___x_435_; lean_object* v___f_436_; lean_object* v___x_437_; lean_object* v___x_438_; 
v___x_435_ = lean_string_utf8_byte_size(v___x_432_);
v___f_436_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_436_, 0, v___x_435_);
lean_closure_set(v___f_436_, 1, v___x_432_);
v___x_437_ = lean_unsigned_to_nat(0u);
v___x_438_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_436_, v___x_437_, v_acc_430_, lean_box(0));
v___y_419_ = v___x_438_;
goto v___jp_418_;
}
}
else
{
lean_object* v_id_439_; lean_object* v___x_440_; lean_object* v_acc_441_; uint8_t v___x_442_; lean_object* v___x_443_; uint8_t v___x_444_; 
v_id_439_ = lean_ctor_get(v_val_426_, 0);
lean_inc(v_id_439_);
lean_dec_ref_known(v_val_426_, 1);
v___x_440_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3));
v_acc_441_ = lean_string_append(v_acc_427_, v___x_440_);
v___x_442_ = 1;
v___x_443_ = l_Lean_Name_toString(v_id_439_, v___x_442_);
v___x_444_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_443_);
if (v___x_444_ == 0)
{
lean_object* v___x_445_; 
v___x_445_ = lean_string_append(v_acc_441_, v___x_443_);
lean_dec_ref(v___x_443_);
v___y_415_ = v___x_445_;
goto v___jp_414_;
}
else
{
lean_object* v___x_446_; lean_object* v___f_447_; lean_object* v___x_448_; lean_object* v___x_449_; 
v___x_446_ = lean_string_utf8_byte_size(v___x_443_);
v___f_447_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_447_, 0, v___x_446_);
lean_closure_set(v___f_447_, 1, v___x_443_);
v___x_448_ = lean_unsigned_to_nat(0u);
v___x_449_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_447_, v___x_448_, v_acc_441_, lean_box(0));
v___y_415_ = v___x_449_;
goto v___jp_414_;
}
}
}
else
{
lean_dec(v_id_x3f_424_);
v_acc_411_ = v_acc_425_;
goto v___jp_410_;
}
}
v___jp_450_:
{
lean_object* v_line_455_; lean_object* v_character_456_; lean_object* v___x_457_; lean_object* v___x_458_; lean_object* v___x_459_; lean_object* v_acc_460_; lean_object* v___x_461_; lean_object* v___x_462_; lean_object* v_acc_463_; 
v_line_455_ = lean_ctor_get(v_pos_451_, 0);
lean_inc(v_line_455_);
v_character_456_ = lean_ctor_get(v_pos_451_, 1);
lean_inc(v_character_456_);
lean_dec_ref(v_pos_451_);
v___x_457_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4));
v___x_458_ = lean_string_append(v___y_454_, v___x_457_);
v___x_459_ = l_Nat_reprFast(v_line_455_);
v_acc_460_ = lean_string_append(v___x_458_, v___x_459_);
lean_dec_ref(v___x_459_);
v___x_461_ = lean_string_append(v_acc_460_, v___x_457_);
v___x_462_ = l_Nat_reprFast(v_character_456_);
v_acc_463_ = lean_string_append(v___x_461_, v___x_462_);
lean_dec_ref(v___x_462_);
if (lean_obj_tag(v_cPos_x3f_452_) == 1)
{
lean_object* v_val_464_; lean_object* v___x_465_; lean_object* v___x_466_; lean_object* v_acc_467_; 
v_val_464_ = lean_ctor_get(v_cPos_x3f_452_, 0);
lean_inc(v_val_464_);
lean_dec_ref_known(v_cPos_x3f_452_, 1);
v___x_465_ = lean_string_append(v_acc_463_, v___x_457_);
v___x_466_ = l_Nat_reprFast(v_val_464_);
v_acc_467_ = lean_string_append(v___x_465_, v___x_466_);
lean_dec_ref(v___x_466_);
v___y_423_ = v___x_457_;
v_id_x3f_424_ = v_id_x3f_453_;
v_acc_425_ = v_acc_467_;
goto v___jp_422_;
}
else
{
lean_dec(v_cPos_x3f_452_);
v___y_423_ = v___x_457_;
v_id_x3f_424_ = v_id_x3f_453_;
v_acc_425_ = v_acc_463_;
goto v___jp_422_;
}
}
v___jp_468_:
{
if (lean_obj_tag(v_data_x3f_395_) == 1)
{
lean_object* v_val_470_; lean_object* v_uri_471_; lean_object* v_pos_472_; lean_object* v_cPos_x3f_473_; lean_object* v_id_x3f_474_; lean_object* v___x_475_; lean_object* v_acc_476_; lean_object* v___x_477_; lean_object* v_acc_478_; lean_object* v___x_479_; lean_object* v_acc_480_; uint8_t v___x_481_; 
v_val_470_ = lean_ctor_get(v_data_x3f_395_, 0);
lean_inc(v_val_470_);
lean_dec_ref_known(v_data_x3f_395_, 1);
v_uri_471_ = lean_ctor_get(v_val_470_, 0);
lean_inc_ref(v_uri_471_);
v_pos_472_ = lean_ctor_get(v_val_470_, 1);
lean_inc_ref(v_pos_472_);
v_cPos_x3f_473_ = lean_ctor_get(v_val_470_, 2);
lean_inc(v_cPos_x3f_473_);
v_id_x3f_474_ = lean_ctor_get(v_val_470_, 3);
lean_inc(v_id_x3f_474_);
lean_dec(v_val_470_);
v___x_475_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__1));
v_acc_476_ = lean_string_append(v_acc_469_, v___x_475_);
v___x_477_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5));
v_acc_478_ = lean_string_append(v_acc_476_, v___x_477_);
v___x_479_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_480_ = lean_string_append(v_acc_478_, v___x_479_);
v___x_481_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_uri_471_);
if (v___x_481_ == 0)
{
lean_object* v___x_482_; lean_object* v___x_483_; 
v___x_482_ = lean_string_append(v_acc_480_, v_uri_471_);
lean_dec_ref(v_uri_471_);
v___x_483_ = lean_string_append(v___x_482_, v___x_479_);
v_pos_451_ = v_pos_472_;
v_cPos_x3f_452_ = v_cPos_x3f_473_;
v_id_x3f_453_ = v_id_x3f_474_;
v___y_454_ = v___x_483_;
goto v___jp_450_;
}
else
{
lean_object* v___x_484_; lean_object* v___f_485_; lean_object* v___x_486_; lean_object* v___x_487_; lean_object* v___x_488_; 
v___x_484_ = lean_string_utf8_byte_size(v_uri_471_);
v___f_485_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___lam__2___boxed), 6, 2);
lean_closure_set(v___f_485_, 0, v___x_484_);
lean_closure_set(v___f_485_, 1, v_uri_471_);
v___x_486_ = lean_unsigned_to_nat(0u);
v___x_487_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_485_, v___x_486_, v_acc_480_, lean_box(0));
v___x_488_ = lean_string_append(v___x_487_, v___x_479_);
v_pos_451_ = v_pos_472_;
v_cPos_x3f_452_ = v_cPos_x3f_473_;
v_id_x3f_453_ = v_id_x3f_474_;
v___y_454_ = v___x_488_;
goto v___jp_450_;
}
}
else
{
lean_dec(v_data_x3f_395_);
v_acc_398_ = v_acc_469_;
goto v___jp_397_;
}
}
v___jp_489_:
{
if (lean_obj_tag(v_sortText_x3f_394_) == 1)
{
lean_object* v_val_491_; lean_object* v___x_492_; lean_object* v_acc_493_; lean_object* v___x_494_; lean_object* v_acc_495_; uint8_t v___x_496_; 
v_val_491_ = lean_ctor_get(v_sortText_x3f_394_, 0);
lean_inc(v_val_491_);
lean_dec_ref_known(v_sortText_x3f_394_, 1);
v___x_492_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__2));
v_acc_493_ = lean_string_append(v_acc_490_, v___x_492_);
v___x_494_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_495_ = lean_string_append(v_acc_493_, v___x_494_);
v___x_496_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_val_491_);
if (v___x_496_ == 0)
{
lean_object* v___x_497_; lean_object* v___x_498_; 
v___x_497_ = lean_string_append(v_acc_495_, v_val_491_);
lean_dec(v_val_491_);
v___x_498_ = lean_string_append(v___x_497_, v___x_494_);
v_acc_469_ = v___x_498_;
goto v___jp_468_;
}
else
{
lean_object* v___x_499_; lean_object* v___f_500_; lean_object* v___x_501_; lean_object* v___x_502_; lean_object* v___x_503_; 
v___x_499_ = lean_string_utf8_byte_size(v_val_491_);
v___f_500_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3___boxed), 6, 2);
lean_closure_set(v___f_500_, 0, v___x_499_);
lean_closure_set(v___f_500_, 1, v_val_491_);
v___x_501_ = lean_unsigned_to_nat(0u);
v___x_502_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_500_, v___x_501_, v_acc_495_, lean_box(0));
v___x_503_ = lean_string_append(v___x_502_, v___x_494_);
v_acc_469_ = v___x_503_;
goto v___jp_468_;
}
}
else
{
lean_dec(v_sortText_x3f_394_);
v_acc_469_ = v_acc_490_;
goto v___jp_468_;
}
}
v___jp_504_:
{
lean_object* v_end_507_; lean_object* v_start_508_; lean_object* v_line_509_; lean_object* v_character_510_; lean_object* v_line_511_; lean_object* v_character_512_; lean_object* v___x_513_; lean_object* v_acc_514_; lean_object* v___x_515_; lean_object* v_acc_516_; lean_object* v___x_517_; lean_object* v___x_518_; lean_object* v___x_519_; lean_object* v___x_520_; lean_object* v___x_521_; lean_object* v___x_522_; lean_object* v___x_523_; lean_object* v___x_524_; lean_object* v___x_525_; lean_object* v_acc_526_; lean_object* v___x_527_; lean_object* v_acc_528_; lean_object* v___x_529_; lean_object* v___x_530_; lean_object* v___x_531_; lean_object* v___x_532_; lean_object* v___x_533_; lean_object* v___x_534_; lean_object* v_acc_535_; lean_object* v_acc_536_; lean_object* v___x_537_; 
v_end_507_ = lean_ctor_get(v_replace_505_, 1);
lean_inc_ref(v_end_507_);
v_start_508_ = lean_ctor_get(v_replace_505_, 0);
lean_inc_ref(v_start_508_);
lean_dec_ref(v_replace_505_);
v_line_509_ = lean_ctor_get(v_end_507_, 0);
lean_inc(v_line_509_);
v_character_510_ = lean_ctor_get(v_end_507_, 1);
lean_inc(v_character_510_);
lean_dec_ref(v_end_507_);
v_line_511_ = lean_ctor_get(v_start_508_, 0);
lean_inc(v_line_511_);
v_character_512_ = lean_ctor_get(v_start_508_, 1);
lean_inc(v_character_512_);
lean_dec_ref(v_start_508_);
v___x_513_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0));
v_acc_514_ = lean_string_append(v___y_506_, v___x_513_);
v___x_515_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_516_ = lean_string_append(v_acc_514_, v___x_515_);
v___x_517_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_518_ = lean_string_append(v_acc_516_, v___x_517_);
v___x_519_ = l_Nat_reprFast(v_character_510_);
v___x_520_ = lean_string_append(v___x_518_, v___x_519_);
lean_dec_ref(v___x_519_);
v___x_521_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_522_ = lean_string_append(v___x_520_, v___x_521_);
v___x_523_ = l_Nat_reprFast(v_line_509_);
v___x_524_ = lean_string_append(v___x_522_, v___x_523_);
lean_dec_ref(v___x_523_);
v___x_525_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_526_ = lean_string_append(v___x_524_, v___x_525_);
v___x_527_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_528_ = lean_string_append(v_acc_526_, v___x_527_);
v___x_529_ = lean_string_append(v_acc_528_, v___x_517_);
v___x_530_ = l_Nat_reprFast(v_character_512_);
v___x_531_ = lean_string_append(v___x_529_, v___x_530_);
lean_dec_ref(v___x_530_);
v___x_532_ = lean_string_append(v___x_531_, v___x_521_);
v___x_533_ = l_Nat_reprFast(v_line_511_);
v___x_534_ = lean_string_append(v___x_532_, v___x_533_);
lean_dec_ref(v___x_533_);
v_acc_535_ = lean_string_append(v___x_534_, v___x_525_);
v_acc_536_ = lean_string_append(v_acc_535_, v___x_525_);
v___x_537_ = lean_string_append(v_acc_536_, v___x_525_);
v_acc_490_ = v___x_537_;
goto v___jp_489_;
}
v___jp_538_:
{
if (lean_obj_tag(v_textEdit_x3f_393_) == 1)
{
lean_object* v_val_540_; lean_object* v_insert_541_; lean_object* v_end_542_; lean_object* v_start_543_; lean_object* v_newText_544_; lean_object* v_replace_545_; lean_object* v_line_546_; lean_object* v_character_547_; lean_object* v_line_548_; lean_object* v_character_549_; lean_object* v___x_550_; lean_object* v_acc_551_; lean_object* v___x_552_; lean_object* v_acc_553_; lean_object* v___x_554_; lean_object* v_acc_555_; lean_object* v___x_556_; lean_object* v___x_557_; lean_object* v___x_558_; lean_object* v___x_559_; lean_object* v___x_560_; lean_object* v___x_561_; lean_object* v___x_562_; lean_object* v___x_563_; lean_object* v___x_564_; lean_object* v_acc_565_; lean_object* v___x_566_; lean_object* v_acc_567_; lean_object* v___x_568_; lean_object* v___x_569_; lean_object* v___x_570_; lean_object* v___x_571_; lean_object* v___x_572_; lean_object* v___x_573_; lean_object* v_acc_574_; lean_object* v_acc_575_; lean_object* v___x_576_; lean_object* v_acc_577_; lean_object* v___x_578_; lean_object* v_acc_579_; uint8_t v___x_580_; 
v_val_540_ = lean_ctor_get(v_textEdit_x3f_393_, 0);
lean_inc(v_val_540_);
lean_dec_ref_known(v_textEdit_x3f_393_, 1);
v_insert_541_ = lean_ctor_get(v_val_540_, 1);
v_end_542_ = lean_ctor_get(v_insert_541_, 1);
lean_inc_ref(v_end_542_);
v_start_543_ = lean_ctor_get(v_insert_541_, 0);
lean_inc_ref(v_start_543_);
v_newText_544_ = lean_ctor_get(v_val_540_, 0);
lean_inc_ref(v_newText_544_);
v_replace_545_ = lean_ctor_get(v_val_540_, 2);
lean_inc_ref(v_replace_545_);
lean_dec(v_val_540_);
v_line_546_ = lean_ctor_get(v_end_542_, 0);
lean_inc(v_line_546_);
v_character_547_ = lean_ctor_get(v_end_542_, 1);
lean_inc(v_character_547_);
lean_dec_ref(v_end_542_);
v_line_548_ = lean_ctor_get(v_start_543_, 0);
lean_inc(v_line_548_);
v_character_549_ = lean_ctor_get(v_start_543_, 1);
lean_inc(v_character_549_);
lean_dec_ref(v_start_543_);
v___x_550_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__3));
v_acc_551_ = lean_string_append(v_acc_539_, v___x_550_);
v___x_552_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1));
v_acc_553_ = lean_string_append(v_acc_551_, v___x_552_);
v___x_554_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_555_ = lean_string_append(v_acc_553_, v___x_554_);
v___x_556_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_557_ = lean_string_append(v_acc_555_, v___x_556_);
v___x_558_ = l_Nat_reprFast(v_character_547_);
v___x_559_ = lean_string_append(v___x_557_, v___x_558_);
lean_dec_ref(v___x_558_);
v___x_560_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_561_ = lean_string_append(v___x_559_, v___x_560_);
v___x_562_ = l_Nat_reprFast(v_line_546_);
v___x_563_ = lean_string_append(v___x_561_, v___x_562_);
lean_dec_ref(v___x_562_);
v___x_564_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_565_ = lean_string_append(v___x_563_, v___x_564_);
v___x_566_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_567_ = lean_string_append(v_acc_565_, v___x_566_);
v___x_568_ = lean_string_append(v_acc_567_, v___x_556_);
v___x_569_ = l_Nat_reprFast(v_character_549_);
v___x_570_ = lean_string_append(v___x_568_, v___x_569_);
lean_dec_ref(v___x_569_);
v___x_571_ = lean_string_append(v___x_570_, v___x_560_);
v___x_572_ = l_Nat_reprFast(v_line_548_);
v___x_573_ = lean_string_append(v___x_571_, v___x_572_);
lean_dec_ref(v___x_572_);
v_acc_574_ = lean_string_append(v___x_573_, v___x_564_);
v_acc_575_ = lean_string_append(v_acc_574_, v___x_564_);
v___x_576_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2));
v_acc_577_ = lean_string_append(v_acc_575_, v___x_576_);
v___x_578_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_579_ = lean_string_append(v_acc_577_, v___x_578_);
v___x_580_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_newText_544_);
if (v___x_580_ == 0)
{
lean_object* v___x_581_; lean_object* v___x_582_; 
v___x_581_ = lean_string_append(v_acc_579_, v_newText_544_);
lean_dec_ref(v_newText_544_);
v___x_582_ = lean_string_append(v___x_581_, v___x_578_);
v_replace_505_ = v_replace_545_;
v___y_506_ = v___x_582_;
goto v___jp_504_;
}
else
{
lean_object* v___x_583_; lean_object* v___f_584_; lean_object* v___x_585_; lean_object* v___x_586_; lean_object* v___x_587_; 
v___x_583_ = lean_string_utf8_byte_size(v_newText_544_);
v___f_584_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_584_, 0, v___x_583_);
lean_closure_set(v___f_584_, 1, v_newText_544_);
v___x_585_ = lean_unsigned_to_nat(0u);
v___x_586_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_584_, v___x_585_, v_acc_579_, lean_box(0));
v___x_587_ = lean_string_append(v___x_586_, v___x_578_);
v_replace_505_ = v_replace_545_;
v___y_506_ = v___x_587_;
goto v___jp_504_;
}
}
else
{
lean_dec(v_textEdit_x3f_393_);
v_acc_490_ = v_acc_539_;
goto v___jp_489_;
}
}
v___jp_588_:
{
if (lean_obj_tag(v_kind_x3f_392_) == 1)
{
lean_object* v_val_590_; lean_object* v___x_591_; lean_object* v___x_592_; lean_object* v___x_593_; lean_object* v___x_594_; lean_object* v___x_595_; lean_object* v___x_596_; lean_object* v_acc_597_; 
v_val_590_ = lean_ctor_get(v_kind_x3f_392_, 0);
lean_inc(v_val_590_);
lean_dec_ref_known(v_kind_x3f_392_, 1);
v___x_591_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__4));
v___x_592_ = lean_string_append(v_acc_589_, v___x_591_);
v___x_593_ = lean_obj_tag_nat(v_val_590_);
lean_dec(v_val_590_);
v___x_594_ = lean_unsigned_to_nat(1u);
v___x_595_ = lean_nat_add(v___x_593_, v___x_594_);
v___x_596_ = l_Nat_reprFast(v___x_595_);
v_acc_597_ = lean_string_append(v___x_592_, v___x_596_);
lean_dec_ref(v___x_596_);
v_acc_539_ = v_acc_597_;
goto v___jp_538_;
}
else
{
lean_dec(v_kind_x3f_392_);
v_acc_539_ = v_acc_589_;
goto v___jp_538_;
}
}
v___jp_598_:
{
lean_object* v___x_600_; lean_object* v___x_601_; 
v___x_600_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_601_ = lean_string_append(v___y_599_, v___x_600_);
v_acc_589_ = v___x_601_;
goto v___jp_588_;
}
v___jp_602_:
{
lean_object* v___x_606_; lean_object* v___x_607_; lean_object* v___x_608_; lean_object* v___x_609_; lean_object* v_acc_610_; lean_object* v___x_611_; lean_object* v_acc_612_; uint8_t v___x_613_; 
v___x_606_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1));
v___x_607_ = lean_string_append(v___y_603_, v___x_606_);
v___x_608_ = lean_string_append(v___x_607_, v___y_605_);
v___x_609_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2));
v_acc_610_ = lean_string_append(v___x_608_, v___x_609_);
v___x_611_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_612_ = lean_string_append(v_acc_610_, v___x_611_);
v___x_613_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_value_604_);
if (v___x_613_ == 0)
{
lean_object* v___x_614_; lean_object* v___x_615_; 
v___x_614_ = lean_string_append(v_acc_612_, v_value_604_);
lean_dec_ref(v_value_604_);
v___x_615_ = lean_string_append(v___x_614_, v___x_611_);
v___y_599_ = v___x_615_;
goto v___jp_598_;
}
else
{
lean_object* v___x_616_; lean_object* v___f_617_; lean_object* v___x_618_; lean_object* v___x_619_; lean_object* v___x_620_; 
v___x_616_ = lean_string_utf8_byte_size(v_value_604_);
v___f_617_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___lam__0___boxed), 6, 2);
lean_closure_set(v___f_617_, 0, v___x_616_);
lean_closure_set(v___f_617_, 1, v_value_604_);
v___x_618_ = lean_unsigned_to_nat(0u);
v___x_619_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_617_, v___x_618_, v_acc_612_, lean_box(0));
v___x_620_ = lean_string_append(v___x_619_, v___x_611_);
v___y_599_ = v___x_620_;
goto v___jp_598_;
}
}
v___jp_621_:
{
if (lean_obj_tag(v_documentation_x3f_391_) == 1)
{
lean_object* v_val_623_; uint8_t v_kind_624_; lean_object* v_value_625_; lean_object* v___x_626_; lean_object* v_acc_627_; 
v_val_623_ = lean_ctor_get(v_documentation_x3f_391_, 0);
lean_inc(v_val_623_);
lean_dec_ref_known(v_documentation_x3f_391_, 1);
v_kind_624_ = lean_ctor_get_uint8(v_val_623_, sizeof(void*)*1);
v_value_625_ = lean_ctor_get(v_val_623_, 0);
lean_inc_ref(v_value_625_);
lean_dec(v_val_623_);
v___x_626_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__5));
v_acc_627_ = lean_string_append(v_acc_622_, v___x_626_);
if (v_kind_624_ == 0)
{
lean_object* v___x_628_; 
v___x_628_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3));
v___y_603_ = v_acc_627_;
v_value_604_ = v_value_625_;
v___y_605_ = v___x_628_;
goto v___jp_602_;
}
else
{
lean_object* v___x_629_; 
v___x_629_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4));
v___y_603_ = v_acc_627_;
v_value_604_ = v_value_625_;
v___y_605_ = v___x_629_;
goto v___jp_602_;
}
}
else
{
lean_dec(v_documentation_x3f_391_);
v_acc_589_ = v_acc_622_;
goto v___jp_588_;
}
}
v___jp_630_:
{
if (lean_obj_tag(v_detail_x3f_390_) == 1)
{
lean_object* v_val_632_; lean_object* v___x_633_; lean_object* v_acc_634_; lean_object* v___x_635_; lean_object* v_acc_636_; uint8_t v___x_637_; 
v_val_632_ = lean_ctor_get(v_detail_x3f_390_, 0);
lean_inc(v_val_632_);
lean_dec_ref_known(v_detail_x3f_390_, 1);
v___x_633_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__6));
v_acc_634_ = lean_string_append(v___y_631_, v___x_633_);
v___x_635_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_636_ = lean_string_append(v_acc_634_, v___x_635_);
v___x_637_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_val_632_);
if (v___x_637_ == 0)
{
lean_object* v___x_638_; lean_object* v___x_639_; 
v___x_638_ = lean_string_append(v_acc_636_, v_val_632_);
lean_dec(v_val_632_);
v___x_639_ = lean_string_append(v___x_638_, v___x_635_);
v_acc_622_ = v___x_639_;
goto v___jp_621_;
}
else
{
lean_object* v___x_640_; lean_object* v___f_641_; lean_object* v___x_642_; lean_object* v___x_643_; lean_object* v___x_644_; 
v___x_640_ = lean_string_utf8_byte_size(v_val_632_);
v___f_641_ = lean_alloc_closure((void*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___lam__3___boxed), 6, 2);
lean_closure_set(v___f_641_, 0, v___x_640_);
lean_closure_set(v___f_641_, 1, v_val_632_);
v___x_642_ = lean_unsigned_to_nat(0u);
v___x_643_ = l_WellFounded_opaqueFix_u2083___redArg(v___f_641_, v___x_642_, v_acc_636_, lean_box(0));
v___x_644_ = lean_string_append(v___x_643_, v___x_635_);
v_acc_622_ = v___x_644_;
goto v___jp_621_;
}
}
else
{
lean_dec(v_detail_x3f_390_);
v_acc_622_ = v___y_631_;
goto v___jp_621_;
}
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(lean_object* v___x_657_, lean_object* v___x_658_, lean_object* v_a_659_, lean_object* v_b_660_){
_start:
{
uint8_t v_decide_661_; 
v_decide_661_ = lean_nat_dec_eq(v_a_659_, v___x_657_);
if (v_decide_661_ == 0)
{
uint32_t v___x_662_; lean_object* v___x_663_; lean_object* v___x_664_; 
v___x_662_ = lean_string_utf8_get_fast(v___x_658_, v_a_659_);
v___x_663_ = lean_string_utf8_next_fast(v___x_658_, v_a_659_);
lean_dec(v_a_659_);
v___x_664_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_escapeAux(v_b_660_, v___x_662_);
v_a_659_ = v___x_663_;
v_b_660_ = v___x_664_;
goto _start;
}
else
{
lean_dec(v_a_659_);
return v_b_660_;
}
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg___boxed(lean_object* v___x_666_, lean_object* v___x_667_, lean_object* v_a_668_, lean_object* v_b_669_){
_start:
{
lean_object* v_res_670_; 
v_res_670_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_666_, v___x_667_, v_a_668_, v_b_669_);
lean_dec_ref(v___x_667_);
lean_dec(v___x_666_);
return v_res_670_;
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast(lean_object* v_acc_671_, lean_object* v_items_672_, lean_object* v_i_673_){
_start:
{
lean_object* v___y_675_; lean_object* v___y_676_; lean_object* v___x_679_; lean_object* v_acc_681_; lean_object* v_acc_690_; uint8_t v___x_693_; 
v___x_679_ = lean_array_get_size(v_items_672_);
v___x_693_ = lean_nat_dec_lt(v_i_673_, v___x_679_);
if (v___x_693_ == 0)
{
lean_dec(v_i_673_);
return v_acc_671_;
}
else
{
lean_object* v___x_694_; lean_object* v_label_695_; lean_object* v_detail_x3f_696_; lean_object* v_documentation_x3f_697_; lean_object* v_kind_x3f_698_; lean_object* v_textEdit_x3f_699_; lean_object* v_sortText_x3f_700_; lean_object* v_data_x3f_701_; lean_object* v_tags_x3f_702_; lean_object* v_acc_704_; lean_object* v_acc_717_; lean_object* v___y_721_; lean_object* v___y_725_; lean_object* v___y_729_; lean_object* v_id_x3f_730_; lean_object* v_acc_731_; lean_object* v_pos_753_; lean_object* v_cPos_x3f_754_; lean_object* v_id_x3f_755_; lean_object* v___y_756_; lean_object* v_acc_771_; lean_object* v_acc_791_; lean_object* v_replace_805_; lean_object* v___y_806_; lean_object* v_acc_839_; lean_object* v_acc_888_; lean_object* v___y_898_; lean_object* v_value_902_; lean_object* v___y_903_; lean_object* v___y_904_; lean_object* v_acc_920_; lean_object* v___y_929_; lean_object* v___x_942_; lean_object* v_acc_943_; lean_object* v___x_944_; lean_object* v_acc_945_; uint8_t v___x_946_; 
v___x_694_ = lean_array_fget_borrowed(v_items_672_, v_i_673_);
v_label_695_ = lean_ctor_get(v___x_694_, 0);
v_detail_x3f_696_ = lean_ctor_get(v___x_694_, 1);
v_documentation_x3f_697_ = lean_ctor_get(v___x_694_, 2);
v_kind_x3f_698_ = lean_ctor_get(v___x_694_, 3);
v_textEdit_x3f_699_ = lean_ctor_get(v___x_694_, 4);
v_sortText_x3f_700_ = lean_ctor_get(v___x_694_, 5);
v_data_x3f_701_ = lean_ctor_get(v___x_694_, 6);
v_tags_x3f_702_ = lean_ctor_get(v___x_694_, 7);
v___x_942_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__7));
v_acc_943_ = lean_string_append(v_acc_671_, v___x_942_);
v___x_944_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_945_ = lean_string_append(v_acc_943_, v___x_944_);
v___x_946_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_label_695_);
if (v___x_946_ == 0)
{
lean_object* v___x_947_; lean_object* v___x_948_; 
v___x_947_ = lean_string_append(v_acc_945_, v_label_695_);
v___x_948_ = lean_string_append(v___x_947_, v___x_944_);
v___y_929_ = v___x_948_;
goto v___jp_928_;
}
else
{
lean_object* v___x_949_; lean_object* v___x_950_; lean_object* v___x_951_; lean_object* v___x_952_; 
v___x_949_ = lean_string_utf8_byte_size(v_label_695_);
v___x_950_ = lean_unsigned_to_nat(0u);
v___x_951_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_949_, v_label_695_, v___x_950_, v_acc_945_);
v___x_952_ = lean_string_append(v___x_951_, v___x_944_);
v___y_929_ = v___x_952_;
goto v___jp_928_;
}
v___jp_703_:
{
if (lean_obj_tag(v_tags_x3f_702_) == 1)
{
lean_object* v_val_705_; lean_object* v___x_706_; lean_object* v___x_707_; uint8_t v___x_708_; 
v_val_705_ = lean_ctor_get(v_tags_x3f_702_, 0);
v___x_706_ = lean_unsigned_to_nat(0u);
v___x_707_ = lean_array_get_size(v_val_705_);
v___x_708_ = lean_nat_dec_lt(v___x_706_, v___x_707_);
if (v___x_708_ == 0)
{
v_acc_681_ = v_acc_704_;
goto v___jp_680_;
}
else
{
lean_object* v___x_709_; lean_object* v_acc_710_; lean_object* v___x_711_; uint8_t v___x_712_; 
v___x_709_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__0));
v_acc_710_ = lean_string_append(v_acc_704_, v___x_709_);
v___x_711_ = lean_unsigned_to_nat(1u);
v___x_712_ = lean_nat_dec_eq(v___x_707_, v___x_711_);
if (v___x_712_ == 0)
{
lean_object* v_acc_713_; 
v_acc_713_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast(v_acc_710_, v_val_705_, v___x_706_);
v_acc_690_ = v_acc_713_;
goto v___jp_689_;
}
else
{
lean_object* v___x_714_; lean_object* v_acc_715_; 
v___x_714_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressCompletionTagsFast___closed__0));
v_acc_715_ = lean_string_append(v_acc_710_, v___x_714_);
v_acc_690_ = v_acc_715_;
goto v___jp_689_;
}
}
}
else
{
v_acc_681_ = v_acc_704_;
goto v___jp_680_;
}
}
v___jp_716_:
{
lean_object* v___x_718_; lean_object* v___x_719_; 
v___x_718_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0));
v___x_719_ = lean_string_append(v_acc_717_, v___x_718_);
v_acc_704_ = v___x_719_;
goto v___jp_703_;
}
v___jp_720_:
{
lean_object* v___x_722_; lean_object* v_acc_723_; 
v___x_722_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_723_ = lean_string_append(v___y_721_, v___x_722_);
v_acc_717_ = v_acc_723_;
goto v___jp_716_;
}
v___jp_724_:
{
lean_object* v___x_726_; lean_object* v_acc_727_; 
v___x_726_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_727_ = lean_string_append(v___y_725_, v___x_726_);
v_acc_717_ = v_acc_727_;
goto v___jp_716_;
}
v___jp_728_:
{
if (lean_obj_tag(v_id_x3f_730_) == 1)
{
lean_object* v_val_732_; lean_object* v_acc_733_; 
v_val_732_ = lean_ctor_get(v_id_x3f_730_, 0);
lean_inc(v_val_732_);
lean_dec_ref_known(v_id_x3f_730_, 1);
v_acc_733_ = lean_string_append(v_acc_731_, v___y_729_);
if (lean_obj_tag(v_val_732_) == 0)
{
lean_object* v_declName_734_; lean_object* v___x_735_; lean_object* v_acc_736_; lean_object* v___x_737_; uint8_t v___x_738_; 
v_declName_734_ = lean_ctor_get(v_val_732_, 0);
lean_inc(v_declName_734_);
lean_dec_ref_known(v_val_732_, 1);
v___x_735_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__2));
v_acc_736_ = lean_string_append(v_acc_733_, v___x_735_);
v___x_737_ = l_Lean_Name_toString(v_declName_734_, v___x_693_);
v___x_738_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_737_);
if (v___x_738_ == 0)
{
lean_object* v___x_739_; 
v___x_739_ = lean_string_append(v_acc_736_, v___x_737_);
lean_dec_ref(v___x_737_);
v___y_721_ = v___x_739_;
goto v___jp_720_;
}
else
{
lean_object* v___x_740_; lean_object* v___x_741_; lean_object* v___x_742_; 
v___x_740_ = lean_string_utf8_byte_size(v___x_737_);
v___x_741_ = lean_unsigned_to_nat(0u);
v___x_742_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_740_, v___x_737_, v___x_741_, v_acc_736_);
lean_dec_ref(v___x_737_);
v___y_721_ = v___x_742_;
goto v___jp_720_;
}
}
else
{
lean_object* v_id_743_; lean_object* v___x_744_; lean_object* v_acc_745_; lean_object* v___x_746_; uint8_t v___x_747_; 
v_id_743_ = lean_ctor_get(v_val_732_, 0);
lean_inc(v_id_743_);
lean_dec_ref_known(v_val_732_, 1);
v___x_744_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__3));
v_acc_745_ = lean_string_append(v_acc_733_, v___x_744_);
v___x_746_ = l_Lean_Name_toString(v_id_743_, v___x_693_);
v___x_747_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v___x_746_);
if (v___x_747_ == 0)
{
lean_object* v___x_748_; 
v___x_748_ = lean_string_append(v_acc_745_, v___x_746_);
lean_dec_ref(v___x_746_);
v___y_725_ = v___x_748_;
goto v___jp_724_;
}
else
{
lean_object* v___x_749_; lean_object* v___x_750_; lean_object* v___x_751_; 
v___x_749_ = lean_string_utf8_byte_size(v___x_746_);
v___x_750_ = lean_unsigned_to_nat(0u);
v___x_751_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_749_, v___x_746_, v___x_750_, v_acc_745_);
lean_dec_ref(v___x_746_);
v___y_725_ = v___x_751_;
goto v___jp_724_;
}
}
}
else
{
lean_dec(v_id_x3f_730_);
v_acc_717_ = v_acc_731_;
goto v___jp_716_;
}
}
v___jp_752_:
{
lean_object* v_line_757_; lean_object* v_character_758_; lean_object* v___x_759_; lean_object* v___x_760_; lean_object* v___x_761_; lean_object* v_acc_762_; lean_object* v___x_763_; lean_object* v___x_764_; lean_object* v_acc_765_; 
v_line_757_ = lean_ctor_get(v_pos_753_, 0);
lean_inc(v_line_757_);
v_character_758_ = lean_ctor_get(v_pos_753_, 1);
lean_inc(v_character_758_);
lean_dec_ref(v_pos_753_);
v___x_759_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4));
v___x_760_ = lean_string_append(v___y_756_, v___x_759_);
v___x_761_ = l_Nat_reprFast(v_line_757_);
v_acc_762_ = lean_string_append(v___x_760_, v___x_761_);
lean_dec_ref(v___x_761_);
v___x_763_ = lean_string_append(v_acc_762_, v___x_759_);
v___x_764_ = l_Nat_reprFast(v_character_758_);
v_acc_765_ = lean_string_append(v___x_763_, v___x_764_);
lean_dec_ref(v___x_764_);
if (lean_obj_tag(v_cPos_x3f_754_) == 1)
{
lean_object* v_val_766_; lean_object* v___x_767_; lean_object* v___x_768_; lean_object* v_acc_769_; 
v_val_766_ = lean_ctor_get(v_cPos_x3f_754_, 0);
lean_inc(v_val_766_);
lean_dec_ref_known(v_cPos_x3f_754_, 1);
v___x_767_ = lean_string_append(v_acc_765_, v___x_759_);
v___x_768_ = l_Nat_reprFast(v_val_766_);
v_acc_769_ = lean_string_append(v___x_767_, v___x_768_);
lean_dec_ref(v___x_768_);
v___y_729_ = v___x_759_;
v_id_x3f_730_ = v_id_x3f_755_;
v_acc_731_ = v_acc_769_;
goto v___jp_728_;
}
else
{
lean_dec(v_cPos_x3f_754_);
v___y_729_ = v___x_759_;
v_id_x3f_730_ = v_id_x3f_755_;
v_acc_731_ = v_acc_765_;
goto v___jp_728_;
}
}
v___jp_770_:
{
if (lean_obj_tag(v_data_x3f_701_) == 1)
{
lean_object* v_val_772_; lean_object* v_uri_773_; lean_object* v_pos_774_; lean_object* v_cPos_x3f_775_; lean_object* v_id_x3f_776_; lean_object* v___x_777_; lean_object* v_acc_778_; lean_object* v___x_779_; lean_object* v_acc_780_; lean_object* v___x_781_; lean_object* v_acc_782_; uint8_t v___x_783_; 
v_val_772_ = lean_ctor_get(v_data_x3f_701_, 0);
v_uri_773_ = lean_ctor_get(v_val_772_, 0);
v_pos_774_ = lean_ctor_get(v_val_772_, 1);
v_cPos_x3f_775_ = lean_ctor_get(v_val_772_, 2);
v_id_x3f_776_ = lean_ctor_get(v_val_772_, 3);
v___x_777_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__1));
v_acc_778_ = lean_string_append(v_acc_771_, v___x_777_);
v___x_779_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__5));
v_acc_780_ = lean_string_append(v_acc_778_, v___x_779_);
v___x_781_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_782_ = lean_string_append(v_acc_780_, v___x_781_);
v___x_783_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_uri_773_);
if (v___x_783_ == 0)
{
lean_object* v___x_784_; lean_object* v___x_785_; 
v___x_784_ = lean_string_append(v_acc_782_, v_uri_773_);
v___x_785_ = lean_string_append(v___x_784_, v___x_781_);
lean_inc(v_id_x3f_776_);
lean_inc(v_cPos_x3f_775_);
lean_inc_ref(v_pos_774_);
v_pos_753_ = v_pos_774_;
v_cPos_x3f_754_ = v_cPos_x3f_775_;
v_id_x3f_755_ = v_id_x3f_776_;
v___y_756_ = v___x_785_;
goto v___jp_752_;
}
else
{
lean_object* v___x_786_; lean_object* v___x_787_; lean_object* v___x_788_; lean_object* v___x_789_; 
v___x_786_ = lean_string_utf8_byte_size(v_uri_773_);
v___x_787_ = lean_unsigned_to_nat(0u);
v___x_788_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_786_, v_uri_773_, v___x_787_, v_acc_782_);
v___x_789_ = lean_string_append(v___x_788_, v___x_781_);
lean_inc(v_id_x3f_776_);
lean_inc(v_cPos_x3f_775_);
lean_inc_ref(v_pos_774_);
v_pos_753_ = v_pos_774_;
v_cPos_x3f_754_ = v_cPos_x3f_775_;
v_id_x3f_755_ = v_id_x3f_776_;
v___y_756_ = v___x_789_;
goto v___jp_752_;
}
}
else
{
v_acc_704_ = v_acc_771_;
goto v___jp_703_;
}
}
v___jp_790_:
{
if (lean_obj_tag(v_sortText_x3f_700_) == 1)
{
lean_object* v_val_792_; lean_object* v___x_793_; lean_object* v_acc_794_; lean_object* v___x_795_; lean_object* v_acc_796_; uint8_t v___x_797_; 
v_val_792_ = lean_ctor_get(v_sortText_x3f_700_, 0);
v___x_793_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__2));
v_acc_794_ = lean_string_append(v_acc_791_, v___x_793_);
v___x_795_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_796_ = lean_string_append(v_acc_794_, v___x_795_);
v___x_797_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_val_792_);
if (v___x_797_ == 0)
{
lean_object* v___x_798_; lean_object* v___x_799_; 
v___x_798_ = lean_string_append(v_acc_796_, v_val_792_);
v___x_799_ = lean_string_append(v___x_798_, v___x_795_);
v_acc_771_ = v___x_799_;
goto v___jp_770_;
}
else
{
lean_object* v___x_800_; lean_object* v___x_801_; lean_object* v___x_802_; lean_object* v___x_803_; 
v___x_800_ = lean_string_utf8_byte_size(v_val_792_);
v___x_801_ = lean_unsigned_to_nat(0u);
v___x_802_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_800_, v_val_792_, v___x_801_, v_acc_796_);
v___x_803_ = lean_string_append(v___x_802_, v___x_795_);
v_acc_771_ = v___x_803_;
goto v___jp_770_;
}
}
else
{
v_acc_771_ = v_acc_791_;
goto v___jp_770_;
}
}
v___jp_804_:
{
lean_object* v_end_807_; lean_object* v_start_808_; lean_object* v_line_809_; lean_object* v_character_810_; lean_object* v_line_811_; lean_object* v_character_812_; lean_object* v___x_813_; lean_object* v_acc_814_; lean_object* v___x_815_; lean_object* v_acc_816_; lean_object* v___x_817_; lean_object* v___x_818_; lean_object* v___x_819_; lean_object* v___x_820_; lean_object* v___x_821_; lean_object* v___x_822_; lean_object* v___x_823_; lean_object* v___x_824_; lean_object* v___x_825_; lean_object* v_acc_826_; lean_object* v___x_827_; lean_object* v_acc_828_; lean_object* v___x_829_; lean_object* v___x_830_; lean_object* v___x_831_; lean_object* v___x_832_; lean_object* v___x_833_; lean_object* v___x_834_; lean_object* v_acc_835_; lean_object* v_acc_836_; lean_object* v___x_837_; 
v_end_807_ = lean_ctor_get(v_replace_805_, 1);
lean_inc_ref(v_end_807_);
v_start_808_ = lean_ctor_get(v_replace_805_, 0);
lean_inc_ref(v_start_808_);
lean_dec_ref(v_replace_805_);
v_line_809_ = lean_ctor_get(v_end_807_, 0);
lean_inc(v_line_809_);
v_character_810_ = lean_ctor_get(v_end_807_, 1);
lean_inc(v_character_810_);
lean_dec_ref(v_end_807_);
v_line_811_ = lean_ctor_get(v_start_808_, 0);
lean_inc(v_line_811_);
v_character_812_ = lean_ctor_get(v_start_808_, 1);
lean_inc(v_character_812_);
lean_dec_ref(v_start_808_);
v___x_813_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__0));
v_acc_814_ = lean_string_append(v___y_806_, v___x_813_);
v___x_815_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_816_ = lean_string_append(v_acc_814_, v___x_815_);
v___x_817_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_818_ = lean_string_append(v_acc_816_, v___x_817_);
v___x_819_ = l_Nat_reprFast(v_character_810_);
v___x_820_ = lean_string_append(v___x_818_, v___x_819_);
lean_dec_ref(v___x_819_);
v___x_821_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_822_ = lean_string_append(v___x_820_, v___x_821_);
v___x_823_ = l_Nat_reprFast(v_line_809_);
v___x_824_ = lean_string_append(v___x_822_, v___x_823_);
lean_dec_ref(v___x_823_);
v___x_825_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_826_ = lean_string_append(v___x_824_, v___x_825_);
v___x_827_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_828_ = lean_string_append(v_acc_826_, v___x_827_);
v___x_829_ = lean_string_append(v_acc_828_, v___x_817_);
v___x_830_ = l_Nat_reprFast(v_character_812_);
v___x_831_ = lean_string_append(v___x_829_, v___x_830_);
lean_dec_ref(v___x_830_);
v___x_832_ = lean_string_append(v___x_831_, v___x_821_);
v___x_833_ = l_Nat_reprFast(v_line_811_);
v___x_834_ = lean_string_append(v___x_832_, v___x_833_);
lean_dec_ref(v___x_833_);
v_acc_835_ = lean_string_append(v___x_834_, v___x_825_);
v_acc_836_ = lean_string_append(v_acc_835_, v___x_825_);
v___x_837_ = lean_string_append(v_acc_836_, v___x_825_);
v_acc_791_ = v___x_837_;
goto v___jp_790_;
}
v___jp_838_:
{
if (lean_obj_tag(v_textEdit_x3f_699_) == 1)
{
lean_object* v_val_840_; lean_object* v_insert_841_; lean_object* v_end_842_; lean_object* v_start_843_; lean_object* v_newText_844_; lean_object* v_replace_845_; lean_object* v_line_846_; lean_object* v_character_847_; lean_object* v_line_848_; lean_object* v_character_849_; lean_object* v___x_850_; lean_object* v_acc_851_; lean_object* v___x_852_; lean_object* v_acc_853_; lean_object* v___x_854_; lean_object* v_acc_855_; lean_object* v___x_856_; lean_object* v___x_857_; lean_object* v___x_858_; lean_object* v___x_859_; lean_object* v___x_860_; lean_object* v___x_861_; lean_object* v___x_862_; lean_object* v___x_863_; lean_object* v___x_864_; lean_object* v_acc_865_; lean_object* v___x_866_; lean_object* v_acc_867_; lean_object* v___x_868_; lean_object* v___x_869_; lean_object* v___x_870_; lean_object* v___x_871_; lean_object* v___x_872_; lean_object* v___x_873_; lean_object* v_acc_874_; lean_object* v_acc_875_; lean_object* v___x_876_; lean_object* v_acc_877_; lean_object* v___x_878_; lean_object* v_acc_879_; uint8_t v___x_880_; 
v_val_840_ = lean_ctor_get(v_textEdit_x3f_699_, 0);
v_insert_841_ = lean_ctor_get(v_val_840_, 1);
v_end_842_ = lean_ctor_get(v_insert_841_, 1);
v_start_843_ = lean_ctor_get(v_insert_841_, 0);
v_newText_844_ = lean_ctor_get(v_val_840_, 0);
v_replace_845_ = lean_ctor_get(v_val_840_, 2);
v_line_846_ = lean_ctor_get(v_end_842_, 0);
v_character_847_ = lean_ctor_get(v_end_842_, 1);
v_line_848_ = lean_ctor_get(v_start_843_, 0);
v_character_849_ = lean_ctor_get(v_start_843_, 1);
v___x_850_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__3));
v_acc_851_ = lean_string_append(v_acc_839_, v___x_850_);
v___x_852_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__1));
v_acc_853_ = lean_string_append(v_acc_851_, v___x_852_);
v___x_854_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__0));
v_acc_855_ = lean_string_append(v_acc_853_, v___x_854_);
v___x_856_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__0));
v___x_857_ = lean_string_append(v_acc_855_, v___x_856_);
lean_inc(v_character_847_);
v___x_858_ = l_Nat_reprFast(v_character_847_);
v___x_859_ = lean_string_append(v___x_857_, v___x_858_);
lean_dec_ref(v___x_858_);
v___x_860_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressPositionFast___closed__1));
v___x_861_ = lean_string_append(v___x_859_, v___x_860_);
lean_inc(v_line_846_);
v___x_862_ = l_Nat_reprFast(v_line_846_);
v___x_863_ = lean_string_append(v___x_861_, v___x_862_);
lean_dec_ref(v___x_862_);
v___x_864_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v_acc_865_ = lean_string_append(v___x_863_, v___x_864_);
v___x_866_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressRangeFast___closed__1));
v_acc_867_ = lean_string_append(v_acc_865_, v___x_866_);
v___x_868_ = lean_string_append(v_acc_867_, v___x_856_);
lean_inc(v_character_849_);
v___x_869_ = l_Nat_reprFast(v_character_849_);
v___x_870_ = lean_string_append(v___x_868_, v___x_869_);
lean_dec_ref(v___x_869_);
v___x_871_ = lean_string_append(v___x_870_, v___x_860_);
lean_inc(v_line_848_);
v___x_872_ = l_Nat_reprFast(v_line_848_);
v___x_873_ = lean_string_append(v___x_871_, v___x_872_);
lean_dec_ref(v___x_872_);
v_acc_874_ = lean_string_append(v___x_873_, v___x_864_);
v_acc_875_ = lean_string_append(v_acc_874_, v___x_864_);
v___x_876_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressEditFast___closed__2));
v_acc_877_ = lean_string_append(v_acc_875_, v___x_876_);
v___x_878_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_879_ = lean_string_append(v_acc_877_, v___x_878_);
v___x_880_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_newText_844_);
if (v___x_880_ == 0)
{
lean_object* v___x_881_; lean_object* v___x_882_; 
v___x_881_ = lean_string_append(v_acc_879_, v_newText_844_);
v___x_882_ = lean_string_append(v___x_881_, v___x_878_);
lean_inc_ref(v_replace_845_);
v_replace_805_ = v_replace_845_;
v___y_806_ = v___x_882_;
goto v___jp_804_;
}
else
{
lean_object* v___x_883_; lean_object* v___x_884_; lean_object* v___x_885_; lean_object* v___x_886_; 
v___x_883_ = lean_string_utf8_byte_size(v_newText_844_);
v___x_884_ = lean_unsigned_to_nat(0u);
v___x_885_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_883_, v_newText_844_, v___x_884_, v_acc_879_);
v___x_886_ = lean_string_append(v___x_885_, v___x_878_);
lean_inc_ref(v_replace_845_);
v_replace_805_ = v_replace_845_;
v___y_806_ = v___x_886_;
goto v___jp_804_;
}
}
else
{
v_acc_791_ = v_acc_839_;
goto v___jp_790_;
}
}
v___jp_887_:
{
if (lean_obj_tag(v_kind_x3f_698_) == 1)
{
lean_object* v_val_889_; lean_object* v___x_890_; lean_object* v___x_891_; lean_object* v___x_892_; lean_object* v___x_893_; lean_object* v___x_894_; lean_object* v___x_895_; lean_object* v_acc_896_; 
v_val_889_ = lean_ctor_get(v_kind_x3f_698_, 0);
v___x_890_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__4));
v___x_891_ = lean_string_append(v_acc_888_, v___x_890_);
v___x_892_ = lean_obj_tag_nat(v_val_889_);
v___x_893_ = lean_unsigned_to_nat(1u);
v___x_894_ = lean_nat_add(v___x_892_, v___x_893_);
v___x_895_ = l_Nat_reprFast(v___x_894_);
v_acc_896_ = lean_string_append(v___x_891_, v___x_895_);
lean_dec_ref(v___x_895_);
v_acc_839_ = v_acc_896_;
goto v___jp_838_;
}
else
{
v_acc_839_ = v_acc_888_;
goto v___jp_838_;
}
}
v___jp_897_:
{
lean_object* v___x_899_; lean_object* v___x_900_; 
v___x_899_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_900_ = lean_string_append(v___y_898_, v___x_899_);
v_acc_888_ = v___x_900_;
goto v___jp_887_;
}
v___jp_901_:
{
lean_object* v___x_905_; lean_object* v___x_906_; lean_object* v___x_907_; lean_object* v___x_908_; lean_object* v_acc_909_; lean_object* v___x_910_; lean_object* v_acc_911_; uint8_t v___x_912_; 
v___x_905_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__1));
v___x_906_ = lean_string_append(v___y_903_, v___x_905_);
v___x_907_ = lean_string_append(v___x_906_, v___y_904_);
v___x_908_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__2));
v_acc_909_ = lean_string_append(v___x_907_, v___x_908_);
v___x_910_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_911_ = lean_string_append(v_acc_909_, v___x_910_);
v___x_912_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_value_902_);
if (v___x_912_ == 0)
{
lean_object* v___x_913_; lean_object* v___x_914_; 
v___x_913_ = lean_string_append(v_acc_911_, v_value_902_);
lean_dec_ref(v_value_902_);
v___x_914_ = lean_string_append(v___x_913_, v___x_910_);
v___y_898_ = v___x_914_;
goto v___jp_897_;
}
else
{
lean_object* v___x_915_; lean_object* v___x_916_; lean_object* v___x_917_; lean_object* v___x_918_; 
v___x_915_ = lean_string_utf8_byte_size(v_value_902_);
v___x_916_ = lean_unsigned_to_nat(0u);
v___x_917_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_915_, v_value_902_, v___x_916_, v_acc_911_);
lean_dec_ref(v_value_902_);
v___x_918_ = lean_string_append(v___x_917_, v___x_910_);
v___y_898_ = v___x_918_;
goto v___jp_897_;
}
}
v___jp_919_:
{
if (lean_obj_tag(v_documentation_x3f_697_) == 1)
{
lean_object* v_val_921_; uint8_t v_kind_922_; lean_object* v_value_923_; lean_object* v___x_924_; lean_object* v_acc_925_; 
v_val_921_ = lean_ctor_get(v_documentation_x3f_697_, 0);
v_kind_922_ = lean_ctor_get_uint8(v_val_921_, sizeof(void*)*1);
v_value_923_ = lean_ctor_get(v_val_921_, 0);
v___x_924_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__5));
v_acc_925_ = lean_string_append(v_acc_920_, v___x_924_);
if (v_kind_922_ == 0)
{
lean_object* v___x_926_; 
v___x_926_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__3));
lean_inc_ref(v_value_923_);
v_value_902_ = v_value_923_;
v___y_903_ = v_acc_925_;
v___y_904_ = v___x_926_;
goto v___jp_901_;
}
else
{
lean_object* v___x_927_; 
v___x_927_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__4));
lean_inc_ref(v_value_923_);
v_value_902_ = v_value_923_;
v___y_903_ = v_acc_925_;
v___y_904_ = v___x_927_;
goto v___jp_901_;
}
}
else
{
v_acc_888_ = v_acc_920_;
goto v___jp_887_;
}
}
v___jp_928_:
{
if (lean_obj_tag(v_detail_x3f_696_) == 1)
{
lean_object* v_val_930_; lean_object* v___x_931_; lean_object* v_acc_932_; lean_object* v___x_933_; lean_object* v_acc_934_; uint8_t v___x_935_; 
v_val_930_ = lean_ctor_get(v_detail_x3f_696_, 0);
v___x_931_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemFast___closed__6));
v_acc_932_ = lean_string_append(v___y_929_, v___x_931_);
v___x_933_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__1));
v_acc_934_ = lean_string_append(v_acc_932_, v___x_933_);
v___x_935_ = l___private_Lean_Data_Json_Printer_0__Lean_Json_needEscape(v_val_930_);
if (v___x_935_ == 0)
{
lean_object* v___x_936_; lean_object* v___x_937_; 
v___x_936_ = lean_string_append(v_acc_934_, v_val_930_);
v___x_937_ = lean_string_append(v___x_936_, v___x_933_);
v_acc_920_ = v___x_937_;
goto v___jp_919_;
}
else
{
lean_object* v___x_938_; lean_object* v___x_939_; lean_object* v___x_940_; lean_object* v___x_941_; 
v___x_938_ = lean_string_utf8_byte_size(v_val_930_);
v___x_939_ = lean_unsigned_to_nat(0u);
v___x_940_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_938_, v_val_930_, v___x_939_, v_acc_934_);
v___x_941_ = lean_string_append(v___x_940_, v___x_933_);
v_acc_920_ = v___x_941_;
goto v___jp_919_;
}
}
else
{
v_acc_920_ = v___y_929_;
goto v___jp_919_;
}
}
}
v___jp_674_:
{
lean_object* v___x_677_; 
v___x_677_ = lean_nat_add(v_i_673_, v___y_675_);
lean_dec(v_i_673_);
v_acc_671_ = v___y_676_;
v_i_673_ = v___x_677_;
goto _start;
}
v___jp_680_:
{
lean_object* v___x_682_; lean_object* v___x_683_; lean_object* v___x_684_; lean_object* v___x_685_; uint8_t v___x_686_; 
v___x_682_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressMarkupContentFast___closed__0));
v___x_683_ = lean_string_append(v_acc_681_, v___x_682_);
v___x_684_ = lean_unsigned_to_nat(1u);
v___x_685_ = lean_nat_sub(v___x_679_, v___x_684_);
v___x_686_ = lean_nat_dec_lt(v_i_673_, v___x_685_);
lean_dec(v___x_685_);
if (v___x_686_ == 0)
{
v___y_675_ = v___x_684_;
v___y_676_ = v___x_683_;
goto v___jp_674_;
}
else
{
lean_object* v___x_687_; lean_object* v___x_688_; 
v___x_687_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__4));
v___x_688_ = lean_string_append(v___x_683_, v___x_687_);
v___y_675_ = v___x_684_;
v___y_676_ = v___x_688_;
goto v___jp_674_;
}
}
v___jp_689_:
{
lean_object* v___x_691_; lean_object* v_acc_692_; 
v___x_691_ = ((lean_object*)(l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemDataFast___closed__0));
v_acc_692_ = lean_string_append(v_acc_690_, v___x_691_);
v_acc_681_ = v_acc_692_;
goto v___jp_680_;
}
}
}
LEAN_EXPORT lean_object* l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast___boxed(lean_object* v_acc_953_, lean_object* v_items_954_, lean_object* v_i_955_){
_start:
{
lean_object* v_res_956_; 
v_res_956_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast(v_acc_953_, v_items_954_, v_i_955_);
lean_dec_ref(v_items_954_);
return v_res_956_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0(lean_object* v___x_957_, lean_object* v___x_958_, lean_object* v___x_959_, lean_object* v_inst_960_, lean_object* v_R_961_, lean_object* v_a_962_, lean_object* v_b_963_, lean_object* v_c_964_){
_start:
{
lean_object* v___x_965_; 
v___x_965_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___redArg(v___x_958_, v___x_959_, v_a_962_, v_b_963_);
return v___x_965_;
}
}
LEAN_EXPORT lean_object* l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0___boxed(lean_object* v___x_966_, lean_object* v___x_967_, lean_object* v___x_968_, lean_object* v_inst_969_, lean_object* v_R_970_, lean_object* v_a_971_, lean_object* v_b_972_, lean_object* v_c_973_){
_start:
{
lean_object* v_res_974_; 
v_res_974_ = l_WellFounded_opaqueFix_u2083___at___00__private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast_spec__0(v___x_966_, v___x_967_, v___x_968_, v_inst_969_, v_R_970_, v_a_971_, v_b_972_, v_c_973_);
lean_dec_ref(v___x_968_);
lean_dec(v___x_967_);
lean_dec_ref(v___x_966_);
return v_res_974_;
}
}
LEAN_EXPORT lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast(lean_object* v_l_980_){
_start:
{
uint8_t v_isIncomplete_981_; lean_object* v_items_982_; lean_object* v___x_983_; lean_object* v___y_985_; 
v_isIncomplete_981_ = lean_ctor_get_uint8(v_l_980_, sizeof(void*)*1);
v_items_982_ = lean_ctor_get(v_l_980_, 0);
v___x_983_ = ((lean_object*)(l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__0));
if (v_isIncomplete_981_ == 0)
{
lean_object* v___x_993_; 
v___x_993_ = ((lean_object*)(l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__3));
v___y_985_ = v___x_993_;
goto v___jp_984_;
}
else
{
lean_object* v___x_994_; 
v___x_994_ = ((lean_object*)(l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__4));
v___y_985_ = v___x_994_;
goto v___jp_984_;
}
v___jp_984_:
{
lean_object* v___x_986_; lean_object* v___x_987_; lean_object* v_acc_988_; lean_object* v___x_989_; lean_object* v_acc_990_; lean_object* v___x_991_; lean_object* v___x_992_; 
v___x_986_ = lean_string_append(v___x_983_, v___y_985_);
v___x_987_ = ((lean_object*)(l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__1));
v_acc_988_ = lean_string_append(v___x_986_, v___x_987_);
v___x_989_ = lean_unsigned_to_nat(0u);
v_acc_990_ = l___private_Lean_Server_Completion_CompletionItemCompression_0__Lean_Lsp_ResolvableCompletionList_compressItemsFast(v_acc_988_, v_items_982_, v___x_989_);
v___x_991_ = ((lean_object*)(l_Lean_Lsp_ResolvableCompletionList_compressFast___closed__2));
v___x_992_ = lean_string_append(v_acc_990_, v___x_991_);
return v___x_992_;
}
}
}
LEAN_EXPORT lean_object* l_Lean_Lsp_ResolvableCompletionList_compressFast___boxed(lean_object* v_l_995_){
_start:
{
lean_object* v_res_996_; 
v_res_996_ = l_Lean_Lsp_ResolvableCompletionList_compressFast(v_l_995_);
lean_dec_ref(v_l_995_);
return v_res_996_;
}
}
lean_object* runtime_initialize_Lean_Data_Lsp_LanguageFeatures(uint8_t builtin);
lean_object* runtime_initialize_Init_Omega(uint8_t builtin);
void lean_initialize_runtime_module();
static bool _G_runtime_initialized = false;
LEAN_EXPORT lean_object* runtime_initialize_Lean_Server_Completion_CompletionItemCompression(uint8_t builtin) {
lean_object * res;
if (_G_runtime_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_runtime_initialized = true;
lean_initialize_runtime_module();
res = runtime_initialize_Lean_Data_Lsp_LanguageFeatures(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Init_Omega(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return lean_io_result_mk_ok(lean_box(0));
}
static bool _G_meta_initialized = false;
LEAN_EXPORT lean_object* meta_initialize_Lean_Server_Completion_CompletionItemCompression(uint8_t builtin) {
lean_object * res;
if (_G_meta_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_meta_initialized = true;
return lean_io_result_mk_ok(lean_box(0));
}
lean_object* initialize_Lean_Data_Lsp_LanguageFeatures(uint8_t builtin);
lean_object* initialize_Init_Omega(uint8_t builtin);
static bool _G_initialized = false;
LEAN_EXPORT lean_object* initialize_Lean_Server_Completion_CompletionItemCompression(uint8_t builtin) {
lean_object * res;
if (_G_initialized) return lean_io_result_mk_ok(lean_box(0));
_G_initialized = true;
res = initialize_Lean_Data_Lsp_LanguageFeatures(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = initialize_Init_Omega(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = runtime_initialize_Lean_Server_Completion_CompletionItemCompression(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
res = meta_initialize_Lean_Server_Completion_CompletionItemCompression(builtin);
if (lean_io_result_is_error(res)) return res;
lean_dec_ref(res);
return initialize_Lean_Server_Completion_CompletionItemCompression(builtin);
}
#ifdef __cplusplus
}
#endif
