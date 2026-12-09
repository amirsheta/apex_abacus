# SPSS7508 — مواصفة صفحة APEX (أسباب الفحص اليدوي)

- النموذج: `forms/SPSS/SPSS7508_fmb.xml` (الملخّص `work/SPSS7508/digest.txt`)، module SPSS_REASON، إصدار Forms 1.
- التطبيق 203530، الصفحة **7508** وصفحة البحث **750801**.
- المولّد `scripts/gen_apex_spss7508.py` (مستنسخ من `gen_apex_spss7503.py` على `gen_common`)، والحزمة `SPSS7508` إصدار 001. لا تغيير في LOV_APX ولا FORMS_APX.
- تاريخ التحويل 2026-12-09.

## 1. الكتل
| Forms | APEX |
|---|---|
| MANUAL_INSPCT_RESONS (17 صفاً، إدخال واستعلام فقط) | Form region `MANUAL_INSPCT_RESONS` (سجل واحد، ROWID = `P0_PAGE_PK`، العملية `i` فقط) |
| عرض كل الصفوف | صفحة البحث 750801 (كل الأسباب + نص بحث، بلا ترتيب) |

## 2. العناصر
| العنصر | APEX |
|---|---|
| RESON_CD (للعرض فقط) | Text Field للقراءة فقط دائماً؛ تملؤه العملية PRE-INSERT |
| RESON_DESC | Text Field إلزامي (80)، للقراءة فقط بعد الحفظ |
| STATUS | Select List من LOV_REC_STATUS المشترك (SPSS1100)، إلزامي، الافتراضي 1، للقراءة فقط بعد الحفظ |

## 3. العمليات والتحققات
- Before Header: `P0_PAGE_PK CHECK`، `PARAMETERS`، `P0_PAGE_PK`، `Initialize form`، `HEADER TITLE`.
- After Submit (الطلب CREATE فقط): `PRE-INSERT` (`NEXT_REASON_CODE`)، `Process form`، `P0_PAGE_PK` (`REASON_PAGE_PK`).
- التحققات: RESON_DESC وSTATUS إلزاميان عند الإدخال.
- Text Messages: MIR_PK (رسالة 6)، MIR_DSDR_FK (رسالة 13).
- لا DA ولا وظائف جانبية.

## 4. الانحرافات D1..D6
| # | Forms | APEX | الحالة |
|---|---|---|---|
| D1 | الكتلة لا تسمح بالتحديث ولا الحذف | Process form على CREATE فقط؛ السجل المحفوظ للقراءة فقط | مُطبَّق |
| D2 | لا يوجد حذف | زر DELETE في الصفحة 0 يبقى ظاهراً ولا يفعل شيئاً | يحتاج قراراً |
| D3 | STATUS لا يتغيّر بعد الحفظ | كما هو (لا يمكن إيقاف سبب) | يحتاج تأكيد |
| D4 | PRE-INSERT: MAX + 1 | كما هو؛ عند التزامن يرفض MIR_PK الثاني | مُطبَّق |
| D5 | MIR_DSDR_FK على SPCL_DEPT_ID (عمود غير موجود في الكتلة) | النص كما هو | يحتاج تأكيد |
| D6 | ORDER BY RESON_CD | صفحة البحث بلا ترتيب (القاعدة) | مُطبَّق |

## 5. الصلاحيات (LIB_APX_USR)
- SELECT, INSERT: MANUAL_INSPCT_RESONS؛ SELECT: CG_REF_CODES؛ EXECUTE: FORMS_APX، LOV_APX

## 6. التتبّع
| Forms | APEX |
|---|---|
| PRE-FORM / WHEN-NEW-FORM-INSTANCE (NIB، EXECUTE_QUERY) | page 0 f345 + صفحة البحث 750801 |
| PRE-INSERT | process PRE-INSERT → SPSS7508.NEXT_REASON_CODE |
| CGDV$POPULATE_DYNAMIC_LISTS | LOV_REC_STATUS |
| ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO | Text Messages |
| KEY-F9، حُرّاس KEY-LISTVAL، وحدات القالب، EXEC_FUNS / ADJ_FUNS | محذوفة |
