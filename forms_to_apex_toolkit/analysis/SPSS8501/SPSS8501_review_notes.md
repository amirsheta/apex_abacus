# مراجعة تحويل SPSS8501 — تقرير البوالص المفتحة على مانفيستات الصادر خلال فترة إبحار (2026-12-15)

## ما تم تحويله
| العنصر | الملف |
|---|---|
| صفحة 8501 (هيدر + منطقة «معاملات التقرير») | `scripts/gen_apex_spss8501.py` → `apex/SPSS8501/f345_spss8501.sql` (مستنسخ من 8412 + فترة 8414) |
| حزمة الشاشة SPSS8501 إصدار 001 | `plsql/SPSS8501/spss8501_spec.sql`, `spss8501_body.sql` |
| التقرير SPSS8501_ARD (ثمانية معاملات) | مدخل SPSS8501 في `scripts/gen_ard_spss_reports.py` → `plsql/SPSS8501/SPSS8501_ARD_*.sql` |
| التطبيق الكامل | `apex/f203530_full.sql` — تاريخ آخر تحديث للصفحة 8501 هو **15-12-2026 21:40** |

LOV جديد خاص بالصفحة: `SPSS8501_MANIFESTS` (على `LOV_APX.LOV_MANIFEST_NUMBERS` الموجود، مربوط بـ `P8501_P_PORT_CD` و `P8501_P_MFST_TYPE` = 2). لا إصدار جديد من LOV_APX أو FORMS_APX. LOV مشترك معاد استخدامه: `LOV_SD_PORTS`.

## مقابلة عناصر الشاشة
| Forms | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT (REP_LOV_SD_PORTS) | Popup LOV `P8501_P_PORT_CD`، الاسم Additional Output إلى `P8501_P_PORT_NAME`؛ يظهر في الإدارة العامة فقط (DA «PORT HIDE») |
| P_STA_CD (1..4، القيمة الابتدائية 1) | Select List ثابت `P8501_P_STA_CD` |
| START_DT / END_DT (Datetime10 هجري) | حقلا تاريخ هجري `P8501_START_DT` / `P8501_END_DT` مع فحص `HIJRI_DATE_ERROR` عند التغيير |
| P_MFST_NBR + LOV_MFST_NBR (LOV_VSSL_MFSTS، النوع 2) | Popup LOV `P8501_P_MFST_NBR`، وتاريخ المانفيست Additional Output إلى `P8501_P_MFST_DT` |
| KEY-F4/F5 → CHECK_VAL / PRINT_CHECK_VAL | زر PRINT في الصفحة 0 → DA REPORT_PRINT → `SPSS8501.PRINT_CHECK_VAL` → رابط ardpdf في تبويب جديد |

## المعاملات والكويري
| معامل Forms | ARD |
|---|---|
| P_CURR_PORT_CD (NVL(P_PORT_CD, P_CURR_PORT_CD)) | P_PARAMETER1 |
| P_STA_CD + الـ lexical &P_ADD_WHERE | P_PARAMETER2؛ فروع bind على P_STA_CD |
| START_DT / END_DT | P_PARAMETER3 / 4 نص هجري `YYYY-MM-MI` |
| P_MFST_NBR / P_MFST_DT + الـ lexical &P_MFST_QRY | P_PARAMETER5 / 6 (شرط اختياري بـ bind) |
| P_MODULE_NAME / P_REPORT_NO | P_PARAMETER7 / 8 |

- كويري Q_1 نُقل كما هو (VSSL_MFSTS نوع 2، BL_STA_CD = 1، DPTR_DT بين التاريخين)، والمجموعات: المانفيست ← البوليصة ← الأصناف.
- CF_CG$G_DET_G (رقم البيان / رخصة المخلص / الحالة / التاريخ) يُنفذ داخل الحلقة بنفس الـ SELECT و EXCEPTION WHEN OTHERS.
- العدّ قبل الطباعة (`bl_count`) = فروع CHECK_VAL الثمانية في استعلام واحد، بنفس شروط التقرير.
- رسائل Forms كما هي: «يجب إدخال الفترة»، «يجب إدخال تاريخ المانفيست»، «يجب إدخال رقم المانفيست»، «لا يوجد سجلات تحقق المطلوب».

## فحص التطابق (forms_parity.py SPSS8501)
19 عنصرًا ظاهرًا، 9 تحتاج شرحًا، ولا يوجد عنصر ناقص فعليًا:
- `TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE`: الهيدر العام للتطبيق (P0_MODULE_NAME والتاريخ).
- `P_LOV_PORT` و `LOV_MFST_NBR`: صارا Popup LOV على `P8501_P_PORT_CD` و `P8501_P_MFST_NBR`.
- `TOOLBAR.ITEM303..307`: أزرار الصفحة 0 (PRINT, CLEAR, BACK فقط لصفحات التقارير).
- فروق التسميات: حذف «:» فقط.

## الفحوص
- المولّد: `problems: none`.
- build_full_app.py: نجح؛ التحذيرات الظاهرة تخص صفحات أخرى (2110, 2410, 3130, 3140, 4120) وموجودة من قبل.

## قرارات معلّقة
- **D1** (للتأكيد): CHECK_VAL (شاشة) و PRINT_CHECK_VAL (طابعة) نفس الكود، صارا زر PRINT واحدًا (PDF).
- **D2** (للتأكيد): العدّ في الحزمة يجمع الفروع الثمانية في استعلام واحد بنفس شروط الـ RDF؛ النتيجة مطابقة لـ Forms.
- **D3** (للتأكيد): شرط تاريخ المانفيست يُطبَّق فقط عند وجود الرقم (كما `P_MFST_QRY` في Forms)، والشاشة ترفض أحدهما بدون الآخر.
- **D4** (للتأكيد): في الإدارة العامة Forms كان يعدّ بالجمرك 99 عند ترك الجمرك فارغًا (لا سجلات)؛ هنا الجمرك مطلوب برسالة «يجب اختيار الجمرك».
- **D5** (للتأكيد): رقم المانفيست يتكرر كل سنة، فهو Popup LOV بدون إدخال يدوي، والتاريخ يأتي من القائمة.
- **D6** (للتأكيد): الـ RDF مرتب بـ ITEM_SEQ فقط؛ هنا المانفيست ثم البوليصة ثم الصنف حتى تعمل الفواصل.
- **D7** (يحتاج قرار): P_MODULE_NAME في XML منسوخ من SPSS8150 («تقرير بوالص تخص وكيل الشحن / مالك على رحلة»، الموديول 2816 مشترك)؛ العنوان الافتراضي في الصفحة «تقرير البوالص المفتحة على مانفيستات الصادر خلال فترة إبحار» إلى أن يُسجَّل الموديول الصحيح.
- **D8** (للتأكيد): تسميات الـ RDF «بلد التفريغ / ميناء التفريغ» أبقيت كما هي رغم أن البيانات من FORIEGN_PORTS (ميناء الشحن الأجنبي) — منطقي لمانفيست صادر.
- **D9** (للتأكيد): مجموعة G_OWNER_NBR في الـ RDF تحتوي ITEM_GDS_DESC؛ هنا وصف الصنف عمود في جدول الأصناف والفاصل على البوليصة فقط.
- **D10** (للتأكيد): بيانات البيان تُقرأ بجمرك التقرير (`DECLARATIONS.PORT_CD = P_CURR_PORT_CD`) كما في الـ RDF.
