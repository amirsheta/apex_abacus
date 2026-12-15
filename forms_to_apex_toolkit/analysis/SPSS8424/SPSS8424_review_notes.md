# مراجعة تحويل SPSS8424 — إخطار مالك بوليصة على رحلة نقل بمضي المدة النظامية (2026-12-15)

## ما تم تحويله
| العنصر | الملف |
|---|---|
| صفحة التقرير 8424 (هيدر + منطقة CALLING_PARAMETERS) | `scripts/gen_apex_spss8424.py` → `apex/SPSS8424/f345_spss8424.sql` |
| باكدج الشاشة SPSS8424 إصدار 001 | `plsql/SPSS8424/spss8424_spec.sql` / `spss8424_body.sql` |
| التقرير SPSS8424_ARD (بديل SPSS8424.rdf) | مدخل `SPSS8424` في `scripts/gen_ard_spss_reports.py` → `plsql/SPSS8424/SPSS8424_ARD_*.sql` |
| LOV_APX إصدار 050: دالة جديدة `LOV_SEA_TRANSFER_MANIFESTS` | `plsql_templates/lov_apx.sql` (النسخة السابقة `rollback/LOV_APX/v049/`) |
| LOVs جديدة | `SPSS8424_TRANSFER_VOYAGES`، `SPSS8424_TRANSFER_MANIFESTS`، `SPSS8424_MANIFEST_BLS`؛ مُعاد استخدامه: `LOV_SD_PORTS` |
| التطبيق الكامل | `apex/f203530_full.sql` (تاريخ الصفحة 15-12-2026 21:17) |

النموذج: نسخة من `gen_apex_spss8413.py` (خطاب الإخطار + Popup LOV البوليصة) + Popup LOV الرحلة من `gen_apex_spss8220.py`.
ARDs اللي اتعاد توليدها للمقارنة: SPSS8413 / SPSS8421 / SPSS8423 — مطابقة بالبايت.

## عناصر الصفحة (ترتيب الفورم)
| عنصر الفورم | APEX | ملاحظة |
|---|---|---|
| VYG_NBR + LOV_VYG_NBR | `P8424_VYG_NBR` Popup LOV (LOV_SEA_TRNFR_VYGS) | تاريخ الرحلة Additional Output، مفيش كتابة يدوي (الرقم بيتكرر مع التاريخ) |
| VYG_DT | `P8424_VYG_DT` نص هجري للقراءة | |
| P_PORT_CD + P_LOV_PORT / P_PORT_NAME | `P8424_P_PORT_CD` Popup LOV + `P8424_P_PORT_NAME` | مخفي خارج الإدارة العامة (DA PORT HIDE) |
| P_VYG_MFST_NBR + LOV_MFST_NBR | `P8424_P_VYG_MFST_NBR` Popup LOV (LOV_SEA_TRNFR_MFSTS) | Outputs: START_DT، VSSL_MFST_NBR، VSSL_MFST_DT |
| START_DT | `P8424_START_DT` | |
| VSSL_MFST_NBR / VSSL_MFST_DT (مقفولين) | عناصر للقراءة | |
| P_BL_SEQ + LOV_BL_SEQ | `P8424_P_BL_SEQ` Popup LOV (LOV_VSSL_BLS) مع كتابة يدوي | |
| OWNER_NBR / OWNER_NAME (مقفولين) | عناصر للقراءة | بتتملى من WHEN-VALIDATE-ITEM |
| OWNER_ADDRESS | `P8424_OWNER_ADDRESS` نص قابل للتعديل | بيتبعت للتقرير P_OWNER_ADDRESS |
| أزرار TOOLBAR (ITEM303..307) | أزرار صفحة 0: PRINT / CLEAR / BACK | نمط صفحة التقرير |

## الـ triggers
| الفورم | APEX |
|---|---|
| WHEN-NEW-FORM-INSTANCE | process `SPSS8424.WHEN_NEW_FORM_INSTANCE` + DA `PORT HIDE` |
| P_PORT_CD.WHEN-VALIDATE-ITEM | DA → `P_PORT_CD_VALIDATION` (فحص بس؛ الاسم Additional Output) |
| P_BL_SEQ.WHEN-VALIDATE-ITEM | DA → `P_BL_SEQ_VALIDATION` (FOS بيرجّع المالك/الاسم/العنوان؛ WHEN OTHERS = فاضي) |
| KEY-F5 CHECK_VAL / KEY-F4 PRINT_CHECK_VAL | DA `REPORT_PRINT` → `SPSS8424.PRINT_CHECK_VAL` → رابط ardpdf |
| تغيير الرحلة / المانفيست / الجمرك | DAs بتمسح العناصر التابعة (cascade) |

