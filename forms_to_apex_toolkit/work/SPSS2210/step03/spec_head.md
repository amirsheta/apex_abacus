# SPSS2210 – APEX Page Specification (step 03)

- **Form:** SPSS2210 – رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف, application **203530**, phases **1 + 2** (2026-12-01)
- **Generator:** `scripts/gen_apex_spss2210.py` (the design data of this spec lives there; re-run after a change)
- **Package:** `SPSS2210` 002 (001 in `rollback/SPSS2210/v001/`) · **LOV_APX** 011 · **FORMS_APX** unchanged · Author Claude Code, 2026-12-01

## 1. Pages

| Page | Name / alias | Mode | Content |
|---|---|---|---|
| 2210 | SPSS2210 | normal (Zatca-Minimal_No_Navigation) | hero, Form region SHPMTS_TRNFR_LETRS (i:u), add buttons, Tabs Container CG$M_TAB_1 |
| 221001 | SPSS2210_SEARCH / SPSS2210-SEARCH | modal 1800×800 | every voyage + one search text (page 0 SEARCH; CALL_TRNFR_VYGS_LOV) |
| 221002 | SPSS2210_SHPMTS_TRNFR_MFSTS | modal 1100×640 | transfer manifest (i:u:d) |
| 221003 | SPSS2210_SHPMTS_TRNFR_ITEMS | modal 1200×700 | BL of the current transfer manifest (create = attach every item, delete = detach) |
| 221004 | SPSS2210_TRNFR_MTHDS | modal 1000×600 | transport method (i:u:d) |
| 9011 | LOV_TRNFR_BLS | modal 1100×600 | BLs of the voyage (DSP_BLS / DSP_SHRTG_BLS), read only |
| 9012 | LOV_TRNFR_CNTNRS | modal 1100×600 | containers of the voyage (DSP_CNTNRS), read only |
| 9013 | LOV_TRNFR_VEHICLS | modal 1100×600 | vehicles / chassis of the voyage (DSP_CHASIH), read only |

Page ids of the components use the base `8` + page + `0` (822100…, 82210010…) because pages 2210 / 221001 exist in
202530 (IMPR2210); shared components use the base 82210. Page group SPSS (8110000000010).

## 2. Page 2210 layout

1. Hero (title = module title, FORMS_APX.HEADER_TITLE).
2. Form region `SHPMTS_TRNFR_LETRS` (template Interactive Report, `zatca-forms cg-form cg-card`), key ROWID = P0_PAGE_PK.
3. `DETAILS_ACTIONS` (record only): إضافة مانفيست نقل · إضافة بوليصة للمانفيست المختار · إضافة وسيلة نقل (FOS OPEN_DIALOG + one line of JavaScript).
4. Tabs Container `CG$M_TAB_1` (record only), children in the slot Tabs:
   - **المانفيست** – grid SHPMTS_TRNFR_MFSTS (link VYG_MFST_NBR → 221002; selection = current manifest P2210_VYG_MFST_NBR / _DT);
   - **البوالص** – grid SHPMTS_TRNFR_ITEMS of the current manifest (link PRCSD_ITEM_SEQ → 221003);
   - **الحاويات** – static region with DUMMY (VAR_CNTNR_MRK + ATTACH_CNTNR; Checkbox Group SELECTED_CNTNRS of the vessel manifest + ATTACH_SELECTED = LOV button / LOV_CNTNRS_MULTI_SEL; DETACH_CNTNR) and the grid SHPMTS_TRNFR_ITEMS_CNTNR;
   - **وسيلة النقل** – grid TRNFR_MTHDS (link MTHD_SEQ → 221004).

## 3. Header items (region SHPMTS_TRNFR_LETRS)

