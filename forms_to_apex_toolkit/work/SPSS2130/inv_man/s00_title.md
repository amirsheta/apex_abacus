# SPSS2130 – Inventory & Migration Risk Assessment

- **Form:** SPSS2130 (Designer module for function SPSS6100 "MAINTAIN OPEN AND LEFT BILLS OF LADING"): the manifest header `VSSL_MFSTS` (chosen by number or LOV form, query only), its bills of lading `VSSL_BLS` (7 rows; only `BL_STA_CD`, `BL_CNTNRS_QTY`, `OPERATION_YARD_IN` are updatable) and the items `BL_ITEMS` (table `VSSL_BL_ITEMS`, read only) of the current BL. The side menu has 4 functions (EXEC_FUNS): three LOV forms of the current BL (containers, items, delivery orders) and `TRNFR_TO_LEFT` (commit + re-query).
- **Source:** `forms/SPSS/SPSS2130_fmb.xml` (frmf2xml output, 323 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
