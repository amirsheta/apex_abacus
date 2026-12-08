# SPSS6520 — مواصفة صفحة APEX (شاشة ادخال الحاويات المرسمة)

- النموذج: `forms/SPSS/SPSS6520_fmb.xml` (الملخّص `work/SPSS6520/digest.txt`)، الوحدة 8722، إصدار Forms 1.
- التطبيق 203530، الصفحة **6520** وصفحة البحث **652001**.
- المولّد `scripts/gen_apex_spss6520.py` (مستنسخ من `gen_apex_spss6510.py` على `gen_common`)، والحزمة `SPSS6520` بإصدار 001، و`LOV_APX` بلا تغيير (031).
- `gen_common/body.py`: أُضيف إجراء DA من نوع `LOCK` / `UNLOCK` (مثل SPSS2410). أُعيد تشغيل المولّدات السبعة التي تستخدمه، ومخرجاتها مطابقة بايتاً ببايت.
- تاريخ التحويل 2026-12-08.

## 1. الكتل
| Forms | APEX |
|---|---|
| CNTNR_REGS (سجل واحد، i/u/d) | Form region `CNTNR_REGS` (ROWID = `P0_PAGE_PK`) |
| CNTNR_REG_DETAILS (7 صفوف، i/u/d) | IG قابل للتعديل `CNTNR_REG_DETAILS`، حفظ عبر `SPSS6520.CNTNR_REG_DETAILS_SAVE_ROW`، يظهر بعد حفظ التسجيل |
| الاستعلام عند الدخول (QRY_ON_ENTRY) | صفحة البحث 652001 (كل التسجيلات + نص بحث) |

## 2. القوائم (LOVs)
| العنصر | LOV | ملاحظات |
|---|---|---|
| SHPG_AGNT_NBR | LOV_SHPG_AGNTS (مُعاد) | المخرَج AGNT_ARBC_NAME، والإدخال اليدوي مسموح |
| HQ_IMPR_NBR | **LOV_HQ_IMP** → `SINGLE_IMPORTERS()` | المخرَج ARBC_IMPR_NAME، الاختيار من القائمة فقط |
| COLL_PORT_CD | LOV_SD_PORTS (مُعاد) | المخرَج PORT_NAME |
| OWNER_TYPE | **LOV_CNTNR_OWNER_TYPE** → `REFERENCE_CODES` | قائمة منسدلة، القيمة الافتراضية 1 |
| OWN_PROVE | **LOV_CNTNR_OWN_PROVE** → `REFERENCE_CODES` | قائمة منسدلة، القيمة الافتراضية 1 |
| COLL_ORDR_CTGRY | **LOV_COLL_ORDR_CTGRY** → `REFERENCE_CODES` | قائمة منسدلة |
| عمود CNTNR_TYPE_CD | LOV_CNTNR_TYPES (مُعاد) | المخرَج CNTNR_TYPE |

## 3. العمليات والتحققات
- Before Header: `P0_PAGE_PK CHECK`، `PARAMETERS`، `Initialize form`، `POST-QUERY`، `WHEN-CREATE-RECORD`، `HEADER TITLE`.
- After Submit: `CNTNR_REGS PRE-INSERT` (REG_NBR + OWNER_NAME)، `CNTNR_REGS PRE-UPDATE` (OWNER_NAME)، `Process form`، `P0_PAGE_PK`، ثم حفظ الشبكة.
- التحققات: REG_DT (إلزامي + هجري)، OWNER_TYPE، OWN_PROVE، الوكيل، COLL_ORDR_DT، ووجود أمر القبض في COLL_ORDERS. وفي الشبكة: الإلزامية، وصيغة رقم الحاوية، ونوع الحاوية.
- DAs: `OWNER_TYPE WHEN-LIST-CHANGED` / `OWNER_TYPE LOCK`، و`OWN_PROVE WHEN-LIST-CHANGED` / `OWN_PROVE LOCK`. القفل بالكلاس `apex_disabled` وليس Disable.
- لا وظائف في القائمة الجانبية، لأن `EXEC_FUNS` و`ADJ_FUNS` فارغتان (NULL).

## 4. الانحرافات D1..D10
| # | Forms | APEX | الحالة |
|---|---|---|---|
| D1 | يُستعلَم عن كل التسجيلات عند الدخول، والتنقل بالأسهم | صفحة البحث 652001 | مُطبَّق |
| D2 | `KEY-NEXT-ITEM` في OWNER_TYPE ينقل المؤشر إلى الوكيل أو المستورد | لا يوجد (تنقل فقط) | مُطبَّق |
| D3 | PORT_CD للاستعلام فقط = منفذ المستخدم دائماً | كما هو (للقراءة فقط) | يحتاج قراراً لمستخدم المنفذ 99 |
| D4 | WHEN-NEW-FORM-INSTANCE يعطّل HQ_IMPR_NBR دائماً، حتى لسجل مستورد مستعلَم عنه. وتبقى حقول COLL_* مفعّلة عند الاستعلام عن سجل بإثبات 4 | القفل حسب القيمة عند تحميل الصفحة وعند التغيير | مُطبَّق (تحسين) |
| D5 | HQ_IMPR_NBR يقبل الكتابة دون أي تحقق | الاختيار من القائمة فقط | مُطبَّق |
| D6 | ترقيم REG_NBR بـ MAX+1 لكل المنافذ، وبداية السنة المالية تُحسب من تاريخ اليوم، والمقارنة نصية 'YYYY-MM-MI' | كما هو (SUGGESTION) | يحتاج قراراً |
| D7 | حذف تسجيل له حاويات: لا يوجد CGRI، فتظهر رسالة ORA-02292 كما هي | كما هو | يحتاج قراراً |
| D8 | COLL_ORDR_CTGRY لا يُمسح عند الإثبات 4، فيعمل فحص أمر القبض ويرفض الحفظ | كما هو | يحتاج قراراً |
| D9 | فحص `CGUV$CHK_CRG_PK` في REG_DT (لا يتطابق أبداً لأن REG_NBR فارغ قبل PRE-INSERT) | محذوف، والرسالة CRG_PK تغطي التكرار | مُطبَّق |
| D10 | فحص الوكيل ورقم الحاوية ونوعها يتم عند مغادرة الحقل | عند الحفظ | مُطبَّق |

## 5. الصلاحيات المطلوبة (LIB_APX_USR)
- SELECT: SD_PORTS, SHPG_AGNTS, SINGLE_IMPORTERS, CNTNR_TYPES, COLL_ORDERS, CG_REF_CODES
- DML: CNTNR_REGS, CNTNR_REG_DETAILS
- EXECUTE: REVENUE, FORMS_APX

## 6. الإعداد الإداري
- يجب أن تحتوي CG_REF_CODES على النطاقات CNTNR_OWNER_TYPE وCNTNR_OWN_PROVE وCOLL_ORDR_CTGRY.
- رابط القائمة يمرّر `SYSOBJ_ID=8722`. لا صفوف Page Functions.