| Item | Type | Rule |
|---|---|---|
| SRCE_PORT_CD | Popup LOV LOV_SD_PORTS, required | read only for a record or when P_VYG_OPRTN = 1 (then := P_CURR_PORT_CD) |
| VYG_PORT_NAME | display | POST-QUERY / FOS |
| VYG_NBR | Number | read only for a record; typed -> VYG_NBR WHEN-VALIDATE-ITEM; MAX + 1 in PRE-INSERT |
| VYG_DT | Hijri text, required | read only for a record; 18-46 / 18-247 |
| DEST_PORT_CD | Popup LOV LOV_SD_PORTS, required | read only when HEADER_UPDATE = N or P_VYG_OPRTN <> 1 (then := P_CURR_PORT_CD) |
| TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT, VYG_RMRKS | Number / Hijri text / text | read only when HEADER_UPDATE = N |
| TOT_VYG_MFSTS, TOT_BLS, TOT_CNTNRS, TOT_CHASIH | display | DSP_TOTALS (POST-QUERY) |
| VYG_STA_CD | display LOV_TRNFR_VYG_STATUS (sent) | default 1; phase 2 changes it |

## 4. Page 0 toolbar

CREATE (new voyage), SAVE (update; validation SHPMTS_TRNFR_LETRS UPDATE), DELETE refused (PRE-DELETE), SEARCH (221001),
CLEAR, FUNCS drawer (the functions of §6, filtered by P2210_ADJ_FUNS).

## 5. Dialogs (221002 – 221004)

Each dialog: CTRL_BLK (حفظ / حفظ التعديل / حذف / إغلاق on the flags INSERT_ / UPDATE_ / DELETE_ALLOWED), a context region
with the voyage (or manifest) keys, the Form region; Before Header ROW_ID FROM URL, Initialize form, the context of a new
row, POST-QUERY, WHEN-NEW-RECORD-INSTANCE; After Header G_LAST_PAGE KEEP; After Submit the PRE-* / ON-* processes,
Process form (not on 221003), Close Dialog with the success message; page 2210 refreshes its grids on close.

## 6. Functions (side menu, phase 2)

The f345 *Page Functions* list fires a document event named after the function code; the drawer shows the functions of
the module filtered by `P2210_ADJ_FUNS` (`SPSS2210.ADJ_FUNS`, voyage part of PU ADJ_FUNS). Pattern of SPSS2120 phase 2:
DA `<code> EXECUTE-FUNCTION` (FOS `CHECK_FUNCTION`: rules, block part of ADJ_FUNS on `P2210_CURRENT_BLOCK` / selected rows,
confirm text) → one line of JavaScript (confirm) → DA `FUNCTION CONFIRMED` (FOS `CALL_FUNCTION` → `P2210_CALL_URL` /
`P2210_CALL_TARGET`) → one line of JavaScript (submit `EXECUTE_FUNCTION` / redirect / new tab).

| Code | Kind | Rule (ADJ_FUNS) | APEX |
|---|---|---|---|
| TRNFR2REVIEW | data | status 1 / 3 | confirm CHK_MANY_BLS_CNTNRS; status 2 (22 at the destination), activity 18-12-5 |
| ACCEPT_VYG | data | status 2 (staff), 5 / 25 | 18-243 without items; confirm CHK_MANY_BLS_CNTNRS; 4 (24), 18-12-6 |
| REJECT_VYG | data | status 2 (staff) | 3 (23), 18-12-7 |
| BACK4CRRCT | data | status 4 / 24 (staff) | 5 (25), 18-12-9 |
| TRNFR2DEST | data | status 4 / 24 / 7, staff, source = user port | SET_DEST_PORT_CD, 6, 18-12-8 |
| ADD_VYG_BLS | data | status 6 | 7 (22), 18-12-11 |
| RE_OPEN_VYG_BLS | data | status 6, staff, destination = user port | RE_OPEN_VYG_BILLS, 24, 18-12-10 |
| RE_OPEN_ADD_VYG_BLS | data | destination = user port, staff, status ≠ 6, a BL in status 8 | RE_OPEN_ADD_VYG_BLS, 18-242 |
| TRNFR2AGNT | data | never enabled (ADJ_FUNS) | 1, 18-12-4 |
| DSP_BLS / DSP_SHRTG_BLS / DSP_CNTNRS / DSP_CHASIH | list | not from the items / methods grids | dialogs 9011 / 9011 / 9012 / 9013 (manifest filter when the manifests grid is current) |
| PRINT_VYG / PRINT_VYG_MFST / PRINT_TRNMNF | report | PRINT_TRNMNF: manifests grid with a manifest | ARD link of the FUN_MODULE report (not converted yet) |
| REVIW_BL | module | agent: only his manifest / BL | module page (SPSS2120: application items P_MFST_*, P_MFST_STAT 4) |
| CD45_OPEN_JRNLS_FRM / OPEN_VSSL_DTLS | module | items grid with a row | module page with P_MFST_* / P_BL_SEQ |

