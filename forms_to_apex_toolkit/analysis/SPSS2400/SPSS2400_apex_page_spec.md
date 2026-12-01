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

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VSSL_BLS_HERO | 2400 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `VSSL_BLS` | BLOCK | VSSL_BLS (Form on VSSL_BLS, key ROWID, query only) | 2400 | – | MAPPED | BL header; Update / Delete Allowed = false; typed key PORT_CD2 + MFST_NBR + BL_SEQ |
| 262 | `VSSL_BLS.PORT_CD2` | ITEM | P2400_PORT_CD2 | 2400 | – | MAPPED |  |
| 263 | `VSSL_BLS.PORT_NAME` | ITEM | P2400_PORT_NAME | 2400 | – | MAPPED |  |
| 264 | `VSSL_BLS.MFST_NBR` | ITEM | P2400_MFST_NBR | 2400 | – | MAPPED |  |
| 265 | `VSSL_BLS.MFST_LOV_BUT` | ITEM | page 0 SEARCH (page 240001) | 2400 | – | MAPPED |  |
| 266 | `VSSL_BLS.MFST_DT` | ITEM | P2400_MFST_DT | 2400 | – | MAPPED |  |
| 267 | `VSSL_BLS.MFST_TYPE` | ITEM | P2400_MFST_TYPE | 2400 | – | MAPPED |  |
| 268 | `VSSL_BLS.BL_SEQ` | ITEM | P2400_BL_SEQ | 2400 | – | MAPPED |  |
| 269 | `VSSL_BLS.BL_LOV_BUT` | ITEM | page 0 SEARCH (page 240001) | 2400 | – | MAPPED |  |
| 270 | `VSSL_BLS.BL_NBR` | ITEM | P2400_BL_NBR | 2400 | – | MAPPED |  |
| 271 | `VSSL_BLS.BL_SHPMT_GNRL_DESC` | ITEM | P2400_BL_SHPMT_GNRL_DESC | 2400 | – | MAPPED |  |
| 272 | `VSSL_BLS.SHPG_AGNT_NBR2` | ITEM | P2400_SHPG_AGNT_NBR2 | 2400 | – | MAPPED |  |
| 273 | `VSSL_BLS.AGNT_ARBC_NAME` | ITEM | P2400_AGNT_ARBC_NAME | 2400 | – | MAPPED |  |
| 274 | `VSSL_BLS.OWNER_NBR2` | ITEM | P2400_OWNER_NBR2 | 2400 | – | MAPPED |  |
| 275 | `VSSL_BLS.OWNER_NAME` | ITEM | P2400_OWNER_NAME | 2400 | – | MAPPED |  |
| 276 | `VSSL_BLS.BL_STA_CD` | ITEM | P2400_BL_STA_CD | 2400 | – | MAPPED |  |
| 277 | `VSSL_BLS.BL_STG_CD` | ITEM | P2400_BL_STG_CD | 2400 | – | MAPPED |  |
| 278 | `VSSL_BLS.PNLTY_STA` | ITEM | P2400_PNLTY_STA | 2400 | – | MAPPED |  |
| 279 | `VSSL_BLS.SHPMT_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 280 | `VSSL_BLS.VB_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 281 | `VSSL_BLS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 282 | `VSSL_BLS.POST-QUERY` | TRIGGER | POST-QUERY | 2400 | SPSS2400.POST_QUERY | MAPPED | port, agent, owner names |
| 284 | `VSSL_BLS.KEY-CLRBLK` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR (clear cache of 2400) |
| 285 | `VSSL_BLS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 2400 | SPSS2400.PRE_QUERY | MAPPED | :GLOBAL key -> query criteria |
| 286 | `VSSL_BLS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD + SEA_BL_ACTN_RPTS PRE-QUERY + ADJ_FUNS | 2400 | SPSS2400.WHEN_CREATE_RECORD / SEA_BL_ACTN_RPTS_PRE_QUERY / ADJ_FUNS | MAPPED | default port, report of a penalty BL, payment fields locked (Read Only conditions) |
| 288 | `VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM` | TRIGGER | PORT_CD2 VALIDATION + DA PORT_CD2 WHEN-VALIDATE-ITEM | 2400 | SPSS2400.PORT_CD2_VALIDATION / PORT_CD2_WHEN_VALIDATE_ITEM | MAPPED | 18-200 + PORT_NAME; CGFK$CHK_* look-ups of a queried BL dropped |
| 290 | `VSSL_BLS.MFST_NBR.KEY-LISTVAL` | TRIGGER | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | CALL_MFST_LOV (D1) |
| 291 | `VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | MFST_NBR VALIDATION + DA MFST_NBR WHEN-VALIDATE-ITEM | 2400 | SPSS2400.MFST_NBR_VALIDATION / MFST_NBR_WHEN_VALIDATE_ITEM | MAPPED | 18-205; one manifest -> MFST_DT; several -> search 240001 (D1) |
| 292 | `VSSL_BLS.MFST_NBR.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | – | – | – | DROPPED | Make_Field_Entrable BL_SHPMT_GNRL_DESC FALSE (never entrable) |
| 293 | `VSSL_BLS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | page 0 SEARCH |
| 294 | `VSSL_BLS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a non-entrable item |
| 295 | `VSSL_BLS.BL_SEQ.KEY-LISTVAL` | TRIGGER | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | CALL_BLS_LOV |
| 296 | `VSSL_BLS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | – | – | – | DROPPED | same as MFST_NBR.WHEN-NEW-ITEM-INSTANCE |
| 297 | `VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | BL_SEQ VALIDATION + DA BL_SEQ WHEN-VALIDATE-ITEM | 2400 | SPSS2400.BL_SEQ_VALIDATION / BL_SEQ_WHEN_VALIDATE_ITEM | MAPPED | 18-210; Submit EXECUTE_QUERY |
| 298 | `VSSL_BLS.BL_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | page 0 SEARCH |
| 301 | `VSSL_BLS.BL_SHPMT_GNRL_DESC.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | BL_SEQ WHEN-VALIDATE-ITEM (Submit EXECUTE_QUERY) | 2400 | – | MAPPED | :GLOBAL.EXEC_QUERY_NOW -> EXECUTE_QUERY |
| 306 | `SEA_BL_ACTN_RPTS` | BLOCK | SEA_BL_ACTN_RPTS (Form on SEA_BL_ACTN_RPTS, key ROWID, i:u:d) | 2400 | – | MAPPED | 1 record; shown for a penalty BL (PRE-BLOCK); key from SEA_BL_ACTNS 10 / 11 |
| 307 | `SEA_BL_ACTN_RPTS.RPT_NBR` | ITEM | P2400_RPT_NBR | 2400 | – | MAPPED |  |
| 308 | `SEA_BL_ACTN_RPTS.RPT_DT` | ITEM | P2400_RPT_DT | 2400 | – | MAPPED |  |
| 309 | `SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC` | ITEM | P2400_L_SRT_RPT_TYPE_DESC | 2400 | – | MAPPED |  |
| 310 | `SEA_BL_ACTN_RPTS.RPT_TYPE_CD` | ITEM | P2400_RPT_TYPE_CD | 2400 | – | MAPPED |  |
| 311 | `SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD` | ITEM | P2400_RESPONS_COMMTE_CD | 2400 | – | MAPPED |  |
| 312 | `SEA_BL_ACTN_RPTS.RPT_NOTE` | ITEM | P2400_RPT_NOTE | 2400 | – | MAPPED |  |
| 313 | `SEA_BL_ACTN_RPTS.PNLTY_FEES` | ITEM | P2400_PNLTY_FEES | 2400 | – | MAPPED |  |
| 314 | `SEA_BL_ACTN_RPTS.RPT_STA` | ITEM | P2400_RPT_STA | 2400 | – | MAPPED |  |
| 315 | `SEA_BL_ACTN_RPTS.RCPT_NBR` | ITEM | P2400_RCPT_NBR | 2400 | – | MAPPED |  |
| 316 | `SEA_BL_ACTN_RPTS.REV_DT` | ITEM | P2400_REV_DT | 2400 | – | MAPPED |  |
| 317 | `SEA_BL_ACTN_RPTS.RCPT_TYPE` | ITEM | P2400_RCPT_TYPE | 2400 | – | MAPPED |  |
| 318 | `SEA_BL_ACTN_RPTS.PORT_CD` | ITEM | P2400_PORT_CD | 2400 | – | MAPPED |  |
| 319 | `SEA_BL_ACTN_RPTS.BANK_CD` | ITEM | P2400_BANK_CD | 2400 | – | MAPPED |  |
| 320 | `SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT` | ITEM | P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS) | 2400 | – | MAPPED |  |
| 321 | `SEA_BL_ACTN_RPTS.BANK_NAME` | ITEM | P2400_BANK_NAME | 2400 | – | MAPPED |  |
| 322 | `SEA_BL_ACTN_RPTS.BANK_BRNCH_CD` | ITEM | P2400_BANK_BRNCH_CD | 2400 | – | MAPPED |  |
| 323 | `SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME` | ITEM | P2400_L_BBC_BANK_BRNCH_NAME | 2400 | – | MAPPED |  |
| 324 | `SEA_BL_ACTN_RPTS.ON-ERROR` | TRIGGER | SBAR_SRT_FK_02291, SBAR_SDP_FK, SBAR_BR_FK, SBA_SBAR_FK | – | – | MAPPED | Text Messages (FORMS_APX.apex_error_handler) |
| 325 | `SEA_BL_ACTN_RPTS.POST-QUERY` | TRIGGER | SEA_BL_ACTN_RPTS POST-QUERY | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_POST_QUERY | MAPPED | bank / branch names; query only when RPT_STA <> 1 -> SEA_BL_ACTN_RPTS_IS_READ_ONLY |
| 326 | `SEA_BL_ACTN_RPTS.KEY-DELREC` | TRIGGER | SEA_BL_ACTN_RPTS PRE-DELETE | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE | MAPPED | Delete Allowed (RPT_STA 1); CGRI$ check satisfied after PRE-DELETE |
| 328 | `SEA_BL_ACTN_RPTS.KEY-CLRBLK` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR |
| 329 | `SEA_BL_ACTN_RPTS.POST-INSERT` | TRIGGER | SEA_BL_ACTN_RPTS POST-INSERT | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_POST_INSERT | MAPPED | SEA_BL_ACTNS 10 / 11 |
| 330 | `SEA_BL_ACTN_RPTS.POST-UPDATE` | TRIGGER | ADJ_FUNS (Before Header after the branch) | 2400 | SPSS2400.ADJ_FUNS | MAPPED | field locks = Read Only conditions |
| 331 | `SEA_BL_ACTN_RPTS.PRE-BLOCK` | TRIGGER | SEA_BL_ACTN_RPTS display condition (PNLTY_STA <> 0) | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_INSERT | MAPPED | no report for a normal BL |
| 332 | `SEA_BL_ACTN_RPTS.PRE-DELETE` | TRIGGER | SEA_BL_ACTN_RPTS PRE-DELETE | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE | MAPPED | SEA_BL_ACTNS + activities |
| 333 | `SEA_BL_ACTN_RPTS.PRE-INSERT` | TRIGGER | SEA_BL_ACTN_RPTS PRE-INSERT | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_INSERT | MAPPED | sequence + activities |
| 334 | `SEA_BL_ACTN_RPTS.PRE-QUERY` | TRIGGER | SEA_BL_ACTN_RPTS PRE-QUERY | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_QUERY | MAPPED | report key from SEA_BL_ACTNS (D2) |
| 335 | `SEA_BL_ACTN_RPTS.PRE-UPDATE` | TRIGGER | SEA_BL_ACTN_RPTS PRE-UPDATE | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_UPDATE | MAPPED | payment checks, RPT_STA 3 |
| 336 | `SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | SEA_BL_ACTN_RPTS WHEN-NEW-RECORD-INSTANCE | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_NEW_RECORD | MAPPED | defaults of a new report + RPT_TYPE_DESC |
| 340 | `SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM` | TRIGGER | RPT_DT VALIDATION + DA RPT_DT WHEN-VALIDATE-ITEM | 2400 | SPSS2400.RPT_DT_VALIDATION | MAPPED | Hijri, 18-175 |
| 346 | `SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM` | TRIGGER | PNLTY_FEES VALIDATION + DA PNLTY_FEES WHEN-VALIDATE-ITEM | 2400 | SPSS2400.PNLTY_FEES_VALIDATION | MAPPED | 18-1 |
| 349 | `SEA_BL_ACTN_RPTS.RCPT_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | NULL |
| 352 | `SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM` | TRIGGER | REV_DT VALIDATION + DA REV_DT WHEN-VALIDATE-ITEM | 2400 | SPSS2400.REV_DT_VALIDATION | MAPPED | Hijri, 18-180, 18-185 |
| 353 | `SEA_BL_ACTN_RPTS.RCPT_TYPE.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | CGFK$CHK receipt look-up of a non-displayed item (W message) |
| 355 | `SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL` | TRIGGER | P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS) | 2400 | SPSS2400.NEW_BANK_LOV_BUT_PRESSED | MAPPED | CALL_BANK_LOV (D4) |
| 356 | `SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM` | TRIGGER | P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS) | 2400 | SPSS2400.NEW_BANK_LOV_BUT_PRESSED | MAPPED | bank without branch -> CALL_BANK_LOV; BANK_CD chosen by the LOV only (D4) |
| 357 | `SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | P2400_NEW_BANK_LOV_BUT (Popup LOV) | 2400 | – | MAPPED | CALL_BANK_LOV when not valid (D4) |
| 358 | `SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED | 2400 | SPSS2400.NEW_BANK_LOV_BUT_PRESSED | MAPPED | CALL_BANK_LOV |
| 365 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | WHEN-NEW-FORM-INSTANCE | 2400 | SPSS2400.WHEN_NEW_FORM_INSTANCE | MAPPED | caller parameters P_MFST_* / P_BL_SEQ -> BL; globals not needed |
| 368 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 371 | `FORM.KEY-DELREC` | TRIGGER | SEA_BL_ACTN_RPTS PRE-DELETE | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE | MAPPED | page 0 DELETE (NIB.KEY_DELREC) |
| 372 | `FORM.KEY-F5` | TRIGGER | Process form | 2400 | – | MAPPED | page 0 SAVE (NIB.KEY_F5 COMMIT) |
| 383 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 2400 | SPSS2400.PRE_QUERY | MAPPED | NIB.KEY_EXEQRY |
| 384 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS2400.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 389 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 390 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 391 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 392 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 393 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCTION CONFIRMED | 2400 | SPSS2400.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 394 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 395 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 396 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 397 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 398 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 399 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 400 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 401 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 402 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 403 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 404 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_MFST_TYPES, LOV_BL_STATUS, LOV_BL_STAGES, LOV_PNLTY_STATUS, LOV_RESPONSIBLE_COMMET, LOV_RPT_STA | – | LOV_APX.REFERENCE_CODES | MAPPED | SHPMT_TYPE / BL_TYPES / RCPT_TYPE lists of hidden items not needed |
| 405 | `CGFK$QRY_VSSL_BLS_VB_VM_FK` | PROGRAM_UNIT | POST-QUERY | 2400 | SPSS2400.POST_QUERY | MAPPED |  |
| 406 | `CGFK$CHK_VSSL_BLS_VB_VM_FK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 407 | `CGFK$QRY_VSSL_BLS_VB_SHAG_FK` | PROGRAM_UNIT | POST-QUERY | 2400 | SPSS2400.POST_QUERY | MAPPED |  |
| 408 | `CGFK$CHK_VSSL_BLS_VB_SHAG_FK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 409 | `CGFK$QRY_VSSL_BLS_VB_BO_FK` | PROGRAM_UNIT | POST-QUERY | 2400 | SPSS2400.POST_QUERY | MAPPED |  |
| 410 | `CGFK$CHK_VSSL_BLS_VB_BO_FK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 411 | `CGUV$CHK_VB_BL_NBR_UK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 412 | `CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 413 | `CGFK$CHK_SEA_BL_ACTN_RPTS_S2` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 414 | `CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR` | PROGRAM_UNIT | SEA_BL_ACTN_RPTS POST-QUERY | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_POST_QUERY | MAPPED |  |
| 415 | `CGFK$CHK_SEA_BL_ACTN_RPTS_S3` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 416 | `CGRI$CHK_SEA_BL_ACTN_RPTS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 417 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 418 | `UPDT_CNTNR_STA_CD` | PROGRAM_UNIT | EXECUTE-FUNCTION | 2400 | SPSS2400.EXEC_FUNS (updt_cntnr_sta_cd) | MAPPED | APPLY_FULL_SHORT |
| 419 | `EXEC_FUNS` | PROGRAM_UNIT | EXECUTE-FUNCTION | 2400 | SPSS2400.EXEC_FUNS / CALL_FUNCTION | MAPPED | FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION |
| 420 | `CLR_BLK` | PROGRAM_UNIT | – | – | – | DROPPED | CANCEL_PNLTY: nothing saved to clear |
| 421 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 2400 | SPSS2400.ADJ_FUNS | MAPPED | allow-list P2400_ADJ_FUNS |
| 422 | `CALL_MFST_LOV` | PROGRAM_UNIT | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | LOV form LOV_VSSL_MFSTS (D1) |
| 423 | `CALL_BLS_LOV` | PROGRAM_UNIT | SPSS2400_SEARCH (240001) | 240001 | – | MAPPED | LOV form LOV_VSSL_BLS |
| 424 | `ENABLE_PAYMENT_FIELDS` | PROGRAM_UNIT | Read Only conditions RCPT_NBR / REV_DT / NEW_BANK_LOV_BUT | 2400 | – | MAPPED | P2400_PAYMENT_UPDATE |
| 425 | `ENABLE_NON_PAYMENT_FIELDS` | PROGRAM_UNIT | Read Only conditions RPT_NOTE / PNLTY_FEES | 2400 | SPSS2400.SEA_BL_ACTN_RPTS_IS_READ_ONLY | MAPPED |  |
| 426 | `CALL_BANK_LOV` | PROGRAM_UNIT | LOV_COLL_DURTNS | – | LOV_APX.LOV_COLL_DURTNS | MAPPED | LOV form LOV_COLL_DURTNS |
| 427 | `CGFK$VSSL_BLS_PORT_CD2` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 428 | `CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 429 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 430 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 431 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 432 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 433 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 434 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 435 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 436 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 437 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 438 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 439 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 440 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 441 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 442 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 443 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 444 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 445 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 446 | `P_JOB_ID` | PARAMETER | V_JOB_ID | – | – | MAPPED | f345 session state |
| 447 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 448 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 449 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 450 | `P_PORT_TYPE` | PARAMETER | P_PORT_TYPE | – | – | MAPPED | f345 session state |
| 451 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 452 | `P_MODULE_ID` | PARAMETER | P2400_MODULE_ID | 2400 | – | MAPPED | f345 session state |
| 453 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 454 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 455 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 456 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 457 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 458 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 459 | `P_BL_SEQ` | PARAMETER | P2400_P_BL_SEQ | 2400 | – | MAPPED | caller parameter (page_url P2400_P_*) |
| 460 | `P_MFST_DT` | PARAMETER | P2400_P_MFST_DT | 2400 | – | MAPPED | caller parameter (page_url P2400_P_*) |
| 461 | `P_MFST_TYPE` | PARAMETER | P2400_P_MFST_TYPE | 2400 | – | MAPPED | caller parameter (page_url P2400_P_*) |
| 462 | `P_MFST_NBR` | PARAMETER | P2400_P_MFST_NBR | 2400 | – | MAPPED | caller parameter (page_url P2400_P_*) |
| 463 | `P_MFST_PORT_CD` | PARAMETER | P2400_P_MFST_PORT_CD | 2400 | – | MAPPED | caller parameter (page_url P2400_P_*) |

Totals: 463 objects - DROPPED 365, MAPPED 98 (frame items / triggers / guards are listed only in registry/SPSS2400_registry.sql).
