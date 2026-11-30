# SPSS2140 – APEX Page Specification (step 03)

- **Form:** SPSS2140 (رصاص الحاوية) → application **203530**, page **2140** (`SPSS2140`), page group `SPSS`
- **Package:** `SPSS2140` 001 · **Generator:** `scripts/gen_apex_spss2140.py` · **Export:** `apex/SPSS2140/f345_spss2140.sql`
- **Author / date:** Claude Code, 2026-11-30 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2140 | SPSS2140 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2140.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |

No search page `214001` (no LOV form / query criteria): page 0 SEARCH shows the f345 alert "no search page".

## 2. Page 2140 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`CONTROLS_HERO`) | Static, Hero | OLB TITLE → hero title `FORMS_APX.HEADER_TITLE` (default «رصاص الحاوية») |
| 10 | بيانات الحاوية (`CONTROLS`) | Static Content, template Interactive Report, `zatca-forms cg-form cg-card` | control block CONTROLS |
| 20 | رصاص الحاوية (`CNTNR_SEALS`) | editable Interactive Grid (i:u:d), template Standard, `cg-card cg-grid`, 5 rows per page | block CNTNR_SEALS |

## 3. Items

| Item | Type | Label | Rule | Source |
|---|---|---|---|---|
| P2140_PORT_CD | Number Field (4) | رمز جمرك التسجيل | required (validation) | CONTROLS.PORT_CD ← P_PORT_CD |
| P2140_PORT_NAME | Display Only | اسم الجمرك | never filled (as Forms) | CONTROLS.PORT_NAME |
| P2140_MFST_NBR | Number Field (7) | رقم المانفيست | required | CONTROLS.MFST_NBR ← P_MFST_NBR |
| P2140_MFST_DT | Text Field (Hijri, placeholder) | تاريخ المانفيست | required, Hijri check | CONTROLS.MFST_DT ← P_MFST_DT |
| P2140_MFST_TYPE | Select List `LOV_MFST_TYPES`, default 1 | نوع المانفيست | required | CONTROLS.MFST_TYPE ← NVL(P_MFST_TYPE, 1) |
| P2140_CNTNR_SEQ | Number Field (5) | مسلسل الحاوية | required | CONTROLS.CNTNR_SEQ ← P_CNTNR_SEQ |
| P2140_MODULE_ID / HERO_TITLE / HIJRI_DATE_FORMAT | Hidden | – | f345 | – |

Grid CNTNR_SEALS: `ROW_ID` (hidden key), `SEAL_NO_DISP` (Text 15, required, read only on stored rows = SEAL_NO),
`STATUS` (Select `LOV_CNTNR_SEAL_STATUS`, default 1, required), `SEAL_BY` (Select `LOV_CNTNR_SEALS_BY`, default 1,
required), `NOTE` (Text). Query: the seals of the CONTROLS container (deviation D1), no ORDER BY (none in Forms).

## 4. Page 0 toolbar

`CREATE` (حفظ, shown while P0_PAGE_PK is null – always here) and `SAVE` submit the page and save the grid; `CLEAR`
= KEY-CLRFRM; `DELETE` is not used (grid row action Delete); `SEARCH` → "no search page"; `FUNCS` → no function.

## 6. Shared components (new)

Application items `P_PORT_CD`, `P_CNTNR_SEQ`; LOVs `LOV_CNTNR_SEALS_BY` (LOV_APX.REFERENCE_CODES CNTNR_SEALS_BY),
`LOV_CNTNR_SEAL_STATUS` (static); reused: `LOV_MFST_TYPES`, application items `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`.

## 7. Validations

| Name | On | Code |
|---|---|---|
| PORT_CD / MFST_NBR / MFST_DT / MFST_TYPE / CNTNR_SEQ REQUIRED | CREATE, SAVE | `FORMS_APX.REQUIRED_VALIDATION` |
| MFST_DT VALIDATION | CREATE, SAVE | `FORMS_APX.HIJRI_DATE_ERROR(:P2140_MFST_DT)` |
| CNTNR_SEALS SEAL_NO_DISP REQUIRED | new rows | `FORMS_APX.REQUIRED_VALIDATION` |
| CNTNR_SEALS STATUS / SEAL_BY REQUIRED | new / changed rows | `FORMS_APX.REQUIRED_VALIDATION` |

## 8. Processes (page 2140)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 15 | WHEN-NEW-FORM-INSTANCE | `SPSS2140.PARAMETERS_ENTRY(...)` | `:P_PORT_CD`, `:P_MFST_NBR` or `:P_CNTNR_SEQ` set |
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE` | – |
| After Submit 110 | CNTNR_SEALS - Save Interactive Grid Data | IG DML, PL/SQL `SPSS2140.CNTNR_SEALS_SAVE_ROW(...)` | `:REQUEST IN ('CREATE', 'SAVE')` |

Computation (Before Header): `P2140_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`.

## 10. Dynamic actions (page 2140)

| Name | Event | Actions |
|---|---|---|
| MFST_DT WHEN-VALIDATE-ITEM | change of P2140_MFST_DT (not null) | FOS `FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:P2140_MFST_DT))` |
| CONTROLS KEY-EXEQRY | change of the 5 CONTROLS key items | Refresh CNTNR_SEALS |

## 11. Text Messages

`CNTNR_SEALS_PK` (ORA-00001), `CNTNR_SEALS_FK` (ORA-02291), `CNTNR_SEAL_USR_FK` (ORA-02291) – CIC_AMSG texts verbatim.

## 12. Branch

After processing → page 2140 (the CONTROLS items keep their session state: Forms stays on the container).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | CNTNR_SEALS has no WHERE clause: every seal of the table is queried | the seals of the CONTROLS container |
| D2 | new seal keys from `:PARAMETER.*` | from the CONTROLS items (equal unless the user changed them) |
| D3 | SEAL_NO_DISP empty on queried rows | shows SEAL_NO, read only on stored rows |
| D4 | parameter test defaults 30 / 1 / 11-04-1430 / 1 | not used; MFST_TYPE 1 |

JavaScript (CLAUDE.md 4c.2): none.

## 14. Traceability (Forms object → APEX)

