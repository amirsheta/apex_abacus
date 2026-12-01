# SPSS2210 – APEX Page Specification (step 03)

- **Form:** SPSS2210 – رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف, application **203530**, phase **1 of 2**
- **Generator:** `scripts/gen_apex_spss2210.py` (the design data of this spec lives there; re-run after a change)
- **Package:** `SPSS2210` 001 · **LOV_APX** 011 · **FORMS_APX** unchanged · Author Claude Code, 2026-12-01

## 1. Pages

| Page | Name / alias | Mode | Content |
|---|---|---|---|
| 2210 | SPSS2210 | normal (Zatca-Minimal_No_Navigation) | hero, Form region SHPMTS_TRNFR_LETRS (i:u), add buttons, Tabs Container CG$M_TAB_1 |
| 221001 | SPSS2210_SEARCH / SPSS2210-SEARCH | modal 1800×800 | every voyage + one search text (page 0 SEARCH; CALL_TRNFR_VYGS_LOV) |
| 221002 | SPSS2210_SHPMTS_TRNFR_MFSTS | modal 1100×640 | transfer manifest (i:u:d) |
| 221003 | SPSS2210_SHPMTS_TRNFR_ITEMS | modal 1200×700 | BL of the current transfer manifest (create = attach every item, delete = detach) |
| 221004 | SPSS2210_TRNFR_MTHDS | modal 1000×600 | transport method (i:u:d) |

Page ids of the components use the base `8` + page + `0` (822100…, 82210010…) because pages 2210 / 221001 exist in
202530 (IMPR2210); shared components use the base 82210. Page group SPSS (8110000000010).

## 2. Page 2210 layout

1. Hero (title = module title, FORMS_APX.HEADER_TITLE).
2. Form region `SHPMTS_TRNFR_LETRS` (template Interactive Report, `zatca-forms cg-form cg-card`), key ROWID = P0_PAGE_PK.
3. `DETAILS_ACTIONS` (record only): إضافة مانفيست نقل · إضافة بوليصة للمانفيست المختار · إضافة وسيلة نقل (FOS OPEN_DIALOG + one line of JavaScript).
4. Tabs Container `CG$M_TAB_1` (record only), children in the slot Tabs:
   - **المانفيست** – grid SHPMTS_TRNFR_MFSTS (link VYG_MFST_NBR → 221002; selection = current manifest P2210_VYG_MFST_NBR / _DT);
   - **البوالص** – grid SHPMTS_TRNFR_ITEMS of the current manifest (link PRCSD_ITEM_SEQ → 221003);
   - **الحاويات** – static region with DUMMY (VAR_CNTNR_MRK, buttons ATTACH_CNTNR / DETACH_CNTNR) and the grid SHPMTS_TRNFR_ITEMS_CNTNR;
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
CLEAR, FUNCS drawer (functions: phase 2).

## 5. Dialogs (221002 – 221004)

Each dialog: CTRL_BLK (حفظ / حفظ التعديل / حذف / إغلاق on the flags INSERT_ / UPDATE_ / DELETE_ALLOWED), a context region
with the voyage (or manifest) keys, the Form region; Before Header ROW_ID FROM URL, Initialize form, the context of a new
row, POST-QUERY, WHEN-NEW-RECORD-INSTANCE; After Header G_LAST_PAGE KEEP; After Submit the PRE-* / ON-* processes,
Process form (not on 221003), Close Dialog with the success message; page 2210 refreshes its grids on close.

## 7. Validations

Page 2210: SHPMTS_TRNFR_LETRS UPDATE (SAVE), SRCE_PORT_CD / VYG_DT (CREATE), DEST_PORT_CD, TRNF_LETR_DT, VYG_ARVL_DT,
VYG_UNLD_DT (CREATE / SAVE), VAR_CNTNR_MRK (ATTACH_CNTNR). 221002: VYG_MFST_NBR, VYG_MFST_DT (CREATE), VSSL_MFST_NBR.
221003: BL_SEQ (CREATE). 221004: LETR_DATE.

## 8. Processes (page 2210)

Before Header: 20 P0_PAGE_PK CHECK · 40 PARAMETERS · 70 P0_PAGE_PK · 80 Initialize form · 82 POST-QUERY (record) · 84
WHEN-CREATE-RECORD (new) · 86 CHK_USR_STAT · 100 HEADER TITLE. After Submit: 5 EXECUTE-QUERY · 6 VAR_CNTNR_MRK KEY-NEXT-ITEM
(ATTACH_CNTNR) · 7 SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC (DETACH_CNTNR) · 10 PRE-INSERT · 20 PRE-UPDATE · 30 PRE-DELETE · 40
Process form · 45 POST-UPDATE · 80 P0_PAGE_PK AFTER INSERT. Branch: stay on 2210.

## 10. Dynamic actions (page 2210)

VYG_NBR / SRCE_PORT_CD / VYG_DT / DEST_PORT_CD / TRNF_LETR_DT / VYG_ARVL_DT / VYG_UNLD_DT / VAR_CNTNR_MRK WHEN-VALIDATE-ITEM
(FOS), SHPMTS_TRNFR_MFSTS SELECTION CHANGE (current manifest + refresh), SHPMTS_TRNFR_ITEMS_CNTNR SELECTION CHANGE,
SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC (confirm + submit), 3 × `<BLOCK> CREATE-RECORD`, DIALOG CLOSED.

## 11. Shared components

Application item `P_VYG_OPRTN`; LOVs `LOV_TRNFR_VYG_STATUS`, `LOV_TRNSPORT_METHOD`, `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS` (reused:
LOV_SD_PORTS, LOV_SHPMT_TYPE, LOV_EDI_STAUS_CODES); Text Messages TV_SDP_GO_TO_FK, TV_SDP_FK, TVM_VM_FK, TVM_STL_FK,
TVM_SDP_FK, SDO_TM_FK, DSD_TM_FK, STI_TVM_FK_02292, STI_VBI_FK, STI_TVM_FK, STI_STL_FK, TM_STL_FK.

## 12. Branch

2210 stays on itself after every submit (P0_PAGE_PK kept).

## 13. JavaScript (CLAUDE.md 4c.2)

One-line actions only: open the dialog URL (3), the search dialog (VYG_NBR several), the 18-247 warning, the detach
confirm + submit, the success message after a dialog (as SPSS2120). No JavaScript file.

## 14. Traceability (Forms object → APEX)

