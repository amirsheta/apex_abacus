# SPSS1200 – Inventory & Migration Risk Assessment

- **Form:** SPSS1200 (module `SPSS1200`, title "MAINTAIN GOODS TYPES.", window title `Sea Goods Types`, APEX title "صيانة أنواع البضاعة"): maintenance of the goods types used in sea shipments – reference table `SEA_GOODS_TYPES` (code, description, "chassis number required?" flag, active status). The clerk adds a goods type, changes its description / flag / status and deletes a type that no bill of lading item or storage request item uses.
- **Source:** `forms/SPSS/SPSS1200_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`), CLAUDE.md §4b, §4c
- **Produced:** 2026-11-29 (step 01): mechanical sections by `work/gen_inv.py`; manual analysis in sections 1, 13–15 (sources in `work/SPSS1200/inv_man/`). Frame compared with SPSS1100 (same OLB frame without the EDI ticker; adds the NIB-style `KEY_CONTROL` role check).
- **Sources used besides the form XML:** the SPSS1100 analysis (shared frame findings, LOV `LOV_REC_STATUS`); a scan of `forms/SPSS/*_fmb.xml` for `SEA_GOODS_TYPES` (read by SPSS2120, SPSS2210, SPSS2410, SPSS3120, SPSS4130, SPSS4140, SPSS4200, SPSS7200, SPSS8150 – none calls SPSS1200).
- **Scope rule:** anything not available is marked **MISSING SOURCE** and is not guessed: the CG library `Des$Form_errors` / `CGTE$*`; the DDL of `SEA_GOODS_TYPES`, `VSSL_BL_ITEMS`, `BA_STRG_REQ_ITEMS` (column types taken from the Forms items).
