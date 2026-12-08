# SPSS6200 – APEX page spec (2026-12-08, Claude Code)

Form: maintenance of open / left BLs that came by a transfer voyage (module 2303 «بيانات بوالص المفتحات والمتروكات
بالميناء الجاف»). Clone of SPSS6100 (same action / report / ticked-BL logic) with a transfer-letter header.

## 1. Files
| File | Content |
|---|---|
| `plsql/SPSS6200/spss6200_spec.sql`, `_body.sql` | package SPSS6200 001 |
| `plsql_templates/lov_apx.sql` | LOV_APX 030: new `LOV_SEA_TRANSFER_VOYAGES` (rollback `rollback/LOV_APX/v029/`) |
| `scripts/gen_apex_spss6200.py` | generator (gen_common, id base 86200), clone of gen_apex_spss6100.py |
| `apex/SPSS6200/f345_spss6200.sql` | component export, pages 6200 + 620001 |

## 2. Layout
| Forms | APEX |
|---|---|
| TRNF_LTRS (SHPMTS_TRNFR_LETRS, 1 row, WHERE DEST_PORT_CD = NVL(P_CURR_PORT_CD)) | fetch-only Form region `TRNF_LTRS`, key ROWID = P0_PAGE_PK |
| L_STL_SRCE_PORT_CD + PORTS_LOV | Popup LOV `LOV_SD_PORTS`, output PORT_NAME |
| L_STL_VYG_NBR + LOV form LOV_SEA_TRNFR_VYGS | Popup LOV `SPSS6200_TRANSFER_VOYAGES` (output L_STL_VYG_DT) + search page 620001 |
| BLS_DOMAIN | Select List `LOV_LEFT_MAINT_DOMAIN` (shared with SPSS6100), Per Session, submit BLS_DOMAIN |
| TRNFR_MFSTS (2 rows, query) | RDS tab: read-only IG |
| TRNFR_ITEMS (4 rows, BL_INCLUDE_FLAG only) | RDS tab: editable IG, ticks in collection `SPSS6200_SELECTED_BLS` |
| SEA_BL_ACTNS / SEA_BL_ACTN_RPTS (1 row each) | RDS tabs: Static regions, saved by `SPSS6200.SAVE_ACTION` (shown for domains 1–5) |
| SEA_BL_ACTNS query | RDS tab: read-only IG of the actions of the voyage's BLs |
| Side menu (7 functions) | page 0 drawer, CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS; CD5/CD10/CD20 → dialogs 9007/9009/9010 |

## 13. Deviations
| # | Forms | APEX | Decision |
|---|---|---|---|
| D1 | voyage chosen by typing + KEY-NEXT-ITEM (1 letter → query, more → LOV form) | Popup LOV (no manual entry) + search page 620001 | as SPSS6100 MFST_NBR |
| D2 | TRNFR_ITEMS shows the BLs of the current TRNFR_MFSTS record | one grid with the BLs of every transfer manifest of the voyage (columns VYG_MFST_NBR / VSSL_MFST_NBR) | review at UAT |
| D3 | BL_INCLUDE_FLAG non-database item | collection SPSS6200_SELECTED_BLS (VSSL_BLS ROWIDs), LOV_YES_NO 1 / 2 | as SPSS6100 |
| D4 | domains 10 / 11: PRE-QUERY sets no WHERE (the previous one stays) | every BL of the voyage | user to confirm |
| D5 | actions of the current BL; delete of a report (KEY-DELREC, ACTIVITY 18-6-2) | read-only grid of all actions of the voyage; delete not converted | as SPSS6100 D5 |
| D6 | days rule (DAYS_BEFORE_BL_LEFT) tested once on the current record, failure stops the save | tested per ticked BL; a refused BL is skipped and listed | as SPSS6100 |
| D7 | REF_NBR prompt changes by action / report type | one label «رقم البيان»; Required for actions 4, 5, 6, 12 checked in VALIDATE_RPT | UI only |
| D8 | TRNFR_TO_LEFT = COMMIT_FORM with :GLOBAL.TRNFR_BLS 1 (report saved too) | EXEC_FUNS: actions ACTN_STA_CD 2 without a report | as SPSS6100 D7 |
| D9 | CONFIRM_TRNFR_TO_LEFT searches SEA_BL_ACTNS.PORT_CD = manifest port, but the actions are written with PORT_CD = user port (never found when the ports differ) | searches MFST_PORT_CD = manifest port | **user to confirm** (Forms bug fixed) |
| D10 | each BL is acted on with the keys of the *current* TRNFR_ITEMS record (MFST_TYPE / VSSL_MFST_NBR / DT) | each BL with its own vessel manifest | Forms bug when BLs of 2 manifests are ticked |
| D11 | CD15_BL_ACTNS opens LOV_SEA_BL_ACTNS | message, the actions grid lists them | as SPSS6100 D9 |

## Admin
- SC_SYSTEM_OBJECTS rows for the 7 functions of module 2303 (TMPLT), as SPSS6100.
- Grants of LIB_APX_USR on SHPMTS_TRNFR_LETRS / _MFSTS / _ITEMS (see spec header of the package).
