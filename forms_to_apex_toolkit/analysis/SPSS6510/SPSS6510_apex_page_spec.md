# SPSS6510 — مواصفة صفحة APEX (تصريح خروج حاويات فارغة)

- النموذج: `forms/SPSS/SPSS6510_fmb.xml` (الملخّص `work/SPSS6510/digest.txt`)، الوحدة 8676، إصدار Forms 3 (`SET_VERSION`، 13-10-2022).
- التطبيق 203530، الصفحة **6510** وصفحة البحث **651001**.
- المولّد `scripts/gen_apex_spss6510.py`، والحزمة `SPSS6510` بإصدار 001، و`LOV_APX` بإصدار 031 (النسخة السابقة في `rollback/LOV_APX/v030/`).
- تاريخ التحويل 2026-12-08.

## 1. الكتل
| Forms | APEX |
|---|---|
| EXIT_CNTNR_PERMITS (سجل واحد، i/u/d) | Form region `EXIT_CNTNR_PERMITS` (ROWID = `P0_PAGE_PK`) |
| EXIT_CNTNR_DETAILS (9 صفوف، i/u/d) | IG قابل للتعديل `EXIT_CNTNR_DETAILS`، حفظ عبر `SPSS6510.EXIT_CNTNR_DETAILS_SAVE_ROW`، يظهر بعد حفظ التصريح |
| الاستعلام عند الدخول (QRY_ON_ENTRY) | صفحة البحث 651001 (كل التصاريح + نص بحث) |

## 2. القوائم (LOVs)
| العنصر | LOV | ملاحظات |
|---|---|---|
| PORT_CD | LOV_SD_PORTS (مُعاد) | Additional Output: PORT_NAME |
| SHPG_AGNT_NBR | LOV_SHPG_AGNTS (مُعاد) | Additional Output: AGNT_ARBC_NAME |
| MFST_TYPE | LOV_MFST_TYPES (مُعاد) | قائمة منسدلة، القيمة الافتراضية 2 |
| MFST_NBR | **SPSS6510_MANIFEST_NUMBERS** → `LOV_MANIFEST_NUMBERS` | مخرجات MFST_DT / VSSL_ARBC_NAME / DPTR_DT (عمود DPTR_DT جديد في 031) |
| BL_SEQ | **SPSS6510_MANIFEST_BLS** → `LOV_MANIFEST_BLS` | `P_AGENT_ITEM` جديد في 031 (`NVL(:P_SHPG_AGNT_NBR, …)`)، والمخرَج BL_SHPMT_GNRL_DESC |
| STA_CD | **LOV_EXIT_CNTNR_PERMIT_STATUS** → `REFERENCE_CODES` | عرض فقط |
| عمود CNTNR_TYPE_CD | LOV_CNTNR_TYPES (مُعاد) | المخرَج CNTNR_TYPE |
| عمود ENTRY_PORT_CD | LOV_SD_PORTS (مُعاد) | المخرَج ENTRY_PORT_NAME |

## 3. الوظائف (القائمة الجانبية)
| الرمز | الحالات المسموح فيها (ADJ_FUNS) | التنفيذ |
|---|---|---|
| CD_TRNFR2REVIEW | 3، 4 | STA_CD := 2 |
| CD_REJECT | 2 | STA_CD := 3 |
| CD_ACCEPT | 1، 2 | يتحقق أن عدد الحاويات = CNTNR_COUNTS، ثم BL_STA_CD := 42 وCNTNR_STA_CD := 1 وحركة الحاوية (إعداد CNTNR_MOVMENT_DM364)، ثم STA_CD := 4 |
| CD_CANCEL ACCEPTANCE | 4 | STA_CD := 2 |
| CD_PRINT | عند وجود رقم تصريح | تقرير SPSS6610 (`SPSS6610_ARD`) |

