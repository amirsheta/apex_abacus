# SPSS4121 – APEX Page Specification (step 03)

- **Form:** SPSS4121 (الكميات والأوزان الفعلية لأصناف طلب التخزين) → application **203530**, page **4121** (`SPSS4121`), page group `SPSS`; no search page
- **Package:** `SPSS4121` 001 · **Generator:** `scripts/gen_apex_spss4121.py` (cloned from `gen_apex_spss2130.py`) · **Export:** `apex/SPSS4121/f345_spss4121.sql` (in `apex/f203530_full.sql`)
- **Caller:** SPSS4120 function `UPT_ITEMS_Q_WT` (`SPSS4120.CALL_FUNCTION`, redirect with `P4121_MODULE_ID`, `P4121_P_PORT_CD`, `P4121_P_STRG_REQ_NBR`, `P4121_P_STRG_REQ_DT`, clear cache 4121)
- **Author / date:** Claude Code, 2026-12-02 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 4121 | SPSS4121 | normal (template Zatca-Minimal_No_Navigation, class `zf`, protection C) | SPSS4121.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + spread table CG$SPREAD_TABLE_1) |

No search page: the block WHERE of BA_STRG_REQS is the caller's request, so Forms Enter-Query / the LOV form `LOV_BA_STRG_REQS` could never reach another request (D2). Page 0 SEARCH has no dialog to open on this page.

## 2. Page 4121 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`BA_STRG_REQS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «الكميات والأوزان الفعلية لأصناف طلب التخزين») |
| 10 | طلب التخزين (`BA_STRG_REQS`) | native Form region on BA_STRG_REQS, key ROWID (`P4121_ROW_ID` = P0_PAGE_PK), **not editable** (Initialize form only) | block BA_STRG_REQS (query only) |
| 20 | أصناف طلب التخزين (`BA_STRG_REQ_ITEMS`) | editable Interactive Grid, template Standard, `u` only, 8 rows per page; shown when P0_PAGE_PK is set | block BA_STRG_REQ_ITEMS (relation CGFK$SRI_BASR_FK) |

## 3. Items

**BA_STRG_REQS** (all readonly Text Fields – `readonly_text`, or Display Only LOV meanings sent on submit): `PORT_CD`, `L_SDP_PORT_NAME` (non-database, POST-QUERY), `REQ_STA_CD` (LOV `LOV_REQUEST_STATUS`), `STRG_REQ_NBR`, `STRG_REQ_DT` (Hijri, mask `&P4121_HIJRI_DATE_FORMAT.`), `GOODS_ORIGIN_CD` (LOV `LOV_BA_GDS_ORIGINS`), `STRG_REQ_RMRKS`. Hidden Forms items `TOT_CNTNRS_QTY`, `STRG_DIRECTION_CD`, `OWNER_NAME` not generated (Visible = false, unused).

Hidden: `ROW_ID`, `P_PORT_CD`, `P_STRG_REQ_NBR`, `P_STRG_REQ_DT` (caller parameters, Forms `:PARAMETER.*`), `MODULE_ID` (protection S), `HERO_TITLE`, `HIJRI_DATE_FORMAT` (computation `FORMS_APX.HIJRI_DATE_FORMAT`). Forms parameters `P_PORT_NAME`, `P_REQ_STA_CD`, `P_GOODS_ORIGIN_CD`, `P_STRG_REQ_RMRKS` are passed by SPSS4120 but never read by the form: no item (SPSS4120 `page_url` skips them).

**Grid BA_STRG_REQ_ITEMS:** `ROW_ID` (hidden key), `STRD_ITEM_SEQ` (display only, query only), `ACTL_QTY`, `PKGS_QTY_BALC`, `ACTL_WGT`, `PKGS_WGT_BALC` (Text Field on NUMBER, required, max length 18, **no `number_only` class** – 4 decimals). Query (no ORDER BY in Forms):

```sql
SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.strd_item_seq, x.actl_qty, x.pkgs_qty_balc, x.actl_wgt, x.pkgs_wgt_balc
  FROM ba_strg_req_items x, ba_strg_reqs bsr
 WHERE bsr.ROWID = CHARTOROWID(:P0_PAGE_PK)
   AND x.port_cd = bsr.port_cd AND x.strg_req_nbr = bsr.strg_req_nbr AND x.strg_req_dt = bsr.strg_req_dt
```

## 4. Page 0 toolbar

