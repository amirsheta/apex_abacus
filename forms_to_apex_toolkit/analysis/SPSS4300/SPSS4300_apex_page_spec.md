# SPSS4300 – مواصفات صفحات APEX (الخطوات 02-04، نسخة مختصرة)

- **النموذج:** SPSS4300 (طلبات إخراج بضائع من منطقة الإيداع) ← التطبيق **203530**، الصفحة **4300** (`SPSS4300`) + صفحة البحث **430001** (`SPSS4300-SEARCH`)، مجموعة الصفحات `SPSS`
- **الحزمة:** `LIB_APX_USR.SPSS4300` الإصدار **001** (`plsql/SPSS4300/spss4300_spec.sql`, `spss4300_body.sql`) – لم تُترجم على قاعدة البيانات
- **LOV_APX:** **027** (جديد: `LOV_REPACKAGED_RESULTS`؛ مستعمل: `LOV_BA_STRG_REQS`, `LOV_BA_STRG_ITEMS`, `LOV_MANIFEST_NUMBERS`, `LOV_MANIFEST_BLS`, `LOV_MANIFEST_BL_ITEMS`)
- **المولّد:** `scripts/gen_apex_spss4300.py` (منسوخ من `gen_apex_spss4200.py`، الكود المشترك من `scripts/gen_common`، SHARED_BASE = 84300) · **التصدير:** `apex/SPSS4300/f345_spss4300.sql` (داخل `apex/f203530_full.sql`)
- **المصدر:** `work/SPSS4300/digest.txt`، الجرد الآلي `analysis/SPSS4300/SPSS4300_inventory.md`
- **المستدعي:** القائمة (لا معاملات مستدعٍ؛ عملية PARAMETERS ENTRY لا تعمل إلا عند إرسال معاملات). يفتح SPSS4130 / SPSS4140 والتقرير `PRINT_REQ`.
- **إصدار النموذج (Forms):** 12 · **الكاتب / التاريخ:** Claude Code، 2026-12-05 · **الحالة:** لم تُستورد

## 1. تخطيط الصفحة 4300

| التسلسل | المنطقة (Static ID) | النوع | المصدر |
|---|---|---|---|
| 5 | الهيدر (`BA_OUT_REQS_HERO`) | Static، العنوان `P0_MODULE_NAME` | OLB TITLE |
| 10 | طلب إخراج بضائع من منطقة الإيداع (`BA_OUT_REQS`) | Form أصلي، مفتاح ROWID، `i:u:d` | الكتلة BA_OUT_REQS |
| 15 | التفاصيل (`BA_OUT_REQS_DETAILS`) | Region Display Selector، Show All، قالب Tabs Container، يظهر عند وجود P0_PAGE_PK | – |
| 20 | صنف التخزين (`BA_STRG_REQ_ITEMS`) | Form أصلي للعرض فقط (fetch only)، مفتاح `P4300_ITEM_ROW_ID` | الكتلة BA_STRG_REQ_ITEMS |
| 30 | الأصناف الناتجة عن إعادة التغليف (`BA_RPKG_RSLTD_ITEMS`) | IG للقراءة فقط، يظهر عند وجود `P4300_ITEM_ROW_ID` | الكتلة BA_RPKG_RSLTD_ITEMS |
| 40 | أصناف الإخراج (`BA_OUT_ITEMS`) | IG قابل للتعديل `i:u:d`، الحفظ بـ `SPSS4300.BA_OUT_ITEMS_SAVE_ROW`، يظهر عند وجود `P4300_ITEM_ROW_ID`، الترتيب OUT_ITEM_SEQ بفرز أعمدة التقرير | الكتلة BA_OUT_ITEMS |

عناصر الطلب: `PORT_CD`، `L_SDP_PORT_NAME`، `REQ_STA_CD`، `OUT_REQ_NBR`، `OUT_REQ_DT` (هجري 'YYYY-MM-MI' كما في Forms)، `OUT_DIRECTION_CD` (قائمة)، `OUT_OWNR_NM`، `IMPR_NBR` (Popup LOV `LOV_IMPR` ← `OUT_OWNR_NM`)، `MFST_NBR` (← `MFST_DT`)، `MFST_TYPE`، `MFST_DT`، `BL_SEQ`، `REQ_RMRKS`.
عناصر صنف التخزين: `STRG_REQ_NBR` (← `STRG_REQ_DT`)، `STRG_REQ_DT`، `STRD_ITEM_SEQ` — هذه الثلاثة Per Session مع `P4300_ITEM_PAGE_PK` المخفي (Per Session)، ولا تُستعمل في Before Header إلا عندما `ITEM_PAGE_PK = P0_PAGE_PK`.

## 2. الوظائف (درج FUNCS في الصفحة 0)

