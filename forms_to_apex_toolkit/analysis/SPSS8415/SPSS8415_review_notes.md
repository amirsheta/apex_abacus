# مراجعة تحويل SPSS8415 — تقرير مختصر عن البوالص المفتحات بالجمرك (2026-12-10)

## الملفات
- الصفحة: `apex/SPSS8415/f345_spss8415.sql` (صفحة 8415، المولّد `scripts/gen_apex_spss8415.py`) — مضافة في `apex/f203530_full.sql`.
- الباكدج: `plsql/SPSS8415/spss8415_spec.sql` / `spss8415_body.sql` (إصدار 001).
- التقرير: `plsql/SPSS8415/SPSS8415_ARD_spec.sql` / `SPSS8415_ARD_body.sql` (من `scripts/gen_ard_spss_reports.py`، 10 معاملات).
- LOV_APX إصدار 045: دالة جديدة `LOV_ALL_PORT_CONTRACTORS` (النسخة السابقة في `rollback/LOV_APX/v044/`).
- قوائم مشتركة جديدة: `SPSS8415_MANIFESTS` و `SPSS8415_PORT_CONTRACTORS`؛ مُعاد استخدامها: `LOV_SD_PORTS` و `LOV_SHPG_AGNTS`.
- FORMS_APX بدون تغيير.

## ما تم التحقق منه
- كل حقول CALLING_PARAMETERS موجودة بنفس ترتيب التنقل: الجمرك، البوالص المطلوبة (6 قيم بترتيب الفورم، الافتراضي 1)، الفترة، المانفيست، وكيل الشحن، شركة التفريغ.
- الفترة إجبارية برسالة الفورم «يجب إدخال الفترة»، والتاريخ الهجري يتفحص عند التغيير بـ `FORMS_APX.HIJRI_DATE_ERROR` (بدل `HIJDATE.VALID_HIJ_DATE`).
- الوكيل وشركة التفريغ Popup LOV والاسم Additional Output؛ الرمز الغلط يرجّع رسالة الفورم «رقم الوكيل خاطئ» / «رقم شركة التفريغ خاطئ».
- العدّ قبل الطباعة استعلام واحد (EXISTS) على شروط الـ RDF، ورسالته «لا يوجد سجلات تحقق المطلوب».
- الـ lexicals ‏`&P_STA_CD1` و `&P_ADD_WHERE` اتحولوا لشروط بـ binds داخل الـ ARD، والـ UNION ALL بتاع الـ RDF متساب بفرعيه.
- المعادلات `CF_CG$G_DET_G` و `CF_PORT_CNTRCTR_NM` (لكل صنف) و `CF_MAF_PORT_CNTRCTR_NM` و `CF_SHIP_CTRY_NM` (لكل مانفيست) و format trigger علامة الحاوية (`MARK_REQ = 1` ← `ITEM_MARK`) منفذة في الـ ARD.
- قيم القوائم فاضلة نص (TRIM بس، من غير TO_NUMBER).
- self-check المولّد: مفيش مشاكل؛ build_full_app: نجح، والتحذيرات الموجودة تخص صفحات قديمة (2110 / 2410 / 3130 / 3140 / 4120). تاريخ آخر تحديث في الفوتر: 10-12-2026 22:44.

## ملاحظات محتاجة قرار
1. **D3 — اختيار 5 «مفتحات لها إذن تسليم بدون بيان» مبيطلعش سطور:** فرع البوالص حالة 4 في الـ RDF فيه `SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (SELECT ... WHERE DCLTN_STA_CD = 9)`، والإذن اللي من غير بيان `DCLTN_ISN` بتاعه NULL فبيتشال. الفورم كان بيعدّ صح فيفتح تقرير فاضي. دلوقتي العدّ ماشي على الـ RDF، فالشاشة بتقول «لا يوجد سجلات». الحل المقترح: `NVL(DCLTN_ISN, -1) NOT IN (...)` في الـ ARD والعدّ. محتاج موافقتك.
2. **D11 — رقم الموديول:** `P_MODULE_ID` في الـ XML هو 2816، نفس 8140 / 8411 / 8412. العنوان بييجي من عملية MODULE NAME؛ محتاج تأكيد السجل في SC_SYSTEM_OBJECTS.

## ملاحظات للتأكيد
- D2: العدّ في الفورم كان على `STRG_LOC_CD NOT IN (3,5)` ومن غير الأصناف وشركة التفريغ؛ اتوحّد مع الـ RDF ‏(3، 4، 5) زي قرار SPSS8412.
- D1: `PRINT_CHECK_VAL` (طابعة) مكانش بيبعت شركة التفريغ؛ الصفحة ماشية على `CHECK_VAL` (عرض) وبتبعتها.
- D4: في الإدارة العامة الجمرك إجباري.
- D6: أزرار الوكيل / شركة التفريغ في الفورم كانت بتطلب اختيار الجمرك الأول في الإدارة العامة؛ القوائم نفسها مش مرتبطة بالجمرك فالشرط ده اتشال.
- D9: الترتيب هنا المانفيست ثم مسلسل البوليصة ثم الصنف (الـ RDF مرتّب BL_SEQ ثم تاريخ التفريغ ثم الصنف مع break على المانفيست).
- D10: صنف ليه أكتر من إذن تسليم بيظهر أكتر من مرة (join الفرع التاني) وخانات الإذن تبقى فاضية (TOO_MANY_ROWS داخل WHEN OTHERS)، زي الـ RDF.
- D12: قائمة شركة التفريغ = كل الشركات زي الفورم `LOV_PORT_CONTR`، مش القائمة المشتركة `LOV_PORT_CONTRACTORS` (المفلترة بالحالة 1 والجمرك).

## إعداد مطلوب على قاعدة البيانات
- تنفيذ `plsql_templates/lov_apx.sql` (045)، ثم SPSS8415_ARD، ثم SPSS8415.
- منح LIB_APX_USR: SELECT على SD_PORTS, VSSL_BLS, VSSL_MFSTS, VSSL_BL_ITEMS, VSSL_CNTNRS, BL_OWNERS, PKG_TYPES, SEA_GOODS_TYPES, SHPG_AGNTS, SHIPS, COUNTRIES, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS, PORT_CONTRACTORS, MFST_PCS, SC_PORT_SETTING و EXECUTE على FORMS_APX.
- لسه متعملش compile ولا import.
