# SPSS9205 - APEX page spec (report screen)

Form SPSS9205.fmb, report parameter form of SPSS9205.rdf: a short report of the delivery orders (SEA_DLVY_ORDERS_JN)
whose key a customs support letter changed. Clone of SPSS9204 (generator scripts/gen_apex_spss9205.py).

1. Page 9205 (group SPSS): hero + static region CALLING_PARAMETERS; page 0 PRINT / CLEAR / BACK only (P9205_REPORT).
2. Items (Forms navigation order): P_PORT_CD + name (hidden outside head office), START_DT, END_DT, SUP_PORT_CD + name,
   SUPP_TITLE_CD + name, LETTER_NBR, LETTER_DT, USER_ID + name, MFST_TYPE (LOV_MFST_TYPES, default 1), MFST_NBR (Popup LOV,
   MFST_DT output), MFST_DT, SHPG_AGNT_NBR (Popup LOV LOV_SHPG_AGNTS, AGNT_ARBC_NAME output), AGNT_ARBC_NAME,
   DO_NBR (Popup LOV SPSS9205_DELIVERY_ORDERS on LOV_APX.LOV_SEA_DELIVERY_ORDERS, cascade port + agent, DO_ISS_DT
   output), DO_ISS_DT (Hijri, enterable).
3. Validations (FOS, check only): USER_ID_VALIDATION (1,80), MANIFEST_VALIDATION (18,710), AGENT_VALIDATION
   (SEA_SHPMT.CHK_AGNT_IS_ACTV), DO_NBR_VALIDATION (18,171), Hijri date checks.
4. PRINT: SPSS9205.PRINT_CHECK_VAL - letter date vs period, end < start, count on SEA_DLVY_ORDERS_JN (CHECK_VAL text),
   ardpdf link of SPSS9205_ARD (16 parameters), opened in a new tab.
5. Report SPSS9205_ARD: groups letter (G_PORT_NAME) -> rows (agent, manifest date / number, old date / old number from
   JN_OLDKEY, DO date / number, owner). P_ADD_WHERE -> static parameters 9-14.
Decisions: see SPSS9205_review_ar.md.
