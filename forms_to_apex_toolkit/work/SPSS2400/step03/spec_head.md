# SPSS2400 – APEX Page Specification (step 03)

- **Form:** SPSS2400 (محاضر الزيادة والنقص للبوالص الواردة) → application **203530**, pages **2400** (`SPSS2400`) and **240001** (`SPSS2400_SEARCH`), page group `SPSS`
- **Package:** `SPSS2400` 001 · `LOV_APX` 012 · **Generator:** `scripts/gen_apex_spss2400.py` · **Export:** `apex/SPSS2400/f345_spss2400.sql`
- **Author / date:** Claude Code, 2026-12-01 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2400 | SPSS2400 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2400.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 240001 | SPSS2400_SEARCH / SPSS2400-SEARCH | modal 1800×800 (page 0 SEARCH) | LOV forms LOV_VSSL_BLS (CALL_BLS_LOV) and LOV_VSSL_MFSTS (CALL_MFST_LOV, D1) |

## 2. Page 2400 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`VSSL_BLS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «محاضر الزيادة والنقص للبوالص الواردة») |
| 10 | البوليصة (`VSSL_BLS`) | native Form region on VSSL_BLS, key ROWID, **not editable**, template Interactive Report | block VSSL_BLS |
| 20 | محضر البوليصة (`SEA_BL_ACTN_RPTS`) | native Form region on SEA_BL_ACTN_RPTS, key ROWID (`P2400_RPT_ROW_ID`), edit **i:u:d**; shown when a BL is open and `PNLTY_STA <> 0` (PRE-BLOCK) | block SEA_BL_ACTN_RPTS |

## 3. Items

**VSSL_BLS** – `PORT_CD2` (Number, required; read only for an open BL or `P_PORT_TYPE <> 2`), `PORT_NAME` (display), `MFST_NBR` (Number, required, key), `MFST_DT` (readonly Hijri text, set by the MFST_NBR DA), `MFST_TYPE` (display LOV `LOV_MFST_TYPES`, default 1), `BL_SEQ` (Number, required, key → EXECUTE_QUERY), `BL_NBR`, `BL_SHPMT_GNRL_DESC`, `SHPG_AGNT_NBR2` + `AGNT_ARBC_NAME`, `OWNER_NBR2` + `OWNER_NAME`, `BL_STA_CD` / `BL_STG_CD` / `PNLTY_STA` (display LOVs `LOV_BL_STATUS`, `LOV_BL_STAGES`, `LOV_PNLTY_STATUS`). Database items not editable = readonly Text Field (CLAUDE.md 4c.3b).

**SEA_BL_ACTN_RPTS** – `RPT_NBR` (readonly, PRE-INSERT), `RPT_DT` (Hijri text, required, read only once saved), `L_SRT_RPT_TYPE_DESC`, `RESPONS_COMMTE_CD` (Select List `LOV_RESPONSIBLE_COMMET`, default 4), `RPT_STA` (Select List `LOV_RPT_STA`, default 1), `RPT_NOTE` (Textarea 1000), `PNLTY_FEES` (decimal Number Field), payment: `RCPT_NBR`, `REV_DT` (Hijri), `NEW_BANK_LOV_BUT` (Popup LOV `LOV_COLL_DURTNS`, value `<bank>-<branch>`), `BANK_CD` / `BANK_NAME`, `BANK_BRNCH_CD` / `L_BBC_BANK_BRNCH_NAME`; hidden `RPT_TYPE_CD`, `PORT_CD`, `RCPT_TYPE`.

Read Only conditions (ENABLE_PAYMENT_FIELDS / ENABLE_NON_PAYMENT_FIELDS, MAKE_BLOCK_QUERY_ONLY):

| Items | Read only when |
|---|---|
| RESPONS_COMMTE_CD, RPT_STA | `SPSS2400.SEA_BL_ACTN_RPTS_IS_READ_ONLY` (saved report not in status 1 and no payment open) |
| RPT_NOTE, PNLTY_FEES | same, or a payment is open (`P2400_PAYMENT_UPDATE = Y`) |
| RCPT_NBR, REV_DT, NEW_BANK_LOV_BUT | no payment open |
| RPT_DT | the report is saved |

Hidden: `ROW_ID`, `RPT_ROW_ID`, `MFST_EXISTS` (N), `BL_EXISTS` (N), `PAYMENT_UPDATE` (N, = :GLOBAL.PAYMENT_UPDATE), `FUNCTION_CODE`, `CONFIRM_TEXT`, `CALL_URL`, `CALL_TARGET`, `FUNCTION_MESSAGE`, `ADJ_FUNS`, `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`, caller parameters `P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_BL_SEQ` (set by the `page_url` of a calling SPSS package).

Search page 240001: hidden `P240001_P_PORT_CD / _P_MFST_TYPE / _P_MFST_NBR / _P_MFST_DT` (process PARAMETERS from page 2400: the manifest of the header while no BL is open), search text `P240001_SEARCH`; grid columns MFST_NBR, MFST_DT, BL_SEQ (link → page 2400, P0_PAGE_PK = URL-safe ROWID, clear cache 2400), BL_NBR, owner (ar / en), container and item counts, agent. Every BL of the port on opening, no sorting (CLAUDE.md 4c.3b / 3c).

