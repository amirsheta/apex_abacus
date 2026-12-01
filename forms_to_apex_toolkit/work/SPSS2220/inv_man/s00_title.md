# SPSS2220 – Inventory & Migration Risk Assessment

- **Form:** SPSS2220 (Designer module for function SPSS6200; its module description was copied from SPSS6100): enquiry on a transfer voyage. The voyage header `TRNF_LTRS` (table `SHPMTS_TRNFR_LETRS`, chosen by port + voyage number or the LOV form), its transfer manifests `TRNFR_MFSTS` (table `SHPMTS_TRNFR_MFSTS`, 5 rows) and the transferred BL items `TRNFR_ITEMS` (table `SHPMTS_TRNFR_ITEMS`, 8 rows) of the current manifest. Every block is query only. The side menu has the functions of `EXEC_FUNS`: three LOV forms of the current BL (containers, items, delivery orders) and `TRNFR_TO_LEFT` (COMMIT_FORM, nothing to commit here).
- **Source:** `forms/SPSS/SPSS2220_fmb.xml` (frmf2xml output, 292 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
