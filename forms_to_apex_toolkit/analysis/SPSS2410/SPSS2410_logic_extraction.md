# SPSS2410 – Logic Extraction (step 02)

- **Form:** SPSS2410 (الزيادة والنقص في أصناف البوالص الواردة) → package **`LIB_APX_USR.SPSS2410` 001** (`plsql/SPSS2410/spss2410_spec.sql`, `spss2410_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS2410/SPSS2410_inventory.md`, `forms/SPSS/SPSS2410_fmb.xml`, LOV form `LOV_VSSL_BL_ITEMS` (`forms/COMMON/lov_forms/`); patterns of SPSS2400 (caller parameters, typed key → EXECUTE_QUERY) and SPSS2120 (`refuse_if_children`)
- **Shared package change:** none (`LOV_APX` 012 unchanged: the new LOV uses `REFERENCE_CODES`)
- **Author / date:** Claude Code, 2026-12-01

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | The BL is fixed by the caller parameters P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ (every query and every new record) | PRE-QUERY, WHEN-NEW-RECORD-INSTANCE | page process `CALLER PARAMETERS`, `PRE_QUERY` |
| R2 | A new record shows the port name (18-167), vessel name (18-232), BL number and penalty status (18-233); the variance quantity / weight are not entrable | WHEN-NEW-RECORD-INSTANCE | `WHEN_NEW_RECORD_INSTANCE`, Read Only conditions |
| R3 | The item is chosen by ITEM_SEQ (typed or from the LOV form LOV_VSSL_BL_ITEMS of the BL) → re-query of the block | ITEM_SEQ.WHEN-VALIDATE-ITEM / KEY-LISTVAL, VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE | `ITEM_SEQ_VALIDATION` (18-219), `ITEM_SEQ_WHEN_VALIDATE_ITEM`, `PRE_QUERY` |
| R4 | Variance type by BL penalty status: excess BL (1) → 3 / 4, full shortage (2) → 1, partial shortage (3) → 2 (18-221); a normal BL (0) allows any type | VARIANCE_STA_CD.WHEN-VALIDATE-ITEM | `VARIANCE_STA_CD_VALIDATION` |
| R5 | Full shortage / full excess (1, 3): quantity and weight = the item's ACTL_QTY / ACTL_WGT, not entrable | VARIANCE_STA_CD.WHEN-VALIDATE-ITEM | `VARIANCE_STA_CD_VALIDATE_ITEM` + DA `VARIANCE_STA_CD LOCK` |
| R6 | 1 / 3: VARIANCE_QTY = ACTL_QTY (18-222), VARIANCE_WT = ACTL_WGT (18-224); otherwise both below the actual values (18-223 / 18-226) | VARIANCE_QTY / VARIANCE_WT.WHEN-VALIDATE-ITEM, WHEN-VALIDATE-RECORD | `VARIANCE_QTY_VALIDATION`, `VARIANCE_WT_VALIDATION`, `WHEN_VALIDATE_RECORD` |
| R7 | Only VARIANCE_STA_CD / QTY / WT are updated (Designer table usage) | block DML | `SAVE_ROW` |
| R8 | Delete is refused while the item has delivery, transhipment (in / out), declaration link, sample, storage request, entries, transfer or inspection rows (CIC_AMSG 5); ON-DELETE clears the variance instead of deleting | KEY-DELREC (CGRI$CHK_VSSL_BL_ITEMS), ON-DELETE | `KEY_DELREC`, `ON_DELETE` (D2) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | f345 | Process P0_PAGE_PK CHECK |
| `PRE_QUERY` | function (ROWID) | VSSL_BL_ITEMS.PRE-QUERY + EXECUTE_QUERY | Process EXECUTE-QUERY |
| `POST_QUERY` | procedure | VSSL_BL_ITEMS.POST-QUERY (CGFK$QRY_* ×4) | Process POST-QUERY |
| `WHEN_NEW_RECORD_INSTANCE` | procedure | VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE | Process WHEN-NEW-RECORD-INSTANCE |
| `WHEN_VALIDATE_RECORD` | function | VSSL_BL_ITEMS.WHEN-VALIDATE-RECORD | Validation WHEN-VALIDATE-RECORD |
| `ITEM_SEQ_VALIDATION` / `ITEM_SEQ_WHEN_VALIDATE_ITEM` | function / procedure | ITEM_SEQ.WHEN-VALIDATE-ITEM | Validation / DA |
| `VARIANCE_STA_CD_VALIDATION` / `VARIANCE_STA_CD_VALIDATE_ITEM` | function / procedure | VARIANCE_STA_CD.WHEN-VALIDATE-ITEM (`_WHEN_VALIDATE_ITEM` > 30 bytes: `WHEN_` dropped) | Validation / DA |
| `VARIANCE_QTY_VALIDATION`, `VARIANCE_WT_VALIDATION` | functions | item WHEN-VALIDATE-ITEM | DAs (+ WHEN_VALIDATE_RECORD) |
| `PRE_INSERT` | procedure | block insert (refused, D1) | Process PRE-INSERT |
| `SAVE_ROW` | procedure | default UPDATE | Process VSSL_BL_ITEMS UPDATE |
| `KEY_DELREC`, `ON_DELETE` | procedures | KEY-DELREC (CGRI$), ON-DELETE | Processes KEY-DELREC, ON-DELETE |

Private helpers: `refuse_if_children` (CIC_AMSG 5 text, as SPSS2120), `item_row` (open record by ROWID), `item_count`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers), KEY-LISTVAL guards, KEY-HELP.
- `EXEC_FUNS`, `ADJ_FUNS` (`NULL`), `CG$SPSS2410_GLOBALS` (DEFAULT_WHERE holder), PRE-QUERY QBE sub-queries on CNTNR_MRK / BL_NBR / GDS_TYPE_DESC / PKG_TYPE_DESC (no Enter-Query mode: the record is found by its key).
- `CGFK$CHK_*` (checks of entered FK values: those items are display only).
- VSSL_BL_ITEMS.ON-ERROR texts: FK violations of columns this page never posts and delete texts of a delete it never issues; FRM-40508 / 40509 / 40510 rights = f345 privileges.
- MFST_DT.WHEN-VALIDATE-ITEM (Hijri check of a display-only item).

## 4. Assumptions / TODO

- CIC_AMSG texts 18-167, 219, 221 – 224, 226 – 229, 231 – 233 come from the message table at run time (`FORMS_APX.ARABIC_MESSAGE`).
- ACTL_QTY / VARIANCE_QTY may carry decimals (MaximumLength 18, copied 1:1 for a full variance): VARIANCE_QTY / VARIANCE_WT are decimal Number Fields (no `number_only` class).
- Deviations D1–D5: page spec §13.
