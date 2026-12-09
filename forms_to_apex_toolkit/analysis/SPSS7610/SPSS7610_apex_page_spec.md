# SPSS7610 – APEX page spec (2026-12-09, Claude Code)

## 1. Pages
| Page | Name / alias | Content |
|---|---|---|
| 7610 | SPSS7610 | hero, PAGE_MESSAGE, Form region PC_VSL_PRE_ARVLS (query only, key ROWID = P0_PAGE_PK), Tabs Container CG_TAB_1 (2 tabs: master items), Tabs Container CG_M_TAB_1 (11 tabs, one grid each) |
| 761001 | SPSS7610_SEARCH | every PC_VSL_PRE_ARVLS row, one optional search text, link DOC_REF_NO → 7610 |

## 2. Layout
- Tab canvases are real Tabs Containers (CLAUDE.md 3g exception): CG_TAB_1 (نداء الإشارة / وقت الوصول المتوقع), CG_M_TAB_1 (11 tab pages).
- Read-only grids: PC_VSL_DOCS, PC_VSL_CARGO_DTLS, PC_VSL_CREWS, PC_VSL_PIER_ASSIGNS, PC_VSL_ACTL_ARVLS, PC_VSL_ARVL_RMRKS, PC_VSL_CMPLT_CRTFCTS, PC_VSL_CLRNC_CRTFCTS, PC_VSL_ACTL_DPRLS, PC_VSL_DPRL_RMRKS.
- Editable grid PC_VSL_APRVLS (i:u, 1 row), columns read-only unless `P7610_APPROVAL_MODE = 'Y'`; save = `SPSS7610.PC_VSL_APRVLS_SAVE_ROW`.
- Function APPROV_PC_VSL_OPRTN (SC_SYSTEM_OBJECTS 10050) → CHECK_FUNCTION / CALL_FUNCTION → URL of 7610 with `P7610_APPROVAL_MODE=Y` (Per Request; after SAVE query only again = Forms POST-INSERT / POST-UPDATE).

## 3. Shared components
LOV `LOV_PC_VSL_STRT_ACTN_RQST_CD` (`LOV_APX.REFERENCE_CODES`, LOV_APX unchanged 034), Text Message `PCA_PK`.

## 4. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | PC_VSL_PRE_ARVLS.POST-INSERT / POST-UPDATE call `edi_trg.database_xml_create` with the PC_VSL_APRVLS values; the block is query only, so it never fires | not called (behaviour kept, SUGGESTION in package) | **decision**: send the EDI message after saving the approval? |
| D2 | PVI_* items filled only from LOV CGFK$PC_VSL_PRE_ARVLS_PVI_VSSL (never in query mode → empty) | filled in POST_QUERY from PC_VSL_INFO by VSSL_IMO_NO (ROWNUM = 1) | **decision**: correct key of PC_VSL_INFO |
| D3 | PC_VSL_DOCS.B1 / PC_VSL_CLRNC_CRTFCTS.B1 HOST explorer.exe path+file | path + file name shown only | pending (file access) |
| D4 | EXEC_FUNS enables insert / update of the block | Per Request item P7610_APPROVAL_MODE from the function URL | done |
| D5 | Master columns not on a canvas (VSSL_STATUS_CD, CARGO_*, ARMS_EQUP_FLAG, EQUP_*, CAPTAIN_NAME) + VSSL_STATUS_CD2 buttons | not shown | done |
| D6 | Form queries all rows on entry and shows the first | page empty until a row is chosen on 761001 | done (f345 pattern) |
| D7 | Dates in NLS format YYYY/MM/DD HH24:MI:SS (Gregorian) | mask YYYY/MM/DD HH24:MI | done |
| D8 | PORT_CD KEY-LISTVAL / B1 (REP_LOV_SD_PORTS) for enter-query | search text on 761001 | done |

## 5. Trace
FORM WHEN-NEW-FORM-INSTANCE → processes PARAMETERS / Initialize form; POST-QUERY → `PC_VSL_PRE_ARVLS POST-QUERY`; ON-ERROR → FORMS_APX error handler + Text Message PCA_PK; PU EXEC_FUNS / ADJ_FUNS → DAs `APPROV_PC_VSL_OPRTN EXECUTE-FUNCTION` / `FUNCTION CONFIRMED`, process ADJ_FUNS; CG$* canvas / tab units → Tabs Containers; TMPLT units → page 0.
