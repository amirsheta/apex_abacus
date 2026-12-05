# SPSS4200 – Inventory & Migration Risk Assessment

- **Form:** SPSS4200: repackaging requests of the bonded area. The request `BA_REPKG_REQS` (single record, insert / update / delete, number from `PRE-INSERT` in the fiscal year) on an accepted storage request (`BA_STRG_REQS`, `REQ_STA_CD` 4), the storage item being repackaged `BA_STRG_REQ_ITEM2` (single record of `BA_STRG_REQ_ITEMS`, chosen by `STRD_ITEM_SEQ`, attached to the request by `REPKG_REQ_NBR` / `REPKG_REQ_DT`) and its resulting items `BA_RPKG_RSLTD_ITEMS` (3 rows; the item balances `PKGS_QTY_BALC` / `PKGS_WGT_BALC` move with them). Side-menu functions `TRNFR2REVIEW`, `REJECT_REQ`, `ACCEPT_REQ`, `CRRCT_REQ`, `DEL_ALL`, `PRINT_REQ`, `OPEN_IN_ITEMS`, `OPEN_OUT_ITEMS`.
- **Source:** `forms/SPSS/SPSS4200_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
