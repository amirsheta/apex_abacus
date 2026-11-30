# SPSS2120 – working design notes (phase 1, 2026-11-30)

Working file (not a deliverable). Feeds analysis/SPSS2120/*.md, plsql/SPSS2120/*, scripts/gen_apex_spss2120.py.
Source dumps (scratch, regenerable): work/SPSS2120/items.json (items of the 5 data blocks).

## User decisions (2026-11-30)
- Layout: page 2120 = read-only manifest header VSSL_MFSTS + Tabs Container CG$M_TAB_1 with 4 READ-ONLY IGs
  (VSSL_BLS, VSSL_CNTNRS, VSSL_BL_ITEMS, BL_OWNER). Row link / Add button opens a MODAL FORM dialog per block:
  212002 VSSL_BLS (with CG$TAB_1 sub-tabs), 212003 VSSL_CNTNRS, 212004 VSSL_BL_ITEMS, 212005 BL_OWNER.
- Two phases. Phase 1 = manifest choice + 4 blocks (queries, validations, LOVs, PRE/POST DML, read-only rules).
  Phase 2 = EXEC_FUNS / ADJ_FUNS functions (27 codes), LOV-form dialogs, X-ray, EDI timer.

## Technical decisions
- App 203530, page group SPSS (8110000000010), ids: nid base '8'+page+'0' (2120 -> 821200..., 212002 -> 82120020...),
  shared base 82120. Pages 2120 / 212001 exist in 202530 (IMPR2120) -> same prefix trick as SPSS2110.
- f345 SCREEN ENTRY RESET: clears P0_PAGE_PK + all page items when the page is entered from a page other than itself /
  its 01 page. Child dialogs 212002-5 get After Header process `G_LAST_PAGE KEEP` (:G_LAST_PAGE := 2120) like
  IMPR1110 111002 / IMPR1125 112502; page 0 toolbar hidden in dialogs (DA Hide P0_ACTIONS); dialogs read the
  manifest from P0_PAGE_PK (session state survives) -> Before Header loads the header keys into hidden items.
- Callers (SPSS2110 CD20 = OPEN_MFST_DTLS_FRM): Forms params P_MFST_PORT_CD, P_MFST_NBR, P_MFST_DT, P_MFST_TYPE,
  P_MFST_STAT, P_BL_SEQ, P_CRCT_UNLD_PORT, P_MOSAFANEH. SPSS2110.CALL_FUNCTION.open_module passes PAGE items
  P2120_P_MFST_* in the URL -> SCREEN ENTRY RESET clears them. SPSS2120 reads APPLICATION items
  P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT (new, created by this export; P_MFST_TYPE exists from
  SPSS2110) in process PARAMETERS ENTRY and clears them after use. Follow-up: SPSS2110.page_url must set those
  application items (SPSS2110 003) - report to user.
- P_MOSAFANEH (menu param) -> new application item P_MOSAFANEH (menu link). P_BL_SEQ caller filter -> app item P_BL_SEQ.
- Header VSSL_MFSTS: Form region, query only (no insert/update in practice); key ROWID = P0_PAGE_PK. MFST_NBR typed
  (KEY-NEXT-ITEM: 0 -> 18-710, 1 -> EXECUTE_QUERY, >1 -> search dialog 212001 = LOV_VSSL_MFSTS), block WHERE
  MFST_STG_CD <> 1, P_MOSAFANEH=1 -> manifests with a BL STRG_LOC_CD = 3 (Forms subquery correlates VSSL_MFSTS to
  itself = "exists a BL with STRG_LOC_CD 3 anywhere": keep verbatim + SUGGESTION). User type 2: stage 1 refused;
  type 3: stages 1,4,6 refused (VALIDE_REC: Clear_Block + FTF, no message).
- Page 0 CREATE / SAVE on 2120: header is query-only -> no DML process; DELETE -> PRE-DELETE refuses (as SPSS2110).
- Activity key in SPSS2120 = PORT_CD!MFST_TYPE!MFST_NBR!TO_CHAR(MFST_DT,'YYYY-MM-MI')!BL_SEQ (explicit mask, MI =
  minutes as in the Forms code - keep verbatim). Activity 18 subject 4 (BL) types: 1 insert, 2 update, 3 delete,
  5 BL_CRRCT, 6 BL_UNLD_DT, 34/35/48/49/50/63/65/66 functions (phase 2).
- No COMMIT; no SYNCHRONIZE.

## Block VSSL_MFSTS (header) - logic
- POST-QUERY: ship name / nationality (CGFK$QRY_VSSL_MFSTS_VM_SHP_FK), agent name, port name.
- PRE-RECORD -> SETUP_MNSFT_TYPE (visibility by MFST_TYPE) + CHECK_MFST_CNTNRS (containers tab visible when
  SUM(MFST_FRAMES.AGNT_TOT_CNTNRS) > 0; BL_CNTNRS_QTY visible).
- SETUP_MNSFT_TYPE (by MFST_TYPE):
  * 3 oil: tabs CONTAINERS / ITEMS / OWNER hidden; DISABLE_PTROL(TRUE)/DISABLE_IMP(FALSE); BLS OWNER_NBR, OWNR_NM,
    IMPR_NBR hidden; OIL_UNLD_PORT_STA visible+entrable (only for 3).
  * <> 5 and <> 3: tabs 2,3,4 visible; owner/importer visible; IMPR_BUT hidden when ALLOW_BILL_TRANSFORM(21) = 1.
  * IN (2,3,5): CNTNRS SHPMT_TYPE_CD, STRG_LOC_CD hidden; BLS DLVRY_PORT_CD, PORT_NAME, BL_SHPR_NAME, SHPMT_TYPE_CD,
    BL_UNLD_DT, STRG_LOC_CD, PNLTY_STA, IMPR_NBR hidden; BL_OWNER IMPR_NBR / ARBC_IMPR_NAME hidden; labels CTRY_CD
    'بـــلد التفريغ', FRGN_PORT_CD 'ميناء التفريغ'; BL_ITEMS STRG_LOC_CD, DANGER_STA_CD hidden.
    ELSE: ALLOW_TRNFRD_BL (SC_PORT_SETTING 18) = 'N' -> DLVRY_PORT_CD not entrable; labels 'بـــلد الشـحن' /
    'ميناء الشحن'.
  * = 1: DO_NO / DO_DATE visible (else hidden).
  * = 4: STRG_LOC_CD of the 3 blocks not entrable; DLVRY_PORT_CD label 'جمرك المسافنة' + not entrable; BLS tab page
    CG$TAB_PAGE_5 (buyer) hidden.
  * = 5: tabs BLS / ITEMS / OWNER hidden, CONTAINERS visible; CNTNRS SHPMT_TYPE_CD / STRG_LOC_CD hidden.
- WNFI (form): MFST_DT_CHK_DAYS (SC_PORT_SETTING 18, default 15); agent user without P_SHPG_AGNT_NBR -> 18-70 exit;
  caller params set and P_MFST_STAT <= 1 -> 18-810 exit; XRAY items visible when P_MOSAFANEH = 1 OR MFST_TYPE = 2;
  EDI_START_DATE (999); CNTNR_TIME (GNRL.GET_CUSTOMS_SETTING 'CNTNR_TIME',18) = 1 -> OPERATION_YARD_IN/OUT prompts by
  MFST_TYPE 1 / 2 (texts in FORM.WHEN-NEW-FORM-INSTANCE).
- POST-DATABASE-COMMIT: EDI_START_DATE <> 'NULL' -> SEA_SHPMT.DISABLE_MAFAME.

## Block VSSL_BLS - logic (one record; dialog 212002)
- Items: see items.json; tab sub-regions CG$TAB_PAGE_1 ميناء الشحن (FRGN_PORT_CD, PORT_ENG_NAME, OIL_UNLD_PORT_STA,
  CTRY_CD, CRTY_ARBC_NAME, DLVRY_PORT_CD, PORT_NAME, PORT_CNTRCTR_CD, PC_PORT_CNTRCTR_ANAME), _2 اجمالي وزن
  (BL_TOT_KG_WGT, BL_TOT_ITEMS, BL_CNTNRS_QTY), _3 تاريخ التفريغ (BL_UNLD_DT, STRG_LOC_CD, BL_RMRKS, PNLTY_STA,
  BL_STG_CD, BL_STA_CD, APP_NBR, APP_DT, EDI_STA_CD2), _4 نوع البيان (DCLTN_STAT_TYPE, L_DCLTN_ST_DCLTN_STA_DESC,
  DCLTN_ISN, DCLTN_NBR, DCLTN_DT, DO_NO, DO_DATE, STATS_DCLTN_ISN), _5 المشتري (BUYER_*, TONS_QTY, CONS_*,
  BARRELS_QTY, CNCNTRTN_LVL).
- POST-QUERY: OWNR_NM/IMPR_NBR from BL_OWNERS; HAWKMA (customs setting HAWKMA_BLS 21 = 1, STRG_LOC_CD IN 1,2,3,5):
  VALIDATE_HAWKMA -> SUSP_GOV_FLAG 1/2, BILL_TYPE مسافنة / مناطق ايداع; type 1: SHOW_DCLTN (DO + declaration or
  stats declaration), DLVRY_PORT_CD label جمرك الخروج when STRG_LOC_CD = 4 else جمرك التسليم; types 2,3: declaration
  via DCLTN_ISN (DECLARATIONS) or STATS_DCLTN_ISN (STATS_DCLTNS + CG_REF_CODES STATS_TYPE/STATS_STATUS);
  ALLOW_BILL_TRANSFORM=1 and ENDORSEMENT=1 -> ENDORSEMENT locked; contractor name; BL_STA_CD 6 -> FILL_LOAD_PERMIT
  (TRANSHP_ITEMS, labels التصريح/التاريخ), 7 -> FILL_STRG_REQ (BA_STRG_REQ_ITEMS, ' التخزين'/'تاريخه'), 8 or 21-26
  -> FILL_VYG (SHPMTS_TRNFR_MFSTS, 'الرحلة'/'التاريخ'); else APP_NBR / APP_DT hidden; names: agent, delivery port,
  buyer (OIL_BUYERS), country + foreign port (CGFK$QRY_VSSL_BLS_VB_FP_FK; missing -> MSGGETTEXT 78
  'بــــلد الشـحن,مينـاء الشحن').
- WHEN-CREATE-RECORD: agent user -> SHPG_AGNT_NBR := P_SHPG_AGNT_NBR (+ name); else the only frame agent when the
  manifest has one frame; BL_UNLD_DT := header UNLD_DT; DLVRY_PORT_CD := P_CURR_PORT_CD (+ name); type 3 ->
  BL_SHPMT_GNRL_DESC 'بترول'; type <> 5 -> VB_TYPE := MFST_TYPE; type 4 -> STRG_LOC_CD 3, DLVRY_PORT_CD := header
  PORT_CD.
- WHEN-NEW-RECORD-INSTANCE (rules -> flags): DO_SET_2_COLS (X-ray items, P_MOSAFANEH=1 or type 2); DCLTN_ISN /
  STATS_DCLTN_ISN visible; defaults BL_UNLD_DT / DLVRY_PORT_CD for types 1,4; SRCE_SITE; type 2 new -> SHPMT 9;
  type 1 EDI_STA_CD + DLVY_EDI_PENDING (SEA_DLVY_ITEMS/ORDERS EDI 4); type 1: SHPMT_TYPE_CD entrable only when the BL
  has no items; agent user (type 3): agent <> manifest agent -> SHPG_AGNT_NBR locked; BL_STG_CD IN (2,3,6) AND
  BL_STA_CD IN (0,1,21): own BL -> i/u/d (stage 6: no delete), other agent's -> insert only; else insert only;
  same agent as manifest: stage/status out of (2,3,6)/(0,1,21) -> insert only else i/u/d (6 no delete);
  L_DCLTN_ST_DCLTN_STA_DESC hidden. Non-agent users: L_DCLTN... visible when P_JOB_ID = 1; BL_STG_CD = 5 or
  BL_STA_CD NOT IN (0,1,21) -> insert only, else i/u/d. PNLTY_STA entrable when BL_STG_CD <> 5 and GET_EXCEED_BL > 0
  and P_PORT_TYPE <> 2. ITEMS tab visible when SHPMT_TYPE_CD <> 8 and MFST_TYPE <> 3. DECOMP_BLS visible+entrable
  when BL_STG_CD = 6, type 1, BL_TOT_ITEMS > 1, DCLTN_ISN null, BL_RMRKS <> 'بوليصه ناتجه عن الفرز'; BL_RMRKS locked
  when = that text; BL_UNLD_DT locked (except :GLOBAL.BL_UNLD_DT = 1 = function, phase 2); APP_* hidden unless STA
  IN 6,7,8,21; BL_STA_CD 33 + agent user: recompute status (TRANSHP_ITEMS 6, SHPMTS_TRNFR_ITEMS 21/8 by port type,
  BA_STRG_REQ_ITEMS 7, TRNST_SHPMNTS 12, else 1) and set it; EDI manifest + agent user + activity 18-1-15 ->
  query only; BL EDI_STA_CD = 4 or DLVY_EDI_PENDING > 0 -> query only; DCLTN_ISN / STATS_DCLTN_ISN set -> stage 8:
  i/u no delete, else query only. CHOSEN_FUN branches = phase 2.
- WHEN-VALIDATE-RECORD (type 1 only) by SHPMT_TYPE_CD: 1 & 5: CNTNRS >= 1 (18-820), ITEMS >= 1 (18-825),
  ITEMS >= CNTNRS (18-830); 2,3: CNTNRS = 1 (18-835); 4,6,9: CNTNRS = 0 (18-840); 8: >=1, >=1, ITEMS = CNTNRS (18-850).
- PRE-INSERT: P_PORT_TYPE 2 -> FTF; header port <> P_CURR_PORT_CD -> DEST_PORT_CD := P_CURR_PORT_CD; frame of the
  agent: counts by PNLTY_STA 0 / 1 / 2,3 vs AGNT_TOT_BLS / EXCESS_BLS / SHORTAGE_BLS (texts verbatim; any error ->
  FTF silently - WHEN OTHERS); PORT_CNTRCTR_CD null -> 18-406; FRGN_PORT_TYPE_CD := 1; OWNER_NBR null and type <> 3
  -> new BL_OWNERS row (MAX+1, STR.StrFormat name, IMPR_NBR, eng name = name); BL_SEQ := MAX+1; types 2,3 ->
  SHPMT_TYPE_CD 9; HAWKMA.ADD_HAWKMA_BLS_CNTNRS (ret 1 -> info text); activity 18-4-1; enable_mafame.
- PRE-UPDATE: contractor 18-406; enable_mafame; DB PNLTY_STA in 1,2,3 -> 0 refused (text); 0 -> 1/2/3: info text +
  MFST_FRAMES counts moved; owner as PRE-INSERT when CHOSEN_FUN null; activity: GLOBAL.BL_UNLD_DT=1 -> 18-4-6,
  BL_CRRCT=1 -> 18-4-5, CHOSEN_FUN branches (phase 2), else 18-4-2.
- POST-UPDATE: STRG_LOC_CD changed (GLOBAL.BL_STRG_LOC_CD = DB value) and NOT IN (2,4) -> VSSL_BL_ITEMS of the BL
  and (SHPMT_TYPE_CD NOT IN 2,3,5) VSSL_CNTNRS of its items get the new STRG_LOC_CD; journaling off; DISABLE_MAFAME.
- POST-INSERT / POST-DELETE = 3-line SEA_SHPMT.DISABLE_MAFAME (same as BL_OWNER.POST-UPDATE - verify).
- PRE-DELETE / KEY-DELREC: CHECK_PENALITIES_VSS_BILLS (penalties list, refuse); P_PORT_TYPE 2 FTF; frame EDI_STA_CD
  4 -> 18-376; activity 18-4-3; enable_mafame; CGRI$CHK_VSSL_BLS (9 child tables, MSGGETTEXT 5).
- Item validations: BL_SEQ (agent user: CHECK_BL_AGNT < 1 -> 18-860 when new); BL_NBR (no special chars
  * + . , ? ؟ : { } [ ] > < ~ @ # $ % ^ & ( ) _ = -> FTF; unique in manifest 'لا يمكن تكرار الرقم الأصلي للبوليصة
  على نفس المانفيست'; null -> MSGGETTEXT 78 'الرقـم الأصلي'); SHPG_AGNT_NBR (CHK_AGNT_IS_ACTV; own port: frame
  exists 18-985, frame EDI 4 18-374, count >= total 18-870, frame EDI activity + EDI 3 -> 18-373, PNLTY_STA
  entrable; name / FK 'لا يوجد وكيل شحن مسجل بهذا الرقم'); SHPMT_TYPE_CD (type 1: null FTF; frame containers 0 and
  type not in 4,6,9 -> 18-396; 2,3 -> CNTNRS := 1 (18-835 msg), 4,6,9 -> 0 locked; 8 -> locked, ITEMS tab hidden);
  OWNER_NBR (type<>3: name+importer from BL_OWNERS, not found FTF; FK warning); OWNR_NM (owner null: same std name
  exists once -> 18-855 info + OWNER_NBR); IMPR_NBR (type<>3: importer name into OWNR_NM, 18-220); FRGN_PORT_CD
  (FORIEGN_PORTS of CTRY_CD, type 1, status 1); BL_TOT_KG_WGT (type<>3: <=0 18-875, < SUM(items ACTL_WGT) 18-880);
  BL_TOT_ITEMS (type<>3: null/<=0 18-890, < item count 18-287; SHPMT 1 & > 2 -> BL_RMRKS suggestion text; 8 ->
  CNTNRS := ITEMS); BL_CNTNRS_QTY (type<>3: < distinct item containers 18-288); BL_UNLD_DT (Hijri; header UNLD_DT >
  BL date 18-284; |diff| > MFST_DT_CHK_DAYS -> text); STRG_LOC_CD (TRNFR_SRCE_PORT_CD and 4 -> 18-286); PNLTY_STA
  (null FTF; 2 -> BL_STA_CD 11 else 1); CTRY_CD (ALLOW_SHPNG_FROM_SA 'N' -> <> 100, active country, clears port);
  DLVRY_PORT_CD (active SD_PORTS; check: types 1,4 need BL_UNLD_DT and DLVRY_PORT_CD 'لا يكون تاريخ تخزين البوليصة أو
  جمرك التسليم بدون قيمة،راجع المساندة'); PORT_CNTRCTR_CD (null / not active -> 18-406); BUYER_NBR (type 3: required,
  OIL_BUYERS REC_STA 1); TONS_QTY (type 3: > 0); BARRELS_QTY (type 3: <= 0 -> 18-885 message only).
- LOV forms: LOV_VSSL_BLS (BL_SEQ), LOV_FRAME_AGNTS (agents of the frames, own port) / LOV_SHPG_AGNTS 9/2 (other
  port), LOV_BL_OWNERS (owners of the manifest), LOV_IMPR (PORT_CD), LOV_SEA_FRGN_PORTS (country, type 1, status 1),
  LOV_COUNTRIES, PORTS_LOV (status 1), LOV_OIL_BUYERS (port, status 1), contractors (CGFK LOV).

## "Current BL" (Forms :VSSL_BLS.* read by VSSL_CNTNRS / VSSL_BL_ITEMS)
- Page 2120: DA `VSSL_BLS SELECTION CHANGE` sets P2120_BL_SEQ from the selected BL row and refreshes the items grid
  (Page Items to Submit P2120_BL_SEQ -> session state). Items grid = items of P2120_BL_SEQ, all items when null
  (Forms WHERE BL_SEQ = NVL(:VSSL_BLS.BL_SEQ, BL_SEQ)). Dialogs 212003 / 212004 read :P2120_BL_SEQ (session state)
  in their Before Header and load the current BL (BL_NBR, SHPMT_TYPE_CD, STRG_LOC_CD, SHPG_AGNT_NBR, BL_STA_CD,
  XRAY_PLC_TRANSFER n/a) into hidden items P2120nn_BL_*. Adding an item needs a selected BL (Forms: item of the
  current BL) -> message otherwise.

## Block VSSL_CNTNRS - logic (dialog 212003)
- POST-QUERY: agent name, container type name. PRE-RECORD: ADJ_1_COL (INSPCT_REASONS_CD / INSPCT_REASONS open only
  while the stored container has no INSPCT_REASONS_CD; visible when current BL STRG_LOC_CD = 3 or type 2; only when
  P_MOSAFANEH = 1 or type 2).
- WHEN-CREATE-RECORD: agent user -> agent := P_SHPG_AGNT_NBR; else only frame agent; STRG_LOC_CD / SHPMT_TYPE_CD
  copied from the last container (MAX CNTNR_SEQ); type 4 -> STRG_LOC_CD 3; type 1 and current BL SHPMT 8 ->
  EMPTY_BL_SEQ/NBR, SHPMT_TYPE_CD, STRG_LOC_CD, agent from the current BL.
- WHEN-NEW-RECORD-INSTANCE: type 2 new -> SHPMT_TYPE_CD 5; type 1 stored: BL_EDI_PENDING (an item's BL EDI 4),
  DLVY_EDI_PENDING; agent user (type 3), stored container: agent <> manifest agent: (stage IN 2,3,6 or type <> 1)
  and CHECK_CNTNR_BL_STATE > 0: own container -> i/u/d (stage 6 no delete), agent locked; else insert only;
  else insert only. Same agent as manifest: (type 1 and stage NOT IN 2,3,6) or (state = 0 and type 1) -> insert
  only; else i/u/d (stage 6 no delete), type 2 and CHK_EXPORT_CNTNR_OPEN -> insert only. Non-agent users: stage 5
  or state = 0 -> insert only else i/u/d. Type 1: current BL SHPMT 8 -> EMPTY_BL_SEQ/NBR of the container's item,
  GOODS_WT / SHPMT_TYPE_CD / agent locked, STRG_LOC_CD open only if BL STRG_LOC_CD = 3, EMPTY_BL_* visible; else
  open + EMPTY_BL_* hidden. Type 2 stored: items on the container -> no delete; agent rules with "open BL" (stage
  2,3 [2,3,4,6 for non-agent] no declarations) -> query only when none. Type 1 stored: items on the container ->
  SHPMT_TYPE_CD + STRG_LOC_CD locked. EDI manifest + agent user + 18-1-15 -> query only; BL_EDI / DLVY_EDI
  pending -> query only. XRAY_RESULT (STRG_LOC_CD 3, last VSSL_CNTNR_INSPCTS: 5/9 or 0/0 'لم يتم انهاء فحص
  الأشعة', 1/1 'سليمة', 1/2 'مشتبه فيها'; visible when INSPCT_STA_CD = 1). CHOSEN_FUN / GLOBAL.CRRCT_CNTNR = phase 2.
- WHEN-VALIDATE-RECORD + STRG_LOC_CD WVI: SHPMT_TYPE_CD NOT IN (2,3,5) and STRG_LOC_CD IN (2,5) -> 18-308.
- PRE-INSERT: DUP_CNTNR_MRK_ALLOW (param, 0) = 0 -> SEA_SHPMT.CHK_CNTNR_MRK_ENTRY(mark, ARRVL_DT) = 0 -> its text;
  enable_mafame; other port -> DEST_PORT_CD := P_CURR_PORT_CD; CNTNR_SEQ = MAX+1 below 5000 (own port) / from 5001
  (other port); activity 18-5-1.
- POST-INSERT: SHPMT_TYPE_CD 8 -> VSSL_BL_ITEMS row for the current BL (ITEM_SEQ MAX+1, GDS 11, desc = CNTNR_TYPE,
  PKG 2, qty 1/1/1, wt = ACTL_TARE_WT x3, DANGER 1, ITEM_STA_CD = BL_STA_CD, STRG_LOC_CD); DISABLE_MAFAME.
- PRE-UPDATE: DUP check when CNTNR_MRK changed; enable_mafame; SHPMT 8 -> delete + re-insert the item (BL =
  EMPTY_BL_SEQ) inside WHEN OTHERS NULL; activity: CNTNR_MARK_CHANGE / CHOSEN_FUN (phase 2) else 18-5-2.
- POST-UPDATE: journaling off; DISABLE_MAFAME.
- PRE-DELETE: VSSL_CNTNR_INSPCTS > 1 -> text refuse; = 1 -> confirm 'سبق اختيار هذه الحاوية للفحص بالأشعة. هل تريد
  الغاء سجل الاحالة للفحص؟' then delete it (APEX: native Confirm on DELETE when the container has one inspection,
  flag P212003_INSPECTION_COUNT); enable_mafame; SHPMT 8 -> delete its items; frame EDI 4 of the CURRENT BL agent ->
  18-379 (SUGGESTION: Forms reads :VSSL_BLS.SHPG_AGNT_NBR; APEX uses NVL(current BL agent, container agent));
  activity 18-5-3; CGRI$CHK_VSSL_CNTNRS.
- Items: CNTNR_SEQ (agent user new: CHECK_CNTNR_AGNT < 1 -> 18-980); SHPG_AGNT_NBR (new: CHK_AGNT_IS_ACTV, frame
  18-985, EDI 4 18-378, EDI activity + 3 -> 18-377, count >= AGNT_TOT_CNTNRS 18-990; FK 'لا يوجد وكيل شحن بهذا
  الرقم'); SHPMT_TYPE_CD null FTF; CNTNR_MRK (4 letters A-Z, space, >= 4 digits else 'رقم الحاوية غير صحيح'; unique
  in manifest 'عفوا..سبق تسجيل نفس العلامة المميزة للحاوية على نفس المانفيست'); CNTNR_TYPE_CD (CNTR_TYPES status 1
  else 18-307; ACTL_TARE_WT raised to MIN_TARE_WGT); ACTL_TARE_WT (< MIN_TARE_WGT -> 'يجب ان تكون القيمة أكبر من أو
  يساوى ' || min; SHPMT 8 -> GOODS_WT := tare); GOODS_WT (<= 0 18-309; < SUM(items ACTL_WGT) and SHPMT <> 8 18-311).

## Block VSSL_BL_ITEMS - logic (dialog 212004; items of the current BL)
- POST-QUERY: container (mark, type code, type name, agent; CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_), goods type desc,
  package type desc. ITEM_BL_SEQ / ITEM_BL_NO = current BL.
- WHEN-CREATE-RECORD: ITEM_GDS_DESC := BL_SHPMT_GNRL_DESC; type 1: STRG_LOC_CD := BL STRG_LOC_CD when IN (0,1,3,4)
  else entrable; copy GDS_TYPE_CD, ITEM_GDS_DESC, PKG_TYPE_CD, ITEM_MARK, REGSTRD/ACTL QTY, REGSTRD/ACTL WT,
  STRG_LOC_CD, DANGER_STA_CD from the BL's last item (MAX ITEM_SEQ); type 4 -> STRG_LOC_CD 3.
- WHEN-NEW-RECORD-INSTANCE: no current BL -> refuse (GO_BLOCK VSSL_BLS + FTF); SH_COUNT hidden; GLOBAL.ITEM_WT =
  stored ACTL_WGT (0 new); BL_CNTNRS_QTY <= 0 -> CNTNR_SEQ locked; agent-user rules as VSSL_BLS on the BL stage /
  status (own BL i/u/d, stage 6 no delete [same agent branch: stage 6 i/u/d]; other -> insert only); non-agent:
  BL stage 5 or status NOT IN (0,1,21) -> insert only; BL with declaration: stage 8 i/u/d else query only;
  VARIANCE_QTY / VARIANCE_WT / VARIANCE_STA_CD set -> no update, no delete; EDI manifest + agent + 18-1-15 -> query
  only; BL EDI 4 or DLVY_EDI_PENDING -> query only. CHOSEN_FUN branches = phase 2.
- PRE-INSERT: goods type MARK_REQ = 1 and ITEM_MARK duplicate in the manifest (other BL/item) -> 18-891; CHK_BL_STRG;
  other port -> DEST_PORT_CD; ITEM_SEQ = MAX+1 of the BL; enable_mafame.
- PRE-UPDATE: REGSTRD_QTY changed -> ACTION_CRCT_ITEM_QTY; REGSTRD_WT changed -> ACTION_CRCT_ITEM_WT; 18-891;
  enable_mafame; CHOSEN_FUN branches (phase 2). (No activity for a plain update - Forms has none.)
- POST-UPDATE: DISABLE_MAFAME, journaling off. POST-INSERT / POST-DELETE: DISABLE_MAFAME.
- PRE-DELETE: enable_mafame. KEY-DELREC: BL_ITEM_ENTRIES exist -> 18-397. (CGRI$CHK_VSSL_BL_ITEMS: verify call.)
- Items: ITEM_SEQ (new: record number > BL_TOT_ITEMS -> 18-900; APEX: count of the BL's items + 1 > BL_TOT_ITEMS);
  GDS_TYPE_CD (SEA_GOODS_TYPES: status <> 1 -> 18-296; 18-891; MARK_REQ = 1 and BL STRG_LOC_CD NOT IN (3,5) ->
  PKG_TYPE_CD 2 'وحدة', ACTL/REGSTRD_QTY 1, ITEM_MARK required, PKG/QTY locked, SH_COUNT visible; else open,
  SH_COUNT hidden; FK 'لا يوجد نوع بضاعة بهذا الرمز'); PKG_TYPE_CD (PKG_TYPES status <> 1 -> 18-297, FK text);
  ITEM_MARK (18-891); CNTNR_SEQ (type 1 by BL SHPMT_TYPE_CD: 1 -> >= 1 (18-905); 2 -> >= 1 and no other container in
  the BL (18-910); 3 -> same + owner of the container's BL = this BL's owner (18-915); 8 -> >=1 and container not yet
  in this BL (18-920); 4,6,9 -> must be null (18-925); container SHPMT_TYPE_CD = BL's (18-930); storage location
  rules 18-298 / 18-299 (+ STRG_LOC_CD := container's, locked); any type: container GOODS_WT <= 0 18-935, items wt
  >= container wt 18-940; not found 18-945; FK warning 'لا يوجد حاوية بهذا المسلسل'); L_VC_CNTNR_MRK (typed mark ->
  CNTNR_SEQ + type; 18-975); REGSTRD_QTY (<= 0 text 'لايمكن ادخال كمية قيمتها صفر او اقل من الصفر '; ACTL_QTY /
  QTY_BALC := it; decimals FTF); ACTL_QTY (<= 0 FTF; type 2 < GET_ENTRD_QTY -> 18-301; QTY_BALC; decimals FTF);
  REGSTRD_WT (<= 0 text 'لايمكن ادخال وزن قيمتها صفر او اقل من الصفر '; ACTL_WGT / WT_BALC := it); ACTL_WGT (<= 0
  FTF; BL items + this > BL_TOT_KG_WGT -> text with the remaining weight; container GOODS_WT <= 0 18-935; WT_BALC;
  type 2 < GET_ENTRD_WT -> 18-302); STRG_LOC_CD -> CHK_BL_STRG. CHASAH button INSERT_CHASIH_GROUP (chassis group,
  phase 2 - function-like).

## Block BL_OWNER - logic (dialog 212005)
- POST-QUERY: importer name (IMPORTERS by PORT_CD), country + foreign port names (FP_PORT_TYPE_CD), city name
  (CITIES by CTRY_CD; missing -> 18-282).
- WHEN-NEW-RECORD-INSTANCE: agent user: manifest stage NOT IN (2,3,6) or CHECK_OWNER_BL_STATE(owner) = 0 -> insert
  only; else i/u/d (stage 6 no delete). Others: CHECK_OWNER_BL_STATE(:VSSL_BLS.OWNER_NBR = current BL owner!) = 0 or
  (stage 5 and BLS_IN_CRRCT = 0) -> insert only; else i/u/d (SUGGESTION: Forms passes the current BL's owner, APEX
  uses NVL(current BL owner, this owner)). EDI manifest + agent + 18-1-15 -> query only; type 1: BL_EDI_PENDING (a BL
  of the owner with EDI 4) -> query only.
- PRE-INSERT: EDI_START_DATE <> 'NULL' -> ENABLE_MAFAME; other port -> DEST_PORT_CD; OWNER_NBR = MAX+1 < 800 (own
  port) / from 801 (other port); FP_PORT_TYPE_CD := 1 when country + port else NULL; CTRY_CD := FP_CTRY_CD when
  CITY_CD else NULL; OWNER_STD_NAME := STR.StrFormat(OWNER_NAME); OWNER_ENG_NAME := OWNER_NAME when null; activity
  18-23-1.
- PRE-UPDATE: activity 18-23-2; ENABLE_MAFAME (EDI start date); owner used by BLs -> confirm 18-283 (APEX: native
  Confirm on SAVE when P212005_BLS_COUNT > 0, text FORMS_APX.ARABIC_MESSAGE(18,283)); FP_PORT_TYPE_CD / CTRY_CD /
  OWNER_ENG_NAME as PRE-INSERT; enable_mafame. (OWNER_STD_NAME from OWNER_NAME.WHEN-VALIDATE-ITEM -> also set here.)
- POST-UPDATE: DISABLE_MAFAME (= the POST-INSERT / POST-DELETE of the other blocks).
- PRE-DELETE: activity 18-23-3; ENABLE_MAFAME. (Delete RI: CGRI$CHK_BL_OWNERS - check call; DB FKs VB_BO_FK etc.)
- Items: OWNER_NAME -> OWNER_STD_NAME; IMPR_NBR (FK warning 'This <p1> does not exist' المستورد = W); FP_CTRY_CD
  (COUNTRIES status 1, FTF); FP_PORT_CD (country needed 18-281; FORIEGN_PORTS type 1 status 1; FTF); CITY_CD
  (country needed 18-281; CITIES of FP_CTRY_CD status 1; FTF; FK warning 'لا يوجد مدينة بهذا الرقم').
- SETUP_MNSFT_TYPE: IMPR_NBR / ARBC_IMPR_NAME hidden for types 2,3,5.

## LOVs (CLAUDE.md 4d)
- Reused (203530): LOV_MFST_TYPES, LOV_MFST_STATUS, LOV_EDI_STAUS_CODES, LOV_SD_PORTS (DLVRY_PORT_CD), LOV_COUNTRIES
  (CTRY_CD, FP_CTRY_CD), LOV_PORT_CONTRACTORS (P_CURR_PORT_CD), LOV_IMPR (IMPORTERS of P_CURR_PORT_CD; Forms LOV_IMPR
  uses the BL's PORT_CD - same port in practice, note).
- New REFERENCE_CODES lists: LOV_BL_TYPES, LOV_SHPMT_TYPE, LOV_OIL_UNLD_STAT, LOV_YES_NO, LOV_INSPCT_REASONS,
  LOV_STRG_LOC, LOV_PNLTY_STATUS, LOV_BL_STAGES, LOV_BL_STATUS, LOV_CNTNR_SHPMT_TYPE, LOV_TABALE_STA,
  LOV_DANGER_STATUS, LOV_BL_ITEM_STATUS (CGDV$POPULATE_DYNAMIC_LISTS domains).
- New LOV_APX functions (version 009): LOV_FRAME_AGNTS (agents of the manifest frames - LOV form LOV_FRAME_AGNTS;
  manifest = P_MANIFEST_ITEM 'P0_PAGE_PK' ROWID), LOV_BL_OWNERS (owners of the manifest - LOV form LOV_BL_OWNERS),
  LOV_MANIFEST_CNTNRS? -> name LOV_VSSL_CNTNRS_ITEMS no: use LOV_VSSL_CNTNRS (containers of the manifest, LOV form
  LOV_VSSL_CNTNRS / CGFK$VSSL_BL_ITEMS_CNTNR_SEQ), LOV_OIL_BUYERS (P_PORT_ITEM, status 1 - LOV form LOV_OIL_BUYERS),
  LOV_CNTNR_TYPES (CNTNR_TYPES status 1 - LOV form LOV_CNTNR_TYPES), LOV_SEA_GOODS_TYPES (status 1), LOV_PKG_TYPES
  (status 1).
- LOV_APX.LOV_SEA_FRGN_PORTS becomes generic SEA_FOREIGN_PORTS (3 LOVs: LOV_SEA_FRGN_PORTS of SPSS2110 grid column
  CTRY_CD, new LOV_BL_FRGN_PORTS (P212002_CTRY_CD), new LOV_OWNER_FRGN_PORTS (P212005_FP_CTRY_CD)); gen_apex_spss2110.py
  call updated and its export regenerated. New LOV_OWNER_CITIES = CITIES(P_COUNTRY_ITEM => 'P212005_FP_CTRY_CD').

## Pages / dialogs mechanics
- Dialog record key P2120nn_ROW_ID (ROWID, URL-safe from the grid link, FORMS_APX.ROWID_FROM_URL in a Before
  Header process). Grid link: f?p=&APP_ID.:2120nn:&SESSION.::&DEBUG.:2120nn:P2120nn_ROW_ID:&ROW_ID. (modal -> APEX
  opens a dialog). Add buttons: DA FOS SPSS2120.OPEN_DIALOG (checks current BL for items) -> P2120_CALL_URL, one
  line apex.navigation.redirect (SPSS2110 CALL_FUNCTION pattern).
- Dialog regions: context strip (manifest keys PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT as readonly Text Fields =
  Form columns, set by MANIFEST_CONTEXT for a new record) + Form region items + (BL) Tabs Container CG$TAB_1.
- Dialog buttons CREATE / SAVE / DELETE / CANCEL (page-specific, cg-b-*), conditions on flag items
  P2120nn_INSERT_ALLOWED / _UPDATE_ALLOWED / _DELETE_ALLOWED (WHEN-NEW-RECORD-INSTANCE member, Before Header).
  Processes: PRE-INSERT/UPDATE/DELETE -> Process form (NATIVE_FORM_DML) -> POST-* -> Close Dialog
  (NATIVE_CLOSE_WINDOW as IMPR1110 111002). Hide P0_ACTIONS, G_LAST_PAGE KEEP.
- Page 2120 DA "DIALOG CLOSED" (apexafterclosedialog on document, dialogPageId 212002-212005) refreshes the 4 grids.

## Phase 2 (2026-11-30) - functions
- User decision: functions on the f345 drawer of page 2120 (Page Functions list matches the page name / events of that page).
- Package 002: ADJ_FUNS (manifest part), CHECK_FUNCTION (record rules + EXEC_FUNS checks + CONFIRM text), CALL_FUNCTION
  (SUBMIT / list / module / report / SUPPORT / record dialog), EXEC_FUNS (data codes), CHOSEN_DIALOG (after 9001),
  FUNCTION_MODE (items a function opens), BLS_FUNCTION, CNTNRS_FUNCTION, DECOMP_START / DECOMP_NEXT, BL_ITEMS_GROUP_INSERT.
- Page 2120: P2120_CNTNR_SEQ / ITEM_BL_SEQ / ITEM_SEQ / OWNER_NBR from the grid selections, P2120_CURRENT_BLOCK = grid clicked
  last; one DA per code (custom event) -> FOS CHECK_FUNCTION -> confirm -> FUNCTION_CONFIRMED (FOS CALL_FUNCTION + dispatch).
- Dialogs: P2120nn_CHOSEN_FUN / FUNCTION_ITEMS / FUNCTION_ONLY; generator wraps every editable item's Read Only
  (function_read_only). List dialogs 9006 LOV_CNTNR_BLS, 9007 LOV_BL_CNTNRS, 9008 LOV_BL_INSTS; 9003 gets P_OWNER_NBR (SPSS2110).
- LOV_APX 010: LOV_OPEN_MANIFESTS, LOV_MULTI_CNTNRS (BL item), LOV_MULTI_BL_ITEMS (collection COLLECTION_BL_DECOMP).