`SAVE` saves the grid (update only); `CREATE` → «لا يمكن إضافة سجلات في هذه الشاشة» (PRE-INSERT); `DELETE` → «لا يمكن حذف سجلات في هذه الشاشة» (PRE-DELETE); `CLEAR` = page 0 default (D3); `FUNCS` = drawer with the module functions (`P4121_MODULE_ID`; the form has none of its own); `BACK` returns to the caller.

## 5. Functions

None (PU `EXEC_FUNS` / `ADJ_FUNS` are NULL). No `P4121_ADJ_FUNS` filter.

## 6. Shared components

New: none. Reused: page group `SPSS` (SPSS1100), LOVs `LOV_REQUEST_STATUS`, `LOV_BA_GDS_ORIGINS` (SPSS4120, `LOV_APX.REFERENCE_CODES`). No application item, no Text Message (FK texts of ON-ERROR cannot fire, logic extraction §3).

## 7. Validations

| Name | Where | Code | Condition |
|---|---|---|---|
| `BA_STRG_REQ_ITEMS <COLUMN> REQUIRED` (×4) | grid row | `FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :<COLUMN>, ITEM_LABEL => '<label>')` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'U'` |
| `BA_STRG_REQ_ITEMS <COLUMN> VALIDATION` (×4) | grid row | `SPSS4121.<COLUMN>_VALIDATION(<COLUMN> => :<COLUMN>)` (range ±999999999999.9999, 4 decimals) | same |

## 8. Processes (page 4121)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 15 | PARAMETERS ENTRY | `:P0_PAGE_PK := SPSS4121.PARAMETERS_ENTRY(P_PORT_CD => :P4121_P_PORT_CD, P_STRG_REQ_NBR => :P4121_P_STRG_REQ_NBR, P_STRG_REQ_DT => :P4121_P_STRG_REQ_DT);` | always (a key left by another page is replaced; NULL without parameters) |
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 70 | P0_PAGE_PK | `:P4121_ROW_ID := :P0_PAGE_PK;` | – |
| Before Header 80 | Initialize form | NATIVE_FORM_INIT (region BA_STRG_REQS) | – |
| Before Header 82 | POST-QUERY | `SPSS4121.POST_QUERY(...)` | `:P4121_ROW_ID IS NOT NULL` |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(...)` | – |
| After Submit 10 | PRE-INSERT | `SPSS4121.PRE_INSERT;` | `:REQUEST = 'CREATE'` |
| After Submit 30 | PRE-DELETE | `SPSS4121.PRE_DELETE;` | `:REQUEST = 'DELETE'` |
| After Submit 110 | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | NATIVE_IG_DML, PL/SQL Code `SPSS4121.BA_STRG_REQ_ITEMS_SAVE_ROW(...)`, success «تم الحفظ بنجاح» | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` |

## 9. Computations

`P4121_HIJRI_DATE_FORMAT` := `FORMS_APX.HIJRI_DATE_FORMAT` (Before Header).

## 10. Dynamic actions

None: the header is query only and the grid columns have no item trigger (the Forms GO_BLOCK of WHEN-NEW-FORM-INSTANCE is not needed – the grid is the only editable region).

## 11. Text Messages

None.

## 12. Branch

After processing: `f?p=&APP_ID.:4121:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#` (stay on the request; the caller parameters stay in session state).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | APEX | Forms |
|---|---|---|
| D1 | Opened without parameters (menu entry) the page shows an empty header and no grid | same result (the query finds nothing), but Forms still showed the empty grid |
| D2 | No search: STRG_REQ_NBR / STRG_REQ_DT KEY-NEXT-ITEM, KEY-LISTVAL (LOV form LOV_BA_STRG_REQS) and SHOW_STG_REQ_LOV not converted | the block WHERE always kept the caller's request, so they could only re-query it |
| D3 | Page 0 CLEAR follows the f345 page 0 behaviour (may clear the page cache and with it the caller parameters → empty page) | `CLEAR_ALL` = KEY-F4, an empty trigger (nothing happens) |
| D4 | APEX texts for CREATE / DELETE refusals, the range errors and a missing request | FRM-41050 / 41049 / 40209 messages |

## 14. Traceability (Forms object → APEX)

Generated by `work/SPSS4121/step03/build_trace.py` → `work/SPSS4121/step03/trace.md` and `registry/SPSS4121_registry.sql` (402 objects: MAPPED 32, DROPPED 370; frame rows only in the registry).
