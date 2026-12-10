import re
sp=open('plsql/SPSS8412/spss8412_spec.sql',encoding='utf-8').read()
bd=open('plsql/SPSS8412/spss8412_body.sql',encoding='utf-8').read()
sp=sp.replace('SPSS8412','SPSS8415').replace('P8412_','P8415_').replace('page 8412','page 8415')
bd=bd.replace('SPSS8412','SPSS8415')
# ---------------- spec
sp=sp.replace("""--               (البوالص التي مر على تفريغها أكثر من عدد أيام: the BLs and items of manifest type 1 unloaded more
--               than P_UNLD_NBR Hijri days ago, by BL status, with delivery order / declaration of each item)""",
"""--               (تقرير مختصر عن البوالص المفتحات بالجمرك: the items of the BLs of manifest type 1 unloaded in a Hijri
--               period, by BL status, agent and discharge contractor, with delivery order / declaration of each item)""")
sp=sp.replace("""--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS,
--               DECLARATIONS, SC_PORT_SETTING; EXECUTE on FORMS_APX, HIJDATE_DB.""",
"""--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, VSSL_MFSTS, VSSL_BL_ITEMS, PKG_TYPES,
--               SEA_GOODS_TYPES, SHPG_AGNTS, SHIPS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, PORT_CONTRACTORS,
--               MFST_PCS, SC_PORT_SETTING; EXECUTE on FORMS_APX.""")
a=sp.index('    -- Source: P_STA_CD (List Item'); b=sp.index('    -- =========================================================================\n    -- BLOCK TOOLBAR')
sp=sp[:a]+"""    -- Source: P_STA_CD (List Item 1 مفتحات / 4 / 5 / 6 / 2 متروكات / 3 مفتحات ومتروكات, initial 1) -> static Select List.
    -- Source: START_DT / END_DT (Datetime10, Hijri calendar, HIJDATE.VALID_HIJ_DATE) -> Hijri text items (rule 3m),
    --         check by FORMS_APX.HIJRI_DATE_ERROR; required in PRINT_CHECK_VAL.
    -- Source: P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_VSSL_MFSTS (P_MFST_TYPE 1, P_PORT_CD) ->
    --         :GLOBAL.MFST_NBR / MFST_DT. APEX: Popup LOV SPSS8415_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS), MFST_DT =
    --         Additional Output to P8415_P_MFST_DT; no member.
    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM: SELECT AGNT_ARBC_NAME INTO :SHMNT_AGNT_NAME FROM SHPG_AGNTS;
    --         WHEN OTHERS -> MESSAGE('رقم الوكيل خاطئ'), item cleared, LOV form LOV_SHPG_AGNTS opened.
    --         APEX: Popup LOV LOV_SHPG_AGNTS (name = Additional Output, rule 3j); this returns the check only.
    FUNCTION SHIP_AGENT_NBR_VALIDATION (P_SHIP_AGENT_NBR IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: PORT_CNTRCTR_CD.KEY-LISTVAL / P_LOV_PORT_CON -> LOV form LOV_PORT_CONTR; WHEN-VALIDATE-ITEM:
    --         SELECT PORT_CNTRCTR_ANAME FROM PORT_CONTRACTORS; WHEN OTHERS -> MESSAGE('رقم شركة التفريغ خاطئ'), cleared.
    --         APEX: Popup LOV SPSS8415_PORT_CONTRACTORS (LOV_APX.LOV_ALL_PORT_CONTRACTORS); this returns the check only.
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2;
"""+sp[b:]
a=sp.index('    -- Source: PU CHECK_VAL (KEY-F4'); b=sp.index('    -- =========================================================================\n    -- PROGRAM UNITS')
sp=sp[:a]+"""    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5, DESTYPE SCREEN) - spec D1 (PU PRINT_CHECK_VAL = PRINTER, never called,
    --         and it does not send P_PORT_CONTRACTORS):
    --   IF :START_DT IS NULL OR :END_DT IS NULL THEN MESSAGE('يجب إدخال الفترة'); FTF;
    --   P_STA_CD -> TRAN_SELECT (BL_STA_CD list) + ADD_WHERE (5: DO without declaration, 6: declaration not 9);
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS ... per P_STA_CD); 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   else REP.Run_Product(SPSS8415) with P_STA_CD1, P_ADD_WHERE, P_CURR_PORT_CD, P_MFST_NBR, P_MFST_DT, START_DT,
    --   END_DT, P_SHIP_AGENT_NBR, P_SHMNT_AGNT_NAME, P_PORT_CONTRACTORS, P_STA_CD, P_MODULE_NAME, P_REPORT_NO.
    --   The count follows the RDF query (storage location, contractor, items, DO branch - spec D2 / D3) so count and
    --   report agree, as decided for SPSS8412 (user 2026-12-10).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8415_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_STA_CD           IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);
"""+sp[b:]
a=sp.index('    -- Returns the ardpdf link of SPSS8415_ARD'); b=sp.index('    -- =========================================================================\n    -- UI LOGIC')
sp=sp[:a]+"""    -- Returns the ardpdf link of SPSS8415_ARD.ARD_SPSS8415 (standard 13-c), parameters in the order of
    -- plsql/SPSS8415/SPSS8415_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_STA_CD, 3 START_DT, 4 END_DT (YYYY-MM-MI),
    -- 5 P_MFST_NBR, 6 P_MFST_DT (YYYY-MM-MI), 7 P_SHIP_AGENT_NBR, 8 P_PORT_CONTRACTORS, 9 P_MODULE_NAME, 10 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_STA_CD1 / P_ADD_WHERE
    -- (lexicals: rebuilt from P_STA_CD in the ARD), P_SHMNT_AGNT_NAME (no RDF field shows it).
    FUNCTION PRINT_SPSS8415_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_sta_cd             IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_mfst_dt            IN VARCHAR2,
                                 p_ship_agent_nbr     IN VARCHAR2,
                                 p_port_contractors   IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2;
"""+sp[b:]
sp=sp.replace("    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.\n",
 "    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.\n"
 "    -- APEX-DA: [Source: LOV_SPMT_AGNT / P_LOV_PORT_CON buttons (port required first at head office)] -> Popup LOVs\n"
 "    --          P8415_SHIP_AGENT_NBR / P8415_PORT_CNTRCTR_CD (the lists do not depend on the port - spec D6).\n")
