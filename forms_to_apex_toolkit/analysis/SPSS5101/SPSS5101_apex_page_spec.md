# SPSS5101 - APEX page spec (فصل البيان عن أذونات التسليم)

Source: forms/SPSS/SPSS5101_fmb.xml (module SPSS5101_PROD, :GLOBAL.current_ver 3, 27-08-2023), digest
work/SPSS5101/digest.txt. Generator scripts/gen_apex_spss5101.py (clone of gen_apex_spss7502.py), package
plsql/SPSS5101 version 001, LOV_APX unchanged (060, function LOV_DIRECTION_DECLARATIONS of version 054 reused).

## 1. What the form does
The user types / picks an import declaration (DCLTN_NBR + Hijri DCLTN_DT; status 5, type 1, no DCLTN_GATE_TRANS row).
The delivery orders of the declaration (SEA_DLVY_ORDERS WHERE DCLTN_ISN = the declaration) and the items of the current
order (SEA_DLVY_ITEMS) are shown, query only. TOOLBAR.SAVE (label 'فصل') detaches the declaration: for the BL of the
delivery item LIB_USR.DO_SEA.DEATTACH_VSSL_BLS_DO, BL / item status 1 (PORT_TYPE 1) or 21 (PORT_TYPE 2), delete
DEC_SEA_CRGO_DTL_LNK (PRE-INSERT / UPDATE_BTN), then SEA_DLVY_ORDERS.LAST_DCLTN_ISN := DCLTN_ISN, DCLTN_ISN := NULL
(ON-COMMIT). DELETE_DO_NBR deletes the order (not when a gate transaction exists).

## 2. Layout (page 5101, no search page, no functions)
| Forms | APEX |
|---|---|
| block DECLARATIONS (1 row, IUQ, nothing really saved) | query-only Form region DECLARATIONS (ROWID = P0_PAGE_PK) |
| DCLTN_NBR (non-db, Required) + DCLTN_BUT / KEY-LISTVAL -> PU LOV_DCLTN (LOV form LOV_DCLTN) | Popup LOV P5101_DCLTN_NBR, shared LOV SPSS5101_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS), Additional Output DCLTN_DT; DCLTN_BUT = the Popup LOV button |
| DCLTN_DT (non-db Hijri, Required, Enabled No) | locked readonly Text Field P5101_DCLTN_DT (filled by the LOV) |
| DCLTN_NBR.KEY-NEXT-ITEM timer EXIST + WHEN-TIMER-EXPIRED | button EXECUTE_QUERY / Enter -> SPSS5101.DCLTN_EXECUTE_QUERY |
| DCLTN_NBR / DCLTN_DT WHEN-VALIDATE-ITEM | validations + DA FOS DCLTN_DT_VALIDATION / DCLTN_NBR_VALIDATION |
| block SEA_DLVY_ORDERS (4 rows, Q) | read-only IG SEA_DLVY_ORDERS in a Region Display Selector; link column = current order (P5101_ORDER_PK, Per Session, URL-safe ROWID) |
| block SEA_DLVY_ITEMS (6 rows, Q, ORDER BY PRCSD_ITEM_SEQ) | read-only IG SEA_DLVY_ITEMS (RDS), items of P5101_ORDER_PK; no ORDER BY (IG rule) |
| SEA_DLVY_ORDERS.DELETE_DO_NBR (row button) | page button DELETE_DO_NBR in region CURRENT_ORDER + confirm DA -> SPSS5101.DELETE_DELIVERY_ORDER |
| TOOLBAR.SAVE ('فصل') -> PRE-INSERT/UPDATE + ON-COMMIT | page button DETACH in CURRENT_ORDER + confirm DA -> SPSS5101.DETACH_DECLARATION |
| U_T (not on a canvas), EXEC_FUNS / ADJ_FUNS (NULL) | not needed (same code as DETACH / no functions) |
| DCLTN_NBR_OLD / DCLTN_DT_OLD (not on a canvas) | not on the page (old copies of the key items) |

## 3. Deviations (decision points)
| # | Deviation | Why | Status |
|---|---|---|---|
| D1 | No search page: the declaration key is the search; page 510001 (SPSS5100) finds orders, not declarations | Forms enter-query on the key | proposed |
| D2 | LOV of the declaration filtered on P_CURR_PORT_CD and import types 1 / 2 (Forms LOV_DCLTN: DCLTN_NBR only, all ports); the key check itself has no port (as Forms) | user sees the port's declarations | confirm |
| D3 | Detach works on every BL of the items of the current order; Forms PU UPDATE_BTN uses only the current SEA_DLVY_ITEMS record (cursor FROM DUAL) | Forms leaves other BLs attached | confirm |
| D4 | DELETE_DO_NBR resets every item of the order and deletes all its items; Forms resets only the current item and deletes items of the current BL (the order delete then fails on other BLs and the error is swallowed) | consistency | confirm |
| D5 | One confirm for detach; Forms asks twice (PRE-INSERT and ON-COMMIT) | UX | proposed |
| D6 | Errors inside delete / detach roll back the whole request; Forms commits step by step (FORMS_DDL COMMIT) and shows 'Error WHILE ...' | APEX transaction | proposed |
| D7 | The DEATTACH_VSSL_BLS_DO text (Forms: 'ERROR' alert without failure) is shown with the success message | no failure in Forms | proposed |
| D8 | The declaration status is checked again at DETACH (Forms: only when validated) | data may change | proposed |
| D9 | VSSL_BLS DLVRY_PORT_CD lookup kept without port (as Forms); several rows = ORA-01422 | verbatim | check data |

## 4. Package SPSS5101 001
P0_PAGE_PK_CHECK, ORDER_PK_CHECK, DCLTN_DT_VALIDATION, DCLTN_NBR_VALIDATION, DCLTN_EXECUTE_QUERY,
DECLARATIONS_POST_QUERY, DELETE_DELIVERY_ORDER, DETACH_DECLARATION, PKG_VERSION.

## 5. Parity (scripts/forms_parity.py SPSS5101)
11 visible items, 0 to explain; the BUTTON lines: DCLTN_BUT = Popup LOV button of P5101_DCLTN_NBR, DELETE_DO_NBR = page
button of region CURRENT_ORDER.
