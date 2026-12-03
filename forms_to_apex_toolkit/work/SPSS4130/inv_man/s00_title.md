# SPSS4130 – Inventory & Migration Risk Assessment

- **Form:** SPSS4130 (window «بسم الله الرحمن الرحيم»): containers and items of a bonded-area storage request whose goods come from inside the Kingdom / another customs. The header `BA_STRG_REQS` (single record; Update / Delete Allowed = false and every item Insert Allowed = false – a **query-only selector**), and on the tab canvas `CG$M_TAB_1` the detail blocks `BA_STRG_CNTNRS` (tab «الحاويات بالطلب», **insert / delete**) and `BA_STRG_REQ_ITEMS` (tab «أصناف الطلب», **insert / update / delete**). Opened by SPSS4120 function `OPEN_IN_ITEMS` with `P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`.
- **Source:** `forms/SPSS/SPSS4130_fmb.xml` (frmf2xml output, 381 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