## 4. الانحرافات D1..D14
| # | Forms | APEX | الحالة |
|---|---|---|---|
| D1 | يُستعلَم عن كل التصاريح عند الدخول، والتنقل بين السجلات بالأسهم | صفحة البحث 651001 | مُطبَّق |
| D2 | قائمة CGFK على PORT_CD من VSSL_MFSTS ترجع المنفذ + نوع المانفيست + رقمه + تاريخه | LOV_SD_PORTS؛ ومفاتيح المانفيست تأتي من Popup LOV المانفيست | مُطبَّق |
| D3 | اختيار البوليصة يكتب حاوياتها فوق صفوف الكتلة بدءاً من الصف الأول (قبل الحفظ) | العملية `BL_SEQ CONTAINERS` بعد الحفظ تضيف حاويات البوليصة غير الموجودة فقط، عند تغيّر BL_SEQ، وتعرض رسالة عدد الحاويات | يحتاج قراراً |
| D4 | STA_CD قائمة قابلة للتعديل | للعرض فقط، ولا تتغير إلا بالوظائف | مُطبَّق |
| D5 | ترقيم التصريح MAX+1 لكل المنافذ، ومقارنة التاريخ بنص 'YYYY-MM-MI' | كما هو (SUGGESTION) | يحتاج قراراً |
| D6 | يُكتب اسم نوع الحاوية ويُحوَّل إلى رمز | Popup LOV على الرمز، والاسم مخرَج | مُطبَّق |
| D7 | تحقق رقم الحاوية / ENTRY_DT / الوكيل عند مغادرة الحقل | تحقق عند الحفظ (تحقق المانفيست فقط عند التغيير) | مُطبَّق |
| D8 | CD_ACCEPT يعمل COMMIT بعد كل حركة حاوية | معاملة واحدة مع commit الصفحة | مُطبَّق |
| D9 | رمز الوظيفة `CD_CANCEL ACCEPTANCE` يحتوي مسافة | اسم حدث jQuery بمسافة = حدثان، فالـ DA غالباً لن يعمل | **يحتاج قراراً** |
| D10 | CALL_REP → التقرير SPSS6610 | `SPSS6610_ARD` (`plsql/SPSS6510/`)، التاريخ 'YYYY-MM-MI'، رقم التقرير `FORMS_APX.REPORT_NUMBER` (الحزمة 002) | تم 2026-12-10 |
| D11 | الإصدار 3 داخل PU SET_VERSION | `form_version.py` صار يتتبع الإجراء المستدعى، فتظهر 3 (وSPSS2150 تظهر 2) | تم 2026-12-10 |
| D12 | الكتلة قابلة للتعديل في كل الحالات (حتى بعد الاعتماد) | كما هو | يحتاج قراراً |
| D13 | ADJ_FUNS: الحالة 1 لا تسمح بـ CD_TRNFR2REVIEW (الاعتماد مباشرة) | كما هو | يحتاج قراراً |
| D14 | مسلسل الحاويات MAX على PERMIT_NBR/DT دون PORT_CD | كما هو | مُطبَّق |

## 5. الصلاحيات المطلوبة (LIB_APX_USR)
- SELECT: SD_PORTS, (التقرير أيضاً: EXIT_CNTNR_PERMITS / EXIT_CNTNR_DETAILS / VSSL_MFSTS / CG_REF_CODES) SHPG_AGNTS, VSSL_MFSTS, VSSL_BL_ITEMS, CNTNR_TYPES, CG_REF_CODES, SC_SYSTEM_OBJECTS, SC_PORT_SETTING
- DML: EXIT_CNTNR_PERMITS, EXIT_CNTNR_DETAILS
- SELECT, UPDATE: VSSL_BLS, VSSL_CNTNRS
- EXECUTE: REVENUE, GNRL, SEA_SHPMT, FORMS_APX

## 6. الإعداد الإداري
- صفوف Page Functions للوحدة 8676 موجودة مسبقاً (8677–8681).
- رابط القائمة يمرّر `SYSOBJ_ID=8676`.