## مطابقة البارامترات (الفورم → ARD)
| # | ARD | المصدر |
|---|---|---|
| 1 | P_CURR_PORT_CD | جمرك المستخدم (اسم الجمرك في الهيدر والتوقيع) |
| 2 | P_CURR_PORT_CD2 | NVL(P_PORT_CD, ...) = جمرك المصدر |
| 3 | P_VYG_NBR | VYG_NBR |
| 4 | P_VYG_DT | VYG_DT هجري YYYY-MM-MI |
| 5 | P_VYG_MFST_NBR | P_VYG_MFST_NBR |
| 6 | P_VYG_MFST_DT | START_DT هجري YYYY-MM-MI |
| 7 | P_BL_SEQ | P_BL_SEQ (نص) |
| 8 | P_OWNER_ADDRESS | OWNER_ADDRESS (F_OWNER_ADRS: لو مش فاضي بيحل محل OWNER_ADRS) |
| 9 | P_MODULE_NAME | عنوان الهيدر |
| 10 | P_REPORT_NO | REPORT_NO |

الكويري: `CG$Q_VSSL_BL_ITEMS` بنفس FROM/WHERE؛ التواريخ بمقارنة اليوم الهجري (زي TO_CHAR MI-MM-RRRR)، BL_SEQ كنص.
CF_PORT_MANAGER (SC_PORT_SETTING PORT_MANAGER_NAME) تحت «مدير عام جمرك». القيم اللي جاية من LOV فضلت VARCHAR2 من غير TO_NUMBER.

## الاختلافات عن الفورم
- KEY-F4 (طابعة) و KEY-F5 (شاشة) بقوا زر PRINT واحد بيفتح PDF.
- العدّ قبل الطباعة بقى بنفس شروط كويري التقرير (على مستوى الأصناف) بدل عدّ الفورم على مستوى البوليصة.
- P_VYG_MFST_NBR.KEY-LISTVAL في الفورم مكانش بيملى VSSL_MFST_NBR/DT (الزرار بس اللي بيملاهم)؛ في APEX الـ Popup LOV بيملاهم دايماً.
- رسائل الفورم MESSAGE() بقت رسائل خطأ عن طريق FORMS_APX.CHECK_ERROR.

## Forms parity (`scripts/forms_parity.py SPSS8424`)
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE: MISSING — هيدر f345 (العنوان من MODULE NAME، التاريخ في الشل) زي كل صفحات التقارير.
- فروق الـ label: نقطتين «:» في آخر النص بس.
- BUTTON LOV_VYG_NBR / P_LOV_PORT / LOV_MFST_NBR / LOV_BL_SEQ: بقوا Popup LOVs على العناصر.
- BUTTON TOOLBAR.ITEM303..307: أزرار صفحة 0 (PRINT / CLEAR / BACK).

## قرارات معلّقة
- **D1 – زر طباعة واحد:** KEY-F4 (طابعة) و KEY-F5 (شاشة) → PRINT واحد بيفتح PDF (نفس قرار صفحات التقارير). للتأكيد.
- **D2 – الجمرك الثابت 30:** في الفورم لو P_PORT_CD فاضي (دايماً خارج الإدارة العامة لأنه مخفي) بيتستخدم `P_CURR_PORT_CD2` = 30. في APEX: جمرك المستخدم خارج الإدارة العامة وإجباري في الإدارة العامة (زي 8421/8423). **محتاج قرار.**
- **D3 – عدّ السجلات:** الفورم بيعدّ على مستوى البوليصة من غير جداول الأصناف/الطرود/الميناء الأجنبي، والتقرير بيربط inner join معاهم؛ هنا العدّ بنفس شروط التقرير عشان مايطلعش PDF فاضي. للتأكيد.
- **D4 – البوليصة مش متقيدة بالمانفيست:** الـ RDF بيفلتر بـ VB.BL_SEQ بس (عن طريق أصناف مانفيست النقل)، فلو نفس المسلسل موجود في مانفيستين باخرة على نفس مانفيست النقل الأصناف بتتجمع والهيدر بياخد أول واحد. اتساب زي الـ RDF. للتأكيد.
- **D5 – OWNER_NBR triggers:** KEY-LISTVAL و WHEN-VALIDATE-ITEM على OWNER_NBR نسخة من triggers الجمرك على عنصر مقفول (مش ممكن توصله) — مش متحولين.
- **D6 – العنوان:** P_MODULE_NAME في الـ XML = «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (نص SPSS8422، الموديول 2816 مشترك)، والتقرير فعلياً إخطار للمالك. العنوان الحقيقي بييجي من MODULE NAME وقت التشغيل. **محتاج قرار.**
- **D7 – قائمة البوالص:** LOV_VSSL_BLS بيعرض كل بوالص مانفيست الباخرة اللي ليها وكيل وحالة (زي الفورم)، مش بس البوالص اللي على مانفيست النقل. للتأكيد.
- **D8 – LOV_APX 050:** دالة جديدة لازم تتنصّب قبل استيراد التطبيق.

## إعداد مطلوب
تنصيب LOV_APX 050، ثم SPSS8424_ARD و SPSS8424 (spec/body + synonym/grants)، ثم استيراد `apex/f203530_full.sql`.
