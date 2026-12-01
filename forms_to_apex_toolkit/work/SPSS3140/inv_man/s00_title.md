# SPSS3140 – Inventory & Migration Risk Assessment

- **Form:** SPSS3140 (Designer module, version 10 DM-364B 25-10-2022): export container entry by the customs gate. The user types a container number (`SEARCH_BLK.SEARCH_CNTNR`); the query-only block `VC` (`VSSL_CNTNRS`, `MFST_TYPE IN (2, 6)`, `CNTNR_STA_CD` 0, newest manifest first) shows the container, the read-only block `VBI` (`VSSL_BL_ITEMS`, 3 rows) its BL items with BL / declaration / importer, and the non-database block `BL_ITEM_ENT` the entry data (date, place, remarks, exit request of the bonded area). The side menu has 2 functions (EXEC_FUNS): `ALLOW_CNTNR_ENTRY` (one `BL_ITEM_ENTRIES` row per item + container movement + activities + Tabadul DECINI) and `DELET_CONTNR_ENTRY` (delete the entries).
- **Source:** `forms/SPSS/SPSS3140_fmb.xml` (frmf2xml output, 321 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
