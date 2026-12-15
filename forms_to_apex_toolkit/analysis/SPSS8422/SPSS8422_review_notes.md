# مراجعة تحويل SPSS8422 — تقرير بوالص تخص وكيل الشحن / مالك على رحلة (2026-12-15)

## ما تم تحويله
| العنصر | الملف |
|---|---|
| صفحة 8422 (هيدر + منطقة «معاملات التقرير») | `scripts/gen_apex_spss8422.py` → `apex/SPSS8422/f345_spss8422.sql` (مستنسخ من 8411 بدون حالة البوليصة) |
| حزمة الشاشة SPSS8422 إصدار 001 | `plsql/SPSS8422/spss8422_spec.sql`, `spss8422_body.sql` |
| التقرير SPSS8422_ARD (خمسة معاملات) | مدخل SPSS8422 في `scripts/gen_ard_spss_reports.py` → `plsql/SPSS8422/SPSS8422_ARD_*.sql` |
| التطبيق الكامل | `apex/f203530_full.sql` — تاريخ آخر تحديث للصفحة 8422 هو **15-12-2026 21:04** |

لم يتغير LOV_APX ولا FORMS_APX. القوائم المستخدمة هي LOV_SD_PORTS وLOV_SHPG_AGNTS (مشتركة).

## ربط العناصر
| Forms | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT (REP_LOV_SD_PORTS) | Popup LOV `P8422_P_PORT_CD`، الاسم يأتي كـ Additional Output إلى `P8422_P_PORT_NAME`. يظهر في الإدارة العامة فقط (DA «PORT HIDE») |
| P_SHPG_AGNT_NBR + LOV_SPMT_AGNT (LOV_SHPG_AGNTS) | Popup LOV `P8422_P_SHPG_AGNT_NBR`، والاسم يأتي كـ Additional Output إلى `P8422_SHMNT_AGNT_NAME` |
| OWNER_NAME | Text Field `P8422_OWNER_NAME` (نص حر، انظر D3) |
| KEY-F4/F5 → CHECK_VAL / PRINT_CHECK_VAL | زر PRINT في الصفحة 0 → DA REPORT_PRINT → `SPSS8422.PRINT_CHECK_VAL` → رابط ardpdf |
| كتلة TITLE (SCREEN_NAME, SYSTEM_DATE, ...) | هيدر الصفحة وMODULE NAME (عمليات التطبيق) |
| أزرار TOOLBAR | PRINT / CLEAR / BACK في الصفحة 0 (نمط صفحات التقارير) |

## معاملات التقرير
| ARD | القيمة |
|---|---|
| P_PARAMETER1 = P_CURR_PORT_CD2 | قيمة NVL(P_PORT_CD، جمرك المستخدم) |
| P_PARAMETER2 = P_OWNER_NAME | `'%' \|\| اسم المالك \|\| '%'` كما في CHECK_VAL |
| P_PARAMETER3 = P_SHPG_AGNT_NBR | قيمة الـ LOV كنص (لا يُستخدم TO_NUMBER) |
| P_PARAMETER4 = P_MODULE_NAME | عنوان الهيدر |
| P_PARAMETER5 = P_REPORT_NO | SYS-رقم التقرير |

استعلام CG$Q_VSSL_BL_ITEMS منقول حرفيًا، بما فيه ربط خطابات التحويل STL/STM/STI والشرط الثابت `VB.MFST_TYPE = 1 AND VB.BL_STA_CD IN (0,1,21)`. التجميع: الرحلة / خطاب التحويل ← المانفيست ← البوليصة ← الأصناف. صيغ CF_* في التقرير ترجع 1 فقط، فلم تُنقل. أما BeforeReport (NLS_DATE_FORMAT) فلا حاجة له لأن التواريخ تُكتب بـ TO_CHAR (MI-MM-RRRR).

## الاختلافات عن Forms
1. استعلام العد في Forms لا يربط جداول خطابات التحويل، وهذا يعني أنه قد يجد سجلات ثم يفتح تقريرًا فارغًا. أُضيف ربط STI/STM/STL إلى العد في `bl_item_count` (اقتراح، انظر D2).
2. في الإدارة العامة كان Forms يستخدم P_CURR_PORT_CD = 99 إذا بقي الجمرك فارغًا، فلا تظهر سجلات. الصفحة الآن تطلب الجمرك.
3. بحث المالك عن طريق CALL_FORM LOV_BL_OWNERS لم يُنقل لأن الفورم لا يمرر معاملات المانفيست، فتبقى القائمة فارغة. المالك الآن نص حر.
4. ترتيب التقرير يبدأ بـ ORDER BY STL.VYG_UNLD_DT, VM.UNLD_DT كما في RDF، وأُضيفت بعده مفاتيح المجموعات حتى لا تتكرر الرؤوس.

## نتيجة الفحوصات
- المولّد بدون معاملات: problems none.
- `forms_parity.py SPSS8422`: النتيجة 17 عنصرًا، منها 6 تحتاج شرحًا. أزرار LOV صارت Popup LOV، وأزرار TOOLBAR في الصفحة 0، وحقول TITLE في الهيدر. اختلاف التسميات سببه حذف «:» فقط.
- `build_full_app.py`: لا تحذير ولا خطأ يخص 8422. التحذيرات الظاهرة تخص صفحات أخرى قديمة.

## قرارات معلّقة
- **D1**: CHECK_VAL (للشاشة) وPRINT_CHECK_VAL (للطابعة) صارا زر PRINT واحدًا يفتح PDF. هل هذا مقبول؟
- **D2**: هل نُبقي العد متوافقًا مع التقرير (ربط خطابات التحويل، وهو المطبق الآن) أم نعود إلى عد Forms الحرفي؟ كذلك التقرير لا يرشّح على رحلة محددة، فيطبع كل رحلات التحويل لهذه البوالص. هل هذا هو المطلوب؟
- **D3**: المالك نص حر بدل LOV_BL_OWNERS لأن قائمة Forms فارغة فعليًا. هل نحتاج Popup LOV بأسماء ملاك الجمرك؟
- **D4**: في الإدارة العامة صار الجمرك إجباريًا، بينما Forms كان يستخدم 99. هل هذا مقبول؟
- **D5**: معاملات LOV_SHPG_AGNTS (P_AGENT_TYPE 9 وP_AGENT_STATUS 2) أُخذت من LOV_SHPG_AGNTS المشتركة كما في 8411/8140. المطلوب تأكيدها.
- **D6**: رقم الوحدة P_MODULE_ID = 2816 والعنوان نفسهما في SPSS8411 وSPSS8421. ما رقم الوحدة الصحيح في SC_MODULES للشاشة 8422؟
- **D7**: الحالة 21 داخلة في `BL_STA_CD IN (0,1,21)` كما في RDF، بينما 8411 يستخدم (0,1). المطلوب التأكيد.
