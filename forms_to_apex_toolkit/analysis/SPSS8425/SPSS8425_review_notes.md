# مراجعة تحويل SPSS8425 — تقرير البوالص المتروكة و المسددة بطريقة محددة (2026-12-15)

## ما تم تحويله
- الشاشة: SPSS8425.fmb (شاشة معاملات تقرير، SC_SYSTEM_OBJECTS 4154) → صفحة 8425 في التطبيق 203530 (SPSS)، مولّدة بـ `scripts/gen_apex_spss8425.py` (نسخة من `gen_apex_spss8414.py`).
- التقرير: SPSS8425.rdf → حزمة ARD `SPSS8425_ARD` (مدخل جديد في `scripts/gen_ard_spss_reports.py`، باقي الـ ARD اتولّدت تاني ومتطابقة بايت بايت).
- حزمة الشاشة: `plsql/SPSS8425/spss8425_spec.sql` / `spss8425_body.sql` الإصدار 001.
- LOV_APX: بدون تغيير (Popup LOV الجمرك = LOV_SD_PORTS المشتركة، طريقة السداد قائمة ثابتة).
- تاريخ الصفحة: 15-12-2026 21:23.

## عناصر الصفحة
| عنصر Forms | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT (REP_LOV_SD_PORTS) | Popup LOV `P8425_P_PORT_CD` + Additional Output → `P8425_P_PORT_NAME`؛ مخفي خارج الإدارة العامة (DA PORT HIDE) |
| P_PORT_NAME | `P8425_P_PORT_NAME` |
| P_ACTN_CD (List 4/5/6/12، افتراضي 4، إجباري) | Select List ثابتة `P8425_P_ACTN_CD` |
| START_DT / END_DT (هجري + VALID_HIJ_DATE) | نص هجري + DA `FORMS_APX.HIJRI_DATE_ERROR` |
| KEY-F4 / KEY-F5 (PRINT_CHECK_VAL / CHECK_VAL) | زر PRINT في صفحة 0 → DA REPORT_PRINT → `SPSS8425.PRINT_CHECK_VAL` يرجّع رابط ardpdf |

## ربط معاملات التقرير (P_PARAMETERn)
| n | معامل RDF | المصدر |
|---|---|---|
| 1 | P_CURR_PORT_CD2 | الجمرك المختار (أو جمرك المستخدم خارج الإدارة العامة) — فلتر VB.PORT_CD |
| 2 | P_ACTN_CD | طريقة السداد (نص، بدون TO_NUMBER) |
| 3 / 4 | START_DT / END_DT | ميلادي YYYY-MM-DD (HIJDATE_DB.TO_GREG) |
| 5 / 6 | HIJ_START_DT / HIJ_END_DT | هجري YYYY-MM-MI (V_TIT) |
| 7 | P_CURR_PORT_CD | جمرك المستخدم (اسم الجمرك في الهيدر، 99 = فاضي) |
| 8 / 9 | P_MODULE_NAME / P_REPORT_NO | عنوان التقرير / رقمه |

## الكويري
- CG$Q_BL_ACTNS منقول بالحرف (SELECT DISTINCT، نفس الـ FROM / WHERE: رحلات النقل STL/STM/STI + VSSL_BLS حالة 23 نوع 1 + SEA_BL_ACTNS)، مع ORDER BY بمفاتيح الجروبات (رحلة النقل → المانفيست → البوليصة) عشان الـ breaks.
- الجروبات: CG$G_G1 رحلة النقل، G_MFST_NBR المانفيست، CG$G_G2 البوالص (م البوليصة، الرقم الأصلي، المالك، رقم الوثيقة RPT_NBR، تاريخها RPT_DT، الوزن، تصنيف الشحنة، بلد / ميناء الشحن).
- عدّ السجلات قبل الطباعة (`bl_action_count`) بنفس الـ FROM / WHERE بتاع التقرير (من غير الـ outer joins) فمايطلعش PDF فاضي.

## فحص التكافؤ (forms_parity.py)
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE: هيدر f345 (P0_MODULE_NAME والتاريخ من الـ shell).
- P_LOV_PORT: اتحوّل Popup LOV على P_PORT_CD.
- TOOLBAR.ITEM303..307: شريط Forms → أزرار صفحة 0 (PRINT / CLEAR / BACK فقط لصفحة التقرير).
- فرق الـ labels بس النقطتين (:) في آخر النص.

## اختلافات عن Forms
- لا يوجد زر طباعة شاشة / طابعة منفصل: KEY-F4 و KEY-F5 نفس الكود → زر PRINT واحد.
- WHEN-WINDOW-ACTIVATED / PRE-FORM / ZATCA_LOGOS / PU V_MFST_TYPE (مش مستدعى) مش متحولين — shell f345.

## قرارات معلّقة
- **D1 – زر واحد للطباعة:** CHECK_VAL (شاشة) و PRINT_CHECK_VAL (طابعة) نفس الكود → PRINT واحد يفتح PDF. للتأكيد.
- **D2 – الجمرك الثابت 30:** في الفورم لو P_PORT_CD فاضي (دايماً خارج الإدارة العامة لأنه مخفي ومفيش WHEN-CREATE-RECORD بيملاه) بيتستخدم `P_CURR_PORT_CD2` = 30 في العدّ والتقرير. في APEX: جمرك المستخدم خارج الإدارة العامة، وإجباري في الإدارة العامة (زي 8423/8424). **محتاج قرار.**
- **D3 – عدّ السجلات:** الفورم بيعدّ على STI × VB × SBA بس، والتقرير بيربط inner join مع STM/STL/SD_PORTS/VSSL_MFSTS/SHIPS/SHPG_AGNTS/FORIEGN_PORTS/COUNTRIES؛ هنا العدّ بشروط التقرير. للتأكيد.
- **D4 – نهاية الفترة:** ACTN_DT BETWEEN تاريخين ميلادي من غير وقت زي الـ RDF، فلو ACTN_DT فيه وقت آخر يوم بيتشال (زي 8414 D5). للتأكيد.
- **D5 – أعمدة البوليصة:** الـ labels في الـ RDF (B_BL_TOT_ITEMS = "تاريخها"، B_BL_CNTNRS_QTY = "رقم الوثيقة") والحقول في الـ layout RPT_NBR / RPT_DT مش عدد الأصناف / الحاويات؛ اتبعت الحقول. للتأكيد.
- **D6 – عنوان الشاشة:** P_MODULE_NAME في الـ XML نص SPSS8422 ("تقرير بوالص تخص وكيل الشحن / مالك على رحلة")؛ العنوان الافتراضي هنا من SC_SYSTEM_OBJECTS 4154 "تقرير البوالص المتروكة و المسددة بطريقة محددة" (وفي النهاية بيجي من MODULE NAME). module_id 2816 في الـ XML مشترك مع 8411/8421-8424. **محتاج قرار.**
- **D7 – حالة البوليصة 23 و "المتروكة":** العنوان بيقول "المتروكة" لكن الكويري ثابت على BL_STA_CD = 23 (بوالص النقل) وطريقة سداد 12 ترانزيت؛ اتساب زي الـ RDF. للتأكيد.

## ترتيب التثبيت
1. `plsql/SPSS8425/SPSS8425_ARD_spec.sql` ثم `SPSS8425_ARD_body.sql`
2. `plsql/SPSS8425/spss8425_spec.sql` ثم `spss8425_body.sql` (synonym + grants في آخر الـ spec؛ grants SELECT على جداول SHPMTS_TRNFR_*)
3. استيراد `apex/f203530_full.sql`
