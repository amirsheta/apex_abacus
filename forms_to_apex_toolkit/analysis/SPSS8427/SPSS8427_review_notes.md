# مراجعة تحويل SPSS8427 — تقرير مفتحات الميناء الجاف خلال فترة (2026-12-15)

## ما تم تحويله
- الشاشة: SPSS8427.fmb (شاشة معاملات تقرير، SC_SYSTEM_OBJECTS 4708) → صفحة 8427 في التطبيق 203530 (SPSS)، مولّدة بـ `scripts/gen_apex_spss8427.py` (نسخة من `gen_apex_spss8426.py` + قائمة P_STA_CD الستة من `gen_apex_spss8423.py` + قائمة نوع الإرسالية المشتركة).
- التقرير: SPSS8427.rdf → حزمة ARD `SPSS8427_ARD` (مدخل جديد في `scripts/gen_ard_spss_reports.py`؛ باقي الـ ARD اتولّدت تاني ومتطابقة بايت بايت).
- حزمة الشاشة: `plsql/SPSS8427/spss8427_spec.sql` / `spss8427_body.sql` الإصدار 001.
- LOV_APX: بدون تغيير (Popup LOV الجمرك = `LOV_SD_PORTS`، نوع الإرسالية = `LOV_SHPMT_TYPE` المشتركة من SPSS2120، `LOV_APX.REFERENCE_CODES('SHPMT_TYPE')`، مش مربوطة بعنصر صفحة).
- تاريخ الصفحة: 15-12-2026 21:34.

## عناصر الصفحة
| عنصر Forms | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT (REP_LOV_SD_PORTS) | Popup LOV `P8427_P_PORT_CD` + Additional Output → `P8427_P_PORT_NAME`؛ مخفي خارج الإدارة العامة (DA PORT HIDE) |
| P_PORT_NAME | `P8427_P_PORT_NAME` |
| P_STA_CD (List، إجباري، افتراضي 1) | Select List ثابت `P8427_P_STA_CD` بنفس ترتيب الفورم 1/4/5/6/2/3 |
| START_DT / END_DT (هجري + VALID_HIJ_DATE، إجباري في CHECK_VAL) | نص هجري + DA `FORMS_APX.HIJRI_DATE_ERROR` |
| LIST_SHPMT (populate_list_with_query CG_REF_CODES SHPMT_TYPE) | Select List `P8427_LIST_SHPMT` على `LOV_SHPMT_TYPE`، فاضي = الكل |
| KEY-F4 / KEY-F5 (PRINT_CHECK_VAL / CHECK_VAL) | زر PRINT في صفحة 0 → DA REPORT_PRINT → `SPSS8427.PRINT_CHECK_VAL` يرجّع رابط ardpdf |

## ربط معاملات التقرير (P_PARAMETERn)
| n | معامل RDF | المصدر |
|---|---|---|
| 1 | P_CURR_PORT_CD2 | الجمرك المختار (أو جمرك المستخدم خارج الإدارة العامة) — فلتر VB.PORT_CD وجمرك إذن التسليم في CF_CG$G_DET_G (نص) |
| 2 | P_STA_CD (بديل &P_STA_CD1 و &P_ADD_WHERE) | قائمة البوالص المطلوبة (نص) |
| 3 | P_LIST_SHPMT | نوع الإرسالية (نص، بدون TO_NUMBER) |
| 4 / 5 | START_DT / END_DT | هجري YYYY-MM-MI، بيتقارن نص مع TO_CHAR(VYG_UNLD_DT,'RRRR-MM-MI') زي الفورم |
| 6 | P_CURR_PORT_CD | جمرك المستخدم (اسم الجمرك في الهيدر، STATS_DCLTNS) |
| 7 / 8 | P_MODULE_NAME / P_REPORT_NO | عنوان التقرير / رقمه |

