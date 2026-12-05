# SPSS4140 – Inventory & Migration Risk Assessment

- **Form:** SPSS4140 (window «بسم الله الرحمن الرحيم»): items and containers of a bonded-area storage request whose goods come from the customs yard (`GOODS_ORIGIN_CD` 1). The header `BA_STRG_REQS` (single record, query only), and on the tab canvas `CG$M_TAB_1` the detail blocks `BA_STRG_REQ_ITEMS` (tab «أصناف الطلب»: a manifest BL is attached on insert by `ATTCH_BL_ITEMS` and detached on delete by `DETACH_BL_ITEMS`) and `BA_STRG_CNTNRS` (tab «الحاويات بالطلب»: alternate containers, status 3). Side-menu functions `CNTNR_UNPACK`, `ADD_NEW_CNTNR`, `MV_ALL_ITEMS_TO_NEW_CNTNR`, `MV_ITEM_TO_NEW_CNTNR`. Opened by SPSS4120 function `OPEN_OUT_ITEMS` with `P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`.
- **Source:** `forms/SPSS/SPSS4140_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
