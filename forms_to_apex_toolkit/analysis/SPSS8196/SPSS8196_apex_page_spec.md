# SPSS8196 — APEX page spec (report page 8196)

Form SPSS8196.fmb (module 8608 «تقرير البوالص المجيرة خلال فترة»; the XML P_MODULE_NAME still carries the SPSS8140 text)
→ page 8196 of application 203530 (SPSS). Report SPSS8196.rdf → ARD package SPSS8196_ARD (13 parameters). Generator
`scripts/gen_apex_spss8196.py` (clone of gen_apex_spss8140.py, gen_common). Package SPSS8196 001. LOV_APX unchanged.

The form is SPSS8140 + item OWNERNAMEPART + `VB.ENDORSEMENT = 1` in the count; the report lists the endorsed BLs
(BL_OWNERS inner join, period on ENDORSEMENT_DATE), one line per BL + total «عدد البوالص المجيرة للفترة».

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | HERO_TITLE, P_CURR_PORT_NAME, REPORT_NO, hidden REPORT / MODULE_ID / P_SHPG_AGNT_NBR (Per Session, URL) / REPORT_URL |
| CALLING_PARAMETERS | PORT (Popup LOV, head office only), MFST_TYPE, START_DT / END_DT, MFST_NBR (Popup LOV SPSS8196_MANIFESTS → MFST_DT), OWNER_NBR (Popup LOV SPSS8196_OWNERS), OWNER_NAME, OWNERNAMEPART, SHIP_AGENT_NBR (Popup LOV LOV_SHPG_AGNTS → SHMNT_AGNT_NAME) |

Page 0: PRINT / CLEAR / BACK only. PRINT → DA REPORT_PRINT → `SPSS8196.PRINT_CHECK_VAL` → ardpdf link in a new tab.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL; KEY-PRINT without count; PU PRINT_CHECK_VAL unused | PRINT follows CHECK_VAL | as SPSS8140 |
| D2 | CHECK_VAL sends `:parameter.P_CURR_PORT_CD` to the report but counts on `:PORT` → head office (99) prints nothing | chosen port sent (as KEY-PRINT) | **to confirm** |
| D3 | OWNERNAMEPART sent as P_OWNERNAMEPART, never used by the RDF query | item kept, passed as parameter 13, unused | **needs decision** |
| D4 | period / manifest modes by navigation | as SPSS8140 D4 | to confirm in UAT |
| D5 | count: MFST_DT period + SPSS8140 joins (outer BL_OWNERS) + ENDORSEMENT = 1; report: ENDORSEMENT_DATE period, inner BL_OWNERS | kept both as Forms/RDF → "no rows" check and report can disagree | **needs decision** |
| D6 | P_SHPG_AGNT_NBR, owner name by LOV | as SPSS8140 D5 / D6 | pending |
| D7 | RDF columns order / headings (layout frames reused from SPSS8140 names) | order: م, رقم المانفيست, تاريخه, الرقم الأصلي, مسلسل, الوصف, عدد الحاويات, الوزن, المالك الحالى, المالك الأول, تاريخ التجيير | to check on a printed report |
| D8 | Hero title | SC_SYSTEM_OBJECTS 8608 (MODULE NAME process) | standard |

Trace: every trigger of the digest → package member / DA / LOV comment in plsql/SPSS8196/spss8196_spec.sql.