## 7. Validations

Page 2210: SHPMTS_TRNFR_LETRS UPDATE (SAVE), SRCE_PORT_CD / VYG_DT (CREATE), DEST_PORT_CD, TRNF_LETR_DT, VYG_ARVL_DT,
VYG_UNLD_DT (CREATE / SAVE), VAR_CNTNR_MRK (ATTACH_CNTNR). 221002: VYG_MFST_NBR, VYG_MFST_DT (CREATE), VSSL_MFST_NBR.
221003: BL_SEQ (CREATE). 221004: LETR_DATE.

## 8. Processes (page 2210)

Before Header: 20 P0_PAGE_PK CHECK · 40 PARAMETERS · 70 P0_PAGE_PK · 80 Initialize form · 82 POST-QUERY (record) · 84
WHEN-CREATE-RECORD (new) · 86 CHK_USR_STAT · 88 ADJ_FUNS · 100 HEADER TITLE. After Submit: 4 EXECUTE-FUNCTION · 5 EXECUTE-QUERY · 6 VAR_CNTNR_MRK KEY-NEXT-ITEM
(ATTACH_CNTNR) · 7 SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC (DETACH_CNTNR) · 8 ATTACH_BLS_AND_CNTNRS (ATTACH_SELECTED) · 10 PRE-INSERT · 20 PRE-UPDATE · 30 PRE-DELETE · 40
Process form · 45 POST-UPDATE · 80 P0_PAGE_PK AFTER INSERT. Branch: stay on 2210.

## 10. Dynamic actions (page 2210)

VYG_NBR / SRCE_PORT_CD / VYG_DT / DEST_PORT_CD / TRNF_LETR_DT / VYG_ARVL_DT / VYG_UNLD_DT / VAR_CNTNR_MRK WHEN-VALIDATE-ITEM
(FOS), SHPMTS_TRNFR_MFSTS SELECTION CHANGE (current manifest + refresh), SHPMTS_TRNFR_ITEMS_CNTNR SELECTION CHANGE,
SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC (confirm + submit), SHPMTS_TRNFR_ITEMS SELECTION CHANGE (P2210_ITEM_ROW_ID), 4 ×
`<BLOCK> CURSOR` (P2210_CURRENT_BLOCK), 3 × `<BLOCK> CREATE-RECORD`, 19 × `<code> EXECUTE-FUNCTION`, FUNCTION CONFIRMED,
DIALOG CLOSED.

## 11. Shared components

Application item `P_VYG_OPRTN`; LOVs `LOV_TRNFR_VYG_STATUS`, `LOV_TRNSPORT_METHOD`, `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`,
`LOV_CNTNRS_MULTI_SEL` (reused:
LOV_SD_PORTS, LOV_SHPMT_TYPE, LOV_EDI_STAUS_CODES); Text Messages TV_SDP_GO_TO_FK, TV_SDP_FK, TVM_VM_FK, TVM_STL_FK,
TVM_SDP_FK, SDO_TM_FK, DSD_TM_FK, STI_TVM_FK_02292, STI_VBI_FK, STI_TVM_FK, STI_STL_FK, TM_STL_FK.

## 12. Branch

2210 stays on itself after every submit (P0_PAGE_PK kept).

## 13. JavaScript (CLAUDE.md 4c.2)

One-line actions only: open the dialog URL (3), the search dialog (VYG_NBR several), the 18-247 warning, the detach
confirm + submit, the success message after a dialog, the function confirm (19) and the function dispatch (as SPSS2120
phase 2). No JavaScript file.

## 14. Traceability (Forms object → APEX)

