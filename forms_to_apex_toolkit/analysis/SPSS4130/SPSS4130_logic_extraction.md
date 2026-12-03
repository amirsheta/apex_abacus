# SPSS4130 – Logic Extraction (step 02)

- **Form:** SPSS4130 (حاويات وأصناف طلب التخزين بمنطقة الإيداع) → package **`LIB_APX_USR.SPSS4130` 001** (`plsql/SPSS4130/spss4130_spec.sql`, `spss4130_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS4130/SPSS4130_inventory.md`, `forms/SPSS/SPSS4130_fmb.xml`; caller `SPSS4120.CALL_FUNCTION` (`OPEN_IN_ITEMS`); patterns of SPSS4121 (header by caller parameters) and SPSS3120 (grid row save with activity)
- **Shared package change:** `LOV_APX` **016** – new `LOV_BA_STRG_CNTNRS` (previous version `rollback/LOV_APX/v015/`); `FORMS_APX` unchanged
- **Author / date:** Claude Code, 2026-12-02

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | The form shows the caller's request (`PORT_CD` / `STRG_REQ_NBR` / `STRG_REQ_DT` = `P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`) | FORM.WHEN-NEW-FORM-INSTANCE, BA_STRG_REQS.PRE-QUERY | `PARAMETERS_ENTRY` |
| R2 | The header is not changed here (Update / Delete Allowed = false, every item Insert Allowed = false) and shows the port name | block / item properties, POST-QUERY | `POST_QUERY`, `PRE_INSERT`, `PRE_DELETE` |
| R3 | Request status 4 (accepted) or 6 (bound to a delivery permit) makes both detail blocks query only | WHEN-NEW-RECORD-INSTANCE of both blocks | `BA_STRG_CNTNRS_IS_READ_ONLY`, `BA_STRG_REQ_ITEMS_IS_READ_ONLY`, private `refuse_when_closed` |
| R4 | A container mark is 4 capital letters, a space and at least 4 digits | STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM | `STRD_CNTNR_MRK_VALIDATION` |
| R5 | The container type must exist and be active (18-64); it sets the tare weight to MIN_TARE_WGT and shows the type name | STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, CGFK$CHK_BA_STRG_CNTNRS_BSC_CT | `STRD_CNTNR_TYPE_CD_VALIDATION`, `CNTNR_TYPE_CD_VALIDATE_ITEM` |
| R6 | The tare weight is at least MIN_TARE_WGT of the type | STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM (`:GLOBAL.MIN_TARE_WGT`) | `STRD_CNTNR_TARE_WGT_VALIDATION` |
| R7 | The goods weight is > 0 (18-62) and ≥ the sum of ACTL_WGT of the container's items (18-63) | STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM | `STRD_CNTNR_GDS_WGT_VALIDATION` |
| R8 | A new container gets `STRD_CNTNR_SEQ = NVL(MAX + 1, 1)` of the request; containers are never updated | BA_STRG_CNTNRS.PRE-INSERT, Update Allowed = false | `BA_STRG_CNTNRS_SAVE_ROW` |
| R9 | The goods type must exist and be active (18-202); MARK_REQ = 1 → package type 2 «وحدة», quantity 1, both not entrable, mark / chassis required | GDS_TYPE_CD.WHEN-VALIDATE-ITEM | `GDS_TYPE_CD_VALIDATION`, `GDS_TYPE_CD_WHEN_VALIDATE_ITEM`, `STRD_ITEM_MARK_VALIDATION`, `BA_STRG_REQ_ITEMS_SAVE_ROW` |
| R10 | The package type must exist and be active (18-201) | PKG_TYPE_CD.WHEN-VALIDATE-ITEM | `PKG_TYPE_CD_VALIDATION`, `PKG_TYPE_CD_WHEN_VALIDATE_ITEM` |
| R11 | The container of an item shows its mark (unknown container: warning only) | STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM | `STRD_CNTNR_SEQ_VALIDATE_ITEM` |
| R12 | New item (origin 2 / 3): balances = actual quantity / weight, `STRD_ITEM_SEQ = NVL(MAX + 1, 1)`; insert / update / delete logged by `activity.ADD_ACTIVITY(18, 9, 1/2/3, PORT!NBR!DT!SEQ)` | BA_STRG_REQ_ITEMS.PRE-INSERT / PRE-UPDATE / PRE-DELETE | `BA_STRG_REQ_ITEMS_SAVE_ROW` (private `add_activity`, `item_key`) |
| R13 | Weights / quantities lie between -999999999999.9999 and 999999999999.9999; codes in their ranges | Lowest / HighestAllowedValue | `*_VALIDATION` (private `range_error`) |
| R14 | Constraint errors show the Designer texts (FK / PK) | ON-ERROR of both blocks, CGTE$CHECK_CONSTRAINT_VIO | Text Messages (page spec §11) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `PARAMETERS_ENTRY` | function → ROWID | WHEN-NEW-FORM-INSTANCE + PRE-QUERY | Process PARAMETERS ENTRY |
| `POST_QUERY` | procedure | BA_STRG_REQS.POST-QUERY | Process POST-QUERY |
| `PRE_INSERT` / `PRE_DELETE` | procedures (refusal) | header Insert / Delete not allowed | Processes PRE-INSERT (CREATE) / PRE-DELETE (DELETE) |
| `BA_STRG_CNTNRS_IS_READ_ONLY` / `BA_STRG_REQ_ITEMS_IS_READ_ONLY` | BOOLEAN | WHEN-NEW-RECORD-INSTANCE | grid column read-only conditions |
| `STRD_CNTNR_MRK_VALIDATION`, `STRD_CNTNR_TYPE_CD_VALIDATION`, `STRD_CNTNR_TARE_WGT_VALIDATION`, `STRD_CNTNR_GDS_WGT_VALIDATION` | functions → error text | container item triggers | grid row validations |
| `CNTNR_TYPE_CD_VALIDATE_ITEM` (full name `STRD_CNTNR_TYPE_CD_WHEN_VALIDATE_ITEM`, > 30 bytes) | procedure | STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM | column DA (native server code) |
| `BA_STRG_CNTNRS_SAVE_ROW` | procedure | block DML + PRE-INSERT | NATIVE_IG_DML PL/SQL Code |
| `GDS_TYPE_CD_VALIDATION`, `STRD_ITEM_MARK_VALIDATION`, `PKG_TYPE_CD_VALIDATION`, `ACTL_QTY_VALIDATION`, `ACTL_WGT_VALIDATION` | functions → error text | item triggers / ranges | grid row validations |
| `GDS_TYPE_CD_WHEN_VALIDATE_ITEM`, `PKG_TYPE_CD_WHEN_VALIDATE_ITEM`, `STRD_CNTNR_SEQ_VALIDATE_ITEM` (full name `STRD_CNTNR_SEQ_WHEN_VALIDATE_ITEM`) | procedures | item side effects | column DAs (native server code) |
| `BA_STRG_REQ_ITEMS_SAVE_ROW` | procedure | block DML + PRE-INSERT / UPDATE / DELETE | NATIVE_IG_DML PL/SQL Code |

Private helpers: `request_row`, `request_is_closed`, `refuse_when_closed`, `add_activity` (ACTIVITY_DB), `item_key`, `range_error`, `mark_required`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers), KEY-LISTVAL guards, KEY-HELP, `CG$CTRL` and the Designer canvas / block-synchronisation units (`CGLY$*`, `CGBS$*`, `CG$SPSS4130_GLOBALS`), the PRE-QUERY query-by-example on non-base items.
- `STRG_REQ_NBR.KEY-NEXT-ITEM` / `KEY-LISTVAL` (LOV form LOV_BA_STRG_REQS), `REQ_NBR_LOV_BUT`, `STRG_REQ_DT.KEY-NEXT-ITEM` / `WHEN-VALIDATE-ITEM`, `ENABLE_REQ_NBR` (D2); `STRD_ITEM_SEQ.KEY-LISTVAL` (LOV form LOV_BA_STRG_ITEMS) / `KEY-NEXT-ITEM` (D4).
- `GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM` (tab pages CG$TAB_PAGE_1..4 do not exist in this form; item not entrable, D3).
- `STRD_CNTNR_SEQ` / `STRD_ITEM_SEQ` WHEN-VALIDATE-ITEM key checks (the key is computed on insert; PK messages BSC_PK / SRI_PK remain).
- Never-called units `GET_NEXT_ITEM_SEQ`, `GET_NEXT_CNTNR_SEQ`, `INIT_REQ_REC`; `INIT_FORM` (navigation and :GLOBAL reset); `EXEC_FUNS` / `ADJ_FUNS` (NULL).
- Hidden header items `TOT_CNTNRS_QTY`, `DCLTN_STATS_ISN`, `ISN_TYPE` (+ its LOV), hidden detail columns `TRNFRD_SHPMT_SEQ`, `TRNFR_SRCE_SAUDI_PORT_CD`, `REPKG_REQ_*`, `L_SGT_GDS_TYPE_STAT`, `L_PT_PKG_TYPE_STATUS` (never written here).
- ON-ERROR texts of FK columns never written here (`BSC_VC_FK`, `BSC_TS_FK`, `SRI_VBI_FK`, `SRI_TS_FK`, `SRI_REPRQ_FK`, `SRI_CHNG_BSC_FK`) and the FRM-40508/09/10 rights texts (used by the closed-request refusal).

## 4. Assumptions / TODO

- The caller passes `P_REQ_DT` as `FORMS_APX.HIJRI_TEXT` (SPSS4120 001).
- `:GLOBAL.MIN_TARE_WGT` is the MIN_TARE_WGT of the type of the same row (Forms: of the last validated type).
- The activity key keeps the Forms date text `YYYY/MM/DD HH24:MI:SS` (as SPSS4120 `request_key`).
- Grants for `LIB_APX_USR`: SELECT on BA_STRG_REQS, SD_PORTS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES; SELECT / INSERT / DELETE on BA_STRG_CNTNRS; SELECT / INSERT / UPDATE / DELETE on BA_STRG_REQ_ITEMS; EXECUTE on ACTIVITY_DB.
- Deviations D1–D7: page spec §13.