## 4. Page 0 toolbar

`CREATE` inserts the report of a penalty BL (refused for a normal BL, an existing report or no BL); `SAVE` saves the report (payment checks in payment mode; refused for a report not in status 1); `DELETE` deletes a report in status 1; `SEARCH` → 240001; `CLEAR` = KEY-CLRBLK / KEY-CLRFRM; `FUNCS` → the side-menu functions (§5).

## 5. Functions (f345 drawer, SPSS2210 pattern)

`P2400_ADJ_FUNS` = allow-list from `SPSS2400.ADJ_FUNS` (P_JOB_ID = f345 `V_JOB_ID`). Each code has a DA `<code> EXECUTE-FUNCTION` (FOS `CHECK_FUNCTION` → confirm text 18-104 / 106 / 107 / 108 / 234 / 236 / 237 / 238 → `apex.message.confirm`) and the common DA `FUNCTION CONFIRMED` (FOS `CALL_FUNCTION` → submit `EXECUTE_FUNCTION` for the data functions, redirect for OPEN_ITEMS_FRM, new tab for the report PRNT_PNLTY_RPT, nothing for PRNT_RPT). Process `EXECUTE-FUNCTION` = `SPSS2400.EXEC_FUNS` (message = success message; CD15_PAYMT sets `P2400_PAYMENT_UPDATE = Y`).

| Code | Enabled (ADJ_FUNS) | Effect |
|---|---|---|
| APPLY_EXCESS | normal BL, BL_STA_CD ∉ (5, 25) | PNLTY_STA 1, MFST_FRAMES excess +1 / total −1 (own port), 18-4-37 |
| APPLY_FULL_SHORT | normal BL, BL_STA_CD ∈ (0, 1, 21) | PNLTY_STA 2, BL_STA 11 + frames + containers (own port) / 26, 18-4-38 |
| APPLY_PART_SHORT | same | PNLTY_STA 3, 18-4-39 |
| CANCEL_PNLTY | penalty BL without report action | PNLTY_STA 0, frames / BL_STA back, 18-4-40 |
| OPEN_ITEMS_FRM | penalty BL | module of the function with P_MFST_* / P_BL_SEQ |
| PRNT_RPT | report | nothing (Forms NULL) |
| PRNT_PNLTY_RPT | report with fees > 0 | report of the function (ARD link, TODO) |
| CD5_ACCEPT_RPT | report status 1 | status 2, 18-6-3 |
| CD10_CANCEL_ACCEPT | status 2, job 1 / 2 | status 1, 18-6-4 |
| CD15_PAYMT | status 2, fees > 0 | payment mode (fields entrable), then SAVE |
| CD20_CANCEL_PAYMT | status 3, job 1 | receipt cleared, status 2, 18-6-6 |

## 6. Shared components (new)

LOVs `LOV_RESPONSIBLE_COMMET` (`REFERENCE_CODES('RESPONSIBLE_COMMET')`), `LOV_RPT_STA` (`REFERENCE_CODES('RPT_STA')`), `LOV_COLL_DURTNS` (`LOV_APX.LOV_COLL_DURTNS(P_PORT_ITEM => 'P2400_PORT_CD', P_DATE_ITEM => 'P2400_REV_DT')`, columns D, PORT_NAME, BANK_NAME, BANK_BRNCH_NAME, R). Reused: `LOV_MFST_TYPES` (SPSS2110), `LOV_BL_STATUS`, `LOV_BL_STAGES`, `LOV_PNLTY_STATUS` (SPSS2120). No application item.

## 7. Validations

