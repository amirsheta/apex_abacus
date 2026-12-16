# SPSS2160 - APEX page spec (طلبات تجيير البوالص) - 2026-12-16

Source digest: `work/SPSS2160/digest.txt` (+ LOV form `work/SPSS2160/lov_digest.txt`). Forms version 2.

## Layout
- Page 2160 `SPSS2160`: hero + fetch-only Form region `BILL_TRANSFORM_RQSTS` (key ROWID = P0_PAGE_PK), 12-column rows:
  request / parties / BL+manifest (all locked) -> manifest section (employee, head, reject reason, date) ->
  central operations (employee, manager, reject reason, date) -> `WAITING_MESSAGE`.
- Page 216001 `SPSS2160_SEARCH` = LOV form LOV_TRANSFORM_NBRS (REP_BTN): requests status 1 waiting for the user's role.
- Shared: LOV `LOV_TRANSFORM_REQ_STAT` (LOV_APX.REFERENCE_CODES, no LOV_APX change), Text Messages TBILR_*.
- Package SPSS2160 001: P0_PAGE_PK_CHECK, WHEN_NEW_FORM_INSTANCE, USER_ROLE, POST_QUERY, STAGE_IS_READ_ONLY,
  PRE_UPDATE, REFUSE_INSERT_DELETE.

## Deviations (need the user)
| # | Forms | APEX |
|---|---|---|
| D1 | user not in class 28 / 14 -> alert + EXIT_FORM | error page from the Before Header process |
| D2 | POST-QUERY STR.DISPALERT "المعاملة في انتظار ..." | Display Only item تنبيه on the page |
| D3 | Forms DML + WHEN-LIST-CHANGED dates | PRE_UPDATE writes the row; read-only stages keep stored values; decision date set at save when the decision changed |
| D4 | FK LOVs on SHPG_AGNT_NBR / REP_NBR / SALES / BUYER / BL_SEQ | dropped: items query-only, insert never allowed |
| D5 | DECISION_STAGING DEC_FIN_MGR = 2 tests SECURITY_DECISION_EMP = 2 | kept verbatim (probably FINANCIAL_DECISION_EMP) |
| D6 | LOV form gets P_PORT_CD (unused) / P_USER_ID | no port filter; user = SSO_APP_USER; roles by GNRL PORT_CD setting |
| D7 | POST-QUERY fills SECURITY_EMP / SECURITY_MNGR with the user for every role | kept verbatim |
| D8 | REJECT_DESCRIPTION_SECURITY / _FINANCE, SECURITY_ / FINANCIAL_DECISION_MGR_DATE | P2160_REJECT_REASON_*, P2160_*_DECISION_DATE (> 30 bytes) |
| D9 | user with several roles: the last POST-QUERY branch wins | kept |

Parity (forms_parity.py): 6 lines explained above (D8 x4, LABEL1 / LABEL2 width 0) + REP_BTN = page 0 SEARCH.
