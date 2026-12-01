-- =============================================================================
-- Package body: SPSS2210   (matches spss2210_spec.sql - f345 standard)
-- Source form : SPSS2210.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001 (phase 1 of 2)
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL the public parameters are copied to locals or qualified; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS (the form's program units keep their Forms names) -> f345 HELPERS -> FORM LEVEL ->
--         BLOCK SHPMTS_TRNFR_LETRS -> BLOCK SHPMTS_TRNFR_MFSTS -> BLOCK SHPMTS_TRNFR_ITEMS -> BLOCKS DUMMY /
--         SHPMTS_TRNFR_ITEMS_CNTNR -> BLOCK TRNFR_MTHDS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2210
AS
    c_activity_object  CONSTANT NUMBER := 18;             -- ACTIVITY.ADD_ACTIVITY(18, ...): sea manifests system
    c_subject_voyage   CONSTANT NUMBER := 12;             -- SHPMTS_TRNFR_LETRS
    c_subject_manifest CONSTANT NUMBER := 13;             -- SHPMTS_TRNFR_MFSTS
    c_subject_bl       CONSTANT NUMBER := 4;              -- BL attached (32) / detached (33)
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY-MM-MI';   -- dates in the activity keys (as SPSS2110 / SPSS2120)
    c_page_mfsts       CONSTANT NUMBER := 221002;
    c_page_items       CONSTANT NUMBER := 221003;
    c_page_methods     CONSTANT NUMBER := 221004;

    -- Forms texts (verbatim)
    c_msg_srce_port    CONSTANT VARCHAR2(200) := 'رمز جمرك الاصدار غير صحيح';
    c_msg_dest_port    CONSTANT VARCHAR2(200) := 'رمز جمرك الوصول غير صحيح';
    c_msg_edi_voyages  CONSTANT VARCHAR2(400) := 'عفوا، لقد تم توقيف اصدار رحلات القطار عن طريق نظام الجمرك يجب تقديم بيانات رحلة النقل عن طريق التبادل الإلكتروني';
    c_msg_fiscal_year  CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_mfst_twice   CONSTANT VARCHAR2(200) := 'تم إدخال نفس رقم مانفيست النقل بتاريخ ';
    c_msg_cntnr_mrk    CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';
    c_msg_no_cntnr     CONSTANT VARCHAR2(200) := 'لا يوجد حاوية بهذه العلامة على المانفيست المعروض';
    c_msg_cntnr_added  CONSTANT VARCHAR2(200) := 'تم إضافة جميع البوالص المربوطة على الحاوية إلى الرحلة بنجاح';
    c_msg_no_cntnr_bls CONSTANT VARCHAR2(200) := 'لا يوجد بوالص يمكن نقلها على الرحلة على هذه الحاوية';
    c_msg_detach_all   CONSTANT VARCHAR2(200) := 'سيتم فصل جميع البوالص المربوطة على الحاوية';
    c_msg_detach_bl    CONSTANT VARCHAR2(200) := 'سيتم فصل البوليصة';
    c_msg_detached     CONSTANT VARCHAR2(200) := 'تم الفصل بنجاح';
    -- APEX-only texts (Forms: FTF without a message, a disabled block property or an LOV) - review at UAT
    c_msg_no_voyage    CONSTANT VARCHAR2(200) := 'لا توجد رحلة مفتوحة، اختر الرحلة أولاً';
    c_msg_choose_mfst  CONSTANT VARCHAR2(200) := 'اختر مانفيست النقل من قائمة المانفيستات أولاً';
    c_msg_no_update    CONSTANT VARCHAR2(200) := 'لا يمكن تعديل بيانات الرحلة في حالتها الحالية';
    c_msg_no_delete    CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';
    c_msg_vssl_list    CONSTANT VARCHAR2(200) := 'يوجد أكثر من مانفيست باخرة بهذا الرقم، اختر المانفيست من القائمة';
    c_msg_vssl_req     CONSTANT VARCHAR2(200) := 'يجب تسجيل رقم مانفيست الباخرة';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    FUNCTION hdate (p_text IN VARCHAR2) RETURN DATE
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(p_text);
    END hdate;

    -- the open voyage (P0_PAGE_PK = ROWID of SHPMTS_TRNFR_LETRS, URL-safe or not)
    FUNCTION letter (p_page_pk IN VARCHAR2) RETURN shpmts_trnfr_letrs%ROWTYPE
    IS
        v_row   shpmts_trnfr_letrs%ROWTYPE;
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(p_page_pk);
    BEGIN
        SELECT * INTO v_row FROM shpmts_trnfr_letrs stl WHERE stl.ROWID = CHARTOROWID(v_rowid);
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_voyage);
            RETURN v_row;
    END letter;

    -- the transfer manifest of the voyage (current record of SHPMTS_TRNFR_MFSTS)
    FUNCTION trnfr_manifest (p_letter       IN shpmts_trnfr_letrs%ROWTYPE,
                             p_vyg_mfst_nbr IN NUMBER,
                             p_vyg_mfst_dt  IN VARCHAR2) RETURN shpmts_trnfr_mfsts%ROWTYPE
    IS
        v_row shpmts_trnfr_mfsts%ROWTYPE;
        v_dt  DATE := hdate(p_vyg_mfst_dt);
    BEGIN
        SELECT * INTO v_row FROM shpmts_trnfr_mfsts stm
         WHERE stm.srce_port_cd = p_letter.srce_port_cd AND stm.vyg_nbr = p_letter.vyg_nbr AND stm.vyg_dt = p_letter.vyg_dt
           AND stm.vyg_mfst_nbr = p_vyg_mfst_nbr AND stm.vyg_mfst_dt = v_dt;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_mfst);
            RETURN v_row;
    END trnfr_manifest;

    -- CGFK$QRY_* look-ups (NULL when not found); p_active = 1: PORT_STATUS = 1 (the WHEN-VALIDATE-ITEM checks)
    FUNCTION port_name (p_port_cd IN NUMBER, p_active IN NUMBER DEFAULT 0) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT sdp.port_name INTO v_name FROM sd_ports sdp
         WHERE sdp.port_cd = p_port_cd AND (p_active = 0 OR sdp.port_status = 1);
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    -- ACTIVITY.ADD_ACTIVITY(18, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS2120 add_activity). Failure: SEA_SHPMT.DISABLE_MAFAME + RAISE FORM_TRIGGER_FAILURE.
    PROCEDURE add_activity (p_subject      IN NUMBER,
                            p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, p_subject, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- PKEY := <port> || '!' || <number> || '!' || <date>
    FUNCTION activity_key (p_port_cd IN NUMBER, p_nbr IN NUMBER, p_dt IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_nbr || '!' || TO_CHAR(p_dt, c_key_date_format);
    END activity_key;

    -- PKEY of a BL: port ! type ! manifest ! date ! BL_SEQ (ATTACH_SPECIFIC_BILL / DETACH_SPECIFIC_BL / items PRE-*)
    FUNCTION bl_key (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                     p_bl_seq IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_mfst_type || '!' || p_mfst_nbr || '!' || TO_CHAR(p_mfst_dt, c_key_date_format)
               || '!' || p_bl_seq;
    END bl_key;

    -- PU CHK_USR_STAT (MAKE_BLOCK_FULL_OPERATION insert / update / delete; insert TRUE in every branch;
    -- VYG_HAS_BL_ATCHD_TO_DCLTN is always FALSE - its call is commented out in Forms):
    --   status 4 / 6 / 7                         -> header update N, details N
    --   manifest employee (P_USER_TYPE != 3)     -> header update Y, details Y
    --   shipping agent, status 1 / 3             -> header update N, details Y
    --   shipping agent, other status             -> header update N, details N
    PROCEDURE rules (p_vyg_sta_cd     IN     NUMBER,
                     p_usr_type       IN     NUMBER,
                     p_header_update     OUT VARCHAR2,
                     p_details_change    OUT VARCHAR2)
    IS
    BEGIN
        IF p_vyg_sta_cd IN (4, 6, 7) THEN
            p_header_update  := 'N';
            p_details_change := 'N';
        ELSIF NVL(p_usr_type, 0) != 3 THEN
            p_header_update  := 'Y';
            p_details_change := 'Y';
        ELSE
            p_header_update  := 'N';
            p_details_change := CASE WHEN p_vyg_sta_cd IN (1, 3) THEN 'Y' ELSE 'N' END;
        END IF;
    END rules;

    -- PU DSP_TOTALS (the second, active version)
    PROCEDURE DSP_TOTALS (p_srce_port_cd  IN     NUMBER,
                          p_vyg_nbr       IN     NUMBER,
                          p_vyg_dt        IN     DATE,
                          p_tot_vyg_mfsts    OUT NUMBER,
                          p_tot_bls          OUT NUMBER,
                          p_tot_cntnrs       OUT NUMBER,
                          p_tot_chasih       OUT NUMBER)
    IS
    BEGIN
        SELECT COUNT(*) INTO p_tot_vyg_mfsts FROM
          (SELECT DISTINCT tm.srce_port_cd, tm.vyg_mfst_nbr, tm.vyg_mfst_dt
             FROM shpmts_trnfr_mfsts tm
            WHERE tm.srce_port_cd = p_srce_port_cd AND tm.vyg_nbr = p_vyg_nbr AND tm.vyg_dt = p_vyg_dt);
        SELECT COUNT(*) INTO p_tot_cntnrs FROM
          (SELECT DISTINCT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.cntnr_seq
             FROM vssl_bl_items vbi, shpmts_trnfr_items ti, shpmts_trnfr_mfsts tm
            WHERE tm.srce_port_cd = p_srce_port_cd AND tm.vyg_nbr = p_vyg_nbr AND tm.vyg_dt = p_vyg_dt
              AND tm.srce_port_cd = ti.srce_port_cd AND tm.vyg_mfst_nbr = ti.vyg_mfst_nbr AND tm.vyg_mfst_dt = ti.vyg_mfst_dt
              AND ti.srce_port_cd = vbi.port_cd AND ti.mfst_type = vbi.mfst_type AND ti.vssl_mfst_nbr = vbi.mfst_nbr
              AND ti.vssl_mfst_dt = vbi.mfst_dt AND ti.bl_seq = vbi.bl_seq AND ti.bl_item_seq = vbi.item_seq
              AND vbi.cntnr_seq IS NOT NULL);
        SELECT COUNT(*) INTO p_tot_bls FROM
          (SELECT DISTINCT ti.srce_port_cd, ti.mfst_type, ti.vssl_mfst_nbr, ti.vssl_mfst_dt, ti.bl_seq
             FROM shpmts_trnfr_items ti, shpmts_trnfr_mfsts tm
            WHERE tm.srce_port_cd = p_srce_port_cd AND tm.vyg_nbr = p_vyg_nbr AND tm.vyg_dt = p_vyg_dt
              AND tm.srce_port_cd = ti.srce_port_cd AND tm.vyg_mfst_nbr = ti.vyg_mfst_nbr AND tm.vyg_mfst_dt = ti.vyg_mfst_dt);
        SELECT COUNT(*) INTO p_tot_chasih FROM
          (SELECT DISTINCT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq, vbi.item_seq
             FROM vssl_bl_items vbi, shpmts_trnfr_items ti, shpmts_trnfr_mfsts tm, sea_goods_types sgt
            WHERE tm.srce_port_cd = p_srce_port_cd AND tm.vyg_nbr = p_vyg_nbr AND tm.vyg_dt = p_vyg_dt
              AND tm.srce_port_cd = ti.srce_port_cd AND tm.vyg_mfst_nbr = ti.vyg_mfst_nbr AND tm.vyg_mfst_dt = ti.vyg_mfst_dt
              AND ti.srce_port_cd = vbi.port_cd AND ti.mfst_type = vbi.mfst_type AND ti.vssl_mfst_nbr = vbi.mfst_nbr
              AND ti.vssl_mfst_dt = vbi.mfst_dt AND ti.bl_seq = vbi.bl_seq AND ti.bl_item_seq = vbi.item_seq
              AND vbi.gds_type_cd = sgt.gds_type_cd AND sgt.mark_req = 1);
    END DSP_TOTALS;

    -- PU DISP_MFST_DATA / CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV: data of the vessel manifest (NULL when not found;
    -- Forms showed 18-57 / 18-58 / 18-59 as information only)
    PROCEDURE DISP_MFST_DATA (p_port_cd          IN     NUMBER,
                              p_mfst_type        IN     NUMBER,
                              p_mfst_nbr         IN     NUMBER,
                              p_mfst_dt          IN     DATE,
                              p_vm_ship_cd          OUT NUMBER,
                              p_vssl_arbc_name      OUT VARCHAR2,
                              p_vm_shpg_agnt_nbr    OUT NUMBER,
                              p_agnt_arbc_name      OUT VARCHAR2,
                              p_vm_vyg_nbr          OUT VARCHAR2,
                              p_vm_arrvl_dt         OUT VARCHAR2,
                              p_vm_unld_dt          OUT VARCHAR2)
    IS
    BEGIN
        SELECT vm.ship_cd, shp.vssl_arbc_name, vm.shpg_agnt_nbr, shag.agnt_arbc_name, vm.vyg_nbr,
               FORMS_APX.HIJRI_TEXT(vm.arrvl_dt), FORMS_APX.HIJRI_TEXT(vm.unld_dt)
          INTO p_vm_ship_cd, p_vssl_arbc_name, p_vm_shpg_agnt_nbr, p_agnt_arbc_name, p_vm_vyg_nbr,
               p_vm_arrvl_dt, p_vm_unld_dt
          FROM vssl_mfsts vm, ships shp, shpg_agnts shag
         WHERE vm.port_cd = p_port_cd AND vm.mfst_type = NVL(p_mfst_type, 1) AND vm.mfst_nbr = p_mfst_nbr
           AND vm.mfst_dt = p_mfst_dt
           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd
           AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END DISP_MFST_DATA;

    -- PU GET_NEXT_TI_SEQ (P_PORT_TYPE 2 numbers from 1001)
    FUNCTION GET_NEXT_TI_SEQ (p_srce_port_cd IN NUMBER, p_vyg_mfst_nbr IN NUMBER, p_vyg_mfst_dt IN DATE,
                              p_port_type IN NUMBER) RETURN NUMBER
    IS
        v_last NUMBER;
    BEGIN
        SELECT NVL(MAX(sti.prcsd_item_seq), CASE WHEN p_port_type = 2 THEN 1000 ELSE 0 END) INTO v_last
          FROM shpmts_trnfr_items sti
         WHERE sti.srce_port_cd = p_srce_port_cd AND sti.vyg_mfst_nbr = p_vyg_mfst_nbr AND sti.vyg_mfst_dt = p_vyg_mfst_dt;
        RETURN v_last + 1;
    END GET_NEXT_TI_SEQ;

    -- PU CHNG_BL_STATUS(ATTCH_FLAG): BL / items status after attach (1) or detach (0) through the items block,
    -- with the EDI flags; an EDI voyage first calls SEA_SHPMT.ENABLE_MAFAME / SET_AME_TRNSFER_DATA
    PROCEDURE CHNG_BL_STATUS (p_attach       IN NUMBER,
                              p_letter       IN shpmts_trnfr_letrs%ROWTYPE,
                              p_mfst         IN shpmts_trnfr_mfsts%ROWTYPE,
                              p_bl_seq       IN NUMBER,
                              p_curr_port_cd IN NUMBER)
    IS
        v_bl_sta   NUMBER;
        v_item_sta NUMBER;
        v_edi_sta  NUMBER;
    BEGIN
        IF p_letter.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_mafame;
            sea_shpmt.set_ame_trnsfer_data(p_letter.vyg_nbr, p_letter.vyg_dt, p_mfst.vyg_mfst_nbr, p_mfst.vyg_mfst_dt);
        END IF;
        IF p_attach = 1 THEN
            IF p_curr_port_cd <> p_mfst.srce_port_cd THEN
                v_bl_sta := 21; v_item_sta := 1; v_edi_sta := 10;   -- مفتحة في جمرك التسليم
            ELSE
                v_bl_sta := 8;  v_item_sta := 3; v_edi_sta := 10;   -- منقولة لجمرك آخر
            END IF;
            UPDATE vssl_bls vb
               SET vb.edi_sta_cd = DECODE(vb.edi_org_sta_cd, 10, 10, 11, 11, v_edi_sta), vb.bl_sta_cd = v_bl_sta
             WHERE vb.port_cd = p_mfst.srce_port_cd AND vb.mfst_type = 1 AND vb.mfst_nbr = p_mfst.vssl_mfst_nbr
               AND vb.mfst_dt = p_mfst.vssl_mfst_dt AND vb.bl_seq = p_bl_seq;
            UPDATE vssl_bl_items vbi
               SET vbi.edi_sta_cd = DECODE(vbi.edi_org_sta_cd, 10, 10, 12, 12, v_edi_sta),
                   vbi.qty_balc = 0, vbi.wt_balc = 0, vbi.item_sta_cd = v_item_sta
             WHERE vbi.port_cd = p_mfst.srce_port_cd AND vbi.mfst_type = 1 AND vbi.mfst_nbr = p_mfst.vssl_mfst_nbr
               AND vbi.mfst_dt = p_mfst.vssl_mfst_dt AND vbi.bl_seq = p_bl_seq;
        ELSE
            v_bl_sta := 1; v_item_sta := 1; v_edi_sta := 1;          -- مفتحة / بدون إجراء / مقبول الكترونيا
            UPDATE vssl_bls vb
               SET vb.edi_org_sta_cd = vb.edi_sta_cd, vb.bl_sta_cd = v_bl_sta, vb.edi_sta_cd = v_edi_sta
             WHERE vb.port_cd = p_mfst.srce_port_cd AND vb.mfst_type = 1 AND vb.mfst_nbr = p_mfst.vssl_mfst_nbr
               AND vb.mfst_dt = p_mfst.vssl_mfst_dt AND vb.bl_seq = p_bl_seq;
            UPDATE vssl_bl_items vbi
               SET vbi.edi_org_sta_cd = vbi.edi_sta_cd, vbi.qty_balc = 0, vbi.wt_balc = 0,
                   vbi.item_sta_cd = v_item_sta, vbi.edi_sta_cd = v_edi_sta
             WHERE vbi.port_cd = p_mfst.srce_port_cd AND vbi.mfst_type = 1 AND vbi.mfst_nbr = p_mfst.vssl_mfst_nbr
               AND vbi.mfst_dt = p_mfst.vssl_mfst_dt AND vbi.bl_seq = p_bl_seq;
        END IF;
    END CHNG_BL_STATUS;

    -- PU CHANGE_SPECIFIC_BL_STATUS (container attach / detach: no EDI flags)
    PROCEDURE CHANGE_SPECIFIC_BL_STATUS (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER,
                                         p_mfst_dt IN DATE, p_bl_seq IN NUMBER, p_attach IN NUMBER,
                                         p_srce_port_cd IN NUMBER, p_curr_port_cd IN NUMBER)
    IS
        v_bl_sta   NUMBER;
        v_item_sta NUMBER;
    BEGIN
        IF p_attach = 1 THEN
            IF p_curr_port_cd <> p_srce_port_cd THEN v_bl_sta := 21; v_item_sta := 1;
            ELSE v_bl_sta := 8; v_item_sta := 3;
            END IF;
        ELSE
            v_bl_sta := CASE WHEN p_curr_port_cd <> p_srce_port_cd THEN 21 ELSE 1 END;
            v_item_sta := 1;
        END IF;
        UPDATE vssl_bls vb SET vb.bl_sta_cd = v_bl_sta
         WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
           AND vb.mfst_dt = p_mfst_dt AND vb.bl_seq = p_bl_seq;
        UPDATE vssl_bl_items vbi SET vbi.qty_balc = 0, vbi.wt_balc = 0, vbi.item_sta_cd = v_item_sta
         WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
           AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = p_bl_seq;
    END CHANGE_SPECIFIC_BL_STATUS;

    -- PU ATTACH_SPECIFIC_BILL: every item of the BL into SHPMTS_TRNFR_ITEMS of the current transfer manifest
    -- (:TRNSPRT_CAR_MRK of the items block = p_trnsprt_car_mrk), ACTIVITY 18-4-32, CHANGE_SPECIFIC_BL_STATUS(TRUE)
    PROCEDURE ATTACH_SPECIFIC_BILL (p_letter          IN shpmts_trnfr_letrs%ROWTYPE,
                                    p_mfst            IN shpmts_trnfr_mfsts%ROWTYPE,
                                    p_bl_seq          IN NUMBER,
                                    p_trnsprt_car_mrk IN VARCHAR2,
                                    p_port_type       IN NUMBER,
                                    p_curr_port_cd    IN NUMBER,
                                    p_user_id         IN VARCHAR2,
                                    p_ws_id           IN VARCHAR2)
    IS
        v_dest_port NUMBER := CASE WHEN p_port_type = 2 THEN p_curr_port_cd END;
        v_type      NUMBER := NVL(p_mfst.vssl_mfst_type, 1);
        v_seq       NUMBER;
    BEGIN
        FOR r IN (SELECT vbi.item_seq, vbi.actl_qty, vbi.actl_wgt FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = p_mfst.srce_port_cd AND vbi.mfst_type = v_type
                     AND vbi.mfst_nbr = p_mfst.vssl_mfst_nbr AND vbi.mfst_dt = p_mfst.vssl_mfst_dt
                     AND vbi.bl_seq = p_bl_seq) LOOP
            v_seq := GET_NEXT_TI_SEQ(p_mfst.srce_port_cd, p_mfst.vyg_mfst_nbr, p_mfst.vyg_mfst_dt, p_port_type);
            INSERT INTO shpmts_trnfr_items (srce_port_cd, mfst_type, vyg_mfst_nbr, vyg_mfst_dt, prcsd_item_seq,
                                            vssl_mfst_nbr, vssl_mfst_dt, bl_seq, bl_item_seq, trnfr_qty, trnfr_wt,
                                            trnsprt_car_mrk, vyg_nbr, vyg_dt, dest_port_cd)
            VALUES (p_mfst.srce_port_cd, v_type, p_mfst.vyg_mfst_nbr, p_mfst.vyg_mfst_dt, v_seq,
                    p_mfst.vssl_mfst_nbr, p_mfst.vssl_mfst_dt, p_bl_seq, r.item_seq, r.actl_qty, r.actl_wgt,
                    p_trnsprt_car_mrk, p_letter.vyg_nbr, p_letter.vyg_dt, v_dest_port);
        END LOOP;
        add_activity(c_subject_bl, 32, bl_key(p_mfst.srce_port_cd, v_type, p_mfst.vssl_mfst_nbr, p_mfst.vssl_mfst_dt, p_bl_seq),
                     p_curr_port_cd, p_user_id, p_ws_id);
        CHANGE_SPECIFIC_BL_STATUS(p_mfst.srce_port_cd, v_type, p_mfst.vssl_mfst_nbr, p_mfst.vssl_mfst_dt, p_bl_seq, 1,
                                  p_letter.srce_port_cd, p_curr_port_cd);
    END ATTACH_SPECIFIC_BILL;

    -- PU DETACH_SPECIFIC_BL: the items of the BL leave the voyage, ACTIVITY 18-4-33, CHANGE_SPECIFIC_BL_STATUS(FALSE)
    PROCEDURE DETACH_SPECIFIC_BL (p_letter       IN shpmts_trnfr_letrs%ROWTYPE,
                                  p_port_cd      IN NUMBER,
                                  p_mfst_type    IN NUMBER,
                                  p_mfst_nbr     IN NUMBER,
                                  p_mfst_dt      IN DATE,
                                  p_bl_seq       IN NUMBER,
                                  p_curr_port_cd IN NUMBER,
                                  p_user_id      IN VARCHAR2,
                                  p_ws_id        IN VARCHAR2)
    IS
    BEGIN
        DELETE shpmts_trnfr_items sti
         WHERE sti.srce_port_cd = p_port_cd AND sti.mfst_type = p_mfst_type AND sti.vssl_mfst_nbr = p_mfst_nbr
           AND sti.vssl_mfst_dt = p_mfst_dt AND sti.bl_seq = p_bl_seq;
        add_activity(c_subject_bl, 33, bl_key(p_port_cd, p_mfst_type, p_mfst_nbr, p_mfst_dt, p_bl_seq),
                     p_curr_port_cd, p_user_id, p_ws_id);
        CHANGE_SPECIFIC_BL_STATUS(p_port_cd, p_mfst_type, p_mfst_nbr, p_mfst_dt, p_bl_seq, 0,
                                  p_letter.srce_port_cd, p_curr_port_cd);
    END DETACH_SPECIFIC_BL;

    -- PU CHK_BL_ATTCHD_VYG: the BL already in another voyage / transfer manifest -> the Forms INFORMATION text
    FUNCTION CHK_BL_ATTCHD_VYG (p_letter IN shpmts_trnfr_letrs%ROWTYPE,
                                p_mfst   IN shpmts_trnfr_mfsts%ROWTYPE,
                                p_bl_seq IN NUMBER) RETURN VARCHAR2
    IS
        v_vyg_nbr  NUMBER;
        v_vyg_dt   DATE;
        v_mfst_nbr NUMBER;
        v_mfst_dt  DATE;
    BEGIN
        SELECT tm.vyg_mfst_nbr, tm.vyg_mfst_dt, tm.vyg_nbr, tm.vyg_dt INTO v_mfst_nbr, v_mfst_dt, v_vyg_nbr, v_vyg_dt
          FROM shpmts_trnfr_mfsts tm, shpmts_trnfr_items ti
         WHERE ti.srce_port_cd = p_mfst.srce_port_cd AND ti.mfst_type = 1 AND ti.vssl_mfst_nbr = p_mfst.vssl_mfst_nbr
           AND ti.vssl_mfst_dt = p_mfst.vssl_mfst_dt AND ti.bl_seq = p_bl_seq AND ROWNUM = 1
           AND tm.srce_port_cd = ti.srce_port_cd AND tm.vyg_mfst_nbr = ti.vyg_mfst_nbr AND tm.vyg_mfst_dt = ti.vyg_mfst_dt;
        IF v_vyg_nbr IS NOT NULL AND v_mfst_nbr IS NOT NULL
           AND (v_vyg_nbr != p_letter.vyg_nbr OR v_vyg_dt != p_letter.vyg_dt
                OR v_mfst_nbr != p_mfst.vyg_mfst_nbr OR v_mfst_dt != p_mfst.vyg_mfst_dt) THEN
            RETURN ' البوليصة مرتبطة على الرحلة رقم ' || v_vyg_nbr || '  بتاريخ ' || TO_CHAR(v_vyg_dt, 'MI-MM-YYYY')
                   || ' بالمانفيست رقم ' || v_mfst_nbr || ' بتاريخ ' || TO_CHAR(v_mfst_dt, 'MI-MM-YYYY');
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END CHK_BL_ATTCHD_VYG;

    -- PU GET_CNTNR_ATTACHED_VYG_MSG: the container already in a voyage -> the Forms INFORMATION text, else NULL
    FUNCTION GET_CNTNR_ATTACHED_VYG_MSG (p_port_cd IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                                         p_cntnr_seq IN NUMBER) RETURN VARCHAR2
    IS
        v_vyg_nbr  NUMBER;
        v_vyg_dt   DATE;
        v_mfst_nbr NUMBER;
        v_mfst_dt  DATE;
    BEGIN
        SELECT tm.vyg_mfst_nbr, tm.vyg_mfst_dt, tm.vyg_nbr, tm.vyg_dt INTO v_mfst_nbr, v_mfst_dt, v_vyg_nbr, v_vyg_dt
          FROM vssl_bl_items vbi, shpmts_trnfr_items ti, shpmts_trnfr_mfsts tm
         WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = 1 AND vbi.mfst_nbr = p_mfst_nbr AND vbi.mfst_dt = p_mfst_dt
           AND vbi.cntnr_seq = p_cntnr_seq AND ROWNUM = 1
           AND vbi.port_cd = ti.srce_port_cd AND vbi.mfst_type = ti.mfst_type AND vbi.mfst_nbr = ti.vssl_mfst_nbr
           AND vbi.mfst_dt = ti.vssl_mfst_dt AND vbi.bl_seq = ti.bl_seq
           AND tm.srce_port_cd = ti.srce_port_cd AND tm.vyg_mfst_nbr = ti.vyg_mfst_nbr AND tm.vyg_mfst_dt = ti.vyg_mfst_dt;
        RETURN 'الحاوية مرتبطة على الرحلة رقم ' || v_vyg_nbr || '  بتاريخ ' || TO_CHAR(v_vyg_dt, 'MI-MM-YYYY')
               || ' بالمانفيست رقم ' || v_mfst_nbr || ' بتاريخ ' || TO_CHAR(v_mfst_dt, 'MI-MM-YYYY');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END GET_CNTNR_ATTACHED_VYG_MSG;

    -- PU DISP_BL_STATUS: the CIC_AMSG text of a BL status (18-445 .. 18-485), NULL for other statuses
    FUNCTION DISP_BL_STATUS (p_bl_sta IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF p_bl_sta BETWEEN 0 AND 8 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 445 + p_bl_sta * 5);
        END IF;
        RETURN NULL;
    END DISP_BL_STATUS;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_rowid VARCHAR2(30);
        v_cnt   NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        v_rowid := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 221001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_letrs stl WHERE stl.ROWID = CHARTOROWID(v_rowid);
        P_PAGE_PK := CASE WHEN v_cnt = 1 THEN v_rowid END;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    PROCEDURE VOYAGE_CONTEXT (P_PAGE_PK      IN     VARCHAR2,
                              P_SRCE_PORT_CD    OUT NUMBER,
                              P_VYG_NBR         OUT NUMBER,
                              P_VYG_DT          OUT VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
    BEGIN
        P_SRCE_PORT_CD := v_letter.srce_port_cd;
        P_VYG_NBR      := v_letter.vyg_nbr;
        P_VYG_DT       := FORMS_APX.HIJRI_TEXT(v_letter.vyg_dt);
    END VOYAGE_CONTEXT;

    PROCEDURE OPEN_DIALOG (P_BLOCK        IN     VARCHAR2,
                           P_PAGE_PK      IN     VARCHAR2,
                           P_VYG_MFST_NBR IN     NUMBER,
                           P_VYG_MFST_DT  IN     VARCHAR2,
                           APP_ID         IN     NUMBER,
                           P_CALL_URL        OUT VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst   shpmts_trnfr_mfsts%ROWTYPE;
        v_page   NUMBER := CASE P_BLOCK WHEN 'TRNFR_MTHDS' THEN c_page_methods
                                        WHEN 'SHPMTS_TRNFR_ITEMS' THEN c_page_items ELSE c_page_mfsts END;
    BEGIN
        IF v_page = c_page_items THEN
            v_mfst := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);   -- 'اختر مانفيست النقل ...'
            NULL;   -- the dialog reads the manifest from P2210_VYG_MFST_NBR / _DT (submitted by the add button)
        END IF;
        IF v_page > 0 THEN
            P_CALL_URL := APEX_PAGE.GET_URL(p_application => APP_ID, p_page => v_page, p_clear_cache => TO_CHAR(v_page),
                                            p_triggering_element => 'apex.jQuery(document)');
        END IF;
    END OPEN_DIALOG;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_VYG_OPRTN       IN     NUMBER,
                                  P_CURR_PORT_CD    IN     NUMBER,
                                  P_SRCE_PORT_CD    IN OUT NUMBER,
                                  P_DEST_PORT_CD    IN OUT NUMBER,
                                  P_VYG_PORT_NAME      OUT VARCHAR2,
                                  P_DEST_PORT_NAME     OUT VARCHAR2,
                                  P_VYG_STA_CD      IN OUT NUMBER)
    IS
    BEGIN
        IF NVL(P_VYG_OPRTN, 2) = 1 THEN          -- PREPARE VOYAGE
            P_SRCE_PORT_CD := NVL(P_SRCE_PORT_CD, P_CURR_PORT_CD);
        ELSE                                     -- MAINTAIN VYG IN DESTINATION PORT (parameter default 2)
            P_DEST_PORT_CD := NVL(P_DEST_PORT_CD, P_CURR_PORT_CD);
        END IF;
        P_VYG_STA_CD := NVL(P_VYG_STA_CD, 1);     -- item default
        -- PU FILL_PORT_FLDS
        P_VYG_PORT_NAME  := port_name(P_SRCE_PORT_CD);
        P_DEST_PORT_NAME := port_name(P_DEST_PORT_CD);
    END WHEN_CREATE_RECORD;

    PROCEDURE CHK_USR_STAT (P_PAGE_PK        IN     VARCHAR2,
                            V_USR_TYPE       IN     NUMBER,
                            P_HEADER_UPDATE     OUT VARCHAR2,
                            P_DETAILS_CHANGE    OUT VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NULL THEN                -- new record: VYG_STA_CD default 1
            rules(1, V_USR_TYPE, P_HEADER_UPDATE, P_DETAILS_CHANGE);
        ELSE
            v_letter := letter(P_PAGE_PK);
            rules(v_letter.vyg_sta_cd, V_USR_TYPE, P_HEADER_UPDATE, P_DETAILS_CHANGE);
        END IF;
    END CHK_USR_STAT;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_LETRS
    -- =========================================================================
    FUNCTION HEADER_UPDATE_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                       V_USR_TYPE IN NUMBER)
       RETURN VARCHAR2
    IS
        v_update  VARCHAR2(1);
        v_details VARCHAR2(1);
    BEGIN
        CHK_USR_STAT(P_PAGE_PK, V_USR_TYPE, v_update, v_details);
        RETURN CASE WHEN v_update = 'N' THEN c_msg_no_update END;
    END HEADER_UPDATE_VALIDATION;

    FUNCTION SRCE_PORT_CD_VALIDATION (P_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_SRCE_PORT_CD IS NOT NULL AND port_name(P_SRCE_PORT_CD, 1) IS NULL THEN
            RETURN c_msg_srce_port;
        END IF;
        RETURN NULL;
    END SRCE_PORT_CD_VALIDATION;

    PROCEDURE SRCE_PORT_CD_VALIDATE_ITEM (P_SRCE_PORT_CD  IN     NUMBER,
                                          P_VYG_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_VYG_PORT_NAME := port_name(P_SRCE_PORT_CD, 1);
        FORMS_APX.CHECK_ERROR(SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD));
    END SRCE_PORT_CD_VALIDATE_ITEM;

    FUNCTION DEST_PORT_CD_VALIDATION (P_DEST_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_DEST_PORT_CD IS NOT NULL AND port_name(P_DEST_PORT_CD, 1) IS NULL THEN
            RETURN c_msg_dest_port;
        END IF;
        RETURN NULL;
    END DEST_PORT_CD_VALIDATION;

    PROCEDURE DEST_PORT_CD_VALIDATE_ITEM (P_DEST_PORT_CD   IN     NUMBER,
                                          P_DEST_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_DEST_PORT_NAME := port_name(P_DEST_PORT_CD, 1);   -- PU DISP_DEST_PORT_NM
        FORMS_APX.CHECK_ERROR(DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD));
    END DEST_PORT_CD_VALIDATE_ITEM;

    PROCEDURE VYG_NBR_WHEN_VALIDATE_ITEM (P_SRCE_PORT_CD IN     NUMBER,
                                          P_VYG_NBR      IN     NUMBER,
                                          P_VYG_EXISTS      OUT VARCHAR2)
    IS
        v_port  NUMBER := P_SRCE_PORT_CD;
        v_nbr   NUMBER := P_VYG_NBR;
        v_count NUMBER;
    BEGIN
        P_VYG_EXISTS := 'N';
        IF v_nbr IS NULL THEN
            RETURN;                              -- a new voyage gets its number in PRE-INSERT
        END IF;
        SELECT COUNT(stl.vyg_nbr) INTO v_count FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = v_port AND stl.vyg_nbr = v_nbr;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 44);   -- لا يوجد رحلة نقل بهذا الرقم ..
        ELSIF v_count = 1 THEN
            P_VYG_EXISTS := 'Y';                 -- :GLOBAL.EXEC_QRY_NOW = 1 -> EXECUTE_QUERY
        ELSE
            P_VYG_EXISTS := 'M';                 -- CALL_TRNFR_VYGS_LOV -> search page 221001
        END IF;
    END VYG_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                        P_VYG_NBR      IN NUMBER)
       RETURN VARCHAR2
    IS
        v_port  NUMBER := P_SRCE_PORT_CD;
        v_nbr   NUMBER := P_VYG_NBR;
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT ROWIDTOCHAR(stl.ROWID) INTO v_rowid FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = v_port AND stl.vyg_nbr = v_nbr;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END PRE_QUERY;

    FUNCTION VYG_DT_VALIDATION (P_VYG_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_VYG_DT);
    BEGIN
        IF v_error IS NOT NULL OR P_VYG_DT IS NULL THEN
            RETURN v_error;
        END IF;
        IF hijdate_db.hij_date_diff_in_days(FORMS_APX.CUR_HIJ_DATE, hdate(P_VYG_DT)) > 5 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 46);   -- لا يجب أن يزيد عن تاريخ اليوم بأكثر من خمسة أيام
        END IF;
        RETURN NULL;
    END VYG_DT_VALIDATION;

    PROCEDURE VYG_DT_WHEN_VALIDATE_ITEM (P_VYG_DT         IN     VARCHAR2,
                                         P_VYG_DT_WARNING    OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(VYG_DT_VALIDATION(P_VYG_DT));
        IF P_VYG_DT IS NOT NULL
           AND hijdate_db.hij_date_diff_in_days(hdate(P_VYG_DT), FORMS_APX.CUR_HIJ_DATE) > 60 THEN
            P_VYG_DT_WARNING := FORMS_APX.ARABIC_MESSAGE(18, 247);   -- warning only (no RAISE in Forms)
        END IF;
    END VYG_DT_WHEN_VALIDATE_ITEM;

    FUNCTION VYG_UNLD_DT_VALIDATION (P_VYG_ARVL_DT IN VARCHAR2,
                                     P_VYG_UNLD_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_VYG_UNLD_DT);
    BEGIN
        IF v_error IS NOT NULL OR P_VYG_UNLD_DT IS NULL OR P_VYG_ARVL_DT IS NULL
           OR FORMS_APX.HIJRI_DATE_ERROR(P_VYG_ARVL_DT) IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF hijdate_db.compare_hij_dates(hdate(P_VYG_ARVL_DT), hdate(P_VYG_UNLD_DT)) = 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 49);   -- تاريخ تفريغ الرحلة يجب ألا يقل عن تاريخ وصولها
        END IF;
        RETURN NULL;
    END VYG_UNLD_DT_VALIDATION;

    PROCEDURE POST_QUERY (P_SRCE_PORT_CD   IN     NUMBER,
                          P_VYG_NBR        IN     NUMBER,
                          P_VYG_DT         IN     VARCHAR2,
                          P_DEST_PORT_CD   IN     NUMBER,
                          P_VYG_PORT_NAME     OUT VARCHAR2,
                          P_DEST_PORT_NAME    OUT VARCHAR2,
                          P_TOT_VYG_MFSTS     OUT NUMBER,
                          P_TOT_BLS           OUT NUMBER,
                          P_TOT_CNTNRS        OUT NUMBER,
                          P_TOT_CHASIH        OUT NUMBER)
    IS
    BEGIN
        P_VYG_PORT_NAME  := port_name(P_SRCE_PORT_CD);
        P_DEST_PORT_NAME := port_name(P_DEST_PORT_CD);
        DSP_TOTALS(P_SRCE_PORT_CD, P_VYG_NBR, hdate(P_VYG_DT), P_TOT_VYG_MFSTS, P_TOT_BLS, P_TOT_CNTNRS, P_TOT_CHASIH);
    END POST_QUERY;

    PROCEDURE PRE_INSERT (P_SRCE_PORT_CD    IN     NUMBER,
                          P_VYG_NBR         IN OUT NUMBER,
                          P_VYG_DT          IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
        v_today     DATE := FORMS_APX.CUR_HIJ_DATE;
        v_year_dt   DATE;
        v_error     VARCHAR2(1000);
        v_edi_start VARCHAR2(20);
        v_curr_port NUMBER := P_CURR_PORT_CD;
        v_nbr       NUMBER;
    BEGIN
        -- A.HASSAN 17-2-2008: no new voyages through the customs system after EDI_TRFMAF_STRT_DT
        BEGIN
            SELECT sps.var_value INTO v_edi_start FROM sc_port_setting sps
             WHERE sps.var_name = 'EDI_TRFMAF_STRT_DT' AND sps.sysobj_id = 18;
            IF v_edi_start <> 'NULL' AND TO_CHAR(v_today, 'RRRR-MM-MI') > v_edi_start THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_edi_voyages);
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        v_year_dt := revenue.get_fiscal_year_start(v_today, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package, as SPSS2110)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        -- SUGGESTION: the number is taken for the user's port (:PARAMETER.P_CURR_PORT_CD) while the row is saved with
        --             SRCE_PORT_CD; both are the same in the prepare mode (P_VYG_OPRTN = 1). Kept as Forms.
        SELECT NVL(MAX(stl.vyg_nbr), 0) + 1 INTO v_nbr FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = v_curr_port
           AND TO_CHAR(stl.vyg_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        P_VYG_NBR := v_nbr;
        add_activity(c_subject_voyage, 1, activity_key(P_SRCE_PORT_CD, P_VYG_NBR, hdate(P_VYG_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_SRCE_PORT_CD    IN     NUMBER,
                          P_VYG_NBR         IN     NUMBER,
                          P_VYG_DT          IN     VARCHAR2,
                          P_EDI_ACCOUNT_ID  IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
    BEGIN
        -- :GLOBAL.FROM_EXEC_FUNS = 0: a save of the page (the functions of phase 2 log their own activity)
        add_activity(c_subject_voyage, 2, activity_key(P_SRCE_PORT_CD, P_VYG_NBR, hdate(P_VYG_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        IF P_EDI_ACCOUNT_ID IS NOT NULL THEN
            sea_shpmt.enable_mafame;
        END IF;
    END PRE_UPDATE;

    PROCEDURE POST_UPDATE
    IS
    BEGIN
        sea_shpmt.disable_mafame;
    END POST_UPDATE;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);   -- Delete Allowed = false
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_MFSTS
    -- =========================================================================
    PROCEDURE MFSTS_NEW_RECORD_INSTANCE (P_PAGE_PK           IN     VARCHAR2,
                                         V_USR_TYPE          IN     NUMBER,
                                         P_SRCE_PORT_CD      IN     NUMBER,
                                         P_VYG_MFST_NBR      IN     NUMBER,
                                         P_VYG_MFST_DT       IN     VARCHAR2,
                                         P_INSERT_ALLOWED       OUT VARCHAR2,
                                         P_UPDATE_ALLOWED       OUT VARCHAR2,
                                         P_DELETE_ALLOWED       OUT VARCHAR2,
                                         P_VSSL_MFST_LOCKED     OUT VARCHAR2)
    IS
        v_update  VARCHAR2(1);
        v_details VARCHAR2(1);
        v_port    NUMBER := P_SRCE_PORT_CD;
        v_nbr     NUMBER := P_VYG_MFST_NBR;
        v_dt      DATE := hdate(P_VYG_MFST_DT);
        v_count   NUMBER;
    BEGIN
        CHK_USR_STAT(P_PAGE_PK, V_USR_TYPE, v_update, v_details);
        P_INSERT_ALLOWED := 'Y';
        P_UPDATE_ALLOWED := v_details;
        P_DELETE_ALLOWED := v_details;
        -- PU CHK_VYG_MFST_DTLS_EXIST: items of the transfer manifest -> VSSL_MFST_NBR not entrable
        SELECT COUNT(*) INTO v_count FROM shpmts_trnfr_items sti
         WHERE sti.srce_port_cd = v_port AND sti.vyg_mfst_nbr = v_nbr AND sti.vyg_mfst_dt = v_dt;
        P_VSSL_MFST_LOCKED := CASE WHEN v_count > 0 THEN 'Y' ELSE 'N' END;
    END MFSTS_NEW_RECORD_INSTANCE;

    PROCEDURE MFSTS_POST_QUERY (P_SRCE_PORT_CD     IN     NUMBER,
                                P_VSSL_MFST_TYPE   IN     NUMBER,
                                P_VSSL_MFST_NBR    IN     NUMBER,
                                P_VSSL_MFST_DT     IN     VARCHAR2,
                                P_VM_SHIP_CD          OUT NUMBER,
                                P_VSSL_ARBC_NAME      OUT VARCHAR2,
                                P_VM_SHPG_AGNT_NBR    OUT NUMBER,
                                P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                P_VM_VYG_NBR          OUT VARCHAR2,
                                P_VM_ARRVL_DT         OUT VARCHAR2,
                                P_VM_UNLD_DT          OUT VARCHAR2)
    IS
    BEGIN
        DISP_MFST_DATA(P_SRCE_PORT_CD, P_VSSL_MFST_TYPE, P_VSSL_MFST_NBR, hdate(P_VSSL_MFST_DT), P_VM_SHIP_CD,
                       P_VSSL_ARBC_NAME, P_VM_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME, P_VM_VYG_NBR, P_VM_ARRVL_DT, P_VM_UNLD_DT);
    END MFSTS_POST_QUERY;

    FUNCTION VYG_MFST_NBR_VALIDATION (P_VYG_MFST_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN P_VYG_MFST_NBR IS NULL THEN FORMS_APX.ARABIC_MESSAGE(18, 555) END;   -- يجب تسجيل رقم مانفيست النقل
    END VYG_MFST_NBR_VALIDATION;

    FUNCTION VSSL_MFST_NBR_VALIDATION (P_SRCE_PORT_CD   IN NUMBER,
                                       P_VSSL_MFST_TYPE IN NUMBER,
                                       P_VSSL_MFST_NBR  IN NUMBER,
                                       P_VSSL_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port  NUMBER := P_SRCE_PORT_CD;
        v_type  NUMBER := NVL(P_VSSL_MFST_TYPE, 1);
        v_nbr   NUMBER := P_VSSL_MFST_NBR;
        v_dt    DATE;
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL THEN
            RETURN c_msg_vssl_req;                -- Forms: RAISE FORM_TRIGGER_FAILURE without a message
        END IF;
        IF P_VSSL_MFST_DT IS NOT NULL THEN
            v_dt := hdate(P_VSSL_MFST_DT);
        END IF;
        SELECT COUNT(vm.mfst_nbr) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = v_port AND vm.mfst_nbr = v_nbr AND vm.mfst_type = v_type
           AND vm.mfst_dt = NVL(v_dt, vm.mfst_dt);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 51);   -- لا يوجد مانفيست باخرة بهذا الرقم ..
        ELSIF v_count > 1 THEN
            RETURN c_msg_vssl_list;                -- Forms: DO_KEY('LIST_VALUES')
        END IF;
        RETURN NULL;
    END VSSL_MFST_NBR_VALIDATION;

    PROCEDURE VSSL_MFST_NBR_VALIDATE_ITEM (P_SRCE_PORT_CD     IN     NUMBER,
                                           P_VSSL_MFST_TYPE   IN     NUMBER,
                                           P_VSSL_MFST_NBR    IN     NUMBER,
                                           P_VSSL_MFST_DT        OUT VARCHAR2,
                                           P_VM_SHIP_CD          OUT NUMBER,
                                           P_VSSL_ARBC_NAME      OUT VARCHAR2,
                                           P_VM_SHPG_AGNT_NBR    OUT NUMBER,
                                           P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                           P_VM_VYG_NBR          OUT VARCHAR2,
                                           P_VM_ARRVL_DT         OUT VARCHAR2,
                                           P_VM_UNLD_DT          OUT VARCHAR2)
    IS
        v_port NUMBER := P_SRCE_PORT_CD;
        v_type NUMBER := NVL(P_VSSL_MFST_TYPE, 1);
        v_nbr  NUMBER := P_VSSL_MFST_NBR;
        v_dt   DATE;
    BEGIN
        FORMS_APX.CHECK_ERROR(VSSL_MFST_NBR_VALIDATION(P_SRCE_PORT_CD, P_VSSL_MFST_TYPE, P_VSSL_MFST_NBR, NULL));
        SELECT vm.mfst_dt INTO v_dt FROM vssl_mfsts vm
         WHERE vm.port_cd = v_port AND vm.mfst_nbr = v_nbr AND vm.mfst_type = v_type;
        P_VSSL_MFST_DT := FORMS_APX.HIJRI_TEXT(v_dt);
        DISP_MFST_DATA(P_SRCE_PORT_CD, v_type, P_VSSL_MFST_NBR, v_dt, P_VM_SHIP_CD, P_VSSL_ARBC_NAME, P_VM_SHPG_AGNT_NBR,
                       P_AGNT_ARBC_NAME, P_VM_VYG_NBR, P_VM_ARRVL_DT, P_VM_UNLD_DT);
    END VSSL_MFST_NBR_VALIDATE_ITEM;

    PROCEDURE VSSL_MFST_LOV_BUT_SELECTED (P_VSSL_MFST_LOV_BUT IN     VARCHAR2,
                                          P_VSSL_MFST_NBR        OUT NUMBER,
                                          P_VSSL_MFST_DT         OUT VARCHAR2,
                                          P_VM_SHIP_CD           OUT NUMBER,
                                          P_VSSL_ARBC_NAME       OUT VARCHAR2,
                                          P_VM_SHPG_AGNT_NBR     OUT NUMBER,
                                          P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                          P_VM_VYG_NBR           OUT VARCHAR2,
                                          P_VM_ARRVL_DT          OUT VARCHAR2,
                                          P_VM_UNLD_DT           OUT VARCHAR2)
    IS
        v_row   vssl_mfsts%ROWTYPE;
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(P_VSSL_MFST_LOV_BUT);
    BEGIN
        IF v_rowid IS NULL THEN
            RETURN;
        END IF;
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(v_rowid);
        P_VSSL_MFST_NBR := v_row.mfst_nbr;
        P_VSSL_MFST_DT  := FORMS_APX.HIJRI_TEXT(v_row.mfst_dt);
        DISP_MFST_DATA(v_row.port_cd, v_row.mfst_type, v_row.mfst_nbr, v_row.mfst_dt, P_VM_SHIP_CD, P_VSSL_ARBC_NAME,
                       P_VM_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME, P_VM_VYG_NBR, P_VM_ARRVL_DT, P_VM_UNLD_DT);
    END VSSL_MFST_LOV_BUT_SELECTED;

    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_INSERT (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_VYG_NBR         IN     NUMBER,
                                             P_VYG_DT          IN     VARCHAR2,
                                             P_DEST_PORT_CD    IN OUT VARCHAR2,
                                             P_PORT_TYPE       IN     NUMBER,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
        v_port    NUMBER := P_SRCE_PORT_CD;
        v_mfst    NUMBER := P_VYG_MFST_NBR;
        v_vyg_nbr NUMBER := P_VYG_NBR;
        v_vyg_dt  DATE := hdate(P_VYG_DT);
        v_mf_dt   DATE;
    BEGIN
        IF P_PORT_TYPE = 2 THEN
            P_DEST_PORT_CD := P_CURR_PORT_CD;
        END IF;
        BEGIN
            SELECT stm.vyg_mfst_dt INTO v_mf_dt FROM shpmts_trnfr_mfsts stm
             WHERE stm.srce_port_cd = v_port AND stm.vyg_mfst_nbr = v_mfst
               AND stm.vyg_nbr = v_vyg_nbr AND stm.vyg_dt = v_vyg_dt;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
            WHEN TOO_MANY_ROWS THEN              -- Forms: WHEN OTHERS -> RAISE FORM_TRIGGER_FAILURE
                v_mf_dt := v_vyg_dt;
        END;
        IF v_mf_dt IS NOT NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_mfst_twice || TO_CHAR(v_mf_dt, 'MI-MM-RRRR'));
        END IF;
        add_activity(c_subject_manifest, 1, activity_key(P_SRCE_PORT_CD, P_VYG_MFST_NBR, hdate(P_VYG_MFST_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END SHPMTS_TRNFR_MFSTS_PRE_INSERT;

    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_UPDATE (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
    BEGIN
        add_activity(c_subject_manifest, 2, activity_key(P_SRCE_PORT_CD, P_VYG_MFST_NBR, hdate(P_VYG_MFST_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END SHPMTS_TRNFR_MFSTS_PRE_UPDATE;

    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_DELETE (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_PORT_TYPE       IN     NUMBER,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
    BEGIN
        IF P_PORT_TYPE = 2 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        add_activity(c_subject_manifest, 3, activity_key(P_SRCE_PORT_CD, P_VYG_MFST_NBR, hdate(P_VYG_MFST_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END SHPMTS_TRNFR_MFSTS_PRE_DELETE;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_ITEMS
    -- =========================================================================
    PROCEDURE ITEMS_CONTEXT (P_PAGE_PK       IN     VARCHAR2,
                             P_VYG_MFST_NBR  IN     NUMBER,
                             P_VYG_MFST_DT   IN     VARCHAR2,
                             P_SRCE_PORT_CD     OUT NUMBER,
                             P_VYG_NBR          OUT NUMBER,
                             P_VYG_DT           OUT VARCHAR2,
                             P_VSSL_MFST_NBR    OUT NUMBER,
                             P_VSSL_MFST_DT     OUT VARCHAR2,
                             P_MFST_TYPE        OUT NUMBER,
                             P_LETRS_DEST_PORT_CD OUT NUMBER)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst   shpmts_trnfr_mfsts%ROWTYPE := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);
    BEGIN
        P_SRCE_PORT_CD  := v_mfst.srce_port_cd;
        P_VYG_NBR       := v_letter.vyg_nbr;
        P_VYG_DT        := FORMS_APX.HIJRI_TEXT(v_letter.vyg_dt);
        P_VSSL_MFST_NBR := v_mfst.vssl_mfst_nbr;
        P_VSSL_MFST_DT  := FORMS_APX.HIJRI_TEXT(v_mfst.vssl_mfst_dt);
        P_MFST_TYPE     := 1;                    -- WHEN-CREATE-RECORD
        P_LETRS_DEST_PORT_CD := v_letter.dest_port_cd;   -- :SHPMTS_TRNFR_LETRS.DEST_PORT_CD (LOV_VSSL_BLS)
    END ITEMS_CONTEXT;

    PROCEDURE ITEMS_NEW_RECORD_INSTANCE (P_PAGE_PK        IN     VARCHAR2,
                                         V_USR_TYPE       IN     NUMBER,
                                         P_INSERT_ALLOWED    OUT VARCHAR2,
                                         P_DELETE_ALLOWED    OUT VARCHAR2,
                                         P_VYG_STA_CD        OUT NUMBER)
    IS
        v_update  VARCHAR2(1);
        v_details VARCHAR2(1);
    BEGIN
        CHK_USR_STAT(P_PAGE_PK, V_USR_TYPE, v_update, v_details);
        P_INSERT_ALLOWED := 'Y';                 -- MAKE_BLOCK_FULL_OPERATION(..., TRUE, FALSE, ...) in every branch
        P_DELETE_ALLOWED := v_details;
        P_VYG_STA_CD     := letter(P_PAGE_PK).vyg_sta_cd;
    END ITEMS_NEW_RECORD_INSTANCE;

    PROCEDURE ITEMS_POST_QUERY (P_SRCE_PORT_CD          IN     NUMBER,
                                P_MFST_TYPE             IN     NUMBER,
                                P_VSSL_MFST_NBR         IN     NUMBER,
                                P_VSSL_MFST_DT          IN     VARCHAR2,
                                P_BL_SEQ                IN     NUMBER,
                                P_BL_ITEM_SEQ           IN OUT NUMBER,
                                P_BL_NBR                   OUT VARCHAR2,
                                P_SHPMT_TYPE_CD            OUT NUMBER,
                                P_VB_OWNER_NBR             OUT NUMBER,
                                P_OWNER_NAME               OUT VARCHAR2,
                                P_VB_SHPG_AGNT_NBR         OUT NUMBER,
                                P_L_SHAG_AGNT_ARBC_NAME    OUT VARCHAR2,
                                P_BL_CNTNRS_QTY            OUT NUMBER,
                                P_BL_TOT_ITEMS             OUT NUMBER,
                                P_BL_TOT_KG_WGT            OUT NUMBER,
                                P_VBI_EDI_STA_CD           OUT NUMBER,
                                P_VBI_CNTNR_SEQ            OUT NUMBER,
                                P_CNTNR_MRK                OUT VARCHAR2,
                                P_CNTNR_TYPE_CD            OUT NUMBER,
                                P_L_CNTT_CNTNR_TYPE        OUT VARCHAR2,
                                P_ITEM_GDS_DESC            OUT VARCHAR2,
                                P_VBI_ACTL_QTY             OUT NUMBER,
                                P_VBI_ACTL_WGT             OUT NUMBER,
                                P_ITEM_MARK                OUT VARCHAR2)
    IS
        v_port NUMBER := P_SRCE_PORT_CD;
        v_type NUMBER := NVL(P_MFST_TYPE, 1);
        v_nbr  NUMBER := P_VSSL_MFST_NBR;
        v_dt   DATE := hdate(P_VSSL_MFST_DT);
        v_bl   NUMBER := P_BL_SEQ;
        v_item NUMBER := P_BL_ITEM_SEQ;
    BEGIN
        IF v_bl IS NULL THEN
            RETURN;
        END IF;
        IF v_item IS NULL THEN                   -- PU DISP_BL_ITEM_DATA: the first item of the BL (ROWNUM = 1)
            SELECT MIN(vbi.item_seq) INTO v_item FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_port AND vbi.mfst_type = v_type AND vbi.mfst_nbr = v_nbr AND vbi.mfst_dt = v_dt
               AND vbi.bl_seq = v_bl;
            P_BL_ITEM_SEQ := v_item;
        END IF;
        -- CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST
        SELECT vbi.edi_sta_cd, vbi.cntnr_seq, vbi.item_gds_desc, vbi.actl_qty, vbi.actl_wgt, vbi.item_mark,
               l_vc.cntnr_mrk, l_vc.cntnr_type_cd, l_cntt.cntnr_type, vb.bl_nbr, vb.shpmt_type_cd, vb.owner_nbr,
               vb.shpg_agnt_nbr, vb.bl_cntnrs_qty, vb.bl_tot_items, vb.bl_tot_kg_wgt, bo.owner_name, l_shag.agnt_arbc_name
          INTO ITEMS_POST_QUERY.P_VBI_EDI_STA_CD, ITEMS_POST_QUERY.P_VBI_CNTNR_SEQ, ITEMS_POST_QUERY.P_ITEM_GDS_DESC,
               ITEMS_POST_QUERY.P_VBI_ACTL_QTY, ITEMS_POST_QUERY.P_VBI_ACTL_WGT, ITEMS_POST_QUERY.P_ITEM_MARK,
               ITEMS_POST_QUERY.P_CNTNR_MRK, ITEMS_POST_QUERY.P_CNTNR_TYPE_CD, ITEMS_POST_QUERY.P_L_CNTT_CNTNR_TYPE,
               ITEMS_POST_QUERY.P_BL_NBR, ITEMS_POST_QUERY.P_SHPMT_TYPE_CD, ITEMS_POST_QUERY.P_VB_OWNER_NBR,
               ITEMS_POST_QUERY.P_VB_SHPG_AGNT_NBR, ITEMS_POST_QUERY.P_BL_CNTNRS_QTY, ITEMS_POST_QUERY.P_BL_TOT_ITEMS,
               ITEMS_POST_QUERY.P_BL_TOT_KG_WGT, ITEMS_POST_QUERY.P_OWNER_NAME, ITEMS_POST_QUERY.P_L_SHAG_AGNT_ARBC_NAME
          FROM vssl_bl_items vbi, vssl_cntnrs l_vc, cntnr_types l_cntt, vssl_bls vb, bl_owners bo, shpg_agnts l_shag
         WHERE vbi.port_cd = v_port AND vbi.mfst_nbr = v_nbr AND vbi.mfst_type = v_type AND vbi.mfst_dt = v_dt
           AND vbi.item_seq = v_item AND vbi.bl_seq = v_bl
           AND l_vc.port_cd (+) = vbi.port_cd AND l_vc.mfst_nbr (+) = vbi.mfst_nbr AND l_vc.mfst_type (+) = vbi.mfst_type
           AND l_vc.mfst_dt (+) = vbi.mfst_dt AND l_vc.cntnr_seq (+) = vbi.cntnr_seq
           AND l_cntt.cntnr_type_cd (+) = l_vc.cntnr_type_cd
           AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr AND vb.mfst_dt (+) = vbi.mfst_dt
           AND vb.bl_seq (+) = vbi.bl_seq AND vb.port_cd (+) = vbi.port_cd
           AND bo.port_cd (+) = vb.port_cd AND bo.mfst_nbr (+) = vb.mfst_nbr AND bo.mfst_dt (+) = vb.mfst_dt
           AND bo.mfst_type (+) = vb.mfst_type AND bo.owner_nbr (+) = vb.owner_nbr
           AND l_shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;                                -- Forms: 'لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات' (information)
    END ITEMS_POST_QUERY;

    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                P_VYG_MFST_NBR IN NUMBER,
                                P_VYG_MFST_DT  IN VARCHAR2,
                                P_BL_SEQ       IN NUMBER,
                                P_CURR_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst   shpmts_trnfr_mfsts%ROWTYPE := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);
        v_bl     vssl_bls%ROWTYPE;
        v_seq    NUMBER := P_BL_SEQ;
        v_msg    VARCHAR2(4000);
    BEGIN
        IF v_seq IS NULL THEN
            RETURN FORMS_APX.REQUIRED_VALIDATION(NULL, 'مسلسل بوليصة');   -- Forms: FTF without a message
        END IF;
        BEGIN
            SELECT * INTO v_bl FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.srce_port_cd AND vb.mfst_type = 1 AND vb.mfst_nbr = v_mfst.vssl_mfst_nbr
               AND vb.mfst_dt = v_mfst.vssl_mfst_dt AND vb.bl_seq = v_seq;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 255);
        END;
        IF v_bl.dlvry_port_cd != v_letter.dest_port_cd THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, CASE WHEN v_bl.dlvry_port_cd != P_CURR_PORT_CD THEN 52 ELSE 525 END);
        ELSIF v_bl.strg_loc_cd <> 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 366);
        ELSIF v_bl.bl_sta_cd NOT IN (0, 1, 21) THEN
            IF v_bl.bl_sta_cd = 8 THEN
                v_msg := CHK_BL_ATTCHD_VYG(v_letter, v_mfst, v_seq);
                -- SUGGESTION: a BL with status 8 already in this voyage is refused without a text in Forms
                RETURN NVL(v_msg, FORMS_APX.ARABIC_MESSAGE(18, 53));
            END IF;
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 53) || ' - ' || DISP_BL_STATUS(v_bl.bl_sta_cd);
        ELSIF v_bl.bl_stg_cd != 5 THEN           -- APPROVED AND ACCEPTED BL
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 54);
        ELSIF v_bl.pnlty_sta = 2 THEN            -- SHORTAGE BL (NOT ARRIVED)
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 56);
        ELSIF v_bl.edi_sta_cd = 4 THEN           -- PENDING BL
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 416);
        ELSIF v_bl.bl_sta_cd IN (1, 21) THEN
            RETURN CHK_BL_ATTCHD_VYG(v_letter, v_mfst, v_seq);   -- in another voyage -> refused
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    PROCEDURE SHPMTS_TRNFR_ITEMS_ON_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                            P_VYG_MFST_NBR     IN     NUMBER,
                                            P_VYG_MFST_DT      IN     VARCHAR2,
                                            P_BL_SEQ           IN     NUMBER,
                                            P_TRNSPRT_CAR_MRK  IN     VARCHAR2,
                                            P_PORT_TYPE        IN     NUMBER,
                                            P_CURR_PORT_CD     IN     NUMBER,
                                            SSO_APP_USER       IN     VARCHAR2,
                                            P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst   shpmts_trnfr_mfsts%ROWTYPE := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);
        v_dest   NUMBER := CASE WHEN P_PORT_TYPE = 2 THEN P_CURR_PORT_CD END;
        v_bl_seq NUMBER := P_BL_SEQ;
        v_car    VARCHAR2(100) := P_TRNSPRT_CAR_MRK;
        v_seq    NUMBER;
    BEGIN
        IF v_letter.vyg_sta_cd = 6 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 246);
        END IF;
        -- PRE-INSERT
        add_activity(c_subject_bl, 32, bl_key(v_mfst.srce_port_cd, NVL(v_mfst.vssl_mfst_type, 1), v_mfst.vssl_mfst_nbr,
                                              v_mfst.vssl_mfst_dt, v_bl_seq),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        -- ON-INSERT -> PU ATTCH_BL_ITEMS: every item of the BL (MFST_TYPE 1)
        FOR r IN (SELECT vbi.item_seq, vbi.actl_qty, vbi.actl_wgt FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = v_mfst.srce_port_cd AND vbi.mfst_type = 1
                     AND vbi.mfst_nbr = v_mfst.vssl_mfst_nbr AND vbi.mfst_dt = v_mfst.vssl_mfst_dt
                     AND vbi.bl_seq = v_bl_seq) LOOP
            v_seq := GET_NEXT_TI_SEQ(v_mfst.srce_port_cd, v_mfst.vyg_mfst_nbr, v_mfst.vyg_mfst_dt, P_PORT_TYPE);
            INSERT INTO shpmts_trnfr_items (srce_port_cd, mfst_type, vyg_mfst_nbr, vyg_mfst_dt, prcsd_item_seq,
                                            vssl_mfst_nbr, vssl_mfst_dt, bl_seq, bl_item_seq, trnfr_qty, trnfr_wt,
                                            trnsprt_car_mrk, vyg_nbr, vyg_dt, dest_port_cd)
            VALUES (v_mfst.srce_port_cd, 1, v_mfst.vyg_mfst_nbr, v_mfst.vyg_mfst_dt, v_seq,
                    v_mfst.vssl_mfst_nbr, v_mfst.vssl_mfst_dt, v_bl_seq, r.item_seq, r.actl_qty, r.actl_wgt,
                    v_car, v_letter.vyg_nbr, v_letter.vyg_dt, v_dest);
        END LOOP;
        CHNG_BL_STATUS(1, v_letter, v_mfst, v_bl_seq, P_CURR_PORT_CD);
        -- POST-INSERT
        IF v_letter.edi_account_id IS NOT NULL THEN
            sea_shpmt.disable_mafame;
        END IF;
    END SHPMTS_TRNFR_ITEMS_ON_INSERT;

    PROCEDURE SHPMTS_TRNFR_ITEMS_ON_DELETE (P_PAGE_PK          IN     VARCHAR2,
                                            P_VYG_MFST_NBR     IN     NUMBER,
                                            P_VYG_MFST_DT      IN     VARCHAR2,
                                            P_BL_SEQ           IN     NUMBER,
                                            P_CURR_PORT_CD     IN     NUMBER,
                                            SSO_APP_USER       IN     VARCHAR2,
                                            P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst   shpmts_trnfr_mfsts%ROWTYPE := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);
        v_bl_seq NUMBER := P_BL_SEQ;
        v_bl_sta NUMBER;
    BEGIN
        -- PRE-DELETE
        add_activity(c_subject_bl, 33, bl_key(v_mfst.srce_port_cd, NVL(v_mfst.vssl_mfst_type, 1), v_mfst.vssl_mfst_nbr,
                                              v_mfst.vssl_mfst_dt, v_bl_seq),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        -- ON-DELETE
        IF v_letter.vyg_sta_cd = 6 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        BEGIN
            SELECT vb.bl_sta_cd INTO v_bl_sta FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.srce_port_cd AND vb.mfst_type = 1 AND vb.mfst_nbr = v_mfst.vssl_mfst_nbr
               AND vb.mfst_dt = v_mfst.vssl_mfst_dt AND vb.bl_seq = v_bl_seq;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END;
        IF v_bl_sta NOT IN (8, 21) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 244);   -- Forms: message, nothing deleted
        END IF;
        -- PU DETACH_BL_ITEMS: every item of the BL leaves the voyage
        DELETE shpmts_trnfr_items sti
         WHERE sti.srce_port_cd = v_mfst.srce_port_cd AND sti.mfst_type = 1 AND sti.vssl_mfst_nbr = v_mfst.vssl_mfst_nbr
           AND sti.vssl_mfst_dt = v_mfst.vssl_mfst_dt AND sti.bl_seq = v_bl_seq;
        CHNG_BL_STATUS(0, v_letter, v_mfst, v_bl_seq, P_CURR_PORT_CD);
        -- POST-DELETE
        IF v_letter.edi_account_id IS NOT NULL THEN
            sea_shpmt.disable_mafame;
        END IF;
    END SHPMTS_TRNFR_ITEMS_ON_DELETE;

    -- =========================================================================
    -- BLOCKS DUMMY / SHPMTS_TRNFR_ITEMS_CNTNR
    -- =========================================================================
    FUNCTION VAR_CNTNR_MRK_VALIDATION (P_VAR_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_txt VARCHAR2(50) := P_VAR_CNTNR_MRK;
        v_bad NUMBER := 0;
    BEGIN
        IF v_txt IS NULL THEN
            RETURN NULL;
        END IF;
        FOR i IN 1 .. 4 LOOP
            IF INSTR('ABCDEFGHIJKLMNOPQRSTUVWXYZ', NVL(SUBSTR(v_txt, i, 1), '#')) = 0 THEN
                v_bad := 1;
            END IF;
        END LOOP;
        IF NVL(SUBSTR(v_txt, 5, 1), '#') <> ' ' THEN
            v_bad := 1;
        END IF;
        IF NVL(LENGTH(SUBSTR(v_txt, 6)), 0) >= 4 THEN
            FOR i IN 6 .. LENGTH(v_txt) LOOP
                IF INSTR('0123456789', SUBSTR(v_txt, i, 1)) = 0 THEN
                    v_bad := 1;
                END IF;
            END LOOP;
        ELSE
            v_bad := 1;
        END IF;
        RETURN CASE WHEN v_bad = 1 THEN c_msg_cntnr_mrk END;
    END VAR_CNTNR_MRK_VALIDATION;

    PROCEDURE VAR_CNTNR_MRK_KEY_NEXT_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                           P_VYG_MFST_NBR     IN     NUMBER,
                                           P_VYG_MFST_DT      IN     VARCHAR2,
                                           P_VAR_CNTNR_MRK    IN     VARCHAR2,
                                           P_PORT_TYPE        IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_MESSAGE             OUT VARCHAR2)
    IS
        v_letter    shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_mfst      shpmts_trnfr_mfsts%ROWTYPE;
        v_mrk       VARCHAR2(50) := P_VAR_CNTNR_MRK;
        v_type      NUMBER;
        v_cntnr_seq NUMBER;
        v_found     NUMBER := 0;
    BEGIN
        IF v_letter.vyg_sta_cd = 6 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 246);
        END IF;
        FORMS_APX.CHECK_ERROR(VAR_CNTNR_MRK_VALIDATION(P_VAR_CNTNR_MRK));
        v_mfst := trnfr_manifest(v_letter, P_VYG_MFST_NBR, P_VYG_MFST_DT);
        v_type := NVL(v_mfst.vssl_mfst_type, 1);
        BEGIN
            SELECT vc.cntnr_seq INTO v_cntnr_seq FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_letter.srce_port_cd AND vc.mfst_type = v_type AND vc.mfst_nbr = v_mfst.vssl_mfst_nbr
               AND vc.mfst_dt = v_mfst.vssl_mfst_dt AND vc.cntnr_mrk = v_mrk;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr);
        END;
        -- cursor CNTNR_BLS: open BLs of the container for the destination port
        FOR r IN (SELECT DISTINCT vbi.bl_seq FROM vssl_bl_items vbi, vssl_bls vb
                   WHERE vbi.port_cd = v_letter.srce_port_cd AND vbi.mfst_type = v_type
                     AND vbi.mfst_nbr = v_mfst.vssl_mfst_nbr AND vbi.mfst_dt = v_mfst.vssl_mfst_dt
                     AND vbi.cntnr_seq = v_cntnr_seq AND vbi.item_sta_cd = 1
                     AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                     AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vb.dlvry_port_cd = v_letter.dest_port_cd
                     AND vb.strg_loc_cd = 0 AND vb.bl_stg_cd = 5 AND vb.pnlty_sta <> 2 AND NVL(vb.edi_sta_cd, 0) <> 4) LOOP
            ATTACH_SPECIFIC_BILL(v_letter, v_mfst, r.bl_seq, NULL, P_PORT_TYPE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            v_found := 1;
        END LOOP;
        IF v_found = 1 THEN
            P_MESSAGE := c_msg_cntnr_added;
        ELSE
            P_MESSAGE := GET_CNTNR_ATTACHED_VYG_MSG(v_letter.srce_port_cd, v_mfst.vssl_mfst_nbr, v_mfst.vssl_mfst_dt,
                                                    v_cntnr_seq);
            IF P_MESSAGE IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr_bls);
            END IF;
        END IF;
    END VAR_CNTNR_MRK_KEY_NEXT_ITEM;

    FUNCTION ITEMS_CNTNR_CONFIRM_TEXT (P_CNTNR_ROW_ID IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(P_CNTNR_ROW_ID);
        v_mrk   vssl_cntnrs.cntnr_mrk%TYPE;
        v_item  vssl_bl_items.item_mark%TYPE;
    BEGIN
        SELECT vc.cntnr_mrk, vbi.item_mark INTO v_mrk, v_item
          FROM shpmts_trnfr_items sti, vssl_bl_items vbi, vssl_cntnrs vc
         WHERE sti.ROWID = CHARTOROWID(v_rowid)
           AND vbi.port_cd = sti.srce_port_cd AND vbi.mfst_type = sti.mfst_type AND vbi.mfst_nbr = sti.vssl_mfst_nbr
           AND vbi.mfst_dt = sti.vssl_mfst_dt AND vbi.bl_seq = sti.bl_seq AND vbi.item_seq = sti.bl_item_seq
           AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr
           AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq;
        RETURN CASE WHEN v_mrk IS NOT NULL THEN c_msg_detach_all WHEN v_item IS NOT NULL THEN c_msg_detach_bl END;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN NULL;
    END ITEMS_CNTNR_CONFIRM_TEXT;

    PROCEDURE ITEMS_CNTNR_KEY_DELREC (P_PAGE_PK          IN     VARCHAR2,
                                      P_CNTNR_ROW_ID     IN     VARCHAR2,
                                      V_USR_TYPE         IN     NUMBER,
                                      P_CURR_PORT_CD     IN     NUMBER,
                                      SSO_APP_USER       IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                      P_MESSAGE             OUT VARCHAR2)
    IS
        v_letter  shpmts_trnfr_letrs%ROWTYPE := letter(P_PAGE_PK);
        v_rowid   VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(P_CNTNR_ROW_ID);
        v_sti     shpmts_trnfr_items%ROWTYPE;
        v_mrk     vssl_cntnrs.cntnr_mrk%TYPE;
        v_item    vssl_bl_items.item_mark%TYPE;
        v_cntnr   NUMBER;
        v_shpmt   NUMBER;
        v_update  VARCHAR2(1);
        v_details VARCHAR2(1);
    BEGIN
        rules(v_letter.vyg_sta_cd, V_USR_TYPE, v_update, v_details);
        IF v_letter.vyg_sta_cd = 6 OR v_details = 'N' THEN   -- SHPMTS_TRNFR_ITEMS_CNTNR Delete Allowed = false
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        BEGIN
            SELECT * INTO v_sti FROM shpmts_trnfr_items sti WHERE sti.ROWID = CHARTOROWID(v_rowid);
            -- CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN
            SELECT vbi.cntnr_seq, vbi.item_mark, vb.shpmt_type_cd, vc.cntnr_mrk INTO v_cntnr, v_item, v_shpmt, v_mrk
              FROM vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc
             WHERE vbi.port_cd = v_sti.srce_port_cd AND vbi.mfst_nbr = v_sti.vssl_mfst_nbr AND vbi.mfst_type = v_sti.mfst_type
               AND vbi.mfst_dt = v_sti.vssl_mfst_dt AND vbi.item_seq = v_sti.bl_item_seq AND vbi.bl_seq = v_sti.bl_seq
               AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
               AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
               AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_nbr (+) = vbi.mfst_nbr AND vc.mfst_type (+) = vbi.mfst_type
               AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq;
        EXCEPTION
            WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END;
        IF v_mrk IS NOT NULL AND v_shpmt <> 1 THEN
            -- cursor CNTNR_BLS: every BL of the container in this transfer manifest (status 8 / 21, not EDI pending)
            FOR r IN (SELECT DISTINCT vbi.bl_seq FROM vssl_bl_items vbi, vssl_bls vb, shpmts_trnfr_items sti
                       WHERE vbi.port_cd = v_letter.srce_port_cd AND vbi.mfst_type = v_sti.mfst_type
                         AND vbi.mfst_nbr = v_sti.vssl_mfst_nbr AND vbi.mfst_dt = v_sti.vssl_mfst_dt
                         AND vbi.cntnr_seq = v_cntnr AND vbi.port_cd = sti.srce_port_cd AND vbi.mfst_type = sti.mfst_type
                         AND vbi.mfst_nbr = sti.vssl_mfst_nbr AND vbi.mfst_dt = sti.vssl_mfst_dt
                         AND vbi.bl_seq = sti.bl_seq AND vbi.item_seq = sti.bl_item_seq
                         AND sti.srce_port_cd = v_letter.srce_port_cd AND sti.vyg_mfst_nbr = v_sti.vyg_mfst_nbr
                         AND sti.vyg_mfst_dt = v_sti.vyg_mfst_dt
                         AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                         AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                         AND NVL(vb.edi_sta_cd, 0) <> 4 AND vb.bl_sta_cd IN (8, 21)) LOOP
                DETACH_SPECIFIC_BL(v_letter, v_letter.srce_port_cd, v_sti.mfst_type, v_sti.vssl_mfst_nbr, v_sti.vssl_mfst_dt,
                                   r.bl_seq, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            END LOOP;
        ELSIF v_mrk IS NOT NULL OR v_item IS NOT NULL THEN   -- FCL container (shipment type 1) or a vehicle row
            DETACH_SPECIFIC_BL(v_letter, v_letter.srce_port_cd, v_sti.mfst_type, v_sti.vssl_mfst_nbr, v_sti.vssl_mfst_dt,
                               v_sti.bl_seq, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
        P_MESSAGE := c_msg_detached;
    END ITEMS_CNTNR_KEY_DELREC;

    -- =========================================================================
    -- BLOCK TRNFR_MTHDS
    -- =========================================================================
    PROCEDURE TRNFR_MTHDS_PRE_INSERT (P_SRCE_PORT_CD IN     NUMBER,
                                      P_VYG_NBR      IN     NUMBER,
                                      P_VYG_DT       IN     VARCHAR2,
                                      P_MTHD_SEQ        OUT NUMBER)
    IS
        v_port NUMBER := P_SRCE_PORT_CD;
        v_nbr  NUMBER := P_VYG_NBR;
        v_dt   DATE := hdate(P_VYG_DT);
        v_seq  NUMBER;
    BEGIN
        SELECT NVL(MAX(tm.mthd_seq) + 1, 1) INTO v_seq FROM trnfr_mthds tm
         WHERE tm.vyg_nbr = v_nbr AND tm.vyg_dt = v_dt AND tm.srce_port_cd = v_port;
        P_MTHD_SEQ := v_seq;
    END TRNFR_MTHDS_PRE_INSERT;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2210.PKG_VERSION FROM dual;)
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: VYG_NBR WHEN-VALIDATE-ITEM -> Submit EXECUTE_QUERY (Y) / search dialog 221001 (M)
    -- APEX-DA: VYG_DT WHEN-VALIDATE-ITEM -> one-line alert of P2210_VYG_DT_WARNING (18-247)
    -- APEX-DA: SHPMTS_TRNFR_MFSTS SELECTION CHANGE -> P2210_VYG_MFST_NBR / _DT, refresh of the items / containers grids
    -- APEX-DA: SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC -> ITEMS_CNTNR_CONFIRM_TEXT, confirm, submit DETACH_CNTNR
    -- APEX-DA: DIALOG CLOSED -> refresh of the grids (Forms keeps the blocks in step)

END SPSS2210;
/
SHOW ERRORS
