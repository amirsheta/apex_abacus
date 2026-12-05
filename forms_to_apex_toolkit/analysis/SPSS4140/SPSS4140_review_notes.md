# مراجعة تحويل SPSS4140 — 2026-12-05

نطاق المراجعة: `plsql/SPSS4140/spss4140_body.sql`، `apex/SPSS4140/f345_spss4140.sql`، مقارنة بـ `forms/SPSS/SPSS4140_fmb.xml`
(EXEC_FUNS، CNTNR_UNPACK، MOVE_ALL_CNTNR_ITEMS، ATTCH_BL_ITEMS، ADJ_FUNS، ON-DELETE، WHEN-NEW-RECORD-INSTANCE).
لم يتم تعديل أي ملف أثناء المراجعة.

## ملاحظات حرجة

### 1. الصفحة تفقد الطلب بعد الحفظ أو تنفيذ أي وظيفة
- `PARAMETERS ENTRY` (Before Header، بدون شرط) تكتب `:P0_PAGE_PK := SPSS4140.PARAMETERS_ENTRY(:P4140_P_PORT_CD, ...)`.
- العناصر `P4140_P_PORT_CD / P_REQ_NBR / P_REQ_DT` من نوع `p_is_persistent => 'N'` (Per Request).
- الفرع `SPSS4140 - stay in the form` يعيد التوجيه إلى `f?p=&APP_ID.:4140:...` بدون هذه القيم.
- النتيجة: بعد SAVE أو EXECUTE_FUNCTION تعود الصفحة و `P0_PAGE_PK = NULL`، فيختفي الهيدر والجداول، مع أن تعليق الفرع يقول
  "caller parameters kept in session".
- نفس النمط موجود في SPSS4121 و SPSS4130، فإن ثبت يجب إصلاحه في الثلاثة.
- الإصلاح المقترح: أحد الحلين:
  - لا تغيّر `P0_PAGE_PK` إلا عند وصول المعاملات (شرط `:P4140_P_REQ_NBR IS NOT NULL`)؛
  - أو اجعل العناصر الثلاثة Per Session.

### 2. حذف أكثر من صف لنفس البوليصة يفشل ويُلغى الحفظ كله
- `BA_STRG_REQ_ITEMS_SAVE_ROW` ('D') يستدعي `detach_bl_items(..., NULL)`، فيحذف كل أصناف البوليصة.
- الصف الثاني من نفس البوليصة لم يعد موجوداً، فيرفع `SELECT ... WHERE ROWID = ...` الخطأ `NO_DATA_FOUND`.
- يظهر للمستخدم "لا يوجد طلب تخزين مفتوح"، ويُلغى الحفظ بالكامل (rollback).
- في Forms كان ON-DELETE للصف الثاني يمر بدون خطأ، لأن DETACH لا يجد شيئاً.
- الإصلاح المقترح: في حالة 'D'، إذا لم يوجد الصف نتجاهله (`RETURN`) بدل الخطأ.

## ملاحظات متوسطة

### 3. فحص الأشعة / البوابة على أول صنف فقط (D7)
- للمنشأ ≠ 2 يملأ `BL_SEQ2_WHEN_VALIDATE_ITEM` الحقل `BL_ITEM_SEQ` بأول صنف (`ROWNUM = 1`).
- بعد ذلك تشغّل validation `BL_ITEM_SEQ VALIDATION` الدالة `bl_item_error` على هذا الصنف عند الحفظ.
- في Forms يكون `BL_ITEM_SEQ` غير قابل للإدخال لهذا المنشأ، فلا يعمل WHEN-VALIDATE-ITEM.
- النتيجة أن بوليصة صالحة قد تُرفض بسبب حالة صنفها الأول فقط.
- المقترح: قصر الـ validation على المنشأ 2 كما في Forms، أو اعتماد D7 صراحة من الأعمال.

### 4. وزن الصنف في MV_ITEM_TO_NEW_CNTNR
- يستخدم Forms `:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT`، أي وزن صنف المنافست، أو `ACTL_WGT` لصنف الحاوية الفارغة.
- APEX يستخدم `ACTL_WGT` من صف الطلب.
- القيمتان متساويتان عادة لأنها تُنسخ عند الربط، لكنهما قد تختلفان إذا تغيّر وزن المنافست بعد الربط. يُرجى التأكيد.

### 5. نص رسالتين مشتركتين مع SPSS4130
- `SRI_PT_FK_02291` و `SRI_PK_00001` أصبحتا بنص SPSS4140.
- المعنى واحد، لكن أي تعديل لاحق على النص سيؤثر في الشاشتين.

## ملاحظات بسيطة
- D9: شرط الوزن بدون `NVL` كما في Forms، فلا تُرفض الحاوية البديلة الفارغة أبداً. يُوصى بـ `NVL(SUM, 0)` بعد موافقة الأعمال.
- الـ trace: ثلاثة أزرار (STRD_ITEM_LOV_BUT, STRD_CNT_LOV_BUT, ISN_TYPE2) موصوفة "not displayed"، والصحيح "spec D4". الحالة DROPPED صحيحة.
- الصفحة تُرسَل بطلب EXECUTE_FUNCTION دون حفظ تعديلات الجدول غير المحفوظة، فتضيع بصمت. يُفضّل التنبيه أو الحفظ أولاً.

## ما تم التحقق منه وهو مطابق لـ Forms
- EXEC_FUNS / CNTNR_UNPACK:
  - شرط الحالة 1 والطلب غير مقبول (18-73)؛
  - فحص 18-197، ثم التأكيد 18-72؛
  - إضافة صنف "حاوية فارغة" بوزن `VC_ACTL_TARE_WT`.
- MOVE_ALL_CNTNR_ITEMS:
  - الأوزان الثلاثة مع `NVL`؛
  - التحديث إلى الحالة 3؛
  - الرسالتان 18-77 و 18-78.
- ADJ_FUNS: شروط ADD_NEW_CNTNR و MV_ALL أصبحت فحوصاً عند التشغيل (D8).
- ATTCH_BL_ITEMS / DETACH_BL_ITEMS:
  - الحاوية تُضاف مرة واحدة لكل `ORIGL_VSSL_CNTNR_SEQ`؛
  - النشاط 18-4-11 / 12؛
  - حالة البوليصة 7 / 1.
- ON-DELETE: الحالة 33 تعطي 18-317، ثم يُفصل كامل البوليصة.
- الجداول للقراءة فقط عند `REQ_STA_CD` 4 / 6، والحاويات تُعدّل أو تُحذف للحالة 3 فقط.
