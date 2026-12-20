# الستاندرد المعتمد لتحويل Oracle Forms إلى Oracle APEX

> المرجع الموحد لتحويل أي شاشة من ملف XML (Oracle Forms) إلى صفحة APEX.
> الحالة: **معتمد** بقرار المالك (DEC-005، 2026-10-28). النسخة: `STD-1.0.62` (كود الـ application processes بتاعة سكربتات الـ build في باكدج لكل أبلكيشن `SPSS_APP` / `IMPR_APP` APP-PKG-001، طلب المالك 2026-12-20؛ وقبلها STD-1.0.61: قايمة الوظايف بتتحسب لحظة الفتح بـ process `ADJ_FUNS` في Page 0 من غير item `P<page>_ADJ_FUNS` UI-FUN-014، طلب المالك 2026-12-19؛ وقبلها STD-1.0.60: ماستر ← ديتيل ← ديتيل في شاشة استعراض UI-LOV-025، DEC-193، 2026-11-19؛ وقبلها STD-1.0.59: عمود في بلوك مستقل بياخد قيمته من الصف المختار في جريد تاني UI-LOV-024، DEC-192، 2026-11-19؛ وقبلها STD-1.0.58: كود PL/SQL في سكربتات بايثون LL-142، 2026-11-18؛ وقبلها STD-1.0.57: سؤال ثم قايمة LOV_* ثم تنفيذ في شاشة مستقلة، وترتيب Shared LOV الأحدث فوق UI-LOV-023، DEC-191، 2026-11-18؛ وقبلها STD-1.0.56: DROP قبل CREATE في سكربت الـ synonyms DB-SYN-001، DEC-190، 2026-11-18؛ وقبلها STD-1.0.55: وظايف الشاشة المستقلة ما بتتأجلش غير لو بتفتح شاشة بره الأبلكيشن UI-FUN-013، DEC-189، 2026-11-18؛ وقبلها STD-1.0.54: ربط زرار الصف اتأكد على APEX، 2026-11-18؛ وقبلها STD-1.0.53: ربط زرار الصف بكلاسه جوه الريجون LL-141، 2026-11-18؛ وقبلها STD-1.0.52: ديتيل إضافة بس من غير مسلسل وجمركه من الصفحة UI-LOV-022، DEC-187، 2026-11-18؛ وقبلها STD-1.0.51: Popup الفورم بدبل كليك = زرار صف وبلوك تحت الجريد مستخبي UI-LOV-021، DEC-186، 2026-11-18؛ وقبلها STD-1.0.50: الخطوط من ملفات الأبلكيشن بس LL-138، 2026-11-18؛ وقبلها STD-1.0.49: طريقة واحدة لأي أبلكيشن من `tools/apex/cg_common.py`، DEC-183، 2026-11-18؛ وقبلها STD-1.0.48: القايمة الجانبية لكل الشاشات وسجل زرار الصف LL-140، DEC-182، 2026-11-18؛ وقبلها STD-1.0.47: كروت القايمة الجانبية بعرض القايمة وبصمة رابط cg-app.css، LL-139، 2026-11-18؛ وقبلها STD-1.0.46: شكل قايمة الوظايف الجانبية UI-FUN-012 من الديمو المعتمد، DEC-181، 2026-11-18؛ وقبلها STD-1.0.45: قايمة الوظايف الجانبية UI-FUN-012 وهيدر الريجونات UI-REG-001، DEC-180، 2026-11-18؛ وقبلها STD-1.0.44: SQL والأعمدة اللي بتستقبل قيمة وزراير الصف LL-134..136، 2026-11-18؛ وقبلها STD-1.0.43: متغيرات الفرع المنسوخ LL-133، 2026-11-18؛ وقبلها STD-1.0.42: List طويلة وقيمة افتراضية بشرط UI-LOV-020، DEC-177، 2026-11-18؛ وقبلها STD-1.0.41: بلوكات العرض تحت الجريد ووظيفة الشاشة بإعداد UI-LOV-019، DEC-174، 2026-11-18؛ وقبلها STD-1.0.40: زراير بلوك التحكم بعد الحقول UI-BTN-002، 2026-11-18؛ وقبلها STD-1.0.39: مسارات الخطأ زي الفورم LL-130، DEC-173، 2026-11-18؛ وقبلها STD-1.0.38: حقل بيتنط عليه حسب السجل = Read Only لكل صف UI-LOV-018، DEC-172، 2026-11-18؛ وقبلها STD-1.0.37: وظايف الشاشة المستقلة UI-LOV-017، وSelect List من غير attribute_01 LL-128، وList الفورم المقفولة بقيمتها الافتراضية LL-129، DEC-170، 2026-11-18؛ وقبلها STD-1.0.36: حذف البلوك حسب KEY-DELREC والفحص قبل الفتح في فرع 2210 UI-LOV-016 في 28-ط، DEC-169، 2026-11-18؛ وقبلها STD-1.0.35: ماستر وديتيل جريدين بيتضافوا UI-LOV-015 في 28-ط، DEC-168، 2026-11-18؛ وقبلها STD-1.0.34: الوظيفة اللي بتفتح حقل من غير «جاري» UI-FUN-011، وتفضية الرسالة أول كل Submit UI-MSG-002، و«:» في شروط PL/SQL UI-COND-001، DEC-167، 2026-11-18؛ وقبلها STD-1.0.33: من غير اختصار: كل التابات بلينكات، والقايمة بعد الفحص، والحفظ INSERT زي البلوك UI-LOV-014، DEC-166، 2026-11-18؛ وقبلها STD-1.0.32: شاشة بتابات حسب المنفذ والربط بالكتابة UI-LOV-014 في 28-ط، DEC-165، 2026-11-18؛ وقبلها STD-1.0.31: ماستر للعرض وقايمة CALL_FORM في جريد بيتعدّل UI-LOV-013 في 28-ط، DEC-164، 2026-11-18؛ وقبلها STD-1.0.30: الحقل اللي بيتعدل = Enabled من الـ Property Class مش Insert / Update Allowed بس، وترتيب التعريفات في الـ body ومنع الـ subquery كـ argument، UI-LOV-011 / LL-122 / LL-123 / LL-124، DEC-162، 2026-11-18؛ وقبلها STD-1.0.29: إضافة بـ PRE-INSERT وقفل البلوك بشرط UI-LOV-012 في 28-ط، DEC-161، 2026-11-18؛ وقبلها STD-1.0.28: شاشة بحث بترجّع بيان وباكدج الفورم جوه باكدج الشاشة UI-FUN-010 في 28-ط، DEC-160، 2026-11-18؛ وقبلها STD-1.0.27: علامة :GLOBAL راجعة من الشاشة UI-FUN-009 في 28-ط، DEC-159، 2026-11-18؛ وقبلها STD-1.0.26: شاشة مستقلة بتفتحها وظيفة وباكدج الفورم UI-LOV-011 في 28-ط، DEC-157، 2026-11-18؛ وقبلها STD-1.0.25: شاشة بالـ template فيها بلوك تحكم وجريد UI-LOV-010 في 28-ط، DEC-156، 2026-11-18؛ وقبلها STD-1.0.24: حقل للسجل الحالي بس UI-LOV-009 في 28-ط، DEC-155، 2026-11-18؛ وقبلها STD-1.0.23: صورة من الداتابيز UI-LOV-008 في 28-ط، DEC-154، 2026-11-18؛ وقبلها STD-1.0.22: شاشة في نص وظيفة وبعدها أسئلة وشاشة بتفتح شاشات UI-FUN-008 / UI-LOV-007 في 28-ط، DEC-153، 2026-11-18؛ وقبلها STD-1.0.21: فرع الوظيفة كله ورسايل الوحدات قبل السؤال في 28-د، DEC-152، 2026-11-18؛ وقبلها STD-1.0.20: شاشة لسه ما اتنقلتش في نص وظيفة والفرع اللي مش بيتنفذ UI-FUN-007 في 28-ط، DEC-151، 2026-11-17؛ وقبلها STD-1.0.19: كود بعد شاشة في نص الوظيفة UI-FUN-006 في 28-ط، DEC-150، 2026-11-17؛ وقبلها STD-1.0.18: شاشة عرض قبل وقف الوظيفة ومفتاح الجدول من المالك UI-FUN-005 في 28-ط، DEC-149، 2026-11-17؛ وقبلها STD-1.0.17: الرسالة الثابتة والمخفي اللي بيتعدّل في شاشات القوايم UI-LOV-006 في 28-ط، DEC-148، 2026-11-17؛ وقبلها STD-1.0.16: رسايل تنفيذ الوظيفة UI-FUN-004 في 28-ب، DEC-145، 2026-11-17؛ وقبلها STD-1.0.15: تسليم التقارير للبيئات في 28-ح، DEC-143، 2026-11-17؛ وقبلها STD-1.0.14: متغيرات أول إجراء الفورم في 28-هـ، DEC-142، 2026-11-17؛ وقبلها STD-1.0.13: حقول المراجعة CGU$USER في 28-ط، DEC-139، 2026-11-17؛ وقبلها STD-1.0.12: الماستر والديتيل اللي بيتعدّل في 28-ط، DEC-136، 2026-11-17؛ وقبلها STD-1.0.11: زراير الصف وفحص كل الصفحات في 28-ط، DEC-134، 2026-11-17؛ وقبلها STD-1.0.10: شاشات القوايم اللي فيها حفظ، 28-ط، DEC-133، 2026-11-17؛ وقبلها STD-1.0.9: أسماء الداتابيز والـ program units وكومنتات الـ RDF في باكدج ARD، 28-ح، DEC-132، 2026-11-17؛ وقبلها STD-1.0.8: فحص أعمدة ARD والـ lexical في 28-ح، DEC-131، 2026-11-17؛ وقبلها STD-1.0.7: تقارير الوظايف 28-ح والحفظ قبل السؤال في 28-د، DEC-128، 2026-11-17؛ وقبلها STD-1.0.6: قواعد DCLN2210 في القسم ثامناً / ستاندرد 28، DEC-117، 2026-11-16؛ وقبلها STD-1.0.5: القوايم وMODULE_ID وأقسام التقارير من نسخة Downloads 1.0.14 DEC-020، ورقم قرار `Downloads DEC-...` يخص سجل Downloads في `Reports_Reference/`؛ أنماط سؤال المستخدم DEC-007، وفتح شاشة من الإجابة DEC-008، وتعميمهم في باكدج مشترك وJS على Page 0 DEC-009، والأبلكيشن الأساسي f202604 DEC-013).
> المصدر: نسخة `From_standards` أساسًا، ومعاها ملحق WVR1010 وتوقيعات 21.2 من نسخة `From_FORMS_TO_APEX_STANDARDS`، وحسم التعارضات CF-01..CF-15 في الجدول تحت. النسختين الأصليتين بيفضلوا زي ما هم كمصدر بس.
> لو أي نص هنا اتعارض مع نسخة من النسختين القديمتين، الملف ده هو اللي بيتطبق.
> بيتطبق معاه `APPROVED_ADDENDA.md` (UI-BTN-001، DEC-UI-001): كل أزرار الإجراءات بنفس العرض والارتفاع والـ padding والخط والأيقونة، والقيم في الـ Theme Style. ده بيكمّل ستاندرد 13 و 22 (العرض كمان موحد، مش الارتفاع بس).

### حسم التعارضات (DEC-005)

| المعرف | الموضوع | القرار | المكان في الملف ده |
|---|---|---|---|
| CF-01 | مفتاح السجل في Page 0 | `P0_PAGE_PK`، والـ parameter `I_P0_PAGE_PK` | 14، 19-ز |
| CF-02 | اللودر | مفيش لودر خالص، و`forms-apex.js` بيتشال | 23 |
| CF-03 | ريجون الوظائف | Classic Report بـ Badge List stacked، `600x400` | 21 |
| CF-04 | `ADJ_FUNS` لما الفورم `NULL;` | `ENABLE_ALL_FUNS(I_P<page>_MODULE_ID)`، ممنوع `RETURN NULL` | 21 |
| CF-05 | `ADJ_FUNS` لصف الديتيل | function واحدة بكود الفورم و parameters، مفيش `ADJ_FUNS_ROW` | 21 |
| CF-06 | `SELECT ... INTO` من غير handler | `NO_DATA_FOUND` بيرفع رسالة عربي ويوقف (زي Forms اللي كان بيوقف الـ trigger) | 19 |
| CF-07 | قراءة الـ items في الباكدج | parameters `I_<ITEM>` / `IO_<ITEM>`، ممنوع `v()` (استثناء `Z_LOAD_ITEMS` في DCLN2210 بس) | 3، 19، 19-ب، 19-هـ |
| CF-08 | AJAX | ممنوع Ajax Callback للشغل العادي. مسموح Native `ON_DEMAND` بس لبروتوكول سؤال التأكيد وقت الحفظ، ومش جوه Before Page Submit، وprocess `ADJ_FUNS` في الأبلكيشن لقايمة الوظايف (UI-FUN-014) | 1، 19-ب، الملحق |
| CF-09 | قراءة السجل في `EXEC_FUNS` | بأعمدة الـ PK مش ROWID، و`FORMS_DDL('COMMIT')` ← `COMMIT;` | 2، 19-أ |
| CF-10 | ربط الديتيل بالماستر | `JoinCondition` من الـ XML على items الماستر، والـ FK في `MASTER KEYS` من items الماستر | 7 |
| CF-11 | زرار «رجوع» | موجود في كل الشاشات (Sequence 70) | 13 |
| CF-12 | الألوان | جدول الألوان المعتمد في 26 | 13، 22، 26 |
| CF-13 | المرجع والـ IDs | IDs الثيم والـ templates ونسخة التصدير من `f202604.sql` (كانت `f202466_LAND_PROD_DGA.sql` لحد DEC-013) | 22 |
| CF-14 | ترتيب زرار الوظائف | 60 | 13، 21 |
| CF-15 | الكومنتات | بيزنس بس، ممنوع `[APEX]` | 19-ج، 19-د |

---

## القاعدة الأساسية: البيزنس ما يتغيرش

- نفس الشروط والحسابات والـ queries والرسائل وترتيب الخطوات زي الفورمز بالظبط.
- التغيير الوحيد المسموح هو اللي لازم عشان الكود يشتغل في APEX:
  - أسماء الـ items: `:BLOCK.ITEM` ← `:P2151_ITEM` في الماستر، و `:COLUMN` في الـ IG.
  - الـ built-ins الخاصة بالفورمز: `MESSAGE` + `RAISE FORM_TRIGGER_FAILURE` ← `raise_application_error` أو `apex_error.add_error`.
- أي اقتراح تحسين (join بدل function، query تقيلة بتتكرر لكل صف...) يتكتب في ملخص التحويل **كاقتراح بس** ومايتطبقش.
- أي كود ما ينفعش يتنقل حرفياً يتعلّم عليه في الملخص، من غير تغيير بصمت.

---

## أولاً: الـ Triggers والحفظ

### 1. الـ Triggers تتحول Processes

كل PRE/POST trigger في الـ XML يبقى process بنفس اسمه، قبل أو بعد الـ DML process، في الفورم وفي كل Interactive Grid.

| الترتيب | Process | الماستر: الشرط | الـ IG: الشرط |
|---|---|---|---|
| 10 | PRE-INSERT | `P0_PAGE_PK` فاضي | `:APEX$ROW_STATUS = 'C'` |
| 20 | PRE-UPDATE | `P0_PAGE_PK` مليان + Request `SAVE` | `:APEX$ROW_STATUS = 'U'` |
| 30 | PRE-DELETE | Request `DELETE` | `:APEX$ROW_STATUS = 'D'` |
| 40 | DML الجاهز | — | — |
| 50 | POST-INSERT | `P0_PAGE_PK` فاضي | `:APEX$ROW_STATUS = 'C'` |
| 60 | POST-UPDATE | `P0_PAGE_PK` مليان + Request `SAVE` | `:APEX$ROW_STATUS = 'U'` |
| 70 | POST-DELETE | Request `DELETE` | `:APEX$ROW_STATUS = 'D'` |

- **الستة دول ثوابت في كل بلوك** (الماستر وكل grid)، **حتى لو الفورم مافيهوش الـ trigger** أو البلوك مش بيسمح بالإضافة / الحذف:
  - الماستر: process بينادي procedure في الباكدج بنفس الاسم، ولو مفيش كود في الفورم الـ procedure `NULL;` وفوقه كومنت «مفيش X في بلوك Y في الفورم: مكانه جاهز لو اتضاف كود».
  - الـ grid: process على الصفحة كودها `null;` وأول سطر كومنت بنفس المعنى.
  - لو الـ trigger موجود بكود بس مابيشتغلش في الشاشة (زي PRE-INSERT في بلوك مش بيسمح بالإضافة)، الكومنت بيقول كده والكود بيتنقل لو ليه لازمة.

- **التسمية في الماستر:** اسم الـ trigger زي ما هو، مثلاً `PRE-INSERT`.
- **التسمية في الـ IG:** اسم الريجون + اسم الـ trigger **دايماً** حتى لو فيه grid واحد، مثلاً `EMP_DETAILS PRE-INSERT`.
- **مراجعة الـ triggers قبل التسليم:** كل trigger في الـ XML فيه كود (فورم، بلوك، item) بيتحط في جدول في الملخص: اتحول فين (process / DA / validation / procedure في الباكدج) أو ليه اتشال (زي `KEY-LISTVAL` بتاع الـ CGAP ← Popup LOV، أو زرار التولبار ← Page 0). مفيش trigger بكود يفضل من غير مكان أو سبب مكتوب، والشاشة بتتصلح لو لقيت trigger ناقص.
- **triggers الفورم اللي مالهاش زرار ولا حقل** بتتحول كده، ومش بتتساب حتى لو شكلها كود شاشة:
  - `WHEN-WINDOW-ACTIVATED` ← process في Before Header بعد `WHEN-NEW-RECORD-INSTANCE` من غير شرط، لأن كل مرة الصفحة بتتعرض زي ما الشباك بيرجع بعد شاشة تانية أو رسالة.
  - `WHEN-TIMER-EXPIRED` ← التايمر بيتسجل في الباكدج (`CREATE_TIMER` / `SET_TIMER` / `FIND_TIMER` / `DELETE_TIMER` بيشتغلوا بجد ويتحفظوا مع حالة الشاشة) و `GET_APPLICATION_PROPERTY(TIMER_NAME)` بيرجع اسمه:
    - تايمر مدته ثانية أو أقل اتعمل في الطلب ← بيشتغل في آخر نفس الـ process / الـ DA.
    - تايمر لسه شغال ← بيرجع للصفحة، والـ JS بيرفع Custom Event بعد مدته و DA بـ FOS بينادي `WHEN_TIMER_EXPIRED` في الباكدج.
    - تايمر شغلته بس إنه يبدل لون حاجة كل ثانية (زي لوجو بيلمع) ← CSS animation في الصفحة من غير ما يروح للسيرفر.
  - `WHEN-NEW-ITEM-INSTANCE` على مستوى البلوك ← بيشتغل في آخر كل process في Before Header وكل DA (زي التنقل بين الحقول في Forms)، مش في الحفظ.
  - جزء `PRE-QUERY` اللي بيستعلم عن سجل من `:GLOBAL` (زي `EXEC_QUERY_NOW`) ← جوه `EXECUTE_QUERY` في الباكدج، لأن شاشة البحث مش بتغطيه.
- **مفيش AJAX:** ممنوع process بنقطة `Ajax Callback` و `apex.server.process` في الـ JS. الشغل على السيرفر بيبقى processes الصفحة (Before Header / After Submit / Validations) والـ DAs بـ FOS Execute PL/SQL (ستاندرد 5 / 20) بس.
  - **الاستثناء الوحيد:** Native `ON_DEMAND` كوسيلة نقل لبروتوكول سؤال التأكيد وقت الحفظ (`CONFIRM` جوه PRE-INSERT / PRE-UPDATE)، والبيزنس بيفضل في باكدج الشاشة والـ DML الجاهز. ممنوع جوه Before Page Submit. التفاصيل في الملحق (Forms Alert).
- processes الـ IG مربوطة بـ **Editable Region = الـ grid** فبتشتغل على كل صف اتغير.
- بعد الإضافة: `P0_PAGE_PK` يتملا بالـ PK الجديد فالشاشة تتحول لوضع التعديل.
- **أي رقم بيتولد أوتوماتيك** (max+1، sequence، أو أي رقم بيتحسب) بيتعمل في **PRE-INSERT** بس، في الفورم وفي الـ grid. مش في Default ولا Computation ولا DA ولا WHEN-VALIDATE-ITEM.
  - **الفورم:** الإجراء في الباكدج بيرجع الرقم كـ `OUT` والـ process بيربطه بالـ item مباشرة، مثلاً `DCLN2150.PRE_INSERT(:P2151_GRP_ID);`. **ممنوع** `apex_util.set_session_state` جوه الباكدج، لأنه مش مضمون يوصل لـ Process form فيدخل الرقم NULL (`ORA-01400`).
  - **الـ grid:** الرقم بيتولد في **process لوحدها** اسمها `<REGION> <COLUMN>` (مثلاً `WVR_ITEMS ITEM_SER_NBR`):
    - Editable Region = الـ grid، Sequence **قبل** process الحفظ (Save Interactive Grid Data) وبعد الـ PRE-INSERT.
    - Server-side Condition (PL/SQL Expression): `:APEX$ROW_STATUS IN ('C', 'U')` بس، عشان تشتغل في الإضافة والتعديل ولو الصف القديم رقمه فاضي، ومتشتغلش في الحذف. و**مش مربوطة بأي زرار** (When Button Pressed فاضي).
    - الكود: لو العمود فاضي `SELECT MAX(...) + 1 INTO :COL`، وبعدين لو لسه NULL يبقى 1:

```sql
IF :ITEM_SER_NBR IS NULL THEN
	SELECT MAX(ITEM_SER_NBR) + 1 INTO :ITEM_SER_NBR
	  FROM WVR_ITEMS
	 WHERE WVR_PORT_CD = L_W.PORT_CD AND WVR_SEQ_NBR = L_W.SEQ_NBR AND ISSUED_DT = L_W.ISSUED_DT;
END IF;

IF :ITEM_SER_NBR IS NULL THEN
	:ITEM_SER_NBR := 1;
END IF;
```

    - العمود مقفول على الشاشة بشرط `:REQUEST is null` مش `Always` (ستاندرد 7)، فالقيمة بتدخل الـ INSERT.
    - **لو كود الـ PRE-INSERT بتاع الـ grid بيستخدم الرقم الجديد** (زي `ADD_ACTIVITY` بمفتاح فيه المسلسل في REPR1200): process الرقم بتتحط **قبل** `<REGION> PRE-INSERT` مش بعده، عشان الرقم يبقى موجود وقت ما الكود يستخدمه زي الفورم. الشرط والكود زي ما هم.
  - الـ item أو العمود ده مقفول ومش Required (قاعدة 8).

- **أي قائمة (Popup LOV / Select List) بترجع قيمتها في عمودها هي بس (الـ ID)**، في الفورم وفي الـ grid:
  - القائمة **بترجع الـ ID وبتعرض الاسم** في نفس الحقل (Return = ID، Display = الاسم)، فالمستخدم بيشوف الاسم على طول.
  - الـ DA بتاع تغيير القائمة (WHEN-VALIDATE-ITEM / WHEN-LIST-CHANGED) **من غير Items to Return**، وبيعمل validation بس.
  - **ممنوع** القائمة أو الـ DA بتاعها يملوا item أو عمود تاني (اسم المستخدم مثلاً). الاسم بيظهر من POST-QUERY في الفورم، ومن الـ query في الـ grid بعد الحفظ.
  - لو الفورم كان بيحسب قيمة تانية مع تغيير القائمة (زي مستوى التوزيع)، الحساب بيتنقل لـ PRE-INSERT / PRE-UPDATE.
  - السبب: FOS في الـ grid ما بيعرفش يرجع لعمود (`ORA-20001: Item ... not found`).

### 2. الـ DML الجاهز بتاع APEX بس

- الفورم: `Form - Automatic Row Processing (DML)`.
- كل IG: `Interactive Grid - Automatic Row Processing (DML)`.
- الفورم: `Target Type = Region Source`. الـ IG: `Target Type = Table / View` باسم جدول الـ grid (ستاندرد 7). و Lost Update Detection مفعّل، و Return Primary Key(s) after Insert مفعّل.
- **ممنوع** أي PL/SQL يدوي فيه `CASE :APEX$ROW_STATUS WHEN 'C' THEN INSERT ...` أو `INSERT / UPDATE / DELETE` على جدول الريجون.
- `:APEX$ROW_STATUS` يُستخدم بس كـ **شرط** على processes الـ PRE/POST.
- أي `ON-INSERT` / `ON-UPDATE` / `ON-DELETE` في الفورمز بيعمل DML مخصوص: يتعلّم في الملخص ويتسأل عليه قبل التحويل.
  - **`ON-DELETE` في بلوك grid بيعمل حذف منطقي** (`UPDATE ... SET SOFT_DLTD_DT = SYSDATE` بدل `DELETE`): process على الـ grid اسمها `<REGION> ON-DELETE` بشرط `:APEX$ROW_STATUS = 'D'` فيها نفس كود الفورم بالظبط، بعد `<REGION> PRE-DELETE` وقبل الحفظ. و process الحفظ (`Save Interactive Grid Data`) شرطها `:APEX$ROW_STATUS in ('C','U')` عشان الـ DML الجاهز ما يمسحش الصف فعلاً. ده الاستثناء الوحيد للـ UPDATE اليدوي على جدول الريجون، لأنه كود الفورم نفسه، ويتكتب في الملخص.
- **الحذف المنطقي في الماستر** (`KEY-DELREC` بيعلّم السجل محذوف ويعمل `COMMIT_FORM` بدل `DELETE_RECORD`): process اسمها `KEY-DELREC` على Request `DELETE` بتنادي procedure في الباكدج بنفس الكود، بترجع قيمة عمود الحذف (مثلاً `SOFT_DLTD_CD := 1`) و hidden item `P<page>_SOFT_DEL := 1`، وتغيّر الـ Request لـ `SAVE` (`APEX_APPLICATION.G_REQUEST := 'SAVE'`) فـ PRE-UPDATE / POST-UPDATE بيشتغلوا زي الفورم. `Process form` بتاع الحفظ شرطه `P<page>_SOFT_DEL is null`، وفيه `Process form ... - DELETE` تاني (نفس الإعدادات، Update) شرطه `P<page>_SOFT_DEL = '1'` ورسالته «تم الحذف بنجاح»، وبعده `P0_PAGE_PK := null` عشان الشاشة ترجع وضع إضافة.
- **الاستثناء الوحيد: الوظايف** (`EXEC_FUNS`، ستاندرد 21). الوظيفة في الفورم بتعدل السجل وتعمل `COMMIT` لوحدها، فبتتعمل في الباكدج كده: السجل يتقري في record (`%ROWTYPE` بالـ PK بتاع الجدول، ولصف ديتيل: أعمدة الـ Relation + المسلسل) ← فرع الوظيفة بيعدل الـ record ← `PRE-UPDATE` بتاع البلوك (نفس الكود على الـ record) ← `UPDATE ... WHERE <أعمدة الـ PK> = ...` (مش ROWID) بالأعمدة اللي البلوك بيعدلها (`TABLE USAGES ... UPD`). ممنوع أي `COMMIT` في الباكدج (APEX بيعمل commit بعد الـ AJAX)، إلا `FORMS_DDL('COMMIT')` اللي بيتحول `COMMIT;` (ستاندرد 19-أ). ويتكتب في الملخص.

### 3. مكان الكود

| الكود | المكان |
|---|---|
| الماستر (PRE / POST / POST-QUERY / Validations / WHEN-VALIDATE-ITEM / الوظائف) | الباكدج، والـ process سطر واحد بيندهه |
| الـ IG (PRE / POST / Validations / WHEN-VALIDATE-ITEM) | على الشاشة نفسها جوه الـ process أو الـ validation أو الـ DA |
| POST-QUERY بتاع الـ IG | function في الباكدج بنفس الكود، بتتنادى من query الـ grid |

- **أي `where` فيها `PORT_CD` بتاخد `P_CURR_PORT_CD`** (الـ application item بتاع الجمرك الحالي)، مش الـ item اللي على الشاشة:
  - في الـ SQL والـ PL/SQL على الصفحة (query الـ IG، الـ LOV، الـ validations، الـ processes، الـ DAs): `:P_CURR_PORT_CD`.
  - جوه الباكدج: parameter `I_P_CURR_PORT_CD` (ستاندرد 19-هـ)، مش `v()`.
  - لو function بتاخد `P_PORT_CD` كـ parameter، اللي بينادي عليها يبعت `:P_CURR_PORT_CD`.
  - ده بيشمل شاشة البحث والـ LOVs اللي بتجيب مستخدمين الجمرك.
  - الـ item بتاع `PORT_CD` على الشاشة بس عشان يتعرض ويتحفظ في الـ DML، وقيمته جاية من `P_CURR_PORT_CD`.

---

## ثانياً: الـ Validations والـ POST-QUERY

### 4. Required والـ Validations

- Required في الفورمز ← `Value Required = Yes` على نفس الـ item أو العمود.
- كود بيعمل raise على item ← Validation من نوع `PL/SQL Function Body (returning Error Text)` بنفس اللوجيك ونفس الرسالة.
- الماستر: `Associated Item` = نفس الـ item.
- الـ IG: `Editable Region` = الـ grid، و `Associated Column` = نفس العمود.
- التسمية: `ITEM_NAME VALIDATION` في الماستر، و `REGION_NAME COLUMN_NAME VALIDATION` في الـ IG.
- **الـ IG validation بيتعمل لما القيمة تتغير بس**، زي `WHEN-VALIDATE-ITEM` في الفورم: الـ validation بيتنفذ على كل صف `C` أو `U`، فالـ function في الباكدج بتاخد `I_ROWID` وتقرا القيمة المحفوظة (`SELECT ... WHERE ROWID = I_ROWID`)، ولو هي هي ترجع `NULL` من غير ما تتحقق. ده عشان صف قديم تاريخه عدّى (مثلاً `< تاريخ اليوم`) ما يمنعش حفظ تعديل في عمود تاني.
- إعدادات الـ IG validation: `p_tabular_form_region_id` = الـ grid، و `p_associated_column` = العمود، والشرط `:APEX$ROW_STATUS in ('C','U')`.

### 5. WHEN-VALIDATE-ITEM كـ Dynamic Action

نفس الـ validation بيتعمل كمان كـ DA عشان يتحقق أول ما القيمة تتغير، زي سلوك الفورمز. الـ validation العادي بيفضل موجود كحماية عند الـ Submit.

1. Event: `Change` على الـ item أو العمود.
2. `FOS - Execute PL/SQL Code` بنفس الكود، و `Items to Submit` = الـ item نفسه وأي items الكود بيقرأها.
3. لو فيه خطأ: `FOS - Message Actions` يعرضه inline على الـ item، والـ focus يرجع عليه.
4. لو الـ trigger بيملا items تانية: تتضاف في `Items to Return`.

- التسمية: `ITEM_NAME WHEN-VALIDATE-ITEM` في الماستر، و `REGION_NAME COLUMN_NAME WHEN-VALIDATE-ITEM` في الـ IG.
- الـ DA بتاع عمود الـ IG: `Selection Type = Column(s)` (`p_triggering_element_type => 'COLUMN'`) على الـ grid، و Items to Submit فيها `ROWID` والأعمدة اللي الكود بيقراها.
- **`POST-CHANGE` اللي بيحسب قيمة بتتحفظ** (زي نوع التعديل `UPDT_TYPE` حسب الحقول اللي اتغيرت): الحساب بيتنقل لـ PRE-UPDATE في الباكدج بمقارنة القيم الجديدة بالقيم المحفوظة في الداتابيز (`SELECT * INTO O ... WHERE <PK>`)، بنفس ترتيب الـ items في الفورم، لأن APEX ما عندوش حدث «القيمة اتغيرت من الداتابيز». الجزء اللي بيعرض رسالة بس بيفضل DA.

### 6. POST-QUERY

| المكان | التطبيق |
|---|---|
| الماستر | Process اسمه `POST-QUERY` في Pre-Rendering بعد `Initialize form`، شرطه `P0_PAGE_PK` مليان، والكود في الباكدج |
| الـ IG | الكود زي ما هو في function في الباكدج، بتتنادى من query الـ grid والقيم بتتبعت parameters |

```sql
SELECT e.*,
       GRP_MAINT.EMP_DETAILS_POST_QUERY(e.emp_id) AS emp_name
  FROM grp_emps e
 WHERE e.group_id = :P0_PAGE_PK
```

- الـ items والأعمدة اللي بيملاها POST-QUERY: `Query Only = Yes` عشان الـ DML ما يحفظهاش.

---

## ثالثاً: شكل الشاشة

### 7. الماستر ديتيل

> **القاعدة الأساسية: الربط بين الجداول بياخد الـ Relation من ملف الـ XML، في الشاشات وفي الباكدجات.**
> - **المصدر:** `<Relation ... JoinCondition="MASTER.COL = DETAIL.COL AND ..." DetailBlock="...">` في الـ XML. الأعمدة والترتيب زي ما هم، من غير ما نخمّن ولا نضيف شرط.
> - **الشاشة (ماستر Form ← ديتيل IG):** الـ WHERE بتاع كل IG ديتيل = الـ JoinCondition، وعمود الماستر بيتبدل بالـ page item بتاعه (`DETAIL.COL = :P<page>_COL`)، والـ items في Items to Submit.
> - **الشاشة (ماستر IG ← ديتيل IG):** الـ IG الديتيل بـ **`Master Region`** = الـ IG الماستر، وكل عمود في الـ JoinCondition عمود الديتيل بتاعه **`Master Column`** = عمود الماستر المقابل (`p_parent_column_id`)، من غير WHERE بـ bind في الـ query. الماستر IG لازم PK بتاعه (ROWID) موجود، وأعمدة الربط في الماستر موجودة في الـ query (Hidden لو مش ظاهرة).
> - **الباكدج:** أي SELECT / UPDATE / DELETE / COUNT على صفوف الديتيل بيستخدم نفس أعمدة الـ JoinCondition (من record الماستر، زي `l_w.PORT_CD` / `G_W.SEQ_NBR`)، والصف الواحد بالـ PK بتاع جدوله (أعمدة الـ Relation + باقي الـ PK)، مش `P_ROWID`.
> - **PK الـ IG (الجريد) = `ROWID`** (عمود Hidden أول عمود في الـ query، `p_is_primary_key = Yes`)، وأعمدة PK الجدول أعمدة عادية. الـ ROWID ده للجريد بس (الحفظ والـ lost update)، والـ WHERE والكود اللي بيدور على صف بالـ Relation والـ PK.
> - **ممنوع** ربط الديتيل بالماستر عن طريق ROWID (subquery `W.ROWID = :P0_PAGE_PK`)، والماستر نفسه بيفضل يتفتح بـ `P0_PAGE_PK` (ستاندرد 14).

- البلوك الأول ← **Form Region** فوق.
- البلوكات الديتيل ← **Interactive Grid** لكل بلوك.
- **ديتيلين أو أكتر:** في **Region Display Selector** (Region CSS Classes = `cg-rds`)، واسم التاب = اسم البلوك، والـ IGs بـ Template `Interactive Report`.
- **ديتيل واحد بس: مفيش Region Display Selector خالص.**
  - الـ IG بيبقى ريجون لوحده بـ Template **`Standard`** (عنوانه = اسم البلوك ظاهر في الهيدر)، و Template Options = `Remove Body Padding` (`t-Region--noPadding`)، و CSS Classes = `cg-card cg-grid`، و Start New Row = Yes.
  - السبب: الـ RDS بتاب واحد بيستخبى، فالعنوان مش بيظهر، والـ IG بيتحسب عرضه غلط (بيطلع نص الصفحة وفوق الهيدر مسافة فاضية).
- **أعمدة الـ IG (`create_region_column`) تيجي في الـ export بعد ريجون الـ IG على طول، من غير أي ريجون تاني بينهم** (لا Classic Report زي `FUNCS` ولا page plug). الـ API بتربط العمود بآخر ريجون اتعمل، فلو جه ريجون في النص الأعمدة بتتربط بيه، والـ IG بيطلع من غير أعمدة: الجريد يقع بـ `ORA-01403` في `WWV_FLOW_INTERACTIVE_GRID`، والـ DA على عمود يقول `Interactive Grid Column '...' specified for Dynamic Action ... does not exist` (`APEXDEV.IG.COLUMN_NOT_EXISTS`). أي ريجون بعد الـ IG يتعمل بعد الـ `ig_report_column` بتاعته. الفحص: `igorder.py` على الصفحة والأبلكيشن كله لازم يطلع 0.
- **كل region column في الـ IG ليه `create_ig_report_column` في الـ report view، ومنهم `APEX$ROW_ACTION` و `APEX$ROW_SELECTOR`** (display_seq 0 و 1، Visible)، زي الجريد اللي شغال في الأبلكيشن. عمود من غير report column بيوقع الريجون وهو بيترسم بـ `ORA-01403` في `WWV_FLOW_INTERACTIVE_GRID`. الفحص: عدد `create_region_column` = عدد `create_ig_report_column` لكل grid.
- **ربط الـ IG (الـ WHERE بتاع الديتيل) = الـ `JoinCondition` بتاع الـ `<Relation>` في الـ XML زي ما هو**، وعمود الماستر بيتبدل بالـ page item بتاعه (والتاريخ الهجري بـ `to_date(..., 'YYYY-MM-MI')`)، والـ items دي في Items to Submit بتاع الـ IG:

  ```sql
  -- XML: WAIVERS.WVR_SEQ_NBR = WVR_ITEMS.WVR_SEQ_NBR AND WAIVERS.ISSUED_DT = WVR_ITEMS.ISSUED_DT AND WAIVERS.WVR_PORT_CD = WVR_ITEMS.WVR_PORT_CD
   where WVR_SEQ_NBR = :P1010_WVR_SEQ_NBR
     and ISSUED_DT   = to_date(:P1010_ISSUED_DT, 'YYYY-MM-MI')
     and WVR_PORT_CD = :P1010_WVR_PORT_CD
  ```

  - **ممنوع** subquery على الماستر بـ `ROWID = :P0_PAGE_PK` في الـ WHERE.
  - حتى لو `P0_PAGE_PK` شايل جزء من PK الماستر (زي `GRP_ID` في DCLN2150)، الربط بـ items الماستر حسب الـ Relation (`GRP_ID = :P2151_GRP_ID and PORT_CD = :P2151_PORT_CD`)، مش `:P0_PAGE_PK` و `:P_CURR_PORT_CD`. أعمدة الـ FK `Hidden` و Default = item الماستر.
- **PK الجدول** (للكود اللي بيدور على صف، مش للـ IG: الـ IG بـ ROWID). مصدره بالترتيب:
  1. الـ XML: الـ program unit `CGUV$CHK_<PK>` (الـ cursor بتاعه على أعمدة الـ PK، زي `CGUV$CHK_IG_PK` ← `USER_ID + PORT_CD + GRP_ID`)، أو رسايل `constraint_name = '<X>_PK'` في `CGTE$...`، أو الـ item اللي `UpdateAllowed=false` مع أعمدة الـ Relation (زي `DCLTN_TYPE_ID`).
  2. الداتابيز (`USER_CONS_COLUMNS` بتاع الـ constraint نوع `P`).
  3. لو مفيش: أعمدة الـ Relation + المسلسل اللي الفورم بيحدد بيه الصف (زي `ITEM_SER_NBR`).
  - عمود PK بيتملا في process (`MAX + 1`): Read Only بشرط `:REQUEST is null` مش `Always` (زي ما تحت)، وعمود PK بيختاره المستخدم: Read Only لو `:<COL> is not null` فمايتعدلش بعد الحفظ.
  - أي كود بيقرا أو يعدل صف الديتيل (Process أو Validation أو DA أو الباكدج) بيستخدم الـ PK ده: `WHERE <أعمدة الـ Relation> = <الماستر> AND ITEM_SER_NBR = :ITEM_SER_NBR`، والـ validations بتاخد `:ITEM_SER_NBR` مش `:ROWID`، و«صف جديد» = المسلسل فاضي.
- أعمدة الـ FK (زي `PORT_CD` و `GRP_ID`) بتتملا على السيرفر في Process للـ IG اسمه `<BLOCK> MASTER KEYS` (`Sequence = 1`، شرط `:APEX$ROW_STATUS = 'C'`) من items الماستر حسب الـ `JoinCondition`: `:PORT_CD := :P2151_PORT_CD; :GRP_ID := :P2151_GRP_ID;` (مش `:P0_PAGE_PK`). الـ Default بتاع الـ IG بيتحسب في المتصفح، والـ application item (`P_CURR_PORT_CD`) مش موجود في الصفحة، فالعمود بيتسجل فاضي والصف ما يرجعش بعد الحفظ (`ORA-0000 ... Set column attribute 'Query Only' to Yes`).
- **Query الـ IG فيها أعمدة الجدول بس** (`ROWID` + أعمدة الجدول)، من غير أي function أو subquery:

  ```sql
  select ROWID, PORT_CD, GRP_ID, USER_ID, REC_STATUS
    from INSPTR_GRPS
   where GRP_ID  = :P2151_GRP_ID      -- Relation CGFK$IG_DG_FK
     and PORT_CD = :P2151_PORT_CD
  ```

  - أي قيمة مش من الجدول (اسم، عدد، حالة محسوبة) بتبقى عمود في الـ IG بـ `Source Type = SQL Expression` قايم على الـ function أو الـ subquery، مثلاً `DCLN2150.INSPTR_GRPS_PQ_ANAME(:P_CURR_PORT_CD, USER_ID)`. ده Query Only تلقائي.
  - السبب: الأعمدة المحسوبة جوه الـ query بتطلع `ORA-01733: virtual column not allowed here` في الحفظ (بيظهر للمستخدم `ORA-0000 ... Set column attribute 'Query Only'`).
- **عمود الـ IG اللي بيتملا في process (PRE-INSERT / PRE-UPDATE)** زي المسلسل (`MAX + 1`) أو التواريخ المحسوبة: **ممنوع** `Read Only = Always`، لأن APEX بيشيله من الـ INSERT/UPDATE فالقيمة اللي الـ process حطها ما بتتحفظش (`ORA-01400: cannot insert NULL into (...ITEM_SER_NBR)`).
  - بدلها: Read Only بشرط `PL/SQL Expression` = `:REQUEST is null` (مقفول على الشاشة، ومفتوح وقت الحفظ فبيدخل الـ DML).
  - `Read Only = Always` بس للأعمدة اللي مش بتتحفظ أصلاً (Query Only / SQL Expression).
- Process الحفظ بتاع الـ IG (`Save Interactive Grid Data`): **`Target Type = Table / View`** و Table Name = جدول الـ grid (`p_attribute_01 => 'TABLE'`، `p_attribute_03 => '<TABLE>'`)، والـ PK هو عمود **`ROWID`** بتاع الـ IG.
  - **ممنوع** `Region Source`: لو query الـ grid فيها where بـ subquery أو bind (`:P0_PAGE_PK`) أو `order by`، الحفظ بيضرب `ORA-0000: normal, successful completion ... Set column attribute 'Query Only'` (الـ DML على الـ query بيلاقي 0 صفوف).
  - الـ query أعمدة الجدول بس، والمحسوب أعمدة `SQL Expression` Query Only.
- الـ IGs ما تظهرش إلا لو `P0_PAGE_PK` مليان.
- ديتيل الديتيل (IG تحت IG): في نفس التاب تحت الـ grid بتاعه، ومربوط بـ `Master Region` و `Master Column` لكل عمود في الـ JoinCondition (فوق).
- زرار **Save** في toolbar الـ IG يتشال (Attributes ← Toolbar ← Buttons)، والحفظ من Page 0.

- **ترتيب أول صف في الفورم:** أول item هو الجمرك، وبعده باقي أعمدة الـ PK اللي ظاهرة في الـ XML (زي رقم المجموعة)، وبعدها باقي الـ items.
- **الجمرك item واحد:** الـ `PORT_CD` اللي ظاهر في الشاشة (فورم أو grid) بيبقى Popup LOV قايمة على الـ query دي بالحرف، بترجع `PORT_CD` وبتعرض `الرمز-اسم المنفذ`، و**مقفول دايماً** (`Read Only = Always`). **ممنوع** item أو عمود منفصل لاسم المنفذ (`PORT_NAME`): لو موجود في الفورم القديم يتشال، والاسم بيظهر من اللستة بس:

  ```sql
  SELECT SDP.PORT_CD || '-' || SDP.PORT_NAME PORT_NAME,
         SDP.PORT_CD PORT_CD
    FROM SD_PORTS SDP
  ```

### الشكل المعتمد (ملخص سريع، التفاصيل في كل ستاندرد)

| الحاجة | المعتمد |
|---|---|
| الفورم | كارت واحد `zatca-forms cg-form cg-card`، **4 items في السطر**، من غير كروت أقسام |
| السويتشات | لـ «أيوه / لأ» بس، وكلها جنب بعض في آخر سطر. الاختيار بين قيم ليها أسماء ليستة في مكانه (UI-LST-001) |
| الخط | **12px** في الشاشة كلها (أقل حد في UI/UX Pro Max)، عناوين الكروت 13px، **عنوان الهيدر 14px** bold |
| الهيدر | قصير (padding `12px 20px`)، gradient كحلي، أيقونة 32px جنب العنوان، وعدادات على الشمال |
| ريجون الأزرار | مش ظاهر خالص، الأزرار بس، وكلها ملونة (حفظ وتعديل أخضر، حذف أحمر، الوظائف رمادي غامق، مسح كحلي، بحث أزرق) وأيقونة واحدة في كل زرار |
| الجريد | شكل بس من غير تغيير أي إعداد أو أكشن، الحالة كبسولة (أخضر / أحمر / برتقالي)، والتولبار بتاع APEX بالبحث موجود |
| الليستة | 800×400، وفتحها ما يشغلش أي لودر |
| اللودر | **مفيش** لودر خالص، ومفيش spinner ولا overlay بتوع APEX (ستاندرد 23) |

### 8. شكل الـ item

- **4 items في السطر** على الكمبيوتر (`Column Span = 3`)، والـ hidden مش داخلة في العد.
- **الفورم كارت واحد** (`zatca-forms cg-form cg-card`) والـ items كلها جواه جنب بعض. **ممنوع** تقسيم الفورم لكروت أقسام (Sub Regions جوه الفورم)، المستخدم رفضها.
- **الملاحظات** (`NOTES` / `REMARKS` / `COMMENTS` / ملاحظات): آخر سطر لوحدها، `Textarea`، عرض كامل، حوالي 4 سطور.
- **الـ label** فوق الحقل، والـ required عليه نجمة.
- **حجم الخط 12px** في الشاشة كلها (ممنوع أقل من 12، قاعدة UI/UX Pro Max): الـ labels والحقول والأزرار والجريد والليستة والتنبيه. عناوين الكروت 13px bold، و**عنوان الهيدر 14px bold** (ثابت في كل الشاشات).
- **الأيقونة جوه الحقل** على أوله (يمين)، رمادي `#64748B` 15px ولونها بيبقى أزرق `#1496D8` وانت بتكتب، من غير مربع لوحدها. الليستة (Popup LOV / Select) فيها كمان سهم لتحت على آخر الحقل (شمال). الأيقونة حسب **معنى** الحقل من الجدول، ولو مالوش معنى واضح حسب **نوع** الـ item (جدول الأنواع تحته). الـ Switch من غير أيقونة.
  - بتتعمل بـ **Post Text** = `<span class="cg-ic fa fa-..." aria-hidden="true"></span>`، والـ CSS في الـ Theme Style بيدخلها جوه الحقل. ممنوع CSS خاص بالشاشة أو بـ ID item.
- **لون الحقل بيقول للمستخدم يكتب فيه ولا لأ:**
  - أي item **مش هيتعدل** (Read Only دايماً أو بشرط، أو PK في وضع التعديل): خلفية رمادي فاتح `#F1F4F9` وإطار متقطع، بنفس شكل ليستة "رئيس المجموعة".
  - أي item **هيكتب أو يختار فيه** (Text أو Number أو Popup LOV أو Textarea): خلفية **بيضا** عادي.
  - الشكل ده جاي من الـ Theme Style **ZATCA Forms** (ستاندرد 26)، وما يتكتبش CSS في الشاشة.
- الـ Popup LOV نفسه `input[readonly]` في APEX وهو قابل للاختيار، فما يتلونش رمادي إلا لو الـ item نفسه Read Only.
- الـ Display Only / Read Only (زي اسم المستورد) **سطر واحد جوه الحقل**: `height:46px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis` (`display:block` مش flex)، فالنص الطويل بيخلص بـ ... ومايطلعش فوق الإطار.
- **أي item قيمته بتيجي لوحده** (من البرنامج مش من المستخدم):
  - أمثلة: كود الجمرك، رقم بيتولد بـ max+1 أو sequence، اسم بيتجاب من POST-QUERY، أو عمود Query Only.
  - **مايبقاش Required**، ويبقى **Read Only دايماً** (مقفول، المستخدم مايكتبش فيه)، بلون الحقل المقفول.
  - ده بيشمل أعمدة الـ IG كمان.
  - **قبل ما تقفل أي item لازم تتأكد من كود الـ XML الأول**، إن قيمته فعلاً بتيجي لوحدها:
    - في trigger بيحط قيمته (`:BLOCK.ITEM := ...`، أو `SELECT ... INTO :ITEM`، أو max+1، أو sequence).
    - أو `Initial Value` / `Copy Value From Item`، أو الـ item `Insert Allowed = false` أو `Query Only`.
  - لو الـ XML بيخلي المستخدم يكتبه (`Required = true`، ومفيش كود بيولّده)، يفضل زي الفورم، ويتعلّم في الملخص ويتسأل عليه.
  - لو المستخدم طلب يتولد لوحده، التوليد يتكتب في `PRE_INSERT` في الباكدج، ويتكتب في الملخص إنه تغيير بطلب المستخدم.

| الحقل | الأيقونة |
|---|---|
| رقم / كود | `fa-hashtag` |
| اسم | `fa-tag` |
| شخص / مستخدم | `fa-user` / `fa-users` |
| قائمة / نوع | `fa-list` |
| مستوى | `fa-layers` |
| تاريخ | `fa-calendar` |
| طابعة / مسار | `fa-print` |
| نص عام | `fa-font` |
| ملاحظات | `fa-sticky-note-o` |
| جمرك / مكان | `fa-building-o` |
| بيان / مستند | `fa-file-text-o` |
| عدد | `fa-list-ol` |
| فلوس / مبلغ | `fa-money` |
| نسبة | `fa-percent` |
| تليفون | `fa-phone` |
| إيميل | `fa-envelope-o` |
| وقت | `fa-clock-o` |
| تاريخ تسديد / انتهاء | `fa-calendar-check-o` |
| إقرار / موافقة | `fa-check-square-o` |

| نوع الـ item (لو مالوش معنى) | الأيقونة |
|---|---|
| Text Field | `fa-font` |
| Number Field | `fa-hashtag` |
| تاريخ (هجري أو ميلادي) | `fa-calendar` |
| Popup LOV / Select List | `fa-list` + السهم |
| Textarea | `fa-sticky-note-o` (فوق مش في النص) |
| Display Only | نفس أيقونة معناه |
| Switch / Checkbox / Radio | من غير أيقونة |

### 9. الـ Switch (الفورم بس)

- الـ **Switch للحقل اللي معناه «أيوه / لأ» بس**: Checkbox، أو Radio Group / List بقيمتين معناهم نعم ولا (زي Y/N أو فعال/غير فعال) ← **Switch**.
- **الاختيار بين قيم ليها أسماء** (زي «بيان استيراد / بيان إحصائي») ← **ليستة** (ستاندرد 10) في مكانها من الكانفاس وبالـ Initial Value بتاعها، حتى لو قيمتين بس، لأن الـ Switch مابيبينش اسم القيمة المختارة فالمستخدم مش هيعرف هو على أنهي اختيار (UI-LST-001، DEC-030).
- **السويتشات كلها جنب بعض** في نفس السطر (آخر سطر في الفورم): أول سويتش `Start New Row = Y` والباقي `N`، والـ Sequence بتاعتهم ورا بعض. أي item تاني (نص / ليستة) ما يتحطش بينهم، يتنقل قبلهم.
- `On / Off Value` = نفس القيم في الداتابيز، و `On / Off Label` = نفس النصوص في الفورمز، والـ Default = الـ Initial Value.
- **الاستثناء:** List بقيمتين عمودها في الداتابيز ممكن يبقى فاضي ومالهاش Initial Value تفضل **Popup LOV**، لأن الـ Switch مالوش حالة "فاضي" وكان هيحفظ قيمة الـ Off بدل NULL. ويتكتب في الملخص.
- Checkbox من غير `CheckedValue` في الـ XML: القيمة المعلمة من الكود اللي بيقارن بيها (زي `IF :X = 1`)، والـ Off = 0، ويتكتب في الملخص.
- ترتيب الـ attributes في APEX 21.2: `p_attribute_01 = 'CUSTOM'`، `02` = On Value، `03` = On Label، `04` = Off Value، `05` = Off Label.
  - **ممنوع** ترتيب 22.1+ (`01` = On Value ... `05` = `SWITCH_CB`) حتى لو موجود في الملف المرجعي. 21.2 بيقراه غلط فيبعت الـ Label بدل القيمة (`ORA-01722 Invalid numeric value`) ويعرض `SWITCH_CB`.
- جوه كارت ليه border، الـ label ملوّن في النص فوقه، وبيعرض القيمة الحالية بين قوسين زي "حالة المجموعة (فعال)".
- بياخد مكانه عادي في الـ 4 items بتوع السطر، ومن غير أيقونة.
- **ممنوع** `Read Only` بتاع APEX على الـ Switch، لأنه بيعرض كلمة `SWITCH_CB` بدل السويتش.
  - لو الفورم بيقفله بشرط: يتعمل DA باسم `<ITEM> READ ONLY`، Event = Page Load، وعليه Server-side Condition بنفس الشرط.
  - الـ DA بيضيف كلاس `cg-sw-ro`: `$('#P2151_AUTO_INSP_CONTAINER').addClass('cg-sw-ro')`.
  - السويتش بيفضل ظاهر بقيمته، بس رمادي ومقفول، وقيمته بتتبعت عادي مع الحفظ.
- نفس الكلام لو الريجون كله Read Only بشرط (زي صلاحية): ما يتعملش Read Only على الريجون. الشرط يتحط على كل item لوحده، والـ Switch بالـ DA.
- في الـ IG: الـ list بقيمتين بتبقى Popup LOV، والـ Checkbox يفضل Checkbox.

### 10. كل الـ Lists = Popup LOV

- List Item أو LOV أو Record Group ← **Popup LOV** في الفورم والـ IG.
- الـ query = query الـ Record Group بنفس أعمدة العرض والقيمة، ولو كان بيعرض أكتر من عمود تظهر كلها.
- `Display As = Inline Popup`، والبحث شغال وهو بيكتب.
- **حجم القايمة (فورم و Grid):** من الثيم على `.ui-dialog--popuplov`: عرض **800px** (`min(800px, 96vw)`) وارتفاع المحتوى **400px** (`min(400px, 80vh)`) ثابت. السيلكتور لازم يغطي قايمة الـ Grid كمان لأنها popup inline بياخد عرض الخلية: `.ui-dialog--popuplov` و `.ui-dialog:has(.a-PopupLOV-results)` مع `!important` على width و min-width و height، وخلايا بـ padding 10×14 وخط 14px، وhover على الصف.
- LOV بيعتمد على item تاني ← `Cascading LOV Parent Item`.
- الاستثناء: الـ list بقيمتين معناهم «أيوه / لأ» في الفورم تبقى Switch (ستاندرد 9). القيم اللي ليها أسماء تفضل Popup LOV في مكانها (UI-LST-001).
- **أي حقل جنبه زرار قايمة بيبقى Popup LOV والزرار بيتشال.** زرار القايمة هو اللي `WHEN-BUTTON-PRESSED` بتاعه (بعد `NULL;` بتاع الـ CGAP) `GO_ITEM` + `DO_KEY('LIST_VALUES')` أو `LIST_VALUES` أو `CALL_LOV_x`. مفيش زرار ولا DA ولا wrapper في الباكدج ليه.
  - الـ query: من صاحبة الشاشة لو اديتها، وإلا من الـ Record Group.
  - **القايمة اللي بتنادي فورم LOV** (`CALL_FORM('LOV_x.fmx')`) ← **Shared LOV** في الـ Shared Components معمولة من فورم القايمة نفسه في `01_Forms_Source/FMB_XML/LOV` (UI-LOV-002، DEC-032):
    - كويري البلوك بنفس الـ WHERE والـ ORDER BY (ولو الفورم بيغير `DEFAULT_WHERE` في PRE-FORM يتعمل نفس السلوك)، والباراميترات اللي كانت بتتبعت (items الشاشة بالـ bind، والـ `:PARAMETER.X` ← application item بتاعه، زي `:V_LIC_TYPE`).
    - الأعمدة الظاهرة في الفورم بنفس العناوين والترتيب، والعمود اللي بيتملى من POST-QUERY بنفس الـ lookup بتاعه، والقيمة الراجعة العمود اللي الـ GLOBAL بيرجعه للحقل.
    - لو الحقل بيفتح أكتر من فورم حسب شرط (زي بيان جمركي / إحصائي) القوايم بتتجمع UNION بشرط كل فرع.
    - **لو فورم القايمة مش موجود، يتقال للمطور اسمه ويستنى يجيبه.** ممنوع query مستنتجة من جدول الـ WHEN-VALIDATE-ITEM / CGFK.
  - **اللي فورم القايمة بيرجّعه غير قيمة الحقل** (`:X := :GLOBAL.Y` بعد `CALL_FORM`، زي التاريخ والـ ISN والاسم) بيبقى عمود في الـ Shared LOV (`O1..On`) و**Additional Outputs** على الحقل (`O1:P<page>_X,...`)، من نفس الصف اللي المستخدم اختاره (UI-LOV-002، DEC-036). ممنوع lookup تاني بالقيمة المختارة، لأن القيمة ممكن تتكرر (رقم البيان والبطاقة بيتكرروا كل سنة) فيجيب صف تاني. التاريخ بيرجع `TO_CHAR(..., 'YYYY-MM-MI')`.
  - **القيمة الراجعة بتتكرر** (زي رقم البيان) (UI-LOV-003، DEC-037): القيمة الراجعة مفتاح مركب `<الرقم> || '-' || <ISN>` (زي `P16_DCLTN_NBR_PK` في صفحة 16)، وعمود العرض الرقم. الحقل الظاهر `P<page>_<ITEM>_PK`، والرقم نفسه والتاريخ والـ ISN Additional Outputs في حقول مخفية (`P<page>_<ITEM>` مخفي)، وأي DA على الحقل (WHEN-VALIDATE-ITEM / POST-CHANGE) بيبقى على تغيير `_PK`، لأن APEX لو القيمة الراجعة مكررة بيرجّع أول صف (الأكبر تاريخًا) مش اللي المستخدم اختاره.
  - **الترتيب بالتاريخ الأحدث والفاضي في الآخر** (UI-LOV-003): عمود مخفي رقمي `S` = `NVL(TO_NUMBER(TO_CHAR(<التاريخ>, 'YYYYMMMI')), 0)`، و`0` لو الرقم فاضي، والـ Default Sort `S` / `DESC`. ممنوع `DESC_NULLS_LAST` (مش مقبولة في 21.2، `WWV_FLOW_LOV_DEF_SORT_DIR_CK`)، ومفيش اعتماد على ترتيب نصي أو `ORDER BY` جوه الكويري.
  - القايمة اللي بتقرا items تانية من غير ما تكون معتمدة عليها: `Items to Submit` بس (من غير Cascading، عشان قيمتها ما تتمسحش لما الـ item التاني يتغير). المعتمدة فعلاً (زي حالة البيان على نوع البيان): `Cascading LOV Parent Item`.
- **حقل الاسم اللي جنب اللستة بيتشال من الشاشة** (زي `GROUP_ANAME` جنب `GROUP_ID`، `AGNT_NAME` جنب `AGENT_NBR`): الظاهر الـ ID اللي اللستة قايمة عليه بس، واللستة بتعرض «الرقم - الاسم».
  - حقل الاسم = أقرب حقل مش عمود في الجدول، في نفس السطر والتاب، اسمه فيه `NAME` أو `DESC`، وكل اسم بيتربط بأقرب لستة ليه بس.
  - بيفضل Hidden عشان الباكدج بيقراه ويملاه زي الفورم (البيزنس ما بيتغيرش)، و JS الصفحة بيعرضه جوه اللستة (`apex.item(id).setValue(v, v + ' - ' + name, true)`) بعد أي رد من الباكدج.
  - **بيفضلوا ظاهرين:** حقول `HAS_` (مؤشرات)، وأي وصف الكود بيركبه من أكتر من حاجة (زي `DCLTN_STA_DESC` اللي فيه أسماء الأقسام)، وأي حقل اسم مش جنب لستة.
- **LOV بأكتر من عمود (Shared LOV بـ Column Mapping):**
  - **كل** عمود في الـ select list يتعرف في `create_list_of_values_cols`، ومنهم عمود الـ Return وعمود الـ Display. لو عمود ناقص، الـ popup بيقع في الكونسول بـ `Cannot read properties of undefined (reading 'resize')` وهو بيفتح، و `(reading 'setSelectedRecords')` وهو بيقفل، ومش بيعرض حاجة.
  - عمود الـ Return (الـ ID الداخلي) `p_is_visible => 'N'`، والباقي ظاهر بعنوان عربي.
  - `p_default_sort_column_name` عمود من الأعمدة المتعرفة.
  - الـ item أو عمود الـ IG: `p_named_lov` = اسم الـ LOV، و `p_lov` = **نفس query الـ Shared LOV بالحرف** (زي export الأبلكيشن 123)، مش query تانية بعمودين `d, r`.

```sql
wwv_flow_api.create_list_of_values_cols(
 p_id=>wwv_flow_api.id(...)
,p_query_column_name=>'DCLTN_ISN'      -- Return
,p_heading=>'الرقم الداخلي'
,p_display_sequence=>10
,p_is_visible=>'N'
,p_data_type=>'NUMBER'
);
-- وبعده DCLTN_D (Display) وكل باقي أعمدة الـ query
```

- **فحص قبل التسليم:** الجنريتور بيقارن أعمدة الـ select list بالأعمدة المتعرفة، ويوقف لو فيه عمود ناقص.
### 10-أ. فورمات القوايم (نسخة Downloads 1.0.14، Downloads DEC-029)

- مصدر أي فورم قايمة بتناديه الشاشة (`CALL_FORM('LOV_...')` في `KEY-LISTVAL`) هو `01_Forms_Source/FMB_XML/LOV/<FORM>_fmb.xml`. المالك بيحط فيه XML الفورم، وما يتعدلش.
- كل قايمة بتبقى **Popup LOV على الـ item الـ ID** (ستاندرد 2)، والـ query بتاعتها من الفورم **بالحرف**: الجدول والـ WHERE والـ ORDER BY زي ما هما، والأعمدة = الـ GLOBALs اللي الفورم بيرجعها (`:GLOBAL.X := :ITEM`). الـ item اللي مش من الجدول بيتحسب بالـ query بتاعة الـ POST-QUERY بتاعه.
- كل `:PARAMETER.X` بياخد القيمة اللي الشاشة بتبعتها في الـ parameter list، ولو مش بتبعتها القيمة الافتراضية بتاعة المعامل في فورم القايمة.
- القاعدة دي بتتطبق جنب `UI-LOV-001` و`LOV-EXT-001` (`APPROVED_ADDENDA_VCRD.md`) ومش بدلهم: الـ item اللي على Shared LOV في أبلكيشن قائم يفضل Shared، وفورم القايمة الخارجي في شاشات VCRD يبقى Shared LOV، والـ query بالحرف من فورم القايمة في الحالات كلها (DEC-020).
- القراية بـ `tools/apex/lov_forms.py`، ومولد الشاشات بيستخدمه. فورم قايمة مش موجود في الفولدر بيفضل ملاحظة في التسليم لحد ما المالك يجيبه، وما تتألفش query.

### 11. الهيدر والألوان

كل شاشة ليها نفس الهيدر: أيقونة، اسم القسم صغير فوق، العنوان حسب الوضع (إضافة / تعديل X رقم N – الاسم) من بيانات الماستر، وسطر وصف.

- **عدادات في الهيدر** (`cg-kpis`): على الشمال جوه `cg-hero-row`، 2 أو 3 أرقام مهمة للسجل (مثلاً عدد المعاينين / فعال / غير فعال، أو عدد البنود). القيم hidden items (`P<n>_KPI_*`) بتتحسب في process `HEADER TITLE` لو `P0_PAGE_PK` فيه قيمة، أو items موجودة أصلاً. `data-n="&P<n>_KPI_ALL."` بيخفي العدادات في الإضافة. `cg-kpi--on` رقم أخضر و`cg-kpi--off` أحمر.
  ```html
  <div class="cg-hero-row"><div class="cg-hero-top">...</div>
  <div class="cg-kpis" data-n="&P2151_KPI_ALL."><div class="cg-kpi"><b>&P2151_KPI_ALL.</b><span>معاين</span></div>...</div></div>
  ```
- **هيدر واحد بس** في الشاشة (`cg-hero`). ممنوع ريجون تاني يكرر العنوان (زي «تفاصيل X – الاسم»)، والفورم نفسه من غير عنوان.

**الشكل كله (الألوان، شكل الـ item، شكل الأزرار) زي الأبلكيشن الاستاندرد بالظبط.** التفاصيل في ستاندرد 22.

الألوان في الـ Theme Style **ZATCA Forms** (ستاندرد 26)، مش في ملف، والقيم متاخدة من الأبلكيشن الاستاندرد نفسه (`moyaeen-theme.css` و CSS صفحة 2151):

```css
:root {
  --app-navy:        #0A2D4F;  /* عناوين الكروت والهيدر */
  --app-navy-dark:   #0E2445;  /* أول الـ gradient الكحلي */
  --app-blue:        #1AA0E0;  /* آخر gradient الهيدر، أول gradient الزرار الأساسي */
  --app-blue-dark:   #0B64A8;  /* آخر gradient الزرار الأساسي */
  --app-primary:     #0996D4;  /* اللون الأساسي، الـ focus */
  --app-icon:        #1B7CC2;  /* لون رسمة الأيقونة */
  --app-icon-bg:     #E9F3FC;  /* خلفية مربع الأيقونة */
  --app-teal:        #4FBBBD;  /* لمسات (خط تحت الكروت) */
  --app-success:     #0F9D6A;  /* تعديل، label الـ switch وهو شغال */
  --app-success-2:   #22C58B;  /* أول gradient الأخضر */
  --app-danger:      #C92F3B;  /* حذف */
  --app-danger-2:    #F0626B;  /* أول gradient الأحمر */
  --app-required:    #E5484D;  /* نجمة الـ required */
  --app-bg:          #F5F7FA;  /* خلفية الصفحة */
  --app-surface:     #FFFFFF;  /* الكروت والحقول */
  --app-border:      #D3DEED;  /* إطار الحقل */
  --app-border-soft: #E3E8EF;  /* إطار الكروت والـ IG */
  --app-readonly:    #F1F4F9;  /* خلفية الحقل read-only */
  --app-label:       #2C4A68;  /* الـ label */
  --app-text:        #17324D;  /* نص الحقل */
  --app-text-muted:  #6B7C93;
  --app-header-grad: linear-gradient(120deg, #0A2D4F 0%, #11609B 55%, #1AA0E0 100%);
  --app-btn-grad:    linear-gradient(135deg, #1AA0E0, #0B64A8);
}
```

### 12. Responsive

| الجهاز | items في السطر | Column CSS Classes |
|---|---|---|
| كمبيوتر | 4 | `col-lg-3` |
| تابلت / آيباد | 2 | `col-sm-6` |
| موبايل | 1 | `col-xxs-12` |

- الملاحظات `col-12` في كل الأحجام.
- الهيدر بيترص تحت بعض على الموبايل.
- أزرار Page 0 على الموبايل أيقونة بس.
- التابات scroll بالعرض، والـ IG scroll بالعرض وأول عمود ثابت.

---

## رابعاً: Page 0 والتنقل والبحث

### 13. الأزرار في Page 0 بس

- مفيش أي زرار حفظ أو تعديل أو مسح أو حذف أو بحث على الشاشة نفسها.
- الـ processes في كل شاشة بتشتغل على الـ **Request**، مش When Button Pressed.
- الحفظ بيعمل submit للصفحة كلها، فالفورم والـ IGs يتحفظوا مع بعض.
- **ريجون الأزرار (`cg-actions`) هو أول ريجون فوق في الشاشة**، قبل الهيدر وأي ريجون تاني.
  - على Page 0: `Sequence = 1`.
  - ريجونات الشاشة تبدأ من `Sequence = 5` (الهيدر 5، وبعده الباقي).

| الزرار | الفعل |
|---|---|
| حفظ (إضافة) | Request `CREATE` |
| تعديل | Request `SAVE` |
| حذف | Request `DELETE` بعد تأكيد |
| مسح | يفضّي `P0_PAGE_PK` والشاشة ترجع وضع إضافة |
| بحث | Redirect لشاشة البحث `&P0_SEARCH_PAGE.` |
| الوظائف | Menu بوظائف الشاشة (ستاندرد 21) |

- **بلوك الماستر من غير إضافة أو حذف** (`InsertAllowed = false` / `DeleteAllowed = false` في الـ XML، أو `KEY-CREREC` / `KEY-DELREC` بيرفضوا دايماً): الشاشة فيها hidden item اسمه `P<page>_NO_INSERT` و/أو `P<page>_NO_DELETE` (من غير قيمة)، وزرار «حفظ» / «حذف» في Page 0 بيختفي لوحده. شرط الزرار `Exists`:

```sql
select 1
  from dual
 where :P0_PAGE_PK is null                       -- «حذف»: is not null
   and not exists (select 1
                     from APEX_APPLICATION_PAGE_ITEMS I
                    where I.APPLICATION_ID = :APP_ID
                      and I.PAGE_ID = :APP_PAGE_ID
                      and I.ITEM_NAME = 'P' || :APP_PAGE_ID || '_NO_INSERT')   -- «حذف»: _NO_DELETE
```

  - الماستر اللي مفيهوش أي تعديل كمان: الـ Form Region بـ `Editable = No` (`p_is_editable => false`) وكل الـ items `Read Only = Always`، وفيه بس `Initialize form` (من غير `Automatic Row Processing`). «تعديل» بيفضل لو فيه IG بيتكتب فيه.
  - **الشاشة اللي الاستعلام فيها بس** (الماستر عرض والبحث بأعمدة زي رقم البيان وتاريخه): الاستعلام ده بيتعمل في شاشة البحث (+01)، وأعمدته في نص البحث، والشاشة نفسها بتعرض تنبيه «ابحث عن ...» لما `P0_PAGE_PK` فاضي.

**شكل شريط الأزرار (ثابت لكل الشاشات)**

- الريجون: Template `Blank with Attributes`، Region CSS Classes = `cg-actions`، Static ID `P0_ACTIONS`. ممنوع Template تاني (زي Buttons Container) وممنوع CSS في الصفحة.
- الشكل: **من غير خلفية** (الأزرار بس): background شفاف، من غير إطار ولا ظل ولا padding، وتحته مسافة 14px قبل الهيدر.
- الأزرار جنب بعض في سطر واحد، بينهم 8px، ومتجمعة على **الشمال** (آخر السطر في RTL).
- الترتيب من اليمين (Sequence): حفظ (10) ← تعديل (20) ← حذف (30) ← مسح (40) ← بحث (50) ← الوظائف (60) ← **رجوع (70)** آخر زرار على الشمال. حفظ وتعديل مش بيظهروا مع بعض (حفظ لو `P0_PAGE_PK` فاضي، تعديل لو فيه قيمة).
- كل زرار: Button Template `Text with Icon`، Template Options `#DEFAULT#:t-Button--iconLeft` (الأيقونة يمين الكلام)، والكلاس والأيقونة من الجدول. ممنوع Hot أو أي Template Option لون، اللون من الكلاس بس.

| الزرار | CSS Classes | Icon | الشكل |
|---|---|---|---|
| حفظ | `cg-b-save` | `fa-save` | أخضر `#1E8452`، نص أبيض، hover `#17703F` |
| تعديل | `cg-b-save` | `fa-pencil` | أخضر `#1E8452`، نص أبيض، hover `#17703F` |
| حذف | `cg-b-del` | `fa-trash-o` | أحمر `#C8352C`، نص أبيض، hover `#AE2C24` |
| مسح | `cg-b-new` | `fa-eraser` | كحلي `#2A3A51`، نص أبيض، hover `#1E2B3E` |
| بحث | `cg-b-search` | `fa-search` | أزرق `#0B6FA0` ونص أبيض، hover `#1D618B` |
| الوظائف | `cg-b-funcs` | `fa-th-large` | رمادي غامق `#5A6B82` ونص أبيض، hover `#4A5A70` |
| رجوع | `cg-b-funcs` | `fa-arrow-right` | زي الوظائف. Action على الزرار نفسه = **Redirect to Page in a Different Application** (`p_button_action => 'REDIRECT_APP'`)، Application 202214 و Page 101 (`f?p=202214:101:&SESSION.::&DEBUG.:::`)، من غير Dynamic Action، من غير شرط، فبيظهر في كل الشاشات |

- **ريجون الأزرار مش ظاهر خالص، الأزرار بس**: أي عنصر شايل الأزرار (الريجون، هيدر الريجون، Buttons Container، Body Title) بيبقى شفاف من غير إطار ولا ظل ولا عنوان، مهما كان الـ template. القاعدة بـ `:is(...):has(.cg-b-search,.cg-b-save,.cg-b-new):not(#cg0)`، والـ `:not(#cg0)` بيديها قوة ID علشان تغلب هيدر الريجون الكحلي بتاع `moyaeen-theme.css`.
- **تباين النص الأبيض على أي زرار لازم يبقى 4.5 على الأقل** (WCAG AA)، علشان الخط صغير (12px). عشان كده الحفظ `#1E8452` والحذف `#C8352C`.
- **ممنوع أي زرار أبيض** في شريط الأزرار، لأن الشريط من غير خلفية فمش هيبان.
- **الموبايل (أقل من 640px):** الزرار أيقونة بس، لكن اسمه بيتخفي بطريقة visually-hidden (مش `display:none`) علشان قارئ الشاشة يقراه، وأقل مساحة لمس 44×44px.
- **تقليل الحركة:** مع `prefers-reduced-motion: reduce` مفيش transitions ولا حركة hover.
- **الـ focus بالكيبورد لازم يبان**: أي زرار عليه `box-shadow:none` لازم يبقى معاه `:focus-visible{outline:2px solid #1496D8; outline-offset:2px}`، لأن APEX بيرسم حلقة الـ focus بـ box-shadow.
- **أيقونة واحدة بس في الزرار**: template `Text with Icon` فيه أيقونتين (`t-Icon--left` و `t-Icon--right`)، فالـ CSS بيخفي اللي مش متعلق بالـ option (`t-Button--iconLeft` بيخفي اليمين).
- **ألوان الأزرار لازم تغلب `moyaeen-theme.css`** (ملف الأبلكيشن اللي بيتحمل بعد الثيم): الـ selectors بالشكل `html body .t-Button.cg-b-new.cg-b-new{...!important}` و `background-image:none`. ممنوع أي زرار لونه أبيض شفاف (`rgba(255,255,255,.16)`)، لأن شريط الأزرار من غير خلفية فالزرار مش هيبان.
- كل الأزرار: ارتفاع 38px، حواف 8px، padding `0 16px`، خط **12px** bold 700، من غير gradient ومن غير ظل، ومع الـ hover بتطلع 1px لفوق بظل خفيف.
- على الموبايل (أقل من 640px) الأيقونة بس.
- الـ CSS ده في الـ Theme Style **ZATCA Forms** (ستاندرد 26) تحت `html .cg-actions` و `html body .cg-actions .t-Button.cg-b-*`، ونسخة منه في آخر `apex/DCLN2150/zatca-forms-theme.css`.

### 13-ب. شاشات التقارير (فورم بلوك معاملات + تولبار عرض / طباعة)

الفورم اللي شغلته إنه ياخد معاملات ويشغّل تقرير (`CALLING_PARAMETERS` + `TOOLBAR` + `REP.Run_Product`):

- **الشاشة:** نفس الهيدر (`HERO`، والعداد = رقم التقرير `P_SYS_ID || '-' || P_REP_NO`)، وريجون واحد «معاملات التقرير» فيه items البلوك بنفس الأسماء والقوايم والـ Required والـ Default والـ WHEN-VALIDATE-ITEM (DA بـ FOS زي ستاندرد 5).
  - item مخفي `P<page>_REPORT` (من غير قيمة) علامة إن الشاشة تقرير، و `P<page>_NO_INSERT` / `P<page>_NO_DELETE` فزراير الحفظ والحذف بيختفوا.
  - الـ items اللي الفورم بيخفيها بشرط (زي `P_PORT_CD` لما الجمرك مش 99) ← Server-side Condition بنفس الشرط.
- **شاشة التقرير فيها «طباعة» بس من أزرار التقرير (Downloads DEC-017، Downloads DEC-018):** ومعاها «مسح» و«رجوع». «عرض» و«بحث» و«حفظ» و«حذف» و«الوظائف» ما بيظهروش، بالشروط اللي تحت و`P<page>_NO_INSERT` / `P<page>_NO_DELETE`.
- **الأزرار في Page 0:** «طباعة» (`REPORT_PRINT`، `cg-b-funcs`، `fa-print`، Sequence 55)، `DEFINED_BY_DA`، وشرطه `Exists` على `P<page>_REPORT`. «عرض» (`REPORT_SHOW`، Sequence 50) فاضل في المرجع بس شرطه `Never` في الأساس (Downloads DEC-018)، فما بيظهرش؛ الشاشة ما بتعملش DA على `REPORT_SHOW` (نفس شكل شرط `_NO_INSERT` بـ `exists`). زرار «بحث» و «الوظائف» شرطهم `not exists` على `_REPORT`. «مسح» بيفضل (زي F3 في الفورم).
  - الـ DA بتاع الزرار في Page 0 بيعمل `apex.event.trigger(document, 'REPORT_SHOW')` (أو `REPORT_PRINT`)، والشاشة فيها DA على Custom Event بنفس الاسم (`JAVASCRIPT_EXPRESSION` = `document`) بينادي `CHECK_VAL` / `PRINT_CHECK_VAL` في الباكدج بـ FOS.
- **الباكدج:** `CHECK_VAL` و `PRINT_CHECK_VAL` بنفس كود الفورم (الـ count query زي ما هي والرسالة لو مفيش سجلات). بدل `REP.Run_Product` بينادوا function التقرير اللي بترجع اللينك في `P<page>_REPORT_URL`، والـ JS بيفتحه في تاب جديد.
- **الحقول المطلوبة في شاشة التقرير:** العرض والطباعة بيشتغلوا بـ DA (FOS) من غير submit، فـ `Value Required` بتاع الـ item مابيتفحصش. أي item `Required` في الفورم (أو اللي الفورم بيفحصه بـ `IS NULL` ورسالة) بيتفحص أول `CHECK_VAL` و `PRINT_CHECK_VAL` بـ `ERR('يجب إدخال ...')`، ورسالة «لا يوجد سجلات تحقق المطلوب» بتفضل في الاتنين.
- **فالديشن الـ items في شاشة التقرير بيتنادى تاني جوه `CHECK_VAL` و `PRINT_CHECK_VAL`** (زي `PORT_CD_WVI` و `REP_NBR_WVI` و `DT_WVI`)، مش DA بس، عشان لو المستخدم ضغط عرض أو طباعة من غير ما يلمس الحقل، أو القيمة اتغيرت من غير change، الرسالة تطلع برضه.
- **التقرير اللي اتحوّل لـ ARD (ستاندرد 13-ج) بيتنادى بالطريقتين لحد ما المالك يختار واحدة (Downloads DEC-014):** `PRINT_<FORM>` (الـ RDF، الشكل اللي تحت) و`PRINT_<FORM>_ARD` (لينك `ardpdf`) بنفس الـ parameters. `CHECK_VAL` و`PRINT_CHECK_VAL` بيرجعوا اللينكين في `P<page>_REPORT_URL` و`P<page>_REPORT_URL_ARD`، والـ JS بيفتح الاتنين في تابين. التقرير اللي لسه ما اتحولش بيفتح الـ RDF بس.
- **function لكل تقرير** اسمها `PRINT_<FORM>` في باكدج الشاشة، بنفس شكل استاندر التقارير:
  - `report_name := '<ملف التقرير>.rdf'` (اسم الملف من `P_REPORT_FILE` لو الفورم بياخده من إعدادات الشاشة، بامتداد `.rdf` ومن غير المسار)، و `show_parameters := '&paramform=no'`.
  - `send_parameterN := '&<اسم المعامل>=' || <قيمته>` لكل معامل في الـ parameter list بتاع الفورم، بنفس الأسماء والقيم. المعامل اللي بيتبعت في حالة بس (زي `DESNAME` في الطباعة) بيتبعت لو قيمته مش فاضية.
  - `V_OTHER_PARAMETER := report_name || show_parameters || send_parameter1 || ...` و `RETURN SC_PORT_SETTINGS_PKG.GET_SC_PORT_REPORT_URL(I_P_CURR_PORT_CD, <رقم النظام>, V_OTHER_PARAMETER);`
  - **رقم النظام (المعامل التاني) بيختلف من نظام لنظام ومن تقرير لتقرير** (التعهدات 23، و`VCRD3090` 7). ما يتحطش رقم ثابت لكل التقارير ولا يتغير للكل مرة واحدة: مع كل شاشة تقرير يتسأل المطور الرقم كام قبل التسليم، ويتحط للشاشة دي بس (`REPORT_SYS` في مولد الشاشة) (RPT-SYS-001، DEC-033).
  - **مفيش `V('...')` خالص**: كل قيمة جاية parameter. معاملات التقرير بـ `R_<اسم المعامل>`، والشاشة بـ `I_MODULE_ID` و `I_P_CURR_PORT_CD`. العرض بيبعت `R_DESTYPE => 'SCREEN'` والطباعة `'PRINTER'` لنفس الـ function.
  - مفيش `RUN_PRODUCT` ولا `ADD_PARAMETER` ولا لينك ثابت في الباكدج.

```sql
FUNCTION PRINT_REPR2500 (R_DESTYPE VARCHAR2, R_P_REP_NBR VARCHAR2, R_P_MODULE_NAME VARCHAR2, R_P_CURR_PORT_CD VARCHAR2,
                         R_P_REPORT_NO VARCHAR2, I_MODULE_ID VARCHAR2, I_P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
  V_OTHER_PARAMETER VARCHAR2 (32000);
  report_name       VARCHAR2 (200);
  show_parameters   VARCHAR2 (50);
  send_parameter1   VARCHAR2 (4000);
  send_parameter2   VARCHAR2 (4000);
BEGIN
  report_name     := 'REPR2500.rdf';
  show_parameters := '&paramform=no';
  send_parameter1 := '&DESTYPE=' || R_DESTYPE;
  send_parameter2 := '&P_REP_NBR=' || R_P_REP_NBR;
  -- ... باقي المعاملات
  V_OTHER_PARAMETER := report_name || show_parameters || send_parameter1 || send_parameter2;
  RETURN SC_PORT_SETTINGS_PKG.GET_SC_PORT_REPORT_URL(I_P_CURR_PORT_CD, 23, V_OTHER_PARAMETER);  -- 23 رقم نظام REPR، بيتسأل لكل تقرير
END PRINT_REPR2500;
```

### 13-ج. التقارير نفسها: نمط `ARD_REPORTS` بدل الـ RDF (نسخة Downloads 1.0.5، Downloads DEC-014)

كل تقرير Oracle Reports (`.RDF`) بيتحول لـ function بترجع صفحة HTML، وسيرفر ARD بيحولها PDF (`ardpdf`). المرجع: `01_Forms_Source/Reports/refrance/refrance pkf.txt` (`LIB_APX_USR.ARD_REPORTS.ARD_14699`).

- **المصدر والناتج (نسخة Downloads 1.0.8، Downloads DEC-015):** مصدر التقرير هو ملف الـ RDF في `01_Forms_Source/Reports/<REPORT>.RDF`، ومنه بس بيتاخد البيزنس، ومحدش يعدّله. الناتج بيتحط في `07_Reports_and_Integrations/Reports/<REPORT>/` (الباكدج والشاشة اللي بتناديه، تحت).

- **باكدج لكل تقرير** `LIB_APX_USR.<REPORT>_ARD` (زي `WVR3042_ARD`، نسخة Downloads 1.0.12، Downloads DEC-024: اللاحقة `_ARD` عشان اسم الباكدج ما يتعارضش مع باكدج الشاشة اللي بنفس اسم الفورم) في `07_Reports_and_Integrations/Reports/<REPORT>/<REPORT>_PKG.sql` (الـ spec والـ body في ملف واحد)، وبيمشي على ستاندرد 19 زي أي باكدج: هيدر النسخة أول الـ spec، و`PKG_VERSION` أول subprogram بعد الـ globals، و`CREATE OR REPLACE PUBLIC SYNONYM` و`GRANT EXECUTE ... TO PUBLIC` (Downloads DEC-035؛ باكدجات VCRD على `DB-SYN-001`)، والأسماء ≤ 30 حرف، والكومنتات بيزنس بس (19-د).
- **الفانكشن الرئيسية** `ARD_<REPORT> (P_PARAMETER1 .. P_PARAMETERn IN VARCHAR2) RETURN CLOB`، لأن `ardpdf` بيبعت البارامترات بالأسماء دي. جدول في أول الـ spec بيربط كل `P_PARAMETERn` باسم معامل الـ RDF ومعناه.
  - التواريخ الهجري بتتبعت `YYYY-MM-MI` وتتعرض `MI-MM-YYYY` زي الـ RDF، و`HIJDATE_DB` بس (ستاندرد 27).
- **البيزنس زي الـ RDF بالظبط:** نفس الـ query والشروط والـ groups والمجاميع والترتيب. كل formula column (`CF_...FORMULA`) بتبقى function في الباكدج بنفس الاسم وبنفس الكود، وبارامتراتها parameters (مفيش `v('...')`). الشرط اللي في الـ RDF بيطلّع التقرير فاضي بيفضل زي ما هو.
- **هيكل الـ HTML زي `ARD_14699`:** `<head><style>` فيه `@page` (المقاس واتجاه الصفحة على حسب عدد الأعمدة، وخلفية الصفحة `ard/25434`)، و`MRD-BODYMaster` / `MRD-Header` / `MRD-Body` / `main-table`، و`ARDHeader` جوه `thead` عشان يتكرر في كل صفحة، واللوجوهات من سيرفر ARD (`ard/25468` و`ard/18499`)، وفوتر `MRD-Footer`. خط `Somar`.
  - **ترقيم الصفحات (نسخة Downloads 1.0.7، Downloads DEC-016):** كل صفحة فيها تحت في النص «صفحة X من Y» من `@page { @bottom-center { content: "صفحة " counter(page) " من " counter(pages); direction: rtl; } }`، و`margin-bottom` بتاع الـ `@page` كفاية للسطر ده (40px). أي نص جاي من الداتا يتعمله escape.
- **الشاشة اللي بتشغّل التقرير** (13-ب): `PRINT_<FORM>_ARD` بتبني `ardpdf?func_name=<REPORT>_ARD.ARD_<REPORT>&P_PARAMETER1=...&DsName=...` بنفس قيم المعاملات اللي بتتبعت للـ RDF، والعرض والطباعة نفس اللينك، وجنبها `PRINT_<FORM>` بتاعة الـ RDF زي ما هي. مفيش لينك سيرفر ثابت في باكدج الشاشة: عنوان `ardpdf` و`DsName` من إعداد واحد (ISSUE-010 لحد ما يتحدد مصدره).
- **ممنوع:** نسختين لنفس التقرير (Dynamic Content region أو باكدج HTML تاني)، أو لوجو base64 جوه الباكدج، أو تغيير في البيزنس عشان الشكل.
- **فولدر التقرير** `07_Reports_and_Integrations/Reports/<REPORT>/` فيه ملفين بس (نسخة Downloads 1.0.6، Downloads DEC-015): باكدج التقرير `<REPORT>_PKG.sql` (كلمة `_PKG` في اسم ملف الباكدج بس، نسخة Downloads 1.0.9)، ولما تتعمل الشاشة اللي بتناديه، export الشاشة جنبه باسم الشاشة زي أي شاشة (`f202604_<FORM>.sql`) من غير `_PKG`. مفيش README ولا أمثلة ولا عينات. جدول المعاملات في أول الـ spec، والـ groups والمجاميع وأي حاجة في الـ RDF ما اتنقلتش في ملف تسليم المهمة.

### 14. `P0_PAGE_PK` بيحدد الوضع

- فاضي ← وضع إضافة. مليان ← وضع تعديل وحذف.
- قبل `Initialize form`: الـ PK item بتاع الفورم ياخد قيمته من `:P0_PAGE_PK`.
- بيتملا من شاشة البحث، أو بعد الإضافة بالـ PK الجديد.
- بيفضل بقيمته جوه الشاشة نفسها وشاشة البحث بتاعتها بس. أول ما المستخدم يدخل الشاشة من برة بيتفضى (ستاندرد 14-أ).
- **عشان كده كل شاشة لازم تتأكد إن `P0_PAGE_PK` بتاعها قبل ما تستخدمه:**
  - Process اسمه `P0_PAGE_PK CHECK`، **أول process في Before Header (Sequence = 1)**، قبل أي process بيقرا `P0_PAGE_PK` وقبل `Initialize form`.
  - لو القيمة مش PK لسجل موجود في جدول الماستر بتاع الشاشة، `P0_PAGE_PK` يتفضى والشاشة تفتح إضافة.
  - من غيره: الشاشة بتاخد PK الشاشة اللي فاتت (مثلاً رقم مجموعة في شاشة PK بتاعها ROWID)، وتطلع `ORA-01410: ROWID غير صالح` أو `ORA-01722` في `Initialize form`.

```sql
declare
  l_cnt number;
begin
  if :P0_PAGE_PK is not null then
    begin
      select count(*) into l_cnt
        from WAIVERS W
       where W.ROWID = chartorowid(translate(:P0_PAGE_PK, '-_', '+/'));
      -- لو الـ PK رقم: where GRP_ID = to_number(:P0_PAGE_PK)
    exception
      when others then l_cnt := 0;
    end;
    if l_cnt = 0 then
      :P0_PAGE_PK := null;
    end if;
  end if;
end;
```

### 14-أ. الشاشة بتفتح فاضية أول مرة

> **اتلغى 2026-12-20 (طلب المالك):** الـ Application Process `SCREEN ENTRY RESET` اتشال من الأبلكيشنين (`scripts/screen_entry_reset.py`)، فالشاشة مبقتش بتفضّي `P0_PAGE_PK` ولا الـ items وقت الدخول. الـ application item `G_LAST_PAGE` فاضل. والـ process `DATE FORMATS` بقى **On New Instance** (مرة واحدة أول السيشن). الكلام اللي تحت للتاريخ بس.

- أي شاشة (فورم أو تقرير أو شاشة بحث) لما المستخدم يدخلها من المنيو أو من شاشة تانية بتفتح **فاضية**: من غير السجل اللي كان مفتوح قبل كده، ومن غير قيم قديمة في الـ items.
- السجل بيفضل مفتوح بس جوه الشاشة نفسها (الحفظ، الأخطاء، إعادة التحميل) ولما يرجع من شاشة البحث بتاعتها (+01).
- **ده معمول مرة واحدة على مستوى الأبلكيشن، ومفيش حاجة تتعمل في الصفحة:**
  - Application Item اسمه `G_LAST_PAGE` (Session State Protection = Restricted) بيشيل آخر صفحة اترسمت.
  - Application Process اسمه `SCREEN ENTRY RESET`، Point = **On Load: Before Header**، Sequence = 1، فبيشتغل قبل processes الصفحة كلها (قبل `P0_PAGE_PK CHECK`).
  - لو الصفحة الحالية مش Page 0 ولا صفحة الدخول (9999)، وآخر صفحة مش الشاشة نفسها ولا شاشة البحث بتاعتها: بيفضّي `P0_PAGE_PK` وكل items الصفحة، **ماعدا** `P<page>_MODULE_ID` (بيجي في الـ URL من الوظائف وشاشة البحث).
  - في الآخر `G_LAST_PAGE := :APP_PAGE_ID`.
- رقم الشاشة الأساسي لشاشة البحث = رقمها ÷ 100 (215101 ← 2151)، فالشاشة وشاشة البحث بيتعاملوا كأنهم شاشة واحدة.
- الـ AJAX (FOS، IG، On Demand) مش بيغير `G_LAST_PAGE`، لأنه مش بيرسم صفحة.
- **ممنوع** تعمل Clear Cache أو تفضية items في Before Header بتاع الصفحة علشان الحكاية دي، و**ممنوع** item جديد يتبعت في الـ URL لشاشة غير `P0_PAGE_PK` و `P<page>_MODULE_ID` (أي item تاني هيتفضى). لو محتاج تبعت قيمة تانية، يبقى اسمها `P<page>_MODULE_ID` أو تتحط في application item.

```sql
declare
    l_base number := case when :APP_PAGE_ID >= 100000 then trunc(:APP_PAGE_ID / 100) else :APP_PAGE_ID end;
begin
    if :APP_PAGE_ID not in (0, 9999)
       and nvl(:G_LAST_PAGE, -1) not in (l_base, l_base * 100 + 1) then
        :P0_PAGE_PK := null;
        for r in (select i.item_name
                    from apex_application_page_items i
                   where i.application_id = :APP_ID
                     and i.page_id        = :APP_PAGE_ID
                     and i.item_name     <> 'P' || :APP_PAGE_ID || '_MODULE_ID')
        loop
            apex_util.set_session_state(r.item_name, null);
        end loop;
    end if;
    :G_LAST_PAGE := :APP_PAGE_ID;
end;
```

### 15. اسم الصفحة

| | Page Name | Page Title |
|---|---|---|
| الشاشة | اسم ملف الـ XML من غير `_fmb.xml` (مثلاً `GRP_MAINT`) | `&SYS_ANAME.` |
| شاشة البحث | نفس الاسم + `_SEARCH` | `&SYS_ANAME.` |

- ممنوع أسماء صفحات بالعربي.

### 16. شاشة البحث

- رقمها = رقم الشاشة + `01` (مثلاً 2151 ← 215101).
- في الـ export: الـ `prompt --application/pages/page_NNNNN` بياخد **أول 5 أرقام** من رقم الصفحة (215101 ← `page_21510`، 110001 ← `page_11000`)، والصفحات بتتحط في الملف بترتيب رقمها.
- **IDs المكونات الجديدة** (`wwv_flow_api.id(...)`) لازم تبقى في رينج جديد مش مستخدم قبل كده في أي أبلكيشن على نفس الإنستانس (ولا في exports قديمة اتعملت منها نسخ)، لأن الـ ID بعد الـ offset لازم يبقى unique على مستوى الإنستانس كله، وإلا الإمبورت بيقف بـ `ORA-00001 WWV_FLOW_PAGE_PLUGS_PK`. قبل التسليم: الـ IDs بعد الـ offset ما تتقاطعش مع أي export موجود.
- **Modal Dialog**: `Width = 1800`، `Height = 800`، وبتصغر تلقائي على الشاشات الصغيرة.
- **Warn on Unsaved Changes = No** (`p_warn_on_unsaved_changes => 'N'`): الكتابة في حقل البحث مش تعديل بيانات، فمفيش تحذير "Changes you made may not be saved" لما المستخدم يختار صف أو يقفل الشاشة.
- حقل بحث واحد بأيقونة `fa-search` بيدور في كل أعمدة الماستر والقيم المعروضة للـ lists، مش حساس لحروف كبيرة وصغيرة، وبيلاقي أي جزء من الكلمة.
- النتايج بتتحدث وهو بيكتب.
- **Pagination = Page** (`p_pagination_type => 'SET'`) مع Show Total Row Count، **مش Scroll**: الـ Scroll بيعمل مساحة على قد كل الصفوف (مئات الآلاف × ارتفاع الصف) وده بيعدي أقصى ارتفاع المتصفح، فالجريد بيعرض أول شوية صفوف والباقي فاضي.
- **التولبار بتاع APEX بيفضل ظاهر** في الـ grid بتاع النتايج، جنب حقل البحث بتاعنا: `Show Toolbar = Yes` و Toolbar Buttons = Search Column + Search Field + Actions Menu + Reset (`p_toolbar_buttons => 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET'`). **ممنوع** تشيل البحث من التولبار.
- الضغط على صف: Link بـ Target = الشاشة الأصلية (Page redirect) و Set Items `P0_PAGE_PK = #PK#` و Clear Cache = رقم الشاشة، فالشاشة بتعمل fetch بالـ PK.
  - Link Attributes = `target="_top"` عشان الشاشة تتفتح في الصفحة الأساسية مش جوه الـ dialog.
  - **ممنوع** JavaScript (`apex.navigation.redirect` أو `javascript:`) في الرجوع من شاشة البحث.

```sql
WHERE :P215101_SEARCH IS NULL
   OR UPPER(col1 || ' ' || col2 || ' ' || lov_display)
      LIKE '%' || UPPER(:P215101_SEARCH) || '%'
```

### 17. التنقل بالـ Redirect بس

- أي زرار أو link بيروح لشاشة تانية: `Redirect to Page in this Application` أو Link Target. **ممنوع** `apex.navigation.redirect` أو أي JavaScript للتنقل.
- **زرار البحث ظاهر دايماً** في كل الشاشات، وبيفتح شاشة البحث كـ Modal من غير Submit:
  - `Action = Defined by Dynamic Action`، و DA اسمه `SEARCH` على الـ click بينفذ:

    ```javascript
    var url = $v('P0_SEARCH_URL');
    if (url) {
      apex.navigation.dialog(url, {title: 'بحث', height: '800', width: '1800', maxWidth: '100%', modal: true},
                             't-Dialog-page--standard', apex.jQuery(this.triggeringElement));
    } else {
      apex.message.alert('لا توجد شاشة بحث لهذه الشاشة');
    }
    ```

  - ده الاستثناء الوحيد من منع الـ JavaScript في التنقل، لأنه بيفتح Dialog مش بيغيّر الصفحة.
  - الـ Global Page (Page 0) **مفيهاش Computations ولا Processes** (مش بتتنفذ)، فالقيم بتتحسب من الـ Source بتاع الـ item نفسه (Used = Always):
    - `P0_SEARCH_PAGE`: Source = Expression `:APP_PAGE_ID || '01'`.
    - `P0_SEARCH_URL`: Source = Function Body: لو الصفحة (`:APP_PAGE_ID || '01'`) موجودة في `apex_application_pages` بترجع `apex_page.get_url(p_page => l_page, p_plain_url => true)`، وإلا بترجع null. اللينك ده كامل (Friendly URL + checksum).
    - `P0_SEARCH_PAGE` و `P0_SEARCH_URL` و `P0_PAGE_PK` لازم يبقوا جوه Region (ريجون الأزرار في Page 0). الـ Hidden item اللي من غير Region مش بيترندر في الصفحة، فـ `$v` بترجع فاضي وتظهر رسالة "لا توجد شاشة بحث" مع إن الشاشة موجودة.
  - **ممنوع:**
    - `Redirect to Page` بـ `&P0_SEARCH_PAGE.`: بيعمل Submit.
    - `Redirect to URL` بـ `javascript:` أو `f?p=`: بيطلّع المستخدم برا الورك سبيس مع الـ Friendly URLs.
- زرار المسح: `Redirect to URL` = `f?p=&APP_ID.:&APP_PAGE_ID.:&SESSION.::&DEBUG.:0,&APP_PAGE_ID.::`.
- الـ Redirect من Modal لصفحة عادية بيقفل الـ dialog تلقائي، فمفيش Dialog Closed.

### 18. رسالة الحفظ

- الحفظ: `تم الحفظ بنجاح`، والحذف: `تم الحذف بنجاح`، في Success Message بتاع الـ DML process، فورم وجريد.
- بتختفي بعد 3 ثواني، بكود واحد على Page 0 لكل الشاشات:

```javascript
// APEX 21.2: رسالة النجاح بتختفي بعد 3 ثواني (setDismissPreferences من 22.1 ومش موجودة هنا)
(function () {
  var t;
  function autoHide() {
    clearTimeout(t);
    t = setTimeout(function () { apex.message.hidePageSuccess(); }, 3000);
  }
  // رسالة جاية بعد Submit (Process Success Message)
  if ($('#APEX_SUCCESS_MESSAGE').children().length) { autoHide(); }
  // رسالة جاية من Ajax / FOS
  var show = apex.message.showPageSuccess;
  apex.message.showPageSuccess = function () {
    var r = show.apply(this, arguments);
    autoHide();
    return r;
  };
})();
```

- **ممنوع** `apex.message.setDismissPreferences`: دي من APEX 22.1 ومش موجودة في 21.2، وبتوقف الـ DA بخطأ `is not a function`.
- أي API في JavaScript أو PL/SQL لازم يكون موجود في **APEX 21.2** قبل ما يتستخدم.

### 18-ب. مفيش ORA-20001 في رسالة اليوزر

- الأبلكيشن عليه **Error Handling Function** = `APP_ERROR_HANDLER` (Shared Components ← Application Definition ← Error Handling)، والـ function في `LIB_APX_USR` (بتتعمل مع PACKAGES_ALL ، Public Synonym و Grant لـ CUSTOMS):
  - أي خطأ `-20000 .. -20999` (RAISE_APPLICATION_ERROR): الرسالة = النص بس (`APEX_ERROR.GET_FIRST_ORA_ERROR_TEXT`).
  - أي `ORA-20xxx:` جوه الرسالة (زي `#SQLERRM#` في الـ DA) بتتشال، ومعاها سطور `ORA-06512`.
  - الـ FOS Execute PL/SQL بينادي نفس الـ function (error_function_callback)، فالـ DA والـ Process والـ Validation كلهم نفس الشكل.
- الرسايل اللي الباكدج بيبنيها بنفسه (زي `Z_CLEAN_ERR` في DCLN2210) بتشيل أي `ORA-20xxx:` مش أول الرسالة بس.

---

## خامساً: الباكدج والرسائل والوظائف

### 19. باكدج لكل شاشة (الفورم بس)

- **أي باكدج بيبدأ بهيدر النسخة ده** (أول حاجة في الـ spec)، و `PKG_VERSION` **أول subprogram** في الـ body:
  - **بعد** كل تعريفات المتغيرات والـ constants والـ cursors الـ global في الـ body، مش قبلها. PL/SQL بيرفض أي declaration بعد procedure أو function (`PLS-00103: Encountered the symbol "<اسم المتغير>"`).
  - `V_PACKAGE_NAME` = اسم الباكدج، `V_LAST_MODIFY_DT` = تاريخ آخر تعديل `DD-MM-YYYY`، `V_MODIFIED_BY` = اللي عدّل.
  - مع كل تعديل يتسلم: النسخة (`'001'` ← `'002'`) والتاريخ يتحدثوا.

```sql
CREATE OR REPLACE PACKAGE LIB_APX_USR.<PKG> AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := '<PKG>';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := 'DD-MM-YYYY';
   V_MODIFIED_BY       VARCHAR2 (50) := 'Maisara';
   V_INFO              VARCHAR2 (500)
      :=    'PACKAGE NAME :  '
         || V_PACKAGE_NAME
         || CHR (10)
         || CHR (13)
         || V_PKG_VERSION
         || CHR (10)
         || CHR (13)
         || 'MODIFIED DATE : '
         || V_LAST_MODIFY_DT
         || CHR (10)
         || CHR (13)
         || 'MODIFIED BY : '
         || V_MODIFIED_BY;
   -- ... باقي الـ spec
END <PKG>;
/

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.<PKG> AS
   -- المتغيرات والـ constants الـ global الأول
   G_ACTIVITY_MSG VARCHAR2(4000);

   FUNCTION PKG_VERSION RETURN VARCHAR2 IS
   BEGIN
      RETURN (V_PKG_VERSION);
   END PKG_VERSION;
   -- ... باقي الـ body
END <PKG>;
/
```

- باكدج على يوزر `LIB_APX_USR` باسم الصفحة (مثلاً `GRP_MAINT`).
- **Public Synonym** بنفس الاسم، و `GRANT EXECUTE` للـ parsing schema.
- كود الماستر كله جوه الباكدج، والـ process في APEX سطر واحد: `GRP_MAINT.PRE_INSERT;`
- الـ items بتدخل الباكدج **parameters** (`I_<ITEM>` للقراية و `IO_<ITEM>` للكتابة، ستاندرد 19-هـ)، مش `v()`.
- أي قيمة راجعة للشاشة بترجع OUT parameter مربوط بالـ item في الـ process. `apex_util.set_session_state` مسموح بس في الحالات اللي الستاندرد بيسميها (نافذة الوظيفة `FUNIN`)، ودايماً بـ `p_commit => FALSE` (الملحق).
- **اسم أي function أو procedure أو parameter أو variable في الباكدج ما يزيدش عن 30 حرف** (الداتابيز بترفض أطول من كده: `PLS-00114 identifier too long`).
  - الشكل: `<BLOCK>_<ITEM>_<اختصار الـ trigger>`، مثلاً `INSPTR_GRPS_USER_ID_WVI`.
  - اختصارات ثابتة:

    | الـ Trigger | الاختصار |
    |---|---|
    | WHEN-VALIDATE-ITEM | `WVI` |
    | WHEN-LIST-CHANGED | `WLC` |
    | POST-QUERY | `PQ` |
    | Validation | `VAL` |

  - لو لسه أطول من 30 حرف، يتختصر اسم البلوك (مثلاً `DCLTN_GRP_SHIFTS` ← `SHIFTS`)، ويتكتب الاسم الكامل في تعليق فوق الـ function.
  - ده بيشمل **أسماء الـ parameters** (`IO_P<page>_<ITEM>`): لو اسم الـ item طويل، الـ parameter بس هو اللي يتختصر (مثلاً `IO_P1100_L_CTRY_CRTY_ARBC_NAME2` ← `IO_P1100_L_CTRY_ARBC_NAME2`) واسم الـ item يفضل زي ما هو. الفحص بيتعمل بالسكريبت على الملف قبل التسليم، لأن داتابيز التجربة ممكن تقبل لحد 128 حرف.
- الـ Validation والـ Dynamic Action بينادوا الباكدج سطر واحد:
  - على الماستر: `return GRP_MAINT.MGR_ID_VAL;`.
  - على عمود في الـ IG: قيم الصف بتتبعت parameters، مثلاً `return GRP_MAINT.INSPTR_GRPS_USER_ID_VAL(:PORT_CD, :GRP_ID, :USER_ID);`.
- كود الـ IG يفضل على الشاشة، والأعمدة بالـ bind مباشرة (`:EMP_ID`)، ما عدا POST-QUERY بتاع الـ IG (ستاندرد 6).
- ترتيب الباكدج: الماستر الأول، وبعدين functions الـ POST-QUERY لكل grid بنفس ترتيب البلوكات في الـ XML.
- **حاجات SQL بس ممنوعة في PL/SQL**، في الباكدج وفي كود الصفحة كله (Processes، Validations، Conditions، DA، Default):
  - **فانكشنز SQL:** `DECODE`، `NVL2`، `LNNVL`، والـ aggregates (`MAX`، `COUNT`، ...) بتتكتب جوه `SELECT` بس، مش في `IF` أو `:=` (`PLS-00204`). في PL/SQL تتكتب `CASE` أو `IF`.
  - **Subquery جوه expression:** `x := 'a' || (select ...)`، أو `case when ... then (select ...) end`، أو `if exists (select ...)` كلها ممنوعة (`PLS-00103: Encountered the symbol "SELECT"`).
    - القيمة تتقرا الأول بـ `SELECT ... INTO` في متغير، جوه `begin ... exception when no_data_found then ... end;`، وبعدين تتستخدم.
    - `EXISTS` يتعمل بـ `select count(*) into l_cnt ... and rownum = 1`.
    - ده مسموح بس في الـ SQL نفسه: Region Source، LOV، عمود SQL Expression، Condition من نوع `Exists`.
    - حتى جوه `SELECT ... INTO` في الباكدج: scalar subquery كـ argument لدالة (`GREATEST ((SELECT ...), (SELECT ...))`) وقع في الـ Compile عند المالك (`PLS-00103: Encountered the symbol ","`، LL-123). العدّات تتعمل inline views في `FROM` وتتقارن في الـ SELECT: `SELECT GREATEST (C.CNT, D.CNT) INTO v FROM (SELECT COUNT (*) CNT ...) C, (SELECT COUNT (*) CNT ...) D`.
- **ترتيب التعريفات في الـ package body (LL-122):** الـ `CURSOR` و`TYPE` والمتغيرات كلها قبل أول `FUNCTION` / `PROCEDURE` في الـ body، حتى الـ forward declaration (`FUNCTION X (...) RETURN ...;`). تعريف بعد أي subprogram = `PLS-00103: Encountered the symbol "CURSOR"`. لما يتنقل باكدج من الفورم (ProgramUnit PACKAGE) جوه `<SCREEN>_AI`، كيرسوراته تطلع فوق مع متغيرات الـ body، ودواله تفضل مكانها.

```sql
-- غلط
:P1010_HERO_TITLE := 'تعديل ' || (select NAME from T where ID = :P1010_ID);
-- صح
begin
  select NAME into l_name from T where ID = :P1010_ID;
exception
  when no_data_found then l_name := null;
end;
:P1010_HERO_TITLE := 'تعديل ' || l_name;
```

  - مقارنة القيمة المتخزنة بالجديدة مع NULL (بدل `DECODE(a, b, 1, 0) = 1`): function خاصة في الباكدج:

```sql
FUNCTION SAME_VAL (P1 NUMBER, P2 NUMBER) RETURN BOOLEAN IS
BEGIN
  RETURN (P1 = P2) OR (P1 IS NULL AND P2 IS NULL);
END SAME_VAL;
```

  - لو الفورم نفسه فيه `DECODE` جوه `SELECT`، يفضل زي ما هو.

```sql
PROCEDURE PRE_INSERT (I_P2151_GROUP_NAME VARCHAR2,
                      I_P2151_GROUP_TYPE VARCHAR2,
                      IO_P2151_GROUP_ID  IN OUT NUMBER) IS
BEGIN
  -- كود الـ trigger زي ما هو على الـ parameters
  ...
END;
-- الـ process: GRP_MAINT.PRE_INSERT(I_P2151_GROUP_NAME => :P2151_GROUP_NAME, I_P2151_GROUP_TYPE => :P2151_GROUP_TYPE, IO_P2151_GROUP_ID => :P2151_GROUP_ID);
```

```sql
CREATE OR REPLACE PUBLIC SYNONYM GRP_MAINT FOR LIB_APX_USR.GRP_MAINT;
GRANT EXECUTE ON LIB_APX_USR.GRP_MAINT TO <PARSING_SCHEMA>;
```

#### `ORA-01403` ممنوع يوصل للمستخدم خام (`SELECT ... INTO`)

- في الفورم الـ `SELECT INTO` اللي مالقاش صف كان بيوقف الـ trigger، والبيان أو المستورد كانوا إجباريين على الشاشة فماكانش بيوصله. في APEX نفس الـ SELECT بيطلع `ORA-01403: no data found` في debug بدل رسالة.
- **كل `SELECT ... INTO`** في الباكدج أو كود الصفحة (process / validation / DA، ومنها process `New` اللي في Before Header) لازم يبقى متغطي بـ `NO_DATA_FOUND`:
  - لو الفورم نفسه عنده handler لنفس الـ SELECT (في نفس البلوك أو بلوك بره أو في اللي بيناديه، زي رسالة "This <p1> does not exist")، يفضل زي ما هو بالظبط.
  - غير كده الـ SELECT لوحده يتحط في `BEGIN ... EXCEPTION WHEN NO_DATA_FOUND THEN <رسالة عربي ووقف>; END;`:
    - رسالة الفورم لو موجودة لنفس الحالة (زي "خطأ.. رقم البيان غير صحيح ").
    - وإلا رسالة بتقول إيه اللي مش موجود ("خطأ.. المستورد غير مسجل في هذا المنفذ ").
    - في الباكدج `ERR(...)`، وفي كود الصفحة `RAISE_APPLICATION_ERROR(-20001, ...)`.
  - **السبب:** في Forms الـ `NO_DATA_FOUND` اللي مالوش handler بيفشّل الـ trigger فالحفظ بيقف. الوقف برسالة هو نفس البيزنس، و`THEN NULL` كان هيخلي الكود يكمل بقيمة فاضية وده تغيير في البيزنس (DEC-005، CF-06).
  - **استثناء موثق بس:** لو الفورم نفسه بيكمل بعد الـ SELECT الفاشل (مثلاً جوه `WHEN OTHERS THEN NULL` في الفورم)، يفضل زي الفورم ويتكتب في الملخص.
  - مايتحطش handler يبلع الخطأ على SELECT في procedure اللي بيناديها عنده handler برسالة (زي `CITY_LOOKUP`)، عشان الرسالة دي ما تضيعش.
- مستثنى: `SELECT` تجميعي (`COUNT/MAX/MIN/SUM/AVG` من غير `GROUP BY`)، و `FROM DUAL`، و `BULK COLLECT`، واللي جوه بلوك عنده `WHEN NO_DATA_FOUND` أو `WHEN OTHERS` أصلاً.
- لو الفورم بيعمل فحص NULL (`IF :X IS NULL THEN MESSAGE ... RAISE`) **بعد** SELECT بيستخدم نفس القيمة، الفحص يتقدم قبل الـ SELECT عشان المستخدم يشوف رسالة الفورم نفسها.
- الـ items اللي الحفظ معتمد عليها (زي البيان حسب نوعه) ليها Validation على `CREATE` بترجع رسالة الفورم لو فاضية، فالـ processes ماتشتغلش أصلاً.

```sql
BEGIN
  SELECT BUS_ID
    INTO G_BUS_ID
    FROM IMPORTERS
   WHERE PORT_CD  = l_port_cd
     AND IMPR_NBR = P_IMPR_NBR2;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ERR('خطأ.. المستورد غير مسجل في هذا المنفذ ');   -- في كود الصفحة: RAISE_APPLICATION_ERROR(-20001, ...)
END;
```

```sql
-- Validation على البيان (Error Text، شرط :REQUEST = 'CREATE' and نوع البيان = 1)
IF l_dcltn_isn2 IS NULL THEN
  RETURN 'خطأ.. رقم البيان غير صحيح ';
END IF;
```

- **فحص قبل التسليم:** سكربت يلف على كل `SELECT ... INTO` في الباكدج وكود الصفحات ويطلع أي واحد مش متغطي بـ handler، والنتيجة لازم تبقى صفر (غير اللي الـ caller بتاعه عنده handler برسالة).
- **مكان الخطأ في الرسالة:** أي خطأ داتابيز مش متوقع (مش `-20001` اللي الكود نفسه رفعه) بيوصل للمستخدم ومعاه `[<PKG> line N]` من `DBMS_UTILITY.FORMAT_ERROR_BACKTRACE`، عشان لو ظهر `ORA-01403` أو غيره يتعرف مكانه في الباكدج من غير debug.

### 19-أ. مفيش `FORMS_DDL` في الباكدج

`FORMS_DDL` بتاع Forms ما يتنقلش للباكدج خالص، لا كـ procedure بديل ولا كنداء. كل نداء بيتحول حسب اللي جواه:

| في الفورم | في الباكدج |
|---|---|
| `FORMS_DDL('COMMIT')` (بأي حروف أو مسافات) | `COMMIT;` |
| `FORMS_DDL('UPDATE / INSERT / DELETE ... ' \|\| X \|\| ' ...')` | نفس الـ DML كـ **SQL عادي** والقيم متغيرات: `UPDATE DECLARATIONS SET RSK_MNG = P_VAL WHERE PORT_CD = G_D.PORT_CD AND DCLTN_ISN = G_D.DCLTN_ISN;` ، والقيمة النصية اللي كانت بين `'''` و `'''` بتبقى المتغير نفسه |
| `FORMS_DDL('CREATE / DROP SYNONYM ...')` | تتشال (DDL على اليوزر كله مش بيتعمل من الصفحة)، ويتكتب في الملخص |
| `FORMS_DDL('ALTER SESSION ...')` | `EXECUTE IMMEDIATE '...';` |

- بعد `COMMIT;` الـ savepoint بيروح، فالرجوع بعد خطأ بيبقى procedure `Z_ROLLBACK`: `ROLLBACK TO <savepoint>` ولو فشل `ROLLBACK`، فاللي اتعمله commit بيفضل زي الفورم.
- `COMMIT` العادي في كود الفورم (مش جوه `FORMS_DDL`) بيفضل زي ما هو في ستاندرد 2 و 21 (`COMMIT_FORM`).
- `FORMS_DDL` في Forms مش بيرفع خطأ (بيحط `FORM_SUCCESS` بـ FALSE)، والـ SQL العادي بيرفع. أي `FORMS_DDL` كان بيفشل في الفورم (زي قيمة تاريخ متلزقة في النص من غير علامات) يتكتب في الملخص.
- **الفحص:** مفيش `FORMS_DDL` في كود الباكدج (برا التعليقات).

### 19-ج. حاجات من مكتبات الفورم ما تتنقلش للباكدج

| في الفورم | في الباكدج |
|---|---|
| `RAISE FORM_TRIGGER_FAILURE` | `RAISE_APPLICATION_ERROR(-20001, <الرسالة>)`، والرسالة آخر `STR.DISPALERT(..., 'ERROR')` قبلها (في الشاشة الكبيرة function `Z_ERR`). لو الكود فيه `WHEN FORM_TRIGGER_FAILURE`، الـ exception بيتعرف `PRAGMA EXCEPTION_INIT(FORM_TRIGGER_FAILURE, -20001)` عشان يمسكها |
| `CGTE$...` (مكتبة Designer: `CGTE$OTHER_EXCEPTIONS`، `CGTE$CHECK_CONSTRAINT_VIO`، `CGTE$STRIP_...`) | تتشال. `WHEN OTHERS THEN CGTE$OTHER_EXCEPTIONS;` ← `WHEN OTHERS THEN RAISE;`، والخطأ بيظهر للمستخدم من الـ dispatcher / الـ process |
| `CGDV$REF_CODES.SOFT_VAL` (مكتبة Designer) | procedure في الباكدج بيتأكد إن القيمة من `CG_REF_CODES` للـ domain، وإلا رسالة «القيمة غير موجودة في القائمة» |
| `WIN_API_UTILITY.X` (Windows على جهاز المستخدم، زي `SLEEP` بين تقريرين) | تتشال، ويتكتب في الملخص (مش في كومنت) |
| `SET_CONTEXT_VALUE(...)` (application context بتاع جلسة Forms) | يتشال، ويتكتب في الملخص (مالهوش وجود في الداتابيز: `PLS-00201`) |
| `HIJDATE.VALID_HIJ_DATE(d)` (Boolean) | `NVL(HIJDATE_DB.VALID_HIJ_DATE(d, l_msg), 0) = 1` (ستاندرد 27)، والرسالة `l_msg` بتظهر زي ما المكتبة كانت بتعرضها |
| `INTRFACE.MAKE_FIELD_ENTRABLE` | البديل في الباكدج بياخد الـ parameter التالت الاختياري (`'E'`) زي المكتبة |
| `STR.STRFORMAT(:ITEM)` (تنسيق الاسم، زي `REP_STD_NAME := STR.STRFORMAT(:REP_NAME)`) | تتشال، والـ item ياخد القيمة نفسها من غير function: `IO_P<page>_REP_STD_NAME := I_P<page>_REP_NAME;` |
| procedure / function في مكتبة مش موجودة (زي `DCLTN_FN.EXEC_DCLTN_FUNS`) | بديل في الباكدج بيوقف برسالة إن المكتبة مش موجودة، ويتكتب في الملخص ويتطلب الـ source |
| function في باكدج داتابيز موجود بس ناقصة منه في بيئة التطوير (`PLS-00302`، زي `PRICING_DB.IS_PRICING_TARIFF_CD_NEW`) | نداء dynamic (`EXECUTE IMMEDIATE 'BEGIN :r := PKG.F(...); END;' USING ...`) في function بديلة، عشان الباكدج يتعمله compile، ويتكتب في الملخص |

- **الفحص قبل التسليم:** أي `PLS-00201` / `PLS-00302` / `PLS-00306` على حاجة **مش** جدول أو باكدج داتابيز معروف (مكتبة فورم، `CGTE$`، `WIN_API_UTILITY`، فانكشن بعدد parameters غلط) لازم يتصلح، مايتعديش على إنه "external". والـ stubs في بيئة الاختبار لازم تبقى بنفس الـ signatures الحقيقية (زي جدول `HIJDATE_DB` في ستاندرد 27).

### 19-ب. الشاشة الكبيرة (فورم فيه مئات الـ triggers والـ program units)

حتى لو الفورم كبير (زي DCLN2210)، الصفحة بتفضل **Form عادي** بالستاندرد كله. **ممنوع** Ajax Callback عام (`RUN(event, item)`) أو process واحدة بتشغل كل الـ triggers.

- **الـ Form region على جدول البلوك بالـ PK بتاع الجدول** (مش ROWID لو الجدول ليه PK)، و `Initialize form` بيعمل fetch بيه:
  - الـ PK items = أعمدة الـ PK (`Primary Key = Yes`)، و Process `P0_PAGE_PK` قبل `Initialize form` بيملاهم: `PORT_CD` من `:P_CURR_PORT_CD` (ستاندرد 3) والباقي من `:P0_PAGE_PK`.
  - `P0_PAGE_PK CHECK` بيدور بنفس الأعمدة (`PORT_CD = :P_CURR_PORT_CD and DCLTN_ISN = to_number(:P0_PAGE_PK)`)، وبعد الإضافة `P0_PAGE_PK := :P<page>_<PK>`.
  - شاشة البحث بتبعت نفس الـ PK في `P0_PAGE_PK`.
- **كل trigger بيتحول زي ستاندرد 1 / 4 / 5 / 6** بنفس الاسم، والـ process أو الـ DA **سطر واحد** بينادي procedure في الباكدج بنفس اسم الـ trigger:
  - Before Header: `P0_PAGE_PK CHECK` (1) ← `PARAMETERS` (2) ← `P0_PAGE_PK` (5) ← `Initialize form` (10) ← `PRE-FORM` ← `WHEN-NEW-FORM-INSTANCE` ← `POST-QUERY` (`P0_PAGE_PK` مليان) ← `WHEN-CREATE-RECORD` (`P0_PAGE_PK` فاضي) ← `WHEN-NEW-RECORD-INSTANCE` ← `ADJ_FUNS` ← `UI` (آخر واحدة).
  - Validations: `REQUIRED`، والتواريخ الهجري (ستاندرد 27)، و `WHEN-VALIDATE-RECORD`، كلهم `Function Body (returning Error Text)`.
  - After Submit: `RECORD STATUS` ← `PRE-INSERT` (10) ← `PRE-UPDATE` (20) ← `Process form` (40) ← `POST-INSERT` (50) ← `POST-UPDATE` (60) ← `POST-DATABASE-COMMIT` (70) ← `P0_PAGE_PK AFTER INSERT` (80).
  - زي Forms: PRE / POST والـ DML بيشتغلوا بس لو السجل اتغير: process `RECORD STATUS` بيملا `P<page>_REC_STATUS` من `<PKG>.RECORD_STATUS` (`INSERT` / `CHANGED` / `NEW` / `QUERY`)، والشروط عليه، و «حفظ» من غير تغيير رسالته «لا توجد تغييرات للحفظ».
  - كل item trigger (`WHEN-VALIDATE-ITEM` / `WHEN-BUTTON-PRESSED` / `WHEN-CHECKBOX-CHANGED` / `WHEN-NEW-ITEM-INSTANCE` / `KEY-NEXT-ITEM`) = DA اسمه `ITEM_NAME <TRIGGER>` بـ FOS بينادي `<PKG>.<ITEM>_<WVI|WBP|WCC|WNII|KNI>`، وأحداثه `change` / `click` / `change` / `focusin` / `keydown` (Enter).
  - كل وظيفة = Custom DA باسم كودها بينادي `<PKG>.EXEC_FUNS('<الكود>')` (ستاندرد 21).
- **القيم بترجع OUT parameters مربوطة بالـ items** (`<PKG>.PRE_INSERT(:P<page>_A, :P<page>_B ...)`)، **ممنوع** `APEX_UTIL.SET_SESSION_STATE` في الباكدج:
  - الـ items اللي كل trigger بيقراها أو بيكتب فيها (هو وكل اللي بيناديه من كود الفورم) بتتحسب من الكود وقت التحويل، وهي نفسها `Items to Submit` و `Items to Return` في الـ DA.
  - FOS بـ `Suppress Change Event`، عشان القيمة الراجعة ما تشغلش `WHEN-VALIDATE-ITEM` بتاع item تاني (زي Forms).
  - الباكدج بياخد الـ items parameters (ستاندرد 19-هـ). الاستثناء الوحيد `Z_LOAD_ITEMS` اللي بيقرا كل items الصفحة في مكان واحد بـ `v()`.
- **خصايص الـ items والرسايل:** الكود اللي بيغير `SET_ITEM_PROPERTY` / `SET_TAB_PAGE_PROPERTY` بيفضل في الباكدج زي ما هو، والحالة (والـ GLOBALs والـ PARAMETERs) في collection `<PKG>_ST`. كل DA بيرجع `P<page>_UI` (JSON: الرسايل، الخطأ، سؤال `CONFIRM`، حالة كل item وتاب)، وآخر action بيطبقه بـ JS واحد في DA الـ Page Load. والـ process `UI` بتعمل نفس الحاجة وقت فتح الشاشة.
- **سؤال `CONFIRM`:** في DA الإجابة بتتضاف في `P<page>_F_ANSWER` ويتعاد نفس الـ DA (ستاندرد 21). جوه `PRE-INSERT` / `PRE-UPDATE`: زرار الحفظ بيشغل الفحص الأول `<PKG>.SAVE_CHECK` (نفس الـ trigger في savepoint وبيعمل rollback قبل ما يرجع السؤال) عن طريق Native `ON_DEMAND`، ويسأل، وبعدين `apex.page.submit` بنفس الـ REQUEST والإجابات. ممنوع AJAX جوه Before Page Submit (الملحق، Forms Alert). جوه التجربة أي sequence (`NEXTVAL` أو `GNRL.GET_SEQUENCE_VALUE`) بيرجع -1 من غير ما ياخد رقم (`Z_SEQ`)، لأن الـ rollback ما بيرجعش الـ sequence، والرقم بيتاخد في الحفظ الفعلي بس. و`Z_SEQ` (وأي function في الباكدج بتتنادى جوه SQL) لازم تبقى في الـ spec، وإلا `PLS-00231`.
- الكود اللي بيعمل `COMMIT` جوه DA (وظيفة أو trigger): `apex.page.submit('FUN_DONE' / 'SAVE_DONE')` و Branch (ستاندرد 17 / 18).
- **الحقول اللي الكود بيخبيها ما تسيبش فراغ:** الـ region بتاع الفورم والتابات `.container` بيبقى `display:flex; flex-wrap:wrap` و `.row` بيبقى `display:contents`، فالحقول بتتراص ورا بعض (4 في السطر) واللي مستخبي ما ياخدش مكان. اللي مستخبي بيبقى من كود الفورم نفسه (`SET_ITEM_PROPERTY(VISIBLE)` حسب نوع المنفذ ونوع البيان والمهمة)، فمش بيظهر غير لما الكود يظهره.
- **التابات (`SET_TAB_PAGE_PROPERTY`):** لينك التاب في الـ Tabs Container هو `#SR_<static id>`، فالـ JS بيخبي الـ `li` بتاعه (مش الـ region بس). لو التاب المختار استخبى بيتنقل لأول تاب ظاهر، ولو مفيش ولا تاب ظاهر الـ container كله بيستخبى. `LABEL` بيغير اسم التاب. والتابات سطر واحد بيتسكرول (من غير ما تلف لسطرين) والمحتوى على قده.
- الاستاندر التاني كله زي ما هو: Popup LOV، Switch، 4 في السطر بأيقونات، Hero، شاشة البحث.
- **الفحص:** الباكدج يتعمله compile كله، وبعدين compile لكل unit لوحده (الباقي stub) عشان أخطاء التحويل ما تستخباش ورا أول 10 أخطاء؛ الأخطاء اللي بتفضل لازم تكون جداول / باكدجات خارجية بس.

### 19-د. الكومنتات: بيزنس ومختصرة خالص

- الكومنت بيقول **البيزنس** بس، بالعربي وفي سطر واحد: «الوظائف المتاحة للبند المختار»، «التحقق قبل حذف التعهد».
- سطر واحد فوق الـ procedure / function الأساسية، وسطرين بالكتير جوه الكود. الاسم الواضح (ERR / DT / ...) مش محتاج كومنت.
- **ممنوع:** الكود المتعلّق عليه، الفواصل (`-----` / `=====`)، «بيتنادى من / المصدر / الداخل / الخارج / Program Unit»، أسماء الـ triggers والـ processes والـ DA، `[APEX]` / `[ستاندرد N]`، اسم المبرمج والتاريخ ورقم الطلب (CR / DM)، وأي تفاصيل تنفيذ بالإنجليزي.
- مسموح أكواد البيزنس: `FUN_10`، `CD_04410`، `ICC`، اسم الشاشة.
- **الصفحة:** خاصية `Comments` (process / DA / item / region) فاضية، أو سطر بيزنس واحد. ونفس القواعد على الكومنتات جوه كود الـ PL/SQL والـ JS.
- بعد أي توليد أو تعديل: `tools/cleancmt.py <PKG.sql> <out.sql>` للباكدج (وبعده `tools/headers.py` لسطور البيزنس فوق الإجراءات الأساسية)، و `tools/app_cleancmt.py <app.sql> --write` للأبلكيشن. الأداة بتقارن الكود من غير كومنتات قبل وبعد وبتقف لو اتغير أي حرف.
- **مفيش `/*` جوه كومنت `/* ... */`:** Oracle بيقفل الكومنت عند أول `*/`، لكن محرر SQL Commands وبعض المحررات بيعتبروا `/*` التانية كومنت متداخل فيلوّنوا باقي الباكدج كله كومنت. الكومنتات اللي جاية من الفورم الأصلي (زي `/* /* NABIL ... */`) بيتكتب فيها `/*` الداخلية `/ *`، والجنريتور بيعملها لوحده (`std/nestfix.py`). والباكدج بيترن من SQL Scripts أو SQL Developer مش SQL Commands لأن الملف فيه أكتر من statement.

### 19-هـ. مفيش v('ITEM') في الباكدج: parameters

- أي `v('ITEM')` / `nv('ITEM')` في الباكدج (page item أو application item زي `P_CURR_PORT_CD` و `SSO_APP_USER` و `P0_PAGE_PK`) بيبقى **parameter** اسمه `I_<ITEM>` (VARCHAR2 زي ما `v` بترجع، و `nv` ← `TO_NUMBER(I_<ITEM>)`).
- الـ parameter بيتضاف لكل procedure / function بتستخدم الـ item **أو بتنادي حد بيستخدمه** (لحد ما توصل للي الصفحة بتناديه)، في آخر الـ parameters عشان النداءات القديمة بالترتيب ماتتكسرش، وجوه الباكدج بيتعدى بالاسم: `ADD_ACTIVITY(..., I_P_CURR_PORT_CD => I_P_CURR_PORT_CD)`.
- الصفحة بتبعته bind بالاسم: `WVR1010.PRE_DELETE(I_P1010_ISSUED_DT => :P1010_ISSUED_DT, I_P_CURR_PORT_CD => :P_CURR_PORT_CD, ...)` (Process / Validation / DA / شرط / Region query).
- بيتعمل بالسكريبت `vparams.py` (الباكدج + كل النداءات في الأبلكيشن) مش بالإيد، وبعده compile ومقارنة الأخطاء.
- الاستثناء الوحيد: `Z_LOAD_ITEMS` في باكدج الشاشة الكبيرة (DCLN2210) لحد ما يتحسم (بيقرا كل items الصفحة في مكان واحد).

### 19-و. أي item في الكود يتحط في Items to Submit

- أي page item (أو `P0_`) بيتقري في كود بيتنفذ بـ AJAX (where / if / query / PL/SQL) لازم يبقى في **Items to Submit** بتاعه:
  - DA `FOS - Execute PL/SQL Code`: الكود ← Items to Submit (`p_attribute_02`).
  - Region (IG / Classic Report / IR / Cards / Chart): الـ query والشرط وأعمدة الـ IG (Source / LOV / Read Only) ← `Page Items to Submit`.
  - Page item Popup LOV: الـ LOV query ← `Items to Submit`.
- الـ item اللي الكود بيكتب فيه بس (`:X := ...`) مكانه Items to Return مش Submit. الـ application items (`P_CLASS_CD`, `V_JOB_ID`...) مش بتتبعت (في السيشن أصلاً)، وأعمدة الـ IG (`:ITEM_TYPE_CD`) مش page items.
- اللي في القايمة بيفضل بترتيبه (المكرر بس بيتشال)، والناقص بيتضاف في الآخر.
- بيتعمل بالسكريبت `tools/items_submit.py` على الأبلكيشن كله بعد أي تعديل في كود الصفحة.

### 19-ز. الباكدج للـ processes والـ DA ، والـ query على الصفحة

- الـ Processes والـ Validations والـ Dynamic Actions (PL/SQL) بتنادي الباكدج بس، ومفيش منطق مكتوب فيها. أي process أو validation فيها منطق (DECLARE / IF / SELECT / CASE / ...) بتبقى procedure / function في باكدج الشاشة باسم الـ process (`WVR_ITEMS PRE-INSERT` ← `WVR_ITEMS_PRE_INSERT`)، والصفحة بتناديها بالاسم: `WVR1010.WVR_ITEMS_PRE_INSERT(I_P0_PAGE_PK => :P0_PAGE_PK, IO_ITEM_SER_NBR => :ITEM_SER_NBR, ...);`.
  - كل `:ITEM` أو `:COLUMN` في الكود parameter بالاسم: `I_<NAME>` للقراية، و `IO_<NAME>` (IN OUT) لو الكود بيكتب فيه (`:=` أو `INTO` أو OUT في procedure).
  - اللي بيفضل على الصفحة: الإسناد البسيط (`:PORT_CD := :P_CURR_PORT_CD`)، والـ `null`، ونداء الباكدج الواحد، و process «New» (تجهيز السيشن العام)، والـ JavaScript.
  - الأداة: `tools/move_procs.py <app.sql> <فولدر الباكدجات>`.
- query الريجون (الـ IG وريجون البحث) بيفضل **على الصفحة** (SQL Query) زي ما هو، مش في الباكدج.
- أي item بيمثل `:PARAMETER.X` أو `:GLOBAL.X` من الفورم بيبقى **application item بنفس الاسم في الـ XML** (`:PARAMETER.P_BRKR_NBR` ← `P_BRKR_NBR`)، مش page item. الأداة: `tools/move_regions.py <app.sql> <فولدر الباكدجات> --globals-only`.
- مفتاح السجل المفتوح في Page 0 اسمه `P0_PAGE_PK`، والـ parameter بتاعه في الباكدج `I_P0_PAGE_PK`.

### 20. رسايل الـ Dynamic Actions بـ FOS 21.2

| الحالة | الـ Plugin |
|---|---|
| تنفيذ كود من DA | `FOS - Execute PL/SQL Code` |
| خطأ inline على item أو عمود | `FOS - Message Actions` |
| معلومات / تحذير / نجاح | `FOS - Notifications` |
| تأكيد (زي قبل الحذف) | plugin التأكيد بتاع FOS |

- رسالة "تم الحفظ بنجاح" بعد الـ submit تفضل رسالة APEX العادية (ستاندرد 18).
- أسماء الـ plugins تتطابق مع اللي في Shared Components في الأبلكيشن الاستاندرد.
- شروط الـ DA وأكشناته (Client-side وServer-side) بتتنقل من الأصل زي ما هي، حتى لو الكود بقى نداء باكدج أو الأكشن بقى FOS، وتتراجع أكشن أكشن قبل التسليم (UI-DA-003، DEC-038).

### 21. زرار الوظائف

- الوظائف هي اللي الفورم كان بيحملها بـ `TMPLT.LOAD_FUNCTIONS(P_USER_ID, P_MODULE_ID)` في الشريط الجانبي (`LSIDE.FN*`)، وأزرار اللستة (`WHEN-BUTTON-PRESSED` بتاع الـ LOV) مش وظائف، دي بتبقى Popup LOV.
- **Shared Component:** List ديناميك اسمها `Page Functions` (Type = SQL Query) على جدول الوظائف:
  - `SC_SYSTEM_OBJECTS FUN` (الوظيفة) و `SC_SYSTEM_OBJECTS SCREN` (الشاشة) و `SC_SYSOBJ_ROLE_PRIVS SOF`، و `FUN.SYS_STATUS = 1` و `FUN.MAINSYSOBJ_ID = SCREN.SYSOBJ_ID`.
  - الشاشة الحالية: `SCREN.SYS_OS_FILE_NAME` (من غير الامتداد) = **Page Name** بتاع `:APP_PAGE_ID` (ستاندرد 15)، فنفس الـ List بتشتغل لكل الشاشات.
  - صلاحيات المستخدم: Roles المستخدم + Roles الجروبات ناقص الـ Roles المستبعدة (`SC_USER_ROLES` / `SC_GROUP_ROLES` + `SC_USER_GROUPS` / `SC_USER_EXCLUDED_ROLES`) على `:SSO_APP_USER` و `:P_CURR_PORT_CD`.
  - الـ Target: `apex_page.get_url` للصفحة اللي Page Name بتاعها = اسم ملف الوظيفة، مع `p_clear_cache => '0,<page>'`. لو الصفحة فيها item اسمه `P<page>_MODULE_ID` بيتبعتله `FUN.SYSOBJ_ID`.
  - لو الوظيفة لسه ماتحولتش لصفحة: `javascript:apex.message.alert('الوظيفة «...» لم يتم تحويلها إلى APEX بعد');`.
- **ريجون "الوظائف" في كل صفحة شاشة** (مش على Page 0) = **Classic Report** بـ Template **Badge List** مبني على query الوظايف بتاع الشاشة (زي ملف «كود الوظائف»):
  - Name = `الوظائف`، Static ID = `FUNCS`، CSS Classes = `cg-funcs`، Template = `Inline Dialog` (الـ ID من f202604)، Template Options = `#DEFAULT#:js-dialog-size600x400` (**Medium**)، Sequence 990.
  - Type = `Classic Report` (`NATIVE_SQL_REPORT`)، Report Template = **`Badge List`** (الـ ID من f202604)، Component Options = `#DEFAULT#:t-BadgeList--small:t-BadgeList--stacked`، فالوظايف **stack** تحت بعض: سطر **رفيع** لكل وظيفة (خط 14px، padding `8px 14px`، مش كروت مربعة ولا خط كبير). 500 صف، و No Data = «لا توجد وظائف متاحة».
  - الأعمدة: `LABLE` و `EVENT` و `ICON` Hidden، و `URL` Link: Target = `javascript:void(apex.theme.closeRegion('FUNCS'),apex.event.trigger(document,'#EVENT#'));` و Link Text = `<span class="fa #ICON#" aria-hidden="true"></span> #LABLE#` (الأيقونة جنب الاسم).
  - **Inline CSS على الصفحة نفسها** (مش في الـ Theme Style، لأنه مش بيتطبق) = `FUNCS_CSS` في `funcs_region.py`: بيخفي الـ pagination («1 - 1» بيغطي اسم الوظيفة) والـ label، ويخلي كل وظيفة سطر بعرض الريجون بارتفاع صغير (`.t-BadgeList-item` 100% و `.t-BadgeList-wrap` padding `8px 14px` و `.t-BadgeList-value` 14px/20px، والأيقونة 16px جنب الاسم).
  - **ممنوع** Media List أو List للوظايف: الـ Badge List (stacked) هو الشكل المعتمد.
  - **أيقونة لكل وظيفة حسب اسمها** (عمود `ICON`)، بنفس الترتيب ده (أول كلمة تطابق):

| الكلمة في اسم الوظيفة | الأيقونة |
|---|---|
| الغاء / إلغاء | `fa-times-circle` |
| حذف | `fa-trash-o` |
| تأجيل / تاجيل / تمديد | `fa-calendar-plus-o` |
| استثناء / إستثناء | `fa-shield` |
| طباعة / إشعار / اشعار | `fa-print` |
| تسديد / سداد | `fa-money` |
| تثبيت | `fa-check-circle` |
| ايقاف / إيقاف / غير فعال | `fa-pause-circle` |
| إضافة / اضافة | `fa-plus-circle` |
| تعديل | `fa-pencil` |
| استعلام / عرض | `fa-search` |
| غير كده | `fa-cog` |

  - Items to Submit = `P0_PAGE_PK` و `P<page>_MODULE_ID` والـ key بتاع السجل (وصف الديتيل المختار لو `ADJ_FUNS` بيعتمد عليه).
  - الـ Source:

```sql
SELECT DISTINCT fun.SYS_ANAME LABLE, NULL URL, fun.SYS_OS_FILE_NAME EVENT
  FROM SC_SYSTEM_OBJECTS    fun,
       SC_SYSTEM_OBJECTS    scren,
       SC_SYSOBJ_ROLE_PRIVS SOF
 WHERE     fun.SYS_STATUS = 1
       AND fun.MAINSYSOBJ_ID = scren.SYSOBJ_ID
       AND fun.SYSOBJ_ID = SOF.SYSOBJ_ID
       AND scren.SYS_OS_FILE_NAME = '<SCREEN>'           -- اسم الشاشة (VCRD2010 / WVR1040)
       AND scren.SYSOBJ_ID = :P<page>_MODULE_ID           -- SYSOBJ_ID بتاع الشاشة
       AND SOF.ROLE_ID IN
              (SELECT UR.ROLE_ID
                 FROM SC_USER_ROLES UR
                WHERE     UR.USER_ID = :SSO_APP_USER
                      AND UR.PORT_CD = :P_CURR_PORT_CD
                      AND UR.UR_ACTIVE = 1
               UNION
               SELECT GR.ROLE_ID
                 FROM SC_GROUP_ROLES GR, SC_USER_GROUPS UG
                WHERE     UG.PORT_CD = :P_CURR_PORT_CD
                      AND UG.USER_ID = :SSO_APP_USER
                      AND GR.GROUP_ID = UG.GROUP_ID
                      AND GR.GR_ACTIVE = 1
               MINUS
               SELECT ROLE_ID
                 FROM SC_USER_EXCLUDED_ROLES UER
                WHERE     UER.USER_ID = :SSO_APP_USER
                      AND UER.PORT_CD = :P_CURR_PORT_CD
                      AND UER.UER_ACTIVE = 1)
       AND fun.SYS_OS_FILE_NAME IN
              (SELECT *
                 FROM TABLE (
                         apex_string.split (
                            p_str   => LIB_APX_USR.<PKG>.ADJ_FUNS(I_P<page>_MODULE_ID => :P<page>_MODULE_ID),  -- parameters مش v() (ستاندرد 19-هـ)
                            p_sep   => ',')))
       AND :P<page>_<PK_ITEM> IS NOT NULL                -- فيه سجل مفتوح
```

  - الـ query بتاعة الشاشة (فوق) بتتحط **زي ما هي** جوه select بأعمدة الريبورت:

```sql
SELECT F.LABLE, F.URL, F.EVENT,
       CASE WHEN INSTR(F.LABLE, 'الغاء') > 0 OR INSTR(F.LABLE, 'إلغاء') > 0 THEN 'fa-times-circle'
            ...                                    -- باقي الجدول بالترتيب
            ELSE 'fa-cog' END ICON
  FROM ( <query الوظايف> ) F
 ORDER BY F.LABLE
```

  - الكود في `funcs_region.py` (`badge_sql()` و `region_badge()` و `FUNCS_CSS`)، والـ CSS بيتحط في `p_inline_css` بتاع `create_page`.
  - لو الوظايف بتعتمد على صف ديتيل: DA `ITEM SELECTED` بيعمل `apex.region('FUNCS').refresh();`.
  - `P<page>_MODULE_ID` بيتملا في Process `PARAMETERS` بـ `:P<page>_MODULE_ID := :SYSOBJ_ID;` على طول (STD-1.0.5، DEC-020): الـ MODULE_ID هو `SYSOBJ_ID` بتاع الشاشة، وده Application Item جلوبال. ممنوع `SELECT MIN(SYSOBJ_ID)` أو دالة `GET_MODULE_ID` في الباكدج؛ الباكدج بياخد `I_P<page>_MODULE_ID` ويستخدمه زي ما هو.
  - **اللي بيظهر = اللي `<PKG>.ADJ_FUNS` بيرجعه بس**، فلو `ADJ_FUNS` في الفورم `NULL;` (كل الوظايف متاحة) الفانكشن في الباكدج بتعمل `V_SYS_OS_FILE_NAME := NULL; ENABLE_ALL_FUNS(I_P<page>_MODULE_ID); RETURN V_SYS_OS_FILE_NAME;`، مش `RETURN NULL`.
  - كل `EVENT` لازم يبقى ليه Custom DA بنفس الكود في الصفحة (`EXEC_FUNS` تحت).
- **Page 0:**
  - زرار `FUNCS` في ريجون الأزرار (Sequence 60) بعنوان "الوظائف" وأيقونة `fa-th-large`، CSS Classes = `cg-b-funcs`، Action = Defined by Dynamic Action، بشرط `Exists` على query الوظائف، فبيظهر **بس** لو الشاشة ليها وظائف للمستخدم.
  - DA `FUNCS OPEN` على Click الزرار: `apex.theme.openRegion('FUNCS');`.
  - مفيش ريجون وظائف على Page 0.
- **الضغط على وظيفة:** لو ليها Custom DA، الـ Target بيقفل الريجون الأول (`apex.theme.closeRegion('FUNCS');`) وبعدين `apex.event.trigger(...)`، وغير كده Redirect لصفحتها.
- **حد الـ 4000 byte:** أي query أو نص بيتحط في parameter مش CLOB في الـ export (`p_list_query` بتاع List، شروط `Exists`، `p_lov`، كود JavaScript في DA) لازم يبقى أقل من 4000 byte (العربي بـ 2 byte للحرف)، وإلا الـ import بيقع بـ `ORA-01461: can bind a LONG value only for insert into a LONG column`.
  - الـ query بتتكتب في الـ export من غير comments ومن غير مسافات زيادة.
  - لو لسه أكبر، المنطق بيتنقل لـ view أو function في الداتابيز والـ query بتناديها.
  - **فحص قبل التسليم:** سكربت بيلف على كل parameters الـ export ويطلع أي واحد فوق 3800 byte (غير الـ CLOB).
- **Parameters الموديول:** الشاشة اللي ليها parameters في `SC_PORT_SETTING` (اللي `Execute_Function` كان بيبعتها) بيبقى فيها hidden item `P<page>_MODULE_ID`، و Process `PARAMETERS` في Before Header بيقرا القيم بفانكشن في الباكدج (`GET_PARAM`). من غير موديول بياخد أول موديول فعال ملفه اسم الشاشة، وإلا القيمة الافتراضية في الـ XML. الـ Branch ولينك البحث بيبعتوا `P<page>_MODULE_ID` معاهم.
- **`ADJ_FUNS` و `EXEC_FUNS` (كل الشاشات):** الفورم فيه الاتنين program units، ولازم يتقروا في كل شاشة.
  - **كود الوظيفة = `SC_SYSTEM_OBJECTS.SYS_OS_FILE_NAME` بتاع الوظيفة** (`FUN.SYS_OS_FILE_NAME`)، وهو نفسه اللي `EXEC_FUNS` بيستقبله، وغالباً بيبدأ بـ `CD` (زي `CD23_VCARD`).
  - **في كل باكدج شاشة** الاتنين بيتعملوا **functions** دايماً، حتى لو الفورم فيه `NULL;`:

```sql
-- Spec
FUNCTION ADJ_FUNS (I_P<page>_MODULE_ID VARCHAR2) RETURN VARCHAR2;  -- أكواد الوظايف المتاحة مفصولة بـ ','
FUNCTION EXEC_FUNS (P_FUN_CD VARCHAR2) RETURN VARCHAR2; -- بتنفذ فرع الوظيفة، وبترجع رسالة خطأ أو NULL

-- Body (لما ADJ_FUNS في الفورم NULL;): كل وظايف الشاشة، مش RETURN NULL
FUNCTION ADJ_FUNS (I_P<page>_MODULE_ID VARCHAR2) RETURN VARCHAR2 IS
BEGIN
  V_SYS_OS_FILE_NAME := NULL;
  ENABLE_ALL_FUNS(I_P<page>_MODULE_ID);
  RETURN V_SYS_OS_FILE_NAME;
END ADJ_FUNS;

-- Body (لما EXEC_FUNS في الفورم NULL;)

FUNCTION EXEC_FUNS (P_FUN_CD VARCHAR2) RETURN VARCHAR2 IS
BEGIN
  RETURN NULL;
END EXEC_FUNS;
```

  - لو `ADJ_FUNS` في الفورم `NULL;` (زي WVR1010)، الفانكشن بترجع كل وظايف الشاشة بـ `ENABLE_ALL_FUNS` (شوف ريجون الوظائف فوق). مفيش item `P<page>_ADJ_FUNS` في أي صفحة (UI-FUN-014).
  - لو `EXEC_FUNS` في الفورم `NULL;`، مفيش Custom DA.
  - **`ENABLE_FUN` / `DISABLE_FUN` / `ENABLE_ALL_FUNS` (إجباري في كل باكدج شاشة):** بديل `TMPLT.ENABLE_FUN` / `TMPLT.DISABLE_FUN`، بيتنسخوا زي ما هم في الـ Body، ومتعرفين في الـ Spec مع المتغير `V_SYS_OS_FILE_NAME`:

```sql
-- Spec
V_SYS_OS_FILE_NAME  VARCHAR2(4000);   -- الوظايف المتاحة مفصولة بـ ','
PROCEDURE ENABLE_FUN (P_SYS_OS_FILE VARCHAR2);
PROCEDURE DISABLE_FUN (P_SYS_OS_FILE VARCHAR2);
PROCEDURE ENABLE_ALL_FUNS (P_MAINSYSOBJ_ID VARCHAR2);

-- Body
 PROCEDURE ENABLE_FUN (P_SYS_OS_FILE VARCHAR2)
   AS
   BEGIN
      IF V_SYS_OS_FILE_NAME IS NULL
      THEN
         V_SYS_OS_FILE_NAME := P_SYS_OS_FILE;
      ELSE
         V_SYS_OS_FILE_NAME := V_SYS_OS_FILE_NAME || ',' || P_SYS_OS_FILE;
      END IF;
   END ENABLE_FUN ;
   PROCEDURE DISABLE_FUN (P_SYS_OS_FILE VARCHAR2)
   IS
   BEGIN
      V_SYS_OS_FILE_NAME :=
         REPLACE (V_SYS_OS_FILE_NAME, '' || P_SYS_OS_FILE || '', NULL);
   END DISABLE_FUN ;

   PROCEDURE ENABLE_ALL_FUNS (P_MAINSYSOBJ_ID VARCHAR2)
   IS
   BEGIN
      FOR I
         IN (SELECT DISTINCT FUN.SYS_ANAME        LABLE,
                             NULL                 URL,
                             FUN.SYS_OS_FILE_NAME EVENT,
                             FUN.SYSOBJ_ID
               FROM SC_SYSTEM_OBJECTS    FUN,
                    SC_SYSTEM_OBJECTS    SCREN,
                    SC_SYSOBJ_ROLE_PRIVS SOF
              WHERE     FUN.SYS_STATUS = 1
                    AND FUN.MAINSYSOBJ_ID = SCREN.SYSOBJ_ID
                    AND FUN.SYSOBJ_ID = SOF.SYSOBJ_ID
                    AND FUN.MAINSYSOBJ_ID = P_MAINSYSOBJ_ID)
      LOOP
         ENABLE_FUN (I.EVENT);
      END LOOP;
   END ENABLE_ALL_FUNS ;
```

  - **`ADJ_FUNS` (الوظايف المتاحة):**
    - **بيتكتب as-is من الفورم:** `V_SYS_OS_FILE_NAME := NULL;` وبعدين نفس سطور الفورم بنفس الترتيب والشروط، و `TMPLT.ENABLE_FUN('X')` ← `ENABLE_FUN('X')` و `TMPLT.DISABLE_FUN('X')` ← `DISABLE_FUN('X')` (حتى سطور `DISABLE_FUN` اللي في الأول والسطور المتعلقة تفضل متعلقة)، والـ items parameters أو record الباكدج، وفي الآخر `RETURN V_SYS_OS_FILE_NAME;`. مفيش list محلية ولا منطق مختصر.
    - `DISABLE_FUN` بيسيب `,,` في النص، والتقسيم (`apex_string.split`) بيتجاهل الفاضي.
    - منطقه بيتنقل لـ `<PKG>.ADJ_FUNS` وبترجع أكواد الوظايف المسموحة **مفصولة بـ `,`**، بنفس شروط الفورم بالظبط (الـ items parameters).
    - مفيش hidden item `P<page>_ADJ_FUNS`: الـ process `ADJ_FUNS` في Page 0 بينادي `<PKG>.ADJ_FUNS` لحظة فتح القايمة بقيم الصفحة الحالية (UI-FUN-014).
    - List `Page Functions` (Shared) بتعرض كل الوظايف حسب الصلاحيات والموديول، وكل صف فيه كوده (`data-fun`)، والـ DA `FUNCS OPEN` بيخبي اللي `ADJ_FUNS` مارجعتهوش (UI-FUN-014).
  - **`EXEC_FUNS` (تنفيذ الوظيفة):** كل وظيفة ليها فرع في `EXEC_FUNS` تبقى **Dynamic Action** على الصفحة:
    - Name = كود الوظيفة (`CD23_VCARD`).
    - When: Event = `Custom`، Custom Event = **كود الوظيفة** (`CD23_VCARD`)، Selection Type = `JavaScript Expression`، JavaScript Expression = `document`.
    - الـ Actions = كود الفرع: الـ PL/SQL جوه `<PKG>.EXEC_FUNS` في `CASE P_FUN_CD WHEN 'CD23_VCARD' THEN ...`، وبتتنادى بـ `FOS - Execute PL/SQL Code`، ولو رجعت رسالة تظهر بـ FOS وماتكملش (ستاندرد 20).
    - **as-is:** الـ `CASE` بينادي **نفس الـ program unit** اللي الفورم بيناديه بنفس الاسم (`FUN_60`، `FUN_92`، ...)، وكل program unit بيتحول procedure أو function في الباكدج **بنفس الكود سطر بسطر**، وكل program unit هو بيناديه كمان (`START_SUPPORT`، `ADD_COLL_ORDER_TYPE_7`، `GET_NEXT_COLL_ORDR_NBR`، ...). ممنوع دمج وظيفتين في procedure واحدة بـ parameters، أو اختصار أو تخطي أي جزء. اللي بيتغير بس: `:ITEM` ← record الباكدج / parameter، `:GLOBAL.X` ← متغير `G_X` في الباكدج، `HIJDATE` ← `HIJDATE_DB`، `ACTIVITY.ADD_ACTIVITY` ← `ADD_ACTIVITY`، `STR.DISPALERT(...,'ERROR')` + `RAISE FORM_TRIGGER_FAILURE` ← `ERR`، `'INFORMATION'` ← `ADD_INFO`، `COMMIT` ← تعليق `-- COMMIT` (الحفظ في آخر `EXEC_FUNS`).
    - **التأكيد `STR.DISPALERT(..., 'USR_CONFIRM')`** ← `USR_CONFIRM(P_MSG) RETURN BOOLEAN` في الباكدج = `APX_ASK.ASK(P_MSG, 'نعم', 'لا') = APX_ASK.C_ALERT_BUTTON1`: بتاخد الإجابة رقم N من hidden `P<page>_F_ANSWER` (`1,2,...`)، ولو مش موجودة بترفع `APX_ASK.E_ASK`، و `EXEC_FUNS` بيعمل `ROLLBACK TO SAVEPOINT` (متعمل أول `EXEC_FUNS`) ويرجع `'CONFIRM:' || السؤال`. الـ JS بيعرض نافذة `ASK_DLG`، ويزود رقم الزرار على `P<page>_F_ANSWER`، ويعيد نفس الـ custom event بـ `{keep: true}` (Action 10 بيفضّي `F_ANSWER` لو مفيش `keep`). كده الوظيفة بتتنفذ من الأول بالإجابات ومفيش حاجة بتتحفظ قبل آخر سؤال. كل الأنماط (نعم/لا، استمرار، 3 اختيارات، سؤال وقت الفتح) في الملحق: «سؤال المستخدم من الكود».
    - **`RAISE FORM_TRIGGER_FAILURE` من غير رسالة** (المستخدم رفض أو قفل شاشة) ← `RAISE APX_ASK.E_ABORT`، و `EXEC_FUNS` بيعمل rollback ويرجع `'ABORT'`، والـ JS مابيعملش حاجة.
    - لو الوظيفة ليها صفحة متحولة، آخر Action: `if (this.data && this.data.url) apex.navigation.redirect(this.data.url);`، إلا لو الفرع في الفورم كان بيلغي الـ CALL_FORM (`Destroy_Parameter_List`).
  - **الـ List `Page Functions` (Shared)** مش بتتحط في ريجون الوظائف تاني؛ query بتاعتها بيفضل شرط `Exists` لزرار «الوظائف» في Page 0 بس.
- **`ADJ_FUNS` بيتغير حسب صف الديتيل** (الفورم بيناديه في `PRE-RECORD` / `WHEN-NEW-RECORD-INSTANCE` بتاع بلوك ديتيل، زي WVR1040):
  - hidden item `P<page>_ITEM_SER` (أو اسم الـ key بتاع الصف) بيشيل الصف المختار.
  - `<PKG>.ADJ_FUNS` **function واحدة بنفس كود الفورم** (`DISABLE_FUN` للكل ← `IF` الصف موجود ← فروع النوع بـ `ENABLE_FUN` ← `RETURN V_SYS_OS_FILE_NAME`)، وكل `:ITEM` في الفورم بقى **parameter** (ستاندرد 19-هـ): `ADJ_FUNS(I_P<page>_ITEM_SER, I_P<page>_ITEM_TYPE_CD, I_P<page>_ITEM_ISSUE_DT, ...)`. مفيش `ADJ_ROW` / `ADJ_FUNS_ROW` ومفيش قراية من الجدول جوه ADJ_FUNS. لو مفيش صف مختار مفيش وظايف (زي الفورم).
    - `:GLOBAL.STATUS_DATE1` بيتحسب جواها من parameter `ITEM_END_DT` زي POST-QUERY، والتواريخ بتيجي نص بالـ mask بتاع الـ grid (`YYYY-MM-MI`) وبتتحول بـ `DT()`.
    - `V_SYS_OS_FILE_NAME := NULL` أول الـ function (الـ package state بيفضل بين النداءات).
    - لكل قيمة hidden item `P<page>_<COL>`، والعمود اللي مش في query الـ grid بيتضاف عمود Hidden (Query Only).
  - Before Header: `:P<page>_ITEM_SER := null;` (من غير `P<page>_ADJ_FUNS`، UI-FUN-014).
  - DA `ITEM SELECTED` على الـ IG، Event = `Selection Change [Interactive Grid]` (`NATIVE_IG|REGION TYPE|interactivegridselectionchange`)، والـ IG `Select First Row = Yes`:
    1. JavaScript: `$s('P<page>_ITEM_SER', ...)` وكل قيم الصف اللي ADJ_FUNS محتاجاها: `$s('P<page>_<COL>', gv('<COL>'), null, true);` (`gv` بترجع `.v` لعمود الـ LOV، ولو مفيش صف: فاضي).
    2. مفيش FOS لـ `ADJ_FUNS` ولا refresh: زرار «الوظائف» بيبعت الـ items دي لحظة الفتح (UI-FUN-014).
  - `<PKG>.EXEC_FUNS`: الـ dispatch **سلسلة `IF f_code = '<CODE>' THEN FUN_xx; END IF;` زي الفورم**، وقبلها بيتأكد إن الكود في `ADJ_FUNS(...)` بقيم الصف من الجدول (`G_R` بعد `LOAD_ITEM`، التواريخ بـ `DS()`)، وإلا رسالة «هذه الوظيفة غير متاحة للبند المختار». بيفضل function عشان بيرجع `'DIALOG'` / `'CONFIRM:'` / `'ABORT'` للصفحة.
- **الوظيفة اللي محتاجة إدخال من المستخدم** (الفرع في الفورم بيفتح items للكتابة `ENABLED / UPDATE_ALLOWED` والمستخدم يحفظ بعدها):
  - `EXEC_FUNS` بيبقى ليه overload بخطوة: `FUNCTION EXEC_FUNS (P_FUN_CD VARCHAR2, P_STEP NUMBER) RETURN VARCHAR2;`، و `EXEC_FUNS(P_FUN_CD)` = الخطوة 1.
    - **خطوة 1** (الضغط على الوظيفة): بتعمل الفحوص وتغييرات الفرع، وتملا items النافذة بقيم السجل (`apex_util.set_session_state`)، وترجع `'DIALOG'` من غير حفظ.
    - **خطوة 2** (زرار «تنفيذ»): بتعيد الخطوة 1، وتاخد اللي المستخدم كتبه (parameters `I_P<page>_F_...`) بفحوص `WHEN-VALIDATE-ITEM` بتاعته، وبعدين `PRE-UPDATE` و `UPDATE` (ستاندرد 2).
  - ريجون **`Inline Dialog`** Static ID = `FUNIN` (اسمه «بيانات الوظيفة»، CSS `zatca-forms cg-form`، `js-dialog-size720x480`)، فيه items `P<page>_F_<COLUMN>` (2 في السطر، أيقونات ستاندرد 8، والتاريخ الهجري بـ `hijri-date-default`)، وزرار `RUN` «تنفيذ» (`cg-b-save` / `fa-check`، Position = Below Region). ده الزرار الوحيد المسموح على الشاشة.
  - Custom DA الوظيفة: (10) `$s('P<page>_F_FUN', '<CODE>')` (ويفضّي `P<page>_F_ANSWER` لو مفيش `this.data.keep`) ← (20) FOS `EXEC_FUNS('<CODE>')` (Submit `P0_PAGE_PK` والصف و `P<page>_F_ANSWER`) بيرجع `P<page>_FUN_RES` و items النافذة ← (30) لو `'CONFIRM:...'` تأكيد وإعادة، ولو `'ABORT'` ولا حاجة، ولو `'DIALOG'`: يظهر items الوظيفة بس (`apex.item(i).show()/hide()`)، وأي حقل للعرض بس `readonly` (مش Read Only)، و `apex.theme.openRegion('FUNIN')`؛ غير كده `apex.page.submit('FUN_DONE')`.
  - **Popup LOV في النافذة:** FOS بيرجع القيمة بس، فالحقل بيعرض الرقم. الباكدج بيملا hidden `P<page>_F_<COL>_D` بنص القايمة، والـ JS بيعمل `apex.item(i).setValue($v(i), $v(i + '_D'), true)`.
  - زرار `RUN`: DA بيعمل تأكيد الفورم لو موجود (`STR.DispAlert(..., 'CFG_ASK_COMMIT')` ← `apex.message.confirm` بنفس النص) وبعدين `apex.event.trigger(document, '<PAGE>_RUN')`. Custom DA `<PAGE>_RUN`: FOS `EXEC_FUNS(:P<page>_F_FUN, 2)` (Submit الـ PK والصف و items النافذة) ← `apex.theme.closeRegion('FUNIN'); apex.page.submit('FUN_DONE');`.
- **بعد أي وظيفة:** `apex.page.submit('FUN_DONE')`، و Process `FUN DONE` (`null;`) بشرط Request = `FUN_DONE` ورسالة «تم تنفيذ الوظيفة بنجاح»، فالصفحة بترجع بالبيانات الجديدة ورسايل `INFO_LOAD`. Process حفظ الـ IG بشرط Request = `SAVE` عشان `FUN_DONE` ما يحفظش الجريد.
- **وظيفة بتفتح شاشة لسه ماتحولتش** (`CALL_FORM` لـ `SUPPORT_ENTRY` مثلاً): الـ `CALL_FORM` بيبقى procedure لوحده (`CALL_SUPPORT_ENTRY`) بيرفع رسالة «هذه الوظيفة تحتاج شاشة ... ولم يتم تحويلها إلى APEX بعد»، وفوقه وتحته **كود الفورم كامل as-is** (الـ GLOBALs اللي الشاشة بتملاها متغيرات `G_*`)، فلما الشاشة تتحول الـ procedure ده بس اللي بيتغير. ويتكتب في الملخص.
- **الوظيفة اللي بتفتح عمود للكتابة بعد شروط** (زي `ITEM_END_DT` في `FUN_70` / `FUN_92` بعد `SUPPORT_ENTRY`): procedure `<COL>_INPUT` في الباكدج، في الخطوة 1 بيعمل `G_NEED_DIALOG := TRUE` ويملا `P<page>_F_<COL>`، و `EXEC_FUNS` بيرجع `'DIALOG'`؛ وفي الخطوة 2 بياخد القيمة بفحصها. الوظيفة ليها مكان في `F_SHOW` بالـ item ده.

```
Dynamic Action: CD23_VCARD
  When       : Event = Custom | Custom Event = CD23_VCARD
               Selection Type = JavaScript Expression | JavaScript Expression = document
  True  10   : FOS - Execute PL/SQL Code -> :P<page>_FUN_MSG := <PKG>.EXEC_FUNS('CD23_VCARD');
  True  20   : Execute JavaScript Code   -> if (this.data && this.data.url) apex.navigation.redirect(this.data.url);
```

---

## سادساً: المرجع البصري

- **كل الشاشات بنفس الطريقة** (زي ملف «كود الوظائف»): في الباكدج `V_SYS_OS_FILE_NAME` + `ENABLE_FUN` / `DISABLE_FUN` / `ENABLE_ALL_FUNS` + `ADJ_FUNS(<parameters>) RETURN VARCHAR2` (الأكواد مفصولة بـ `,`)، وريجون «الوظائف» Classic Report بالـ query فوق بينادي `ADJ_FUNS` بالـ binds. لو `ADJ_FUNS` في الفورم `NULL;` يبقى `ENABLE_ALL_FUNS(I_P<page>_MODULE_ID)` (كل وظايف الشاشة المسموحة). الصفحة فيها `P<page>_MODULE_ID` (Hidden) بيتملي في Process `PARAMETERS` بـ `:SYSOBJ_ID`. ممنوع List ريجون الوظايف (`Page Functions`) اللي بتقرا `v('P'||:APP_PAGE_ID||'_ADJ_FUNS')`.
  - الشاشة الكبيرة اللي الوظايف فيها بتتحسب من حالة الـ triggers كلها (DCLN2210): `ADJ_FUNS` بتقرا الحالة دي بالـ parameters، ومفيش item `P<page>_ADJ_FUNS` (UI-FUN-014).

### 22. الشكل زي الأبلكيشن الاستاندرد

- **المرجع:** أبلكيشن `Moayeen React` (رقم 202465، ملف `f2024650_moyaeen_react.sql`)، وبالذات صفحة **2151 – Customs Groups APEX**. أي شاشة جديدة لازم تطلع بنفس الألوان وشكل الـ items والأزرار والكروت والجريد.
- ملفات الأبلكيشن اللي بتتحمل في كل صفحة: `zatca-profile.css` و `applyZatcaFont.css` (خط Somar) و `moyaeen-theme.css`. الكلاسات اللي تحت (`cg-*`) موجودة في الـ Theme Style **ZATCA Forms** (ستاندرد 26) بدل ما تتنسخ في كل صفحة.
- ما يتكتبش CSS بـ ID item معين (`#P2151_..._CONTAINER`)؛ الأيقونة والـ switch يتعملوا بكلاس عام على الـ item.

**البيئة (ثابتة، ممنوع تتغير)**

| | القيمة |
|---|---|
| نسخة APEX | **21.2.0** (`p_version_yyyy_mm_dd = 2021.10.15`)، فممنوع أي خاصية أو كود من نسخة أحدث |
| Parsing Schema / Owner | `CUSTOMS` |
| مرجع التصدير والـ IDs (CF-13، DEC-013) | **`05_APEX/Application_Exports/Reference/f202604.sql`**: `p_release => '21.2.0'`، `p_default_workspace_id => 23232323`، `p_default_application_id => 202604`، `p_default_id_offset => 63663726719803362397`، `p_default_owner => 'CUSTOMS'`. **الأبلكيشن الأساسي** لكل الشاشات = نفس الملف بـ Page 0 و9999 بس: `05_APEX/Application_Exports/Base/f202604_BASE_P0_9999.sql` من `tools/apex/make_base.py`، وكل export شاشة بيتعمل على الـ ENV ده ويتستورد فوقه. ممنوع app item في export الشاشة لو موجود في الأساس. IDs الثيم والـ templates (Blank with Attributes، Interactive Report، Standard، Inline Dialog، Badge List، Optional - Above، Text with Icon) بتتاخد من الملف ده بالـ `p_internal_name`، مش من أرقام أبلكيشن 123 أو 202465 القديمة. IDs الأمثلة في الملف ده (زي `10728408936501625096`) أمثلة شكل بس |
| المرجع البصري | أبلكيشن 202465 صفحة 2151 للشكل بس (الألوان والكروت)، مش للـ IDs |
| الثيم | Universal Theme رقم 42 |
| Page Template | `Zatca-Minimal_No_Navigation` |
| Plug-ins FOS الموجودة | `FOS - Execute PL/SQL Code` بس؛ `FOS - Message Actions` و `FOS - Notifications` لازم يتعملهم import قبل استخدامهم (ستاندرد 20) |

**الـ Region Templates**

| الريجون | Template | CSS Classes |
|---|---|---|
| الهيدر | `Blank with Attributes` | `cg-hero` |
| الفورم | `Interactive Report` (عشان شكل الكارت) | `zatca-forms cg-form cg-card` |
| كل IG | `Interactive Report` | `cg-card cg-grid` |
| الـ Tabs (Region Display Selector) | `Blank with Attributes` | — |
| بانر الماستر / ملاحظة الإضافة | `Blank with Attributes` | `cg-banner-wrap` |

- الـ Item Template: `Optional - Above` مع `t-Form-fieldContainer--stretchInputs`.
- الـ Button Template: `Text with Icon` مع `t-Button--iconLeft`.

**الكروت والـ regions**

| العنصر | الكلاس | الشكل |
|---|---|---|
| الهيدر (ستاندرد 11) | `cg-hero` | بانر gradient من اليمين أزرق `#2C6CB0` لليسار كحلي `#0B2747`، حواف 14px، ظل `0 10px 24px rgba(10,37,71,.22)`، من غير دواير زينة. الترتيب (CSS grid من غير تغيير الـ HTML): **هيدر قصير:** padding `12px 20px`، سطر القسم فوق 11.5px `#C7DDF4`، وتحته الأيقونة 32×32 حواف 9px (أبيض 14%) **جنب** العنوان **14px** bold أبيض (ثابت في كل الشاشات)، وتحتهم الوصف 12px `#D3E3F5`. العدادات صغيرة: padding `4px 12px`، الرقم 13px والكلمة 12px. ممنوع تكبير الهيدر أو الخط عن كده. الـ markup ثابت: `cg-hero-top` > `cg-hero-ic` + div فيه `cg-hero-k` و `cg-hero-t` (`&P<n>_HERO_TITLE.`) و `cg-hero-d` |
| كارت الفورم | `zatca-forms cg-form cg-card` | أبيض، حواف 22px، padding `26px 30px 22px`، ظل `0 10px 26px rgba(20,45,90,.09)`. العنوان كحلي **13px** bold وقبله شريط 5×22 بالـ gradient الأزرق |
| بانر الماستر (وضع تعديل) | `cg-banner-wrap` + `cg-detail` | gradient كحلي، فيه الأيقونة ورقم الـ PK في badge وعنوان "تفاصيل X – الاسم" |
| ملاحظة وضع الإضافة | `cg-notice` | خلفية `#FFF8E6`، إطار متقطع `#F0C36A`، أيقونة `fa-info-circle` |
| كارت الـ IG | `cg-card cg-grid` | نفس كارت الفورم |
| باقي الـ regions | من `moyaeen-theme.css` | هيدر gradient كحلي `#0E2445 → #1D618B`، عنوان أبيض وقبله شريط `#7FF3F0`، حواف 14px |

**شكل الـ item (الفورم)**

- الحقل: ارتفاع 46px، حواف 14px، إطار `1.5px solid #D3DEED`، خلفية بيضا، نص `#17324D` **12px**، padding جانبي 14px.
- Hover: الإطار `#A9C2E0`. Focus: الإطار `#1496D8` وظل `0 0 0 4px rgba(20,150,216,.16)`.
- الـ label: فوق الحقل، **12px** bold، لون `#2C4A68`. الـ required: نجمة ` *` بلون `#E5484D`.
- Read-only / disabled: خلفية `#F1F4F9`، نص `#6B7C93`، **إطار متقطع**، `cursor: not-allowed`.
- الأيقونة **جوه الحقل** على أوله (يمين) في مساحة 40px، 15px بلون `#64748B` (أزرق `#1496D8` مع الـ focus)، والنص بيبدأ بعدها (`padding-inline-start:40px`). الليستة: السهم على الشمال والنص مش بيدخل تحته (`padding-inline-end:38px`). الأيقونة حسب جدول ستاندرد 8.
- الـ Popup LOV: نفس شكل الحقل بالظبط، بسهم لتحت بلون `#1370B4` على الشمال، والضغط في أي حتة في الحقل يفتح القايمة.
- الـ Switch: كارت إطار `1.5px solid #E1E8F3` حواف 18px ارتفاع 76px، الـ label **12px** رمادي `#6B7C93`، ولما يبقى شغال الـ label يبقى أخضر `#0F9D6A` والقيمة بين قوسين.
- الـ placeholder: `#8A9BB2`.

**شكل الأزرار**

| الزرار | الشكل |
|---|---|
| أزرار Page 0 (حفظ / تعديل / حذف / مسح / بحث / الوظائف) | من غير خلفية للريجون، أزرار مسطحة بألوان ثابتة، التفاصيل في ستاندرد 13 (شكل شريط الأزرار) |
| أساسي (أي مكان تاني) | gradient أزرق `#1AA0E0 → #0B64A8`، ظل `rgba(11,100,168,.32)` |
| ثانوي | خلفية `#EEF3FA`، إطار `#D7E2F1`، نص `#12507F` |

- أزرار النوافذ (Dialogs) أصغر: ارتفاع 36px، حواف 8px، الأساسي `#0996D4` والباقي أبيض بإطار `#D9D9D9`.
- مكان الأزرار: Page 0 (ستاندرد 13)، والشكل ده بيتطبق عليها.

**الـ Interactive Grid والتابات**

- هيدر الأعمدة: خلفية `#FAFBFD`، نص `#5B6B80` **12px** وزن 600. الـ toolbar: `#F6F9FE` وخط تحت `#E6EDF7`. Hover الصف: `#F5F9FF`. الصف المختار `#E4F1FC`.
- الخلايا: من غير خطوط رأسية، خط أفقي بس `#EEF4FA` بين الصفوف، padding `12px 16px`، خط **12px** `#1F2D44`.
- **الحالة في الـ grid** (شكل بس، **ممنوع** أي تغيير في إعدادات APEX للعمود): أي خلية في IG نصها حالة معروفة بتتعرض pill ملونة، `فعال / فعالة / نشط / متصل / مفعل` أخضر (`#E7F6EE` / `#1E7F4F`)، و`غير فعال / موقوف / ملغي / غير متصل / غير مفعل / منتهي` أحمر (`#FDECEC` / `#C0322D`)، و`إجازة / معلق` برتقالي (`#FFF4E5` / `#A85A00`).
  - الكود في `apex/DCLN2150/grid-status.js`، وبيتحط في DA الـ Page Load على Page 0 (action في أول الـ DA، من غير comments، أقل من 3800 حرف). بيلون الخلايا بس، ومش بيلمس أي خلية فيها input أو link، وبيعيد التلوين بعد أي refresh أو تعديل. **ممنوع** MutationObserver على `document.body` (بيتقل فتح القوايم والـ dialogs): المراقبة على كل `.a-IG` لوحده بـ debounce 120ms.
  - الألوان في الـ Theme Style تحت `.cg-pill--on / --off / --warn`.
- **عرض أعمدة الـ IG على قد محتواها (أوتوماتيك):** المستخدم ما يكبرش العمود بإيده. `grid-status.js` بيقيس **الخانات المعروضة نفسها** (الهيدر وأول 300 صف): لو فيه كلام متقصوص (`scrollWidth > clientWidth`) بيكبر العمود بالفرق بالظبط (لحد 450px)، وبيكبر بس ما بيصغرش. **ممنوع** حساب العرض من قيم الـ model بالـ canvas: قيمة الليستة في الـ model بتبقى الكود مش الكلام المعروض، والخط والـ padding الحقيقيين بيفرقوا، فالعمود بيطلع أصغر. العمود بيتعرف من عنوانه في الهيدر، والداتا بتتقري بـ `apex.region(id).call("getViews","grid").view$`، والعرض بيتحط بـ `col.width` وبعدها `refreshColumns` و `refresh` (أقصى 11 مرة لكل جريد). أعمدة `APEX$` ما تتلمسش. أي خطأ بيتطبع في الـ Console بـ `cg-fit`. شكل بس: من غير تغيير إعدادات الـ IG أو التقرير المحفوظ.
- التابات: Segmented، خلفية `#EEF4FA` حواف 12px، والتاب المختار بتدرج `#14395B` ← `#1D618B` ونص أبيض (`cg-rds`)، والخط 12px.

**عام**

- خلفية الصفحة `#F5F7FA`، والخط Somar من `applyZatcaFont.css`.
- رسايل الصفحة والنوافذ زي ما هي في `moyaeen-theme.css`، وما تتعدلش في الشاشة. الـ loader في ستاندرد 23.

### 23. مفيش لودر خالص

- **مفيش أي لودر في الأبلكيشن**: لا في تحميل الصفحة ولا الحفظ ولا الـ Redirect ولا البحث ولا الليستة ولا Refresh الـ IG ولا FOS ولا أي Ajax. المستخدم رفضه لأنه بيطلع مع كل حاجة وبيتقل الشغل.
- spinner الـ APEX (`.u-Processing`) والـ overlay بتاعه (`#apex_wait_overlay`) مخفيين دايماً بـ CSS في الثيم (ستاندرد 26).
- ممنوع أي JS بيعمل لودر أو بيمسك `ajaxSend` / `ajaxError` ويطلع رسالة من عنده (زي `forms-apex.js` القديم اللي كان بيطلع «تعذر الاتصال بالخادم» كل ما Ajax يتقطع بسبب Submit أو تنقل). أخطاء الـ Ajax الحقيقية APEX و FOS بيعرضوها لوحدهم.
- رسايل الصفحة (`#t_Alert_Notification` للخطأ و `#t_Alert_Success` للنجاح) شكلها من الثيم: كارت أبيض فوق في النص، شريط بلون الحالة على اليمين، أيقونة في دايرة، وزرار القفل جوه الكارت. من غير خلفية صفرا ولا إطار متقطع.

### 24. Session State Protection

- **كل** الـ page items بـ Session State Protection = **Unrestricted** (`p_protection_level => 'N'`)، والـ Hidden items مش Value Protected (`p_attribute_01 => 'N'`).
- **الـ PK المخفي** (page item أو عمود IG زي `ROWID` و `PORT_CD` و `GRP_ID`) لازم `Value Protected = No`، وكذلك أي عمود Hidden في الـ IG.
- أي item بتتملا قيمته من DA أو FOS (زي اسم رئيس المجموعة) **ممنوع** عليها `Read Only` بتاع APEX، لأنه بيعمل checksum ويدي `Session state protection violation` مع الحفظ.
  - تتقفل بـ HTML Attributes = `readonly tabindex="-1"`، ولونها الرمادي جاي من الـ Theme Style **ZATCA Forms**.

---

### 25. ممنوع أي حاجة من الإنترنت

- ممنوع أي لينك خارجي في الشاشة: مكتبات JavaScript أو CSS من CDN، أو Google Fonts، أو صور، أو أيقونات، أو `@import` لملف برا، أو أي `http(s)://`.
- الـ CSS كله في الـ Theme Style (ستاندرد 26)، والـ JS في DA على Page 0. الصور والخطوط بس اللي تترفع كـ **Static Application Files** وتتنادى بـ `#APP_FILES#اسم-الملف`.
- الأيقونات من Font APEX اللي جوه APEX بس (`fa-...`).
- أي مكتبة محتاجينها لازم تتنزل وتترفع كـ Static File الأول، مش تتنادى من النت.

---

## سابعاً: الثيم والتاريخ الهجري

### 26. Theme Style «ZATCA Forms» بدل الملفات

- **مفيش ملفات CSS أو JS للشاشات.** الشكل كله في Theme Style اسمه **ZATCA Forms** على Universal Theme 42 (مبني على Vita بألوان زاتكا)، وهو الـ Current Style للأبلكيشن.
  - مكانه: Shared Components > Themes > Universal Theme > Theme Styles > ZATCA Forms، والـ CSS في Theme Roller > **Custom CSS**.
  - أي تعديل في الشكل يتعمل هناك (Theme Roller > Custom CSS > Save)، مش في الشاشة.
- **كل شاشة فورم** (الشاشة الرئيسية وشاشة البحث) لازم: Page > Appearance > **CSS Classes = `zf`**. ده اللي بيشغل الثيم على الصفحة، والصفحات التانية في الأبلكيشن ما تتأثرش.
- ممنوع Inline CSS في الصفحة، وممنوع CSS بـ ID item.
- **الـ Custom CSS بيتكتب قدام كل selector كلمة `html`** (علشان يغلب ملفات الأبلكيشن). لو الـ selector أصلاً بادئ بـ `html` ما يتكتبش تاني: `html html ...` مش بيطابق أي حاجة والقاعدة بتموت من غير أي error. بعد كل build: `grep -c "html html"` على الـ CSS الناتج لازم يطلع 0. وتقسيم الـ selectors بيبقى على الفواصل اللي **برة** الأقواس بس، علشان `:is(a,b)` و `:has(a,b)` ما يتكسروش.
- **الهيدر وأي ريجون بـ `Blank with Attributes`** مفيهوش `.t-Region-body`، فالـ padding يتحط على الـ div نفسه (`.cg-hero:not(.t-Region){padding:12px 20px}`)، وإلا الكلام بيلزق في الحرف وبيتقص.
- **بيغطي كل الأنواع**، فأي شاشة جديدة تستخدم الـ templates العادية وهي تطلع بنفس الشكل:

| النوع | بيطلع إزاي |
|---|---|
| Standard / Collapsible / Cards region | كارت أبيض، حواف 18px، ظل خفيف، عنوان كحلي قبله شريط أزرق |
| Hero (الهيدر) | gradient كحلي، padding `12px 20px`، عنوان أبيض **14px** bold، والوصف والعدادات 12px (هيدر واحد بس، ستاندرد 11) |
| Tabs Container / Region Display Selector | Segmented: خلفية `#EEF4FA` حواف 12px، والتاب المختار بتدرج `#14395B` ← `#1D618B` ونص أبيض. للـ RDS حط Region CSS Classes = `cg-rds` |
| Buttons Container / ريجون الأزرار | **مش ظاهر خالص**: شفاف من غير خلفية ولا إطار ولا عنوان، والأزرار بس اللي ظاهرة (ستاندرد 13) |
| Text / Number / Password / Date / Popup LOV / Select / Textarea | ارتفاع 46px، حواف 14px، إطار رمادي، focus أزرق |
| Read Only / Display Only / Disabled | رمادي فاتح بإطار متقطع (ستاندرد 8) |
| Popup LOV | الضغط في أي حتة في الحقل بيفتح القائمة، وسهم |
| Checkbox / Radio / Pill Radio / Switch | مربعات اختيار بنفس الألوان |
| File Browse / Shuttle / Rich Text / Star Rating | نفس الإطار والحواف |
| Button Hot / Success / Danger / Warning / Simple | gradient أزرق للـ Hot، والباقي بنفس ألوان الحالة |
| Interactive Grid | toolbar أبيض، هيدر رمادي فاتح، hover/selected أزرق فاتح، الصف المعدل والجديد ملونين |
| Interactive Report / Classic Report | نفس هيدر وصفوف الـ IG |
| رسايل الخطأ | تحت الحقل بالأحمر، والحقل إطاره أحمر |

- مفيش لودر (ستاندرد 23)، وشكل رسايل الصفحة (خطأ / نجاح) في آخر `zatca-forms-theme.css`.
- الثيم بيستخدم متغيرات `--app-*` (معرّفة في أول الـ Custom CSS) للألوان، فتغيير لون واحد بيتغير في كل حتة.
- **الألوان المعتمدة** (زي شاشة «تفاصيل البيان» في معين و `moyaeen-theme.css`). أي لون في الثيم أو الشاشة من الجدول ده بس:

| الاستخدام | اللون |
|---|---|
| الكحلي (العناوين والقيم والنص) | `#0E2445` (والـ Nav `#002447`) |
| الهيدر (Hero) | `linear-gradient(120deg,#0E2445,#14395B 55%,#1D618B)`، الفاتح ناحية اليمين |
| التاب المختار | `linear-gradient(135deg,#14395B,#1D618B)` |
| زرار Hot | `linear-gradient(90deg,#0996D4,#1D618B)` |
| الأزرق (لينكات و focus) | `#0996D4` |
| أيقونة الحقل / الكارت | أيقونة `#0B6FA0` على مربع `#E8F3FB` |
| الخلفية / الكارت / الإطار / الفاصل | `#F5F7FA` / `#FFFFFF` / `#E3EBF2` / `#EEF2F6` |
| الـ Label والنص الثانوي | `#6B7C8F` |
| خطأ / حذف | `#E84A41` على `#FDECEA` |
| نجاح | `#22C55E` (الغامق `#16A34A`) على `#E7F6EC` |
| تحذير | `#C47F00` على `#FFF4E0` |
| Teal | `#4FBBBD` (الغامق `#308292`) |

- تعديل الألوان بالسكريبت `tools/recolor.py` (بيغير الجزء الـ Custom بس ويرفع رقم نسخة ملفات الثيم).
- لو الشاشة محتاجة شكل مش موجود في الثيم: يتضاف للثيم نفسه بكلاس عام (`cg-*`)، مش في الشاشة.
- **ملف `forms-apex.css` القديم يتشال** من Static Application Files ومن User Interface > CSS. لو فضل، بيتحمل بعد الثيم وبقواعد قديمة.
  - `forms-apex.js` كمان يتشال (ستاندرد 23).
- **كاش المتصفح:** ملف الثيم بيتنزل من `#THEME_DB_FILES#zatca-forms-theme.css`، والـ URL ده فيه رقم نسخة ملفات الثيم (Theme 42 > `p_files_version`).
  - **كل import لازم يغيّر الرقم ده** (أكبر من اللي فات)، وإلا المتصفح بيفضل شايل النسخة القديمة من الثيم.
  - علامة إن الثيم القديم هو اللي شغال: زرار اليوزر فوق أبيض والأيقونات غامقة، والـ IG شكله مش مظبوط.
  - بعد أي import، أول فتح للشاشة يكون بـ `Ctrl + F5`.
- **زرار اليوزر في الهيدر (Navigation Bar):**
  - شكله في الثيم: شفاف على الهيدر الكحلي، والأيقونة والاسم أبيض.
  - الاسم جاي من `&V_USR_NAME.`. الـ After Auth في أبلكيشن 123 مش بيملاه (السطر متعلق)، فالزرار بيطلع فاضي.
  - عشان كده فيه Application Process اسمه `SET V_USR_NAME` (Before Header، شرط `V_USR_NAME` فاضي، مش للـ Public User). بيقرا `USR_ANAME` من `SC_USERS` للـ `SSO_APP_USER` والجمرك، ولو مش لاقيه بيحط اسم الدخول.

### 27. التاريخ الهجري

- **الفرق بين الهجري والميلادي بالـ Format Mask بتاع الـ item في الـ XML:**

| Format Mask في الفورم | النوع | في APEX |
|---|---|---|
| `MI-MM-RRRR` (أو `MI-MM-YYYY`) | **هجري** | Text Field + `hijri-date-default` + Format Mask `YYYY-MM-MI` + Validation `HIJDATE_DB.VALID_HIJ_DATE` |
| `DD-MM-RRRR` (أو `DD-MM-YYYY`) | **ميلادي** | Date Picker (`NATIVE_DATE_PICKER_JET`) + Format Mask `DD-MM-YYYY` |

  - `MI` في الفورم معناها يوم الشهر الهجري، فأي mask فيها `MI` هجري، وأي mask فيها `DD` ميلادي.
  - **لو الـ FormatMask فاضي في الـ item:** بييجي من الـ Property Class (`ParentName`):
    - `CGSO$HDATE*` = هجري (`MI-MM-RRRR`).
    - `CGSO$DATE*` = ميلادي (`DD-MM-RRRR`).
  - **لو لسه مش واضح:** شوف الكود بيكتب القيمة إزاي (`TO_CHAR(..., 'MI-MM-YYYY')` هجري، `'DD-MM-RRRR'` ميلادي)، أو لو عليه `HIJDATE.VALID_HIJ_DATE` / بيتملا من `Cur_Hij_Date` يبقى هجري.
  - في ملخص التحويل: جدول بكل item تاريخ، والـ mask بتاعه في الفورم، والنوع اللي اتعمل في APEX.
- **الـ item:** نوعه **Text Field** (مش Date Picker)، و **Advanced > CSS Classes = `hijri-date-default`**، و **Format Mask = `YYYY-MM-MI`**.
  - **الكاليندر الهجري بيفتح إزاي:** `Hijri_init.js` (في User Interface بتاع أبلكيشن 123) بيشغّل `hijriDatePicker` على أي عنصر عليه `hijri-date-default` وقت تحميل الصفحة. فالكلاس لازم يبقى على الـ **input نفسه**.
  - في الـ page item: **Advanced > CSS Classes** (في الـ export: `p_tag_css_classes`).
  - **ممنوع** تحطه في Appearance > CSS Classes (`p_item_css_classes`). ده بيروح على الـ div اللي حوالين الحقل، فالكاليندر مش بيفتح.
  - في عمود الـ IG: Text Field، والكلاس في **Appearance > CSS Classes** (`p_item_css_classes`)، ونفس الـ Format Mask.
  - **أي حقل هجري مقفول بيوقف الكاليندر في الشاشة كلها:** APEX بيعرض الـ item المقفول (Read Only بشرط، زي تاريخ التعهد في وضع التعديل) كـ `span` عليه نفس الكلاس، و `Hijri_init.js` بيضرب `input.size is not a function` عنده ويقف، فكل التواريخ اللي بعده مبتفتحش لما الداتا ترجع. `grid-status.js` (Page 0) بيشغّل الكاليندر على أي `input.hijri-date-default` وقت الـ focus لو مكانش اشتغل. وبيفتحه **فوق الصفحة كلها** (`position:fixed` و `z-index:9000` جنب الحقل)، في الفورم والـ IG، علشان الريجون اللي تحته ما يغطيهوش والخلية ما تقصهوش. ممنوع تشيل الكلاس من الحقول المقفولة أو تعدل `Hijri_init.js`.
  - **الكاليندر جوه الـ IG:** `Hijri_init.js` بيحط الكاليندر جنب الحقل، فجوه خلية الجريد بيتقص ومش بيبان (بيبان إنه مش بيفتح لما يبقى فيه داتا). `grid-status.js` (Page 0) بيفتحه فوق الصفحة جنب الخلية (`position:fixed`)، وبيشغّله لو مكانش اشتغل، وبيبعت `change` للعمود. ممنوع تعدل `Hijri_init.js` أو تحط كود كاليندر في الشاشة.
- **التاريخ الميلادي** (Format Mask `DD-MM-RRRR` في الفورم، شوف الجدول فوق):
  - نوعه **Date Picker** عادي (`NATIVE_DATE_PICKER_JET`)، مش Text Field، ومن غير `hijri-date-default`، و Format Mask = `DD-MM-YYYY`.
  - نفس الـ Settings اللي في أبلكيشن moyaeen (Display As = Popup، من غير وقت). في الـ export:

```
,p_display_as=>'NATIVE_DATE_PICKER_JET'
,p_attribute_01=>'N'
,p_attribute_02=>'POPUP'
,p_attribute_03=>'NONE'
,p_attribute_06=>'NONE'
,p_attribute_09=>'N'
,p_attribute_11=>'Y'
```

  - في الـ IG نفس الكلام على العمود (`p_item_type=>'NATIVE_DATE_PICKER_JET'` بنفس الـ attributes).
  - ما يتعملوش Validation هجري.
- **الباكدج في الداتابيز `HIJDATE_DB` (مش `HIJDATE`):**
  - `HIJDATE` ده library الفورم (CIC_OLB)، ومش موجود في الداتابيز.
  - المرجع: `D:\forms to apex\refrance apex file\higdate.txt` (`LIB_USR.hijdate_db`)، وأبلكيشن 123 بيستخدم `HIJDATE_DB` على طول.
  - أي `HIJDATE.X` في الفورم يتكتب `HIJDATE_DB.X`، في الصفحة وفي الباكدج.
  - الفانكشنز اللي ليها نسخة من غير `v_msg_txt` (استخدمها): `CUR_HIJ_DATE`، `TO_HIJRI`، `TO_GREG`، `ADD_HIJ_DAYS`، `HIJ_DATE_DIFF_IN_DAYS`، `COMPARE_HIJ_DATES`.
  - `ADD_HIJ_MONTHS` و `HIJ_DATE_DIFF_IN_MONTHS` و `VALID_HIJ_DATE` و `LAST_HIJ_DAY` و `LAST_HIJ_DATE` لازم يتبعتلها `v_msg_txt OUT`.

**فانكشنز `HIJDATE_DB` (من `higdate.txt`):**

| الفانكشن | الـ Parameters | بترجع | بتعمل إيه |
|---|---|---|---|
| `CUR_HIJ_DATE` | (مفيش) أو `(v_msg_txt OUT)` | DATE | تاريخ النهارده هجري |
| `TO_HIJRI` | `(gdate)` | DATE | ميلادي ← هجري |
| `TO_HIJRI` (Procedure) | `(gdate, hdate OUT, v_msg_txt OUT)` | - | نفس اللي فوق، ومعاه رسالة |
| `TO_GREG` | `(hdate)` | DATE | هجري ← ميلادي |
| `TO_GREG` (Procedure) | `(hdate, gdate OUT, v_msg_txt OUT)` | - | نفس اللي فوق، ومعاه رسالة |
| `ADD_HIJ_DAYS` | `(hdate, days)` أو `(hdate, days, v_msg_txt OUT)` | DATE | يزوّد أيام على تاريخ هجري |
| `ADD_HIJ_MONTHS` | `(hdate, months, v_msg_txt OUT)` | DATE | يزوّد شهور على تاريخ هجري |
| `HIJ_DATE_DIFF_IN_DAYS` | `(hdate1, hdate2)` أو `(hdate1, hdate2, v_msg_txt OUT)` | INTEGER | الأيام بين التاريخين (`hdate2 - hdate1`) |
| `HIJ_DATE_DIFF_IN_MONTHS` | `(hdate1, hdate2, v_msg_txt OUT)` | NUMBER | الشهور بين التاريخين (`hdate1 - hdate2`) |
| `VALID_HIJ_DATE` | `(hdate, v_msg_txt OUT)` | NUMBER | 1 صح / 0 غلط، والسبب في `v_msg_txt` |
| `COMPARE_HIJ_DATES` | `(hdate1, hdate2)` | INTEGER | -1 لو الأول أصغر، 0 لو متساويين، 1 لو أكبر |
| `LAST_HIJ_DAY` | `(hdate, v_msg_txt OUT)` | NUMBER | عدد أيام الشهر الهجري (29 أو 30) |
| `LAST_HIJ_DATE` | `(hdate, v_msg_txt OUT)` | DATE | آخر يوم في الشهر الهجري |

- لو الـ Form بينادي فانكشن مش في الجدول ده، تتسأل عليها قبل التحويل، ومتتألفش.
  - الباكدج اللي في `LIB_APX_USR` محتاجة `GRANT EXECUTE` مباشر على `LIB_USR.HIJDATE_DB` (مش عن طريق Role).
- **الـ Validation:**
  - `VALID_HIJ_DATE(hdate, v_msg_txt OUT)` بترجع **NUMBER** (1 صح / 0 غلط)، مش Boolean.
  - عشان كده الـ Validation نوعها `Function Body (returning Error Text)`، والرسالة جاية من الباكدج زي الفورم:

```sql
declare
    l_msg varchar2(400);
begin
    if :P2151_X_DATE is not null
       and nvl(HIJDATE_DB.VALID_HIJ_DATE(to_date(:P2151_X_DATE, 'YYYY-MM-MI'), l_msg), 0) <> 1 then
        return nvl(l_msg, 'التاريخ الهجري غير صحيح');
    end if;
    return null;
exception
    when others then
        return 'التاريخ الهجري غير صحيح';
end;
```

  - الـ Error Display على الـ item.
- القيمة الافتراضية لو الفورم بيحط التاريخ الحالي: `HIJDATE_DB.CUR_HIJ_DATE`.
- `TITLE.SYSTEM_DATE` (تاريخ اليوم في التيتل) مش بيتنقل، لأن الهيدر واحد بس (ستاندرد 11).

## ثامناً: قواعد DCLN2210 (STD-1.0.6، DEC-117، 2026-11-16)

دي القواعد اللي اتعلمناها في شغل DCLN2210 يوم 2026-11-16، والمالك طلب إنها تبقى ستاندرد ثابت لأي شاشة جديدة («كل الحاجات اللي اتعلمناها النهارده حطها في الاستاندر علشان نمشي عليها على طول»). التفاصيل والأمثلة في القرارات المذكورة وفي `APPROVED_ADDENDA_VCRD.md`. الشاشات اللي اتسلمت قبل كده ما بتتغيرش غير بطلب.

### 28. شكل ريجونات الفورم والتابات (UI-GRID-006، DEC-111 / DEC-114 / DEC-115)

- **العرض ثابت حسب نوع الحقل:** الملاحظات والنص الطويل (ملاحظات، أسباب سابقة، نشاط المستورد …) صف كامل 12، و«الكود - الاسم» 4، وأي حقل تاني 2 (ست حقول في الصف). ممنوع صفوف فيها عدد مختلف من الحقول بشكل عشوائي.
- **الحقول بتمشي ورا بعض:** الريجون عليه `cg-flow6`، والمولّد بيبدأ سطر APEX جديد بس لما المجموع يعدّي 12، والحقل المستخبي ما بيسيبش فراغ. **الملاحظات في آخر الريجون** علشان ما تكسرش الصفوف.
- **Width (cSize) على قد العرض:** 2 = 30، و4 = 60، و6 = 90، و8 = 120، و12 = 200. الـ 30 الثابتة بتخلي الحقل العريض صغير.
- **الحقل بيملا خانته (فخ القالب):** قالب `optional_above` بيكتب `t-Form-inputContainer col col-#ITEM_COLUMN_SPAN_NUMBER#`، فالحقل بياخد span منه جوه خانته وبيقف في النص. و`p_item_css_classes = apex_disabled` بيتحط على الخانة كلها، فالإطار المقطّع بيترسم حوالين الخانة. الـ CSS بتاع الصفحة في `cg-dense` لازم: الخانة والـ inputContainer والـ itemWrapper والحقل بعرض 100%، والعنوان على اليمين (`text-align:start`)، والإطار المقطّع والخلفية على الحقل نفسه مش الخانة. **قبل التسليم: بص على الـ HTML اللي القالب بيطلّعه، مش الـ spans بس** (LL-096، LL-097).

### 28-أ. «الكود - الاسم» في حقل واحد (UI-LOV-005، DEC-108)

- أي كود جنبه حقل اسم بيبقى حقل واحد «الكود - الاسم» **وقت العرض**: حقل الكود مستخبي، وحقل الاسم بياخد عنوان الكود وقيمته `الكود || ' - ' || الاسم` (process «CODE - NAME» آخر Before Header، من غير تكرار لو اتحسبت).
- الاسم بيفضل محسوب من الباكدج زي الفورم (زي «مفسوح جزئيا» في الحالة)، مش من LOV.
- **وقت الإدخال** (سجل جديد، أو وظيفة فاتحة الحقل) الكود والاسم حقلين زي ما هم، لأن تحقق الحقول (UI-WVI-001) بيغيّر الكود والاسم من غير Reload، والـ Popup LOV بيعرض الرقم بس لو اتغيّر من السيرفر.

### 28-ب. ريجون الوظائف (UI-FUN-002، DEC-107 / DEC-116)

- **بحث:** حقل `P<page>_FUN_Q` فوق القايمة، والـ SQL بيفلتر بجزء من الاسم أو الكود، وKey Release ← Refresh للريجون (من غير JS)، والحقل في Items to Submit بتاع الريجون.
- **الوظيفة اللي لسه ما اتنقلتش:** EVENT في الـ SQL = `FUN_NOT_CONVERTED` لأي كود مش في قايمة المنقول، وDA بيعرض «هذه الوظيفة لم يتم تحويلها إلى APEX بعد». الضغط ما ينفعش يعدّي من غير أثر.
- **الوظيفة اللي بتفتح حقول:** التاب بتاع الحقل بيتفتح والمؤشر بيقف على أول حقل مفتوح (GO_ITEM). التابات ليها Static ID (`CG_TAB_n`)، ولينك التاب `#SR_CG_TAB_n` (قالب التاب `id="SR_#SUB_REGION_ID#"`). الكود (JS صغير، مفيش Action جاهز بيفتح تاب) بيفتح التاب ويحط المؤشر بعد `apexreadyend`. **طول ما الوظيفة مفتوحة (`P<page>_EDIT_FUN` فيه قيمة) التاب ثابت على تاب الحقل:** أي تغيير (من حاوية التابات أو ضغطة على تاب تاني) بيرجع له والمؤشر على الحقل، زي GO_ITEM في الفورم، ولما الشغل يخلص (الحقل اتكتب صح، أو الحفظ، أو الإلغاء، وEDIT_FUN بيفضى) القفل بيتشال. طلب المالك: «لما يدوس على الوظيفة ما يخرجش من التاب اللي فيها الفيلد المطلوب عليه شغل».

- **قاعدة عامة (DEC-118): أي وظيفة بتفتح حقل أو بتغيّره، المؤشر بيقف على الحقل ده، والشاشة ما بتخرجش من تابه لحد ما الشغل يخلص.** ده اللي بنمشي عليه في كل الشاشات. الحقل في الهيدر: المؤشر عليه بس. الحقل في تاب: التاب بيتفتح ويتقفل عليه طول ما `P<page>_EDIT_FUN` فيه قيمة. وأي وظيفة جديدة بتفتح حقل لازم تدخل في `EDIT_FUNS` علشان تاخد ده لوحدها. «ثابت خلاص» على APEX عند المالك (CD_00380).

- **رسايل تنفيذ الوظيفة (UI-FUN-004، STD-1.0.16، DEC-145، طلب المالك 2026-11-17):** أول ما الوظيفة تتضغط بيظهر «جاري تنفيذ الوظيفة» (ريجون مستخبي بكلاس `cg-fun-run`، وDA الوظيفة فيه Action **Show** جاهز قبل الـ Submit، من غير JS)، ولما الوظيفة تخلص من غير وقف (`TERMINATE_FUN` / `E_ABORT`) ولا سؤال ولا حوار اختيار بتظهر «تم الانتهاء من تنفيذ الوظيفة بنجاح» كرسالة نجاح APEX: الباكدج بيرجّع النص في `O_P<page>_FUN_DONE` والـ Success Message بتاعة process الوظيفة = `&P<page>_FUN_DONE.` (فاضي = مفيش رسالة)، والـ item بيتمسح After Footer. **الوظيفة اللي بتفتح حقول للتعديل:** الرسالة بعد «تعديل» / الحفظ (`EDIT_SAVE`)، مش وقت الفتح (قرار المالك «تظهر بعد الحفظ»). **الوظيفة اللي بتفتح شاشة منبثقة:** الرسالة بعد قفل الشاشة **لو حفظت فعلًا** بس: process «VIEW SAVED» (تسلسل 89، قبل القفل) في الشاشة بيحط application item ‏`P_VIEW_SAVED` = 1 مع طلب الحفظ (`SAVE` وطلبات زراير الصف، مش `NOSAVE` ولا `PRINT`)، و`MOD_CALL_BACK` بياخده (`I_P_VIEW_SAVED`) ويرجّع `O_P<page>_FUN_DONE`، والـ process بتاعه Success Message ‏`&P<page>_FUN_DONE.` وبيمسح العلامة، و`EXEC_FUNS` بيمسحها أول الوظيفة. الإلغاء أو «لا» أو شاشة عرض من غير حفظ = مفيش رسالة (قرار المالك «اه اعملها»). ده سلوك جديد مش في الفورم، بطلب المالك.
- **الوظيفة اللي بتفتح حقل في نفس الشاشة (UI-FUN-011، STD-1.0.34، DEC-167، طلب المالك 2026-11-18):** من غير «جاري تنفيذ الوظيفة» (DA الوظيفة من غير Show)، والصفحة بترجع على الحقل وتابه على طول (EDIT_FUN FOCUS). الاستثناء: الوظيفة اللي بتعمل فحوص أو شغل أو شاشة قبل ما تفتح الحقل ومش دايمًا بتفتحه (زي CD_00710) بتفضل بالرسالة. أي وظيفة جديدة بتفتح حقل بتتضاف لـ EDIT_FUNS وبتاخد القاعدة لوحدها.
- **الرسالة اللي الـ processes بتضيف عليها بتتفضى أول كل Submit (UI-MSG-002، STD-1.0.34، DEC-167، LL-126):** item الرسالة (`P<page>_MSG`، UI-MSG-001) ورسالة الانتهاء (`FUN_DONE`) بيتفضوا في process «CLEAR SHOWN» (After Submit تسلسل 0، من غير شرط) مع اللينكات (LL-108)، مش After Footer بس: القيمة بتفضل في الصفحة والـ Submit اللي بعده (وظيفة تانية أو قفل منبثقة بـ MOD_CALL_BACK) بيرجّعها للجلسة، والـ process بيضيف عليها فبتطلع رسالة الوظيفة اللي فاتت تاني. أي item بيتعرض مرة واحدة وprocess بيضيف عليه (مش بيكتبه من الأول) ياخد نفس الحكم.
- **قايمة الوظايف الجانبية (UI-FUN-012، STD-1.0.45، DEC-180، طلب المالك 2026-11-18):** زرار «الوظائف» في Page 0 اتشال من الصفحة، وريجون `FUNCS` بقى قايمة على الشمال (قالب Standard، كلاس `cg-side-funs` في `cg-app.css`، position fixed): مقفولة = شريط ضيق مكتوب عليه «الوظائف»، والماوس عليها أو التركيز جواها (`:hover` / `:focus-within`) = بتتفتح بالبحث والوظايف، والماوس بعيد = بتتقفل. CSS بس من غير JS، ولينك الوظيفة بيعمل `document.activeElement.blur()` بدل `closeRegion`. الوظايف نفسها حسب مهمة المستخدم زي ما هي (ADJ_FUNS والأدوار). الصفحة بتتضاف لـ `FUNCS_SIDE_PAGES` في المولّد فشرط زرار «الوظائف» بيستبعدها.
- **شكل القايمة الجانبية (UI-FUN-012، STD-1.0.46، DEC-181، الديمو اللي المالك اعتمده):** مقفولة = عمود كحلي بلون الهيدر (`--app-navy`) و«الوظائف» رأسي في نصه بأيقونة، وبتبدأ تحت زراير Page 0. مفتوحة = هيدر كحلي، وخانة البحث بخلفية بيضا من غير عنوان، وكل وظيفة كارت (إطار خفيف وزوايا 10px، والأيقونة في مربع أزرق فاتح، ومن غير سهم)، والماوس على الكارت = خلفية كحلي والكلام والأيقونة أبيض. **كل الكروت بعرض القايمة كلها ونفس الارتفاع الأدنى حتى لو الاسم قصير، والأيقونة أول السطر والكلام وراها (مش في النص)، واللون على الكارت كله** (LL-139، STD-1.0.47). وزن خط الكروت 500 (أخف من البولد، طلب المالك). ورابط `cg-app.css` في الـ User Interface عليه `?v=<بصمة المحتوى>` علشان أي تعديل يوصل من غير مسح الكاش. الخط في القايمة بس: Somar البولد (خط الأبلكيشن؛ IBM Plex اتعرض والمالك اختار Somar، ومفيش خط من النت). أي شاشة 351 فيها وظايف بتاخد نفس الشكل من `cg-app.css`.
- **Popup بيتفتح بدبل كليك على صف (UI-LOV-021، STD-1.0.51، DEC-186، من DCLN2271):** كانفاس POPUP بيظهر بـ WHEN-MOUSE-DOUBLECLICK على سجل (وبيستخبى في WHEN-NEW-RECORD-INSTANCE) وبيعمل كتابة (زي MSG_STA 1 ← 2 + COMMIT) = زرار في الصف (`row_html` + `row_btns`) بيبعت مفتاح الصف وطلب (`requests`) بيندّه إجراء في الباكدج بيرجّع القيمة ويعمل الكتابة زي الفورم، والقيمة في بلوك تحت الجريد (`foot`) و`show_region` = البلوك كله مستخبي لحد ما القيمة تتملا (مش بلوك فاضي بعنوان). الدبل كليك على الصف ما بيتعملش بـ JS (أقل JS، والكتابة لازم تبقى بطلب صريح). البلوك اللي بيتملا من أول سجل (زي SUBJECT) = `head` من إجراء INIT في الباكدج بنفس الـ lookup بتاع CGFK.
- **ديتيل إضافة بس ومفتاحه بيكتبه المستخدم (UI-LOV-022، STD-1.0.52، DEC-187، من DCLN2272):** بلوك ديتيل UpdateAllowed = false ومفتاحه عمود بيختاره المستخدم (زي المرسل إليه TO_TSK_ID) مش مسلسل بيتولّد: عمود مخفي محسوب `'1' ROW_EXISTS` في الـ SQL، و`insert_only` على الأعمدة بـ `ins_key = 'ROW_EXISTS'` (فاضي في الصف الجديد بس، فالعمود بيتكتب في الجديد ومقفول في القديم). الـ row_proc بتاع الديتيل بياخد الجمرك من item الصفحة (`:{P}PORT_CD`) مش من عمود الصف، لأن الماستر الجديد بيتحفظ في نفس الـ Submit وعمود الجمرك في صف الديتيل بيبقى فاضي. حذف الماستر من غير سؤال في الفورم (KEY-DELREC = CGRI + delete_record) = Delete Row بتاع الـ IG ويتحفظ بـ «حفظ» (`delete=True`)، ورسالة CGRI من مكتبة CIC_AMSG برقمها (5 = «لا يمكن حذف  %s طالما أن التابع %s موجود»).
- **وظايف الشاشة المستقلة (UI-FUN-013، STD-1.0.55، DEC-189، قرار المالك «لو الوظيفة مش بتنده شاشة بره الأبلكيشن متأجلش»):** أي وظيفة في شاشة مستقلة بتتنقل معاها في نفس الوقت، إلا لو بتفتح شاشة في أبلكيشن تاني (VHTR / SPSS / VSSL / REV ...) فدي بس اللي تتأجل (DEC-097 / DEC-098). الوظيفة اللي منطقها جوه الشاشة أو بتفتح قايمة LOV_* أو شاشة DCLN = تتعمل. والشاشات اللي اتنقلت قبل القاعدة دي بتترجع وتتكمل وظايفها اللي من النوع ده. اسم الوظيفة وظهورها من SC_SYSTEM_OBJECTS (FUN_MODULE بتاع وظيفة 2210) وأدوار المستخدم وشرط ADJ_FUNS، وتبقى زرار (في الصف لو بتشتغل على السجل).
- **قايمة الوظايف بتتحسب لحظة الفتح (UI-FUN-014، STD-1.0.61، طلب المالك 2026-12-19، زي TMPLT في Forms):** زرار «الوظائف» في Page 0 (DA `FUNCS OPEN`) بينادي الأول الـ application process **`ADJ_FUNS`** (On Demand) وبيبعت معاه `P0_PAGE_PK` وكل items الصفحة `P<page>_*` بقيمها الحالية، والـ process بينادي `<اسم الصفحة>.ADJ_FUNS` (اسم الصفحة = اسم الفورم = اسم الباكدج) ويرجّع الأكواد مفصولة بـ `,`، والقايمة بتخبي أي وظيفة مش فيهم وبعدين تتفتح. البارامترات بتتملا من `ALL_ARGUMENTS` بقاعدة الأسماء: `P_PAGE_PK` ← `P0_PAGE_PK`، و`P_X` ← `P<page>_X` وإلا `P<page>_P_X` وإلا الـ application item، و`I_` بتتشال، و`APP_X` = الـ application item `X` بس. **مفيش** item `P<page>_ADJ_FUNS` ولا process أو computation في Before / After Header، ولا FOS أو refresh لما الصف يتغير، والـ List `Page Functions` مابتفلترش وقت عرض الصفحة. الباكدج اللي مفيهاش `ADJ_FUNS` (الفورم `NULL;` أو مفيهوش PU) = كل وظايف المستخدم، و`ADJ_FUNS` اللي بترجع NULL = مفيش وظايف (زي `DISABLE_ALL_FUNS`). الصف أو التاب الحالي اللي ADJ_FUNS بتعتمد عليه بيتحط في page item (زي `P8700_CURRENT_TAB`) فبيتبعت لوحده. `CHECK_FUNCTION` بيفضل يرفض الوظيفة المقفولة وقت التنفيذ. الكود في `scripts/functions_drawer.py` (`patch_adj_funs`). **السرعة (2026-12-19):** نداء كل صفحة بيتحسب وقت الـ build من spec الباكدج في `plsql/` (`fill_adj_map`)، فالـ process مابيقراش `ALL_ARGUMENTS` ولا views الـ APEX، والـ DA بيبعت الـ items اللي `ADJ_FUNS` محتاجاها بس، والصفحة اللي باكدجها مفيهاش `ADJ_FUNS` بتفتح القايمة على طول من غير نداء للسيرفر؛ والقايمة بتتفتح فوراً بـ spinner لحد ما الرد يوصل. كود الـ DA لازم يفضل أقل من 3900 byte (الـ build بيقف لو زاد). القاعدة دي بتلغي أي نص تاني هنا عن `P<page>_ADJ_FUNS`.
- **كود الـ application processes في باكدج لكل أبلكيشن (APP-PKG-001، STD-1.0.62، طلب المالك 2026-12-20):** الـ processes السبعة اللي سكربتات الـ build بتضيفها (`PAGE LAST UPDATE`، `FORM VERSION`، `DATE FORMATS`، `USER PARAMETERS`، `MODULE NAME`، `MODULE PARAMETERS`، `ADJ_FUNS`) كل واحد فيهم سطر واحد بينادي باكدج الأبلكيشن: SPSS (203530) ← `LIB_APX_USR.SPSS_APP` (`plsql/SPSS_APP/`)، وIMPR (202530) ← `LIB_APX_USR.IMPR_APP` (`plsql/IMPR_APP/`)، والربط في `PACKAGES` جوه `scripts/shared_package.py`. الباكدجات بتتولد وقت الـ build (`registry/shared_package/<app>.json`)، **ممنوع تتعدل بإيدك**: التعديل في السكربت اللي بيكتب الـ process وبعدين build. كل bind بقى بارامتر (يتقري بس = IN، بيتكتب = IN OUT، `P<page>_X` ← `P_X`)، ولو بارامتر اسمه نفس اسم الـ procedure بيبقى اسمها `SET_<الاسم>` (`SET_PAGE_LAST_UPDATE`، `SET_FORM_VERSION`) علشان `X.X` جوه `PROCEDURE X` بيدّي PLS-00487. الباكدج `AUTHID CURRENT_USER`، يعني بتشتغل بصلاحيات الـ parsing schema زي ما الكود كان جوه الـ process. النسخة بتزيد لوحدها لما الكود يتغير، والقديمة بتتحفظ في `rollback/<PKG>/v<nnn>`، ولازم الباكدج تتعمل لها compile قبل الـ import بعد أي build غيّرها. ومن 2026-12-20 (طلب المالك) processes الـ f345 التلاتة (`After Auth`، `SCREEN ENTRY RESET`، `SET_THEME_STYLE`) بقوا في نفس الباكدج كمان (`AFTER_AUTH`، `SCREEN_ENTRY_RESET`، `SET_THEME_STYLE`)؛ الـ bind اللي بيتملي بـ `SELECT ... INTO` بقى IN OUT، والنص العربي في الـ literals بيتكتب `UNISTR`. الـ authorizations بس اللي فاضلة inline. متغيرات النسخة في الباكدج `CONSTANT` بتعبيرات ثابتة بس (من غير `CHR`) علشان الباكدج تفضل stateless وما يطلعش ORA-04068 بعد الـ compile (مراجعة 2026-12-20). وفحص الديالوج في `SCREEN ENTRY RESET` وشروط زراير Page 0 على صفحات التقارير بقوايم أرقام ثابتة من الـ build، من غير query على views الـ APEX في كل صفحة.
- **سكربت الـ synonyms والـ grants بيتشغل كل مرة (DB-SYN-001، STD-1.0.56، DEC-190، طلب المالك «اكتب دروب الأول وبعدين كريت علشان السكربت ميضربش»):** كل `create public synonym X for ...` قبله `drop public synonym X;` (أول مرة الـ DROP بيطلع ORA-01432 ومش بيوقف الباقي)، والـ `grant execute` بيتعاد عادي. صلاحيات جداول customs بتتكتب سطور ملاحظة (`-- grant ...`) مش بتتنفذ، وبتتعمل من حساب customs لو الـ Compile طلّع ORA-00942 / ORA-01031. أي synonym جديد يتضاف بنفس الشكل (DROP ثم CREATE ثم الـ grants الأربعة).
- **وظيفة شاشة مستقلة: سؤال ثم قايمة ثم تنفيذ (UI-LOV-023، STD-1.0.57، DEC-191، من CD_02590 في DCLN2281):** الفحص والسؤال (CONFIRM) = طلب بيرجّع السؤال في `ASK` و`ASK_ON` (UI-ASK-003)، و«نعم» = طلب `_Y` بيحسب بارامترات القايمة (زي نوع المانفيست وأول تاريخ) في items ويظهر حقل Popup LOV على Shared LOV في بلوك التحكم (`cond` بـ PICK_ON)، والاختيار (COPY_SELECTED_VALUES) = Submit بطلب التنفيذ (`submit`)، وزرار «إلغاء» بيقفل الاختيار. القايمة بترجّع مفتاح واحد للقيم اللي الفورم بياخدها من :GLOBAL (زي `MFST_NBR|YYYYMMDDHH24MISS`) والمعروض الرقم. دالة فيها OUT parameter (زي `HIJDATE_DB.ADD_HIJ_DAYS`) ما بتتنادىش جوه SQL القايمة: بتتحسب في الباكدج وتتبعت item. ترتيب القايمة زي ORDER BY الفورم (الأحدث فوق) = عمود ترتيب مخفي و`default_sort` DESC (العنصرين الأخيرين في تعريف LOVS في `gen_dcln2210_lovs.py`)، والقايمة الجديدة بتتضاف في آخر LOVS علشان IDs القديمة تفضل ثابتة.
- **كود PL/SQL بيتكتب بسكربت بايثون (DB-PY-001، STD-1.0.58، LL-142):** الكود اللي فيه `''` (زي `''''`) يتحط في `"""..."""` مش `'''...'''`، وبعد الإضافة السطر يتقارن بالفورم بالحرف، وفحص `test_no_empty_concat_operand_ll_142` (مفيش `||` من غير طرف) جزء من فحوص التسليم.
- **قيمة من الصف المختار في جريد تاني (UI-LOV-024، STD-1.0.59، DEC-192، من DCLN3000):** لما تريجر بلوك (زي WHEN-CHECKBOX-CHANGED في الشاسيهات) بياخد قيمة من السجل الحالي في بلوك تاني مش ماستر ليه (`copy (:DCLTN_ITEMS.item_isn, ...)`): الجريد التاني `master_item = (ITEM, COL)` (اختيار الصف بيحط القيمة في item مخفي)، والبلوك اللي بيتعدّل `more` و`col_wvi` بتاعه Execute Server-side Code و`Items to Submit` فيها الـ item (`{P}ITEM` بيتبدل). الـ Checkbox اللي مش عمود في الجدول (U_CHECK) محسوب في الـ SQL من POST-QUERY والحفظ بـ row_proc. POST-DATABASE-COMMIT بتاع السجل الحالي = process «SAVE REST» بالـ item نفسه.
- **3 مستويات Relation (UI-LOV-025، STD-1.0.60، DEC-193، من DCLN2304):** بلوك ديتيل ليه ديتيل (شهادة ← فواتير ← أصناف) = `detail` جوه `detail`: تالت IG بـ Master Region = الديتيل و parent columns من أعمدة الديتيل (Static ID `<FORM>_DTL2`). زرار في البلوك بيشغّل HOST على جهاز المستخدم (زي EXPLORER.exe لفتح PDF) مؤجل زي DEC-119، لأنه مش شاشة ومينفعش من الويب.
- **القايمة الجانبية في كل الشاشات (UI-FUN-012، STD-1.0.48، DEC-182، طلب المالك «ثبتلي الشكل ده في كل الشاشات»):** أي شاشة فيها وظايف، في أي أبلكيشن، الوظايف فيها قايمة جانبية بنفس الشكل المعتمد (DEC-181 / LL-139) من غير زرار «الوظائف». في 351 الشكل في `cg-app.css` (كلاس `cg-side-funs` على ريجون FUNCS + الصفحة في `FUNCS_SIDE_PAGES`). الأبلكيشنات التانية (347 / 350 / WVR) بتاخد نفس الملف والكلاس لما شاشاتها تتولّد تاني.
- **زرار الصف بيلاقي سجله (LL-140، STD-1.0.48، بلاغ المالك «زرار الحذف مش بيحذف»):** JS زرار الصف بياخد السجل بـ `getContextRecord(el)` من الزرار نفسه، وإلا `view$.grid('getRecords', tr)` (الـ tr كـ jQuery، **مش** `[tr]`)، وإلا `getActiveRecord`، ويقف لو مفيش. سؤال الحذف زي الفورم وبعده الطلب.
- **تطبيق الطرق دي في أي أبلكيشن (UI-APP-001، STD-1.0.49، DEC-183، طلب المالك «لو استخدمت نفس الطريقة في أبلكيشن تاني تبقى بتستخدم نفس الطرق»):** الطرق متكتبة مرة واحدة في `tools/apex/cg_common.py`، وأي مولّد بيستوردها (`import cg_common as CG`) بدل ما يكتب نسخته. **التطبيق على أبلكيشن غير 351 بأمر المالك بس** («التانية لما أقولك»): **قبل أي شغل في أبلكيشن تاني (شاشة جديدة أو تعديل)، اسأل المالك الأول «هل عايز تستخدم طريقة شغلنا في البيان؟»** (طلب المالك)، و«آه» بس = الخطوات دي؛ غير كده الأبلكيشن يفضل على طريقته. الخطوات لأي أبلكيشن:
  1. **ملف التنسيق العام:** `05_APEX/Static_Files/CSS/cg-app.css` هو المصدر الوحيد (هيدر الريجونات UI-REG-001، والقايمة الجانبية UI-FUN-012). `CG.add_app_css(text, <id جديد>)` بيحطه Static File في الأبلكيشن ويضيفه آخر CSS الـ User Interface برابط `?v=<بصمة المحتوى>` (LL-139)، فكل الصفحات بتاخده والتعديل بيوصل من غير مسح كاش. ما يتكتبش inline في صفحة ولا في Theme Style (LL-137).
  2. **ريجون الوظايف:** `CG.FUNCS_REGION` (قالب Standard، كلاس `cg-funcs cg-side-funs`)، ولينك الوظيفة `CG.FUNC_LINK` (blur، من غير closeRegion). Badge List بخيار `t-BadgeList--stacked`، والعمود `<span class="fa #ICON#"></span> #LABLE#` زي 2210.
  3. **زرار «الوظائف» في Page 0:** `CG.hide_funcs_button(text, (<صفحات القايمة الجانبية>))` بيضيف الصفحات لشرط `:APP_PAGE_ID not in` بتاعه.
  4. **زرار جوه صف IG:** أول كود الـ DA = `CG.row_record_js('<Static ID الريجون>')` (بيعرّف g / m / r)، وبعده كود الزرار (سؤال الفورم زي ما هو ثم `apex.page.submit`). عمود الزراير HTML وRead Only دايمًا (LL-136 / LL-140). **ربط الـ DA = `CG.row_button_event(<Static ID>, <كلاس>)`: Dynamic على الريجون والزرار بكلاسه بس (`.cg-row-del`)، مش `#ريجون .كلاس` (LL-141، STD-1.0.53).** **اتجرب على APEX عند المالك واشتغل (حذف 221061، 2026-11-18)، فده الشكل الثابت لأي زرار في صف IG مع `row_record_js`.**
  5. **التأكد:** نفس الاختبارات (REG-078 / REG-079) على export الأبلكيشن، والفحوص الأساسية، ومقارنة الإصدار قبل وبعد.
- **الخطوط (UI-FONT-001، STD-1.0.50، LL-138):** أي خط في CSS (ديمو أو تنفيذ) لازم ملفاته (woff / woff2) موجودة Static Files في الأبلكيشن نفسه. في 351 الموجود Somar بس (`applyZatcaFont.css`: 300 / 500 / bold)؛ `ibm-plex-sans-arabic.css` في ملفات الثيم مش خط. خط من النت ممنوع. الوزن اللي مالوش ملف (زي 600 في Somar) المتصفح بيعرضه أقرب وزن، فاكتب الأوزان الموجودة بس. خط جديد = ملفاته تتحط Static الأول بموافقة المالك.
- **هيدر الريجونات (UI-REG-001، STD-1.0.45، DEC-180، طلب المالك):** هيدر كل ريجونات 351 أصغر سنة بسيطة (padding 11px 18px بدل 14px 20px، والعنوان 16 / 18 بدل 17 / 19) من `cg-app.css` (Static File في 351 متحمّل في الـ User Interface). هيدر «بحث البيان» في 2210 بس مستخبي (`t-Region--removeHeader`)؛ زراير البحث في الـ BODY. أي ريجون فيه زرار في الهيدر ما يتشالش هيدره.
- **اسم الحقل في شرط PL/SQL (UI-COND-001، STD-1.0.34، DEC-167، LL-127):** أي شرط من نوع Expression / PL/SQL (Read Only، Server-side Condition، Display) اسم الحقل فيه bind بـ «:» (`:P221047_ARRVD_DB = '1'`)، ومن غيرها PLS-00201 «must be declared» وقت عرض الصفحة (Error processing condition). في المولّدات `{P}` في الشرط بيتكتب `:{P}`. الفحص `check_plsql_conds.py` = 0 جزء من فحوص التسليم.

### 28-ج. الوظيفة اللي بتفتح حقول للتعديل (UI-FUN-003، DEC-081 / DEC-106)

- الضغط = الفحوصات والسؤال والرسايل بس، وبعدها `G_EDIT_FUN := CD` (الحقول بتتفتح والتاب بيظهر بـ SHOW_WITH).
- أي تغيير بيعمله الفورم وقت الضغط بس بيتحفظ مع البلوك في COMMIT واحد (الحالة، والنشاطات ACTIVITY، والمسح والفصل) **بيتنقل للحفظ (`EDIT_SAVE`) بنفس الترتيب**، علشان النتيجة في القاعدة تبقى واحدة لو المستخدم ما حفظش.
- الحقل المطلوب (REQUIRED) بيتشيك في الحفظ برسالة 78 «%s يجب إدخاله».
- لو الفورم بيوقف ويروح لحقل تاني لازم يتكتب الأول (GO_ITEM + FORM_TRIGGER_FAILURE)، الوظيفة بترجّع كود فرعي `<CD>_R` بيفتح الحقل ده بس، و«تعديل» بيحفظه، والوظيفة بتتضغط تاني (زي `CD_00370_R` لسبب رفض الاستحقاق).

### 28-د. الأسئلة والحفظ جوه الوظيفة (DEC-104 / DEC-105 / DEC-109)

- رسايل 'INFORMATION' اللي قبل سؤال CONFIRM بتتكتب **في نص السؤال نفسه**، لأن السؤال (E_ASK) بيمسح رسايل الطلب.
- `STANDARD.COMMIT` / `FORMS_DDL('COMMIT')` / COMMIT البلوك قبل وقف الوظيفة = `COMMIT` + `SAVEPOINT S_EXEC_FUN` من جديد، علشان `TERMINATE_FUN` ما يرجّعش اللي الفورم بيحفظه قبل الوقف (حالة التعليمات، وRSTRCD_ITEMS، وNEED_PRINT، ومواقع الحاويات).
- COMMIT بين سؤالين بيغيّر عدد الأسئلة لما الوظيفة تتعاد بالإجابة (السؤال الأول ما بيتسألش تاني، فإجابته بتتحسب للتاني). اكتب الأثر في القرار، ولو ممكن يغيّر نتيجة، اعرضه على المالك.
- سؤال «نعم / لا» والإجابتين ليهم أثر (زي المستودع / الساحة) **يبقى حوار اختيار (USR_PICK)** مش `USR_CONFIRM`، لأن «لا» في الصفحة ما بيبعتش طلب.
- **الحفظ قبل السؤال أو الاختيار (DEC-128):** لو الوظيفة بتعمل COMMIT وبعده سؤال (`USR_CONFIRM`) أو اختيار (`USR_PICK`)، الوظيفة بتتعاد بالإجابة والجزء اللي اتحفظ **ما يتكررش** (نشاط مرتين أو عداد بيزيد مرتين): الجزء ده جوه `IF G_ANSWERS IS NULL AND G_PICK_OK IS NULL AND G_PICK_<النوع> IS NULL`، والسجل `R` بيتقرا من القاعدة تاني بعد الحفظ وقبل أي `LOCK_DCLTN` (مثال CD_01570).
- **شاشة قايمة بأكتر من اختيار** (`P_SELECT = 1`، Checkbox `U_SELECT` لكل سجل، زي `LOV_VCARD_CHASE`) ← Checkbox Group في حوار الاختيار بنفس كويري الشاشة، والقيم بتوصل للباكدج مفصولة بـ `:`، والباكدج بيبني منها النتيجة **بكود `COPY_SELECTED_VALUES` نفسه** (حتى لو بتبني شرط SQL للتقرير) (DEC-128).
- **فرع الوظيفة كله، ورسايل الوحدات اللي قبل السؤال (STD-1.0.21، DEC-152، تصليح CD_00690):** الوظيفة بتتنقل من **فرعها كله في EXEC_FUNS** (كل نداء قبل وبعد `EXEC_FUN_<CD>`، زي CHK_DLVRY_ORDR وCHK_DUMP_CMPNY في CD_00690)، مش من `EXEC_FUN_<CD>` بس، وقبل ما تقول وظيفة اتنقلت قارن سطر بسطر. والوحدة المشتركة اللي بتطلع رسالة INFORMATION / 'ERROR' من غير وقف وبعدها سؤال (زي CHK_DLVRY_ORDR) ليها نسخة `<الاسم>_MSG` بترجّع النص، والوظيفة بتحطه في أول السؤال (`V_PRE`)، والنسخة القديمة (ALERT) للوظايف اللي مفيهاش سؤال بعدها.
- الفحوصات المشتركة بين أكتر من وظيفة (زي `INSP_CHECKS_BEFORE_TRANS` و`CHECK_CERT_APPROVED` و`CHK_INSTRUCTIONS`) بتبقى إجراءات في الباكدج بتاخد `R DECLARATIONS%ROWTYPE`، مش كود مكرر في كل فرع.
- الثوابت `K (...)` (دالة خاصة في الباكدج) برّه أي SQL؛ جوه الـ SQL `CONSTS.GET_CONST_VAL` أو متغير محلي (LL-089).

### 28-هـ. نداءات الداتابيز (LL-095، DEC-109 / DEC-110)

- قبل ما تنقل نداء لباكدج داتابيز، دوّر على اسمه في جدول البدايل (ستاندرد 19-ج) وفي `PACKAGES_ALL.sql`، وعلى شكل النداء المستخدم في الباكدج بتاعتنا (زي `DUTY.CALC_DCLTN_FEES` بـ 12 بارامتر).
- دالة ناقصة من باكدج داتابيز في البيئة (PLS-00302) ← بديل `Z_<الاسم>` بـ `EXECUTE IMMEDIATE 'BEGIN ... END;' USING ...`، والبارامتر OUT في الفورم بيتربط `IN OUT`، واختبار بيمنع النداء المباشر.
- **متغيرات أول الإجراء (STD-1.0.14، DEC-142، LL-110):** أي متغير محلي في إجراء الفورم بيتحسب قبل الفروع (زي `V_CALC_DT` و`V_PAYER` أول EXEC_FUNS) لازم يتحسب بنفس الطريقة في كل مسار متحول بيستخدمه، حتى لو المسار اتنقل لإجراء منفصل (MOD_CALL_BACK / الطباعة / الحفظ). ممنوع تبعت `NULL` مكان قيمة الفورم، وممنوع متغير global ما بيتملاش. قبل ما تقول إن الفورم بيبعت قيمة فاضية، اقرا أول تعيين للمتغير في الإجراء كله.
- كود في الفورم بيفشل ساكت (زي `FORMS_DDL` بجملة غلط، مالهاش أثر فعلي) **ما يتنقلش ولا يتصلّح من غير قرار المالك**؛ اعرض المشكلة وسيبه زي الفورم لحد القرار (DEC-110 مثال على قرار التصليح).

### 28-و. النشر والتجربة (DEC-117)

- الباكدج (Spec + Body) والأبلكيشن بيتسلموا مع بعض. `PLS-00306: wrong number or types of arguments in call to 'EXEC_FUNS'` معناها الصفحة أحدث من الباكدج المتجمعة: Compile الباكدج الأول وبعدها الاستيراد.
- ترتيب DCLN: `DCLTN_FN_AI` ← `DCLN2210_AI` ← `DCLN_SYNONYMS_GRANTS.sql` ← استيراد `f351_UPDATED.sql`.
- كل تسليم فيه: الفحوص (`check_pkg_calls`، و`check_pkg_args`، و`check_private_in_sql`، و`check_pkg_names`، و`check_export`، و`check_grid_span`، و`check_plsql_conds`)، واختبار للتغيير، وملف اختبار الوظايف، والقرار، والتسليم.

### 28-ط. شاشات القوايم اللي فيها حفظ (DEC-119 لحد DEC-122، DEC-133)

- **الشكل:** صفحة منبثقة `2210NN` من `tools/apex/gen_dcln2210_views.py` (قايمة `VIEWS`)، والباكدج بيرجّع `G_VIEW_FUN` والصفحة بتفتحها بعد الـ Reload. الكويري = WHERE البلوك بالحرف، والأسماء من POST-QUERY (CGFK) كـ subquery بـ alias، والـ PK من مفتاح الجدول (UI-IG-005)، والتاريخ في المفتاح نص `YYYYMMDDHH24MISS`.
- **الحفظ من الكود اللي بيحفظ فعلًا:** `COPY_SELECTED_VALUES` وزراير `CTRL_BLK` (LL-098)، مش تريجرات البلوك بس. السؤال بنصه (`save_js` / `confirm`)، و«لا» أو مفيش تغيير = قفل من غير حفظ.
- **العمود اللي بيتعدّل:** قايمة الفورم (حتى لو قيمها من مكتبة `CIC_OLB` ومش مكتوبة في الـ XML) = Select List بالقيم والأسماء اللي في الفورم؛ ولو الأسماء مش موجودة في الملفات **اسأل المالك** (DEC-133: 0 «غير مجيرة» و1 «بوليصة مجيرة»). **أي حقل مش مقفول في الفورم بيتعدّل ويتحفظ زي الفورم** حتى لو شكله للعرض (قرار المالك في DEC-133: «لا، يتعدلوا زي الفورم»)، بإجباريته وطوله من الـ item (`required` / `maxlen`، والرقم `number` = Number Field).
- **النشاط والحفظ لكل صف:** إجراء في الباكدج لكل صف اتغيّر: يقرا القيمة اللي في القاعدة (`DATABASE_VALUE`) بـ `FOR UPDATE`، والنشاط بنفس شرط الفورم (`old <> new`: الفاضي ما بيعملش نشاط)، والتاريخ في مفتاح النشاط بصيغة الفورم `YYYY/MM/DD HH24:MI:SS`، وبعدها التحديث.
- **رسالة الحفظ:** لو الفورم بيرفع `:SYSTEM.MESSAGE_LEVEL` لـ 25 قبل الخروج، مفيش «تم الحفظ بنجاح».
- **رسالة ثابتة في الشاشة ومخفي بيتعدّل (UI-LOV-006، STD-1.0.17، DEC-148، من CD_02240):** item رسالة ظاهر في فورم القايمة (زي MESSAGE_ITEM اللي POST-QUERY بيملاه ويلوّنه أحمر) **يفضل نص في الشاشة مش Alert**: process قبل الهيدر بيملا `P<page>_MSG`، وريجون بيعرضه بلون الفورم لو فيه قيمة (`red_msg` في `gen_dcln2210_views.py`)، من غير JS. والقيمة اللي WHEN-VALIDATE-ITEM بتاع عمود بيغيّرها في عمود مخفي بيتحفظ (زي تاريخ التأكيد CARS_MODEL_CON_DT) = عمود مخفي في `edit` (**مش Query Only**، وإلا القيمة ما توصلش للحفظ)، والتاريخ فيه نص `YYYYMMDDHH24MISS`. والقيمة اللي POST-QUERY بيحطها في عمود من الجدول بتتحفظ مع «حفظ» حتى للصف اللي ما اتلمسش (الفورم بيعتبره اتغيّر)، فبتتعمل في process الحفظ لكل البيان (زي نوع وكيل السيارات = 1).
- **شاشة عرض وبعدها وقف الوظيفة (UI-FUN-005، STD-1.0.18، DEC-149، من CD_00570):** لو الفورم بيعمل CALL_FORM لشاشة عرض وبعدها `TERMINATE_FUN` (زي CALL_LOV_DUTY_DIFF «فروقات الرسوم على المستورد»)، الباكدج بيحط `G_VIEW_FUN` و`G_VIEW_KEEP := TRUE` قبل `TERMINATE_FUN`، فالـ rollback بيحصل والرسالة بتظهر والشاشة بتتفتح، و`MOD_CALL_BACK` **ما بيعملش CALL_BACK** للوظيفة دي بعد القفل (الفورم ما بيكملش بعد FORM_TRIGGER_FAILURE)، ومفيش «تم الانتهاء». **ومفتاح الجدول (UI-IG-005) لو مش في ملفات المشروع:** اسأل المالك على تعريف الجدول قبل التسليم (زي IMPR_DUTY_DIFF_BLKS = PORT_CD + BLK_ISN + BLK_START_DT)، ومتخمّنش مفتاح.
- **كود بعد شاشة في نص الوظيفة (UI-FUN-006، STD-1.0.19، DEC-150، من CD_03020):** لو الفورم بيعمل CALL_FORM لشاشة في نص الوظيفة وبعد ما ترجع بيكمّل كود (زي call_daman_exptn_lov وبعدها الاستعلام من ضمان)، الوظيفة بتتقسم: الجزء اللي قبل الشاشة في `EXEC_FUNS` وبيرجّع `G_VIEW_FUN`، والجزء اللي بعدها إجراء في الباكدج (زي `DAMAN_REST`) بيتنادى **مرتين**: في `EXEC_FUNS` لو الشاشة ما اتفتحتش، وفي `MOD_CALL_BACK` بعد القفل **قبل CALL_BACK** (حفظ أو إلغاء، زي الفورم). «تم الانتهاء» (UI-FUN-004) بتظهر بعد القفل حتى من غير حفظ، لأن الوظيفة بتكمّل. وسؤال CONFIRM «نعم» فيه بيفتح الشاشة و«لا» بيكمّل = حوار اختيار (28-د). ودوال الداتابيز اللي مش في `PACKAGES_ALL.sql` (زي DUTY.CALC_DAMAN_FEES) بتتكتب زي الفورم وبتتذكر في القرار وملف الـ grants علشان تتأكد وقت الـ Compile.
- **شاشة لسه ما اتنقلتش في نص وظيفة، والفرع اللي مش بيتنفذ (UI-FUN-007، STD-1.0.20، DEC-151، من CD_00710):** CALL_FORM لشاشة لسه ما اتنقلتش (زي LOV_MSG_SERVICES «إستعراض الرسائل المجمعه») جوه وظيفة بتتنقل = رسالة «<اسم الشاشة>: هذه الشاشة لم يتم تحويلها إلى APEX بعد» والوظيفة **بتكمّل** (قرار المالك)، ولما الشاشة تتنقل بتتربط مكانها. ولو الرسالة قبل سؤال، بتتكتب في نص السؤال (28-د) زي رسايل INFORMATION و'ERROR' اللي من غير وقف. والفرع اللي مستحيل يتنفذ مع الوظيفة بسبب حالات البيان المتاحة ليها في CD_FUNCTIONS (زي جزء الحالة 15 في PRINT_SALVAG مع CD_00710 المتاحة في 3 و7 بس) ما بيتنقلش، والسبب بيتكتب في الكود والقرار.
- **شاشة في نص وظيفة وبعدها أسئلة، وشاشة بتفتح شاشات (UI-FUN-008 / UI-LOV-007، STD-1.0.22، DEC-153، من CD_00710 وLOV_MSG_SERVICES):** لو الكود اللي بعد CALL_FORM فيه أسئلة أو اختيار (مش ينفع في MOD_CALL_BACK، UI-FUN-006)، الوظيفة بتحط `G_VIEW_FUN` و`G_VIEW_KEEP` وتعمل `TERMINATE_FUN` (الشاشة بتتفتح والوظيفة واقفة، والقفل من غير CALL_BACK)، وDA ‏dialogclose في الصفحة (شرط سيرفر على VIEW_FUN) بيحط علامة `P<page>_<X>_SEEN = 1` ويعيد نفس الوظيفة، والباكدج بيعدّي الشاشة لو العلامة موجودة ويكمّل؛ والعلامة بتتمسح مع أي ضغطة وظيفة وآخر الوظيفة. **وشاشة القايمة اللي كل صف فيها بيفتح شاشة** (MSG_BUT WHEN-BUTTON-PRESSED حسب نص الصف): زرار في الصف بلينك محسوب في الـ SQL بـ `apex_page.get_url` للصفحة المنبثقة (Modal فوق Modal، من غير JS)، والعمود `html_cols` (Display Only HTML) وAPEX_ESCAPE.HTML_ATTRIBUTE؛ والشاشات اللي اتنقلت قبل كده بتتفتح زي ما هي لو البارامترات نفسها؛ وFLASH_ALERT جوه الشاشة = لينك لنفس الصفحة بطلب (`p_request`) ورسالة Alert وقت الفتح؛ والدوال اللي الـ SQL بتناديها لكل صف (POST-QUERY / WHEN-NEW-RECORD-INSTANCE) public في الباكدج.
- **صورة من الداتابيز (UI-LOV-008، STD-1.0.23، DEC-154، من LOV_IDN_ITEMS):** item صورة في الفورم (CGSO$IMAGE، عمود BLOB) ← الـ IG في APEX 21.2 مالوش عمود صورة، فالبلوك بيبقى **Classic Report** بعمود format mask ‏`IMAGE:<الجدول>:<عمود BLOB>:<المفتاح 1>[:<المفتاح 2>]` والقيمة `DBMS_LOB.GETLENGTH (<العمود>)` (`image_detail` في `gen_dcln2210_views.py`، قالب `report_standard`)، من غير JS ولا process خاص. لو هو ديتيل لماستر IG: الصف المختار بيتحفظ في item (master_item) والتقرير بيتحدّث (Refresh). المفتاح من تعريف الجدول (UI-FUN-005).
- **حقل للسجل الحالي بس (UI-LOV-009، STD-1.0.24، DEC-155، من LOV_IMP_BRKR_CASES):** حقل غير قاعدة بيانات بيتملا في WHEN-NEW-RECORD-INSTANCE ومعروض لوحده بره صفوف الجريد في الفورم (زي «وصف الضبطية» V_DESC) **ما يبقاش عمود في الجريد**: مفتاح الصف عمود مخفي (`<A>|<B>|<التاريخ YYYYMMDDHH24MISS>`)، والحقل Classic Report تحت الجريد (`detail_report`) بيحسبه للصف المختار بس، وبيتحدّث مع الاختيار (master_item + Refresh). ده زي الفورم وأخف من حساب الدالة لكل صف.
- **إضافة بـ PRE-INSERT وقفل البلوك بشرط (UI-LOV-012، STD-1.0.29، DEC-161، من DCLN3710):** الصف الجديد اللي PRE-INSERT بتاعه بيملا المفتاح (GNRL.GET_SEQUENCE_VALUE) والقيم ويغيّر جداول تانية = `insert` و`row_status=('C', 'U')` وprocess الصف (دالة في الباكدج بتفرّق C / U وبترجّع رسالة DISPALERT اللي الحفظ بيكمل بعدها، وبتطلع رسالة نجاح بعد الحفظ `dyn_msg`) من غير Native DML. SET_BLOCK_PROPERTY INSERT / UPDATE / DELETE_ALLOWED على البلوك كله بشرط (زي حالة أول سجل) = حقل LOCKED بيتحسب في LOAD، وALLOWED_OPS و«حذف» الصف (عمود HTML من الـ SQL) بيقروه، والباكدج بيرفض الإضافة والتعديل والحذف لو مقفول. وظايف الشاشة اللي ADJ_FUNS بيفتحها لمهمة تانية بس (زي CD_ACCEPT / CD_REJECT للشئون القانونية) **بتتنقل** وبتظهر لمهمتها بس (شرط :P_TASK_ID في الـ SQL)، فرئيس المجموعة مش بيشوفها (المالك: «علشان مننساش»). «أول سجل» من غير ORDER BY في الفورم = أقدم سجل (ترتيب الإدخال).
- **ماستر للعرض وقايمة CALL_FORM في جريد بيتعدّل (UI-LOV-013، STD-1.0.31، DEC-164، من DCLN2292):** بلوك الماستر اللي كل حقوله Update Allowed false (زي DCLTN_HDR) = ريجون «البيان» فوق الجريد بحقول Display Only بعرض UI-GRID-006 (`head`)، وقيمه وPOST-QUERY بتاعه (الأسماء و«معروض على» والتنبيهات) من إجراء init في الباكدج، والتنبيه وقت الفتح (FLASH_ALERT) أول فتح بس. عمود في الجريد الـ KEY-LISTVAL بتاعه CALL_FORM لفورم LOV_* = Popup LOV من **Shared LOV** من الفورم (`shared` + `lov_id` في gen_dcln2210_lovs)، ولو COPY_SELECTED_VALUES بيرجّع أكتر من قيمة (زي TRAN_SEQ وTRANS_DATE_H) الراجع مفتاح واحد مركّب «القيمة|YYYYMMDDHH24MISS» والمعروض الرقم، والباكدج بيفصله في WHEN-VALIDATE-ITEM (Execute Server-side Code بيرجّع الأعمدة المحسوبة وبيمسح الاختيار لو فيه خطأ) وفي الحفظ. التحقق اللي في WHEN-VALIDATE-ITEM بيتعاد في حفظ الصف الجديد (الفورم ما بيحفظش من غيره). الشاشة اللي بتتفتح للاستعراض بس ببارامتر (P_DISPLAY_ONLY = MAKE_BLOCK_FULL_OPERATION FALSE) = نفس الصفحة بـ VIEW_ARG وحقل LOCKED (UI-LOV-012). دوال الداتابيز اللي مش في PACKAGES_ALL.sql بتتكتب زي الفورم وبتتذكر في ملف الـ grants.
- **شاشة بتابات حسب المنفذ والربط بالكتابة (UI-LOV-014، STD-1.0.32، DEC-165، من DCLN2281):** الشاشة اللي PRE-FORM / WHEN-NEW-FORM-INSTANCE بيخفي فيها كل التابات إلا واحد (حسب نوع المنفذ والبيان) = صفحة منبثقة لكل تاب، وفرع الوظيفة في EXEC_FUNS بيرجّع مفتاح الصفحة (`key` زي `SHIP_A1`) والكود اللي فتحها في VIEW_ARG، والبارامتر اللي بيغيّر سلوك الشاشة (P_DISPLAY_ONLY / P_POST_EXPRESS) بيتحسب من الكود. الربط اللي الفورم بيعمله في KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM آخر حقل في السجل الجديد (UPDATE وCOMMIT من غير حفظ البلوك) = حقول فوق الجريد (`top` بأنواع: هجري، Popup، Shared LOV بـ Cascading) وزرار «ربط» = دالة في الباكدج فيها كل الفحوص بالترتيب، والجريد للعرض. وظايف الشاشة (TMPLT.LOAD_FUNCTIONS لموديول الشاشة من FUN_MODULE + DCLTN_FN.ADJ_DCLTN_FUNS) بتتحسب في LOAD، وكل وظيفة بتشتغل على السجل الحالي = زرار في الصف بيظهر لو الوظيفة مفتوحة. الأسئلة المتتالية في نص الوظيفة أو الربط (STR.DISPALERT CONFIRM) = الباكدج بيرجّع السؤال الجاي (ASK) والطلب (ASK_ON)، والإجابات بتتجمع في ANS (1 / 0) ويتعاد نفس الطلب، و«لا» بيوقف إلا لو الفورم بيكمّل بعده (زي سؤالين الفصل في CD_00990). الرسالة اللي الفورم بيطلّعها قبل السؤال بتبقى في نص السؤال (28-د). **من غير اختصار (DEC-166، ردود المالك):** لو PRE-FORM مالوش فرع لحالة (زي المنفذ البري) والتابات كلها ظاهرة = أول صفحة وفوق كل صفحة لينكات للتابات التانية (`tabs`)، والقفل اللي في الفرع مش بيتطبق. القايمة اللي بتتفتح بعد فحص زرار (زي «بحث» ← LOV_BILLS_DCLTN) = Shared LOV بتظهر بعد الفحص، والاختيار = Submit Page جاهز (`submit`) بيكمّل زي الفورم. الحفظ اللي الفورم بيعمله على سجل البلوك (COMMIT = INSERT بقيم السجل والـ Relation) بيتنقل INSERT زي ما هو حتى لو هيطلّع خطأ، ومش UPDATE من عندنا.
- **ماستر وديتيل جريدين بيتضافوا (UI-LOV-015، STD-1.0.35، DEC-168، من DCLN2282):** الماستر والديتيل جريدين بإضافة، وكل جريد له process صف في الباكدج (PRE-INSERT / POST-INSERT / PRE-UPDATE) من غير Native DML، ومسلسل الماستر بيترجع من الـ process (`IO_<KEY> => :<KEY>`) علشان فترات الصف الجديد تتربط بيه، والديتيل بيتحفظ بعد الماستر في نفس «حفظ». MAKE_BLOCK_FULL_OPERATION في WHEN-NEW-RECORD-INSTANCE (بيتغير لكل سجل) = دالة عمليات في الـ spec بترجع I / U / D للصف (عمود ALLOWED_OPS وزرار «حذف» من نفس الدالة)، والباكدج بيرفض العملية المقفولة. List بيتملا تاني حسب حقل تاني في السجل (Create_Group_From_Query بقيمة النوع) = Select List بـ Cascading على العمود (`cascade`). حقل بيستخبى بشرط في WHEN-NEW-FORM-INSTANCE = شرط ظهور على العمود (`col_cond`). الحقل اللي UpdateAllowed false في سجل مفتاحه من الماستر = Read Only لما عمود المسلسل (`ins_key`) يبقى فيه قيمة. Delete Record Behavior = Non-Isolated (الافتراضي) = الماستر اللي عليه ديتيل ما يتحذفش (FRM-41106).
- **حذف البلوك حسب KEY-DELREC، والفحص قبل الفتح في فرع 2210 (UI-LOV-016، STD-1.0.36، DEC-169، من DCLN2283):** KEY-DELREC بتاع البلوك اللي بيعمل فحص (CGRI$CHK_*) وdelete_record من غير COMMIT = «حذف الصف» بتاع الـ IG (`delete`، Allowed Operations = Delete بس لو مفيش عمود بيتعدل) والحذف بيتحفظ مع «حفظ»، من غير سؤال، وprocess الصف بشرط `D` بينادي إجراء حذف في الباكدج فيه نفس الفحص (من غير Native DML). البلوك اللي مالوش KEY-DELREC فبيورث NIB.KEY_DELREC (سؤال وCOMMIT) = زرار «حذف» في الصف بسؤال وطلب، وفي بلوك الديتيل الزرار على ريجون الديتيل (`row_btns` بلاحقة `_DTL`). الفحص اللي في فرع الوظيفة في 2210 نفسه (زي MWANI CR-7777 لـ CD_00420) هو اللي بيتنقل لفرع EXEC_FUNS برسالته (ITEM_ALERT_STOP)، وفحص الشاشة بنفس الشرط مش بيوصله. PRE-FORM اللي بيحسب ويعمل COMMIT (زي STRG.GET_DCLTN_STRG_FEES) = دالة في الباكدج في init أول فتح بس (`SAS_DONE`)، ورسالتها قبل تنبيهات POST-QUERY. التابات بتاعة نفس السجل (Tab Canvas) = أعمدة في نفس الجريد وظهورها بشرط PRE-FORM (`col_cond`)، والقيم المحسوبة في POST-QUERY = دالة واحدة للصف بترجّع القيم مفصولة بـ `|` وREGEXP_SUBSTR في كويري الريجون.
- **SQL والأعمدة اللي بتستقبل قيمة وزراير الصف (LL-134..136، STD-1.0.44، بلاغات المالك):** (1) مفيش TRUE / FALSE جوه SQL (زي `p_plain_url => TRUE`)؛ رابط نفس الصفحة = `'f?p=' || :APP_ID || ':<page>:' || :APP_SESSION || ':<REQUEST>'`. (2) عمود جريد بيرجع له WVI (Items to Return) ومقفول في الفورم = `locked` (apex_disabled)، مش Read Only. (3) عمود زراير الصف (HTML) Read Only دايمًا، والـ JS بياخد `getActiveRecord` لو مفيش tr.
- **متغيرات الفرع المنسوخ (LL-133، STD-1.0.43، بلاغ Compile):** نمط بيستخدم متغيرات (زي O / N في LOCK_DCLTN / SAVE_DCLTN) لما يتنسخ من إجراء لإجراء تاني لازم المتغيرات تتعرف في DECLARE الفرع لو الإجراء الجديد مش معرّفها؛ الاختبار `test_exec_funs_branches_declare_o_n_ll_133`.
- **List طويلة وقيمة افتراضية بشرط (UI-LOV-020، STD-1.0.42، DEC-177، من DCLN2250):** List الفورم الطويلة (عشرات القيم) في عمود جريد = Select List بكويري من نص واحد `APEX_STRING.SPLIT('اسم;قيمة|...', '|')` بترتيب الفورم (ROWNUM)، لأن UNION لكل قيمة بيعدّي حد 3800 بايت لـ p_lov_source في الـ export (check_export). DELETE_LIST_ELEMENT بشرط = شرط WHERE في نفس الكويري. قيمة افتراضية بتتغير بشرط (WHEN-CREATE-RECORD) = Default من item (`defaults_item`) بيتحسب في init. فحص WHEN-CREATE-RECORD بعلامة مرة واحدة (زي P_VALIDATE) = item في الصفحة بيتعلّم قبل الفحص في process الصف الجديد.
- **بلوكات عرض تحت الجريد، ووظيفة الشاشة بإعداد (UI-LOV-019، STD-1.0.41، DEC-174، من DCLN2223):** البلوكات اللي مش داتابيز وبتتملا في WHEN-NEW-FORM-INSTANCE (إجماليات، مقاصة، مبلغ) = ريجون Display Only تحت الجريد (`foot`) والقيم من دالة في init، والحقل اللي SET_ITEM_PROPERTY VISIBLE FALSE بشرط = بيظهر بـ item علامة (ITEM_IS_NOT_NULL). بلوك بـ SET_BLOCK_PROPERTY QUERY_DATA_SOURCE_NAME (كويري ديناميكي) = نفس الكويري في Region Source بالبيان من الصفحة. وظيفة الشاشة اللي ADJ_FUNS بيفتحها بإعداد = زرار بشرط الإعداد في «وظائف الشاشة» فوق، وشغلها في الباكدج على السجل الحالي (لو كل السجلات بنفس المفتاح، من البيان).
- **زراير بلوك التحكم بعد الحقول (UI-BTN-002، STD-1.0.40، LL-131، طلب المالك):** الزرار اللي في بلوك التحكم فوق الجريد (زي «بحث» و«ربط») بييجي بعد الحقول في سطر لوحده تحتهم (Sequence أكبر من الحقول وNew Row)، مش قبلهم.
- **مسارات الخطأ زي الفورم (LL-130، STD-1.0.39، DEC-173، بقرار المالك):** دالة فورم بتخلص من غير RETURN في فرع (IF / ELSIF من غير ELSE، أو handler مالوش RETURN) = خطأ (ORA-06503)، مش قيمة افتراضية من عندي. الـ exception اللي مالوش handler بيروح لـ ON-ERROR **البلوك** لو موجود (مش NIB.ON_ERROR بتاع الفورم)، ورسالته بشكله (CG ON-ERROR لـ FRM-40735 = `FRM-<DBMS_ERROR_CODE>: <DBMS_ERROR_TEXT>`، و`FRM-0: ` لو الـ exception من كود الفورم مش من الداتابيز). WHEN-VALIDATE-ITEM الفاشل بيسيب القيمة مكتوبة (مش بيمسحها)، والحفظ بيرفضها (الباكدج بيعيد الفحص). لو الرسالة اللي هتطلع مالهاش معنى، اسأل المالك على نص.
- **حقل بيتنط عليه حسب السجل (UI-LOV-018، STD-1.0.38، DEC-172، من DCLN2225):** WHEN-NEW-ITEM-INSTANCE / KEY-NEXT-ITEM اللي بيرجّع المؤشر من الحقل حسب قيمة في السجل (زي SRCE_PORT_AMT لما ALWS_SRCE_PORT <> 1) = الحقل مالوش وصول = Read Only بشرط لكل صف (`readonly_row`، for each row) بدالة في الـ spec، وفي الصف الجديد الباكدج بيحفظ InitializeValue بتاعه (والتعديل بيسيب القيمة القديمة)، لأن الشرط لكل صف مش بيتحسب للصف الجديد. البند اللي بيتختار من LOV فورم (CALL_FORM) والـ WHEN-VALIDATE-ITEM بتاعه بيجيب الوصف = Shared LOV بالبارامترات (application items) وExecute Server-side Code بيرجّع البند والوصف والرسالة، والغلط بيمسح البند (FORM_TRIGGER_FAILURE). الحفظ بيعيد CGFK$LKP في الباكدج (PRE-INSERT) ومش بيعتمد على قيمة من الصفحة.
- **وظايف الشاشة المستقلة اللي بتفتح شاشة تانية (UI-LOV-017، STD-1.0.37، DEC-170، من DCLN2283):** وظايف الشاشة (ADJ_FUNS = SHIP_FUNS بموديول الوظيفة ونوع بيان الهيدر). الوظيفة اللي بتفتح شاشة بالبيان (TMPLT_MOD_CALL / FUN_MODULES) = لينك فوق (`links`) بـ apex_page.get_url لصفحتها المنبثقة (من غير plain، زي MSG_BUT) بيظهر لو الوظيفة مفتوحة. الوظيفة اللي بتشتغل على السجل الحالي (CALL_FORM بقيم الصف) = زرار في الصف رابطه محسوب في كويري الريجون. LOV مش داتابيز بيتملا من كيرسور وفيه دوال OUT (DISP_FIELDS) = دالة في init بترجّع الصفوف مفصولة بـ CHR (30) وAPEX_STRING.SPLIT في الكويري (مش دالة في الـ SQL، علشان ممكن تعمل DML).
- **Select List في الجريد أو الحقل من غير attribute_01 (LL-128، STD-1.0.37، بلاغ المالك):** attribute_01 في Select List = Page Action on Selection (NONE / SUBMIT / ...)، و'N' مش قيمة = ORA-06592 وقت عرض الريجون. الاختبار `test_select_list_no_bad_attribute_ll_128`.
- **List الفورم المقفولة وقيمتها الافتراضية (LL-129، STD-1.0.37، بلاغ المالك):** حقل List (CGSO$COMBO*) يفضل Select List بقيم الفورم حتى لو مقفول (_DO = Read Only)، مش نص للعرض، وInitializeValue = قيمة افتراضية ثابتة للعمود في الصف الجديد (`defaults`).
- **شاشة بحث بترجّع بيان لـ 2210، وباكدج مساعد، والإجراءات المحلية (UI-FUN-010، STD-1.0.28، DEC-160، من DCLN9606):** الشاشة اللي مالهاش بلوك جدول (حقل وزرار) = صفحة 2210NN من غير جريد (`no_grid` + `top.fields` / `buttons`)، والزرار اللي بيعمل EXIT_FORM = `close_req` (Close Dialog بعد process الطلب). الشاشة اللي بترجّع رقم بيان لـ 2210 (:GLOBAL.DUE_NBR ← WHEN-WINDOW-ACTIVATED) بتحطه في application item `P_VIEW_ISN`، وMOD_CALL_BACK في 2210 بيحطه في SEARCH_ISN وبيفضّي P0_PAGE_PK، فالبحث العادي بالرقم (DCLTN_ISN WHEN-VALIDATE-ITEM) بيفتحه بعد الـ Reload، ولو الرقم فاضي 2210 فاضل على نفس البيان. **الوظيفة اللي فرعها في EXEC_FUNS مالوش أثر** (CALL_FORM متعلّق) والشاشة جاية من FUN_MODULES = الـ template هو اللي بيفتحها. **باكدج معرّف جوه الفورم** (ProgramUnit PACKAGE زي CHECK_EXMTN) بيتنقل من الفورم نفسه as-is **جوه باكدج الشاشة** كوحدات private (والدوال اللي في spec الفورم وبتتنادى قبل تعريفها = forward declaration)، **مش باكدج جديد ولا نسخة داتابيز** مالهاش مصدر (المالك: «لو هوا هوا ليه نعمل باكدج جديدة»). **إجراء معرّف جوه إجراء** (زي COMMIT_NOW جوه EXEC_FUNS) ما يتناداش من برّه (PLS-00201، LL-121).
- **علامة :GLOBAL راجعة من الشاشة لـ 2210 (UI-FUN-009، STD-1.0.27، DEC-159، من DCLN6020):** الشاشة اللي بتفتحها الوظيفة وبتحط :GLOBAL (زي UPD_ICC بعد «نعم» على سؤال الحفظ) والوظيفة بتكمّل عليها بعد CALL_FORM: الإجابة في حقل مخفي بالصفحة (ASK)، وبعد process «VIEW SAVED» (89) فيه process «VIEW FLAG» (91، `after_saved`) بيحط `P_VIEW_SAVED` بقيمة غير '1' (هنا 'U') وبتفضل ثابتة في الجلسة لحد القفل، وMOD_CALL_BACK بيكمّل الباقي (UI-FUN-006) لو القيمة دي، و«تم الانتهاء» لـ '1' وللقيمة الجديدة. السؤال اللي الحفظ بيكمل بعده في الحالتين = apex.message.confirm بيملا ASK وبيعمل SAVE (UI-ASK-003). حقل نص في بلوك التحكم فوق الجريد = `top.texts` (Textarea عرض الصف).
- **شاشة مستقلة بتفتحها وظيفة، وباكدج الفورم (UI-LOV-011، STD-1.0.26، DEC-157، من DCLN9540):** الوظيفة اللي بتفتح شاشة DCLN مستقلة (TMPLT_MOD_CALL / CALL_FORM بالبيان) = صفحة منبثقة 2210NN بنفس قواعد UI-LOV-010: البلوك بـ WHERE بالحرف، والأعمدة اللي بتتعدل = Native IG DML على الجدول بمفتاحه من المالك، وWHEN-VALIDATE-ITEM للصف (زي VALID_HIJ_DATE) في PRE-UPDATE بالباكدج، و«حذف» لو KEY-DELREC بيحذف. **فحص فتح الشاشة اللي بيعمل رسالة وEXIT_FORM** (WHEN-NEW-FORM-INSTANCE، زي MWANI CR-7777) بيتنقل لفرع الوظيفة في EXEC_FUNS قبل G_VIEW_FUN (ITEM_ALERT_STOP)، فالصفحة ما بتفتحش أصلًا. **الإضافة:** لو مفتاح الجدول مش Insert Allowed ومالوش قيمة في الفورم (يعني تريجر داتابيز أو مفيش إضافة فعلًا)، مفيش «إضافة» لحد ما المالك يأكد. **باكدج معرّف جوه الفورم** (ProgramUnit PACKAGE زي CHECK_EXMTN) مش موجود في الداتابيز: بيتنقل من الفورم جوه باكدج الشاشة (UI-FUN-010)، مش نسخة داتابيز ولا باكدج جديد، وإلا PLS-00201 (`test_no_form_local_packages_pls_00201`). **الحقل اللي بيتعدل = Enabled فعلًا، مش Insert / Update Allowed بس (LL-124، DEC-162، من DCLN9530):** الـ Enabled اللي مش مكتوب في الـ item بيتورث من الـ Property Class في `CIC_OLB` (`CGSO$CHAR_ARB_DO` و`CGSO$HDATE_ARB_DO` = Enabled false)، والحقل المقفول ما بيتكتبش فيه حتى لو Insert / Update Allowed = true، إلا لو كود بيعمله SET_ITEM_PROPERTY ENABLED. فالعمود ده للعرض، ولو كل الحقول كده الجريد للعرض (من غير Native DML)، و«حذف» بيفضل لو KEY-DELREC بيحذف.
- **شاشة بالـ template فيها بلوك تحكم وجريد (UI-LOV-010، STD-1.0.25، DEC-156، من SLCT_VHCL_MNUL001):** الشاشة اللي الوظيفة بتفتحها بـ CALL_FORM وهي مبنية على الـ template العام (TOOLBAR / FUN_BUT / EDI_MSG) بتتنقل من **الشغل الفعلي بس**: حقول وزراير بلوك التحكم فوق الجريد (`top`: Checkbox بقيمة 1 وRead Only بشرط PL/SQL، وزرار Submit بطلبه)، وطلبات الزراير مع «حفظ» الجريد (`requests2`)، والعمود اللي البلوك بيقفله بشرط (SET_BLOCK_PROPERTY UPDATE_ALLOWED / Enabled false) = `readonly` بتعبير PL/SQL. زراير الـ template (ENTER / EXECUTE / CLEAR_ALL / HELP ...) ما بتتنقلش، و**«حذف [F6]» بيتنقل لو KEY-DELREC فيه كود حذف** (السؤال وDelete_record وCOMMIT ← زرار في الصف، DEC-134، تأكيد المالك). ولو مفتاح الجدول مش في الملفات، المالك بيبعته (UI-FUN-005).
- **الشاشة بشكل الفورم (DEC-134):** لو الفورم فيه زراير جوه كل صف (زي «حفظ» و«حذف» في `LOV_FRGN_CERT`)، الجريد بيبقى فيه نفس الزراير في الصف (عمود HTML، `row_html` / `row_btns`) وكل زرار بيبعت طلب بقيم الصف ده بس (`requests`)، مش حقول فوق ولا «حفظ» واحد. الصف الجديد بيتضاف من الجريد (`insert`)، والحقل اللي `UpdateAllowed = false` بيتكتب في الصف الجديد بس (`insert_only`)، والتاريخ الهجري عمود Text Field بـ `hijri-date-default` (`hijri`)، وتحقق العمود Execute Server-side Code (`col_wvi`). مفيش «حفظ» عام لو «موافق» مستخبي في الفورم.
- **ماستر وديتيل والديتيل بيتعدّل (DEC-136):** «موافق» في الفورم بيشتغل على السجل الحالي في الماستر (زي `:SMPL_GROUP.GRP_CODE`)، فالصف المختار في الماستر بيتحفظ في item (`master_item`، حدث Selection Change) والـ `row_proc` بتاع الديتيل بياخد صفوف المجموعة دي بس. فحص الـ Checkbox بيتعمل في الباكدج (`col_wvi`)، واللفة على صفوف البلوك (زي حد 6 بنود) JS بعده (`wvi_js`). القيم بتتجمع بفاصل `CHR (30)` / `CHR (31)` (LL-101). لو الفورم ما بيقفلش بعد «موافق» (exit_form متعلّق) الصفحة بتتعرض تاني برسالتها.
- **`RAISE FORM_TRIGGER_FAILURE` جوه `BEGIN ... EXCEPTION WHEN OTHERS THEN NULL`** ما بيوقفش الفورم: الرسالة بتظهر والشغل بيكمل، فبتتنقل كده (رسالة متجمعة من غير `ERR`).
- **حقول المراجعة (DEC-139، قرار المالك):** `:PARAMETER.CGU$USER` (اللي الفورم بيملاه من `SELECT USER FROM DUAL`) في `CREATED_BY` / `MODIFIED_BY` = **المستخدم اللي داخل** (`I_P_USER_ID` ← `:SSO_APP_USER`)، مش `USER`، لأن `USER` في APEX بيرجّع سكيما الأبلكيشن. و`CGU$SYSDATE` = `SYSDATE`.
- **الفحص:** `check_export` و`check_pkg_calls` على **كل صفحات 351** (من `page_00000`)، مش ملف صفحة 2210 بس، لأنه ما فيهوش الصفحات المنبثقة (LL-107، `test_all_pages_checked_ll_107`).
- **وظيفة بتفتح شاشة غير حسب شرط** (زي نوع المنفذ في CD_02750): الباكدج بيرجّع مفتاح صفحة (`CD_02750` / `CD_02750_AIR`)، والصفحة التانية بـ `key` في `VIEWS` (قاموس `KEYS`)، والوظيفة نفسها في `funs` بتاعة صفحة واحدة بس. الشرط اللي مش بيفتح أي شاشة = الوظيفة مالهاش أثر زي الفورم.

### 28-ز. الوظايف اللي مش هتتنقل دلوقتي

- الوظيفة اللي بتفتح شاشة في أبلكيشن تاني، أو شاشة DCLN لسه مؤجلة (DEC-072)، أو غرضها الأساسي الطباعة (التقارير آخر خطوة)، أو مالهاش كود في الفورم، **بتتسجل في شيت «المؤجل والباقي» بسببها** (`REASONS`)، ومش بتتنقل نص نقلة.
- لو الوظيفة فيها منطق + طباعة، المنطق والحفظ بيتنقلوا زي الفورم، ونداء التقرير بيتكتب كتعليق ومذكور في القرار وملف الاختبار (زي CD_00450).

### 28-ح. تقارير الوظايف (DEC-123 لحد DEC-128)

- **تسليم التقارير للبيئات (STD-1.0.15، DEC-143، LL-111):** أي باكدج فيه لينك ARD (شاشة VCRD / DCLN / WVR) بيتسلّم لأي بيئة من `04_Database/Environments/<ENV>/` بس، مش من `04_Database/Packages` (افتراضيه PPLAND). بعد أي تعديل في باكدج فيه تقرير: `python -I -X utf8 tools/apex/split_ard_envs.py --all` وبعده `python -I -X utf8 tools/apex/check_ard_envs.py` لازم `0 problem(s)`. ممنوع لينك ARD أو DsName ثابت في الكود من غير ما يعدي على جدول البيئات (RPT-ENV-001). ومع رسالة التسليم اذكر اسم الملف بفولدر البيئة.

- **الطريقة:** زي VCRD: الباكدج بيرجّع الوظيفة (`G_REP_FUN`) ومعاملاتها (`G_REP_PARAMS = '&P_X=قيمة...'`) بنفس ترتيب `Add_Parameter` في الفورم، و`FUN_REPORT_URLS` بيضيف معاملات `EXECUTE_FUNCTION` (الجلسة والجمرك و`SC_PORT_SETTING` و`P_SYS_ID` / `P_REP_NO` / `P_REPORT_NO`) ويرجّع لينك الـ RDF ولينك ARD لو التقرير ليه باكدج ARD. الصفحة بتفتح كل لينك في نافذة.
- **التقرير بيطلع لو الوظيفة خلصت من غير وقف** (`TERMINATE_FUN` / `Destroy_Parameter_List` = مفيش تقرير). الوظيفة اللي تقريرها ثابت بتدخل `REPORT_FUNS_AUTO` (نفس القايمة في الباكدج والمولّد)، والوظيفة اللي فرعها بيحدد التقرير بتحط `G_REP_FUN` بنفسها.
- **التقرير بيتعرض دايمًا** في نافذة حتى لو الفورم بيبعته للطابعة (`DESTYPE=PRINTER` / `REP_PRNT_FLG = 1`) (DEC-124).
- **أكتر من تشغيل في الوظيفة** (زي النسخة التانية `P_COPY = 2`، أو محضر الحجز ومحضر التسليم): كل تشغيل مفصول بـ `C_RUN_SEP` = `CHR (30)`، **مش `CHR (10)`** لأن قيمة زي `P_BANK_TXT` فيها سطر جديد. والقيمة اللي فيها سطر جديد بتتكتب `%0A` / `%0D` في لينك الـ RDF علشان الصفحة بتقسم اللينكات سطر سطر. ما تحطش فاصل في الأول لو التشغيل الأول فاضي.
- **تقرير مباشر من program unit** (`REP.Run_Product` / تقرير مش موديول الوظيفة، زي `PRINT_PETROLEUM_DCLTN` و`PRINT_RET_BILL`): التشغيل `'&P$FILE=<الملف>&P$SYS=<رقم النظام>&P_X=...'` ومعاملاته بس. **رقم النظام** في `GET_SC_PORT_REPORT_URL` بيختلف حسب التقرير: اسأل المالك لكل تقرير جديد (DCLN = 21، تقارير الحجز والتسليم RTLFT = 33).
- **سؤال «نعم / لا» في الوظيفة والإجابتين ليهم أثر** (زي «إنهاء الاستقبال؟» قبل الطباعة) = حوار اختيار (28-د)، مش آلية «لا» بتعيد الطلب ولا JS زيادة.
- **ARD:** بيتعمل للتقرير اللي الـ XML بتاعه موجود (`01_Forms_Source/Reports/DCLN_XML`)؛ التقرير اللي الـ XML بتاعه ناقص بيفضل RDF بس ومكتوب في ملف التقارير.
- **أعمدة الـ RDF (DEC-131):** الـ RDF بيغيّر اسم العمود المتكرر بين الكويريز (DOC_INS_NBR ← DOC_INS_NBR1)، والاسم الجديد مش في الـ SQL. استخدم الاسم اللي في الكويري، وعمود متكرر في نفس الـ select من غير alias لازم ياخد alias (PLS-00402 في FOR loop)، والـ formula اللي بتاخد formula تانية بتتنادى بيها مش بعمود. **قبل التسليم:** `python -I -X utf8 tools/reports/check_ard_cols.py <التقرير>` لازم «missing []».
- **Compile باكدج ARD (RPT-ARD-002، DEC-132، LL-106):** الكود اللي جاي من الـ RDF بيتصلح في المولّد (`ard_ref.py`: `db_names` و`rdf_units`) مش في الباكدج بالإيد، علشان إعادة التوليد ما ترجّعش الغلط:
  - دوال سكيما التقارير القديمة مش ظاهرة لـ `LIB_APX_USR`: `TO_GREG_F (d)` ← `HIJDATE_DB.TO_GREG (d)`، و`TO_HIJ (d)` ← `HIJDATE_DB.TO_HIJRI (d)` (`OLD_FNS`). أي دالة جديدة من النوع ده تتضاف للقايمة دي بعد ما يتأكد بديلها.
  - `HIJDATE.` ← `HIJDATE_DB.`، و`HIJDATE_DB.TO_GREG` في الداتابيز دي **دالة بباراميتر واحد**: `TO_GREG (d, out[, msg]);` ← `out := HIJDATE_DB.TO_GREG (d);` (PLS-00306).
  - أي program unit في الـ RDF بتناديه formula (زي `V_DUTY` و`CHK_TARIF_INST_GROUP`) بيتنقل بالحرف من الـ RDF بتاع نفس التقرير (النسخ بتختلف من تقرير للتاني)، بباراميتراته الأصلية وبعدها `P_<عمود>` لكل `:عمود` جواه، والـ formula اللي بتناديه بتاخد نفس الأعمدة وتبعتها (PLS-00201).
  - الـ program unit ممكن يبدأ بنسخة قديمة معلّقة (`/*function X ... */` قبل الهيدر الحقيقي، زي `cf_d_rateformula` في DCLN3590): اسم الدالة من الهيدر اللي برّه الكومنت، والنسخة القديمة بتتشال (PLS-00103 عند «*»).
  - اسم العمود في الـ RDF (زي `CNTNR_TYPE_CD3`) غير اسمه في الكويري: الـ select اللي حوالين الكويري بياخد alias (ORA-00904).
  - `check_ard_cols.py` بيمسك كل ده (`STRAY_COMMENT_CLOSE` / `UNCLOSED_COMMENT` / `OLD_SCHEMA_FN` / `HIJDATE_NOT_DB` / `TO_GREG_2_ARGS` / `RDF_UNIT_NOT_IN_PKG`)، والاختبار `test_ard_rdf_units.py`.
- **الـ lexical في الـ RDF (&P_X):** بيتنفّذ SQL ديناميكي بنفس النص، والقيمة اللي جاية من الـ URL بتتقبل بس لو بالشكل اللي الشاشة بتبنيه (REGEXP_LIKE)، وإلا بتتجاهل.
- كل وظيفة تقرير بتتسجل في `DCLN2210_REPORTS.xlsx` (`tools/project/dcln2210_reports_xlsx.py`) بالقرار والمعاملات واللي بيحصل.

## Checklist لكل شاشة

- [ ] ريجونات الفورم والتابات: الملاحظات 12، و«الكود - الاسم» 4، والباقي 2، و`cg-flow6`، والملاحظات في الآخر، وcSize على قد العرض، والحقل بيملا خانته (CSS القسم 28)، واتشاف الـ HTML (ستاندرد 28)
- [ ] «الكود - الاسم» حقل واحد وقت العرض، وحقلين وقت الإدخال (28-أ)
- [ ] ريجون الوظائف: بحث، و`FUN_NOT_CONVERTED`، وفتح التاب والمؤشر بعد `apexreadyend` و`load` (28-ب)
- [ ] وظايف فتح الحقول: التغييرات اللي بتتحفظ مع البلوك في `EDIT_SAVE`، والمطلوب برسالة 78، و`<CD>_R` للحقل الشرط (28-ج)
- [ ] الأسئلة جوه الوظيفة: الرسايل في نص السؤال، وCOMMIT قبل الوقف + SAVEPOINT، و«نعم / لا» بأثرين = حوار اختيار (28-د)
- [ ] نداءات الداتابيز متشيّكة على جدول البدايل وPACKAGES_ALL، وPLS-00302 = نداء dynamic (28-هـ)
- [ ] الباكدج والأبلكيشن متسلمين مع بعض بالترتيب، والوظايف المؤجلة في شيت المؤجل بسببها (28-و، 28-ز)
- [ ] كل PRE/POST trigger اتحول process بالاسم والشرط الصح
- [ ] PRE/POST INSERT / UPDATE / DELETE الستة موجودين في كل بلوك (ماستر و grid) حتى لو فاضيين (ستاندرد 1)
- [ ] جدول مراجعة الـ triggers في الملخص: كل trigger بكود في الـ XML ليه مكان أو سبب (ستاندرد 1)
- [ ] `WHEN-WINDOW-ACTIVATED` و `WHEN-TIMER-EXPIRED` و `WHEN-NEW-ITEM-INSTANCE` بتاع البلوك اتحولوا لو فيهم كود (ستاندرد 1)
- [ ] مفيش Ajax Callback ولا `apex.server.process`، غير Native `ON_DEMAND` لبروتوكول سؤال التأكيد وقت الحفظ (ستاندرد 1، الملحق)
- [ ] DML جاهز بس، مفيش INSERT/UPDATE/DELETE يدوي
- [ ] البيزنس زي ما هو، وأي اقتراح في الملخص بس
- [ ] كل Required و validation على الـ item أو العمود بتاعه
- [ ] كل WHEN-VALIDATE-ITEM ليه DA بـ FOS
- [ ] POST-QUERY في مكانه، والأعمدة Query Only
- [ ] Form فوق، والـ IGs في Tabs Container، ومربوطة على `P0_PAGE_PK`
- [ ] زرار Save بتاع الـ IG متشال
- [ ] أعمدة الـ IG عرضها أوتوماتيك على قد محتواها (`grid-status.js`)، مفيش عرض ثابت بالإيد
- [ ] أيقونة جوه كل حقل حسب معناه أو نوعه (Post Text `cg-ic`)، والكاليندر الهجري بيفتح جوه الـ IG
- [ ] الفورم كارت واحد، 4 items في السطر من غير كروت أقسام، والملاحظات آخر سطر، والأيقونات حسب المعنى
- [ ] الهيدر فيه عدادات `cg-kpis` بتختفي في الإضافة
- [ ] الـ RDS عليه `cg-rds` (شكل segmented)، والـ IG ما اتغيرش فيه أي إعداد ولا أكشن، الشكل من الثيم بس
- [ ] items القيمتين Switch، وكل الـ lists Popup LOV
- [ ] الحقول المستخبية ما بتسيبش فراغ (flex)، والتاب المستخبي بيختفي من الشريط، والـ Tabs Container بيستخبى لو مفيش تاب ظاهر (ستاندرد 19-ب)
- [ ] مفيش زرار قايمة جنب حقل: الحقل Popup LOV، وملء ما بعد الاختيار (`:GLOBAL`) قبل WHEN-VALIDATE-ITEM (ستاندرد 10)
- [ ] مفيش حقل اسم جنب لستة (اللستة بتعرض «الرقم - الاسم»)، و `HAS_` والأوصاف المركبة فاضلين (ستاندرد 10)
- [ ] الـ processes والـ DA بتنادي الباكدج ، query الريجون على الصفحة ، والجلوبال application item بنفس اسم الـ XML (ستاندرد 19-ز)
- [ ] الكومنتات بيزنس ومختصرة ، مفيش كود متعلّق عليه ، `cleancmt.py` و `app_cleancmt.py` اشتغلوا (ستاندرد 19-د)
- [ ] مفيش `v('ITEM')` في الباكدج (ستاندرد 19-هـ)، وأي item بيتقري في كود AJAX موجود في Items to Submit (ستاندرد 19-و)
- [ ] الخطأ الداتابيز المش متوقع بيظهر ومعاه `[<PKG> line N]` (ستاندرد 19)
- [ ] قايمة الـ Popup LOV في الفورم والـ Grid 800×400 من الثيم (السيلكتور بيغطي الـ Grid بـ `:has(.a-PopupLOV-results)`)، والـ Display Only سطر واحد بـ ... (ستاندرد 8 و 10)
- [ ] كل Shared LOV متعدد الأعمدة كل أعمدة الـ query فيه متعرفة (والـ Return مخفي)، و `p_lov` بتاع الـ item = نفس query الـ LOV (ستاندرد 10)
- [ ] الهيدر والألوان من الـ Theme Style ZATCA Forms
- [ ] الألوان وشكل الـ items والأزرار والكروت والجريد زي الأبلكيشن الاستاندرد (ستاندرد 22)
- [ ] Responsive على 3 مقاسات
- [ ] مفيش أزرار على الشاشة، كله من Page 0
- [ ] Page Name من اسم الـ XML، والـ Title `&SYS_ANAME.`
- [ ] الـ `PORT_CD` اللي على الشاشة Popup LOV على `SD_PORTS` (`PORT_CD || '-' || PORT_NAME`)، مقفول دايماً، ومفيش item لاسم المنفذ (ستاندرد 7)
- [ ] شاشة البحث (+01) Modal 1800×800 بحقل بحث واحد، و `Warn on Unsaved Changes = No` (`p_warn_on_unsaved_changes => 'N'`)، وتولبار APEX فيه البحث (`SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET`)
- [ ] التنقل بالـ Redirect بس
- [ ] رسالة الحفظ بتختفي بعد 3 ثواني
- [ ] أسماء الـ functions والـ procedures والـ variables 30 حرف بالكتير، بالاختصارات الثابتة
- [ ] ديتيل واحد: IG بـ Template `Standard` وعنوانه ظاهر، من غير Region Display Selector
- [ ] رقم نسخة ملفات الثيم (`p_files_version` لـ Theme 42) اتغير في الـ export، ومفيش `forms-apex.css` في الأبلكيشن
- [ ] زرار اليوزر فوق فيه اسم المستخدم (`SET V_USR_NAME`) وشكله شفاف على الهيدر
- [ ] زرار «رجوع» في Page 0 (Sequence 70) ظاهر في كل الشاشات (ستاندرد 13)
- [ ] IDs الثيم والـ templates من `f202604.sql`، والـ export على ENV الأبلكيشن الأساسي (ستاندرد 22، DEC-013)
- [ ] اختبارات القبول بتاعة سؤال التأكيد وقت الحفظ اتعملت لو الشاشة فيها `CONFIRM` (الملحق)
- [ ] Process `P0_PAGE_PK CHECK` أول process في Before Header، بيفضّي `P0_PAGE_PK` لو مش PK لسجل في جدول الشاشة
- [ ] الشاشة بتفتح فاضية أول ما تدخلها من المنيو أو من شاشة تانية، وبترجع بالسجل من شاشة البحث بتاعتها (Application Process `SCREEN ENTRY RESET`، ستاندرد 14-أ)، ومفيش items في الـ URL غير `P0_PAGE_PK` و `P<page>_MODULE_ID`
- [ ] مفيش `DECODE` / `NVL2` / `LNNVL` برا `SELECT`، ولا `(select ...)` أو `exists (...)` جوه expression، في الباكدج أو كود الصفحة (`PLS-00204` / `PLS-00103`)
- [ ] الـ Validations والـ DAs سطر واحد بينادي الباكدج
- [ ] مفيش أي لودر ولا spinner في الأبلكيشن، ومفيش JS بيمسك `ajaxError` ويطلع رسالة من عنده (ستاندرد 23)
- [ ] فتح أي ليستة ما بيظهرش لودر ولا spinner
- [ ] الـ CSS الناتج مفيهوش `html html`، وكل الأزرار ملونة (مفيش أبيض)، وكل زرار فيه أيقونة واحدة
- [ ] الخط 12px (مفيش أقل من كده)، وعناوين الكروت 13px، وعنوان الهيدر 14px، والكلام في الهيدر مش متقص
- [ ] السويتشات كلها جنب بعض في سطر واحد
- [ ] أي where على PORT_CD بتاخد `P_CURR_PORT_CD`
- [ ] الـ items اللي مش هتتعدل رمادي بإطار متقطع، واللي هيتكتب فيها أبيض
- [ ] مفيش Read Only بتاع APEX على Switch، والقفل بـ DA وكلاس `cg-sw-ro`
- [ ] ريجون الأزرار أول ريجون فوق (Sequence 1 على Page 0)، كارت أبيض `cg-actions`، والأزرار بكلاسات `cg-b-*` وأيقوناتها حسب ستاندرد 13
- [ ] زرار البحث ظاهر دايماً وبيفتح الـ Modal بـ `apex.navigation.dialog` على `P0_SEARCH_URL`
- [ ] أي item قيمته بتيجي لوحده مقفول ومش Required
- [ ] أي رقم أوتوماتيك: الفورم في PRE-INSERT بـ OUT parameter، والـ grid في process لوحدها `<REGION> <COLUMN>` على `:APEX$ROW_STATUS = 'C'` من غير زرار، و `IF :COL IS NULL THEN :COL := 1`
- [ ] القوايم بترجع الـ ID بس، ومفيش DA بيرجع في item أو عمود تاني
- [ ] كل الـ items Unrestricted، واللي بتتملا من DA مقفولة بـ `readonly` مش Read Only
- [ ] ريجون الوظائف `FUNCS` Classic Report بـ Badge List stacked (Inline Dialog Medium `600x400`، سطر رفيع لكل وظيفة، أيقونة جنب الاسم، `FUNCS_CSS` في Inline CSS الصفحة) على query الوظايف (الشاشة و `P<page>_MODULE_ID` والصلاحيات و `<PKG>.ADJ_FUNS` ووجود السجل)، والـ Link بيعمل `apex.event.trigger(document,'#EVENT#')`
- [ ] الباكدج فيه `V_SYS_OS_FILE_NAME` و `ENABLE_FUN` / `DISABLE_FUN` / `ENABLE_ALL_FUNS` زي ما هم، و `ADJ_FUNS` مكتوب as-is بيهم (ستاندرد 21)
- [ ] كل program unit بيناديه `EXEC_FUNS` (والـ units اللي هو بيناديها) متحول بنفس الاسم والكود، من غير دمج أو اختصار، و `USR_CONFIRM` بـ `CONFIRM:` و `P<page>_F_ANSWER`
- [ ] الـ Switch بترتيب attributes بتاع 21.2 (`CUSTOM`)
- [ ] مفيش Computations ولا Processes على Page 0
- [ ] أعمدة الـ FK في كل IG بتتملا في Process `MASTER KEYS`
- [ ] أي ملف باكدجات بيتسلم (`PACKAGES_ALL.sql` وملف باكدجات التقارير) أوله `SET DEFINE OFF` عشان الـ `&` في الكود
- [ ] أعمدة كل IG جاية بعد ريجونه على طول في الـ export، من غير ريجون في النص (`igorder.py` = 0) (ستاندرد 7)
- [ ] كل region column في الـ IG (ومنهم `APEX$ROW_ACTION` و `APEX$ROW_SELECTOR`) ليه ig_report_column (ستاندرد 7)
- [ ] Query الـ IG أعمدة الجدول بس، والمحسوب أعمدة `SQL Expression`
- [ ] كل الـ Hidden items والأعمدة (ومنها الـ PK) `Value Protected = No`
- [ ] الجمرك LOV واحدة على `PORT_CD` (الاسم - الرمز) وأول item في الفورم، وبعده باقي الـ PK
- [ ] process الرقم الأوتوماتيك في الـ grid قبل PRE-INSERT لو PRE-INSERT بيستخدمه (ستاندرد 1)
- [ ] `ON-DELETE` الحذف المنطقي في الـ grid process بشرط `D`، والحفظ بشرط `C,U`، والحذف المنطقي في الماستر بـ `KEY-DELREC` وتغيير الـ Request لـ `SAVE` (ستاندرد 2)
- [ ] الـ IG validation بيرجع NULL لو القيمة ما اتغيرتش عن المحفوظة بالـ ROWID (ستاندرد 4)
- [ ] `POST-CHANGE` اللي بيحسب قيمة بتتحفظ اتنقل لـ PRE-UPDATE بمقارنة القيم المحفوظة (ستاندرد 5)
- [ ] شاشة التقرير: `P<page>_REPORT`، وزرار «طباعة» بس في Page 0 («عرض» مستخبي، Downloads DEC-018)، و `CHECK_VAL` / `PRINT_CHECK_VAL` بينادوا `PRINT_<FORM>` اللي بترجع `GET_SC_PORT_REPORT_URL` من غير `V()` (ستاندرد 13-ب)
- [ ] مفيش قيمة في الـ export متغلفة مرتين (`=>'unistr(''` أو `=>'''`)، وإلا النص العربي بيظهر أكواد `\0627...` على الشاشة والـ JS بيبقى نص مش كود
- [ ] مفيش أي لينك خارجي (CDN / Google Fonts / `http`)، الصور من `#APP_FILES#`
- [ ] الصفحة CSS Classes = `zf`، والـ Theme Style الحالي ZATCA Forms، ومفيش ملف CSS/JS للشاشة ولا Inline CSS
- [ ] أعمدة الـ IG اللي بتتملا في PRE-INSERT/UPDATE مقفولة بشرط `:REQUEST is null` مش `Always` (ستاندرد 7)
- [ ] Process حفظ الـ IG على `Table / View` باسم الجدول، والـ PK بتاع الـ IG هو `ROWID` (مش Region Source)
- [ ] الـ WHERE بتاع الديتيل = `JoinCondition` الـ Relation في الـ XML على items الماستر (IG تحت IG: `Master Region` + `Master Column`)، والكود اللي بيدور على صف ديتيل بأعمدة الـ Relation والـ PK مش `ROWID` (ستاندرد 7)
- [ ] Link صف البحث Page redirect بـ `P0_PAGE_PK` و `target="_top"`، من غير JavaScript
- [ ] هيدر واحد بس في الشاشة
- [ ] أي تاريخ هجري Text Field بكلاس `hijri-date-default` و `YYYY-MM-MI`، والـ Validation بـ `HIJDATE_DB.VALID_HIJ_DATE` (Error Text)، ومفيش `HIJDATE.` في الكود خالص
- [ ] كلاس `hijri-date-default` على الـ input (`p_tag_css_classes` للـ item، `p_item_css_classes` لعمود الـ IG)، والكاليندر الهجري بيفتح
- [ ] كل item تاريخ اتحدد نوعه من الـ Format Mask في الفورم: `MI-MM-RRRR` هجري، `DD-MM-RRRR` ميلادي
- [ ] كل `SELECT ... INTO` (غير التجميعي و `DUAL`) في الباكدج وكود الصفحة متغطي بـ `WHEN NO_DATA_FOUND` برسالة عربي، ومفيش `ORA-01403` خام (ستاندرد 19)
- [ ] الـ items اللي الحفظ معتمد عليها ليها Validation على `CREATE` برسالة الفورم، وفحوص الـ NULL قبل أي SELECT بيستخدمها
- [ ] التاريخ الميلادي Date Picker عادي (`NATIVE_DATE_PICKER_JET`) بـ `DD-MM-YYYY`
- [ ] الباكدج على `LIB_APX_USR` + Public Synonym + Grant
- [ ] رسايل الـ DA بـ FOS
- [ ] ريجون `الوظائف` (Inline Dialog، Static ID `FUNCS`، Classic Report) في الصفحة، وزرار الوظائف على Page 0 (Sequence 60) بيفتحه بـ `apex.theme.openRegion('FUNCS')`، وكل وظيفة Event أو Redirect لصفحتها (بـ `P<page>_MODULE_ID` لو موجود)
- [ ] `ADJ_FUNS` و `EXEC_FUNS` اتقروا: كل وظيفة (كودها `FUN.SYS_OS_FILE_NAME`) في `EXEC_FUNS` ليها Custom DA بنفس الكود على `document`، والمتاح من `<PKG>.ADJ_FUNS` (مفصول بـ `,`) بيتنادى من الـ process `ADJ_FUNS` في Page 0 لحظة فتح القايمة، ومفيش item `P<page>_ADJ_FUNS` (ستاندرد 21، UI-FUN-014)
- [ ] الباكدج فيه `ADJ_FUNS` و `EXEC_FUNS` functions دايماً: `ADJ_FUNS` الفاضية بترجع `ENABLE_ALL_FUNS` و `EXEC_FUNS` الفاضية بترجع NULL (ستاندرد 21)
- [ ] لو `ADJ_FUNS` بيتنادى لكل صف ديتيل: DA `ITEM SELECTED` على Selection Change بتاع الـ IG بيملا page items الصف اللي `ADJ_FUNS` بتقراها، من غير FOS ولا refresh (ستاندرد 21، UI-FUN-014)
- [ ] الوظيفة اللي محتاجة إدخال: نافذة `FUNIN` و `EXEC_FUNS(code, step)`، والحفظ record ← PRE-UPDATE ← UPDATE في الباكدج من غير COMMIT (ستاندرد 2 و 21)
- [ ] بلوك من غير إضافة / حذف: `P<page>_NO_INSERT` / `P<page>_NO_DELETE` في الصفحة، فزرار «حفظ» / «حذف» في Page 0 مش بيظهر (ستاندرد 13)
- [ ] مفيش parameter مش CLOB في الـ export أكبر من 4000 byte (`p_list_query` وشروط `Exists` وكود الـ DA) (ستاندرد 21)
- [ ] الباكدج بيبدأ بهيدر النسخة (`V_PKG_VERSION` ... `V_INFO`)، و `PKG_VERSION` أول subprogram في الـ body بعد المتغيرات الـ global، والنسخة والتاريخ متحدثين (ستاندرد 19)
- [ ] الشاشة اللي PK بتاعها ROWID: `P0_PAGE_PK` = الـ ROWID بعد `translate(..., '+/', '-_')`، وبيرجع بـ `translate(:P0_PAGE_PK, '-_', '+/')`
- [ ] أعمدة الـ IG من نوع DATE (حتى المخفية) عليها Format Mask = `YYYY-MM-MI`
- [ ] رسايل `STR.DISPALERT(..., 'INFORMATION')` بتتجمع في الباكدج وبتظهر بعد الحفظ (`INFO_SAVE` / `INFO_LOAD`)
- [ ] مفيش `RAISE FORM_TRIGGER_FAILURE` ولا `CGTE$` ولا `WIN_API_UTILITY` في كود الباكدج، و `HIJDATE_DB.VALID_HIJ_DATE` بـ `l_msg` (ستاندرد 19-ج)
- [ ] مفيش `FORMS_DDL` في الباكدج: `COMMIT;` ، والـ DML SQL عادي، والـ synonym DDL اتشال (ستاندرد 19-أ)
- [ ] التقرير المحوّل function `ARD_<REPORT>` في باكدج `LIB_APX_USR.<REPORT>_ARD` بهيكل `ARD_14699`، والبيزنس زي الـ RDF، ونسخة واحدة بس (ستاندرد 13-ج)
- [ ] كل سؤال للمستخدم بـ `APX_ASK` المشترك والغلاف بتاعه، ومفيش `ASK` أو ثوابت alert أو JS سؤال متكرر في باكدج أو صفحة الشاشة (STD-1.0.3)
- [ ] الشاشة الكبيرة: Form region بالـ PK بتاع الجدول، وكل trigger process أو DA سطر واحد بـ OUT parameters، من غير Ajax Callback عام ولا `SET_SESSION_STATE` (ستاندرد 19-ب)
- [ ] List بقيمتين عمودها ممكن يبقى فاضي من غير Initial Value فضلت Popup LOV (ستاندرد 9)

---

## ملحق إلزامي: تصحيحات WVR1010 وتوافق APEX 21.2 (من نسخة `From_FORMS_TO_APEX_STANDARDS`، 2026-10-27)

هذا الملحق يوثق أخطاء التحويل المكتشفة ويمنع تكرارها. القواعد أدناه تكمل الأقسام السابقة، واتظبطت عشان ما تتعارضش معاها (DEC-005). التنفيذ المحلي لا يثبت نجاح التجميع أو الاستيراد على Oracle.

### الوظائف والباكدج — القسم 21

- ممنوع اختصار `ENABLE_FUN` و`DISABLE_FUN` و`ENABLE_ALL_FUNS`: تنسخ أجسامها من القسم 21، بما فيها جداول FUN/SCREN/SOF وشروط الربط. `DISABLE_FUN` تستخدم REPLACE كما في المرجع.
- الموديول = `:SYSOBJ_ID` على طول (DEC-020، مفيش `GET_MODULE_ID`). `GET_PARAM` تقرأ SC_PORT_SETTING لنفس الموديول والجمرك، وتستخدم افتراضي XML عند NO_DATA_FOUND فقط.
- إذا كان ADJ_FUNS الأصلي NULL، يفرغ V_SYS_OS_FILE_NAME ثم يستدعي ENABLE_ALL_FUNS(I_P<page>_MODULE_ID) ويرجع القائمة. لا يرجع NULL مباشرة، ولا ينشئ item ADJ_FUNS في أي صفحة (UI-FUN-014).
- استعلام ريجون الوظائف يشمل صلاحيات المستخدم والجروبات ناقص المستبعد، الموديول الحالي، السجل المفتوح، وفلتر `apex_string.split(LIB_APX_USR.<PKG>.ADJ_FUNS, ',')`. أسماء الأعمدة الداخلية LABLE/URL/EVENT كما في القسم 21.
- Shared List اسمها Page Functions، ديناميكية لكل الصفحات حسب Page Name، وتستخدم في Exists لزر Page 0. لا تستبدل ريجون الشاشة بهذه القائمة.
- FUNCS ريجون Classic Report داخل Inline Dialog، seq 990، cg-funcs، بشكل Badge List stacked (القسم 21، CF-03)، 500 صف ومن دون pagination ظاهر.
- زر FUNCS في Page 0 ترتيبه **60** وفق القسم 21، وهذا يحسم أي ترتيب مختلف في القسم 13. DA اسمها FUNCS OPEN. لا تنشأ ريجون وظائف في Page 0.
- إذا EXEC_FUNS الأصلي NULL، يظل function يعيد NULL ولا تنشأ Custom DA وهمية. النقر يفتح الصفحة المحولة أو رسالة عدم التحويل وفق القسم 21. أما وجود فرع فعلي في EXEC_FUNS فيلزم نقله وربطه بحدثه، ولا يجوز استبداله Redirect عام.
- IDs الثيم والتيمبلت ونسخة التصدير تؤخذ من مرجع التطبيق الفعلي المحدد للمهمة، وليس من الأرقام التاريخية لمشروع آخر. المرجع المعتمد للمشروع f202604.sql، APEX 21.2.0، schema CUSTOMS (DEC-013؛ كان f202466_LAND_PROD_DGA.sql).

### Forms Alert ونتيجة المستخدم

- ALERT_BUTTON1/2/3 ثوابت Forms وليست أسماء متاحة في باكدج Oracle. تحول إلى الثوابت المشتركة APX_ASK.C_ALERT_BUTTON1/2/3 (STD-1.0.3)؛ تعريف الثابت وحده لا ينفذ التأكيد.
- ممنوع `ALERT_N(...CONFIRM...) RETURN 1` افتراضيًا. لا تعاد نتيجة نعم إلا بعد اختيار المستخدم. غياب الإجابة يوقف المسار بسؤال ويعاد التنفيذ بعد الإجابة.
- في WVR1010: نعم تفتح قائمة التعهدات الأخرى فعليًا، ولا تكتفي بإظهار flag. لا يتجاوز عرض القائمة فقط (نافذة السؤال مالهاش قفل من غير اختيار، STD-1.0.3)، ثم يكمل فرع المصدر؛ لا يلغي الحفظ كله. لو المصدر يميز زرًا ثالثًا أو إلغاءً مستقلًا، تستخدم نافذة بثلاث نتائج وتحفظ هذا التمييز.
- الإجابات تربط بسياق الجلسة والماستر والمستورد والبند والسؤال، وتلغى عند تغير السياق. يمنع استخدام نعم مخزنة لسؤال آخر. يجب إرسال الإجابات في Submit وAJAX.
- فحص ما قبل التأكيد أو Native Validation يكون داخل savepoint ويعمل rollback قبل إرجاع سؤال أو نتيجة. لا يحتفظ بزيادة WVR_ENTRY_NBR أو G_QRY_GWI_COUNT من الفحص. تنفيذ الآثار الفعلية يتم مرة واحدة في معالجة الحفظ بعد نجاح الفحوص، وضمن نفس معاملة Native DML.
- `APEX_UTIL.SET_SESSION_STATE` تستدعى بـ`p_commit=>FALSE` داخل هذه المسارات؛ القيمة الافتراضية TRUE قد تعمل commit مبكرًا وتكسر rollback. تراجع أيضًا الوحدات المستدعاة: أي COMMIT أو autonomous transaction أو أثر خارجي داخل الفحص يمنع اعتباره قابلًا للتراجع.
- يمكن استخدام Native ON_DEMAND كوسيلة نقل قصيرة لبروتوكول السؤال والرد، مع إبقاء البزنس في باكدج الشاشة وNative DML. العمليات العادية تبقى وفق FOS. التأكيد المتزامن في Forms يتحول إلى سؤال عميل ثم إعادة فحص من السيرفر؛ لا يوضع AJAX داخل Before Page Submit. زر الحفظ ينجز الفحص ثم ينادي apex.page.submit بنفس REQUEST.
- قبل قراءة IG model تنفذ grid.finishEditing وتنتظر Promise. تمنع النقرات المتكررة ويعاد الفحص إذا تغيرت الصفوف أثناء السؤال. فتح Popup LOV ينتظر إغلاق نافذتها الفعلية قبل استكمال الحفظ.
- اختبارات قبول إلزامية على السيرفر: نعم/لا، ومنع قفل السؤال من غير اختيار، ورفض إجابة غير صالحة، إغلاق القائمة دون اختيار، تكرار الضغط، تغير المستورد، عدة صفوف، فشل validation، وعدّاد المستورد يزيد مرة واحدة عند الحفظ الناجح ولا يزيد من preflight أو فشل الحفظ.

### سؤال المستخدم من الكود (`SHOW_ALERT` / `STR.DISPALERT`): الأنماط (STD-1.0.1)

> **تعديل معتمد من المالك (UI-ASK-001، DEC-035، 2026-11-03): سؤال التأكيد ما بيتحطش جوه باكدج الشاشة.** ده بيلغي غلاف `APX_ASK` جوه باكدج الشاشة اللي تحت لأي شاشة جديدة أو بتتعاد:
> - الوحدة اللي فيها السؤال بتفضل في الباكدج بالحرف لحد السؤال (الكويري والشروط زي الفورم)، والسؤال نفسه بيبقى `IO_P<page>_CONFIRM_MSG := <نص السؤال>`، ومنغير `ASK` ولا `START_CALL` ولا `SAVEPOINT` ولا `E_ASK` في باكدج الشاشة.
> - الكود اللي بعد السؤال بيبقى نقطة دخول تانية في الباكدج (من غير نداء السؤال).
> - الصفحة: الـ DA بتنادي وحدة السؤال بـ FOS وترجّع `P<page>_CONFIRM_MSG`، ولو فيه نص `apex.message.confirm`، و«نعم» بتعمل `apex.event.trigger(document, '<custom event>')` اللي بينادي نقطة الدخول التانية، و«لا» مفيش حاجة بتتنفذ (زي `RAISE FORM_TRIGGER_FAILURE` بعد `ALERT_BUTTON2`). لو مفيش نص، الحدث التاني بيتشغل على طول.
> - **`CALL_FORM` لقايمة والكود بعده بيستخدم اختيار المستخدم** (زي رقم البيان المكرر في POST-CHANGE): القايمة Shared LOV على الحقل (UI-LOV-002) والقيم التانية Additional Outputs. الكود بيدوّر بالقيمة اللي رجعت من القايمة، ولو المستخدم ما اختارش بيحط علامة `IO_P<page>_<ITEM>_PICK := 'Y'` ويكمل زي ما الفورم بيكمل لما فورم القايمة يتقفل من غير اختيار، والصفحة بتفتح القايمة (`$('#P<page>_<ITEM>_lov_btn').trigger('click')`)، وبعد الاختيار الـ trigger بيتعاد.
> - مثال: VCRD2020 (`CONFIRM_FULL_ERSALIA` ← `P2020_CONFIRM_MSG` ← `VCRD2020_APPROVE` ← `PRINT_CHECK_VAL`، و`DCLTN_PICK`).

السيرفر ما بيقدرش يوقف في نص الكود ويستنى المستخدم. القاعدة الواحدة لكل الحالات: **يتنفذ الكود ← يقف عند السؤال ويرجّع (rollback) ← المستخدم يجاوب ← يتعاد الكود من الأول بالإجابة.** البيزنس والـ `IF` بعد السؤال بيفضلوا زي الفورم حرفياً.

**في الداتابيز: باكدج واحد مشترك للأبلكيشن كله (STD-1.0.3)** في `LIB_APX_USR` وعليه public synonym، زي `GRP_MAINT`. ممنوع تكرار `ASK` أو الثوابت أو الـ exceptions في باكدج أي شاشة.

```sql
-- LIB_APX_USR.APX_ASK (Spec) + PUBLIC SYNONYM APX_ASK
C_ALERT_BUTTON1 / C_ALERT_BUTTON2 / C_ALERT_BUTTON3 CONSTANT NUMBER := 1 / 2 / 3;
E_ASK EXCEPTION;  E_ABORT EXCEPTION;
PROCEDURE START_CALL (P_ANSWERS VARCHAR2);   -- أول كل نقطة دخول
FUNCTION  ASK (P_MSG VARCHAR2, P_BTN1 VARCHAR2, P_BTN2 VARCHAR2 DEFAULT NULL, P_BTN3 VARCHAR2 DEFAULT NULL) RETURN NUMBER;
                                             -- بيرجع الإجابة المتخزنة، أو بيسجل السؤال ويرفع E_ASK
PROCEDURE UI_OPEN (P_PAGE VARCHAR2, P_ITEMS VARCHAR2 DEFAULT NULL, P_VALUES VARCHAR2 DEFAULT NULL);
                                             -- بيسجل URL الشاشة بـ APEX_PAGE.GET_URL
FUNCTION  ASK_RESULT RETURN VARCHAR2;        -- 'CONFIRM:' || JSON السؤال
FUNCTION  UI_RESULT  RETURN VARCHAR2;        -- 'UI:' || JSON فيه url، أو NULL
```

- الكود الكامل في `04_Database/Packages/Shared/APX_ASK.sql`، وبيتنشر مرة واحدة قبل أي شاشة. أي تعديل فيه بيبقى تعديل في الستاندرد.
- الحالة (`G_ANSWERS` و`G_ASK` و`G_UI`) مش بتتشارك بين المستخدمين، لأن متغيرات الباكدج خاصة بكل session، و`START_CALL` بتصفّرها أول كل طلب.

- `ASK` بيرجع رقم الزرار (1 / 2 / 3)، والأسماء = `ButtonLabel1/2/3` بتاعة الـ `Alert` في الـ XML بنفس النص (زي «نعم» / «لا» / «إلغاء»)، والرسالة = `SET_ALERT_PROPERTY(..., ALERT_MESSAGE_TEXT, ...)` أو نص الـ `DISPALERT`.
- كل نقطة دخول من الصفحة (الوظيفة، الـ DA، `SAVE_CHECK`، process الحفظ) في باكدج الشاشة بتعمل نفس الغلاف ده بالظبط، والـ savepoint بيفضل في باكدج الشاشة:

```sql
  APX_ASK.START_CALL(I_P<page>_F_ANSWER);
  SAVEPOINT S_ASK;
  ... كود الفورم زي ما هو ...
  RETURN APX_ASK.UI_RESULT;   -- NULL لو مفيش شاشة تتفتح
EXCEPTION
  WHEN APX_ASK.E_ASK   THEN ROLLBACK TO S_ASK; RETURN APX_ASK.ASK_RESULT;
  WHEN APX_ASK.E_ABORT THEN ROLLBACK TO S_ASK; RETURN 'ABORT';
```

**في الصفحة (مرة واحدة للأبلكيشن كله، على Page 0):**
- Inline Dialog واحد (Static ID `ASK_DLG`) فيه 3 أزرار، شكلها حسب UI-BTN-001.
- DA على Page 0 (Page Load) اسمها `APX_ASK INIT`، والكود بتاعها هو `05_APEX/Static_Files/JS/apx_ask_init.js` كما هو (جوه الـ DA مش Static File، ستاندرد 26). بتعرّف `window.apxAsk.handle(res, retry)`، ودي الوحيدة اللي بتقرا نتيجة السيرفر:
  - `'CONFIRM:{...}'` ← تكتب الرسالة وأسماء الأزرار في `ASK_DLG` وتخفي الزرار اللي اسمه فاضي وزرار القفل وتمنع Esc. الضغط على زرار N بيضيف N على `P<page>_F_ANSWER` (`'1'` ← `'1,2'`) وينادي `retry()`.
  - `'UI:{...}'` ← تفتح الشاشة (Modal Page) بالباراميترات.
  - `'ABORT'` ← ولا حاجة.
  - غير كده ← بترجع `false` والـ DA بتكمل طريقها العادي.
- أي DA في أي شاشة (وظيفة، WHEN-VALIDATE-ITEM، `SAVE_CHECK`، سؤال الفتح) بتنادي `apxAsk.handle(...)` في سطر واحد، ومفيش JS سؤال مكتوب في صفحة الشاشة. الـ `retry` بيبقى: نفس الـ custom event بـ `{keep: true}`، أو نفس `SAVE_CHECK` وبعدها `apex.page.submit` في الحفظ.
- `apex.message.confirm` مش بيتستخدم، لأنه زرارين بس وأسماءهم مش بتاعة الفورم.

| الحالة في الفورم | في الباكدج |
|---|---|
| **نعم / لا** وكل واحد بيعمل حاجة | `IF APX_ASK.ASK('هل تريد ...؟', 'نعم', 'لا') = APX_ASK.C_ALERT_BUTTON1 THEN <كود نعم>; ELSE <كود لا>; END IF;` |
| **استمرار / إلغاء** (لو إلغاء الفورم بيعمل `RAISE FORM_TRIGGER_FAILURE` من غير رسالة) | `IF APX_ASK.ASK('...', 'استمرار', 'إلغاء') <> APX_ASK.C_ALERT_BUTTON1 THEN RAISE APX_ASK.E_ABORT; END IF;` ← الصفحة ما بتعملش حاجة ومفيش حفظ |
| **3 اختيارات** كل واحد بيشغّل كود | `CASE APX_ASK.ASK('...', 'أ', 'ب', 'إلغاء') WHEN APX_ASK.C_ALERT_BUTTON1 THEN <كود أ>; WHEN APX_ASK.C_ALERT_BUTTON2 THEN <كود ب>; ELSE RAISE APX_ASK.E_ABORT; END CASE;` |
| **زرار واحد (موافق)** والكود بيكمل بعده من غير قرار (NOTE / INFORMATION) | مش سؤال: `ADD_INFO('<الرسالة>')` والرسالة بتظهر بعد التنفيذ (`INFO_SAVE` / `INFO_LOAD`)، ومفيش إعادة تشغيل |
| **رسالة خطأ** (`'ERROR'` + `RAISE FORM_TRIGGER_FAILURE`) | `ERR('<الرسالة>')` (ستاندرد 19-ج) |
| **سؤالين ورا بعض** | كل `ASK` بياخد إجابته بالترتيب من `F_ANSWER`؛ أول تشغيل بيقف عند الأول، والتاني عند التاني، والتالت بيكمل للآخر |

- **مفيش قفل للنافذة من غير اختيار:** `ASK_DLG` من غير X ومن غير Esc، والمستخدم لازم يضغط زرار من أزرار الـ alert، زي الـ alert في Forms. ممنوع تخمين معنى «القفل» من ترتيب الأزرار.
- **الإجابة بتتفحص على السيرفر:** `ASK` بيقبل بس `'1'` أو `'2'` أو `'3'` واسم الزرار ده مش فاضي في نفس السؤال. أي قيمة تانية بترفع `-20001` «إجابة غير صالحة على السؤال، أعد المحاولة»، والصفحة بتفضّي `F_ANSWER` في التشغيل الجديد.
- **مقارنة الفورم برقم ثابت** (`IF l_btn = 88`) بدل `ALERT_BUTTON1`: بتتكتب بالثابت المقابل (`APX_ASK.C_ALERT_BUTTON1`) ويتكتب في الملخص.
- **الإجابة مربوطة بالسياق:** `F_ANSWER` بيتفضى مع أي تشغيل جديد من غير `keep`، ومع تغيير السجل أو الصف (الملحق).
- **أي sequence جوه كود فيه سؤال** بيتاخد بـ `Z_SEQ` (ستاندرد 19-ب) عشان الـ rollback ما يضيعش أرقام.
- **سؤال وقت فتح الشاشة** (`WHEN-NEW-FORM-INSTANCE` / `WHEN-NEW-RECORD-INSTANCE` / `POST-QUERY` في Before Header): الـ process بتعمل نفس الغلاف وبترجع السؤال في `P<page>_UI`، والشاشة بتتعرض من غير آثار الكود ده. DA الـ Page Load بتعرض `ASK_DLG`، والإجابة بتعيد تشغيل نفس الـ trigger بـ FOS (`<PKG>.<TRIGGER>(..., I_P<page>_F_ANSWER => ...)`) وبعدين تطبق `P<page>_UI`. ممنوع `ON_DEMAND` هنا (CF-08)، وممنوع تفترض إجابة.
- **اختبار القبول لكل سؤال:** كل زرار، وإن X وEsc مش بيقفلوا النافذة، وإجابة غير صالحة (0، 4، رقم زرار مش ظاهر، نص) بتترفض، وسؤالين ورا بعض، والتأكد إن مفيش حاجة اتحفظت قبل آخر إجابة. سكريبت الباكدج: `04_Database/Packages/Shared/APX_ASK_TEST.sql`.

#### الإجابة بتفتح شاشة أو قايمة (`CALL_FORM` / `LIST_VALUES` / `SHOW_LOV` بعد السؤال) (STD-1.0.2)

السيرفر ما بيفتحش شاشات. فتح الشاشة بيتسجل كـ **طلب واجهة** والكود بيكمل للآخر، والصفحة بتفتحه بعد ما السيرفر يخلص.

`APX_ASK.UI_OPEN` في الباكدج المشترك فوق.

- الـ procedure اللي كانت بتعمل `CALL_FORM('LOV_X.fmx', ..., pl_id)` بتفضل بنفس الاسم وبنفس كودها (حساب الباراميترات زي ما هو)، والـ `CALL_FORM` نفسه بيبقى `APX_ASK.UI_OPEN('<alias صفحة LOV_X>', 'P<n>_A,P<n>_B', V_A || ',' || V_B);` بنفس الباراميترات اللي كانت في الـ parameter list.
- الغلاف بيرجع `APX_ASK.UI_RESULT` (يعني `'UI:' || JSON`) بعد ما الكود يخلص من غير سؤال، و`START_CALL` بتصفّره أول الطلب. الصفحة بتفتح `LOV_X` كـ **Modal Page** للعرض (أو الصفحة المتحولة لو موجودة)، والباراميترات بتتبعت في الـ URL.
- **الكود اللي بعد فتح الشاشة ما بيعتمدش على اللي اتعمل فيها** (زي `:GLOBAL.X := 1` أو الشاشة للعرض بس): بيتنفذ عادي في نفس التشغيل، والشاشة بتتفتح في الآخر. ده الغالب.
- **الكود اللي بعدها بيستخدم اللي المستخدم اختاره** (`:GLOBAL` بيتملا من الشاشة المفتوحة): الكود بيتقسم عند `UI_OPEN`. اللي بعده بيبقى procedure لوحده بيتنادي من `Dialog Closed` بالقيم الراجعة، ولو اتقفلت من غير اختيار يتنفذ فرع «مفيش قيمة» زي الفورم.
- **وضع الفحص ووضع الحفظ** (الملحق): أي تأثير على الداتا بيترجع في الفحص (rollback في آخر الغلاف)، وبيتنفذ مرة واحدة في الحفظ بالإجابة المتخزنة. طلب الواجهة بيتعرض في الفحص بس، وفي الحفظ بيتجاهل عشان القايمة ما تتفتحش مرتين.
- **`FORMS_DDL('COMMIT')` قبل السؤال** في نفس الكود: `COMMIT` بيمسح الـ savepoint، فبيتكتب `COMMIT; SAVEPOINT S_ASK;` عشان الـ rollback يشتغل. ولو كان قبله DML من نفس الطلب (في الحفظ مثلاً) ما يتعملوش commit في النص، ويتكتب في الملخص.
- **الشاشة المفتوحة لسه ما وصلتش** (`LOV_X.fmx` مش في السورس): الـ query بتتستنتج من الباراميترات والجداول الظاهرة (الملحق: «LOV الخارجية»)، وتتكتب في الملخص لحد ما الفورم يوصل.
- **اختبار القبول:** «نعم» بتفتح الشاشة بالباراميترات الصح، و«لا» ما بتفتحهاش والكود بيكمل، وقفل الشاشة المفتوحة ما بيكسرش حاجة، وفي الحفظ ما بتتفتحش تاني، والعداد بيزيد مرة واحدة.

### توقيعات التصدير الفعلية

- CREATE_PAGE_ITEM: p_begin_on_new_line نص Y/N، واسم النص بعد العنصر p_post_element_text. عناصر Form المرتبطة بأعمدة تسند p_item_source_plug_id وp_is_persistent='N'. ROWID عنصر الصفحة يكون VARCHAR2. لا تمرر معاملات غير موجودة في مرجع النسخة.
- Classic Report ينشأ باستخدام CREATE_REPORT_REGION وتوقيعه الفعلي، وليس معاملات CREATE_PAGE_PLUG الخاصة بنوع آخر.
- CREATE_PAGE_VALIDATION في ALL_ARGUMENTS المرسل من السيرفر يستخدم P_TABULAR_FORM_REGION_ID وليس P_REGION_ID؛ P_EXEC_COND_FOR_EACH_ROW نص Y/N وليس BOOLEAN. P_ASSOCIATED_COLUMN نص وP_ASSOCIATED_ITEM رقم.
- المعاملات الثلاثة والعشرون المؤكدة: P_ID NUMBER، P_FLOW_ID NUMBER، P_FLOW_STEP_ID NUMBER، P_TABULAR_FORM_REGION_ID NUMBER، P_VALIDATION_NAME VARCHAR2، P_VALIDATION_SEQUENCE NUMBER، P_VALIDATION VARCHAR2، P_VALIDATION2 VARCHAR2، P_VALIDATION_TYPE VARCHAR2، P_ERROR_MESSAGE VARCHAR2، P_ALWAYS_EXECUTE VARCHAR2، P_VALIDATION_CONDITION VARCHAR2، P_VALIDATION_CONDITION2 VARCHAR2، P_VALIDATION_CONDITION_TYPE VARCHAR2، P_EXEC_COND_FOR_EACH_ROW VARCHAR2، P_ONLY_FOR_CHANGED_ROWS VARCHAR2، P_WHEN_BUTTON_PRESSED VARCHAR2، P_ASSOCIATED_ITEM NUMBER، P_ASSOCIATED_COLUMN VARCHAR2، P_ERROR_DISPLAY_LOCATION VARCHAR2، P_SECURITY_SCHEME VARCHAR2، P_REQUIRED_PATCH NUMBER، P_VALIDATION_COMMENT VARCHAR2. كلها optional وفق النتيجة المرسلة. لا يخمن توقيع أحدث.

### ORA-01461 وحدود النصوص

- فحص UTF-8 يشمل p_validation وp_validation2 وشروط التحقق، إضافة إلى LOV/List/Exists/JavaScript. لا يكفي فحص عدد الحروف.
- نص ITEM_TYPE_CD كان 6592 بايت. تجزئته في wwv_flow_string.join لا تغير حجم القيمة المخزنة. الحل نقل المنطق للباكدج واستدعاؤه باختصار: TYPE_VAL أصبح 103 بايت وREASON_VAL أصبح 105 بايت. أكبر Validation في هذه النسخة 1541 بايت.
- المولد يرفض أي scalar metadata يتجاوز 3800 بايت. معاملات CLOB المؤكدة مثل p_process_sql_clob تستثنى صراحة، ولا تقطع الأكواد أو الرسائل لإخفاء الخطأ.

### LOV الخارجية وتتبع المصدر

- عند غياب XML الشاشة الخارجية لا تنسخ تحويلًا سابقًا ولا تختلق شروطًا خفية. بإذن المستخدم يمكن إنشاء Popup LOV من الجداول والقيود الظاهرة في XML وتوثيق حدودها.
- WVR1010: الفواتير من DCLTN_INVOICES مرتبطة بالجمرك والبيان؛ أصناف البيان من DCLTN_ITEMS؛ الإحصائي من STATS_ITEMS. عرض التعهدات عبر المنافذ يربط هوية المستورد BUS_ID/BUS_ID_TYPE_CD. لا يضاف فلتر الجمرك الحالي لهذا العرض فيحجب المنافذ الأخرى.
- كل أعمدة LOV تعرف صراحة، والمفاتيح تخفى ويعود المفتاح المناسب فقط. فحص العضوية والتكرار يتم على السيرفر. ليست قوائم الوظائف بديلًا عن LOV المستندات.
- التسليم يبين مصدر كل تغيير، نسخة الباكدج، ملف الاستيراد، الاختبارات المحلية ونتائجها، وما لم يختبر على Oracle. لا يسمى نجاح lint أو signature نجاح تشغيل كامل.

مراجع API: [Oracle APEX 21.2 SET_SESSION_STATE](https://docs.oracle.com/en/database/oracle/application-express/21.2/aeapi/SET_SESSION_STATE-Procedure.html)، [Oracle APEX 21.2 grid.finishEditing](https://docs.oracle.com/en/database/oracle/application-express/21.2/aexjs/grid.html#finishEditing).
