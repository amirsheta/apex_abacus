# مراجعة تحويل SPSS8426 — تقرير المتروكات خلال فترة (2026-12-15)

## ما تم تحويله
- الشاشة: SPSS8426.fmb (شاشة معاملات تقرير، SC_SYSTEM_OBJECTS 4565) → صفحة 8426 في التطبيق 203530 (SPSS)، مولّدة بـ `scripts/gen_apex_spss8426.py` (نسخة من `gen_apex_spss8425.py` من غير قائمة طريقة السداد).
- التقرير: SPSS8426.rdf → حزمة ARD `SPSS8426_ARD` (مدخل جديد في `scripts/gen_ard_spss_reports.py`، باقي الـ ARD اتولّدت تاني ومتطابقة بايت بايت).
- حزمة الشاشة: `plsql/SPSS8426/spss8426_spec.sql` / `spss8426_body.sql` الإصدار 001.
- LOV_APX: بدون تغيير (Popup LOV الجمرك = LOV_SD_PORTS المشتركة).
- تاريخ الصفحة: 15-12-2026 21:27.

## عناصر الصفحة
| عنصر Forms | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT (REP_LOV_SD_PORTS) | Popup LOV `P8426_P_PORT_CD` + Additional Output → `P8426_P_PORT_NAME`؛ مخفي خارج الإدارة العامة (DA PORT HIDE) |
| P_PORT_NAME | `P8426_P_PORT_NAME` |
| START_DT / END_DT (هجري + VALID_HIJ_DATE، إجباري في CHECK_VAL) | نص هجري + DA `FORMS_APX.HIJRI_DATE_ERROR` |
| KEY-F4 / KEY-F5 (PRINT_CHECK_VAL / CHECK_VAL) | زر PRINT في صفحة 0 → DA REPORT_PRINT → `SPSS8426.PRINT_CHECK_VAL` يرجّع رابط ardpdf |

## ربط معاملات التقرير (P_PARAMETERn)
| n | معامل RDF | المصدر |
|---|---|---|
| 1 | P_CURR_PORT_CD2 | الجمرك المختار (أو جمرك المستخدم خارج الإدارة العامة) — فلتر VB.PORT_CD (نص، بدون TO_NUMBER) |
| 2 / 3 | START_DT / END_DT | ميلادي YYYY-MM-DD (HIJDATE_DB.TO_GREG) |
| 4 / 5 | HIJ_START_DT / HIJ_END_DT | هجري YYYY-MM-MI (V_TIT) |
| 6 | P_CURR_PORT_CD | جمرك المستخدم (اسم الجمرك في الهيدر، 99 = فاضي) |
| 7 / 8 | P_MODULE_NAME / P_REPORT_NO | عنوان التقرير / رقمه |

## الكويري
- CG$Q_BL_ACTNS منقول بالحرف (SELECT DISTINCT، رحلات النقل STL/STM/STI + VSSL_BLS نوع 1 حالة 22 + SEA_BL_ACTNS ACTN_CD IN (1,9) في الفترة)، مع ORDER BY بمفاتيح الجروبات عشان الـ breaks (الـ RDF من غير ORDER BY).
- الجروبات: CG$G_G1 رحلة النقل، G_MFST_NBR المانفيست، CG$G_G2 البوالص (م البوليصة، الرقم الأصلي، المالك، عدد الأصناف، عدد الحاويات، الوزن، تصنيف الشحنة، بلد / ميناء الشحن) — الـ labels من الـ RDF (cp1256).
- عدّ السجلات قبل الطباعة (`bl_action_count`) بنفس الـ FROM / WHERE بتاع التقرير (من غير الـ outer joins BL_OWNERS / CG_REF_CODES) فمايطلعش PDF فاضي.

## فحص التكافؤ (forms_parity.py)
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE: هيدر f345 (P0_MODULE_NAME والتاريخ من الـ shell).
- P_LOV_PORT: اتحوّل Popup LOV على P_PORT_CD.
- TOOLBAR.ITEM303..307: شريط Forms → أزرار صفحة 0 (PRINT / CLEAR / BACK فقط لصفحة التقرير).
- فرق label P_PORT_CD بس النقطتين (:) في آخر النص.

## اختلافات عن Forms
- KEY-F4 و KEY-F5 نفس الكود → زر PRINT واحد.
- WHEN-WINDOW-ACTIVATED / PRE-FORM / ZATCA_LOGOS مش متحولين — shell f345.
- الجمرك إجباري في الإدارة العامة بدل الجمرك الثابت 30 (D2).

## قرارات معلّقة
- **D1 – زر واحد للطباعة:** CHECK_VAL (شاشة) و PRINT_CHECK_VAL (طابعة) نفس الكود → PRINT واحد يفتح PDF. للتأكيد.
- **D2 – الجمرك الثابت 30:** في الفورم لو P_PORT_CD فاضي (دايماً خارج الإدارة العامة لأنه مخفي) بيتستخدم `P_CURR_PORT_CD2` = 30 في العدّ والتقرير. في APEX: جمرك المستخدم خارج الإدارة العامة، وإجباري في الإدارة العامة (زي 8423/8424/8425). **محتاج قرار.**
- **D3 – عدّ السجلات:** الفورم بيعدّ على STI × VB × SBA بس، والتقرير بيربط inner join مع STM/STL/SD_PORTS/VSSL_MFSTS/SHIPS/SHPG_AGNTS/FORIEGN_PORTS/COUNTRIES؛ هنا العدّ بشروط التقرير. للتأكيد.
- **D4 – نهاية الفترة:** ACTN_DT BETWEEN تاريخين ميلادي من غير وقت زي الـ RDF، فلو ACTN_DT فيه وقت آخر يوم بيتشال (زي 8414 / 8425). للتأكيد.
- **D5 – عنوان الشاشة:** P_MODULE_NAME في الـ XML "تقرير المتروكات خلال فترة" (خاص بالشاشة، مش منسوخ) واتاخد هو؛ SC_SYSTEM_OBJECTS 4565 بيقول "تقرير البوالص المحولة إلى المتروكات خلال فترة" (وفي النهاية العنوان بيجي من MODULE NAME). module_id 2816 في الـ XML مشترك مع 8411/8421-8425. للتأكيد.
- **D6 – معنى الإجراء 1 / 9 والحالة 22:** الكويري ثابت على ACTN_CD IN (1,9) و BL_STA_CD = 22 (المتروكات) من غير اختيار للمستخدم؛ اتساب زي الـ RDF. للتأكيد.

## ترتيب التثبيت
1. `plsql/SPSS8426/SPSS8426_ARD_spec.sql` ثم `SPSS8426_ARD_body.sql`
2. `plsql/SPSS8426/spss8426_spec.sql` ثم `spss8426_body.sql` (synonym + grants في آخر الـ spec؛ grants SELECT على جداول SHPMTS_TRNFR_*)
3. استيراد `apex/f203530_full.sql`
