# SPSS8140 — APEX page spec (report page 8140)

Form SPSS8140.fmb (module 2816) «شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد» → page 8140 of application
203530 (SPSS). Report SPSS8140.rdf → ARD package SPSS8140_ARD (12 parameters). Generator `scripts/gen_apex_spss8140.py`
(clone of gen_apex_spss8130.py, gen_common). Package SPSS8140 001. LOV_APX 035 (new LOV_MANIFEST_OWNERS).

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | HERO_TITLE, P_CURR_PORT_NAME, REPORT_NO, hidden REPORT / MODULE_ID / P_SHPG_AGNT_NBR (Per Session, URL) / REPORT_URL |
| CALLING_PARAMETERS | PORT (Popup LOV, head office only), MFST_TYPE (Select List), START_DT / END_DT (Hijri text), MFST_NBR (Popup LOV SPSS8140_MANIFESTS → MFST_DT), OWNER_NBR (Popup LOV SPSS8140_OWNERS), OWNER_NAME (text), SHIP_AGENT_NBR (Popup LOV LOV_SHPG_AGNTS → SHMNT_AGNT_NAME) |

Page 0: PRINT / CLEAR / BACK only. PRINT → DA REPORT_PRINT → `SPSS8140.PRINT_CHECK_VAL` → ardpdf link in a new tab.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (sends P_OWNER_NAME); KEY-PRINT without count; PU PRINT_CHECK_VAL unused (LIKE without %) | PRINT follows CHECK_VAL | as IMPR3100 decision |
| D2 | PORT List Item | Popup LOV LOV_SD_PORTS | as SPSS report pages |
| D3 | MFST_NBR typed + SELECT / LOV form | Popup LOV, no manual entry, MFST_DT Additional Output | standard |
| D4 | period / manifest modes driven by WHEN-NEW-ITEM-INSTANCE navigation | DAs clear the other mode; PRINT_CHECK_VAL gives the Forms messages | to confirm in UAT |
| D5 | OWNER_NBR LOV → :GLOBAL.OWNER_NAME; OWNER_NAME WHEN-VALIDATE opens LOV_BL_OWNERS by name | owner name read on the server from BL_OWNERS; OWNER_NAME = free LIKE filter (period only) | pending |
| D6 | :PARAMETER.P_SHPG_AGNT_NBR locks the agent; MFST_TYPE change clears an unlocked agent | URL item Per Session (no caller passes it), read-only; type change keeps the agent | pending |
| D7 | RDF items query: `VC.PORT_CD = :P_CURR_PORT_CD` on an outer join → items without container not printed | kept as the RDF | **needs decision** |
| D8 | RDF ORDER BY MFST_DT2, MFST_NBR2, SHPG_AGNT_NBR | + OWNER_NBR, BL_SEQ; items ITEM_SEQ | suggestion |
| D9 | RDF heading over ACTL_QTY empty | «العدد» | to confirm |

Trace: every trigger of the digest → package member / DA / LOV comment in the spec header of plsql/SPSS8140/spss8140_spec.sql.