assert 'UNLD_NBR' not in sp, [l for l in sp.splitlines() if 'UNLD_NBR' in l]
# ---------------- body
bd=bd.replace("    c_msg_days         CONSTANT VARCHAR2(100) := ' يجب إدخال عدد الإيام ';",
"""    c_msg_period       CONSTANT VARCHAR2(100) := 'يجب إدخال الفترة';
    c_msg_agent        CONSTANT VARCHAR2(100) := 'رقم الوكيل خاطئ';
    c_msg_contractor   CONSTANT VARCHAR2(100) := 'رقم شركة التفريغ خاطئ';""")
a=bd.index('    -- Source: PU CHECK_VAL, the count'); b=bd.index('    -- =========================================================================\n    -- VERSION')
bd=bd[:a]+"""    -- Source: PU CHECK_VAL, the count before REP.Run_Product: the six P_STA_CD branches of the form written as one
    --         query on the FROM / WHERE of the RDF (both UNION ALL branches, storage location NOT IN (3, 4, 5),
    --         discharge contractor, items) so count and report agree (spec D2 / D3, as SPSS8412 - user 2026-12-10).
    FUNCTION bl_count (p_port_cd     IN VARCHAR2,
                       p_sta_cd      IN VARCHAR2,
                       p_start_dt    IN DATE,
                       p_end_dt      IN DATE,
                       p_mfst_nbr    IN VARCHAR2,
                       p_mfst_dt     IN DATE,
                       p_agent_nbr   IN VARCHAR2,
                       p_contractor  IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb, vssl_mfsts vm, vssl_bl_items vbi, pkg_types pt, sea_goods_types sgt,
                              shpg_agnts sa, ships sh
                        WHERE vb.port_cd = bl_count.p_port_cd
                          AND vb.mfst_type = 1
                          AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI') >= TO_CHAR(bl_count.p_start_dt, 'RRRR-MM-MI')
                          AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI') <= TO_CHAR(bl_count.p_end_dt, 'RRRR-MM-MI')
                          AND vb.strg_loc_cd NOT IN (3, 4, 5)   -- as the RDF (D2; the form counted NOT IN (3, 5))
                          AND (vb.mfst_nbr = bl_count.p_mfst_nbr OR bl_count.p_mfst_nbr IS NULL)
                          AND (TO_CHAR(vb.mfst_dt, c_ard_date_format) = TO_CHAR(bl_count.p_mfst_dt, c_ard_date_format)
                               OR bl_count.p_mfst_dt IS NULL)
                          AND (vb.shpg_agnt_nbr = bl_count.p_agent_nbr OR bl_count.p_agent_nbr IS NULL)
                          AND vm.port_cd = vb.port_cd AND vm.mfst_type = vb.mfst_type
                          AND vm.mfst_nbr = vb.mfst_nbr AND vm.mfst_dt = vb.mfst_dt
                          AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                          AND pt.pkg_type_cd = vbi.pkg_type_cd
                          AND sgt.gds_type_cd = vbi.gds_type_cd
                          AND sa.shpg_agnt_nbr = vm.shpg_agnt_nbr
                          AND sh.port_cd = vm.port_cd AND sh.ship_cd = vm.ship_cd
                          AND (bl_count.p_contractor IS NULL
                               OR EXISTS (SELECT 1
                                            FROM mfst_pcs mp
                                           WHERE mp.port_cd = vm.port_cd AND mp.mfst_type = vm.mfst_type
                                             AND mp.mfst_nbr = vm.mfst_nbr AND mp.mfst_dt = vm.mfst_dt
                                             AND mp.port_cntrctr_cd = bl_count.p_contractor))
                          AND (   (bl_count.p_sta_cd = '1' AND vb.bl_sta_cd IN (0, 1, 4))
                               OR (bl_count.p_sta_cd = '2' AND vb.bl_sta_cd = 2)
                               OR (bl_count.p_sta_cd = '3' AND vb.bl_sta_cd IN (0, 1, 2, 4))
                               OR (bl_count.p_sta_cd = '4' AND vb.bl_sta_cd IN (0, 1))
                               OR (bl_count.p_sta_cd = '5' AND vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                                                  AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.dcltn_isn IS NULL))
                               OR (bl_count.p_sta_cd = '6' AND vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                                                  AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.port_cd = dc.port_cd
                                                  AND sdo.dcltn_isn = dc.dcltn_isn AND dc.dcltn_sta_cd <> 9)))
                          -- the two UNION ALL branches of the RDF: status 0 / 1 / 2, or status 4 with a delivery
                          -- order item whose declaration is not cancelled (NOT IN: a DO without declaration is out - D3)
                          AND (   vb.bl_sta_cd IN (0, 1, 2)
                               OR (vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                                                  AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.mfst_dt = vbi.mfst_dt
                                                  AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                                                  AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.dcltn_isn NOT IN (SELECT d9.dcltn_isn
                                                                              FROM declarations d9
                                                                             WHERE d9.dcltn_sta_cd = 9)))));
        RETURN v_count;
    END bl_count;

"""+bd[b:]
a=bd.index('    -- =========================================================================\n    -- BLOCK TOOLBAR')
bd=bd[:a]+"""    -- Source: CALLING_PARAMETERS.SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION SHIP_AGENT_NBR_VALIDATION (P_SHIP_AGENT_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_agent VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_count NUMBER;
    BEGIN
        IF v_agent IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM shpg_agnts sa
         WHERE TO_CHAR(sa.shpg_agnt_nbr) = v_agent;
        RETURN CASE WHEN v_count = 0 THEN c_msg_agent END;
    END SHIP_AGENT_NBR_VALIDATION;

    -- Source: CALLING_PARAMETERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_contractor VARCHAR2(100) := page_value(P_PORT_CNTRCTR_CD);
        v_count      NUMBER;
    BEGIN
        IF v_contractor IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM port_contractors pc
         WHERE TO_CHAR(pc.port_cntrctr_cd) = v_contractor;
        RETURN CASE WHEN v_count = 0 THEN c_msg_contractor END;
    END PORT_CNTRCTR_CD_VALIDATION;

"""+bd[a:]
a=bd.index('    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL'); b=bd.index('    -- =========================================================================\n    -- PROGRAM UNITS')
bd=bd[:a]+"""    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_STA_CD           IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD); outside head office the port is hidden
        v_port_cd     VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                     THEN page_value(P_PORT_CD)
                                     ELSE page_value(P_CURR_PORT_CD) END;
        v_sta_cd      VARCHAR2(100) := NVL(page_value(P_STA_CD), '1');   -- List Item, initial 1
        v_mfst_nbr    VARCHAR2(100) := page_value(P_MFST_NBR);
        v_agent       VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_contractor  VARCHAR2(100) := page_value(P_PORT_CNTRCTR_CD);
        v_start_dt    DATE;
        v_end_dt      DATE;
        v_mfst_dt     DATE;
    BEGIN
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_period);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        -- head office: Forms counted with port 99 (no rows) when P_PORT_CD was empty; the page asks for it (spec D4)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        FORMS_APX.CHECK_ERROR(SHIP_AGENT_NBR_VALIDATION(P_SHIP_AGENT_NBR => v_agent));
        FORMS_APX.CHECK_ERROR(PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => v_contractor));
        v_mfst_dt := page_date(P_MFST_DT);
        IF bl_count(v_port_cd, v_sta_cd, v_start_dt, v_end_dt, v_mfst_nbr, v_mfst_dt, v_agent, v_contractor) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8415_ARD(p_curr_port_cd     => v_port_cd,
                                           p_sta_cd           => v_sta_cd,
                                           p_start_dt         => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt           => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_mfst_nbr         => v_mfst_nbr,
                                           p_mfst_dt          => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_ship_agent_nbr   => v_agent,
                                           p_port_contractors => v_contractor,
                                           p_module_name      => P_HERO_TITLE,
                                           p_report_no        => P_REPORT_NO);
    END PRINT_CHECK_VAL;

"""+bd[b:]
bd=re.sub(r"    FUNCTION PRINT_SPSS8415_ARD \(.*?RETURN VARCHAR2\n    IS\n", """    FUNCTION PRINT_SPSS8415_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_sta_cd             IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_mfst_dt            IN VARCHAR2,
                                 p_ship_agent_nbr     IN VARCHAR2,
                                 p_port_contractors   IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2
    IS
""",bd,flags=re.S)
bd=re.sub(r"(               \|\| ard_parameter\(1, p_curr_port_cd\)\n).*?(               \|\| CHR\(38\) \|\| 'DsName=')",
 lambda m: m.group(1)+''.join("               || ard_parameter(%d, %s)\n"%(i,n) for i,n in enumerate(
 ['p_sta_cd','p_start_dt','p_end_dt','p_mfst_nbr','p_mfst_dt','p_ship_agent_nbr','p_port_contractors','p_module_name','p_report_no'],2))+m.group(2),bd,flags=re.S)
assert not [l for l in bd.splitlines() if 'unld' in l.lower() and 'bl_unld_dt' not in l]
open('plsql/SPSS8415/spss8415_spec.sql','w',encoding='utf-8').write(sp)
open('plsql/SPSS8415/spss8415_body.sql','w',encoding='utf-8').write(bd)
