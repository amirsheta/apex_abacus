# مراجعة تحويل SPSS8313 (مفتحات منطقة الايداع) — 2026-12-10

## الملفات
- الصفحة: `apex/SPSS8313/f345_spss8313.sql` (من `scripts/gen_apex_spss8313.py`)، داخل `apex/f203530_full.sql`.
- الباكدج: `plsql/SPSS8313/spss8313_spec.sql` / `spss8313_body.sql` (نسخة 001).
- التقرير: `plsql/SPSS8313/SPSS8313_ARD_spec.sql` / `SPSS8313_ARD_body.sql` (نسخة 001، مدخل SPSS8313 في `scripts/gen_ard_spss_reports.py`).

## ملاحظات المراجعة
1. **(مهم) `:P_DETAILS` و `:P_OWNER_NAME` في CHECK_VAL مش موجودين كـ items في الفورم** — الفورم بالشكل ده غالبًا مكانتش بتتكمبايل. اتبعتوا `'0'` وفاضي، فالتقرير بيطلع جدول الأصناف بس. وضع التفاصيل (طلبات الإخراج + اسم المستفيد) متنفذ في الـ ARD لكنه مش متاح من الصفحة (D4 / D7). محتاج قرار: نضيف خانة "تفاصيل" و/أو "اسم المالك"؟
2. **(مهم) شرط `SR.OWNER_NAME LIKE '%'||:P_OWNER_NAME||'%'`** بيستبعد طلبات التخزين اللي مالكها فاضي حتى من غير فلتر. اتساب زي الـ RDF (D4).
3. **تاريخ النهاية بقى إجباري** في PRINT_CHECK_VAL؛ في الفورم مكانش إجباري بس التقرير بيطلع فاضي من غيره. نص الرسالة مش من CIC_AMSG (D2).
4. **التاريخ من**: بيتبعت بس لما الـ checkbox = 1 (زي WHEN-CHECKBOX-CHANGED اللي بيمسح START_DT)، وفاضي = من 01-01-1420 زي الـ RDF. ليبل END_DT بيتغير بـ DA (JavaScript على `P8313_END_DT_LABEL`) — يتأكد في الـ theme إن الـ label id ده موجود.
5. **العنوان**: P_MODULE_NAME الافتراضي في الفورم منسوخ من SPSS8311؛ استخدمت اسم SC_SYSTEM_OBJECTS 8626 "مفتحات منطقة الايداع" (D5).
6. **مفيش عدّ قبل الطباعة** (V_COUNT := 1 في الفورم) — لو مفيش بيانات التقرير بيطلع فاضي من غير رسالة (D1).
7. CS_1 اتحسب بـ `COUNT() OVER` جوه الـ query بدل summary الـ RDF؛ الترتيب نفس ORDER BY الـ RDF.
8. المعادلات GOODS_ORIGN / MARKING / IMPR_NAME بتتنادى لكل صف (زي الـ RDF) — ممكن تبقى بطيئة لو الأصناف كتير.

## الإعداد المطلوب
- كمبايل SPSS8313 و SPSS8313_ARD + grants (SELECT على BA_STRG_REQS, BA_STRG_REQ_ITEMS, BA_OUT_ITEMS, BA_OUT_REQS, BA_STRG_CNTNRS, IMPORTERS, CG_REF_CODES, SD_PORTS لـ LIB_APX_USR).
- استيراد `apex/f203530_full.sql` بس.

## الفحوصات
- self-check الجينيريتور: problems none. build_full_app: مفيش تحذيرات جديدة لصفحة 8313 (التحذيرات القديمة 2110/2410/3130/3140/4120 زي ما هي).
- لم يتم الكمبايل على قاعدة البيانات.
