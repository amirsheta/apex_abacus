# SPSS6050 - APEX page spec (2026-12-16)

Form: بيانات بوالص المفتحات والمتروكات بالميناء البحري (module MOD_3086368). App 203530, page 6050, no search page.
Generator `scripts/gen_apex_spss6050.py`, package `plsql/SPSS6050` (001), LOV_APX 060 unchanged.

## Layout
| Forms | APEX |
|---|---|
| SD_PORTS (1 row, WHERE PORT_CD = P_CURR_PORT_CD) | Static region SD_PORTS: P6050_PORT_CD, P6050_PORT_NAME (readonly), P6050_CHOICE (Select List STATIC2 1/2/3, default 1, Per Session) |
| CHOICE.KEY-NEXT-ITEM | DA change -> refresh grid |
| VSSL_BLS (12 rows, query only) + PRE-QUERY / POST-QUERY | editable IG VSSL_BLS (u, CHECK_BL only); WHERE by CHOICE + DO_NBR / OWNER_NAME in the SQL |
| CHECK_BL.WHEN-VALIDATE-ITEM (:GLOBAL.BL_SEQ_ARRAY) | IG DML -> SPSS6050.VSSL_BLS_SAVE_ROW, collection SPSS6050_SELECTED_BLS |
| WHEN-NEW-FORM-INSTANCE / WHEN-WINDOW-ACTIVATED | Before Header WHEN_NEW_FORM_INSTANCE (port, reset ticks) |
| EXEC_FUNS CD10_BLS_REV (CALL_FORM SPSS6100) | drawer function -> submit EXECUTE_FUNCTION -> EXEC_FUNS: P_MFST_* app items + SPSS6100_SELECTED_BLS, branch to &P6050_CALL_URL. |

## Deviations
| # | Decision needed |
|---|---|
| D1 | Forms opens SPSS6100 filtered to `BL_SEQ IN (array)`; APEX 6100 has no P_BL_SEQ_ARRAY: the ticked BLs arrive pre-ticked (collection SPSS6100_SELECTED_BLS) and 6100 shows its BL domain. Add a filter to 6100? |
| D2 | VSSL_BLS has no port filter in Forms (all ports); kept. Filter by P6050_PORT_CD? |
| D3 | No BL ticked: Forms calls 6100 with `IN ()` (error); APEX refuses with a message. |
| D4 | CHECK_BL = LOV_YES_NO 1/2 Select List (Forms check box 1/0); unticking removes the BL (Forms kept it in the array). |
| D5 | MFST_NBR2 button / LOV CGFK$VSSL_BLS_MFST_NBR work only in Enter-Query: replaced by the IG search, not converted. |
| D6 | SC_SYSTEM_OBJECTS row for function CD10_BLS_REV of module SPSS6050 must exist for the drawer. |
