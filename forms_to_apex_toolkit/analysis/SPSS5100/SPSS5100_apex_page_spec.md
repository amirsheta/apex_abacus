# SPSS5100 — مواصفات صفحة APEX (أذونات التسليم / Sea Dlvy Orders)

- المصدر: `forms/SPSS/SPSS5100_fmb.xml` (الملخص `work/SPSS5100/digest.txt`)، إصدار Forms `:GLOBAL.current_ver = 3`.
- الهدف: التطبيق 203530، الصفحة 5100 + صفحة البحث 510001، الحزمة `SPSS5100` (001)، `LOV_APX` 060.
- المولد: `scripts/gen_apex_spss5100.py` (نسخة من 7200 بأسلوب 2160).

## 1. الشاشة
إذن تسليم بحري `SEA_DLVY_ORDERS` (رأس) وأصنافه `SEA_DLVY_ITEMS`. معامل الموديول `P_DO_ISS_LOC`
(1 منطقة الشحن بجمرك الوصول - موديول 2271، 2 منطقة الإيداع - 2292، 3 الجمرك النهائي لبضائع منقولة - 2296،
0 = مكان إصدار الإذن المستدعى - 6516). الإضافة: كل أصناف بوليصة (1 / 3) أو كل أصناف طلب إخراج (2).

## 2-3. المناطق
| Forms | APEX |
|---|---|
| CG$PAGE_1 / SEA_DLVY_ORDERS | Form region `SEA_DLVY_ORDERS` (i:u:d، ROWID) |
| CG$TAB_1 (8 صفحات) | Tabs Container `CG_TAB_1`، التبويبات `CG_TAB_PAGE_1..8`؛ 4/5/6/7 بشرط `SPSS5100.TAB_VISIBLE`؛ 1 بلا شرط (عناصره آباء قوائم - قاعدة 3k) |
| CG$TAB_9 / SEA_DLVY_ITEMS | منطقة `SEA_DLVY_ITEMS_ADD` (البوليصة أو طلب الإخراج + زر ADD_ITEMS) + IG `SEA_DLVY_ITEMS` (حذف فقط، كل حقول الصفحات 9-12 أعمدة) |
| LOV_SEA_DLVY_ORDERS (DO_LOV_BUT) | صفحة البحث 510001 |

## 4. أزرار Forms (parity)
`PORT_CD2`, `SHPG_AGNT_NBR2`, `MFST_PORT_CD2`, `VYG_LOV_BUT`, `VYG_MFST_LOV_BUT`, `VSSL_MFSL_LOV_BUT`, `BO_LOV_BUT`,
`IMPR_LOV`, `PORT_CNTRCTR_LOV_BUT`, `DSCHRG_AREA_LOV_BUT`, `BL_SEQ22`, `EXIT_REQ_NBR2` = Popup LOV على العنصر نفسه.
`DO_LOV_BUT` = زر SEARCH في شريط الصفحة 0 (510001). `DI_LOV_BUT` (LOV_BL_DLVY_ITEMS) و`BLI_LOV_BUT` و
`BA_OUT_ITEM_LOV_BUT` = الشبكة نفسها تعرض الأصناف (لا إدخال صنف منفرد). `MFST_NBR` طول 7 كما Forms (ملاحظة parity من عمود آخر).

## 6. القوائم
جديدة: `SPSS5100_MANIFEST_NUMBERS`, `SPSS5100_MANIFEST_OWNERS`, `SPSS5100_MANIFEST_BLS`, `SPSS5100_TRANSFER_VOYAGES`,
`SPSS5100_TRANSFER_MANIFESTS`, `SPSS5100_OUT_REQUESTS`, `SPSS5100_IMPORTERS`, `LOV_CONTRACTOR_DISCHARGE_AREAS` (LOV_APX 060 دالة جديدة)،
`LOV_DO_ISS_LOC`, `LOV_DLVY_ORDER_STATUS`, `LOV_STATS_STATUS`. معاد استخدامها: `LOV_SD_PORTS`, `LOV_SHPG_AGNTS`,
`LOV_PORT_CONTRACTORS`, `LOV_EDI_STAUS_CODES`, `LOV_SHPMT_TYPE`.

## 8. العمليات
Before Header: P0_PAGE_PK CHECK، PARAMETERS، WHEN-NEW-FORM-INSTANCE، ISSUE LOCATION، Initialize form، POST-QUERY،
WHEN-CREATE-RECORD، RECORD STATE، ADJ_FUNS، HEADER TITLE. After Submit: EXECUTE-QUERY، EXECUTE-FUNCTION،
SEA_DLVY_ITEMS ON-INSERT، PRE-INSERT/UPDATE/DELETE، Process form، P0_PAGE_PK، حفظ الشبكة.

## 10. الوظائف
`CD5_TRNFR2REVIEW`, `CD10_REJECT_DO`, `CD15_ACCEPT_DO`, `CD20_CANCEL_ACCEPT`, `PRINT_DO`, `DISCNCT_DO_DCLTN`,
`RECNCT_DO_DCLTN`, `DISCNCT_LAST_DCLTN` (قواعد ADJ_FUNS في `SPSS5100.allowed_functions`).

## 13. نقاط القرار
| # | القرار |
|---|---|
| D1 | تبويب "جمرك الاصدار" ظاهر دائماً (مقفل إن لم يكن الموقع 3) لأن MFST_PORT_CD أب لقوائم المانفيست؛ Forms يخفيه. |
| D2 | معاملات المستدعي P_DO_* صفحة عناصر مخفية تُمرر بالرابط؛ لا مستدعٍ محول بعد، وقد يمسحها SCREEN ENTRY RESET. |
| D3 | P_DO_ISS_LOC يُقرأ من عنصر الصفحة P5100_P_DO_ISS_LOC (عملية MODULE PARAMETERS)؛ إن لم يُعرف الموديول = 1. |
| D4 | تحذير Forms 18-183 (تاريخ الإذن أقدم من 60 يوماً) غير محول (رسالة تحذير لا تمنع). |
| D5 | حالة الإذن الجديد = 2 (SET_ALWD_DLVY_OPRTNS) بينما Initial Value = 1. |
| D6 | PRINT_DO (CALL_REP لتقرير الإذن) غير محول: رسالة "التقرير لم يحول". |
| D7 | CD15_ACCEPT_DO: Forms يسأل قبل ربط البوالص الأخرى في الحاويات؛ هنا تأكيد واحد ثم الربط والاعتماد معاً (رفض التأكيد يلغي الوظيفة كلها). |
| D8 | وكيل الشحن مع نشاط EDI: الوظائف المسموحة PRINT_DO وDISCNCT_LAST_DCLTN فقط (تفسير TMPLT.ENABLE_ALL_FUNS). |
| D9 | DISP_BL_STATUS (وصف حالة البوليصة بعد 18-530) غير مضاف للرسالة. |
| D10 | DI_LOV_BUT / الإدخال صنفاً صنفاً غير محول: الإضافة دائماً بكل أصناف البوليصة / الطلب (سلوك ON-INSERT). |
| D11 | الوظيفة الفارغة 'DISC_DCLT_DELDOs ' في EXEC_FUNS أُسقطت. |
| D12 | تداخل SPSS5400 (نفس العنوان والجدول، استعلام فقط + تصحيح CRRCT_DATA): يعيد استخدام بحث 510001 وقوائم SPSS5100 لاحقاً. |