`OUT_ALL`، `OUT_SELECTED_ITEMS`، `DEL_ALL`، `TRNFR2REVIEW`، `REJECT_REQ`، `ACCEPT_REQ`، `CRRCT_REQ`، `OPEN_IN_ITEMS`، `OPEN_OUT_ITEMS`، `PRINT_REQ`: حدث مخصص ← FOS `CHECK_FUNCTION` ← تأكيد ← `FUNCTION_CONFIRMED` ← FOS `CALL_FUNCTION` ← إرسال `EXECUTE_FUNCTION` / تحويل / تبويب جديد. القواعد في `ADJ_FUNS` و`EXEC_FUNS`.

## 3. المكونات المشتركة

قوائم جديدة: `SPSS4300_MANIFEST_NUMBERS`، `SPSS4300_MANIFEST_BLS`، `SPSS4300_STORAGE_REQUESTS`، `SPSS4300_STORAGE_ITEMS`، `SPSS4300_REPACKAGED_RESULTS`، `SPSS4300_BL_ITEMS`. مستعملة: `LOV_REQUEST_STATUS`، `LOV_SD_PORTS`، `LOV_BA_DIRECTION_TYPES`، `LOV_IMPR`.
رسائل نصية جديدة: `OTRQ_VMFSTS_FK`، `OTRQ_VBLS_FK`، `OTRQ_SHAG_FK`، `OTRQ_SDP_FK`، `OTRQ_IMP_FK`، `OTRQ_BASR_FK_02291`، `OTI_OTRQ_FK` (02292)، `OTI_OTRQ_FK_02291`، `OTI_SRI_FK_02291`، `OTI_RRI_FK_02291`، `BINTRIES_OTI_FK`، `SDI_OTI_FK` (اللاحقة `_<ORA>` حين يكون الاسم مستعملاً بنص آخر).

## 4. الانحرافات عن Forms (SUGGESTION – تحتاج تأكيد العمل)

| # | APEX | Forms |
|---|---|---|
| D1 | صنف التخزين منطقة Form للعرض فقط تُختار بـ Popup LOV لـ `STRG_REQ_NBR` / `STRD_ITEM_SEQ` (Per Session) ثم إرسال `ITEM_QUERY`؛ تظهر بعد حفظ الطلب فقط | كتلة سجل واحد مع EXECUTE_QUERY |
| D2 | الأرصدة تتحرك في `BA_OUT_ITEMS_SAVE_ROW` ثم يعيد `ADJUST_ITEM_QTY_WGT` حساب رصيد الصنف أو رصيد كل ناتج إعادة تغليف | Forms يطرح كل أصناف الإخراج للصنف من الناتج الحالي (SUGGESTION) |
| D3 | عمود `RSLTD_ITEM_SEQ` في الشبكة بـ Popup LOV | نسخ القيمة من سجل الناتج الحالي |
| D4 | `OUT_SELECTED_ITEMS` = الصنف المعروض، مع التأكيد 385 | نموذج قائمة متعددة الاختيار LOV_BA_OUT_ITEMS |
| D5 | `STRG_REQ_NBR/DT` للطلب في الاتجاه 3 يُضبط عند حفظ صنف الإخراج | PRE-INSERT للطلب |
| D6 | لا قفل على العميل عند تغيير الاتجاه (لا Disable)؛ FOS يمسح القيم وشروط Read Only تُطبق بعد الحفظ؛ `MFST_TYPE` يعرض الرمز | SET_ITEM_PROPERTY |
| D7 | `VSSL_ITEM_SEQ` مطلوب للتصدير والحجز | Forms كان يبتلع الخطأ |
| D8 | `CHK_AGNT_INV` يعتمد على GNRL و HIJDATE_DB و COLL_ORDERS و COLL_ORDER_DTLS (منح مباشرة لـ LIB_APX_USR) | نفس المنطق |
| D9 | `RELEAS_EXP_DCLT` / `CHECK_EXPORT_CARGO` و`DSP_OUT_ITEMS_LOV` لم تُحوَّل (TODO) | وحدات برمجية |
| D10 | التأكيدان 187/188 مدمجان في تأكيد `ACCEPT_REQ`؛ أُبقي WHEN OTHERS NULL | تنبيهان منفصلان |
| D11 | `PORT_CD` قابل للإدخال فقط عندما `P_CURR_PORT_CD` فارغ أو 99 | WHEN-NEW-RECORD-INSTANCE |
| D12 | تقرير `PRINT_REQ` غير محوَّل؛ يُبنى رابط ARD إلى `<REPORT>_ARD` | REP.Run_Product |
| D13 | للاتجاه 4/6 تُقارن الكمية بالرصيد + الكمية القديمة للسجل | الرصيد فقط |
| D14 | `LOV_IMPR` يستعمل منفذ المستخدم | نفس القائمة |

## 5. أمور غير مؤكدة

- `REVENUE.GET_FISCAL_YEAR_START` (حزمة قاعدة بيانات غير موجودة في المستودع) للترقيم.
- شبكة النتائج للقراءة فقط داخل Region Display Selector عبر `list_grid` مع `p_include_in_reg_disp_sel_yn = 'Y'` المضاف بعد التوليد.
- عمود `OUT_PKGS_WGT` العشري بلا الصنف `number_only`.
