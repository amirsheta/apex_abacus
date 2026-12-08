# SPSS6100 — مواصفة صفحة APEX (صيانة البوالص المفتحة والمتروكة)

التاريخ 2026-12-08 · التطبيق 203530 · الصفحات 6100 و610001 (البحث) · الحزمة SPSS6100 001 · LOV_APX 029 · المولّد `scripts/gen_apex_spss6100.py`

## 2. التخطيط
| المنطقة | النوع | المصدر |
|---|---|---|
| الهيدر | Static (hero) | TITLE |
| VSSL_MFSTS | Form region للجلب فقط (key ROWID = P0_PAGE_PK)، MFST_TYPE = 1 | VSSL_MFSTS |
| التفاصيل | Region Display Selector (Show All، Tabs Container) | 3 كتل تفصيلية، بدون tab canvas |
| VSSL_BLS | IG قابل للتعديل (u)، INCLUDE_FLAG فقط، الحفظ عبر SPSS6100.VSSL_BLS_SAVE_ROW إلى collection | VSSL_BLS |
| SEA_BL_ACTNS | Static region (إجراء جديد)، تظهر للنطاقات 1-5 | SEA_BL_ACTNS |
| SEA_BL_ACTN_RPTS | Static region (المحضر) | SEA_BL_ACTN_RPTS |
| 610001 SPSS6100_SEARCH | صفحة بحث modal (LOV_VSSL_MFSTS): مانفيستات الوارد لجمرك المستخدم، بحث نصي اختياري، بدون ترتيب | LOV_VSSL_MFSTS |
| SEA_BL_ACTNS_HISTORY | IG للقراءة فقط: إجراءات بوالص المانفيست | SEA_BL_ACTNS |

## 3. الحفظ والوظائف
- SAVE مع نوع إجراء: SAVE_ACTION ← التحققات، ثم إدخال المحضر (رقم GNRL SEA_BL_RPT_SEQ، ACTIVITY 18-6-1)، ثم إجراء لكل بوليصة مختارة مع الحالة الجديدة وACTIVITY 18-4-n.
- الوظائف: CD30_BL_CHK_ALL (اختيار الكل)، TRNFR_TO_LEFT (إجراءات بحالة 2)، CONFIRM_TRNFR_TO_LEFT (متروكة + LFT_BILLS)، CD5/CD10/CD20 ← الحوارات 9007/9009/9010 للبوليصة المحددة في الجدول.
- قوائم LOV جديدة: SPSS6100_MANIFEST_NUMBERS، SPSS6100_ACTION_TYPES (LOV_APX.LOV_SEA_ACTION_TYPES)، SPSS6100_REPORT_TYPES (LOV_APX.LOV_SEA_REPORT_TYPES)، LOV_LEFT_MAINT_DOMAIN.

## 13. الانحرافات D1..D10 (معلقة لقرار المستخدم)
| # | Forms | APEX | السبب |
|---|---|---|---|
| D1 | LOV_VSSL_MFSTS (KEY-LISTVAL) | صفحة البحث 610001 (زر SEARCH) + Popup LOV على رقم المانفيست والتاريخ كمخرج إضافي | مغلق 2026-12-08: أضيفت صفحة البحث |
| D2 | المعاملات P_MFST_PORT_CD/NBR/DT | عناصر التطبيق P_MFST_* (يضبطها SPSS2110 003)، تُقرأ فقط ما دام P0_PAGE_PK فارغاً | لا يوجد مستدعٍ محوَّل غيره |
| D3 | INCLUDE_FLAG عنصر غير قاعدي في سجلات الكتلة | قائمة نعم/لا (LOV_YES_NO: 1/2) + APEX collection SPSS6100_SELECTED_BLS | الاختيار لازم بين الطلبات |
| D4 | المؤقتات SAVE_TIMER / DSP_TIMER / QUERY_BLS_TIMER | إرسال الصفحة مرة واحدة (SAVE / BLS_DOMAIN) | لا مؤقتات في APEX |
| D5 | حذف إجراء (POST-DELETE للنطاقين 10 و11 يعيد البوليصة مفتحة)، تعديل أو حذف محضر محفوظ | غير محوَّل؛ الجدول للقراءة فقط | يحتاج قراراً |
| D6 | REF_NBR: النص والإلزام يتغيران حسب نوع الإجراء | تسمية ثابتة؛ REF_DT إلزامي مع REF_NBR | لا تغيير للتسميات أثناء التشغيل |
| D7 | TRNFR_TO_LEFT يحفظ المحضر قبل التحويل (COMMIT_FORM) | ينفّذ الإجراءات المعلقة فقط، دون محضر | يحتاج قراراً |
| D8 | VALIDATE_RPT: HAWKMA ينفّذ COMMIT قبل رفض الإجراء | تُلغى الإضافات مع الرفض (rollback) | لا COMMIT داخل الحزمة |
| D9 | SEA_BL_ACTNS تعرض إجراءات البوليصة الحالية؛ LOV_SEA_BL_ACTNS (CD15) | الجدول يعرض إجراءات كل بوالص المانفيست؛ CD15 يحيل إليه | الحوار غير محوَّل |
| D10 | SUSP_GOV_FLAG / BILL_TYPE (حوكمة) لكل سجل إجراء | غير معروضة؛ فحص الحوكمة يتم عند الحفظ لكل بوليصة | إجراء واحد لعدة بوالص |

## إعداد المسؤول
- صفوف SC_SYSTEM_OBJECTS للوظائف السبع لـ SPSS6100، وصلاحيات الفئتين 29 و34 (المسجّل ورئيس قسم المانفيست).
- منح LIB_APX_USR: SEA_BL_ACTNS، SEA_BL_ACTN_RPTS، LFT_BILLS، LFT_ITEMS، RET_REPS، CSTMS_INSTS، VHCL_TRANSACTIONS، HAWKMA، GNRL، ACTIVITY_DB، HIJDATE_DB (القائمة الكاملة في رأس spss6100_spec.sql).
