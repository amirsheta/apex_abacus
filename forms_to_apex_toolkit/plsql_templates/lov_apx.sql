-- =============================================================================
-- Owner       : LIB_APX_USR (public synonym LOV_APX; EXECUTE granted to LIB_USR, SECURITY_DEFAULT, SECURITY_PROD, CUSTOMS)
-- Package     : LOV_APX
-- Purpose     : The SQL of every shared List of Values, common to all systems (IMPR, SC, ...).
--               Each APEX shared LOV has the type "PL/SQL Function Body returning SQL Query" and only calls
--               one function here, for example:
--                   return LOV_APX.CITIES(P_COUNTRY_ITEM => 'P1110_ADD_CTRY_CD');
--               so a list (ports, countries, cities ...) is written once and every page of every system uses
--               the same query.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2
-- Author      : Claude Code
-- Created     : 2026-11-24
-- Version     : 060
-- Contract    : every function returns the text of a SELECT with the columns  D (display), R (return), then the
--               columns shown in the list. The shared LOV sets Return Column R, Display Column D.
--               Page or application items are NOT read here: the caller passes the NAME of the item
--               (P_..._ITEM => 'P1110_CTRY_CD') and the query keeps it as a bind variable (:P1110_CTRY_CD),
--               so APEX binds the session value, the cursor is shared and cascading LOVs keep working.
--               Item names are checked with DBMS_ASSERT.SIMPLE_SQL_NAME, literals with DBMS_ASSERT.ENQUOTE_LITERAL
--               (no SQL injection through the parameters).
-- Grants      : APEX runs the returned query as the parsing schema (CUSTOMS), not as LIB_APX_USR: the table
--               names stay unqualified as in the old LOV queries, and LIB_APX_USR needs no grant on the tables.
-- Names       : full words (CLAUDE.md §4); the Forms LOV / record group is named in each function's Source.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK.
-- Status      : NOT COMPILED (no database in this session). Install before importing the APEX exports.
-- History     : 2026-11-24 Claude Code 001 Initial version (user request: LOV type function body returning SQL
--                          query, code in the common package LOV_APX)
--               2026-11-24 Claude Code 002 IMPR1140: SINGLE_IMPORTERS (unified importer numbers, by rule type) and
--                          HARMONIZED_TARIFF (tariff items). Previous version: rollback/LOV_APX/v001/
--               2026-11-25 Claude Code 003 IMPR2110: IMPORTERS gets the optional P_DEFAULT_PORT_ITEM (port
--                          item with a fallback item); existing calls unchanged. User decision 2026-11-25: a function
--                          used by one LOV only is named like that LOV (PORTS -> LOV_SD_PORTS, PORTS_WITH_TYPES ->
--                          LOV_SD_PORTS_TYPES, COUNTRIES -> LOV_COUNTRIES, IMPORTER_TYPES -> LOV_IMPR_TYPE,
--                          CITIES_OF_BUSINESS_ID -> LOV_CITIES_IMP_ID, SINGLE_IMPORTERS -> LOV_SINGLE_IMPORTERS,
--                          HARMONIZED_TARIFF -> LOV_HARMONIZED_TARIFF, SUPPORT_TITLES -> LOV_SUPP_TITLES); functions
--                          shared by several LOVs keep their generic name (REFERENCE_CODES, CITIES, IMPORTERS,
--                          BUSINESS_ID_TYPES, GULF_COUNTRIES). Previous version: rollback/LOV_APX/v002/
--               2026-11-25 Claude Code 004 IMPR1160: IMPORTERS gets the optional P_IMPR_TYPE_CD and
--                          P_BUS_ID_TYPE_CD filters (LOV form LOV_IMPR_P); existing calls unchanged. New
--                          LOV_IMPR_DCLTN (declarations / statistical declarations of an importer, LOV form
--                          LOV_IMPR_DCLTN). Previous version: rollback/LOV_APX/v003/
--               2026-11-25 Claude Code 005 IMPR2150: LOV_SINGLE_IMPORTERS is now used by two LOVs (LOV_SINGLE_IMPORTERS
--                          of IMPR1140 and LOV_IMPORT_HQ_NBR of IMPR2150), so it gets the generic name SINGLE_IMPORTERS
--                          (CLAUDE.md 4d rule 2) and P_RULE_TYPE_ITEM becomes optional: without it only the SINGLE_IMPORTERS
--                          list is returned (LOV form LOV_IMPORT_HQ_NBR). Previous version: rollback/LOV_APX/v004/
--               2026-11-25 Claude Code 006 IMPR2180: REFERENCE_CODES gets the optional P_EXCLUDED_VALUE (one low value
--                          left out of the domain - PU LOAD_LIST: LIC_TYPE without 3); existing calls unchanged.
--                          Previous version: rollback/LOV_APX/v005/
--               2026-11-26 Claude Code 007 IMPR3100: new LOV_USER (users of a port, SC_USERS - LOV form LOV_USER,
--                          MISSING SOURCE: built from USER_ID.WHEN-VALIDATE-ITEM). Previous version: rollback/LOV_APX/v006/
--               2026-11-29 Claude Code 008 SPSS2110: new LOV_SHPG_AGNTS (LOV form LOV_SHPG_AGNTS, agent type 9 /
--                          status 2), LOV_SHIPS (LOV form LOV_SHIPS), LOV_SEA_FRGN_PORTS (LOV form LOV_SEA_FRGN_PORTS)
--                          and LOV_PORT_CONTRACTORS (LOV form LOV_PORT_CONTRACTORS). Previous version: rollback/LOV_APX/v007/
--               2026-11-30 Claude Code 009 SPSS2120: LOV_SEA_FRGN_PORTS is now used by three LOVs (LOV_SEA_FRGN_PORTS of
--                          SPSS2110, LOV_BL_FRGN_PORTS and LOV_OWNER_FRGN_PORTS of SPSS2120) and gets the generic name
--                          SEA_FOREIGN_PORTS (CLAUDE.md 4d rule 2). New LOV_FRAME_AGNTS (LOV form LOV_FRAME_AGNTS),
--                          LOV_BL_OWNERS (LOV form LOV_BL_OWNERS), LOV_VSSL_CNTNRS (containers of a manifest, CGFK LOV of
--                          VSSL_BL_ITEMS.CNTNR_SEQ), LOV_OIL_BUYERS (LOV form LOV_OIL_BUYERS), LOV_CNTNR_TYPES (LOV form
--                          LOV_CNTNR_TYPES), LOV_SEA_GOODS_TYPES and LOV_PKG_TYPES (CGFK LOVs of VSSL_BL_ITEMS). The manifest
--                          lists take the item that holds the manifest ROWID (P0_PAGE_PK, URL-safe or not).
--               2026-11-30 Claude Code 010 SPSS2120 phase 2 (functions): LOV_OPEN_MANIFESTS (LOV form LOV_VSSL_MFSTS with
--                          P_OPEN_ONLY = 1: manifests of a port and type not accepted - target of TRNFR_BL_TO_ANTHR_MFST /
--                          RE_EXPORT_PAYMENT), LOV_MULTI_CNTNRS (LOV form LOV_MULTI_CNTNRS: containers of the BL agent with
--                          room for the item weight - CD50_INSRT_CNTNRS_GRP), LOV_MULTI_BL_ITEMS (LOV form LOV_MULTI_BL_ITEMS:
--                          items of the BL not yet given to a new BL of the split BL_DECOMP, collection COLLECTION_BL_DECOMP).
--                          Previous version: rollback/LOV_APX/v009/
--               2026-12-01 Claude Code 011 SPSS2210: LOV_OPEN_MANIFESTS is now used by two LOVs (LOV_OPEN_MANIFESTS of
--                          SPSS2120 and LOV_VSSL_MFSTS of SPSS2210) and gets the generic name VESSEL_MANIFESTS (CLAUDE.md 4d
--                          rule 2) with P_OPEN_ONLY ('Y' = the LOV form parameter P_OPEN_ONLY 1, stage 5 left out; default
--                          'N' = every manifest of the port and type). New LOV_VSSL_BLS (LOV form LOV_VSSL_BLS with
--                          P_DLVRY_PORT_CD: open BLs (status < 2) of a vessel manifest for a delivery port) and
--                          LOV_CNTNRS_MULTI_SEL (SPSS2210 phase 2: containers with open BLs of the vessel manifest of a
--                          transfer manifest for the voyage destination; Checkbox Group - LOV form source missing).
--                          Previous version: rollback/LOV_APX/v010/
--               2026-12-01 Claude Code 012 SPSS2400: new LOV_COLL_DURTNS (LOV form LOV_COLL_DURTNS of CALL_BANK_LOV:
--                          bank branches with a collection period of a port on a date; R = BANK_CD-BANK_BRNCH_CD).
--                          Previous version: rollback/LOV_APX/v011/
--               2026-12-02 Claude Code 013 SPSS3140: new LOV_BA_OUT_REQS (LOV form LOV_BA_OUT_REQS of CALL_OUT_REQ_NBR_LOV:
--                          approved (status 4) exit requests of a port [/ importer]; R = OUT_REQ_NBR) and LOV_BA_OUT_ITEMS
--                          (LOV form LOV_BA_OUT_ITEMS of CALL_OUT_ITEMS_LOV - TODO: MISSING SOURCE, built from
--                          LOV_BA_OUT_ITEMS_LOA: items of an exit request; R = OUT_ITEM_SEQ).
--                          Previous version: rollback/LOV_APX/v012/
--               2026-12-02 Claude Code 014 SPSS3141: new LOV_REPS (PU CALL_REP_LOV: representatives REPS of a port,
--                          every representative while the port item is empty, ORDER BY REP_NBR; R = REP_NBR).
--                          Previous version: rollback/LOV_APX/v013/
--               2026-12-02 Claude Code 015 SPSS4120: new LOV_BUS_ID_TYPES (LOV form LOV_BUS_ID with STATUS 1: active
--                          business id types; R = BUS_ID_TYPE_CD), LOV_BA_BUILDING (LOV form LOV_BA_BUILDING: buildings of
--                          a port; R = BLDG_CD) and LOV_BA_WHOUSE (LOV form LOV_BA_WHOUSE: warehouses of a port [/ building];
--                          R = WHSE_CD). Previous version: rollback/LOV_APX/v014/
--               2026-12-02 Claude Code 016 SPSS4130: new LOV_BA_STRG_CNTNRS (Designer LOV CGFK$BA_STRG_REQ_ITEMS_STRD_CN:
--                          the containers of a storage request - port / request number / Hijri request date items;
--                          R = STRD_CNTNR_SEQ). Previous version: rollback/LOV_APX/v015/
--               2026-12-02 Claude Code 017 SPSS3120: new LOV_MANIFEST_NUMBERS, LOV_MANIFEST_BLS, LOV_MANIFEST_BL_ITEMS
--                          (LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS as Popup LOVs with Additional
--                          Outputs = the :GLOBAL values: R = MFST_NBR || '-' || Hijri MFST_DT (a number repeats every year,
--                          UI-LOV-003) / BL_SEQ / ITEM_SEQ). Previous version: rollback/LOV_APX/v016/
--                          Previous version: rollback/LOV_APX/v008/
--               2026-12-02 Claude Code 018 Performance (user report: LOVs open slower than in Forms on the same
--                          database): no PL/SQL call per row any more - HIJRI_TEXT(column) -> HIJRI_TEXT_SQL (TO_CHAR
--                          with the format read once), HIJRI_TEXT_TO_DATE(:item) -> HIJRI_DATE_SQL and ROWID_FROM_URL(:item)
--                          -> scalar subqueries evaluated once per query; every list starts with c_lov_select
--                          (/*+ FIRST_ROWS(25) */). Columns, order and results unchanged. Previous version: rollback/LOV_APX/v017/
--               2026-12-02 Claude Code 019 SPSS2410: LOV_MANIFEST_BL_ITEMS gets P_STORED_ONLY (DEFAULT 'Y' = items with a
--                          storage location, as before for SPSS3120; 'N' = every item of the BL - the re-query WHERE of
--                          the LOV form LOV_VSSL_BL_ITEMS, user request). Previous version: rollback/LOV_APX/v018/
--               2026-12-02 Claude Code 020 SPSS3140: LOV_BA_OUT_REQS R = OUT_REQ_NBR || '-' || Hijri OUT_REQ_DT (the
--                          number repeats, UI-LOV-003) + column OUT_REQ_NBR: :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT of the LOV
--                          form = Additional Outputs, no look-up of the date. Previous version: rollback/LOV_APX/v019/
--               2026-12-02 Claude Code 021 SPSS3120 (user: no _PK item): LOV_MANIFEST_NUMBERS returns R = MFST_NBR (the
--                          Popup LOV on the column item, choosing a row fills date / vessel by Additional Outputs);
--                          P_KEY_WITH_DATE 'Y' keeps R = MFST_NBR-Hijri MFST_DT for SPSS3130 until its review.
--                          Previous version: rollback/LOV_APX/v020/
--               2026-12-03 Claude Code 022 SPSS3130 reviewed (no _PK item): P_KEY_WITH_DATE removed from
--                          LOV_MANIFEST_NUMBERS (no caller left; R = MFST_NBR always); SPSS3140 reviewed: LOV_BA_OUT_REQS
--                          R = OUT_REQ_NBR (the Popup LOV on the item, no manual entry). Previous version: rollback/LOV_APX/v021/
--               2026-12-05 Claude Code 023 IMPR report pages (user request 2026-12-05: Popup LOV Additional Outputs,
--                          no second lookup): the SINGLE_IMPORTERS list without rule type (LOV_IMPORT_HQ_NBR of IMPR2150
--                          / IMPR2170) also returns BUS_ID_BRNCH, BUS_ID_TYPE_CD and BUS_ID_TYPE_NAME (BUS_ID_TYPES), the
--                          values IMPR2150 HQ_IMPR_NBR.WHEN-VALIDATE-ITEM read; the rule type list (IMPR1140) is unchanged.
--                          Previous version: rollback/LOV_APX/v022/
--               2026-12-05 Claude Code 024 SPSS4140: new LOV_STORAGE_REQUEST_BLS (LOV form LOV_VSSL_BLS with P_STRG_LOC_CD
--                          3 / 1 of BL_SEQ2.KEY-LISTVAL: the BLs of a manifest for a storage purpose - transhipment
--                          locations 3 / 5 for purpose 4, else 1 / 2; R = BL_SEQ, columns BL_NBR / BL_TOT_ITEMS /
--                          BL_TOT_KG_WGT = the :GLOBAL values, Additional Outputs) and LOV_BA_ALTERNATE_CNTNRS (LOV form
--                          LOV_BA_STRG_CNTNRS with P_CNTNR_STA 3 of SHOW_BA_CNTNR_LOV / SHOW_NEW_CNTNR_LOV: the alternate
--                          containers of a storage request; R = STRD_CNTNR_SEQ). Previous version: rollback/LOV_APX/v023/
--               2026-12-05 Claude Code 025 IMPR1140 (Popup LOV Additional Outputs, no second lookup): SINGLE_IMPORTERS
--                          with the rule type item returns the same 7 columns as without it (BUS_ID_BRNCH, BUS_ID_TYPE_CD,
--                          BUS_ID_TYPE_NAME added); the rule type 12 branch (IMPORTERS of the port, one row per
--                          HQ_IMPR_NBR) takes every value from ONE importer row (KEEP DENSE_RANK FIRST ORDER BY ROWID, as
--                          the Forms ROWNUM = 1) instead of MAX per column. Previous version: rollback/LOV_APX/v024/
--               2026-12-05 Claude Code 026 SPSS4200: new LOV_BA_STRG_REQS (LOV form LOV_BA_STRG_REQS with
--                          P_REQ_STA_CD 4 of STRG_REQ_NBR.KEY-LISTVAL: the accepted storage requests of a port; R =
--                          STRG_REQ_NBR, STRG_REQ_DT Hijri text / OWNER_NAME / GOODS_ORIGIN / STRG_DIRECTION as Additional
--                          Outputs) and LOV_BA_STRG_ITEMS (LOV form LOV_BA_STRG_ITEMS of STRD_ITEM_SEQ.KEY-LISTVAL: the
--                          items of a storage request with container mark / type and balances; R = STRD_ITEM_SEQ).
--                          Previous version: rollback/LOV_APX/v025/
--               2026-12-05 Claude Code 027 SPSS4300: new LOV_REPACKAGED_RESULTS (master-detail relation CGFK$OTI_RRI_FK of
--                          BA_OUT_ITEMS on BA_RPKG_RSLTD_ITEMS: the results of an accepted repackaging of a storage
--                          item, the block WHERE of BA_RPKG_RSLTD_ITEMS; R = RSLTD_ITEM_SEQ, columns RSLTD_ITEM_DESC,
--                          package type, RSLTD_QTY_BALC, RSLTD_WGT_BALC). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v026/
--               2026-12-06 Claude Code 028 SPSS8809: new LOV_SD_PORT_NAMES (PU PORTS: record group GROUP_TYPE5 =
--                          SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS, POPULATE_LIST of the list item PORT; every
--                          port, shown by its name - D = PORT_NAME, R = PORT_CD). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v027/
--               2026-12-08 Claude Code 029 SPSS6100: new LOV_SEA_ACTION_TYPES (LOV form LOV_SEA_ACTN_TYPES: P_STATUS 1,
--                          P_BL_DOMAIN = the BL domain item; R = ACTN_CD, D = ACTN_DESC) and LOV_SEA_REPORT_TYPES (LOV
--                          form LOV_SEA_RPT_TYPES: same parameters; R = RPT_TYPE_CD, D = RPT_TYPE_DESC). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v028/
--               2026-12-08 Claude Code 030 SPSS6200: new LOV_SEA_TRANSFER_VOYAGES (LOV form LOV_SEA_TRNFR_VYGS:
--                          P_SRC_PORT, P_DEST_PORT = NVL(:P_CURR_PORT_CD, DEST_PORT_CD); block ORDER BY VYG_DT DESC,
--                          VYG_ARVL_DT DESC, VYG_NBR; R = VYG_NBR, columns VYG_DT, letter number / date, arrival,
--                          unloading, destination port). Existing functions unchanged. Previous version: rollback/LOV_APX/v029/
--               2026-12-08 Claude Code 031 SPSS6510: LOV_MANIFEST_NUMBERS gets the column DPTR_DT (departure date,
--                          Additional Output of SPSS6510 PU CALL_MFSTS_LOV); LOV_MANIFEST_BLS gets the column
--                          BL_SHPMT_GNRL_DESC and the optional P_AGENT_ITEM (LOV form LOV_VSSL_BLS: SHPG_AGNT_NBR =
--                          NVL(:PARAMETER.P_SHPG_AGNT_NBR, SHPG_AGNT_NBR)). Existing calls unchanged.
--                          Previous version: rollback/LOV_APX/v030/
--               2026-12-09 Claude Code 032 SPSS7503: new LOV_XRAY_BUILDING_HOSTS (LOV CGFK$XRAY_CUSTOMS_STATIONS_XRA:
--                          record group on XRAY_SYSTEMS_INFO, no WHERE; R = D = XRAY_BUILDING_HOST, column PORT_CD =
--                          Additional Output). Existing functions unchanged. Previous version: rollback/LOV_APX/v031/
--               2026-12-09 Claude Code 033 SPSS7505: new LOV_XRAY_CNTNRS (LOV form LOV_XRAY_CNTNRS, PU GET_DATA: X-ray
--                          images XRAY_CNTNR_INSPCTS of the declaration P_DCLTN_ISN (export: VSSL_BLS.DCLTN_ISN, import:
--                          SEA_DLVY_ORDERS.DCLTN_ISN), without a declaration the manifest type of the mode; R = ROWID of
--                          VSSL_CNTNRS, D = CNTNR_MRK). Existing functions unchanged. Previous version: rollback/LOV_APX/v032/
--               2026-12-09 Claude Code 034 SPSS7507: new MANUAL_INSPECTION_REASONS (LOV form LOV_MANUAL_INSP_RSN:
--                          MANUAL_INSPCT_RESONS STATUS = 1 ORDER BY ORDER_BY_COL; R = D = RESON_CD, RESON_DESC) and
--                          MANUAL_INSPECTION_SUB_REASONS (LOV form LOV_MANUAL_SUB_RSN: MANUAL_INSP_SUB_RSNS of the reason
--                          P_RESON_CD, STATUS = 1; R = D = SUB_RESON_CD, RESON_DESC). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v033/
--               2026-12-09 Claude Code 035 SPSS8140: new LOV_MANIFEST_OWNERS (LOV form LOV_BL_OWNERS with P_PORT_CD /
--                          P_MFST_TYPE / P_MFST_NBR / P_MFST_DT: BL_OWNERS of the manifest picked by page items, Hijri date
--                          item; R = D = OWNER_NBR, OWNER_NAME). Existing functions unchanged. Previous version:
--                          rollback/LOV_APX/v034/
--               2026-12-09 Claude Code 036 SPSS8170: new LOV_SEA_FOREIGN_PORTS (LOV form LOV_SEA_FRGN_PORTS with
--                          P_CTRY_CD / P_PORT_TYPE_CD = 1: sea ports of the country picked by a page item; R = D = PORT_CD,
--                          PORT_ENG_NAME, PORT_ARBC_NAME). Package version string corrected (was 034). Existing functions
--                          unchanged. Previous version: rollback/LOV_APX/v035/
--               2026-12-09 Claude Code 037 SPSS8180: new LOV_DELIVERY_PORT_MANIFESTS (LOV form LOV_VSSL_MFSTS with
--                          P_MFST_TYPE, no port: manifests of the type holding a BL delivered to the port item -
--                          SPSS8180.rdf filters VB.DLVRY_PORT_CD; R = D = MFST_NBR, MFST_DT Hijri text). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v036/
--               2026-12-09 Claude Code 038 SPSS8193: new LOV_BROKER_DECLARATIONS (LOV form LOV_BRKR_DCLTNS: the
--                          declarations of the port and type, DCLTN_DT DESC, DCLTN_NBR DESC; R = D = DCLTN_NBR, DCLTN_DT
--                          Hijri text = Additional Output). Existing functions unchanged. Previous version:
--                          rollback/LOV_APX/v037/
--               2026-12-09 Claude Code 039 SPSS8195: new LOV_SHIP_NAMES_ALL_PORTS / LOV_SHIP_IMO_ALL_PORTS (LOV form
--                          LOV_SHIPS_ALL_PORTS: SHIPS_CD of every port, DISTINCT; R = D = VSSL_ARBC_NAME / IMO_CD,
--                          NTLY_CTRY_CD, CRTY_ARBC_NAME = Additional Outputs). Existing functions unchanged. Previous
--                          version: rollback/LOV_APX/v038/
--               2026-12-09 Claude Code 040 SPSS8200: new LOV_TRANSFER_VSSL_MFSTS (LOV form LOV_VSSL_MFSTS of the grid
--                          column VSSL_MFST_NBR: import manifests (type 1) of the voyage source port; R = D = MFST_NBR,
--                          MFST_DT Hijri text, ship, agent, vessel voyage, arrival / unloading = Additional Outputs).
--                          Existing functions unchanged. Previous version: rollback/LOV_APX/v039/
--               2026-12-09 Claude Code 041 SPSS8220: LOV_SEA_TRANSFER_VOYAGES P_DEST_PORT_ITEM optional (DEFAULT NULL:
--                          no destination filter, as LOV form LOV_SEA_TRNFR_VYGS without P_DEST_PORT). Existing calls
--                          unchanged. Previous version: rollback/LOV_APX/v040/
--               2026-12-10 Claude Code 042 SPSS8250: new LOV_SEA_DELIVERY_ORDERS (LOV form LOV_SEA_DLVY_ORDERS with
--                          P_PORT_CD / P_SHPG_AGNT: delivery orders of the port and agent items, DO_ISS_DT DESC, DO_NBR
--                          DESC; R = D = DO_NBR, DO_ISS_DT Hijri text = Additional Output, owner, agent). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v041/
--               2026-12-10 Claude Code 043 SPSS8311: new LOV_TARIFF_CHAPTERS (LOV form LOV_TARRIF_CHAPTER: R = D =
--                          CHPT_CODE, CHPT_ARBC_DESC) and LOV_CHAPTER_HARMONIZED_TARIFF (LOV form LOV_HARM_TARIFF with
--                          P_CHPT_CODE: tariff items of the chapter item, every item when it is empty). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v042/
--               2026-12-10 Claude Code 044 SPSS8193: LOV_BROKER_DECLARATIONS gets a DCLTN_ISN column (Additional
--                          Output, :GLOBAL.DCLTN_ISN); R = D = DCLTN_NBR unchanged. Other functions unchanged. Previous version: rollback/LOV_APX/v043/
--               2026-12-10 Claude Code 045 SPSS8415: new LOV_ALL_PORT_CONTRACTORS (LOV form LOV_PORT_CONTR: every
--                          PORT_CONTRACTORS row, no status / port filter; R = D = PORT_CNTRCTR_CD, PORT_CNTRCTR_ANAME =
--                          Additional Output). Existing functions unchanged. Previous version: rollback/LOV_APX/v044/
--               2026-12-13 Claude Code 046 SPSS7501: new LOV_CNTNRS_INSP (LOV form LOV_CNTNRS_INSP, button
--                          SEARCH_BLK.INSP_LOV: X-ray / manual-inspection containers of the declaration P_DCLTN_ISN
--                          of port P_PORT_CD; R = D = CNTNR_MRK). Existing functions unchanged. Previous version: rollback/LOV_APX/v045/
--               2026-12-15 Claude Code 049 REFERENCE_CODES gets the optional P_VALUES_ITEM (an item holding the
--                    allowed low values separated by ',', as LOV_PENDING_RSLTS populate_list_with_query ... IN (...)
--                    of the operation mode; SPSS7501 dialog 750104). Previous version: rollback/LOV_APX/v048/
--               2026-12-13 Claude Code 048 LOV_CNTNR_DATA_CMPLT / LOV_CNTNR_TRNST_DATA: last inspection date
--                    subquery no longer passed to HIJRI_TEXT_SQL (DBMS_ASSERT ORA-44004 when the item rendered)
--               2026-12-13 Claude Code 047 SPSS7501 LOV forms: new LOV_XRAY_STATION_CNTNRS (LOV_XRAY_CNTNRS called
--                          with P_CSTMS_WS_ID / P_REC_STATUS_CD), LOV_CNTNR_DATA_CMPLT, LOV_CNTNR_TRNST_DATA (containers
--                          sent back for incomplete data in an inspection period); R = D = CNTNR_MRK. Existing functions
--                          unchanged. Previous version: rollback/LOV_APX/v046/
--               2026-12-15 Claude Code 050 SPSS8424: new LOV_SEA_TRANSFER_MANIFESTS (LOV form LOV_SEA_TRNFR_MFSTS:
--                          transfer manifests of one voyage P_SRCE_PORT_CD / P_VYG_NBR / P_VYG_DT; R = D =
--                          VYG_MFST_NBR, VYG_MFST_DT / VSSL_MFST_NBR / VSSL_MFST_DT = Additional Outputs). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v049/
--               2026-12-15 Claude Code 051 SPSS8801: new LOV_DECLARATION_STATUSES (LOV form LOV_DCLTN_STATUS,
--                          DCLTN_TYPE '1'; R = D = DCLTN_STA_CD, DCLTN_STA_DESC = Additional Output) and
--                          LOV_DECLARATION_GROUPS (LOV form LOV_GROUP_ID, DCLTN_GRPS of the user: role DCLN_R69 or
--                          manager / deputy / shift manager; R = D = GRP_ID, GRP_NAME = Additional Output). Existing
--                          functions unchanged. Previous version: rollback/LOV_APX/v050/
--               2026-12-15 Claude Code 052 SPSS8805: new LOV_PORT_DECLARATION_GROUPS (PU GROUPS1: record group
--                          GROUP_TYPE3 = SELECT GRP_NAME, TO_CHAR(GRP_ID) FROM DCLTN_GRPS WHERE PORT_CD = :PORT,
--                          populates the list P_GROUP_ID; D = GRP_NAME, R = GRP_ID). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v051/
--               2026-12-16 Claude Code 053 SPSS8951: new LOV_BROKERS (LOV forms LOV_BRKR / LOV_BRKR_IMPR: brokers of
--                          the licence type, port of the licence or 99, only the brokers of the importer in BRKIMPS
--                          when an importer is chosen; R = D = LIC_NBR, BRKR_NAME = Additional Output) and
--                          LOV_BROKER_IMPORTERS (LOV forms LOV_IMPR / LOV_BRKR_IMPR: importers of the port, only the
--                          importers of the broker in BRKIMPS when a licence is chosen; R = D = IMPR_NBR,
--                          ARBC_IMPR_NAME = Additional Output). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v052/
--               2026-12-16 Claude Code 054 SPSS8952: new LOV_DIRECTION_DECLARATIONS (LOV form LOV_DCLTN with
--                          PORT_CD and ONLY_IMP_OR_EXP: 1 import = DCLTN_TYPE_CD IN (1, 2), 2 export = IN (3, 4, 5, 6);
--                          R = D = DCLTN_NBR, DCLTN_ISN / DCLTN_DT = Additional Outputs). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v053/
--               2026-12-16 Claude Code 055 SPSS8953: new LOV_INSPECTORS (LOV form LOV_INSPECTORS with P_REC_STATUS = 1,
--                          no port / group: users of INSPTR_GRPS with REC_STATUS 1; R = D = USER_ID, USR_ANAME =
--                          Additional Output). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v054/
--               2026-12-16 Claude Code 056 SPSS8957: new LOV_DECLARATION_STATUS_NAMES (PU DCLTN_STA record group
--                          DCLN_STA: DISTINCT DCLTN_STA_DESC, TO_CHAR(DCLTN_STA_CD) of DCLTN_TYPE_CD 1 ORDER BY
--                          DCLTN_STA_DESC -> Select List, D = DCLTN_STA_DESC, R = DCLTN_STA_CD). Existing functions unchanged.
--                          Previous version: rollback/LOV_APX/v055/
--               2026-12-16 Claude Code 057 SPSS8958: LOV_BROKERS P_IMPR_ITEM optional (DEFAULT NULL = no importer
--                          filter; SPSS8958 LOV form LOV_BRKR has no importer). Other functions unchanged.
--                          Previous version: rollback/LOV_APX/v056/
--               2026-12-16 Claude Code 058 SPSS8965: LOV_DECLARATION_STATUS_NAMES new optional P_STATUS_CODES
--                          (DEFAULT NULL = every status; SPSS8965 PU DCLTN_STA: DCLTN_STA_CD IN (7,15,3,17)).
--                          Other functions unchanged. Previous version: rollback/LOV_APX/v057/
--               2026-12-16 Claude Code 059 SPSS9203: new LOV_MANIFEST_CNTNRS (VSSL_CNTNRS of one manifest by its
--                          keys; LOV form LOV_VSSL_CNTNRS). Other functions unchanged. Previous version: rollback/LOV_APX/v058/
--               2026-12-16 Claude Code 060 SPSS5100: new LOV_CONTRACTOR_DISCHARGE_AREAS (DISCHARGE_AREAS of one port
--                          contractor in the port; LOV form LOV_PRT_CNT_DSC_AREA). Other functions unchanged.
--                          Previous version: rollback/LOV_APX/v059/
--               2026-12-17 Claude Code 061 SPSS7501: new LOV_CNTNR_BZMS_DATA (LOV form LOV_CNTNR_BZMS_DATA, function
--                          DSP_CNTNR_DATA_CMPLT_BZMS; port = customs setting PORT_CD, needs EXECUTE on GNRL). Other
--                          functions unchanged. Previous version: rollback/LOV_APX/v060/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.LOV_APX AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '061';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '034';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '034';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'LOV_APX';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
   V_MODIFIED_BY       VARCHAR2 (50) := 'Claude Code';
   V_INFO              VARCHAR2 (500)
      :=    'PACKAGE NAME :  '
         || V_PACKAGE_NAME
         || CHR (10)
         || CHR (13)
         || V_PKG_VERSION
         || CHR (10)
         || CHR (13)
         || 'MODIFIED DATE : '
         || V_LAST_MODIFY_DT
         || CHR (10)
         || CHR (13)
         || 'MODIFIED BY : '
         || V_MODIFIED_BY;

    -- =========================================================================
    -- CODE TABLES (CG_REF_CODES)
    -- =========================================================================
    -- Source: CGDV$POPULATE_DYNAMIC_LISTS (list items / pop lists on a CG_REF_CODES domain)
    -- Columns: D = RV_MEANING, R = RV_LOW_VALUE.  Used as a Select List.
    -- P_EXCLUDED_VALUE: one RV_LOW_VALUE left out of the list (IMPR2180 PU LOAD_LIST: LIC_TYPE, RV_LOW_VALUE != 3).
    FUNCTION REFERENCE_CODES (P_DOMAIN         IN VARCHAR2,
                              P_EXCLUDED_VALUE IN VARCHAR2 DEFAULT NULL,
                              P_VALUES_ITEM    IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- =========================================================================
    -- PORTS (SD_PORTS)
    -- =========================================================================
    -- Source: LOV form LOV_SD_PORTS / CGFK$<BLOCK>_PORT_CD
    -- Columns: D = R = PORT_CD, PORT_NAME.  Active ports of the user's port type (f345 item P_PORT_TYPE).
    FUNCTION LOV_SD_PORTS (P_PORT_TYPE_ITEM IN VARCHAR2 DEFAULT 'P_PORT_TYPE')
       RETURN VARCHAR2;

    -- Source: SUPPORT_ENTRY record group LOV_SD_PORTS (SD_PORTS + CG_REF_CODES domain PORT_TYPE_CD)
    -- Columns: D = R = PORT_CD, RV_MEANING (port type), PORT_NAME.
    FUNCTION LOV_SD_PORTS_TYPES
       RETURN VARCHAR2;

    -- Source: SPSS8809 PU PORTS (record group GROUP_TYPE5 = SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS, populates
    --         the list item CALLING_PARAMETERS.PORT): every port, no status / type filter.
    -- Columns: D = PORT_NAME, R = PORT_CD (Select List of the report screens).
    FUNCTION LOV_SD_PORT_NAMES
       RETURN VARCHAR2;

    -- =========================================================================
    -- COUNTRIES AND CITIES
    -- =========================================================================
    -- Source: LOV form LOV_COUNTRIES / CGFK$<BLOCK>_<ITEM>_CTRY_CD
    -- Columns: D = R = CTRY_CD, CRTY_ARBC_NAME.
    FUNCTION LOV_COUNTRIES
       RETURN VARCHAR2;

    -- Source: IMPR1110 PU CALL_LOV_COUNTRIES / CALL_LOV_COUN_GULF
    -- Columns: D = R = CTRY_CD, CRTY_ARBC_NAME.  Importer type 4 with business id type 16: the gulf countries
    -- only; otherwise every active country.
    FUNCTION GULF_COUNTRIES (P_IMPORTER_TYPE_ITEM      IN VARCHAR2,
                             P_BUSINESS_ID_TYPE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOV form LOV_CITIES / LOV_CITIES_IMP
    -- Columns: D = R = CITY_CD, CITY_ARB_NAME (+ MINS_COMM_CD when P_WITH_MINISTRY_CODE).
    -- Active cities of the country in item P_COUNTRY_ITEM (all countries when it is empty).
    FUNCTION CITIES (P_COUNTRY_ITEM         IN VARCHAR2,
                     P_WITH_MINISTRY_CODE   IN BOOLEAN DEFAULT FALSE)
       RETURN VARCHAR2;

    -- Source: LOV form LOV_CITIES_IMP on IMPORTERS.CITY_CODE_OF_ID
    -- Columns: D = R = CITY_CD, CITY_ARB_NAME, MINS_COMM_CD.  As CITIES, but importer type 3 with business id
    -- type 2 always uses country 100.
    FUNCTION LOV_CITIES_IMP_ID (P_COUNTRY_ITEM            IN VARCHAR2,
                                    P_IMPORTER_TYPE_ITEM      IN VARCHAR2,
                                    P_BUSINESS_ID_TYPE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- IMPORTERS
    -- =========================================================================
    -- Source: LOV form LOV_Impr_Type (type part) / CGFK$IMPORTERS_IMPR_TYPE_CD
    -- Columns: D = R = IMPR_TYPE_CD, IMPR_TYPE_NAME.  Item P_ALL_STATUSES_ITEM = '1' (Forms :GLOBAL.CHK_IMP_TYP)
    -- also lists the inactive types.
    FUNCTION LOV_IMPR_TYPE (P_ALL_STATUSES_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOV form LOV_Impr_Type (business id type part)
    -- Columns: D = BUS_ID_TYPE_NAME, R = BUS_ID_TYPE_CD.  Business id types of the importer type in
    -- P_IMPORTER_TYPE_ITEM.  Used as a Select List.
    FUNCTION BUSINESS_ID_TYPES (P_IMPORTER_TYPE_ITEM   IN VARCHAR2,
                                P_ALL_STATUSES_ITEM    IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOV form LOV_IMPR
    -- Columns: D = R = IMPR_NBR, ARBC_IMPR_NAME, BUS_ID, BUS_ID_BRNCH, IMPR_TEL_NBR.  Importers of the port in
    -- item P_PORT_ITEM (default: the f345 item P_CURR_PORT_CD, the user's port). When P_DEFAULT_PORT_ITEM is
    -- given, an empty P_PORT_ITEM falls back to it (IMPR2110 REP_LOV_IMPR: NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD)).
    -- P_IMPR_TYPE_CD / P_BUS_ID_TYPE_CD (fixed numbers, optional): only importers of that type / business id type
    -- (LOV form LOV_IMPR_P with the parameters IMPR_TYPE_CD and BUS_ID_TYPE_CD, IMPR1160 CALL_IMPR_LOV: 4 and 5).
    FUNCTION IMPORTERS (P_PORT_ITEM         IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD',
                        P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT NULL,
                        P_IMPR_TYPE_CD      IN NUMBER   DEFAULT NULL,
                        P_BUS_ID_TYPE_CD    IN NUMBER   DEFAULT NULL)
       RETURN VARCHAR2;

    -- =========================================================================
    -- DECLARATIONS
    -- =========================================================================
    -- Source: IMPR1160 PU CALL_IMPR_DCLTN_LOV -> LOV form LOV_IMPR_DCLTN (WHEN-NEW-FORM-INSTANCE cursors CUR_DC /
    --         CUR_ST): customs declarations (type 1, DECLARATIONS) or statistical declarations (type 2, STATS_DCLTNS)
    --         of the importer in the port. Other types: no rows (as the LOV form).
    -- Columns: D = R = declaration number, DCLTN_DT (Hijri text in FORMS_APX.HIJRI_DATE_FORMAT).
    FUNCTION LOV_IMPR_DCLTN (P_DCLTN_TYPE_ITEM IN VARCHAR2,
                             P_IMPR_NBR_ITEM   IN VARCHAR2,
                             P_PORT_ITEM       IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2;

    -- Source: IMPR1140 PU SINGLE_IMP_LOV -> LOV forms LOV_IMPORT_HQ_NBR (SINGLE_IMPORTERS) and LOV_IMPORT_HQ_N12
    --         (IMPORTERS, used when the rule type is 12); IMPR2150 PU SINGLE_IMP_LOV -> LOV_IMPORT_HQ_NBR only.
    -- Columns: D = R = HQ_IMPR_NBR, ARBC_IMPR_NAME, BUS_ID, BUS_ID_BRNCH, BUS_ID_TYPE_CD, BUS_ID_TYPE_NAME (the
    --          Additional Outputs of IMPR2150 (023) and IMPR1140 (025)). P_RULE_TYPE_ITEM = item holding the rule
    --          type; rule type 12 lists the importers of the port in P_PORT_ITEM (default: the user's port), the
    --          values of one importer row per HQ_IMPR_NBR (Forms ROWNUM = 1). Without P_RULE_TYPE_ITEM: the
    --          SINGLE_IMPORTERS list only (LOV form LOV_IMPORT_HQ_NBR).
    -- Used by: LOV_SINGLE_IMPORTERS (IMPR1140), LOV_IMPORT_HQ_NBR (IMPR2150).
    FUNCTION SINGLE_IMPORTERS (P_RULE_TYPE_ITEM IN VARCHAR2 DEFAULT NULL,
                               P_PORT_ITEM      IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2;

    -- =========================================================================
    -- TARIFF
    -- =========================================================================
    -- Source: IMPR1140 record group CGFK$IMPR_RULE_TARIFF_HRMNZD_C (LOV form LOV_TRF_ITEMS)
    -- Columns: D = R = HRMNZD_CODE, ITEM_ARBC_DESC.
    FUNCTION LOV_HARMONIZED_TARIFF
       RETURN VARCHAR2;

    -- =========================================================================
    -- SUPPORT LETTERS
    -- =========================================================================
    -- Source: SUPPORT_ENTRY record group LOV_SUPP_TITLES
    -- Columns: D = R = SUPP_TITLE_CD, SUPP_TITLE_NM.  Active titles.
    FUNCTION LOV_SUPP_TITLES
       RETURN VARCHAR2;

    -- =========================================================================
    -- USERS (SC_USERS)
    -- =========================================================================
    -- Source: IMPR3100 PU LOV_USER -> LOV form LOV_USER (CALL_FORM with PORT_CD = :P_PORT_CD, returns
    --         :GLOBAL.USER_ID2 / USR_ANAME). TODO: MISSING SOURCE LOV_USER.fmb (not in the repository): the query is
    --         taken from USER_ID.WHEN-VALIDATE-ITEM (SC_USERS WHERE PORT_CD = :P_PORT_CD AND USER_ID = :USER_ID).
    -- Columns: D = R = USER_ID, USR_ANAME.  Users of the port item, else of the fallback item.
    FUNCTION LOV_USER (P_PORT_ITEM         IN VARCHAR2,
                       P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;
    -- =========================================================================
    -- SEA MANIFESTS (SPSS2110)
    -- =========================================================================
    -- Source: SPSS2110 PU CALL_AGNTS_LOV -> LOV form LOV_SHPG_AGNTS (P_AGENT_TYPE = 9, P_AGENT_STATUS = 2,
    --         P_SUSPEND / P_CHECK_AGENT not passed = NULL / 0).
    -- Columns: D = R = SHPG_AGNT_NBR, AGNT_ARBC_NAME.  Agents of every work type except 5, status 2 (never 3).
    FUNCTION LOV_SHPG_AGNTS
       RETURN VARCHAR2;

    -- Source: SPSS2110 PU CALL_SHIPS_LOV -> LOV form LOV_SHIPS (P_PORT_CD, P_SHIP_TYPE, P_STATUS = 1).
    -- Columns: D = R = SHIP_CD, VSSL_ARBC_NAME, NTLY_CTRY_CD, TANKER_OWNER_ARBC_NAME.  Active ships of the port in
    -- item P_PORT_ITEM (every port when it is empty) of the ship type in item P_SHIP_TYPE_ITEM (every type when empty).
    FUNCTION LOV_SHIPS (P_PORT_ITEM      IN VARCHAR2,
                        P_SHIP_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2110 / SPSS2120 PU CALL_FRGN_PORTS_LOV -> LOV form LOV_SEA_FRGN_PORTS (P_PORT_TYPE_CD = 1, P_STATUS = 1);
    --         used by LOV_SEA_FRGN_PORTS, LOV_BL_FRGN_PORTS, LOV_OWNER_FRGN_PORTS.
    -- Columns: D = R = PORT_CD, PORT_ENG_NAME, PORT_ARBC_NAME, CTRY_CD.  Active sea ports of the country in item
    -- P_COUNTRY_ITEM (every country when it is empty).
    FUNCTION SEA_FOREIGN_PORTS (P_COUNTRY_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2110 MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL -> LOV form LOV_PORT_CONTRACTORS (P_CURR_PORT_CD).
    -- Columns: D = R = PORT_CNTRCTR_CD, PORT_CNTRCTR_ANAME, PORT_CNTRCTR_ENAME.  Active contractors with a discharge
    -- area in the port of item P_PORT_ITEM (every port when it is empty).
    FUNCTION LOV_PORT_CONTRACTORS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: SPSS8415 CALLING_PARAMETERS.PORT_CNTRCTR_CD.KEY-LISTVAL -> LOV form LOV_PORT_CONTR (block PORT_CONTRACTORS,
    -- no WHERE). Columns: D = R = PORT_CNTRCTR_CD, PORT_CNTRCTR_ANAME, PORT_CNTRCTR_ENAME. Every port contractor.
    FUNCTION LOV_ALL_PORT_CONTRACTORS
       RETURN VARCHAR2;
    -- =========================================================================
    -- SEA MANIFESTS (SPSS2120, version 009)
    -- =========================================================================
    -- Source: SPSS2120 PU CALL_AGNTS_LOV -> LOV form LOV_FRAME_AGNTS (the agents of the frames of the manifest).
    --         P_MANIFEST_ITEM = item with the ROWID of VSSL_MFSTS (P0_PAGE_PK).
    FUNCTION LOV_FRAME_AGNTS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 PU SHOW_BL_OWNERS -> LOV form LOV_BL_OWNERS (owners of the manifest).
    FUNCTION LOV_BL_OWNERS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 VSSL_BL_ITEMS.CNTNR_SEQ (CGFK$VSSL_BL_ITEMS_CNTNR_SEQ / LOV form LOV_VSSL_CNTNRS): containers of
    --         the manifest.
    FUNCTION LOV_VSSL_CNTNRS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 VSSL_BLS.BUYER_NBR.KEY-LISTVAL -> LOV form LOV_OIL_BUYERS (P_PORT_CD, P_STATUS 1).
    FUNCTION LOV_OIL_BUYERS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 VSSL_CNTNRS.CNTNR_TYPE_CD.KEY-LISTVAL -> LOV form LOV_CNTNR_TYPES (active types).
    FUNCTION LOV_CNTNR_TYPES
       RETURN VARCHAR2;

    -- Source: SPSS2120 VSSL_BL_ITEMS.GDS_TYPE_CD (CGFK$VSSL_BL_ITEMS_GDS_TYPE_CD, active goods types).
    FUNCTION LOV_SEA_GOODS_TYPES
       RETURN VARCHAR2;

    -- Source: SPSS2120 VSSL_BL_ITEMS.PKG_TYPE_CD (CGFK$VSSL_BL_ITEMS_PKG_TYPE_CD, active package types).
    FUNCTION LOV_PKG_TYPES
       RETURN VARCHAR2;

    -- Source: LOV form LOV_VSSL_MFSTS (manifests of P_PORT_CD / P_MFST_TYPE, ORDER BY MFST_DT DESC, MFST_NBR DESC):
    --         SPSS2120 PU CALL_VSSL_MNFST_LOV(port, type, 1) with P_OPEN_ONLY = 1 (POST-QUERY: MFST_STG_CD = 5 refused) ->
    --         P_OPEN_ONLY => 'Y'; SPSS2210 PU CALL_VSSL_MFSTS_LOV / CGFK LOV of VSSL_MFST_NBR -> 'N'. R = ROWID.
    FUNCTION VESSEL_MANIFESTS (P_PORT_ITEM      IN VARCHAR2,
                               P_MFST_TYPE_ITEM IN VARCHAR2,
                               P_OPEN_ONLY      IN VARCHAR2 DEFAULT 'N')
       RETURN VARCHAR2;

    -- Source: SPSS2210 PU CALL_MFST_BLS_LOV -> LOV form LOV_VSSL_BLS (P_PORT_CD, P_MFST_TYPE 1, P_MFST_NBR, P_MFST_DT,
    --         P_DLVRY_PORT_CD: BL_STA_CD < 2 and DLVRY_PORT_CD = P_DLVRY_PORT_CD), ORDER BY BL_SEQ. The manifest date item
    --         holds the Hijri text (FORMS_APX.HIJRI_DATE_FORMAT). R = BL_SEQ.
    FUNCTION LOV_VSSL_BLS (P_PORT_ITEM       IN VARCHAR2,
                           P_MFST_NBR_ITEM   IN VARCHAR2,
                           P_MFST_DT_ITEM    IN VARCHAR2,
                           P_DLVRY_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2400 PU CALL_BANK_LOV -> LOV form LOV_COLL_DURTNS (COLL_DURTNS of P_PORT_CD (all ports when empty)
    --         whose collection period holds P_DATE (every period when empty)). The date item holds the Hijri text.
    --         R = BANK_CD || '-' || BANK_BRNCH_CD (the caller splits it), D = bank - branch.
    FUNCTION LOV_COLL_DURTNS (P_PORT_ITEM IN VARCHAR2,
                              P_DATE_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2210 DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL -> LOV form LOV_CNTNRS_MULTI_SEL (TODO: MISSING SOURCE - built from
    --         its call: P_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT of the vessel manifest, P_ITEM_STA_CD 1,
    --         P_DLVRY_PORT_CD; and the cursor CNTNR_BLS of ATTACH_BLS_AND_CNTNRS). The vessel manifest is the one of the
    --         transfer manifest in the items (port, VYG_MFST_NBR, VYG_MFST_DT Hijri text). R = CNTNR_SEQ.
    FUNCTION LOV_CNTNRS_MULTI_SEL (P_PORT_ITEM          IN VARCHAR2,
                                   P_VYG_MFST_NBR_ITEM  IN VARCHAR2,
                                   P_VYG_MFST_DT_ITEM   IN VARCHAR2,
                                   P_DLVRY_PORT_ITEM    IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 PU CALL_MULTI_CNTNR_LOV -> LOV form LOV_MULTI_CNTNRS (P_PORT_CD .. P_MFST_DT of the manifest,
    --         P_SHPG_AGNT_NBR of the BL P_BL_SEQ_ITEM, P_ITEM_WT; POST-QUERY: refused when the items weight + P_ITEM_WT
    --         >= GOODS_WT).
    FUNCTION LOV_MULTI_CNTNRS (P_MANIFEST_ITEM IN VARCHAR2,
                               P_BL_SEQ_ITEM   IN VARCHAR2,
                               P_ITEM_WT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS2120 PU CALL_MULTI_BL_ITEMS_LOV -> LOV form LOV_MULTI_BL_ITEMS (items of the BL P_BL_SEQ, ORDER BY
    --         BL_SEQ, ITEM_SEQ) without the items already given to a new BL of the split (APEX collection
    --         COLLECTION_BL_DECOMP = :GLOBAL.SELECTED_ITEMS of the earlier rounds of BL_PARTATIONS).
    FUNCTION LOV_MULTI_BL_ITEMS (P_MANIFEST_ITEM IN VARCHAR2,
                                 P_BL_SEQ_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS3140 PU CALL_OUT_REQ_NBR_LOV -> LOV form LOV_BA_OUT_REQS (BA_OUT_REQS_VW; PRE-FORM: P_IMPR_NBR ->
    --         OTRQ_IMPR_NBR, PRE-QUERY: P_REQ_STA_CD 4 -> OTRQ_REQ_STA_CD), ORDER BY OTRQ_OUT_REQ_DT DESC,
    --         OTRQ_OUT_REQ_NBR DESC. The port filter of the caller's follow-up SELECT (BA_OUT_REQS.PORT_CD) is applied
    --         here; the importer filter only when the importer item has a value. D = R = OUT_REQ_NBR (version 022; the
    --         number repeats: the Popup LOV has no manual entry, the chosen row gives its date); columns OUT_REQ_NBR / OUT_REQ_DT = :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT (outputs).
    FUNCTION LOV_BA_OUT_REQS (P_PORT_ITEM     IN VARCHAR2,
                              P_IMPORTER_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS3140 PU CALL_OUT_ITEMS_LOV -> LOV form LOV_BA_OUT_ITEMS (TODO: MISSING SOURCE - built from
    --         LOV_BA_OUT_ITEMS_LOA: BA_OUT_ITEMS WHERE PORT_CD / OUT_REQ_NBR / OUT_REQ_DT = NVL(parameter, column),
    --         ORDER BY OUT_ITEM_SEQ; CGFK BA_STRG_REQ_ITEMS.GDS_DESC). The request date item holds the Hijri text.
    --         R = OUT_ITEM_SEQ.
    FUNCTION LOV_BA_OUT_ITEMS (P_PORT_ITEM    IN VARCHAR2,
                               P_REQ_NBR_ITEM IN VARCHAR2,
                               P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS3141 PU CALL_REP_LOV (generic LOV form CALL_GENERAL_LOV on REPS: 'where port_cd = '||:PORT_CD when the
    --         port is entered, else every row; ORDER BY rep_nbr; columns REP_NBR رقم المفوض, REP_NAME اسم المفوض).
    --         R = REP_NBR.
    FUNCTION LOV_REPS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS4120 BA_OWNERSHIPS.BUS_ID_TYPE_CD.KEY-LISTVAL -> LOV form LOV_BUS_ID (BUS_ID_TYPES WHERE
    --         BUS_ID_TYPE_STATUS = NVL(:PARAMETER.STATUS, BUS_ID_TYPE_STATUS); SPSS4120 passes STATUS 1). R = BUS_ID_TYPE_CD.
    FUNCTION LOV_BUS_ID_TYPES
       RETURN VARCHAR2;

    -- Source: SPSS4120 BA_OWNERSHIPS.BLUID_CD.KEY-LISTVAL -> LOV form LOV_BA_BUILDING (BA_BUILDINGS WHERE PORT_CD =
    --         NVL(:PARAMETER.P_PORT_CD, PORT_CD); columns BLDG_CD رقم المبنى, BLDG_NAME اسم المبنى). R = BLDG_CD.
    FUNCTION LOV_BA_BUILDING (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS4120 BA_OWNERSHIPS.WHSE_CD2.KEY-LISTVAL -> LOV form LOV_BA_WHOUSE (BA_WAREHOUSES WHERE PORT_CD =
    --         NVL(:PARAMETER.P_PORT_CD, PORT_CD) AND BLDG_CD = NVL(:PARAMETER.P_BLDG_CD, BLDG_CD); columns WHSE_CD,
    --         WHSE_NBR, WHSE_NAME). Every warehouse of the port while the building item is empty. R = WHSE_CD.
    FUNCTION LOV_BA_WHOUSE (P_PORT_ITEM     IN VARCHAR2,
                            P_BUILDING_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BONDED AREA STORAGE REQUEST CONTAINERS (SPSS4130, version 016)
    -- =========================================================================
    -- Source: SPSS4130 BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ (Designer LOV CGFK$BA_STRG_REQ_ITEMS_STRD_CN, record group
    --         BA_STRG_CNTNRS: STRD_CNTNR_SEQ الحـاوية بالتخزين, CNTNR_MRK) restricted to the containers of the open
    --         request (the FK SRI_BSC_FK joins on PORT_CD / STRG_REQ_NBR / STRG_REQ_DT). The request date item holds the
    --         Hijri text (FORMS_APX.HIJRI_TEXT). R = STRD_CNTNR_SEQ.
    FUNCTION LOV_BA_STRG_CNTNRS (P_PORT_ITEM    IN VARCHAR2,
                                 P_REQ_NBR_ITEM IN VARCHAR2,
                                 P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- SEA MANIFEST KEYS (SPSS3120, version 017)
    -- =========================================================================
    -- Source: SPSS3120 PU CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (P_PORT_CD, P_MFST_TYPE; ORDER BY MFST_DT DESC,
    --         MFST_NBR DESC): the manifests of the port and type. D = R = MFST_NBR (version 021; the number repeats:
    --         the Popup LOV has no manual entry, the chosen row gives its own outputs; SPSS3120 / SPSS3130). Columns
    --         MFST_NBR / MFST_DT / VSSL_ARBC_NAME =
    --         the :GLOBAL.MFST_NBR / MFST_DT / vessel of COPY_SELECTED_VALUES (Additional Outputs).
    FUNCTION LOV_MANIFEST_NUMBERS (P_PORT_ITEM      IN VARCHAR2,
                                   P_MFST_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8140 LOV_MFST_OWNER -> LOV form LOV_BL_OWNERS (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT): the
    --         owners BL_OWNERS of one manifest; the manifest date item holds the Hijri text. R = D = OWNER_NBR,
    --         OWNER_NAME = :GLOBAL.OWNER_NAME (Additional Output). Version 035.
    FUNCTION LOV_MANIFEST_OWNERS (P_PORT_ITEM      IN VARCHAR2,
                                  P_MFST_TYPE_ITEM IN VARCHAR2,
                                  P_MFST_NBR_ITEM  IN VARCHAR2,
                                  P_MFST_DT_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS9203 CNTNR_SEQ KEY-LISTVAL -> LOV form LOV_VSSL_CNTNRS (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT):
    --         the containers VSSL_CNTNRS of one manifest; the manifest date item holds the Hijri text. R = D =
    --         CNTNR_SEQ, CNTNR_MRK = :GLOBAL.CNTNR_MRK (Additional Output). Version 059.
    FUNCTION LOV_MANIFEST_CNTNRS (P_PORT_ITEM      IN VARCHAR2,
                                  P_MFST_TYPE_ITEM IN VARCHAR2,
                                  P_MFST_NBR_ITEM  IN VARCHAR2,
                                  P_MFST_DT_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8170 TXT_FRGN_NBR KEY-LISTVAL -> LOV form LOV_SEA_FRGN_PORTS (P_CTRY_CD = the country item,
    --         P_PORT_TYPE_CD = 1 sea port; P_STATUS not sent: every status; ORDER BY PORT_ENG_NAME). R = D = PORT_CD,
    --         PORT_ENG_NAME = :GLOBAL.FPORT_ENG_NAME (Additional Output). Version 036.
    FUNCTION LOV_SEA_FOREIGN_PORTS (P_COUNTRY_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8180 P_MFST_NBR KEY-LISTVAL -> LOV form LOV_VSSL_MFSTS (P_MFST_TYPE only; the report SPSS8180.rdf
    --         keeps the BLs with VB.DLVRY_PORT_CD = the port, so the list shows the manifests of the type with at least
    --         one BL delivered to the port item, whatever the manifest port). R = D = MFST_NBR, MFST_DT Hijri text
    --         (Additional Output). The port item is hidden (not rendered) outside head office, so an empty port
    --         falls back to P_DEFAULT_PORT_ITEM (the user port P_CURR_PORT_CD). Version 037.
    FUNCTION LOV_DELIVERY_PORT_MANIFESTS (P_PORT_ITEM         IN VARCHAR2,
                                          P_MFST_TYPE_ITEM    IN VARCHAR2,
                                          P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2;


    -- Source: SPSS3120 PU CALL_MFST_BLS_LOV -> LOV form LOV_VSSL_BLS (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT;
    --         the other parameters are not sent: SHPG_AGNT_NBR / BL_STA_CD not null; ORDER BY BL_SEQ). The manifest date
    --         item holds the Hijri text. R = BL_SEQ.
    --         Version 031 (SPSS6510): optional P_AGENT_ITEM = SHPG_AGNT_NBR = NVL(:item, SHPG_AGNT_NBR); column
    --         BL_SHPMT_GNRL_DESC.
    FUNCTION LOV_MANIFEST_BLS (P_PORT_ITEM      IN VARCHAR2,
                               P_MFST_TYPE_ITEM IN VARCHAR2,
                               P_MFST_NBR_ITEM  IN VARCHAR2,
                               P_MFST_DT_ITEM   IN VARCHAR2,
                               P_AGENT_ITEM     IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: SPSS3120 PU CALL_BL_ITEMS_LOV / SPSS2410 ITEM_SEQ.KEY-LISTVAL -> LOV form LOV_VSSL_BL_ITEMS (the BL keys;
    --         ORDER BY BL_SEQ, ITEM_SEQ). R = ITEM_SEQ. P_STORED_ONLY 'Y' (default, SPSS3120) = STRG_LOC_CD not null
    --         (first query of the LOV form, static WHERE); 'N' (SPSS2410, version 019) = every item of the BL.
    FUNCTION LOV_MANIFEST_BL_ITEMS (P_PORT_ITEM      IN VARCHAR2,
                                    P_MFST_TYPE_ITEM IN VARCHAR2,
                                    P_MFST_NBR_ITEM  IN VARCHAR2,
                                    P_MFST_DT_ITEM   IN VARCHAR2,
                                    P_BL_SEQ_ITEM    IN VARCHAR2,
                                    P_STORED_ONLY    IN VARCHAR2 DEFAULT 'Y')
       RETURN VARCHAR2;

    -- =========================================================================
    -- BONDED AREA STORAGE REQUEST LISTS (SPSS4140, version 024)
    -- =========================================================================
    -- Source: SPSS4140 BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL -> LOV form LOV_VSSL_BLS (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR,
    --         P_MFST_DT, P_STRG_LOC_CD := 3 when BA_STRG_REQS.STRG_DIRECTION_CD = 4 else 1; ORDER BY BL_SEQ). The LOV
    --         form keeps STRG_LOC_CD IN (3, 5) for 3 and IN (1, 2) for 1, SHPG_AGNT_NBR / BL_STA_CD not null (NVL of an
    --         empty parameter). The manifest date item holds the Hijri text. R = BL_SEQ; BL_NBR / BL_TOT_ITEMS /
    --         BL_TOT_KG_WGT = the :GLOBAL values of the LOV form (Additional Outputs).
    FUNCTION LOV_STORAGE_REQUEST_BLS (P_PORT_ITEM      IN VARCHAR2,
                                      P_MFST_TYPE_ITEM IN VARCHAR2,
                                      P_MFST_NBR_ITEM  IN VARCHAR2,
                                      P_MFST_DT_ITEM   IN VARCHAR2,
                                      P_DIRECTION_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS4140 PU SHOW_BA_CNTNR_LOV / SHOW_NEW_CNTNR_LOV -> LOV form LOV_BA_STRG_CNTNRS (P_PORT_CD, P_REQ_NBR,
    --         P_REQ_DT, P_CNTNR_STA 3: the alternate containers added to the request). The request date item holds the
    --         Hijri text. R = STRD_CNTNR_SEQ.
    FUNCTION LOV_BA_ALTERNATE_CNTNRS (P_PORT_ITEM    IN VARCHAR2,
                                      P_REQ_NBR_ITEM IN VARCHAR2,
                                      P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BONDED AREA REPACKAGING REQUEST LISTS (SPSS4200, version 026)
    -- =========================================================================
    -- Source: SPSS4200 BA_REPKG_REQS.STRG_REQ_NBR.KEY-LISTVAL / STRG_LOV_BUT -> LOV form LOV_BA_STRG_REQS (P_PORT_CD,
    --         P_REQ_STA_CD := 4; WHERE NVL of each parameter; ORDER BY STRG_REQ_DT DESC, STRG_REQ_NBR DESC).
    --         R = STRG_REQ_NBR; STRG_REQ_DT (Hijri text), OWNER_NAME, GOODS_ORIGIN, STRG_DIRECTION (CG_REF_CODES
    --         meanings) = the :GLOBAL values of the LOV form (Additional Outputs). P_REQ_STA_CD NULL = every status.
    FUNCTION LOV_BA_STRG_REQS (P_PORT_ITEM  IN VARCHAR2,
                               P_REQ_STA_CD IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: SPSS4200 BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.KEY-LISTVAL / STRD_ITEM_LOV -> LOV form LOV_BA_STRG_ITEMS
    --         (P_PORT_CD, P_REQ_NBR, P_REQ_DT; ORDER BY STRD_ITEM_SEQ). The request date item holds the Hijri text.
    --         R = STRD_ITEM_SEQ; columns of the LOV form: GDS_DESC, container mark / type (BA_STRG_CNTNRS,
    --         CNTNR_TYPES), ITEM_MARK, PKGS_WGT_BALC, PKGS_QTY_BALC.
    FUNCTION LOV_BA_STRG_ITEMS (P_PORT_ITEM    IN VARCHAR2,
                                P_REQ_NBR_ITEM IN VARCHAR2,
                                P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BONDED AREA OUT REQUEST LISTS (SPSS4300, version 027)
    -- =========================================================================
    -- Source: SPSS4300 relation CGFK$OTI_RRI_FK (BA_OUT_ITEMS detail of BA_RPKG_RSLTD_ITEMS) + the block WHERE of
    --         BA_RPKG_RSLTD_ITEMS (the storage item is attached to a repackaging request of REQ_STA_CD NULL or 4;
    --         ORDER BY RSLTD_ITEM_SEQ): the results an out item of a repackaged storage item is taken from. The
    --         request date item holds the Hijri text. R = RSLTD_ITEM_SEQ; columns RSLTD_ITEM_DESC, PKG_TYPE_DESC,
    --         RSLTD_QTY_BALC, RSLTD_WGT_BALC.
    -- Used by: SPSS4300_REPACKAGED_RESULTS (grid column RSLTD_ITEM_SEQ of BA_OUT_ITEMS).
    FUNCTION LOV_REPACKAGED_RESULTS (P_PORT_ITEM      IN VARCHAR2,
                                     P_REQ_NBR_ITEM   IN VARCHAR2,
                                     P_REQ_DT_ITEM    IN VARCHAR2,
                                     P_ITEM_SEQ_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS6100 PU CALL_ACTN_TYPES_LOV -> LOV form LOV_SEA_ACTN_TYPES (P_STATUS 1, P_BL_DOMAIN; block WHERE)
    FUNCTION LOV_SEA_ACTION_TYPES (P_BL_DOMAIN_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS6100 PU CALL_RPT_TYPES_LOV -> LOV form LOV_SEA_RPT_TYPES (P_STATUS 1, P_BL_DOMAIN; block WHERE)
    FUNCTION LOV_SEA_REPORT_TYPES (P_BL_DOMAIN_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS6200 PU CALL_VYG_LOV -> LOV form LOV_SEA_TRNFR_VYGS (P_SRC_PORT, P_DEST_PORT; SHPMTS_TRNFR_LETRS)
    FUNCTION LOV_SEA_TRANSFER_VOYAGES (P_SOURCE_PORT_ITEM IN VARCHAR2,
                                       P_DEST_PORT_ITEM   IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: SPSS8424 VYG_MFST_NBR KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_SEA_TRNFR_MFSTS (P_SRCE_PORT_CD,
    --         P_VYG_NBR, P_VYG_DT; block TRNFR_MFSTS WHERE, ORDER BY VYG_MFST_NBR, VYG_MFST_DT) (version 050).
    --         R = D = VYG_MFST_NBR; VYG_MFST_DT / VSSL_MFST_NBR / VSSL_MFST_DT (Hijri text) = Additional Outputs.
    FUNCTION LOV_SEA_TRANSFER_MANIFESTS (P_SOURCE_PORT_ITEM IN VARCHAR2,
                                         P_VYG_NBR_ITEM     IN VARCHAR2,
                                         P_VYG_DT_ITEM      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS7503 XRAY_CUSTOMS_STATIONS.XRAY_BUILDING_HOST LOV CGFK$XRAY_CUSTOMS_STATIONS_XRA (XRAY_SYSTEMS_INFO)
    FUNCTION LOV_XRAY_BUILDING_HOSTS
       RETURN VARCHAR2;

    -- Source: LOV form LOV_XRAY_CNTNRS (block XRAY_CNTNRS_INSPCTS, PU GET_DATA, ORDER BY ENTRY_DATE_TIME DESC), called by
    --         SPSS7505 PU CALL_LOV_XRAY_CNTNR (P_DCLTN_MODE, P_DCLTN_ISN; the mark P_CNTNR_MRK = the Popup LOV search).
    --         R = ROWID of VSSL_CNTNRS, D = CNTNR_MRK.
    FUNCTION LOV_XRAY_CNTNRS (P_DCLTN_MODE_ITEM IN VARCHAR2,
                              P_DCLTN_ISN_ITEM  IN VARCHAR2)
       RETURN VARCHAR2;

    -- SPSS7501 (version 046): LOV form LOV_CNTNRS_INSP
    FUNCTION LOV_CNTNRS_INSP (P_PORT_ITEM      IN VARCHAR2,
                              P_DCLTN_ISN_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- SPSS7501 (version 047): LOV forms LOV_XRAY_CNTNRS (station call), LOV_CNTNR_DATA_CMPLT, LOV_CNTNR_TRNST_DATA
    FUNCTION LOV_XRAY_STATION_CNTNRS (P_WS_ITEM     IN VARCHAR2,
                                      P_STATUS_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION LOV_CNTNR_DATA_CMPLT (P_FROM_DATE_ITEM IN VARCHAR2,
                                   P_TO_DATE_ITEM   IN VARCHAR2,
                                   P_WS_ITEM        IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION LOV_CNTNR_TRNST_DATA (P_PORT_ITEM      IN VARCHAR2,
                                   P_FROM_DATE_ITEM IN VARCHAR2,
                                   P_TO_DATE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- SPSS7501 (version 061): LOV form LOV_CNTNR_BZMS_DATA (function DSP_CNTNR_DATA_CMPLT_BZMS)
    FUNCTION LOV_CNTNR_BZMS_DATA (P_FROM_DATE_ITEM IN VARCHAR2,
                                  P_TO_DATE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOV form LOV_MANUAL_INSP_RSN (block MANUAL_INSPCT_RESONS WHERE STATUS = 1 ORDER BY ORDER_BY_COL), called by
    --         SPSS7507 CNTNR_INSPECT_RSNS.RESON_CD.KEY-LISTVAL (:GLOBAL.REASON_CD / REASON_DESC). R = D = RESON_CD.
    FUNCTION MANUAL_INSPECTION_REASONS
       RETURN VARCHAR2;

    -- Source: LOV form LOV_MANUAL_SUB_RSN (WHEN-NEW-BLOCK-INSTANCE: RESON_CD = :PARAMETER.P_RESON_CD AND STATUS = 1,
    --         ORDER BY ORDER_BY_COL), called by SPSS7507 SUB_RESON_LOV_BTN. P_REASON_ITEM = the item / grid column of
    --         the reason. R = D = SUB_RESON_CD.
    FUNCTION MANUAL_INSPECTION_SUB_REASONS (P_REASON_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8193 PU CHECK_LIST_VAL (D_DCLTN_NBR KEY-LISTVAL / LOV_DECLT_NBR) -> LOV form LOV_BRKR_DCLTNS (PORT_CD,
    --         DCLTN_TYPE_CD; DCLTN_NBR = the Popup LOV search; P_SELECT / P_LIC_TYPE / DCLTN_STA_CD not sent, so the
    --         WHERE is (NVL(DEC_DHL, 0) = 1 OR DCLTN_STA_CD = DCLTN_STA_CD); ORDER BY DCLTN_DT DESC, DCLTN_NBR DESC).
    --         R = D = DCLTN_NBR (the number repeats: no manual entry), columns DCLTN_ISN / DCLTN_DT Hijri text =
    --         :GLOBAL.DCLTN_ISN / DCLTN_DT (Additional Outputs), TYPE_NAME, DCLTN_STA_DESC, importer / exporter name (POST-QUERY of the LOV form:
    --         IMPR_NBR for an import declaration (types 1, 2), AGENT_NBR otherwise). Version 038, DCLTN_ISN column since 044.
    FUNCTION LOV_BROKER_DECLARATIONS (P_PORT_ITEM       IN VARCHAR2,
                                      P_DCLTN_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: SPSS8195 PU CALL_SHIP_LOV (VSSL_ARBC_NAME / IMO KEY-LISTVAL, B_VSL_NAME / B_IMO) -> LOV form
    --         LOV_SHIPS_ALL_PORTS (P_STD_NAME or P_IMO = the Popup LOV search; every port). One row per distinct
    --         vessel name + IMO + nationality of SHIPS_CD. R = D = VSSL_ARBC_NAME (a typed part of a name is allowed:
    --         manual entry), IMO_CD, NTLY_CTRY_CD, CRTY_ARBC_NAME (= :GLOBAL.NTLY_CTRY_CD, Additional Outputs). Version 039.
    FUNCTION LOV_SHIP_NAMES_ALL_PORTS
       RETURN VARCHAR2;

    -- Source: SPSS8195 IMO.KEY-LISTVAL / B_IMO -> CALL_SHIP_LOV (LOV form LOV_SHIPS_ALL_PORTS with P_IMO).
    --         R = D = IMO_CD, VSSL_ARBC_NAME, NTLY_CTRY_CD, CRTY_ARBC_NAME (Additional Outputs). Version 039.
    FUNCTION LOV_SHIP_IMO_ALL_PORTS
       RETURN VARCHAR2;

    -- Source: SPSS8200 SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR KEY-LISTVAL / VSSL_MFST_LOV_BUT -> PU CALL_VSSL_MFSTS_LOV (LOV form
    --         LOV_VSSL_MFSTS: P_PORT_CD = voyage source port, P_MFST_TYPE 1, ORDER BY MFST_DT DESC, MFST_NBR DESC).
    --         R = D = MFST_NBR (repeats by date: no manual entry), MFST_DT (Hijri text), SHIP_CD, VSSL_ARBC_NAME, VYG_NBR,
    --         SHPG_AGNT_NBR, AGNT_ARBC_NAME, ARRVL_DT, UNLD_DT (Hijri text) = Additional Outputs. Version 040.
    FUNCTION LOV_TRANSFER_VSSL_MFSTS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8250 DO_NBR.KEY-LISTVAL / ITEM461 -> LOV form LOV_SEA_DLVY_ORDERS (PRE-FORM DEFAULT_WHERE:
    --         PORT_CD = P_PORT_CD (the port item, else the user port) AND SHPG_AGNT_NBR = P_SHPG_AGNT; ORDER BY
    --         DO_ISS_DT DESC, DO_NBR DESC). R = D = DO_NBR (repeats by date: no manual entry), DO_ISS_DT (Hijri text,
    --         :GLOBAL.DO_ISS_DT = Additional Output), OWNER_NAME, SHPG_AGNT_NBR, AGNT_ARBC_NAME. Version 042.
    FUNCTION LOV_SEA_DELIVERY_ORDERS (P_PORT_ITEM         IN VARCHAR2,
                                      P_DEFAULT_PORT_ITEM IN VARCHAR2,
                                      P_AGENT_ITEM        IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8311 CHPT_CODE.KEY-LISTVAL / CHPT_CODE2 -> PU CALL_CHPT_LOV (LOV form LOV_TARRIF_CHAPTER).
    --         R = D = CHPT_CODE, CHPT_ARBC_DESC (:GLOBAL.CHPT_ARBC_DESC = Additional Output). Version 043.
    FUNCTION LOV_TARIFF_CHAPTERS
       RETURN VARCHAR2;

    -- Source: SPSS8311 HRMNZD_CODE.KEY-LISTVAL / SECT_LOV -> LOV form LOV_HARM_TARIFF with P_CHPT_CODE = :CHPT_CODE
    --         (tariff items of the chapter; every item when the chapter is empty, as WHEN-VALIDATE-ITEM NVL).
    --         R = D = HRMNZD_CODE, ITEM_ARBC_DESC (Additional Output), CHPT_CODE. Version 043.
    FUNCTION LOV_CHAPTER_HARMONIZED_TARIFF (P_CHAPTER_ITEM IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: SPSS8801 P_DCLTN_STA_CD.KEY-LISTVAL / LOV_DCLTN_STA_CD -> LOV form LOV_DCLTN_STATUS with DCLTN_TYPE
    --         (literal, '1' import) and no STATUS (block DCLTN_STATUS WHERE, ORDER BY DCLTN_TYPE_CD, DCLTN_STA_CD)
    --         (version 051). R = D = DCLTN_STA_CD, DCLTN_STA_DESC (:GLOBAL.DCLTN_STA_DESC = Additional Output).
    FUNCTION LOV_DECLARATION_STATUSES (P_DECLARATION_TYPE IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8801 P_GRP_ID.KEY-LISTVAL / P_GRP_LOV -> LOV form LOV_GROUP_ID (block DCLTN_GRP WHERE: role
    --         DCLN_R69 sees every group; otherwise GRP_STATUS / GRP_LEVEL / PORT_CD NVL (not passed = all) and the
    --         user is manager / deputy of the group or of one of its shifts (P_USR_TYPE 1 / 2), every group for
    --         P_USR_TYPE 0) (version 051). P_USER_ITEM = the SC_USERS user id item, P_USER_TYPE_ITEM = the user
    --         type item. R = D = GRP_ID, GRP_NAME (:GLOBAL.GRP_NAME = Additional Output).
    FUNCTION LOV_DECLARATION_GROUPS (P_USER_ITEM      IN VARCHAR2,
                                     P_USER_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8805 PU GROUPS1 (record group GROUP_TYPE3 = SELECT GRP_NAME, TO_CHAR(GRP_ID) FROM DCLTN_GRPS
    --         WHERE PORT_CD = :PORT, populates the list P_GROUP_ID) (version 052). P_PORT_ITEM = the port item.
    --         D = GRP_NAME, R = GRP_ID (text, never TO_NUMBER).
    FUNCTION LOV_PORT_DECLARATION_GROUPS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 SEA_DLVY_ORDERS.DSCHRG_AREA_CD.KEY-LISTVAL -> LOV form LOV_PRT_CNT_DSC_AREA (P_PORT_CNTRCTR_CD:
    --         the discharge areas of the contractor, PORT_CNTRCTR_DSCHRG_AREAS + DISCHARGE_AREAS, status 1) (version 060).
    --         P_PORT_ITEM = the port item, P_CONTRACTOR_ITEM = the contractor item. D = R = DSCHRG_AREA_CD (text),
    --         DSCHRG_AREA_ANAME (Additional Output).
    FUNCTION LOV_CONTRACTOR_DISCHARGE_AREAS (P_PORT_ITEM       IN VARCHAR2,
                                             P_CONTRACTOR_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8951 P_LIC_NBR.KEY-LISTVAL / BRKR_B -> LOV form LOV_BRKR (no importer: PORT_CD, LIC_TYPE, LIC_NBR;
    --         BRKR_MSTR of the port or 99) or LOV_BRKR_IMPR (importer chosen: BRKIMPS of the port / importer / licence)
    --         (version 053). P_PORT_ITEM = the port item, P_DEFAULT_PORT_ITEM = used when it is empty,
    --         P_LIC_TYPE_ITEM = licence type item, P_IMPR_ITEM = importer item (optional filter).
    --         R = D = LIC_NBR (text), BRKR_NAME (Additional Output), LIC_TYPE.
    FUNCTION LOV_BROKERS (P_PORT_ITEM         IN VARCHAR2,
                          P_DEFAULT_PORT_ITEM IN VARCHAR2,
                          P_LIC_TYPE_ITEM     IN VARCHAR2,
                          P_IMPR_ITEM         IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: SPSS8951 P_IMPR_NBR.KEY-LISTVAL / IMPR_NBR_B -> LOV form LOV_IMPR (no licence: importers of the port)
    --         or LOV_BRKR_IMPR (licence type + number chosen: the importers of the broker in BRKIMPS) (version 053).
    --         R = D = IMPR_NBR (text), ARBC_IMPR_NAME (Additional Output).
    FUNCTION LOV_BROKER_IMPORTERS (P_PORT_ITEM         IN VARCHAR2,
                                   P_DEFAULT_PORT_ITEM IN VARCHAR2,
                                   P_LIC_TYPE_ITEM     IN VARCHAR2,
                                   P_LIC_NBR_ITEM      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8952 DCLTN_NBR.KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL -> LOV form LOV_DCLTN (PORT_CD =
    --         :PARAMETER.P_CURR_PORT_CD, ONLY_IMP_OR_EXP = :DCLTN_TYPE; 1 = DCLTN_TYPE_CD IN (1, 2), 2 = IN (3, 4, 5, 6))
    --         (version 054). P_PORT_ITEM = the port item (empty = every port), P_DIRECTION_ITEM = 1 import / 2 export.
    --         R = D = DCLTN_NBR (text), DCLTN_ISN / DCLTN_DT (Hijri text) = Additional Outputs, TYPE_NAME,
    --         DCLTN_STA_DESC, IMPR_NAME. ORDER BY DCLTN_DT DESC, DCLTN_NBR DESC as the LOV form.
    FUNCTION LOV_DIRECTION_DECLARATIONS (P_PORT_ITEM      IN VARCHAR2,
                                         P_DIRECTION_ITEM IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS8953 P_USER_ID.KEY-LISTVAL / P_USER_LOV -> LOV form LOV_INSPECTORS (block INSPTR_GRPS WHERE PORT_CD /
    --         GRP_ID NVL (not passed = all), REC_STATUS = :P_REC_STATUS (1); USR_ANAME by SC_USERS USER_ID)
    --         (version 055). R = D = USER_ID, USR_ANAME (:GLOBAL.USR_ANAME = Additional Output). One row per user
    --         (a user may be in several groups / ports).
    FUNCTION LOV_INSPECTORS
       RETURN VARCHAR2;

    -- Source: SPSS8957 PU DCLTN_STA (record group DCLN_STA populating the List Item P_DCLTN_STA: SELECT DISTINCT
    --         DCLTN_STA_DESC, TO_CHAR(DCLTN_STA_CD) FROM DCLTN_STATUS WHERE DCLTN_TYPE_CD = 1 ORDER BY DCLTN_STA_DESC)
    --         (version 056). Select List: D = DCLTN_STA_DESC, R = DCLTN_STA_CD.
    --         version 058: P_STATUS_CODES optional comma list of status codes (SPSS8965: '3,7,15,17'), NULL = all.
    FUNCTION LOV_DECLARATION_STATUS_NAMES (P_DECLARATION_TYPE IN VARCHAR2,
                                           P_STATUS_CODES     IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;
END LOV_APX;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.LOV_APX
AS
    -- Version 018: the list query of a Popup LOV is wrapped by APEX (search filter, rows of one page, display value
    -- of the current value) and runs again on each search and each page of rows. FIRST_ROWS asks the optimizer for the
    -- plan that returns the first page quickly (Forms showed the first rows of the record group at once).
    c_lov_select CONSTANT VARCHAR2 (40) := 'SELECT /*+ FIRST_ROWS(25) */ ';

    -- =========================================================================
    -- HELPERS
    -- =========================================================================
    -- ':<ITEM>' - a bind variable for an APEX page or application item; raises ORA-44003 for anything that is
    -- not a simple name.
    FUNCTION BIND_VARIABLE (P_ITEM_NAME IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN ':' || DBMS_ASSERT.SIMPLE_SQL_NAME (UPPER (TRIM (P_ITEM_NAME)));
    END BIND_VARIABLE;

    -- Version 018: a date column shown as Hijri text in pure SQL. FORMS_APX.HIJRI_TEXT in the select list was one
    -- PL/SQL call per row, each reading the application setting HIJRI_DATE_FORMAT; the uncorrelated scalar
    -- subquery reads the format once per query. Same text as FORMS_APX.HIJRI_TEXT.
    FUNCTION HIJRI_TEXT_SQL (P_COLUMN IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    'TO_CHAR(' || DBMS_ASSERT.QUALIFIED_SQL_NAME (P_COLUMN)
              || ', (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual))';
    END HIJRI_TEXT_SQL;

    -- Version 018: the Hijri text of an item as a date, converted once per query (scalar subquery) and not once per
    -- row; a text not in the format still raises the FORMS_APX.HIJRI_TEXT_TO_DATE message.
    FUNCTION HIJRI_DATE_SQL (P_ITEM_NAME IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN '(SELECT FORMS_APX.HIJRI_TEXT_TO_DATE(' || BIND_VARIABLE (P_ITEM_NAME) || ') FROM dual)';
    END HIJRI_DATE_SQL;

    -- =========================================================================
    -- CODE TABLES (CG_REF_CODES)
    -- =========================================================================
    FUNCTION REFERENCE_CODES (P_DOMAIN         IN VARCHAR2,
                              P_EXCLUDED_VALUE IN VARCHAR2 DEFAULT NULL,
                              P_VALUES_ITEM    IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'rv_meaning d, rv_low_value r FROM cg_ref_codes'
              || ' WHERE rv_domain = ' || DBMS_ASSERT.ENQUOTE_LITERAL (P_DOMAIN)
              || CASE
                    WHEN P_EXCLUDED_VALUE IS NOT NULL
                    THEN ' AND rv_low_value != ' || DBMS_ASSERT.ENQUOTE_LITERAL (P_EXCLUDED_VALUE)
                 END
              || CASE                                -- 049: only the low values listed in the item (',' separated)
                    WHEN P_VALUES_ITEM IS NOT NULL
                    THEN ' AND INSTR('','' || ' || BIND_VARIABLE (P_VALUES_ITEM) || ' || '','', '','' || rv_low_value || '','') > 0'
                 END
              || ' ORDER BY 2';
    END REFERENCE_CODES;

    -- =========================================================================
    -- PORTS (SD_PORTS)
    -- =========================================================================
    FUNCTION LOV_SD_PORTS (P_PORT_TYPE_ITEM IN VARCHAR2 DEFAULT 'P_PORT_TYPE')
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'port_cd d, port_cd r, port_name FROM sd_ports'
              || ' WHERE port_status = 1'
              || ' AND port_type = NVL(' || BIND_VARIABLE (P_PORT_TYPE_ITEM) || ', port_type)'
              || ' ORDER BY port_cd';
    END LOV_SD_PORTS;

    FUNCTION LOV_SD_PORTS_TYPES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'sd_ports.port_cd d, sd_ports.port_cd r, cg_ref_codes.rv_meaning, sd_ports.port_name'
              || ' FROM cg_ref_codes, sd_ports'
              || ' WHERE cg_ref_codes.rv_low_value = sd_ports.port_type'
              || ' AND cg_ref_codes.rv_domain = ''PORT_TYPE_CD'''
              || ' ORDER BY sd_ports.port_cd';
    END LOV_SD_PORTS_TYPES;

    FUNCTION LOV_SD_PORT_NAMES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'port_name d, port_cd r FROM sd_ports'
              || ' ORDER BY port_cd';
    END LOV_SD_PORT_NAMES;

    -- =========================================================================
    -- COUNTRIES AND CITIES
    -- =========================================================================
    FUNCTION LOV_COUNTRIES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ctry_cd d, ctry_cd r, crty_arbc_name FROM countries'
              || ' WHERE ctry_status = 1 AND ctry_cd NOT IN (-1)'
              || ' ORDER BY ctry_cd';
    END LOV_COUNTRIES;

    FUNCTION GULF_COUNTRIES (P_IMPORTER_TYPE_ITEM      IN VARCHAR2,
                             P_BUSINESS_ID_TYPE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
       V_IMPORTER_TYPE      VARCHAR2 (40) := BIND_VARIABLE (P_IMPORTER_TYPE_ITEM);
       V_BUSINESS_ID_TYPE   VARCHAR2 (40) := BIND_VARIABLE (P_BUSINESS_ID_TYPE_ITEM);
    BEGIN
       RETURN    c_lov_select || 'ctry_cd d, ctry_cd r, crty_arbc_name FROM countries'
              || ' WHERE (' || V_IMPORTER_TYPE || ' = 4 AND ' || V_BUSINESS_ID_TYPE || ' = 16'
              ||        ' AND ctry_cd IN (113, 116, 117, 119, 120, 100))'
              || ' OR (NOT (NVL(' || V_IMPORTER_TYPE || ', 0) = 4 AND NVL(' || V_BUSINESS_ID_TYPE || ', 0) = 16)'
              ||        ' AND ctry_status = 1)'
              || ' ORDER BY ctry_cd';
    END GULF_COUNTRIES;

    FUNCTION CITIES (P_COUNTRY_ITEM         IN VARCHAR2,
                     P_WITH_MINISTRY_CODE   IN BOOLEAN DEFAULT FALSE)
       RETURN VARCHAR2
    IS
       V_MINISTRY_CODE   VARCHAR2 (20);
    BEGIN
       IF P_WITH_MINISTRY_CODE
       THEN
          V_MINISTRY_CODE := ', mins_comm_cd';
       END IF;

       RETURN    c_lov_select || 'city_cd d, city_cd r, city_arb_name' || V_MINISTRY_CODE || ' FROM cities'
              || ' WHERE city_status = 1'
              || ' AND ctry_cd = NVL(' || BIND_VARIABLE (P_COUNTRY_ITEM) || ', ctry_cd)'
              || ' ORDER BY ctry_cd, city_cd';
    END CITIES;

    FUNCTION LOV_CITIES_IMP_ID (P_COUNTRY_ITEM            IN VARCHAR2,
                                    P_IMPORTER_TYPE_ITEM      IN VARCHAR2,
                                    P_BUSINESS_ID_TYPE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'city_cd d, city_cd r, city_arb_name, mins_comm_cd FROM cities'
              || ' WHERE city_status = 1'
              || ' AND ctry_cd = NVL(CASE WHEN ' || BIND_VARIABLE (P_IMPORTER_TYPE_ITEM) || ' = 3'
              ||                    ' AND ' || BIND_VARIABLE (P_BUSINESS_ID_TYPE_ITEM) || ' = 2 THEN 100'
              ||                    ' ELSE TO_NUMBER(' || BIND_VARIABLE (P_COUNTRY_ITEM) || ') END, ctry_cd)'
              || ' ORDER BY ctry_cd, city_cd';
    END LOV_CITIES_IMP_ID;

    -- =========================================================================
    -- IMPORTERS
    -- =========================================================================
    FUNCTION LOV_IMPR_TYPE (P_ALL_STATUSES_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'DISTINCT itidt.impr_type_cd d, itidt.impr_type_cd r, it.impr_type_name'
              || ' FROM impr_type_id_types itidt, impr_types it'
              || ' WHERE it.impr_type_cd = itidt.impr_type_cd'
              || ' AND itidt.impr_type_cd > 0'
              || ' AND (' || BIND_VARIABLE (P_ALL_STATUSES_ITEM) || ' = ''1'' OR itidt.status = 1)'
              || ' ORDER BY 2';
    END LOV_IMPR_TYPE;

    FUNCTION BUSINESS_ID_TYPES (P_IMPORTER_TYPE_ITEM   IN VARCHAR2,
                                P_ALL_STATUSES_ITEM    IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bit.bus_id_type_name d, itidt.bus_id_type_cd r'
              || ' FROM impr_type_id_types itidt, bus_id_types bit'
              || ' WHERE bit.bus_id_type_cd = itidt.bus_id_type_cd'
              || ' AND itidt.impr_type_cd = ' || BIND_VARIABLE (P_IMPORTER_TYPE_ITEM)
              || ' AND itidt.impr_type_cd > 0'
              || ' AND (' || BIND_VARIABLE (P_ALL_STATUSES_ITEM) || ' = ''1'' OR itidt.status = 1)'
              || ' ORDER BY itidt.bus_id_type_cd';
    END BUSINESS_ID_TYPES;

    FUNCTION IMPORTERS (P_PORT_ITEM         IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD',
                        P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT NULL,
                        P_IMPR_TYPE_CD      IN NUMBER   DEFAULT NULL,
                        P_BUS_ID_TYPE_CD    IN NUMBER   DEFAULT NULL)
       RETURN VARCHAR2
    IS
       v_port  VARCHAR2 (200) := BIND_VARIABLE (P_PORT_ITEM);
       v_where VARCHAR2 (400);
    BEGIN
       IF P_DEFAULT_PORT_ITEM IS NOT NULL THEN
          v_port := 'NVL(' || v_port || ', ' || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || ')';
       END IF;
       -- numbers only (NUMBER parameters): no text of the caller reaches the SQL
       IF P_IMPR_TYPE_CD IS NOT NULL THEN
          v_where := v_where || ' AND impr_type_cd = ' || TO_CHAR (P_IMPR_TYPE_CD, 'TM9', 'NLS_NUMERIC_CHARACTERS=''.,''');
       END IF;
       IF P_BUS_ID_TYPE_CD IS NOT NULL THEN
          v_where := v_where || ' AND bus_id_type_cd = ' || TO_CHAR (P_BUS_ID_TYPE_CD, 'TM9', 'NLS_NUMERIC_CHARACTERS=''.,''');
       END IF;
       RETURN    c_lov_select || 'impr_nbr d, impr_nbr r, arbc_impr_name, bus_id, bus_id_brnch, impr_tel_nbr'
              || ' FROM importers'
              || ' WHERE port_cd = ' || v_port
              || v_where;
    END IMPORTERS;

    -- =========================================================================
    -- DECLARATIONS
    -- =========================================================================
    FUNCTION LOV_IMPR_DCLTN (P_DCLTN_TYPE_ITEM IN VARCHAR2,
                             P_IMPR_NBR_ITEM   IN VARCHAR2,
                             P_PORT_ITEM       IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2
    IS
       v_type VARCHAR2 (200) := BIND_VARIABLE (P_DCLTN_TYPE_ITEM);
       v_impr VARCHAR2 (200) := BIND_VARIABLE (P_IMPR_NBR_ITEM);
       v_port VARCHAR2 (200) := BIND_VARIABLE (P_PORT_ITEM);
    BEGIN
       RETURN    c_lov_select || 'TO_CHAR(dcltn_nbr) d, TO_CHAR(dcltn_nbr) r,'
              || ' TO_CHAR(dcltn_dt, (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual)) dcltn_dt'
              || ' FROM declarations'
              || ' WHERE ' || v_type || ' = ''1'''
              || ' AND port_cd = ' || v_port
              || ' AND impr_nbr = ' || v_impr
              || ' UNION ALL'
              || ' SELECT TO_CHAR(stats_nbr) d, TO_CHAR(stats_nbr) r,'
              || ' TO_CHAR(stats_dt, (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual)) dcltn_dt'
              || ' FROM stats_dcltns'
              || ' WHERE ' || v_type || ' = ''2'''
              || ' AND port_cd = ' || v_port
              || ' AND impr_expr_nbr = ' || v_impr;
    END LOV_IMPR_DCLTN;

    FUNCTION SINGLE_IMPORTERS (P_RULE_TYPE_ITEM IN VARCHAR2 DEFAULT NULL,
                               P_PORT_ITEM      IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2
    IS
       -- LOV form LOV_IMPORT_HQ_NBR (+ the values HQ_IMPR_NBR.WHEN-VALIDATE-ITEM reads: Additional Outputs)
       c_single CONSTANT VARCHAR2 (400)
          :=    c_lov_select
             || 'si.hq_impr_nbr d, si.hq_impr_nbr r, si.arbc_impr_name, si.bus_id, si.bus_id_brnch,'
             || ' si.bus_id_type_cd, bt.bus_id_type_name'
             || ' FROM single_importers si, bus_id_types bt'
             || ' WHERE bt.bus_id_type_cd (+) = si.bus_id_type_cd';
       -- one importer row per HQ_IMPR_NBR (IMPR1140 read_importer: ROWNUM = 1), never values of two rows
       c_first  CONSTANT VARCHAR2 (60) := ') KEEP (DENSE_RANK FIRST ORDER BY ROWID) ';
    BEGIN
       IF P_RULE_TYPE_ITEM IS NULL THEN
          RETURN c_single;
       END IF;
       RETURN    c_single
              || ' AND NVL(' || BIND_VARIABLE (P_RULE_TYPE_ITEM) || ', 0) <> 12'
              || ' UNION ALL'
              || ' SELECT i.d, i.r, i.arbc_impr_name, i.bus_id, i.bus_id_brnch, i.bus_id_type_cd, bt.bus_id_type_name'
              || ' FROM (SELECT hq_impr_nbr d, hq_impr_nbr r,'
              || ' MIN(arbc_impr_name' || c_first || 'arbc_impr_name,'
              || ' MIN(bus_id' || c_first || 'bus_id,'
              || ' MIN(bus_id_brnch' || c_first || 'bus_id_brnch,'
              || ' MIN(bus_id_type_cd' || c_first || 'bus_id_type_cd'
              || ' FROM importers'
              || ' WHERE ' || BIND_VARIABLE (P_RULE_TYPE_ITEM) || ' = 12'
              || ' AND port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND hq_impr_nbr IS NOT NULL'
              || ' GROUP BY hq_impr_nbr) i, bus_id_types bt'
              || ' WHERE bt.bus_id_type_cd (+) = i.bus_id_type_cd';
    END SINGLE_IMPORTERS;

    -- =========================================================================
    -- TARIFF
    -- =========================================================================
    FUNCTION LOV_HARMONIZED_TARIFF
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'hrmnzd_code d, hrmnzd_code r, item_arbc_desc FROM harmonized_tariff'
              || ' ORDER BY hrmnzd_code';
    END LOV_HARMONIZED_TARIFF;

    -- =========================================================================
    -- SUPPORT LETTERS
    -- =========================================================================
    FUNCTION LOV_SUPP_TITLES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'supp_title_cd d, supp_title_cd r, supp_title_nm FROM supp_titles'
              || ' WHERE title_status = 1'
              || ' ORDER BY supp_title_cd';
    END LOV_SUPP_TITLES;

    -- =========================================================================
    -- USERS (SC_USERS)
    -- =========================================================================
    FUNCTION LOV_USER (P_PORT_ITEM         IN VARCHAR2,
                       P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (200) := BIND_VARIABLE (P_PORT_ITEM);
    BEGIN
       IF P_DEFAULT_PORT_ITEM IS NOT NULL THEN
          v_port := 'NVL(' || v_port || ', ' || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || ')';
       END IF;
       RETURN    c_lov_select || 'user_id d, user_id r, usr_aname FROM sc_users'
              || ' WHERE port_cd = ' || v_port
              || ' ORDER BY user_id';
    END LOV_USER;

    -- =========================================================================
    -- SEA MANIFESTS (SPSS2110)
    -- =========================================================================
    FUNCTION LOV_SHPG_AGNTS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'shpg_agnt_nbr d, shpg_agnt_nbr r, agnt_arbc_name FROM shpg_agnts'
              || ' WHERE agnt_work_type_cd <> 5'
              || ' AND agnt_status_cd <> 3 AND agnt_status_cd = 2'
              || ' ORDER BY shpg_agnt_nbr';
    END LOV_SHPG_AGNTS;

    FUNCTION LOV_SHIPS (P_PORT_ITEM      IN VARCHAR2,
                        P_SHIP_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ship_cd d, ship_cd r, vssl_arbc_name, ntly_ctry_cd, tanker_owner_arbc_name FROM ships'
              || ' WHERE port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', port_cd)'
              || ' AND ship_status = 1'
              || ' AND ship_type_cd = NVL(' || BIND_VARIABLE (P_SHIP_TYPE_ITEM) || ', ship_type_cd)'
              || ' ORDER BY ship_cd DESC';
    END LOV_SHIPS;

    FUNCTION SEA_FOREIGN_PORTS (P_COUNTRY_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'port_cd d, port_cd r, port_eng_name, port_arbc_name, ctry_cd FROM foriegn_ports'
              || ' WHERE ctry_cd = NVL(' || BIND_VARIABLE (P_COUNTRY_ITEM) || ', ctry_cd)'
              || ' AND port_type_cd = 1 AND port_status = 1'
              || ' ORDER BY port_eng_name';
    END SEA_FOREIGN_PORTS;

    FUNCTION LOV_PORT_CONTRACTORS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (200) := BIND_VARIABLE (P_PORT_ITEM);
    BEGIN
       RETURN    c_lov_select || 'pc.port_cntrctr_cd d, pc.port_cntrctr_cd r, pc.port_cntrctr_aname, pc.port_cntrctr_ename'
              || ' FROM port_contractors pc'
              || ' WHERE pc.port_cntrctr_status = 1'
              || ' AND EXISTS (SELECT 1 FROM port_cntrctr_dschrg_areas pcda'
              || ' WHERE pcda.port_cntrctr_cd = pc.port_cntrctr_cd'
              || ' AND (pcda.port_cd = ' || v_port || ' OR ' || v_port || ' IS NULL))'
              || ' ORDER BY pc.port_cntrctr_cd';
    END LOV_PORT_CONTRACTORS;

    FUNCTION LOV_ALL_PORT_CONTRACTORS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'pc.port_cntrctr_cd d, pc.port_cntrctr_cd r, pc.port_cntrctr_aname, pc.port_cntrctr_ename'
              || ' FROM port_contractors pc'
              || ' ORDER BY pc.port_cntrctr_cd';
    END LOV_ALL_PORT_CONTRACTORS;

    -- =========================================================================
    -- SEA MANIFESTS (SPSS2120, version 009)
    -- =========================================================================
    -- the manifest of the list: the VSSL_MFSTS row whose ROWID (URL-safe or not) is in the item
    FUNCTION manifest_join (P_MANIFEST_ITEM IN VARCHAR2, P_ALIAS IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_alias VARCHAR2 (30) := DBMS_ASSERT.SIMPLE_SQL_NAME (P_ALIAS);
    BEGIN
       RETURN    ' vm.ROWID = CHARTOROWID((SELECT FORMS_APX.ROWID_FROM_URL(' || BIND_VARIABLE (P_MANIFEST_ITEM) || ') FROM dual))'
              || ' AND ' || v_alias || '.port_cd = vm.port_cd AND ' || v_alias || '.mfst_type = vm.mfst_type'
              || ' AND ' || v_alias || '.mfst_nbr = vm.mfst_nbr AND ' || v_alias || '.mfst_dt = vm.mfst_dt';
    END manifest_join;

    FUNCTION LOV_FRAME_AGNTS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'mf.shpg_agnt_nbr d, mf.shpg_agnt_nbr r, shag.agnt_arbc_name'
              || ' FROM vssl_mfsts vm, mfst_frames mf, shpg_agnts shag'
              || ' WHERE' || manifest_join (P_MANIFEST_ITEM, 'mf')
              || ' AND shag.shpg_agnt_nbr (+) = mf.shpg_agnt_nbr'
              || ' ORDER BY mf.shpg_agnt_nbr';
    END LOV_FRAME_AGNTS;

    FUNCTION LOV_BL_OWNERS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bo.owner_nbr d, bo.owner_nbr r, NVL(bo.owner_name, bo.owner_eng_name) owner_name, bo.impr_nbr'
              || ' FROM vssl_mfsts vm, bl_owners bo'
              || ' WHERE' || manifest_join (P_MANIFEST_ITEM, 'bo')
              || ' ORDER BY bo.owner_nbr';
    END LOV_BL_OWNERS;

    FUNCTION LOV_VSSL_CNTNRS (P_MANIFEST_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_seq d, vc.cntnr_seq r, vc.cntnr_mrk, ct.cntnr_type, vc.shpg_agnt_nbr'
              || ' FROM vssl_mfsts vm, vssl_cntnrs vc, cntnr_types ct'
              || ' WHERE' || manifest_join (P_MANIFEST_ITEM, 'vc')
              || ' AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd'
              || ' ORDER BY vc.cntnr_seq';
    END LOV_VSSL_CNTNRS;

    FUNCTION LOV_OIL_BUYERS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ob.buyer_nbr d, ob.buyer_nbr r, ob.buyer_arbc_name, ob.buyer_eng_name FROM oil_buyers ob'
              || ' WHERE ob.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM) || ' AND ob.rec_sta = 1'
              || ' ORDER BY ob.buyer_nbr';
    END LOV_OIL_BUYERS;

    FUNCTION LOV_CNTNR_TYPES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ct.cntnr_type_cd d, ct.cntnr_type_cd r, ct.cntnr_type, ct.min_tare_wgt FROM cntnr_types ct'
              || ' WHERE ct.type_status = 1'
              || ' ORDER BY ct.cntnr_type_cd';
    END LOV_CNTNR_TYPES;

    FUNCTION LOV_SEA_GOODS_TYPES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'sgt.gds_type_cd d, sgt.gds_type_cd r, sgt.gds_type_desc FROM sea_goods_types sgt'
              || ' WHERE sgt.gds_type_stat = 1'
              || ' ORDER BY sgt.gds_type_cd';
    END LOV_SEA_GOODS_TYPES;

    FUNCTION LOV_PKG_TYPES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'pt.pkg_type_cd d, pt.pkg_type_cd r, pt.pkg_type_desc FROM pkg_types pt'
              || ' WHERE pt.pkg_type_status = 1'
              || ' ORDER BY pt.pkg_type_cd';
    END LOV_PKG_TYPES;

    FUNCTION VESSEL_MANIFESTS (P_PORT_ITEM      IN VARCHAR2,
                               P_MFST_TYPE_ITEM IN VARCHAR2,
                               P_OPEN_ONLY      IN VARCHAR2 DEFAULT 'N')
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vm.mfst_nbr || '' / '' || ' || HIJRI_TEXT_SQL ('vm.mfst_dt') || ' d, ROWIDTOCHAR(vm.ROWID) r,'
              || ' vm.mfst_nbr, ' || HIJRI_TEXT_SQL ('vm.mfst_dt') || ' mfst_dt, vm.ship_cd, shp.vssl_arbc_name, vm.vyg_nbr'
              || ' FROM vssl_mfsts vm, ships shp'
              || ' WHERE vm.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND vm.mfst_type = ' || BIND_VARIABLE (P_MFST_TYPE_ITEM)
              || CASE WHEN P_OPEN_ONLY = 'Y' THEN ' AND NVL(vm.mfst_stg_cd, 0) <> 5' END
              || ' AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'
              || ' ORDER BY vm.mfst_dt DESC, vm.mfst_nbr DESC';
    END VESSEL_MANIFESTS;

    FUNCTION LOV_VSSL_BLS (P_PORT_ITEM       IN VARCHAR2,
                           P_MFST_NBR_ITEM   IN VARCHAR2,
                           P_MFST_DT_ITEM    IN VARCHAR2,
                           P_DLVRY_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vb.bl_seq d, vb.bl_seq r, vb.bl_nbr, NVL(bo.owner_name, bo.owner_eng_name) owner_name,'
              || ' vb.bl_cntnrs_qty, vb.bl_tot_items, shag.agnt_arbc_name'
              || ' FROM vssl_bls vb, bl_owners bo, shpg_agnts shag'
              || ' WHERE vb.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM) || ' AND vb.mfst_type = 1'
              || ' AND vb.mfst_nbr = ' || BIND_VARIABLE (P_MFST_NBR_ITEM)
              || ' AND vb.mfst_dt = ' || HIJRI_DATE_SQL (P_MFST_DT_ITEM)
              || ' AND vb.bl_sta_cd < 2 AND vb.dlvry_port_cd = ' || BIND_VARIABLE (P_DLVRY_PORT_ITEM)
              || ' AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr'
              || ' AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr'
              || ' AND shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr'
              || ' ORDER BY vb.bl_seq';
    END LOV_VSSL_BLS;

    FUNCTION LOV_COLL_DURTNS (P_PORT_ITEM IN VARCHAR2,
                              P_DATE_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'b.bank_name || '' - '' || bbc.bank_brnch_name d, cd.bank_cd || ''-'' || cd.bank_brnch_cd r,'
              || ' sdp.port_name, b.bank_name, bbc.bank_brnch_name'
              || ' FROM coll_durtns cd, banks b, bank_brnchs bbc, sd_ports sdp'
              || ' WHERE cd.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', cd.port_cd)'
              || ' AND (' || HIJRI_DATE_SQL (P_DATE_ITEM)
              || ' BETWEEN cd.coll_start_dt AND cd.coll_end_dt OR ' || BIND_VARIABLE (P_DATE_ITEM) || ' IS NULL)'
              || ' AND b.bank_cd (+) = cd.bank_cd AND bbc.bank_cd (+) = cd.bank_cd'
              || ' AND bbc.bank_brnch_cd (+) = cd.bank_brnch_cd AND sdp.port_cd (+) = cd.port_cd';
    END LOV_COLL_DURTNS;

    FUNCTION LOV_CNTNRS_MULTI_SEL (P_PORT_ITEM          IN VARCHAR2,
                                   P_VYG_MFST_NBR_ITEM  IN VARCHAR2,
                                   P_VYG_MFST_DT_ITEM   IN VARCHAR2,
                                   P_DLVRY_PORT_ITEM    IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk || '' - '' || vc.cntnr_seq d, vc.cntnr_seq r'
              || ' FROM shpmts_trnfr_mfsts stm, vssl_cntnrs vc'
              || ' WHERE stm.srce_port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND stm.vyg_mfst_nbr = ' || BIND_VARIABLE (P_VYG_MFST_NBR_ITEM)
              || ' AND stm.vyg_mfst_dt = ' || HIJRI_DATE_SQL (P_VYG_MFST_DT_ITEM)
              || ' AND vc.port_cd = stm.srce_port_cd AND vc.mfst_type = NVL(stm.vssl_mfst_type, 1)'
              || ' AND vc.mfst_nbr = stm.vssl_mfst_nbr AND vc.mfst_dt = stm.vssl_mfst_dt'
              || ' AND EXISTS (SELECT 1 FROM vssl_bl_items vbi, vssl_bls vb'
              || ' WHERE vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr'
              || ' AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq AND vbi.item_sta_cd = 1'
              || ' AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr'
              || ' AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq'
              || ' AND vb.dlvry_port_cd = ' || BIND_VARIABLE (P_DLVRY_PORT_ITEM)
              || ' AND vb.strg_loc_cd = 0 AND vb.bl_stg_cd = 5 AND vb.pnlty_sta <> 2 AND NVL(vb.edi_sta_cd, 0) <> 4)'
              || ' ORDER BY vc.cntnr_seq';
    END LOV_CNTNRS_MULTI_SEL;

    FUNCTION LOV_MULTI_CNTNRS (P_MANIFEST_ITEM IN VARCHAR2,
                               P_BL_SEQ_ITEM   IN VARCHAR2,
                               P_ITEM_WT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_seq || '' - '' || vc.cntnr_mrk d, vc.cntnr_seq r, vc.cntnr_mrk, ct.cntnr_type,'
              || ' vc.shpg_agnt_nbr, shag.agnt_arbc_name'
              || ' FROM vssl_mfsts vm, vssl_cntnrs vc, cntnr_types ct, shpg_agnts shag'
              || ' WHERE' || manifest_join (P_MANIFEST_ITEM, 'vc')
              || ' AND vc.shpg_agnt_nbr = NVL((SELECT vb.shpg_agnt_nbr FROM vssl_bls vb WHERE vb.port_cd = vm.port_cd'
              || ' AND vb.mfst_type = vm.mfst_type AND vb.mfst_nbr = vm.mfst_nbr AND vb.mfst_dt = vm.mfst_dt'
              || ' AND vb.bl_seq = ' || BIND_VARIABLE (P_BL_SEQ_ITEM) || '), vc.shpg_agnt_nbr)'
              || ' AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd AND shag.shpg_agnt_nbr (+) = vc.shpg_agnt_nbr'
              || ' AND NOT (NVL(TO_NUMBER(' || BIND_VARIABLE (P_ITEM_WT_ITEM) || '), 0)'
              || ' + (SELECT SUM(vbi.actl_wgt) FROM vssl_bl_items vbi WHERE vbi.port_cd = vc.port_cd'
              || ' AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_dt = vc.mfst_dt'
              || ' AND vbi.cntnr_seq = vc.cntnr_seq) >= vc.goods_wt)'
              || ' ORDER BY vc.cntnr_seq';
    END LOV_MULTI_CNTNRS;

    FUNCTION LOV_MULTI_BL_ITEMS (P_MANIFEST_ITEM IN VARCHAR2,
                                 P_BL_SEQ_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vbi.item_seq || '' - '' || SUBSTR(vbi.item_gds_desc, 1, 60) || '' '' || vbi.item_mark d,'
              || ' vbi.item_seq r, vbi.item_gds_desc, vbi.item_mark, vbi.cntnr_seq, vc.cntnr_mrk'
              || ' FROM vssl_mfsts vm, vssl_bl_items vbi, vssl_cntnrs vc'
              || ' WHERE' || manifest_join (P_MANIFEST_ITEM, 'vbi')
              || ' AND vbi.bl_seq = ' || BIND_VARIABLE (P_BL_SEQ_ITEM)
              || ' AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type'
              || ' AND vc.mfst_nbr (+) = vbi.mfst_nbr AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq'
              || ' AND NOT EXISTS (SELECT 1 FROM apex_collections c WHERE c.collection_name = ''COLLECTION_BL_DECOMP'''
              || ' AND c.n002 = vbi.item_seq)'
              || ' ORDER BY vbi.bl_seq, vbi.item_seq';
    END LOV_MULTI_BL_ITEMS;

    -- =========================================================================
    -- BONDED AREA EXIT REQUESTS (SPSS3140, version 013)
    -- =========================================================================
    FUNCTION LOV_BA_OUT_REQS (P_PORT_ITEM     IN VARCHAR2,
                              P_IMPORTER_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_importer VARCHAR2 (200) := BIND_VARIABLE (P_IMPORTER_ITEM);
    BEGIN
       RETURN    c_lov_select || 'r.otrq_out_req_nbr d, r.otrq_out_req_nbr r,'
              || ' r.otrq_out_req_nbr out_req_nbr, ' || HIJRI_TEXT_SQL ('r.otrq_out_req_dt') || ' out_req_dt,'
              || ' r.otrq_out_ownr_nm out_ownr_nm, r.otrq_impr_nbr impr_nbr'
              || ' FROM ba_out_reqs_vw r'
              || ' WHERE r.otrq_port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND r.otrq_req_sta_cd = 4'
              || ' AND (' || v_importer || ' IS NULL OR r.otrq_impr_nbr = ' || v_importer || ')'
              || ' ORDER BY r.otrq_out_req_dt DESC, r.otrq_out_req_nbr DESC';
    END LOV_BA_OUT_REQS;

    FUNCTION LOV_BA_OUT_ITEMS (P_PORT_ITEM    IN VARCHAR2,
                               P_REQ_NBR_ITEM IN VARCHAR2,
                               P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'oi.out_item_seq d, oi.out_item_seq r, oi.strg_req_nbr,'
              || ' ' || HIJRI_TEXT_SQL ('oi.strg_req_dt') || ' strg_req_dt, oi.strd_item_seq, sri.gds_desc'
              || ' FROM ba_out_items oi, ba_strg_req_items sri'
              || ' WHERE oi.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', oi.port_cd)'
              || ' AND oi.out_req_nbr = NVL(' || BIND_VARIABLE (P_REQ_NBR_ITEM) || ', oi.out_req_nbr)'
              || ' AND oi.out_req_dt = NVL(' || HIJRI_DATE_SQL (P_REQ_DT_ITEM) || ', oi.out_req_dt)'
              || ' AND sri.port_cd (+) = oi.port_cd AND sri.strg_req_nbr (+) = oi.strg_req_nbr'
              || ' AND sri.strg_req_dt (+) = oi.strg_req_dt AND sri.strd_item_seq (+) = oi.strd_item_seq'
              || ' ORDER BY oi.out_item_seq';
    END LOV_BA_OUT_ITEMS;

    FUNCTION LOV_REPS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (40) := BIND_VARIABLE (P_PORT_ITEM);
    BEGIN
       RETURN    c_lov_select || 'rep.rep_nbr d, rep.rep_nbr r, rep.rep_name FROM reps rep'
              || ' WHERE (' || v_port || ' IS NULL OR rep.port_cd = ' || v_port || ')'
              || ' ORDER BY rep.rep_nbr';
    END LOV_REPS;

    -- =========================================================================
    -- BONDED AREA (SPSS4120 storage requests)
    -- =========================================================================
    FUNCTION LOV_BUS_ID_TYPES
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bit.bus_id_type_cd d, bit.bus_id_type_cd r, bit.bus_id_type_name FROM bus_id_types bit'
              || ' WHERE bit.bus_id_type_status = 1'
              || ' ORDER BY bit.bus_id_type_cd';
    END LOV_BUS_ID_TYPES;

    FUNCTION LOV_BA_BUILDING (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bb.bldg_cd d, bb.bldg_cd r, bb.bldg_name FROM ba_buildings bb'
              || ' WHERE bb.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', bb.port_cd)'
              || ' ORDER BY bb.bldg_cd';
    END LOV_BA_BUILDING;

    FUNCTION LOV_BA_WHOUSE (P_PORT_ITEM     IN VARCHAR2,
                            P_BUILDING_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bw.whse_cd d, bw.whse_cd r, bw.whse_nbr, bw.whse_name FROM ba_warehouses bw'
              || ' WHERE bw.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', bw.port_cd)'
              || ' AND bw.bldg_cd = NVL(' || BIND_VARIABLE (P_BUILDING_ITEM) || ', bw.bldg_cd)'
              || ' ORDER BY bw.whse_cd';
    END LOV_BA_WHOUSE;

    -- =========================================================================
    -- BONDED AREA STORAGE REQUEST CONTAINERS (SPSS4130, version 016)
    -- =========================================================================
    FUNCTION LOV_BA_STRG_CNTNRS (P_PORT_ITEM    IN VARCHAR2,
                                 P_REQ_NBR_ITEM IN VARCHAR2,
                                 P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bsc.strd_cntnr_seq d, bsc.strd_cntnr_seq r, bsc.cntnr_mrk FROM ba_strg_cntnrs bsc'
              || ' WHERE bsc.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND bsc.strg_req_nbr = ' || BIND_VARIABLE (P_REQ_NBR_ITEM)
              || ' AND bsc.strg_req_dt = ' || HIJRI_DATE_SQL (P_REQ_DT_ITEM)
              || ' ORDER BY bsc.strd_cntnr_seq';
    END LOV_BA_STRG_CNTNRS;

    -- =========================================================================
    -- SEA MANIFEST KEYS (SPSS3120, version 017)
    -- =========================================================================
    -- the manifest keys of the list (port / type / number [/ Hijri date]) as bind variables
    FUNCTION manifest_keys (P_ALIAS IN VARCHAR2, P_PORT_ITEM IN VARCHAR2, P_MFST_TYPE_ITEM IN VARCHAR2,
                            P_MFST_NBR_ITEM IN VARCHAR2, P_MFST_DT_ITEM IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
       v_alias VARCHAR2 (30) := DBMS_ASSERT.SIMPLE_SQL_NAME (P_ALIAS);
    BEGIN
       RETURN    ' ' || v_alias || '.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND ' || v_alias || '.mfst_type = ' || BIND_VARIABLE (P_MFST_TYPE_ITEM)
              || ' AND ' || v_alias || '.mfst_nbr = ' || BIND_VARIABLE (P_MFST_NBR_ITEM)
              || CASE WHEN P_MFST_DT_ITEM IS NOT NULL THEN
                    ' AND ' || v_alias || '.mfst_dt = ' || HIJRI_DATE_SQL (P_MFST_DT_ITEM)
                 END;
    END manifest_keys;

    FUNCTION LOV_MANIFEST_NUMBERS (P_PORT_ITEM      IN VARCHAR2,
                                   P_MFST_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vm.mfst_nbr d, vm.mfst_nbr r, vm.mfst_nbr,'
              || ' vm.mfst_year, ' || HIJRI_TEXT_SQL ('vm.mfst_dt') || ' mfst_dt,'
              || ' shp.vssl_arbc_name, vm.vyg_nbr, ' || HIJRI_TEXT_SQL ('vm.arrvl_dt') || ' arrvl_dt,'
              || ' ' || HIJRI_TEXT_SQL ('vm.dptr_dt') || ' dptr_dt'
              || ' FROM vssl_mfsts vm, ships shp'
              || ' WHERE vm.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND vm.mfst_type = ' || BIND_VARIABLE (P_MFST_TYPE_ITEM)
              || ' AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'
              || ' ORDER BY vm.mfst_dt DESC, vm.mfst_nbr DESC';
    END LOV_MANIFEST_NUMBERS;

    FUNCTION LOV_MANIFEST_OWNERS (P_PORT_ITEM      IN VARCHAR2,
                                  P_MFST_TYPE_ITEM IN VARCHAR2,
                                  P_MFST_NBR_ITEM  IN VARCHAR2,
                                  P_MFST_DT_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bo.owner_nbr d, bo.owner_nbr r, bo.owner_name, bo.owner_eng_name, bo.impr_nbr'
              || ' FROM bl_owners bo'
              || ' WHERE' || manifest_keys ('bo', P_PORT_ITEM, P_MFST_TYPE_ITEM, P_MFST_NBR_ITEM, P_MFST_DT_ITEM)
              || ' ORDER BY bo.owner_nbr';
    END LOV_MANIFEST_OWNERS;

    FUNCTION LOV_MANIFEST_CNTNRS (P_PORT_ITEM      IN VARCHAR2,
                                  P_MFST_TYPE_ITEM IN VARCHAR2,
                                  P_MFST_NBR_ITEM  IN VARCHAR2,
                                  P_MFST_DT_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_seq d, vc.cntnr_seq r, vc.cntnr_mrk, ct.cntnr_type, vc.shpg_agnt_nbr'
              || ' FROM vssl_cntnrs vc, cntnr_types ct'
              || ' WHERE' || manifest_keys ('vc', P_PORT_ITEM, P_MFST_TYPE_ITEM, P_MFST_NBR_ITEM, P_MFST_DT_ITEM)
              || ' AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd'
              || ' ORDER BY vc.cntnr_seq';
    END LOV_MANIFEST_CNTNRS;


    FUNCTION LOV_SEA_FOREIGN_PORTS (P_COUNTRY_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'fp.port_cd d, fp.port_cd r, fp.port_eng_name, fp.port_arbc_name'
              || ' FROM foriegn_ports fp'
              || ' WHERE fp.ctry_cd = ' || BIND_VARIABLE (P_COUNTRY_ITEM)
              || ' AND fp.port_type_cd = 1'
              || ' ORDER BY fp.port_eng_name';
    END LOV_SEA_FOREIGN_PORTS;


    FUNCTION LOV_DELIVERY_PORT_MANIFESTS (P_PORT_ITEM         IN VARCHAR2,
                                          P_MFST_TYPE_ITEM    IN VARCHAR2,
                                          P_DEFAULT_PORT_ITEM IN VARCHAR2 DEFAULT 'P_CURR_PORT_CD')
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vm.mfst_nbr d, vm.mfst_nbr r, vm.mfst_nbr,'
              || ' vm.mfst_year, ' || HIJRI_TEXT_SQL ('vm.mfst_dt') || ' mfst_dt,'
              || ' shp.vssl_arbc_name, vm.vyg_nbr, ' || HIJRI_TEXT_SQL ('vm.arrvl_dt') || ' arrvl_dt'
              || ' FROM vssl_mfsts vm, ships shp'
              || ' WHERE vm.mfst_type = ' || BIND_VARIABLE (P_MFST_TYPE_ITEM)
              || ' AND EXISTS (SELECT 1 FROM vssl_bls vb WHERE vb.port_cd = vm.port_cd AND vb.mfst_type = vm.mfst_type'
              || ' AND vb.mfst_nbr = vm.mfst_nbr AND vb.mfst_dt = vm.mfst_dt'
              || ' AND vb.dlvry_port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', '
              || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || '))'
              || ' AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'
              || ' ORDER BY vm.mfst_dt DESC, vm.mfst_nbr DESC';
    END LOV_DELIVERY_PORT_MANIFESTS;


    FUNCTION LOV_MANIFEST_BLS (P_PORT_ITEM      IN VARCHAR2,
                               P_MFST_TYPE_ITEM IN VARCHAR2,
                               P_MFST_NBR_ITEM  IN VARCHAR2,
                               P_MFST_DT_ITEM   IN VARCHAR2,
                               P_AGENT_ITEM     IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vb.bl_seq d, vb.bl_seq r, vb.bl_nbr, bo.owner_name, bo.owner_eng_name, vb.bl_cntnrs_qty,'
              || ' vb.bl_tot_items, shag.agnt_arbc_name, vb.bl_shpmt_gnrl_desc'
              || ' FROM vssl_bls vb, bl_owners bo, shpg_agnts shag'
              || ' WHERE' || manifest_keys ('vb', P_PORT_ITEM, P_MFST_TYPE_ITEM, P_MFST_NBR_ITEM, P_MFST_DT_ITEM)
              || ' AND vb.shpg_agnt_nbr IS NOT NULL AND vb.bl_sta_cd IS NOT NULL'
              || CASE WHEN P_AGENT_ITEM IS NOT NULL
                      THEN ' AND vb.shpg_agnt_nbr = NVL(' || BIND_VARIABLE (P_AGENT_ITEM) || ', vb.shpg_agnt_nbr)' END
              || ' AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr'
              || ' AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr'
              || ' AND shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr'
              || ' ORDER BY vb.bl_seq';
    END LOV_MANIFEST_BLS;

    FUNCTION LOV_MANIFEST_BL_ITEMS (P_PORT_ITEM      IN VARCHAR2,
                                    P_MFST_TYPE_ITEM IN VARCHAR2,
                                    P_MFST_NBR_ITEM  IN VARCHAR2,
                                    P_MFST_DT_ITEM   IN VARCHAR2,
                                    P_BL_SEQ_ITEM    IN VARCHAR2,
                                    P_STORED_ONLY    IN VARCHAR2 DEFAULT 'Y')
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vbi.item_seq d, vbi.item_seq r, vbi.item_gds_desc, vbi.item_mark, vbi.cntnr_seq, vc.cntnr_mrk'
              || ' FROM vssl_bl_items vbi, vssl_cntnrs vc'
              || ' WHERE' || manifest_keys ('vbi', P_PORT_ITEM, P_MFST_TYPE_ITEM, P_MFST_NBR_ITEM, P_MFST_DT_ITEM)
              || ' AND vbi.bl_seq = ' || BIND_VARIABLE (P_BL_SEQ_ITEM)
              || CASE WHEN NVL(P_STORED_ONLY, 'Y') = 'Y' THEN ' AND vbi.strg_loc_cd IS NOT NULL' END
              || ' AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr'
              || ' AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq'
              || ' ORDER BY vbi.bl_seq, vbi.item_seq';
    END LOV_MANIFEST_BL_ITEMS;

    -- =========================================================================
    -- BONDED AREA STORAGE REQUEST LISTS (SPSS4140, version 024)
    -- =========================================================================
    FUNCTION LOV_STORAGE_REQUEST_BLS (P_PORT_ITEM      IN VARCHAR2,
                                      P_MFST_TYPE_ITEM IN VARCHAR2,
                                      P_MFST_NBR_ITEM  IN VARCHAR2,
                                      P_MFST_DT_ITEM   IN VARCHAR2,
                                      P_DIRECTION_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_direction VARCHAR2 (40) := BIND_VARIABLE (P_DIRECTION_ITEM);
    BEGIN
       RETURN    c_lov_select || 'vb.bl_seq d, vb.bl_seq r, vb.bl_nbr, bo.owner_name, vb.bl_tot_items, vb.bl_tot_kg_wgt,'
              || ' vb.strg_loc_cd'
              || ' FROM vssl_bls vb, bl_owners bo'
              || ' WHERE' || manifest_keys ('vb', P_PORT_ITEM, P_MFST_TYPE_ITEM, P_MFST_NBR_ITEM, P_MFST_DT_ITEM)
              || ' AND vb.shpg_agnt_nbr IS NOT NULL AND vb.bl_sta_cd IS NOT NULL'
              || ' AND ((' || v_direction || ' = 4 AND vb.strg_loc_cd IN (3, 5))'
              || ' OR (NVL(' || v_direction || ', 0) <> 4 AND vb.strg_loc_cd IN (1, 2)))'
              || ' AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr'
              || ' AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr'
              || ' ORDER BY vb.bl_seq';
    END LOV_STORAGE_REQUEST_BLS;

    FUNCTION LOV_BA_ALTERNATE_CNTNRS (P_PORT_ITEM    IN VARCHAR2,
                                      P_REQ_NBR_ITEM IN VARCHAR2,
                                      P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bsc.strd_cntnr_seq d, bsc.strd_cntnr_seq r, bsc.cntnr_mrk, bsc.gds_wgt FROM ba_strg_cntnrs bsc'
              || ' WHERE bsc.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND bsc.strg_req_nbr = ' || BIND_VARIABLE (P_REQ_NBR_ITEM)
              || ' AND bsc.strg_req_dt = ' || HIJRI_DATE_SQL (P_REQ_DT_ITEM)
              || ' AND bsc.strd_cntnr_sta = 3'
              || ' ORDER BY bsc.strd_cntnr_seq';
    END LOV_BA_ALTERNATE_CNTNRS;

    -- =========================================================================
    -- BONDED AREA REPACKAGING REQUEST LISTS (SPSS4200, version 026)
    -- =========================================================================
    FUNCTION LOV_BA_STRG_REQS (P_PORT_ITEM  IN VARCHAR2,
                               P_REQ_STA_CD IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'bsr.strg_req_nbr d, bsr.strg_req_nbr r, ' || HIJRI_TEXT_SQL ('bsr.strg_req_dt')
              || ' strg_req_dt, bsr.owner_name, gdo.rv_meaning goods_origin, dir.rv_meaning strg_direction'
              || ' FROM ba_strg_reqs bsr, cg_ref_codes gdo, cg_ref_codes dir'
              || ' WHERE bsr.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', bsr.port_cd)'
              || CASE WHEN P_REQ_STA_CD IS NOT NULL
                      THEN ' AND bsr.req_sta_cd = ' || DBMS_ASSERT.ENQUOTE_LITERAL (P_REQ_STA_CD) END
              || ' AND gdo.rv_domain (+) = ''BA_GDS_ORIGINS'' AND gdo.rv_low_value (+) = TO_CHAR(bsr.goods_origin_cd)'
              || ' AND dir.rv_domain (+) = ''BA_DIRECTION_TYPES'''
              || ' AND dir.rv_low_value (+) = TO_CHAR(bsr.strg_direction_cd)'
              || ' ORDER BY bsr.strg_req_dt DESC, bsr.strg_req_nbr DESC';
    END LOV_BA_STRG_REQS;

    FUNCTION LOV_BA_STRG_ITEMS (P_PORT_ITEM    IN VARCHAR2,
                                P_REQ_NBR_ITEM IN VARCHAR2,
                                P_REQ_DT_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'sri.strd_item_seq d, sri.strd_item_seq r, sri.gds_desc, bsc.cntnr_mrk,'
              || ' cntt.cntnr_type, sri.item_mark, sri.pkgs_wgt_balc, sri.pkgs_qty_balc'
              || ' FROM ba_strg_req_items sri, ba_strg_cntnrs bsc, cntnr_types cntt'
              || ' WHERE sri.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND sri.strg_req_nbr = ' || BIND_VARIABLE (P_REQ_NBR_ITEM)
              || ' AND sri.strg_req_dt = ' || HIJRI_DATE_SQL (P_REQ_DT_ITEM)
              || ' AND bsc.port_cd (+) = sri.port_cd AND bsc.strg_req_nbr (+) = sri.strg_req_nbr'
              || ' AND bsc.strg_req_dt (+) = sri.strg_req_dt AND bsc.strd_cntnr_seq (+) = sri.strd_cntnr_seq'
              || ' AND cntt.cntnr_type_cd (+) = bsc.cntnr_type_cd'
              || ' ORDER BY sri.strd_item_seq';
    END LOV_BA_STRG_ITEMS;

    FUNCTION LOV_REPACKAGED_RESULTS (P_PORT_ITEM      IN VARCHAR2,
                                     P_REQ_NBR_ITEM   IN VARCHAR2,
                                     P_REQ_DT_ITEM    IN VARCHAR2,
                                     P_ITEM_SEQ_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'rri.rsltd_item_seq d, rri.rsltd_item_seq r, rri.rsltd_item_desc, pt.pkg_type_desc,'
              || ' rri.rsltd_qty_balc, rri.rsltd_wgt_balc'
              || ' FROM ba_rpkg_rsltd_items rri, ba_strg_req_items sri, ba_repkg_reqs reprq, pkg_types pt'
              || ' WHERE sri.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND sri.strg_req_nbr = ' || BIND_VARIABLE (P_REQ_NBR_ITEM)
              || ' AND sri.strg_req_dt = ' || HIJRI_DATE_SQL (P_REQ_DT_ITEM)
              || ' AND sri.strd_item_seq = ' || BIND_VARIABLE (P_ITEM_SEQ_ITEM)
              || ' AND reprq.port_cd = sri.port_cd AND reprq.repkg_req_nbr = sri.repkg_req_nbr'
              || ' AND reprq.repkg_req_dt = sri.repkg_req_dt AND (reprq.req_sta_cd IS NULL OR reprq.req_sta_cd = 4)'
              || ' AND rri.port_cd = sri.port_cd AND rri.strg_req_nbr = sri.strg_req_nbr'
              || ' AND rri.strg_req_dt = sri.strg_req_dt AND rri.strd_item_seq = sri.strd_item_seq'
              || ' AND pt.pkg_type_cd (+) = rri.pkg_type_cd'
              || ' ORDER BY rri.rsltd_item_seq';
    END LOV_REPACKAGED_RESULTS;


    FUNCTION LOV_SEA_ACTION_TYPES (P_BL_DOMAIN_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       V_DOMAIN   VARCHAR2 (100) := BIND_VARIABLE (P_BL_DOMAIN_ITEM);
    BEGIN
       RETURN    c_lov_select || 'actn_desc d, actn_cd r, actn_cd FROM sea_bl_actn_types'
              || ' WHERE record_sta = 1'
              || ' AND (' || V_DOMAIN || ' IS NULL'
              || ' OR (' || V_DOMAIN || ' IN (1, 2) AND actn_cd IN (1, 3, 12))'
              || ' OR (' || V_DOMAIN || ' = 3 AND actn_cd IN (2, 4, 5, 6, 7, 12))'
              || ' OR (' || V_DOMAIN || ' IN (4, 5) AND actn_cd = 9))'
              || ' ORDER BY actn_cd';
    END LOV_SEA_ACTION_TYPES;


    FUNCTION LOV_SEA_REPORT_TYPES (P_BL_DOMAIN_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       V_DOMAIN   VARCHAR2 (100) := BIND_VARIABLE (P_BL_DOMAIN_ITEM);
    BEGIN
       RETURN    c_lov_select || 'rpt_type_desc d, rpt_type_cd r, rpt_type_cd FROM sea_rpt_types'
              || ' WHERE rpt_status = 1'
              || ' AND (' || V_DOMAIN || ' IS NULL'
              || ' OR (' || V_DOMAIN || ' IN (1, 2) AND rpt_type_cd IN (4, 7, 9, 10, 11))'
              || ' OR (' || V_DOMAIN || ' = 3 AND rpt_type_cd IN (1, 2, 3, 8, 11)))'
              || ' ORDER BY rpt_type_cd';
    END LOV_SEA_REPORT_TYPES;


    FUNCTION LOV_SEA_TRANSFER_VOYAGES (P_SOURCE_PORT_ITEM IN VARCHAR2,
                                       P_DEST_PORT_ITEM   IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'stl.vyg_nbr d, stl.vyg_nbr r, stl.vyg_nbr, '
              || HIJRI_TEXT_SQL ('stl.vyg_dt') || ' vyg_dt,'
              || ' stl.trnf_letr_nbr || ''/'' || stl.letr_sub_nbr trnf_letr_nbr, '
              || HIJRI_TEXT_SQL ('stl.trnf_letr_dt') || ' trnf_letr_dt, '
              || HIJRI_TEXT_SQL ('stl.vyg_arvl_dt') || ' vyg_arvl_dt, '
              || HIJRI_TEXT_SQL ('stl.vyg_unld_dt') || ' vyg_unld_dt, sdp.port_name'
              || ' FROM shpmts_trnfr_letrs stl, sd_ports sdp'
              || ' WHERE stl.srce_port_cd = ' || BIND_VARIABLE (P_SOURCE_PORT_ITEM)
              || CASE WHEN P_DEST_PORT_ITEM IS NOT NULL   -- 041: no destination item = every destination
                      THEN ' AND stl.dest_port_cd = NVL(' || BIND_VARIABLE (P_DEST_PORT_ITEM) || ', stl.dest_port_cd)' END
              || ' AND sdp.port_cd (+) = stl.dest_port_cd'
              || ' ORDER BY stl.vyg_dt DESC, stl.vyg_arvl_dt DESC, stl.vyg_nbr';
    END LOV_SEA_TRANSFER_VOYAGES;


    FUNCTION LOV_SEA_TRANSFER_MANIFESTS (P_SOURCE_PORT_ITEM IN VARCHAR2,
                                         P_VYG_NBR_ITEM     IN VARCHAR2,
                                         P_VYG_DT_ITEM      IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'stm.vyg_mfst_nbr d, stm.vyg_mfst_nbr r, '
              || HIJRI_TEXT_SQL ('stm.vyg_mfst_dt') || ' vyg_mfst_dt, stm.vssl_mfst_nbr, '
              || HIJRI_TEXT_SQL ('stm.vssl_mfst_dt') || ' vssl_mfst_dt, shp.vssl_arbc_name'
              || ' FROM shpmts_trnfr_mfsts stm, vssl_mfsts vm, ships shp'
              || ' WHERE stm.srce_port_cd = ' || BIND_VARIABLE (P_SOURCE_PORT_ITEM)
              || ' AND stm.vyg_nbr = ' || BIND_VARIABLE (P_VYG_NBR_ITEM)
              || ' AND stm.vyg_dt = ' || HIJRI_DATE_SQL (P_VYG_DT_ITEM)
              || ' AND vm.port_cd (+) = stm.srce_port_cd AND vm.mfst_type (+) = stm.vssl_mfst_type'
              || ' AND vm.mfst_nbr (+) = stm.vssl_mfst_nbr AND vm.mfst_dt (+) = stm.vssl_mfst_dt'
              || ' AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'
              || ' ORDER BY stm.vyg_mfst_nbr, stm.vyg_mfst_dt';
    END LOV_SEA_TRANSFER_MANIFESTS;

    FUNCTION LOV_XRAY_BUILDING_HOSTS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'xray_building_host d, xray_building_host r, port_cd FROM xray_systems_info'
              || ' ORDER BY port_cd, xray_building_host';
    END LOV_XRAY_BUILDING_HOSTS;

    FUNCTION LOV_XRAY_CNTNRS (P_DCLTN_MODE_ITEM IN VARCHAR2,
                              P_DCLTN_ISN_ITEM  IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_mode VARCHAR2 (40) := BIND_VARIABLE (P_DCLTN_MODE_ITEM);
       v_isn  VARCHAR2 (40) := BIND_VARIABLE (P_DCLTN_ISN_ITEM);
       v_keys VARCHAR2 (400) := ' AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr'
                             || ' AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq'
                             || ' AND EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vci WHERE vci.port_cd = vc.port_cd'
                             || ' AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr'
                             || ' AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq)';
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk d, ROWIDTOCHAR(vc.ROWID) r, vc.mfst_nbr, '
              || HIJRI_TEXT_SQL ('vc.mfst_dt') || ' mfst_dt, vc.cntnr_seq,'
              || ' TO_CHAR(x.entry_date_time, ''YYYY/MM/DD HH24:MI'') entry_date_time, x.xray_scan_id, x.cstms_ws_id'
              || ' FROM xray_cntnr_inspcts x, vssl_cntnrs vc'
              || ' WHERE vc.port_cd = x.port_cd AND vc.mfst_type = x.mfst_type AND vc.mfst_nbr = x.mfst_nbr'
              || ' AND vc.mfst_dt = x.mfst_dt AND vc.cntnr_seq = x.cntnr_seq'
              || ' AND ((' || v_isn || ' IS NULL AND vc.mfst_type = CASE WHEN ' || v_mode || ' = 2 THEN 2 ELSE 1 END)'
              || ' OR (' || v_isn || ' IS NOT NULL AND NVL(' || v_mode || ', 0) = 2 AND EXISTS (SELECT 1'
              || ' FROM vssl_bls vb, vssl_bl_items vbi WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type'
              || ' AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq' || v_keys
              || ' AND vb.dcltn_isn = ' || v_isn || '))'
              || ' OR (' || v_isn || ' IS NOT NULL AND NVL(' || v_mode || ', 0) <> 2 AND EXISTS (SELECT 1'
              || ' FROM sea_dlvy_orders ad, sea_dlvy_items sdi, vssl_bl_items vbi WHERE ad.port_cd = sdi.port_cd'
              || ' AND ad.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND ad.do_nbr = sdi.do_nbr AND ad.do_iss_dt = sdi.do_iss_dt'
              || ' AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr'
              || ' AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq' || v_keys
              || ' AND ad.dcltn_isn = ' || v_isn || ')))'
              || ' ORDER BY x.entry_date_time DESC';
    END LOV_XRAY_CNTNRS;

    -- Source: LOV form LOV_CNTNRS_INSP, block VSSL_CNTNR_INSPCTS (WHERE clause) + POST-QUERY CGFK$QRY_VSSL_CNTNR_INSPCTS_VC
    -- (CNTNR_MRK of VSSL_CNTNRS); called by SPSS7501 PU CALL_LOV_CNTNRS_INSP (P_PORT_CD, P_DCLTN_ISN). One row per
    -- inspection row as in Forms; COPY_SELECTED_VALUES returns :GLOBAL.CNTNR_MRK = R.
    FUNCTION LOV_CNTNRS_INSP (P_PORT_ITEM      IN VARCHAR2,
                              P_DCLTN_ISN_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (40) := BIND_VARIABLE (P_PORT_ITEM);
       v_isn  VARCHAR2 (40) := BIND_VARIABLE (P_DCLTN_ISN_ITEM);
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk d, vc.cntnr_mrk r, vc.cntnr_mrk, vci.mfst_type, vci.mfst_nbr, '
              || HIJRI_TEXT_SQL ('vci.mfst_dt') || ' mfst_dt, vci.cntnr_seq, vci.inspct_actn_seq,'
              || ' vci.inspct_actn_cd, vci.inspct_result_cd'
              || ' FROM vssl_cntnr_inspcts vci, vssl_cntnrs vc'
              || ' WHERE vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr'
              || ' AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq'
              || ' AND ((vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 8'
              || ' AND (vci.dcltn_isn = ' || v_isn || ' OR vci.dcltn_isn IS NULL))'
              || ' OR (vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2))'
              || ' AND (vci.port_cd, vci.mfst_type, vci.mfst_nbr, vci.mfst_dt, vci.cntnr_seq) IN ('
              || 'SELECT c.port_cd, c.mfst_type, c.mfst_nbr, c.mfst_dt, c.cntnr_seq'
              || ' FROM sea_dlvy_orders o, sea_dlvy_items i, vssl_bl_items bi, vssl_cntnrs c'
              || ' WHERE o.port_cd = ' || v_port || ' AND o.dcltn_isn = ' || v_isn
              || ' AND o.port_cd = i.port_cd AND o.shpg_agnt_nbr = i.shpg_agnt_nbr AND o.do_nbr = i.do_nbr'
              || ' AND o.do_iss_dt = i.do_iss_dt AND i.mfst_port_cd = bi.port_cd AND i.mfst_type = bi.mfst_type'
              || ' AND i.mfst_nbr = bi.mfst_nbr AND i.mfst_dt = bi.mfst_dt AND i.bl_seq = bi.bl_seq'
              || ' AND i.item_seq = bi.item_seq AND bi.port_cd = c.port_cd AND bi.mfst_type = c.mfst_type'
              || ' AND bi.mfst_nbr = c.mfst_nbr AND bi.mfst_dt = c.mfst_dt AND bi.cntnr_seq = c.cntnr_seq'
              || ' UNION ALL SELECT c.port_cd, c.mfst_type, c.mfst_nbr, c.mfst_dt, c.cntnr_seq'
              || ' FROM vssl_bl_items bi, vssl_bls b, vssl_cntnrs c'
              || ' WHERE b.port_cd = ' || v_port || ' AND b.dcltn_isn = ' || v_isn
              || ' AND bi.port_cd = b.port_cd AND bi.mfst_nbr = b.mfst_nbr AND bi.mfst_type = b.mfst_type'
              || ' AND bi.mfst_dt = b.mfst_dt AND bi.bl_seq = b.bl_seq AND bi.cntnr_seq IS NOT NULL'
              || ' AND bi.port_cd = c.port_cd AND bi.mfst_type = c.mfst_type AND bi.mfst_nbr = c.mfst_nbr'
              || ' AND bi.mfst_dt = c.mfst_dt AND bi.cntnr_seq = c.cntnr_seq AND b.dcltn_isn IS NOT NULL)'
              || ' ORDER BY vc.cntnr_mrk';
    END LOV_CNTNRS_INSP;

    -- Source: LOV form LOV_XRAY_CNTNRS, block XRAY_CNTNRS_INSPCTS with the WHERE of CG$LOV_XRAY_CNTNRS_GLOBALS
    -- (CSTMS_WS_ID = P_CSTMS_WS_ID OR NULL, REC_STATUS_CD = P_REC_STATUS_CD OR NULL), ORDER BY ENTRY_DATE_TIME DESC,
    -- CSTMS_WS_ID, PORT_CD, MFST_TYPE; POST-QUERY mark of VSSL_CNTNRS. SPSS7501 PU CALL_LOV_XRAY_CNTNR: R = :GLOBAL.CNTNR_MRK.
    FUNCTION LOV_XRAY_STATION_CNTNRS (P_WS_ITEM     IN VARCHAR2,
                                      P_STATUS_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_ws     VARCHAR2 (40) := BIND_VARIABLE (P_WS_ITEM);
       v_status VARCHAR2 (40) := BIND_VARIABLE (P_STATUS_ITEM);
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk d, vc.cntnr_mrk r, x.mfst_nbr, ' || HIJRI_TEXT_SQL ('x.mfst_dt') || ' mfst_dt,'
              || ' x.cntnr_seq, TO_CHAR(x.entry_date_time, (SELECT FORMS_APX.GREGORIAN_DATETIME_FORMAT FROM dual)) entry_date_time,'
              || ' x.xray_scan_id, x.cstms_ws_id'
              || ' FROM xray_cntnr_inspcts x, vssl_cntnrs vc'
              || ' WHERE vc.port_cd = x.port_cd AND vc.mfst_type = x.mfst_type AND vc.mfst_nbr = x.mfst_nbr'
              || ' AND vc.mfst_dt = x.mfst_dt AND vc.cntnr_seq = x.cntnr_seq'
              || ' AND (x.cstms_ws_id = ' || v_ws || ' OR ' || v_ws || ' IS NULL)'
              || ' AND (x.rec_status_cd = ' || v_status || ' OR ' || v_status || ' IS NULL)'
              || ' ORDER BY x.entry_date_time DESC, x.cstms_ws_id, x.port_cd, x.mfst_type';
    END LOV_XRAY_STATION_CNTNRS;

    -- Source: LOV form LOV_CNTNR_DATA_CMPLT (SPSS7501 PU DISP_COMPLETE_CNTNRS_SCREEN), block VSSL_CNTNR_INSPCTS: the
    -- last inspection (X-ray, result 4 "re-inspect", reason 2 "incomplete data") of a container in the period
    -- CONTROL_BLK FROM / TO_INSPCT_DATE, with a delivery order of a declaration, X-rayed in the building of the station
    -- P_WS_ID; POST-QUERY mark, declaration, BL number, declaration date, last X-ray date. R = D = CNTNR_MRK.
    FUNCTION LOV_CNTNR_DATA_CMPLT (P_FROM_DATE_ITEM IN VARCHAR2,
                                   P_TO_DATE_ITEM   IN VARCHAR2,
                                   P_WS_ITEM        IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'k.cntnr_mrk d, k.cntnr_mrk r, k.cntnr_mrk, vci.mfst_nbr, ' || HIJRI_TEXT_SQL ('vci.mfst_dt')
              || ' mfst_dt, k.dcltn_isn, ' || HIJRI_TEXT_SQL ('dc.dcltn_dt') || ' dcltn_dt, '
              -- 048: a subquery is no column name, so not through HIJRI_TEXT_SQL (DBMS_ASSERT, ORA-44004)
              || 'TO_CHAR((SELECT MAX(l.inspct_actn_date) FROM vssl_cntnr_inspcts l WHERE l.port_cd = vci.port_cd'
              || ' AND l.mfst_type = vci.mfst_type AND l.mfst_nbr = vci.mfst_nbr AND l.mfst_dt = vci.mfst_dt'
              || ' AND l.cntnr_seq = vci.cntnr_seq AND l.inspct_actn_cd = 1 AND l.inspct_result_cd = 4),'
              || ' (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual))'
              || ' last_inspct_dt, vb.bl_nbr'
              || ' FROM vssl_cntnr_inspcts vci,'
              || ' (SELECT DISTINCT a.port_cd, a.mfst_type, a.mfst_nbr, a.mfst_dt, a.cntnr_seq, a.cntnr_mrk, c.mfst_port_cd,'
              || ' b.bl_seq, d.dcltn_isn, d.port_cd dcltn_port_cd'
              || ' FROM vssl_cntnrs a, vssl_bl_items b, sea_dlvy_items c, sea_dlvy_orders d, xray_cntnr_inspcts e'
              || ' WHERE a.port_cd = b.port_cd AND a.mfst_type = b.mfst_type AND a.mfst_nbr = b.mfst_nbr AND a.mfst_dt = b.mfst_dt'
              || ' AND a.cntnr_seq = b.cntnr_seq AND b.port_cd = c.mfst_port_cd AND b.mfst_type = c.mfst_type'
              || ' AND b.mfst_nbr = c.mfst_nbr AND b.mfst_dt = c.mfst_dt AND b.bl_seq = c.bl_seq AND b.item_seq = c.item_seq'
              || ' AND c.port_cd = d.port_cd AND c.shpg_agnt_nbr = d.shpg_agnt_nbr AND c.do_nbr = d.do_nbr'
              || ' AND c.do_iss_dt = d.do_iss_dt AND d.dcltn_isn IS NOT NULL'
              || ' AND e.port_cd = a.port_cd AND e.mfst_type = a.mfst_type AND e.mfst_nbr = a.mfst_nbr'
              || ' AND e.mfst_dt = a.mfst_dt AND e.cntnr_seq = a.cntnr_seq'
              || ' AND ' || BIND_VARIABLE (P_WS_ITEM) || ' IN (SELECT xs.cstms_ws_id FROM xray_customs_stations xs'
              || ' WHERE EXISTS (SELECT 1 FROM xray_customs_stations ys WHERE ys.xray_building_host = xs.xray_building_host'
              || ' AND ys.cstms_ws_id = e.cstms_ws_id))) k, vssl_bls vb, declarations dc'
              || ' WHERE k.port_cd = vci.port_cd AND k.mfst_type = vci.mfst_type AND k.mfst_nbr = vci.mfst_nbr'
              || ' AND k.mfst_dt = vci.mfst_dt AND k.cntnr_seq = vci.cntnr_seq'
              || ' AND vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 4 AND vci.reinspct_rsns = 2'
              || ' AND vci.inspct_actn_date BETWEEN ' || HIJRI_DATE_SQL (P_FROM_DATE_ITEM) || ' AND ' || HIJRI_DATE_SQL (P_TO_DATE_ITEM)
              || ' AND vci.inspct_actn_seq = (SELECT MAX(x.inspct_actn_seq) FROM vssl_cntnr_inspcts x'
              || ' WHERE x.port_cd = vci.port_cd AND x.mfst_type = vci.mfst_type AND x.mfst_nbr = vci.mfst_nbr'
              || ' AND x.mfst_dt = vci.mfst_dt AND x.cntnr_seq = vci.cntnr_seq)'
              || ' AND vb.port_cd (+) = k.mfst_port_cd AND vb.mfst_type (+) = k.mfst_type AND vb.mfst_nbr (+) = k.mfst_nbr'
              || ' AND vb.mfst_dt (+) = k.mfst_dt AND vb.bl_seq (+) = k.bl_seq'
              || ' AND dc.port_cd (+) = k.dcltn_port_cd AND dc.dcltn_isn (+) = k.dcltn_isn'
              || ' ORDER BY vci.inspct_actn_date DESC';
    END LOV_CNTNR_DATA_CMPLT;

    -- Source: LOV form LOV_CNTNR_TRNST_DATA (SPSS7501 PU DISP_CMPLT_CNTNRS_TRNST), block VSSL_CNTNR_INSPCTS: the last
    -- X-ray (result 4, reason 2) in the period of a container of port P_PORT_CD carrying a transit shipment
    -- (TRNST_SHPMNTS); POST-QUERY as LOV_CNTNR_DATA_CMPLT. R = :GLOBAL.CNTNR_MRK (+ :GLOBAL.EXCEPTION_RESULT_4 := 1).
    FUNCTION LOV_CNTNR_TRNST_DATA (P_PORT_ITEM      IN VARCHAR2,
                                   P_FROM_DATE_ITEM IN VARCHAR2,
                                   P_TO_DATE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk d, vc.cntnr_mrk r, vc.cntnr_mrk, vci.mfst_nbr, ' || HIJRI_TEXT_SQL ('vci.mfst_dt')
              || ' mfst_dt, '
              -- 048: a subquery is no column name, so not through HIJRI_TEXT_SQL (DBMS_ASSERT, ORA-44004)
              || 'TO_CHAR((SELECT MAX(l.inspct_actn_date) FROM vssl_cntnr_inspcts l WHERE l.port_cd = vci.port_cd'
              || ' AND l.mfst_type = vci.mfst_type AND l.mfst_nbr = vci.mfst_nbr AND l.mfst_dt = vci.mfst_dt'
              || ' AND l.cntnr_seq = vci.cntnr_seq AND l.inspct_actn_cd = 1 AND l.inspct_result_cd = 4),'
              || ' (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual))'
              || ' last_inspct_dt'
              || ' FROM vssl_cntnr_inspcts vci, vssl_cntnrs vc'
              || ' WHERE vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr'
              || ' AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq'
              || ' AND vci.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 4 AND vci.reinspct_rsns = 2'
              || ' AND vci.inspct_actn_date BETWEEN ' || HIJRI_DATE_SQL (P_FROM_DATE_ITEM) || ' AND ' || HIJRI_DATE_SQL (P_TO_DATE_ITEM)
              || ' AND vci.inspct_actn_seq = (SELECT MAX(x.inspct_actn_seq) FROM vssl_cntnr_inspcts x'
              || ' WHERE x.port_cd = vci.port_cd AND x.mfst_type = vci.mfst_type AND x.mfst_nbr = vci.mfst_nbr'
              || ' AND x.mfst_dt = vci.mfst_dt AND x.cntnr_seq = vci.cntnr_seq AND x.inspct_actn_cd = 1)'
              || ' AND EXISTS (SELECT 1 FROM vssl_bl_items b, xray_cntnr_inspcts e, trnst_shpmnts ts'
              || ' WHERE b.port_cd = vci.port_cd AND b.mfst_type = vci.mfst_type AND b.mfst_nbr = vci.mfst_nbr'
              || ' AND b.mfst_dt = vci.mfst_dt AND b.cntnr_seq = vci.cntnr_seq'
              || ' AND b.mfst_type = ts.vssl_mfst_type AND b.mfst_nbr = ts.vssl_mfst_nbr AND b.mfst_dt = ts.vssl_mfst_dt'
              || ' AND b.bl_seq = ts.vssl_bl_seq'
              || ' AND e.port_cd = vci.port_cd AND e.mfst_type = vci.mfst_type AND e.mfst_nbr = vci.mfst_nbr'
              || ' AND e.mfst_dt = vci.mfst_dt AND e.cntnr_seq = vci.cntnr_seq)'
              || ' ORDER BY vci.inspct_actn_date DESC';
    END LOV_CNTNR_TRNST_DATA;

    -- Source: LOV form LOV_CNTNR_BZMS_DATA (SPSS7501 PU DISP_CMPLT_CNTNRS_BZMS), block VSSL_CNTNR_INSPCTS: the
    -- LOV_CNTNR_TRNST_DATA query with BZMS_VSSL_BLS (deposit areas) in place of TRNST_SHPMNTS. Port: WHEN-NEW-FORM-INSTANCE
    -- replaces P_PORT_CD with NVL(GNRL.GET_CUSTOMS_SETTING('PORT_CD', 999), 0). POST-QUERY columns: ENTRY_TICKET_REF
    -- (DCLTN_ISN, "entry note") and BL_NBR of the first BL with a BZMS row (Forms SELECT DISTINCT INTO returns nothing
    -- for two BLs - SUGGESTION), last inspection date, CSTMS_WS_ID of the newest XRAY_CNTNR_INSPCTS row.
    FUNCTION LOV_CNTNR_BZMS_DATA (P_FROM_DATE_ITEM IN VARCHAR2,
                                  P_TO_DATE_ITEM   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vc.cntnr_mrk d, vc.cntnr_mrk r, vc.cntnr_mrk, vci.mfst_nbr, ' || HIJRI_TEXT_SQL ('vci.mfst_dt')
              || ' mfst_dt,'
              || ' (SELECT MAX(ts.entry_ticket_ref) KEEP (DENSE_RANK LAST ORDER BY ts.insert_date)'
              || ' FROM vssl_bl_items b, bzms_vssl_bls ts WHERE b.port_cd = vci.port_cd AND b.mfst_type = vci.mfst_type'
              || ' AND b.mfst_nbr = vci.mfst_nbr AND b.mfst_dt = vci.mfst_dt AND b.cntnr_seq = vci.cntnr_seq'
              || ' AND ts.port_cd = b.port_cd AND ts.mfst_type = b.mfst_type AND ts.mfst_nbr = b.mfst_nbr'
              || ' AND ts.mfst_dt = b.mfst_dt AND ts.bl_seq = b.bl_seq) dcltn_isn,'
              || ' TO_CHAR((SELECT MAX(l.inspct_actn_date) FROM vssl_cntnr_inspcts l WHERE l.port_cd = vci.port_cd'
              || ' AND l.mfst_type = vci.mfst_type AND l.mfst_nbr = vci.mfst_nbr AND l.mfst_dt = vci.mfst_dt'
              || ' AND l.cntnr_seq = vci.cntnr_seq AND l.inspct_actn_cd = 1 AND l.inspct_result_cd = 4),'
              || ' (SELECT FORMS_APX.HIJRI_DATE_FORMAT FROM dual)) last_inspct_dt,'
              || ' (SELECT MIN(vb.bl_nbr) KEEP (DENSE_RANK FIRST ORDER BY vb.bl_seq)'
              || ' FROM vssl_bl_items b, vssl_bls vb WHERE b.port_cd = vci.port_cd AND b.mfst_type = vci.mfst_type'
              || ' AND b.mfst_nbr = vci.mfst_nbr AND b.mfst_dt = vci.mfst_dt AND b.cntnr_seq = vci.cntnr_seq'
              || ' AND vb.port_cd = b.port_cd AND vb.mfst_type = b.mfst_type AND vb.mfst_nbr = b.mfst_nbr'
              || ' AND vb.mfst_dt = b.mfst_dt AND vb.bl_seq = b.bl_seq'
              || ' AND EXISTS (SELECT 1 FROM bzms_vssl_bls t2 WHERE t2.port_cd = b.port_cd AND t2.mfst_type = b.mfst_type'
              || ' AND t2.mfst_nbr = b.mfst_nbr AND t2.mfst_dt = b.mfst_dt AND t2.bl_seq = b.bl_seq)) bl_nbr,'
              || ' (SELECT MAX(xr.cstms_ws_id) KEEP (DENSE_RANK LAST ORDER BY xr.entry_date_time)'
              || ' FROM xray_cntnr_inspcts xr WHERE xr.port_cd = vci.port_cd AND xr.mfst_type = vci.mfst_type'
              || ' AND xr.mfst_nbr = vci.mfst_nbr AND xr.mfst_dt = vci.mfst_dt AND xr.cntnr_seq = vci.cntnr_seq) cstms_ws_id'
              || ' FROM vssl_cntnr_inspcts vci, vssl_cntnrs vc'
              || ' WHERE vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr'
              || ' AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq'
              || ' AND vci.port_cd = (SELECT NVL(gnrl.get_customs_setting(''PORT_CD'', 999), 0) FROM dual)'
              || ' AND vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 4 AND vci.reinspct_rsns = 2'
              || ' AND vci.inspct_actn_date BETWEEN ' || HIJRI_DATE_SQL (P_FROM_DATE_ITEM) || ' AND ' || HIJRI_DATE_SQL (P_TO_DATE_ITEM)
              || ' AND vci.inspct_actn_seq = (SELECT MAX(x.inspct_actn_seq) FROM vssl_cntnr_inspcts x'
              || ' WHERE x.port_cd = vci.port_cd AND x.mfst_type = vci.mfst_type AND x.mfst_nbr = vci.mfst_nbr'
              || ' AND x.mfst_dt = vci.mfst_dt AND x.cntnr_seq = vci.cntnr_seq AND x.inspct_actn_cd = 1)'
              || ' AND EXISTS (SELECT 1 FROM vssl_bl_items b, xray_cntnr_inspcts e, bzms_vssl_bls ts'
              || ' WHERE b.port_cd = vci.port_cd AND b.mfst_type = vci.mfst_type AND b.mfst_nbr = vci.mfst_nbr'
              || ' AND b.mfst_dt = vci.mfst_dt AND b.cntnr_seq = vci.cntnr_seq'
              || ' AND b.mfst_type = ts.mfst_type AND b.mfst_nbr = ts.mfst_nbr AND b.mfst_dt = ts.mfst_dt'
              || ' AND b.bl_seq = ts.bl_seq'
              || ' AND e.port_cd = vci.port_cd AND e.mfst_type = vci.mfst_type AND e.mfst_nbr = vci.mfst_nbr'
              || ' AND e.mfst_dt = vci.mfst_dt AND e.cntnr_seq = vci.cntnr_seq)'
              || ' ORDER BY vci.inspct_actn_date DESC';
    END LOV_CNTNR_BZMS_DATA;

    FUNCTION MANUAL_INSPECTION_REASONS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'r.reson_cd d, r.reson_cd r, r.reson_desc'
              || ' FROM manual_inspct_resons r WHERE r.status = 1 ORDER BY r.order_by_col';
    END MANUAL_INSPECTION_REASONS;

    FUNCTION MANUAL_INSPECTION_SUB_REASONS (P_REASON_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_reason VARCHAR2 (40) := BIND_VARIABLE (P_REASON_ITEM);
    BEGIN
       RETURN    c_lov_select || 's.sub_reson_cd d, s.sub_reson_cd r, s.reson_desc'
              || ' FROM manual_insp_sub_rsns s WHERE s.reson_cd = ' || v_reason || ' AND s.status = 1'
              || ' ORDER BY s.order_by_col';
    END MANUAL_INSPECTION_SUB_REASONS;

    FUNCTION LOV_BROKER_DECLARATIONS (P_PORT_ITEM       IN VARCHAR2,
                                      P_DCLTN_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'd.dcltn_nbr d, d.dcltn_nbr r, d.dcltn_isn, '
              || HIJRI_TEXT_SQL ('d.dcltn_dt') || ' dcltn_dt, dt.type_name, ds.dcltn_sta_desc,'
              || ' NVL(imp.arbc_impr_name, ''غير معروف'') impr_name'
              || ' FROM declarations d, dcltn_types dt, dcltn_status ds, importers imp'
              || ' WHERE d.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND d.dcltn_type_cd = NVL(' || BIND_VARIABLE (P_DCLTN_TYPE_ITEM) || ', d.dcltn_type_cd)'
              || ' AND (NVL(d.dec_dhl, 0) = 1 OR d.dcltn_sta_cd = d.dcltn_sta_cd)'
              || ' AND dt.type_id (+) = d.dcltn_type_cd'
              || ' AND ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd'
              || ' AND imp.port_cd (+) = d.port_cd'
              || ' AND imp.impr_nbr (+) = CASE WHEN d.dcltn_type_cd IN (1, 2) THEN d.impr_nbr ELSE d.agent_nbr END'
              || ' ORDER BY d.dcltn_dt DESC, d.dcltn_nbr DESC';
    END LOV_BROKER_DECLARATIONS;

    -- SPSS8195 (version 039): vessels of every port (SHIPS_CD), DISTINCT - one ship code per port
    FUNCTION LOV_SHIP_NAMES_ALL_PORTS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    'SELECT DISTINCT shp.vssl_arbc_name d, shp.vssl_arbc_name r, shp.imo_cd, shp.ntly_ctry_cd, c.crty_arbc_name'
              || ' FROM ships_cd shp, countries c'
              || ' WHERE c.ctry_cd (+) = shp.ntly_ctry_cd AND shp.vssl_arbc_name IS NOT NULL'
              || ' ORDER BY 1';
    END LOV_SHIP_NAMES_ALL_PORTS;

    FUNCTION LOV_SHIP_IMO_ALL_PORTS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    'SELECT DISTINCT shp.imo_cd d, shp.imo_cd r, shp.vssl_arbc_name, shp.ntly_ctry_cd, c.crty_arbc_name'
              || ' FROM ships_cd shp, countries c'
              || ' WHERE c.ctry_cd (+) = shp.ntly_ctry_cd AND shp.imo_cd IS NOT NULL'
              || ' ORDER BY 1';
    END LOV_SHIP_IMO_ALL_PORTS;

    -- SPSS8200 (version 040): import vessel manifests of the voyage source port (LOV form LOV_VSSL_MFSTS, type 1)
    FUNCTION LOV_TRANSFER_VSSL_MFSTS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'vm.mfst_nbr d, vm.mfst_nbr r, ' || HIJRI_TEXT_SQL ('vm.mfst_dt') || ' mfst_dt,'
              || ' vm.ship_cd, shp.vssl_arbc_name, vm.vyg_nbr, vm.shpg_agnt_nbr, shag.agnt_arbc_name,'
              || ' ' || HIJRI_TEXT_SQL ('vm.arrvl_dt') || ' arrvl_dt, ' || HIJRI_TEXT_SQL ('vm.unld_dt') || ' unld_dt'
              || ' FROM vssl_mfsts vm, ships shp, shpg_agnts shag'
              || ' WHERE vm.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM) || ' AND vm.mfst_type = 1'
              || ' AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'
              || ' AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr'
              || ' ORDER BY vm.mfst_dt DESC, vm.mfst_nbr DESC';
    END LOV_TRANSFER_VSSL_MFSTS;

    -- SPSS8250 (version 042): delivery orders of the port and the shipping agent (LOV form LOV_SEA_DLVY_ORDERS)
    FUNCTION LOV_SEA_DELIVERY_ORDERS (P_PORT_ITEM         IN VARCHAR2,
                                      P_DEFAULT_PORT_ITEM IN VARCHAR2,
                                      P_AGENT_ITEM        IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'sdo.do_nbr d, sdo.do_nbr r, ' || HIJRI_TEXT_SQL ('sdo.do_iss_dt') || ' do_iss_dt,'
              || ' l_bo.owner_name, sdo.shpg_agnt_nbr, shag.agnt_arbc_name'
              || ' FROM sea_dlvy_orders sdo, bl_owners l_bo, shpg_agnts shag'
              || ' WHERE sdo.port_cd = NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', ' || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || ')'
              || ' AND sdo.shpg_agnt_nbr = ' || BIND_VARIABLE (P_AGENT_ITEM)
              || ' AND l_bo.port_cd (+) = sdo.mfst_port_cd AND l_bo.mfst_type (+) = sdo.mfst_type'
              || ' AND l_bo.mfst_nbr (+) = sdo.mfst_nbr AND l_bo.mfst_dt (+) = sdo.mfst_dt'
              || ' AND l_bo.owner_nbr (+) = sdo.owner_nbr'
              || ' AND shag.shpg_agnt_nbr (+) = sdo.shpg_agnt_nbr'
              || ' ORDER BY sdo.do_iss_dt DESC, sdo.do_nbr DESC';
    END LOV_SEA_DELIVERY_ORDERS;

    -- SPSS8311 (version 043): tariff chapters (LOV form LOV_TARRIF_CHAPTER)
    FUNCTION LOV_TARIFF_CHAPTERS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'tc.chpt_code d, tc.chpt_code r, tc.chpt_arbc_desc FROM tariff_chapters tc'
              || ' ORDER BY tc.chpt_code';
    END LOV_TARIFF_CHAPTERS;

    -- SPSS8311 (version 043): tariff items of the chapter item (LOV form LOV_HARM_TARIFF with P_CHPT_CODE)
    FUNCTION LOV_CHAPTER_HARMONIZED_TARIFF (P_CHAPTER_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ht.hrmnzd_code d, ht.hrmnzd_code r, ht.item_arbc_desc, ht.chpt_code'
              || ' FROM harmonized_tariff ht'
              || ' WHERE ht.chpt_code = NVL(' || BIND_VARIABLE (P_CHAPTER_ITEM) || ', ht.chpt_code)'
              || ' ORDER BY ht.hrmnzd_code';
    END LOV_CHAPTER_HARMONIZED_TARIFF;

    -- =========================================================================
    -- DECLARATIONS (SPSS8801, version 051)
    -- =========================================================================
    FUNCTION LOV_DECLARATION_STATUSES (P_DECLARATION_TYPE IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'ds.dcltn_sta_cd d, ds.dcltn_sta_cd r, ds.dcltn_sta_desc'
              || ' FROM dcltn_status ds'
              || ' WHERE ds.dcltn_type_cd = NVL(' || CASE WHEN P_DECLARATION_TYPE IS NULL THEN 'NULL'
                                                          ELSE DBMS_ASSERT.ENQUOTE_LITERAL (P_DECLARATION_TYPE) END
              || ', ds.dcltn_type_cd)'
              || ' ORDER BY ds.dcltn_type_cd, ds.dcltn_sta_cd';
    END LOV_DECLARATION_STATUSES;

    FUNCTION LOV_DECLARATION_GROUPS (P_USER_ITEM      IN VARCHAR2,
                                     P_USER_TYPE_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_user VARCHAR2 (100) := BIND_VARIABLE (P_USER_ITEM);
       v_type VARCHAR2 (100) := BIND_VARIABLE (P_USER_TYPE_ITEM);
    BEGIN
       RETURN    c_lov_select || 'dg.grp_id d, dg.grp_id r, dg.grp_name'
              || ' FROM dcltn_grps dg'
              || ' WHERE ' || v_user || ' IN (SELECT ur.user_id FROM sc_user_roles ur WHERE ur.role_id = ''DCLN_R69'')'
              || ' OR (' || v_type || ' = 1 AND (dg.mgr_id = ' || v_user || ' OR dg.deputy_mgr_id = ' || v_user || '))'
              || ' OR (' || v_type || ' IN (1, 2) AND (dg.grp_id IN (SELECT gs.grp_id FROM dcltn_grp_shifts gs'
              || ' WHERE gs.manger = ' || v_user || ' OR gs.deputy_mgr_id = ' || v_user || ')'
              || ' OR dg.mgr_id = ' || v_user || ' OR dg.deputy_mgr_id = ' || v_user || '))'
              || ' OR ' || v_type || ' = 0'
              || ' ORDER BY dg.grp_id';
    END LOV_DECLARATION_GROUPS;

    FUNCTION LOV_PORT_DECLARATION_GROUPS (P_PORT_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'dg.grp_name d, TO_CHAR(dg.grp_id) r'
              || ' FROM dcltn_grps dg'
              || ' WHERE dg.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' ORDER BY dg.grp_id';
    END LOV_PORT_DECLARATION_GROUPS;

    FUNCTION LOV_CONTRACTOR_DISCHARGE_AREAS (P_PORT_ITEM       IN VARCHAR2,
                                             P_CONTRACTOR_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'TO_CHAR(da.dschrg_area_cd) d, TO_CHAR(da.dschrg_area_cd) r, da.dschrg_area_aname'
              || ' FROM discharge_areas da, port_cntrctr_dschrg_areas pcda'
              || ' WHERE pcda.port_cd = ' || BIND_VARIABLE (P_PORT_ITEM)
              || ' AND pcda.port_cntrctr_cd = ' || BIND_VARIABLE (P_CONTRACTOR_ITEM)
              || ' AND da.port_cd = pcda.port_cd AND da.dschrg_area_cd = pcda.dschrg_area_cd'
              || ' AND da.dschrg_area_status = 1'
              || ' ORDER BY da.dschrg_area_cd';
    END LOV_CONTRACTOR_DISCHARGE_AREAS;

    FUNCTION LOV_BROKERS (P_PORT_ITEM         IN VARCHAR2,
                          P_DEFAULT_PORT_ITEM IN VARCHAR2,
                          P_LIC_TYPE_ITEM     IN VARCHAR2,
                          P_IMPR_ITEM         IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (400) := 'NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', ' || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || ')';
       v_type VARCHAR2 (200) := BIND_VARIABLE (P_LIC_TYPE_ITEM);
       -- version 057: P_IMPR_ITEM optional (SPSS8958 has no importer item): no importer = every broker of the port
       v_impr VARCHAR2 (200) := CASE WHEN P_IMPR_ITEM IS NULL THEN 'NULL' ELSE BIND_VARIABLE (P_IMPR_ITEM) END;
    BEGIN
       RETURN    c_lov_select || 'TO_CHAR(bm.lic_nbr) d, TO_CHAR(bm.lic_nbr) r, bm.brkr_name, bm.lic_type'
              || ' FROM brkr_mstr bm'
              || ' WHERE (bm.port_cd = ' || v_port || ' OR bm.port_cd = 99)'
              || ' AND bm.lic_type = NVL(' || v_type || ', bm.lic_type)'
              || ' AND (' || v_impr || ' IS NULL OR (bm.port_cd, bm.lic_type, bm.lic_nbr) IN'
              || ' (SELECT bi.port_cd_brkr, bi.lic_type, bi.lic_nbr FROM brkimps bi'
              || ' WHERE bi.port_cd = ' || v_port || ' AND bi.impr_nbr = ' || v_impr || '))'
              || ' ORDER BY bm.lic_nbr';
    END LOV_BROKERS;

    FUNCTION LOV_BROKER_IMPORTERS (P_PORT_ITEM         IN VARCHAR2,
                                   P_DEFAULT_PORT_ITEM IN VARCHAR2,
                                   P_LIC_TYPE_ITEM     IN VARCHAR2,
                                   P_LIC_NBR_ITEM      IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (400) := 'NVL(' || BIND_VARIABLE (P_PORT_ITEM) || ', ' || BIND_VARIABLE (P_DEFAULT_PORT_ITEM) || ')';
       v_type VARCHAR2 (200) := BIND_VARIABLE (P_LIC_TYPE_ITEM);
       v_nbr  VARCHAR2 (200) := BIND_VARIABLE (P_LIC_NBR_ITEM);
    BEGIN
       RETURN    c_lov_select || 'TO_CHAR(im.impr_nbr) d, TO_CHAR(im.impr_nbr) r, im.arbc_impr_name'
              || ' FROM importers im'
              || ' WHERE im.port_cd = ' || v_port
              || ' AND (' || v_type || ' IS NULL OR ' || v_nbr || ' IS NULL OR im.impr_nbr IN'
              || ' (SELECT bi.impr_nbr FROM brkimps bi WHERE bi.port_cd = ' || v_port
              || ' AND bi.lic_type = ' || v_type || ' AND bi.lic_nbr = ' || v_nbr || '))'
              || ' ORDER BY im.impr_nbr';
    END LOV_BROKER_IMPORTERS;

    FUNCTION LOV_DIRECTION_DECLARATIONS (P_PORT_ITEM      IN VARCHAR2,
                                         P_DIRECTION_ITEM IN VARCHAR2)
       RETURN VARCHAR2
    IS
       v_port VARCHAR2 (200) := BIND_VARIABLE (P_PORT_ITEM);
       v_dir  VARCHAR2 (200) := 'NVL(' || BIND_VARIABLE (P_DIRECTION_ITEM) || ', ''0'')';
    BEGIN
       RETURN    c_lov_select || 'TO_CHAR(d.dcltn_nbr) d, TO_CHAR(d.dcltn_nbr) r, TO_CHAR(d.dcltn_isn) dcltn_isn, '
              || HIJRI_TEXT_SQL ('d.dcltn_dt') || ' dcltn_dt, dt.type_name, ds.dcltn_sta_desc,'
              || ' NVL(imp.arbc_impr_name, ''غير معروف'') impr_name'
              || ' FROM declarations d, dcltn_types dt, dcltn_status ds, importers imp'
              || ' WHERE d.port_cd = NVL(' || v_port || ', d.port_cd)'
              || ' AND ((' || v_dir || ' = ''1'' AND d.dcltn_type_cd IN (1, 2))'
              || ' OR (' || v_dir || ' = ''2'' AND d.dcltn_type_cd IN (3, 4, 5, 6))'
              || ' OR ' || v_dir || ' NOT IN (''1'', ''2''))'
              || ' AND dt.type_id (+) = d.dcltn_type_cd'
              || ' AND ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd'
              || ' AND imp.port_cd (+) = d.port_cd'
              || ' AND imp.impr_nbr (+) = CASE WHEN d.dcltn_type_cd IN (1, 2) THEN d.impr_nbr ELSE d.agent_nbr END'
              || ' ORDER BY d.dcltn_dt DESC, d.dcltn_nbr DESC';
    END LOV_DIRECTION_DECLARATIONS;

    -- Source: SPSS8953 LOV form LOV_INSPECTORS (see the spec, version 055)
    FUNCTION LOV_INSPECTORS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'u.user_id d, u.user_id r, MAX(u.usr_aname) usr_aname FROM sc_users u'
              || ' WHERE EXISTS (SELECT 1 FROM insptr_grps g WHERE g.user_id = u.user_id AND g.rec_status = 1)'
              || ' GROUP BY u.user_id'
              || ' ORDER BY u.user_id';
    END LOV_INSPECTORS;

    -- Source: SPSS8957 PU DCLTN_STA (see the spec, version 056)
    FUNCTION LOV_DECLARATION_STATUS_NAMES (P_DECLARATION_TYPE IN VARCHAR2,
                                           P_STATUS_CODES     IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
    BEGIN
       -- version 058: P_STATUS_CODES digits and commas only (a fixed list written by the generator)
       IF P_STATUS_CODES IS NOT NULL AND NOT REGEXP_LIKE (P_STATUS_CODES, '^[0-9]+(,[0-9]+)*$') THEN
          RAISE_APPLICATION_ERROR (-20001, 'LOV_DECLARATION_STATUS_NAMES: wrong P_STATUS_CODES');
       END IF;
       RETURN    c_lov_select || 'DISTINCT ds.dcltn_sta_desc d, TO_CHAR(ds.dcltn_sta_cd) r FROM dcltn_status ds'
              || ' WHERE ds.dcltn_type_cd = ' || DBMS_ASSERT.ENQUOTE_LITERAL (P_DECLARATION_TYPE)
              || CASE WHEN P_STATUS_CODES IS NOT NULL THEN ' AND ds.dcltn_sta_cd IN (' || P_STATUS_CODES || ')' END
              || ' ORDER BY ds.dcltn_sta_desc';
    END LOV_DECLARATION_STATUS_NAMES;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT LOV_APX.PKG_VERSION FROM dual;)
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

END LOV_APX;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR).
-- CUSTOMS = parsing schema of the APEX application: APEX needs the direct grant.
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM LOV_APX FOR LIB_APX_USR.LOV_APX;

GRANT EXECUTE ON LIB_APX_USR.LOV_APX TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.LOV_APX TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.LOV_APX TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.LOV_APX TO CUSTOMS;
