# مراجعة تحويل SPSS8967 - تقرير نتيجة فحص اشعة (صفحة 8967)

## ما تم تحويله
- الفورم SPSS8967 شاشة معاملات لتقرير واحد SPSS8967.rdf (مش بتشغل RDF تاني). النموذج: gen_apex_spss8966.py.
- الصفحة 8967 (scripts/gen_apex_spss8967.py → apex/SPSS8967/f345_spss8967.sql): الهيدر + منطقة CALLING_PARAMETERS:
  الجمرك (Select List مخفي خارج 99)، تاريخ المانفيست هجري مطلوب، رقم المانفيست Popup LOV (SPSS8967_MANIFESTS،
  تاريخ المانفيست Additional Output)، ست خانات اختيار (ACT_NOT_5_9 / ACT_5_9 / ACT_0_0 / ACT_1_4 / ACT_1_1 / ACT_1_2 -
  التلاتة الأخيرة من بلوك TITLE في الفورم)، شركة المناولة Popup LOV مطلوبة + الاسم Additional Output.
- صفحة 0: طباعة / مسح / رجوع بس. مفيش صفحة بحث ولا DML.
- الباكدج plsql/SPSS8967 (001): WHEN_NEW_FORM_INSTANCE، PORT_IS_VISIBLE، PORT_CNTRCTR_CD_VALIDATION (PORT_CONTRACTORS ×
  DCLTN_CONTRACTOR_GRP)، PRINT_CHECK_VAL (بدون عدّ - الفورم مفيهوش)، PRINT_SPSS8967_ARD (12 باراميتر).
- التقرير SPSS8967_ARD (gen_ard_spss_reports.py): Q_1 زي الـ RDF بالحرف + CS_COUNT = MAX(CNTNR_SEQ) لكل مانفيست،
  عمود وقت العملية، العنوان الفرعي CF_title، الإجمالي CS_count_cntnr.
- LOV_APX 058 من غير تغيير.

## الفحوصات
- self-check الجنريتور: problems none.
- forms_parity: كل عناصر الفورم موجودة؛ الباقي أزرار التولبار / أزرار الـ LOV وعناصر TITLE (الهيدر) - موضحين في الـ spec (D8).
- ملفات الـ ARD التانية كلها byte-identical (md5 قبل وبعد) - الجديد بس SPSS8967_ARD_spec/body.
- build_full_app: نجح، الصفحة 8967 مضافة، تاريخ الفوتر 16-12-2026 11:25.

## قرارات مفتوحة
| D | الموضوع | الحالة |
|---|---|---|
| D1 | CHECK_VAL (شاشة) ما كانش بيبعت شركة المناولة، PRINT_CHECK_VAL بيبعتها؛ دلوقتي دايمًا بتتبعت | للتأكيد |
| D2 | LOV_VSSL_MFSTS_REP (بورت المستخدم) → LOV_MANIFEST_NUMBERS للبورت المختار، نوع 1 | للتأكيد |
| D3 | رقم المانفيست مش مطلوب في الفورم لكن الـ RDF فيه MFST_NBR = :P_MFST_NBR: فاضي = تقرير فاضي | محتاج قرار (نخليه مطلوب؟) |
| D4 | مفيش خانة متعلمة = تقرير فاضي (زي الـ RDF)؛ ACT_NOT_5_9 بيغير العنوان الفرعي بس | للتأكيد |
| D5 | P_MFST_PORT_CD / P_PORT_TYPE مش باراميترات في الـ RDF - مش مبعوتين | قياسي |
| D6 | دوال الـ CF ترجع NULL بدل ORA-01403 | للتأكيد |
| D7 | "عدد الحاويات" = MAX(CNTNR_SEQ) زي الـ RDF مش عدّ | للتأكيد |
| D8 | أزرار التولبار → صفحة 0، أزرار الـ LOV → Popup LOV، عناصر TITLE → الهيدر | قياسي |
