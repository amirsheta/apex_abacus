# SPSS7503 — مواصفة صفحة APEX (محطات الفحص بالأشعة)

- النموذج: `forms/SPSS/SPSS7503_fmb.xml` (الملخّص `work/SPSS7503/digest.txt`)، Designer module SPSS7503_INPORTS، إصدار Forms 1.
- التطبيق 203530، الصفحة **7503** وصفحة البحث **750301**.
- المولّد `scripts/gen_apex_spss7503.py` (مستنسخ من `gen_apex_spss6520.py` على `gen_common`، دون الشبكة)، والحزمة `SPSS7503` إصدار 001، و`LOV_APX` إصدار **032** (السابق في `rollback/LOV_APX/v031`).
- تاريخ التحويل 2026-12-09.

## 1. الكتل
| Forms | APEX |
|---|---|
| XRAY_CUSTOMS_STATIONS (10 صفوف، i/u/d) | Form region `XRAY_CUSTOMS_STATIONS` (سجل واحد، ROWID = `P0_PAGE_PK`) — قاعدة جداول الرموز متعددة الصفوف (SPSS1200) |
| عرض كل الصفوف | صفحة البحث 750301 (كل المحطات + نص بحث، بلا ترتيب) |

## 2. العناصر
| العنصر | APEX |
|---|---|
| XRAY_WS_ID / CSTMS_WS_ID | Text Field إلزامي، للقراءة فقط بعد الحفظ (Update Allowed = false) |
| XRAY_BUILDING_HOST (+ الزر XRAY_BUILDING_HOST2) | Popup LOV **LOV_XRAY_BUILDING_HOSTS** → `LOV_APX.LOV_XRAY_BUILDING_HOSTS` على XRAY_SYSTEMS_INFO، المخرَج PORT_CD، الافتراضي XRayService1 |
| PORT_CD | Text Field للقراءة فقط (readonly tabindex -1)، يملؤه LOV |
| STATION_REMARKS | Text Field |

## 3. العمليات والتحققات
- Before Header: `P0_PAGE_PK CHECK`، `PARAMETERS`، `P0_PAGE_PK`، `Initialize form`، `HEADER TITLE`.
- After Submit: `PRE-DELETE` (CGRI: XRAY_BILL_INSPCTS ثم XRAY_CNTNR_INSPCTS)، `Process form`، `P0_PAGE_PK` بعد الإدخال (`STATION_PAGE_PK`).
- التحققات: الإلزامية (XRAY_WS_ID / CSTMS_WS_ID عند الإدخال، XRAY_BUILDING_HOST عند الحفظ)، و`XRAY_BUILDING_HOST_VALIDATION`.
- Text Messages: XCS_PK، XRYCUSTOM_STN_USR_FK، CS_XR_SYS_INF_FK، XBI_XCST_FK، CINSPS_XCS_FK (نصوص CIC_AMSG).
- لا DA ولا وظائف جانبية (EXEC_FUNS / ADJ_FUNS = NULL).

## 4. الانحرافات D1..D6
| # | Forms | APEX | الحالة |
|---|---|---|---|
| D1 | PORT_CD غير ظاهر، يأتي من LOV فقط؛ القيمة الافتراضية XRayService1 بلا PORT_CD تتخطى الفحص وتفشل عند الإدخال (PK) | PORT_CD ظاهر للقراءة فقط؛ الفحص يرفض المضيف دون جمرك برسالة 13 | مُطبَّق |
| D2 | PORT_CD غير قابل للتحديث؛ اختيار مضيف من جمرك آخر لسجل محفوظ = FRM-40200 | رسالة عربية جديدة `c_msg_port_changed` | مُطبَّق — نص يحتاج مراجعة |
| D3 | فحص CGFK عند مغادرة الحقل وبمستوى تحذير ('W') | عند الحفظ وبمستوى خطأ (القيد CS_XR_SYS_INF_FK يرفض أصلاً) | مُطبَّق |
| D4 | `<=>` في مؤشر XRAY_CNTNR_INSPCTS | `=` (أعمدة المفتاح NOT NULL) | مُطبَّق |
| D5 | XRAY_BUILDING_HOST قد يتكرر في أكثر من جمرك | قيمة R في LOV غير فريدة: عرض القيمة يأخذ أول صف؛ المخرَج PORT_CD من الصف المختار | يحتاج تأكيد |
| D6 | رسالة XRYCUSTOM_STN_USR_FK نصها 'PORT_CD,USER_ID' (Designer) | كما هو | يحتاج قراراً (القيد على USER_ID غير ظاهر في النموذج) |

## 5. الصلاحيات (LIB_APX_USR)
- SELECT: XRAY_SYSTEMS_INFO، XRAY_BILL_INSPCTS، XRAY_CNTNR_INSPCTS
- DML: XRAY_CUSTOMS_STATIONS
- EXECUTE: FORMS_APX

## 6. التتبّع
| Forms | APEX |
|---|---|
| PRE-FORM / WHEN-NEW-FORM-INSTANCE (NIB) | page 0 f345 |
| KEY-DELREC + CGRI$CHK_XRAY_CUSTOMS_STATIONS | process PRE-DELETE → SPSS7503.PRE_DELETE |
| XRAY_BUILDING_HOST.WHEN-VALIDATE-ITEM + CGFK$CHK | validation → SPSS7503.XRAY_BUILDING_HOST_VALIDATION |
| XRAY_BUILDING_HOST2.WHEN-BUTTON-PRESSED | Popup LOV |
| ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO | Text Messages |
| KEY-F9, KEY-LISTVAL guards, template PUs, EXEC_FUNS / ADJ_FUNS | محذوفة |
