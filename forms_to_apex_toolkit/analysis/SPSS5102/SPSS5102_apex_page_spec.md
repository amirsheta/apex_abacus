# SPSS5102 - APEX page spec (ربط البيان بأذونات التسليم)

Source: forms/SPSS/SPSS5102_fmb.xml (:GLOBAL.current_ver 3, 05-08-2026), digest work/SPSS5102/digest.txt. Generator
scripts/gen_apex_spss5102.py (clone of gen_apex_spss5101.py), package plsql/SPSS5102 version 001, LOV_APX unchanged
(060, LOV_DIRECTION_DECLARATIONS of version 054 reused through the new shared LOV SPSS5102_DECLARATIONS).

## 1. What the form does
The user picks a declaration (DCLTN_NBR + Hijri DCLTN_DT, LOV form LOV_DCLTN); POST-BLOCK keeps its DCLTN_ISN in
:GLOBAL.DCLTN_ISN. In SEA_DLVY_ORDERS the user queries a delivery order by DO_NBR (PRE-QUERY: number needed; rows not
attached or attached to this declaration, DO_ISS_DT >= 01-01-1447). Ticking U_DO copies the declaration ISN into
SEA_DLVY_ORDERS.DCLTN_ISN; TOOLBAR.SAVE (label 'ربط') commits; POST-DATABASE-COMMIT sends the declaration to Mawani when
the customs setting MWANI_SEND_DATA = 1. Unticking an attached order is refused ('يتم الفصل من خلال وظيفة أخرى').
SEA_DLVY_ITEMS shows the items of the current order (query only).

## 2. Layout (page 5102, no search page, no functions)
| Forms | APEX |
|---|---|
| block DECLARATIONS (1 row, nothing saved) | query-only Form region DECLARATIONS (ROWID = P0_PAGE_PK) |
| DCLTN_NBR + DCLTN_BUT / KEY-LISTVAL -> PU LOV_DCLTN | Popup LOV P5102_DCLTN_NBR, new shared LOV SPSS5102_DECLARATIONS (SPSS5101_DECLARATIONS is bound to P5101_DCLTN_DIRECTION), Additional Output DCLTN_DT; DCLTN_BUT = the Popup LOV button |
| DCLTN_DT (Hijri, Enabled No) | locked readonly Text Field |
| DCLTN_NBR.KEY-NEXT-ITEM / POST-BLOCK | button EXECUTE_QUERY / Enter -> SPSS5102.DCLTN_EXECUTE_QUERY |
| SEA_DLVY_ORDERS enter-query DO_NBR / DO_ISS_DT | static region ORDER_SEARCH: P5102_DO_NBR / P5102_DO_ISS_DT (Per Session, query fields - parity "not locked" is expected), button ORDERS_QUERY / Enter -> ORDERS_EXECUTE_QUERY; validations DO_NBR / DO_ISS_DT |
| block SEA_DLVY_ORDERS (4 rows, U, Q) | read-only IG in an RDS, link column = current order (P5102_ORDER_PK, Per Session); U_DO shown as text مرتبط / غير مرتبط |
| U_DO tick + TOOLBAR.SAVE ('ربط') + POST-DATABASE-COMMIT | button ATTACH in region CURRENT_ORDER + confirm DA -> SPSS5102.ATTACH_DECLARATION |
| block SEA_DLVY_ITEMS (6 rows, Q, ORDER BY PRCSD_ITEM_SEQ) | read-only IG in the RDS, items of P5102_ORDER_PK; no ORDER BY (IG rule) |
| DCLTN_NBR_OLD / DCLTN_DT_OLD / U_T (no canvas), EXEC_FUNS / ADJ_FUNS (NULL) | not on the page |

## 3. Deviations (decision points)
| # | Deviation | Why | Status |
|---|---|---|---|
| D1 | U_DO check box + SAVE = one button ATTACH on the current order (one order per click; Forms could tick several rows of the query and save once) | IG check box column not in the shared writers; query is by one DO_NBR | confirm |
| D2 | Declaration LOV filtered on P_CURR_PORT_CD and import types (as SPSS5101 D2); Forms LOV_DCLTN gets only DCLTN_NBR | same LOV as 5101 | confirm |
| D3 | Forms DCLTN_NBR WHEN-VALIDATE-ITEM counts DCLTN_GATE_TRANS on V_DCLTN_ISN never set = dead check; not applied. Key only checked to exist (APEX text) | verbatim behaviour | confirm (apply the released check?) |
| D4 | DO_ISS_DT >= 01-01-1447 of PRE-QUERY (block WHERE says 1446, PRE-QUERY replaces it); the hard-coded year kept | verbatim | confirm (yearly change?) |
| D5 | APEX confirm 'سيتم ربط إذن التسليم بالبيان' (Forms: none) and success text 'تم ربط إذن التسليم بالبيان' | UX | proposed |
| D6 | No untick on the page: detaching is SPSS5101; an order already attached gives 'إذن التسليم مرتبط بهذا البيان' | the Forms untick only raised an error | proposed |
| D7 | Mawani call in the same request after a SAVEPOINT: an error rolls back only the Mawani part and shows 'حدث خطأ اثناء إرسال البيانات إلي مؤاني'; the attach is committed by the page (Forms: commit, then call + COMMIT) | APEX transaction | confirm |
| D8 | ORDERS_QUERY with exactly one row makes it the current order | Forms first record is current | proposed |

## 4. Package SPSS5102 001
P0_PAGE_PK_CHECK, ORDER_PK_CHECK, DCLTN_DT_VALIDATION, DCLTN_NBR_VALIDATION, DCLTN_EXECUTE_QUERY,
DECLARATIONS_POST_QUERY, DO_NBR_VALIDATION, ORDERS_EXECUTE_QUERY, ATTACH_DECLARATION, PKG_VERSION.

## 5. Parity (scripts/forms_parity.py SPSS5102)
11 visible items, 2 to explain: DO_NBR / DO_ISS_DT "not locked" = query fields of region ORDER_SEARCH (grid columns
are read only); BUTTON DCLTN_BUT = Popup LOV button of P5102_DCLTN_NBR.
