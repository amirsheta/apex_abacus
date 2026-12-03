# SPSS4121 – Logic Extraction (step 02)

- **Form:** SPSS4121 (الكميات والأوزان الفعلية لأصناف طلب التخزين) → package **`LIB_APX_USR.SPSS4121` 001** (`plsql/SPSS4121/spss4121_spec.sql`, `spss4121_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS4121/SPSS4121_inventory.md`, `forms/SPSS/SPSS4121_fmb.xml`; caller `SPSS4120.CALL_FUNCTION` (`UPT_ITEMS_Q_WT`); pattern of SPSS2130 (query-only header + update-only grid, `<BLOCK>_SAVE_ROW`)
- **Shared package change:** none (`FORMS_APX`, `LOV_APX` unchanged)
- **Author / date:** Claude Code, 2026-12-02

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | The form shows only the request of the caller: `PORT_CD = P_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = to_date(P_STRG_REQ_DT, 'mi-mm-yyyy')`; it queries it on start and goes to the items | block WHERE of BA_STRG_REQS, FORM.WHEN-NEW-FORM-INSTANCE | `PARAMETERS_ENTRY` |
| R2 | The header is query only (Insert / Update / Delete Allowed = false) and shows the port name | block properties, BA_STRG_REQS.POST-QUERY / CGFK$QRY_BA_STRG_REQS_BASR_SDP | `POST_QUERY`, `PRE_INSERT`, `PRE_DELETE` |
| R3 | The items (relation CGFK$SRI_BASR_FK) are update only; only ACTL_QTY, PKGS_QTY_BALC, ACTL_WGT, PKGS_WGT_BALC are written (Designer UPD usages); all four are required | block BA_STRG_REQ_ITEMS, item properties | `BA_STRG_REQ_ITEMS_SAVE_ROW` |
| R4 | Each of the four values lies between -999999999999.9999 and 999999999999.9999 | LowestAllowedValue / HighestAllowedValue | `ACTL_QTY_VALIDATION`, `PKGS_QTY_BALC_VALIDATION`, `ACTL_WGT_VALIDATION`, `PKGS_WGT_BALC_VALIDATION` (private `range_error`) |
| R5 | SAVE commits (TOOLBAR.SAVE / KEY-F5) | TOOLBAR.SAVE.WHEN-BUTTON-PRESSED | APEX page submit (IG DML process) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `PARAMETERS_ENTRY` | function → ROWID | WHEN-NEW-FORM-INSTANCE + block WHERE | Process PARAMETERS ENTRY (`:P0_PAGE_PK := ...`) |
| `POST_QUERY` | procedure | BA_STRG_REQS.POST-QUERY | Process POST-QUERY |
| `PRE_INSERT` / `PRE_DELETE` | procedures (refusal) | Insert / Delete Allowed = false | Processes PRE-INSERT (CREATE) / PRE-DELETE (DELETE) |
| `ACTL_QTY_VALIDATION` … `PKGS_WGT_BALC_VALIDATION` | functions → error text | item ranges | grid row validations |
| `BA_STRG_REQ_ITEMS_SAVE_ROW` | procedure | block DML (update) | NATIVE_IG_DML PL/SQL Code |

Private helpers: `request_row` (P0_PAGE_PK → BA_STRG_REQS row), `range_error`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers), KEY-LISTVAL guards, KEY-HELP, ON-ERROR traps, `CG$CTRL` and the Designer canvas / block-synchronisation units (`CGLY$*`, `CGBS$*`).
- `STRG_REQ_NBR.KEY-NEXT-ITEM` / `KEY-LISTVAL` (LOV form LOV_BA_STRG_REQS), `STRG_REQ_DT.KEY-NEXT-ITEM` / `WHEN-VALIDATE-ITEM`, `SHOW_STG_REQ_LOV`: re-query helpers of a block whose WHERE is fixed to the caller's request and whose items cannot be typed (spec D2).
- `GOODS_ORIGIN_CD.POST-CHANGE` (body commented out), `EXEC_FUNS` / `ADJ_FUNS` (NULL).
- Hidden header items `TOT_CNTNRS_QTY`, `STRG_DIRECTION_CD`, `OWNER_NAME` (Visible = false, never used).
- ON-ERROR FK texts of BA_STRG_REQ_ITEMS (`SRI_VBI_FK`, `SRI_TS_FK`, `SRI_SGT_FK`, `SRI_REPRQ_FK`, `SRI_PT_FK`, `SRI_CHNG_BSC_FK`, `SRI_BSC_FK`): the form never writes an FK column, so they cannot fire; no Text Message.

## 4. Assumptions / TODO

- The caller passes `P_STRG_REQ_DT` as `FORMS_APX.HIJRI_TEXT` (SPSS4120 001) – read with `FORMS_APX.HIJRI_TEXT_TO_DATE` after `HIJRI_DATE_ERROR`.
- Grants: SELECT on `BA_STRG_REQS`, `SD_PORTS`; SELECT / UPDATE on `BA_STRG_REQ_ITEMS` for `LIB_APX_USR`.
- Deviations D1–D4: page spec §13.
