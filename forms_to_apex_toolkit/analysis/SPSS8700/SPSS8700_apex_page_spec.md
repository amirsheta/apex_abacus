# SPSS8700 - APEX page spec (2026-12-16)

Inquiry form (query only), not a report: no RDF in forms/SPSS/reports, no REP.Run_Product; no other fmb has the block
SEARCH_PERIOD, so it is not a copy of a converted screen.

## Layout (page 8700, no search page, no DML)
- Hero (TITLE). Static region SEARCH_PERIOD: PORT_CD (Popup LOV LOV_SD_PORTS, Required, output PORT_NAME),
  MFST_TYPE (Select List LOV_MFST_TYPES, default 1, Required), PERIOD_STRT / PERIOD_END (Hijri), BL_NBR, CNTNR_MARK
  (Upper), ITEM_MARK; button SEARCH (DA: SPSS8700.SEARCH_CHECK + refresh of the 5 grids; Enter in ITEM_MARK the same).
- Tabs Container CG_M_TAB_1: read-only IGs VSSL_MFSTS, VSSL_CNTNRS, VSSL_BLS, VSSL_BL_ITEMS, BL_OWNER (POST-QUERY names as
  joins / scalar subqueries, list items decoded with the Forms values, Hijri dates FORMS_APX.HIJRI_TEXT).
- Tabs Container CG_TAB_1: 5 static tab pages (voyage, DO, declaration, storage request, load permit) filled by
  SPSS8700.BL_DETAILS on the selection of the BL grid (P8700_BL_ROW_ID); pages 4 / 5 hidden for P_CURR_PORT_CD 34.

## Deviations
| # | Decision |
|---|---|
| D1 | Port 34 is turned into 30 (as Forms) only when the port item is empty on load; head office enters the port. |
| D2 | Forms blocks follow the current record of the other blocks (cross WHERE on :VSSL_BLS.MFST_NBR ...). APEX: every grid uses the search items; a BL / container / item mark restricts the other grids to manifests holding a match (EXISTS). Master-row drill-down between the tabs is not converted. |
| D3 | Functions DSP_BL_CNTNRS / DSP_CNTNR_BLS (EXEC_FUNS / ADJ_FUNS, they open other forms) not converted; to add as dialogs if needed. |
| D4 | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (status 33 shown as 6/7/8/12/21 to user type 3, not saved) not converted. |
| D5 | The *_LOV_BUT buttons of the query blocks served Enter-Query criteria; replaced by the grid column filters / search. |
| D6 | Menu parameter P_MFST_TYPE (fixes and locks MFST_TYPE) and the broker rule of ITEM_MARK KEY-NEXT-ITEM (P_BRKR_NBR + P_USER_TYPE 3 must enter a mark) not converted. |
| D7 | Forms period compare TO_CHAR(..,'YYYY-MM-MI') kept in the grid SQL. |

Parity: all visible items present; VSSL_BLS.BL_NBR / VSSL_BL_ITEMS.ITEM_MARK "not locked / maxlen" lines are false matches on the search items P8700_BL_NBR / P8700_ITEM_MARK (grid columns are read-only); buttons per D5; LSIDE / TOOLBAR = page 0.
