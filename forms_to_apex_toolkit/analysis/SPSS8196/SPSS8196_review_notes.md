# مراجعة تحويل SPSS8196 (2026-12-09)

الشاشة: «تقرير البوالص المجيرة خلال فترة» (SC_SYSTEM_OBJECTS 8608) → صفحة 8196، تقرير SPSS8196_ARD.

## اللي اتعمل
- الفورم نسخة من SPSS8140 + حقل «جزء من اسم المالك» (OWNERNAMEPART) + شرط `VB.ENDORSEMENT = 1` في العدّ؛ فاتعمل
  clone لـ `gen_apex_spss8140.py` → `scripts/gen_apex_spss8196.py`.
- باكدج `SPSS8196` 001: `WHEN_NEW_FORM_INSTANCE`، `PORT_IS_VISIBLE`، `PRINT_CHECK_VAL` (فحوص الجمرك / النوع / الفترة أو
  المانفيست + العدّ مع ENDORSEMENT = 1)، `PRINT_SPSS8196_ARD` (رابط ardpdf بـ 13 parameter).
- `SPSS8196_ARD` من `gen_ard_spss_reports.py`: جدول سطر لكل بوليصة مجيرة (م، رقم المانفيست، تاريخه، الرقم الأصلي، مسلسل،
  الوصف، عدد الحاويات، الوزن، المالك الحالى، المالك الأول، تاريخ التجيير) + «عدد البوالص المجيرة للفترة»، والعنوان الفرعي
  CF_date / CF_title_owner / CF_title_shp_ag زي SPSS8140.
- LOVs جديدة مربوطة بعناصر الصفحة دي: SPSS8196_MANIFESTS، SPSS8196_OWNERS (نفس دوال LOV_APX، مفيش إصدار جديد)؛ مُعاد
  استخدامها: LOV_SD_PORTS، LOV_MFST_TYPES، LOV_SHPG_AGNTS.
- عنوان الصفحة من MODULE NAME = «تقرير البوالص المجيرة خلال فترة» (الـ P_MODULE_NAME في الـ XML لسه نص SPSS8140).
- الـ full app اتبنى: صفحة 8196 تاريخها في الفوتر **09-12-2026 17:20**.

## ملاحظات المراجعة
1. **(محتاج قرار — D5)** العدّ في الفورم (CHECK_VAL) بيفلتر الفترة على `MFST_DT` وبـ joins بتاعة SPSS8140 (BL_OWNERS outer)،
   أما الـ RDF فبيفلتر على `ENDORSEMENT_DATE` و BL_OWNERS inner و `ENDORSEMENT_DATE IS NOT NULL`. النتيجة: ممكن الصفحة تقول
   «لا توجد سجلات» والتقرير كان هيطلع بيانات، أو العكس (تقرير فاضي). سيبت الاتنين زي الأصل؛ الأصح نخلي العدّ بنفس شرط الـ RDF.
2. **(محتاج تأكيد — D2)** CHECK_VAL بيبعت للتقرير `:parameter.P_CURR_PORT_CD` (جمرك المستخدم) مع إن العدّ على الجمرك المختار:
   في الإدارة العامة (99) التقرير كان بيطلع فاضي. الصفحة بتبعت الجمرك المختار (زي KEY-PRINT و SPSS8140).
3. **(محتاج قرار — D3)** «جزء من اسم المالك» بيتبعت كـ P_OWNERNAMEPART لكن استعلام الـ RDF مش بيستخدمه، فالحقل ملوش أثر.
   سيبته في الصفحة وبيتبعت parameter 13 (مش مستخدم). يا إما نشيله، يا إما نضيف `OWNER_NAME LIKE '%'||part||'%'`.
4. **(D7)** ترتيب الأعمدة والعناوين اتاخد من نصوص الـ layout؛ أسماء الـ frames في الـ RDF منقولة من SPSS8140 (F_ITEM_SEQ …)
   فلازم مقارنة مع تقرير مطبوع. التواريخ (تاريخ المانفيست / التجيير) بـ `MI-MM-RRRR` زي باقي التقارير.
5. في وضع الفترة الـ RDF مش بيفلتر على رقم المالك (بالاسم بس)؛ ودا زي SPSS8140.
6. باقي ملاحظات SPSS8140 (D4 أوضاع الفترة / المانفيست، D5 اسم المالك، D6 P_SHPG_AGNT_NBR، أخطاء LOV_SHPG_AGNTS في الفورم)
   سارية هنا بنفس الشكل.
7. `owner_name` الداخلية بقت بـ VARCHAR2 بدل NUMBER (قاعدة قيم الـ LOV نص)؛ في SPSS8140 لسه NUMBER — يُستحسن تتعدل هناك كمان.
8. مش متعمل compile ولا import: الملفات «NOT COMPILED / NOT IMPORTED».

## خطوات الإعداد
- تنفيذ `plsql/SPSS8196/*.sql` (spec / body / ARD spec / ARD body).
- Grants مباشرة لـ LIB_APX_USR: SELECT على VSSL_BLS، VSSL_MFSTS، BL_OWNERS، SHIPS، SHPG_AGNTS، FORIEGN_PORTS، COUNTRIES،
  SD_PORTS، CG_REF_CODES.
- Import `apex/f203530_full.sql` بس.
