# SPSS8195 – APEX page spec (2026-12-09)

Form SPSS8195 (report parameters of SPSS8195.rdf: manifests of a vessel by name + nationality or by IMO, every port).
Page 8195 = hero + static region CALLING_PARAMETERS; page 0 PRINT / CLEAR / BACK. Package SPSS8195 001, report SPSS8195_ARD 001,
LOV_APX 039 (LOV_SHIP_NAMES_ALL_PORTS, LOV_SHIP_IMO_ALL_PORTS). Generator scripts/gen_apex_spss8195.py (clone of 8170).

## Layout
| Item | Type | Source |
|---|---|---|
| P8195_P_PORT_CD / _P_PORT_NAME | Popup LOV LOV_SD_PORTS + output; locked outside head office | P_PORT_CD, P_LOV_PORT |
| P8195_REP_TYPE | Radio 1 = حسب اسم الباخرة / 2 = حسب رقم IMO, default 1 | REP_TYPE |
| P8195_VSSL_ARBC_NAME | Popup LOV SPSS8195_SHIP_NAMES, manual entry, outputs nationality | VSSL_ARBC_NAME, CALL_SHIP_LOV |
| P8195_NTLY_CTRY_CD / L_CTRY_CRTY_ARBC_NAME | Popup LOV LOV_COUNTRIES + output | NTLY_CTRY_CD |
| P8195_IMO | Popup LOV SPSS8195_SHIP_IMO, manual entry, output vessel name | IMO |
| P8195_P_FROM / P_TO | Hijri text, required in PRINT | P_FROM / P_TO |

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F5 screen / KEY-PRINT, F4 printer | one PRINT button, PDF in a new tab |
| D2 | REP_TYPE enables items (Make_Field_Entrable) | lock class, IMO locked on load |
| D3 | no port filter in RDF / count; P_PORT_CD = header only | kept |
| D4 | IMO with >1 ship opens the LOV, 1 ship fills the name | Popup LOV output; validation = count 0 only |
| D5 | heading «تاريخ المغادرة» prints VM_UNLD_DT | kept as the RDF |
| D6 | STR.STRFORMAT | STR_DB.STRFORMAT(x, 0) as SPSS1100 |
| D7 | ship LOV form LOV_SHIPS_ALL_PORTS | DISTINCT name / IMO lists of SHIPS_CD (new LOV_APX 039) |