## الكويري
- CG$Q_DLVRD_ITEMS منقول بنفس الـ FROM / WHERE، والـ lexicals `&P_STA_CD1` / `&P_ADD_WHERE` اتحوّلوا شروط bind على P_STA_CD (1: 0,1,21,24 / 2: 2,22 / 3: الكل / 4: 0,1,21 / 5 و6: 24 + EXISTS إذن تسليم بدون بيان / ببيان حالته مش 9).
- شرط الفترة: في الـ RDF format trigger R_1 بيخفي السطر؛ هنا في الـ WHERE.
- الترتيب: ORDER BY STL_VYG_UNLD_DT, ITEM_SEQ2 زي الـ RDF. الطباعة سطر لكل صنف (18 عمود بترتيب الـ layout من اليمين): رقم الحاوية (ITEM_MARK لما MARK_REQ = 1)، نوع البضاعة، عدد الطرود، الوزن، المالك، رقم البوليصة، مانفيست القطار، تاريخه، مسلسل البوليصة، رحلة القطار، تاريخها، تاريخ التفريغ، الوكيل، إذن التسليم، تاريخه، حالة البيان، رقم البيان، تاريخه.
- CF_CG$G_DET_G (إذن التسليم / البيان لما BL_STA_CD في 22 أو 24، والفرع ELSE بيجيب بيان الإحصاء STATS_DCLTNS) منقول جوه اللوب بنفس EXCEPTION WHEN OTHERS.
- العنوان: P_MODULE_NAME + V_TIT (من تاريخ .. الى تاريخ) + CF_1 (البوالص المطلوبة) + CF_2 (نوع الإرسالية)، وفي الآخر بلوك التوقيعات (أمين مستودع المتروكات / رئيس قسم المانفيست / رئيس لجنة الجرد / مدير عام + V_PORT_MANAGER_NAME).
- عدّ السجلات قبل الطباعة (`item_count`) بنفس FROM / WHERE وشرط الحالة والفترة والجمرك ونوع الإرسالية بتوع التقرير (من غير الـ outer joins)، فمايطلعش PDF فاضي.

## الفروق عن Forms
- KEY-F5 (شاشة) و KEY-F4 (طابعة) زر واحد PRINT بيفتح PDF (D1).
- الجمرك: الفورم بيعدّ على VB.PORT_CD BETWEEN 1 AND 100 والـ RDF شرط الجمرك متعلّق، وCF_CG$G_DET_G بيدوّر إذن التسليم بـ P_CURR_PORT_CD2 (30 ثابت لو فاضي). هنا VB.PORT_CD = الجمرك المختار في العدّ والتقرير، وإجباري في الإدارة العامة (D2).
- عدّ الفورم للحالات 4 / 5 / 6 كان بيقع في فرع ELSE (كل الحالات من غير EXISTS)؛ هنا العدّ بنفس شرط التقرير (D3).
- CF_2 في الـ RDF ثابت 1..9 ومش متطابق مع أكواد CG_REF_CODES SHPMT_TYPE اللي في القائمة؛ هنا الوصف من CG_REF_CODES (D4).
- رسالة الفترة الفاضية 'يجب إدخال الفترة' ورسالة 'لا يوجد سجلات تحقق المطلوب' زي الفورم (MESSAGE مش MSGGETTEXT).

## فحص التطابق (forms_parity.py) — البنود الباقية
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE: هيدر f345 (العنوان من MODULE NAME، التاريخ في الشل).
- P_LOV_PORT: بقى Popup LOV على P8427_P_PORT_CD.
- TOOLBAR.ITEM303..307: شريط أدوات صفحة 0 (PRINT / CLEAR / BACK فقط لصفحة التقرير).
- فروق الـ labels (النقطتين ":" في آخر الـ prompt) مقصودة.

## قرارات معلّقة
- **D1 – زر واحد للطباعة:** KEY-F5 / KEY-F4 = PRINT واحد بيفتح PDF. للتأكيد.
- **D2 – الجمرك:** VB.PORT_CD = الجمرك المختار (جمرك المستخدم خارج الإدارة العامة، إجباري في الإدارة العامة) بدل BETWEEN 1 AND 100 / بدون شرط / 30 الثابت. محتاج قرار.
- **D3 – العدّ قبل الطباعة:** بنفس شرط التقرير لكل الحالات (الفورم كان بيعدّ 4/5/6 زي 3). للتأكيد.
- **D4 – نص نوع الإرسالية في العنوان:** من CG_REF_CODES بدل ثوابت CF_2 المزاحة. للتأكيد.
- **D5 – بيان الإحصاء بجمرك المستخدم:** فرع STATS_DCLTNS بيستخدم P_CURR_PORT_CD (99 في الإدارة العامة فمش هيلاقي) زي الـ RDF. للتأكيد.
- **D6 – العنوان:** P_MODULE_NAME في الـ XML "تقرير مختصر عن البوالص المفتحات بالجمرك" منسوخ من SPSS8415/8416؛ اتاخد عنوان SC_SYSTEM_OBJECTS 4708 "تقرير مفتحات الميناء الجاف خلال فترة". module_id 2816 مشترك مع باقي 84xx. محتاج قرار.

## ترتيب التثبيت
1. `plsql/SPSS8427/SPSS8427_ARD_spec.sql` ثم `SPSS8427_ARD_body.sql`.
2. `plsql/SPSS8427/spss8427_spec.sql` ثم `spss8427_body.sql` (synonym + grants في آخر الـ spec).
3. استيراد `apex/f203530_full.sql`.
