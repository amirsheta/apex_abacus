# SPSS3141 – Inventory & Migration Risk Assessment

- **Form:** SPSS3141 (Designer module, Form Generator 10-01-2022): requests to bring a container into customs (طلبات إدخال الحاويات إلى الجمرك – no Forms title, assumption §15 #1). One base-table block `CNTNRS_IN_OUT_REQUEST` (`WHERE CNTNR_REQ_TYPE = 1`, insert / update, Delete Allowed = false): port, request serial (sequence), representative, container mark and type, request type, date and status. A queried request can only change its status, and only while it waits for approval (PRE-RECORD); approving it adds the container movement (`PRE-UPDATE` → `INS_CNTNRS_MOVMENTS` → `SEA_SHPMT.CNTNR_MOVMENT(…, 5, 8, …)`). No side-menu function (EXEC_FUNS / ADJ_FUNS are `NULL`).
- **Source:** `forms/SPSS/SPSS3141_fmb.xml` (frmf2xml output, 270 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
