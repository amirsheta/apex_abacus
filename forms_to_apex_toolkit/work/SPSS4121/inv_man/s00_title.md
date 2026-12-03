# SPSS4121 – Inventory & Migration Risk Assessment

- **Form:** SPSS4121 (window «بسم الله الرحمن الرحيم»): actual quantities / weights of the items of a bonded-area storage request after the inspection. The header `BA_STRG_REQS` (single record, **query only**, block WHERE = the caller parameters `P_PORT_CD` / `P_STRG_REQ_NBR` / `P_STRG_REQ_DT`) and its items `BA_STRG_REQ_ITEMS` (8 rows, **update only**: `ACTL_QTY`, `PKGS_QTY_BALC`, `ACTL_WGT`, `PKGS_WGT_BALC`). Opened by SPSS4120 function `UPT_ITEMS_Q_WT`.
- **Source:** `forms/SPSS/SPSS4121_fmb.xml` (frmf2xml output, 196 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