| Name | Code | When |
|---|---|---|
| PORT_CD2 / MFST_NBR / BL_SEQ REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` | EXECUTE_QUERY |
| PORT_CD2 VALIDATION | `PORT_CD2_VALIDATION` (18-200) | EXECUTE_QUERY |
| MFST_NBR VALIDATION | `MFST_NBR_VALIDATION` (18-205) | EXECUTE_QUERY |
| BL_SEQ VALIDATION | `BL_SEQ_VALIDATION` (18-210) | EXECUTE_QUERY |
| RPT_DT REQUIRED / VALIDATION | Hijri, 18-175 | CREATE |
| PNLTY_FEES VALIDATION | 18-1 | CREATE, SAVE |
| REV_DT VALIDATION | Hijri, 18-180, 18-185 | SAVE |

## 8. Processes (page 2400)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 10 | WHEN-NEW-FORM-INSTANCE | `WHEN_NEW_FORM_INSTANCE` (caller parameters → P0_PAGE_PK, then cleared) | P2400_P_BL_SEQ given |
| 20 / 40 / 70 | P0_PAGE_PK CHECK / PARAMETERS / P0_PAGE_PK | f345 | – |
| 80 | Initialize form VSSL_BLS | NATIVE_FORM_INIT | – |
| 82 / 84 | POST-QUERY / WHEN-CREATE-RECORD | `POST_QUERY` / `WHEN_CREATE_RECORD` | BL open / no BL |
| 86 | SEA_BL_ACTN_RPTS PRE-QUERY | `:P2400_RPT_ROW_ID := SEA_BL_ACTN_RPTS_PRE_QUERY` | – |
| 88 | Initialize form SEA_BL_ACTN_RPTS | NATIVE_FORM_INIT | – |
| 90 / 92 | SEA_BL_ACTN_RPTS POST-QUERY / WHEN-NEW-RECORD-INSTANCE | names / defaults of a new report | report / penalty BL without report |
| 94 / 100 | ADJ_FUNS / HEADER TITLE | allow-list / hero | – |
| After Submit 4 | EXECUTE-FUNCTION | `EXEC_FUNS` | request EXECUTE_FUNCTION |
| 5 | EXECUTE-QUERY | `:P0_PAGE_PK := PRE_QUERY(...)`; report key and payment flag reset | request EXECUTE_QUERY |
| 10 / 20 / 30 | SEA_BL_ACTN_RPTS PRE-INSERT / PRE-UPDATE / PRE-DELETE | block DML rules | CREATE / SAVE / DELETE |
| 40 | Process form | NATIVE_FORM_DML of SEA_BL_ACTN_RPTS, «تم الحفظ بنجاح» | BL open, CREATE / SAVE / DELETE |
| 50 | SEA_BL_ACTN_RPTS POST-INSERT | SEA_BL_ACTNS 10 / 11 | CREATE |

Computation: `P2400_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 240001: `CLEAR SEARCH`, `PARAMETERS`.

## 10. Dynamic actions (page 2400)

| Name | Event | Actions |
|---|---|---|
| PORT_CD2 WHEN-VALIDATE-ITEM | change (not null) | FOS → PORT_NAME |
| MFST_NBR WHEN-VALIDATE-ITEM | change (not null) | FOS → MFST_DT, MFST_EXISTS; search dialog when M (one-line JS) |
| BL_SEQ WHEN-VALIDATE-ITEM | change (not null) | FOS → BL_EXISTS; Submit EXECUTE_QUERY when Y |
| RPT_DT / PNLTY_FEES / REV_DT WHEN-VALIDATE-ITEM | change | FOS `FORMS_APX.CHECK_ERROR(...)` |
| NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED | change of the Popup LOV | FOS → BANK_CD, BANK_BRNCH_CD, BANK_NAME, L_BBC_BANK_BRNCH_NAME |
| `<code>` EXECUTE-FUNCTION (11) | custom event of the drawer | FOS CHECK_FUNCTION; confirm (one-line JS) |
| FUNCTION CONFIRMED | custom | FOS CALL_FUNCTION; dispatch (one-line JS) |

## 11. Text Messages

`SBAR_SRT_FK_02291` (لا يوجد تقرير أو محضر بهذا الرمز – suffixed: SPSS1800 owns `SBAR_SRT_FK` for ORA-02292), `SBAR_SDP_FK` (رمز الجمرك غير صحيح), `SBAR_BR_FK` (لم يصدر ايصال بهذا الرقم من هذا البنك), `SBA_SBAR_FK` (CIC_AMSG 5: cannot delete a report with actions).

## 12. Branch

After processing → page 2400 with `#SUCCESS_MSG#` (P0_PAGE_PK kept).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | several manifests with the typed number → LOV form LOV_VSSL_MFSTS, then BL_SEQ → LOV_VSSL_BLS | one search page 240001: the BLs of the manifests with that number (manifest date shown); picking a BL opens it |
| D2 | SEA_BL_ACTN_RPTS.PRE-QUERY `SELECT … INTO` fails (TOO_MANY_ROWS) for two actions 10 / 11 | the first report is shown |
| D3 | dry-port user (P_PORT_TYPE 2): default port literal 30 | kept (SPSS2220 replaced its 30 by P_CURR_PORT_CD – confirm for this form) |
| D4 | BANK_CD typed, its WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE open LOV_COLL_DURTNS | bank + branch only from the Popup LOV NEW_BANK_LOV_BUT (codes readonly) |
| D5 | a report function (CD5 / CD10 / CD20) runs COMMIT_FORM, saving pending edits too | the function saves only the status / receipt fields; save edits with SAVE first |
| D6 | HIJDATE.COMPARE_HIJ_DATES(RPT_DT, REV_DT) | DATE comparison of the two Hijri dates |
| D7 | RPT_STA list item updatable while status 1 | kept (SUGGESTION: show it read only – status changes belong to the functions) |
| D8 | Designer W messages of PORT_CD2 / MFST_NBR / RCPT_TYPE FK checks | not shown (look-ups of a query-only block) |

JavaScript (CLAUDE.md 4c.2): one-line actions only – search dialog, 11 confirm actions and the dispatch (SPSS2210 pattern).

## 14. Traceability (Forms object → APEX)

