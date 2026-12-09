# مراجعة تحويل SPSS8140 (2026-12-09)

الشاشة: «شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد» (module 2816) → صفحة 8140، تقرير SPSS8140_ARD.

## اللي اتعمل
- باكدج `SPSS8140` 001: `WHEN_NEW_FORM_INSTANCE` (رقم التقرير، الجمرك، وكيل الشحن من P_SHPG_AGNT_NBR)،
  `PORT_IS_VISIBLE`، `PRINT_CHECK_VAL` (فحوص الجمرك / النوع / الفترة أو المانفيست + العدّ بنفس joins الـ RDF)،
  `PRINT_SPSS8140_ARD` (رابط ardpdf بـ 12 parameter).
- `SPSS8140_ARD` من `gen_ard_spss_reports.py`: كسر على المانفيست (+ المالك + الوكيل الملاحي زي جروب الـ RDF)، بيانات
  البوليصة، جدول الأصناف (9 أعمدة)، والعنوان الفرعي CF_date / CF_title_owner / CF_title_shp_ag.
- LOV_APX 035: `LOV_MANIFEST_OWNERS` (ملاك المانفيست من عناصر الصفحة). LOVs جديدة: SPSS8140_MANIFESTS، SPSS8140_OWNERS؛
  مُعاد استخدامها: LOV_SD_PORTS، LOV_MFST_TYPES، LOV_SHPG_AGNTS.

## ملاحظات المراجعة
1. **(محتاج قرار — D7)** استعلام الأصناف في الـ RDF فيه `VC.PORT_CD = :P_CURR_PORT_CD` على join خارجي مع VSSL_CNTNRS،
   فده بيحوّله لـ inner join: أي صنف من غير حاوية (بضاعة سائبة) **مش بيطلع** في التقرير. سيبته زي الـ RDF؛ الصح غالبًا
   `VC.PORT_CD (+) = ...` أو شيل الشرط.
2. **(D5)** في الفورم اختيار المالك بالـ LOV بيرجّع الاسم كمان، وكتابة اسم في OWNER_NAME بتفتح LOV_BL_OWNERS بالاسم. في
   الصفحة: رقم المالك Popup LOV والاسم بيتقري في السيرفر قبل الطباعة؛ OWNER_NAME نص حر للفلترة LIKE مع الفترة بس. اسم
   مكتوب في وضع المانفيست من غير رقم بيتجاهل (الفورم كان بيبعته للعنوان بس).
3. **(D4)** الفورم بيفرض الوضع (فترة / مانفيست) بالتنقل بين الحقول. الصفحة: اختيار مانفيست بيمسح الفترة، والطباعة
   بتطلع رسائل الفورم: «الرجاء إدخال الفترة أو المنافست أولاً»، «الرجاء إكمال فترة التاريخ أو تحديد منافست معين»،
   «الرجاء إكمال بيانات المنافست أولاً». لو الفترة كاملة، المانفيست ورقم المالك بيتجاهلوا (زي فرع الـ RDF).
   مفيش DA بيمسح المانفيست لما تتكتب الفترة — السيرفر بيتجاهله.
4. **(D6)** `P_SHPG_AGNT_NBR` عنصر مخفي Per Session بيتبعت في الـ URL (زي SPSS1100)، ومفيش caller بيبعته لسه. تغيير نوع
   المانفيست مش بيمسح الوكيل (الفورم كان بيمسحه لما الـ parameter فاضي).
5. **(D1)** PU PRINT_CHECK_VAL في الفورم مش مستخدمة وفيها `LIKE :OWNER_NAME` من غير `%` ومش بتبعت P_OWNER_NAME؛ الصفحة
   ماشية على CHECK_VAL.
6. **(D9)** عنوان عمود الكمية في الـ RDF فاضي؛ حطيت «العدد».
7. **(D8)** اتزود في الترتيب OWNER_NBR و BL_SEQ والأصناف بـ ITEM_SEQ.
8. ملاحظة على الفورم: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM و LOV_SPMT_AGNT بيستخدموا اسم قائمة parameters غلط
   ('LOV_VSSL_MFSTS') وعنوان شباك مشوه — مالوش أثر في APEX.
9. مش متعمل compile ولا import: الملفات «NOT COMPILED / NOT IMPORTED».

## خطوات الإعداد
- تنفيذ `plsql_templates/lov_apx.sql` (035) ثم `plsql/SPSS8140/*.sql` (spec / body / ARD).
- Grants مباشرة لـ LIB_APX_USR: SELECT على VSSL_BLS، VSSL_MFSTS، VSSL_BL_ITEMS، VSSL_CNTNRS، CNTNR_TYPES، PKG_TYPES،
  BL_OWNERS، SHIPS، SHPG_AGNTS، FORIEGN_PORTS، COUNTRIES، SD_PORTS، CG_REF_CODES.
- Import `apex/f203530_full.sql` بس.
