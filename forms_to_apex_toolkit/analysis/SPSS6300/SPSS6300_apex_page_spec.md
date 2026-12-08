# SPSS6300 – APEX page spec (2026-12-08)

Form: **SPSS6300** – مراجعة و استعراض حالة المانفيست (module 4002). Digest: `work/SPSS6300/digest.txt`.
Generator: `scripts/gen_apex_spss6300.py` (id base 86300, clone of gen_apex_spss6100.py, gen_common).
Package: `plsql/SPSS6300/spss6300_spec.sql` / `_body.sql` (001). LOV_APX unchanged (030).

## 1. Pages
| Page | Name | Content |
|---|---|---|
| 6300 | SPSS6300 | hero + fetch-only Form region `VSSL_MFSTS` + read-only IG `MFST_BLS` (shown when `P0_PAGE_PK` set) |
| 630001 | SPSS6300_SEARCH | LOV form LOV_VSSL_MFSTS (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR), search text, CLEAR SEARCH |

## 2. Blocks → regions
| Forms | APEX |
|---|---|
| VSSL_MFSTS (1 row, I/Q) | Form region, fetch only (no DML); PORT_CD / MFST_TYPE / MFST_NBR are the query criteria |
| MFST_BLS (control, 11 rows, PU DISP_STATUS) | read-only IG, SQL = the 10 counts (one row per status + total), sorted by STATUS_SEQ |
| MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT (LOV_VSSL_MFSTS) | Popup LOV `SPSS6300_MANIFEST_NUMBERS` (LOV_APX.LOV_MANIFEST_NUMBERS, cascade PORT_CD + MFST_TYPE, output MFST_DT) + page 630001 |
| PORT_CD | Popup LOV LOV_SD_PORTS, output name; read-only when a record is open or the user port ≠ 99 |

## 3. Functions (side drawer, SC_SYSTEM_OBJECTS 4005 / 4006 / 4003)
| Code | Rule (PU ADJ_FUNS) | APEX |
|---|---|---|
| RVIW_CRNT_MFST | manifest open | submit EXECUTE_FUNCTION → `SPSS6300.EXEC_FUNS` → SPECIFIC_MFST |
| RVIW_ALL_BLS | port set and P_CLASS_CD = 5 | submit → ALL_MFSTS(port) |
| OPEN_UNCLM_FRM | MFST_TYPE = 1 | application items P_MFST_PORT_CD / NBR / DT + redirect to page 6100 |

## 4. Deviations
| # | Forms | APEX | Decision |
|---|---|---|---|
| D1 | VSSL_MFSTS Insert Allowed (no visible save path) | fetch-only Form region, no insert | confirm |
| D2 | PROCESSED_BL_COUNT / ALL_BL_COUNT progress shown while running | not converted (one submit) | – |
| D3 | SHOW_GLOBALS: one alert per count | one success message joined by " - " | – |
| D4 | SPECIFIC_BELL: COMMIT after every BL | one commit at the end of the page request | confirm |
| D5 | RVIW_ALL_BLS runs in the Forms session | runs in the page request: may hit the APEX/HTTP timeout for a big port | **decision**: keep / DBMS_SCHEDULER job on `SPSS6300.ALL_MFSTS` |
| D6 | caller :PARAMETER.P_MFST_* | application items P_MFST_PORT_CD/TYPE/NBR/DT, cleared after use | – |
| D7 | buttons ADJUST_ALL_MFSTS / ADJUST_CURRENT_MFST, CALL_SPSS6100 (not on a canvas) | not generated: same code as RVIW_* / OPEN_UNCLM_FRM | – |
| D8 | MFST_BLS separator row "=====" | dropped | – |
| D9 | MFST_DT / ARRVL_DT / UNLD_DT WHEN-VALIDATE-ITEM (Hijri) | not needed: query-only items | – |

## 5. Trace
FORM.WHEN-NEW-FORM-INSTANCE → process WHEN-NEW-FORM-INSTANCE · VSSL_MFSTS.POST-QUERY → POST-QUERY ·
WHEN-NEW-RECORD-INSTANCE → WHEN-CREATE-RECORD + DISP_STATUS (grid SQL) · PORT_CD.WHEN-VALIDATE-ITEM → DA + validation ·
MFST_NBR.KEY-NEXT-ITEM → DA + validation + EXECUTE-QUERY · PU ADJ_FUNS → ADJ_FUNS / CHECK_FUNCTION ·
PU EXEC_FUNS, SPECIFIC_MFST, SPECIFIC_BELL, ALL_MFSTS, INIT_GLOBALS, ADJUST_GLOBALS, SHOW_GLOBALS → package members.
ON-ERROR constraint texts: none generated (the page only updates VSSL_BLS.BL_STA_CD).
