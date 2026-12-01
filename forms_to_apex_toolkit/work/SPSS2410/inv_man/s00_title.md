# SPSS2410 – Inventory & Migration Risk Assessment

- **Form:** SPSS2410 (title `SPSS2410`, window `CGSO$WINDOW_1`): shortage / excess (variance) of the items of an incoming sea BL. One base-table block `VSSL_BL_ITEMS` (table `VSSL_BL_ITEMS`, single record): the BL is fixed by the caller parameters `P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_BL_SEQ` (function `OPEN_ITEMS_FRM` of SPSS2400 for a penalty BL); the user picks a BL item (`ITEM_SEQ`, LOV form `LOV_VSSL_BL_ITEMS`) and records its variance type, quantity and weight (`VARIANCE_STA_CD`, `VARIANCE_QTY`, `VARIANCE_WT` – the only updatable columns of the Designer table usage). `EXEC_FUNS` / `ADJ_FUNS` are `NULL` (no side-menu function).
- **Source:** `forms/SPSS/SPSS2410_fmb.xml` (frmf2xml output, 273 KB); LOV form `forms/COMMON/lov_forms/LOV_VSSL_BL_ITEMS_fmb.xml`
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
