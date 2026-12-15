-- =============================================================================
-- Package body: SPSS8808_ARD   (matches SPSS8808_ARD_spec.sql)   Version: 001
-- Layout of SPSS8808.rdf (main section landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),
--            title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page
--   heading: التاريخ | الوارد | الصادر | مسافنة وارد | مسافنة صادر (each: عدد مانفيست, عدد الحاويات, وزن البضائع العامة (طن), الوزن  (طن))
--   row per day (F_DATE) + المجموع CS_*
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8808_ARD
AS

    FUNCTION PKG_VERSION RETURN VARCHAR2 IS
    BEGIN
        RETURN (V_PKG_VERSION);
    END PKG_VERSION;

    -- خلية جدول: القيمة escaped، والـ style اختياري
    FUNCTION HTML_CELL (P_VALUE VARCHAR2, P_STYLE VARCHAR2 DEFAULT NULL) RETURN VARCHAR2 IS
    BEGIN
        RETURN '<td' || CASE WHEN P_STYLE IS NOT NULL THEN ' style="' || P_STYLE || '"' END || '>'
               || APEX_ESCAPE.HTML (P_VALUE) || '</td>';
    END HTML_CELL;

    -- عنوان وقيمة (زي boilerplate + field في الـ RDF)
    FUNCTION LABEL_VALUE (P_LABEL VARCHAR2, P_VALUE VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN '<span class="lbl">' || P_LABEL || ' </span><span class="val">' || APEX_ESCAPE.HTML (P_VALUE) || '</span>';
    END LABEL_VALUE;

    -- V_PORT_NAME_SEC1FormatTrigger من الـ RDF: SRW.SET_FIELD_CHAR(0, V_NAME) -> بترجع الاسم؛ جمرك 99 من غير اسم
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(100);
    BEGIN
    	IF P_CURR_PORT_CD = '99' THEN
    	RETURN(NULL);
    	ELSE

      SELECT PORT_NAME
      INTO   V_NAME
      FROM   SD_PORTS
      WHERE  PORT_CD = P_CURR_PORT_CD ;
     	RETURN(V_NAME);
     END IF;
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    END;

    -- R_1FormatTrigger .. R_16FormatTrigger من الـ RDF (نفس الكود لكل عمود ونفس التاريخ): يوم 30 بيظهر بس لو الشهر 30 يوم
    FUNCTION R_1FormatTrigger (P_DAY DATE) RETURN BOOLEAN IS
    	DD_NUM NUMBER;
    	MM_NUM NUMBER;
    	YYYY_NUM NUMBER;
    	STRT_DT DATE;
    	END_DT DATE;
    	GREG_STRT_DT DATE;
    	GREG_END_DT DATE;
    BEGIN
      DD_NUM := TO_NUMBER(TO_CHAR(P_DAY,'DD'));
      IF DD_NUM < 30 THEN
      	RETURN TRUE;
      ELSIF DD_NUM > 30 THEN
      	RETURN FALSE;
      ELSE
      	MM_NUM := TO_NUMBER(TO_CHAR(P_DAY,'MM'));
      	YYYY_NUM := TO_NUMBER(TO_CHAR(P_DAY,'YYYY'));
      	STRT_DT := TO_DATE('01'||TO_CHAR(MM_NUM,'00')||TO_CHAR(YYYY_NUM,'0000'),'DDMMYYYY');
      	IF MM_NUM < 12 THEN
      		MM_NUM := MM_NUM + 1;
      	ELSE
      		MM_NUM := 1;
      		YYYY_NUM := YYYY_NUM + 1;
      	END IF;
      	END_DT := TO_DATE('01'||TO_CHAR(MM_NUM,'00')||TO_CHAR(YYYY_NUM,'0000'),'DDMMYYYY');
      	SELECT GREG_DATE INTO GREG_STRT_DT
      	FROM GREG_HIJ_DATES
      	WHERE HIJ_DATE = STRT_DT;
      	SELECT GREG_DATE INTO GREG_END_DT
      	FROM GREG_HIJ_DATES
      	WHERE HIJ_DATE = END_DT;
      	IF GREG_END_DT - GREG_STRT_DT = 30 THEN
      		RETURN TRUE;
      	ELSE
      		RETURN FALSE;
      	END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
      	RETURN FALSE;
    END R_1FormatTrigger;

    FUNCTION ARD_SPSS8808 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_NAME
        TYPE t_map IS TABLE OF NUMBER INDEX BY VARCHAR2 (40);
        v_val                  t_map;            -- '<metric>:<YYYY-MM-MI>' -> t2 value of the day
        v_sum                  t_map;            -- CS_* by metric
        v_days                 NUMBER;
        v_day                  DATE;
        v_key                  VARCHAR2 (10);
        v_row                  VARCHAR2 (32767);
        -- NVL (t2.<value>, 0) of the outer join t1 = t2 (+)
        FUNCTION DAY_VALUE (P_METRIC VARCHAR2, P_KEY VARCHAR2) RETURN NUMBER IS
        BEGIN
            IF v_val.EXISTS (P_METRIC || ':' || P_KEY) THEN
                RETURN v_val (P_METRIC || ':' || P_KEY);
            END IF;
            RETURN 0;
        END DAY_VALUE;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        v_sum ('MFST1') := 0;
        v_sum ('CNTNR1') := 0;
        v_sum ('ITEM1') := 0;
        v_sum ('WGT1') := 0;
        v_sum ('MFST2') := 0;
        v_sum ('CNTNR2') := 0;
        v_sum ('ITEM2') := 0;
        v_sum ('WGT2') := 0;
        v_sum ('MFST4') := 0;
        v_sum ('CNTNR4') := 0;
        v_sum ('ITEM4') := 0;
        v_sum ('WGT4') := 0;
        v_sum ('MFST5') := 0;
        v_sum ('CNTNR5') := 0;
        v_sum ('ITEM5') := 0;
        v_sum ('WGT5') := 0;

        -- Q_MFST_COUNT_TYPE1 / TYPE4 / TYPE2 / TYPE5
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, COUNT (*) VAL
                    FROM VSSL_MFSTS
                   WHERE ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND MFST_TYPE = 1
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('MFST1:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, COUNT (*) VAL
                    FROM VSSL_MFSTS
                   WHERE ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND MFST_TYPE = 4
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('MFST4:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, COUNT (*) VAL
                    FROM VSSL_MFSTS
                   WHERE DPTR_DT BETWEEN v_start_dt AND v_end_dt AND MFST_TYPE = 2
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('MFST2:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, COUNT (*) VAL
                    FROM VSSL_MFSTS
                   WHERE ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND MFST_TYPE = 5
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('MFST5:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        -- Q_CNTNR_COUNT_TYPE1 / TYPE4 / TYPE2 / TYPE5 (DISTINCT container, 20 feet = 1 else 2)
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (CT_TYPE) VAL
                    FROM (SELECT DISTINCT VM.ARRVL_DT, VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ,
                                 DECODE (CT.TYPE_SIZE, 20, 1, 2) CT_TYPE
                            FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT
                           WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                             AND VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR
                             AND VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ
                             AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
                             AND VBI.STRG_LOC_CD = 0 AND VM.ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1)
                   WHERE ARRVL_DT IS NOT NULL
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('CNTNR1:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (CT_TYPE) VAL
                    FROM (SELECT DISTINCT VM.ARRVL_DT, VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ,
                                 DECODE (CT.TYPE_SIZE, 20, 1, 2) CT_TYPE
                            FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT
                           WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                             AND VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR
                             AND VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ
                             AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
                             AND VBI.STRG_LOC_CD IN (3, 5) AND VM.ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1)
                   WHERE ARRVL_DT IS NOT NULL
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('CNTNR4:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (CT_TYPE) VAL
                    FROM (SELECT DISTINCT VM.DPTR_DT, VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ,
                                 DECODE (CT.TYPE_SIZE, 20, 1, 2) CT_TYPE
                            FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT
                           WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                             AND VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR
                             AND VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ
                             AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
                             AND VM.DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 2)
                   WHERE DPTR_DT IS NOT NULL
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('CNTNR2:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (CT_TYPE) VAL
                    FROM (SELECT DISTINCT VM.DPTR_DT, VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ,
                                 DECODE (CT.TYPE_SIZE, 20, 1, 2) CT_TYPE
                            FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, TRANSHP_ITEMS TRI, LOAD_PERMITS LP
                           WHERE LP.PORT_CD = VM.PORT_CD AND LP.MFST_TYPE = VM.MFST_TYPE AND LP.MFST_NBR = VM.MFST_NBR
                             AND LP.MFST_DT = VM.MFST_DT AND LP.PORT_CD = TRI.PORT_CD AND LP.PERMIT_NBR = TRI.PERMIT_NBR
                             AND LP.PERMIT_DT = TRI.PERMIT_DT AND TRI.PORT_CD = VBI.PORT_CD AND TRI.MFST_TYPE = VBI.MFST_TYPE
                             AND TRI.MFST_NBR = VBI.MFST_NBR AND TRI.MFST_DT = VBI.MFST_DT AND TRI.BL_SEQ = VBI.BL_SEQ
                             AND TRI.ITEM_SEQ = VBI.ITEM_SEQ
                             AND VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR
                             AND VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ
                             AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
                             AND VM.DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE IN (2, 5))
                   WHERE DPTR_DT IS NOT NULL
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('CNTNR5:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        -- Q_ITEM_SUM_TYPE1 / TYPE4 / TYPE2 / TYPE5 (general cargo: items without a container, tons)
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND VBI.CNTNR_SEQ IS NULL AND VBI.STRG_LOC_CD = 0 AND ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('ITEM1:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND VBI.CNTNR_SEQ IS NULL AND VBI.STRG_LOC_CD IN (3, 5) AND ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('ITEM4:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND VBI.CNTNR_SEQ IS NULL AND DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 2
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('ITEM2:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, TRANSHP_ITEMS TRI, LOAD_PERMITS LP
                   WHERE LP.PORT_CD = VM.PORT_CD AND LP.MFST_TYPE = VM.MFST_TYPE AND LP.MFST_NBR = VM.MFST_NBR
                             AND LP.MFST_DT = VM.MFST_DT AND LP.PORT_CD = TRI.PORT_CD AND LP.PERMIT_NBR = TRI.PERMIT_NBR
                             AND LP.PERMIT_DT = TRI.PERMIT_DT AND TRI.PORT_CD = VBI.PORT_CD AND TRI.MFST_TYPE = VBI.MFST_TYPE
                             AND TRI.MFST_NBR = VBI.MFST_NBR AND TRI.MFST_DT = VBI.MFST_DT AND TRI.BL_SEQ = VBI.BL_SEQ
                             AND TRI.ITEM_SEQ = VBI.ITEM_SEQ
                     AND VBI.CNTNR_SEQ IS NULL AND DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE IN (2, 5)
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('ITEM5:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        -- Q_WGT_SUM_TYPE1 / TYPE4 / TYPE2 / TYPE5 (all items, tons)
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND VBI.STRG_LOC_CD = 0 AND ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('WGT1:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (ARRVL_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND VBI.STRG_LOC_CD IN (3, 5) AND ARRVL_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 1
                   GROUP BY TO_CHAR (ARRVL_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('WGT4:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT
                     AND DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE = 2
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('WGT2:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        FOR r IN (SELECT TO_CHAR (DPTR_DT, 'YYYY-MM-MI') DAY_KEY, SUM (ACTL_WGT) / 1000 VAL
                    FROM VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, TRANSHP_ITEMS TRI, LOAD_PERMITS LP
                   WHERE LP.PORT_CD = VM.PORT_CD AND LP.MFST_TYPE = VM.MFST_TYPE AND LP.MFST_NBR = VM.MFST_NBR
                             AND LP.MFST_DT = VM.MFST_DT AND LP.PORT_CD = TRI.PORT_CD AND LP.PERMIT_NBR = TRI.PERMIT_NBR
                             AND LP.PERMIT_DT = TRI.PERMIT_DT AND TRI.PORT_CD = VBI.PORT_CD AND TRI.MFST_TYPE = VBI.MFST_TYPE
                             AND TRI.MFST_NBR = VBI.MFST_NBR AND TRI.MFST_DT = VBI.MFST_DT AND TRI.BL_SEQ = VBI.BL_SEQ
                             AND TRI.ITEM_SEQ = VBI.ITEM_SEQ
                     AND DPTR_DT BETWEEN v_start_dt AND v_end_dt AND VM.MFST_TYPE IN (2, 5)
                   GROUP BY TO_CHAR (DPTR_DT, 'YYYY-MM-MI'))
        LOOP
            v_val ('WGT5:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;
        dbms_lob.append (retVal, '<head><style>
.MRD-Header{ display:none; }
.MRDFooter{ position: fixed; bottom: 0px; width: 100%; }
th{ text-align:center; }
.MRD-Body tr{ -fs-page-break-min-height:5mm; }
.ARDHeader{ width:100%; }
body, table, td, p { font-family: Somar; }
.grp{ width:100%; margin:12px 0 2px 0; page-break-inside: avoid; }
.grp td{ font-size:11px; padding:2px 4px; }
.data{ border-collapse:collapse; width:100%; table-layout:fixed; -fs-table-paginate: paginate; }
.data td{ border:1px solid #a5a5a5; padding:3px 6px; text-align:center; font-size:11px; color:#707070; }
.data th{ border:1px solid #a5a5a5; padding:4px 6px; font-size:11px; color:#ffffff; background:#0e0f50; font-weight:normal; }
.data tr{ page-break-inside: avoid; }
.lbl{ color:#0e0f50; font-size:11px; }
.val{ color:#707070; font-size:11px; }
@page {
   background: white;
   margin-top: 20px;
   margin-bottom: 40px;
   margin-left: 30px;
   margin-right: 30px;
   size: A4 landscape;
   @bottom-center { content: "صفحة " counter(page) " من " counter(pages); direction: rtl; font-family: Somar; font-size: 10px; color: #0e0f50; }
}
</style></head>');

        -- الهيدر بيتكرر في كل صفحة: اسم الجمرك يمين، اللوجو في النص، الرقم / التاريخ / المرفقات شمال، والعنوان تحت
        dbms_lob.append (retVal, '
<div class="MRD-BODYMaster" dir="rtl">
<div class="MRD-Header"><table border="0" cellpadding="1" cellspacing="1" style="width:100%;"><tbody><tr><td></td></tr></tbody></table></div>
<div class="MRD-Body">
<table class="main-table" style="width: 100%;">
<thead>
  <tr>
    <td><div class="ARDHeader">
      <table border="0" cellpadding="1" cellspacing="1" dir="rtl" style="width:100%;table-layout:fixed;">
        <tbody>
          <tr>
            <td style="width:25%;vertical-align:bottom;"><span style="color:#0e0f50;font-size:12px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_port_name) || '</span></td>
            <td style="width:50%;text-align:center;">');
        dbms_lob.append (retVal, ARD_LOGO.IMG (85, 335, NULL, 'LOGO1.jpg'));   -- اللوجو Static File في الأبلكيشن (DEC-034)، في نص الصفحة
        dbms_lob.append (retVal, '</td>
            <td style="width:25%;text-align:left;vertical-align:top;">
              <p class="lbl" style="margin:2px;">الرقم :</p>
              <p class="lbl" style="margin:2px;">التاريخ :</p>
              <p class="lbl" style="margin:2px;">المرفقات :</p>
            </td>
          </tr>
        </tbody>
      </table>
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:14px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_p_module_name) || '</span></p>
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_title) || '</span></p>
    </div></td>
  </tr>
</thead>
<tfoot>
  <tr>
    <td><div class="MRDFooter">
      <table border="0" cellpadding="1" cellspacing="1" dir="rtl" style="width:100%;">
        <tbody>
          <tr>
            <td style="font-size:11px;color:#0e0f50;">رقم التقرير: <span style="color:#707070;">' || APEX_ESCAPE.HTML (v_p_report_no) || '</span></td>
            <td style="font-size:11px;color:#0e0f50;">تاريخه : <span style="color:#707070;">' || TO_CHAR (HIJDATE_DB.CUR_HIJ_DATE, 'MI-MM-YYYY') || '</span> هـ
               / <span style="color:#707070;">' || TO_CHAR (SYSDATE, 'DD-MM-YYYY') || '</span> م</td>
          </tr>
        </tbody>
      </table>
    </div></td>
  </tr>
</tfoot>
<tbody>
  <tr>
    <td>');

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th rowspan="2">التاريخ</th><th colspan="4">الوارد</th><th colspan="4">الصادر</th><th colspan="4">مسافنة وارد</th><th colspan="4">مسافنة صادر</th></tr><tr><th>عدد مانفيست</th><th>عدد الحاويات</th><th>وزن البضائع العامة (طن)</th><th>الوزن  (طن)</th><th>عدد مانفيست</th><th>عدد الحاويات</th><th>وزن البضائع العامة (طن)</th><th>الوزن  (طن)</th><th>عدد مانفيست</th><th>عدد الحاويات</th><th>وزن البضائع العامة (طن)</th><th>الوزن  (طن)</th><th>عدد مانفيست</th><th>عدد الحاويات</th><th>وزن البضائع العامة (طن)</th><th>الوزن  (طن)</th></tr></thead><tbody>');
        -- t1 of every RDF query: the Hijri days START_DT .. END_DT (ROWNUM <= HIJ_DATE_DIFF_IN_DAYS + 1)
        v_days := LIB_USR.HIJDATE_DB.HIJ_DATE_DIFF_IN_DAYS (v_start_dt, v_end_dt) + 1;
        FOR i IN 1 .. NVL (v_days, 0) LOOP
            v_day := LIB_USR.HIJDATE_DB.ADD_HIJ_DAYS (v_start_dt, i - 1);
            IF R_1FormatTrigger (v_day) THEN
                v_key := TO_CHAR (v_day, 'YYYY-MM-MI');
                v_row := '<tr>' || HTML_CELL (TO_CHAR (v_day, 'MI-MM-YYYY'));   -- F_DATE
            v_row := v_row || HTML_CELL (DAY_VALUE ('MFST1', v_key));   -- F_MFST_COUNT_TYPE1
            v_sum ('MFST1') := v_sum ('MFST1') + DAY_VALUE ('MFST1', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('CNTNR1', v_key));   -- F_CNTNR_COUNT_TYPE1
            v_sum ('CNTNR1') := v_sum ('CNTNR1') + DAY_VALUE ('CNTNR1', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('ITEM1', v_key), 'FM99999999999990D000'));   -- F_ITEM_SUM_TYPE1
            v_sum ('ITEM1') := v_sum ('ITEM1') + DAY_VALUE ('ITEM1', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('WGT1', v_key), 'FM99999999999990D000'));   -- F_WGT_SUM_TYPE1
            v_sum ('WGT1') := v_sum ('WGT1') + DAY_VALUE ('WGT1', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('MFST2', v_key));   -- F_MFST_COUNT_TYPE2
            v_sum ('MFST2') := v_sum ('MFST2') + DAY_VALUE ('MFST2', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('CNTNR2', v_key));   -- F_CNTNR_COUNT_TYPE2
            v_sum ('CNTNR2') := v_sum ('CNTNR2') + DAY_VALUE ('CNTNR2', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('ITEM2', v_key), 'FM99999999999990D000'));   -- F_ITEM_SUM_TYPE2
            v_sum ('ITEM2') := v_sum ('ITEM2') + DAY_VALUE ('ITEM2', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('WGT2', v_key), 'FM99999999999990D000'));   -- F_WGT_SUM_TYPE2
            v_sum ('WGT2') := v_sum ('WGT2') + DAY_VALUE ('WGT2', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('MFST4', v_key));   -- F_MFST_COUNT_TYPE4
            v_sum ('MFST4') := v_sum ('MFST4') + DAY_VALUE ('MFST4', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('CNTNR4', v_key));   -- F_CNTNR_COUNT_TYPE4
            v_sum ('CNTNR4') := v_sum ('CNTNR4') + DAY_VALUE ('CNTNR4', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('ITEM4', v_key), 'FM99999999999990D000'));   -- F_ITEM_SUM_TYPE4
            v_sum ('ITEM4') := v_sum ('ITEM4') + DAY_VALUE ('ITEM4', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('WGT4', v_key), 'FM99999999999990D000'));   -- F_WGT_SUM_TYPE4
            v_sum ('WGT4') := v_sum ('WGT4') + DAY_VALUE ('WGT4', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('MFST5', v_key));   -- F_MFST_COUNT_TYPE5
            v_sum ('MFST5') := v_sum ('MFST5') + DAY_VALUE ('MFST5', v_key);
            v_row := v_row || HTML_CELL (DAY_VALUE ('CNTNR5', v_key));   -- F_CNTNR_COUNT_TYPE5
            v_sum ('CNTNR5') := v_sum ('CNTNR5') + DAY_VALUE ('CNTNR5', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('ITEM5', v_key), 'FM99999999999990D000'));   -- F_ITEM_SUM_TYPE5
            v_sum ('ITEM5') := v_sum ('ITEM5') + DAY_VALUE ('ITEM5', v_key);
            v_row := v_row || HTML_CELL (TO_CHAR (DAY_VALUE ('WGT5', v_key), 'FM99999999999990D000'));   -- F_WGT_SUM_TYPE5
            v_sum ('WGT5') := v_sum ('WGT5') + DAY_VALUE ('WGT5', v_key);
                dbms_lob.append (retVal, v_row || '</tr>');
            END IF;
        END LOOP;
        -- المجموع: CS_* (sum of the shown rows' sources, reset report)
        v_row := '<tr style="font-weight:bold;"><td>المجموع</td>';
        v_row := v_row || HTML_CELL (v_sum ('MFST1'));   -- CS_MFST_COUNT_TYPE1
        v_row := v_row || HTML_CELL (v_sum ('CNTNR1'));   -- CS_CNTNR_COUNT_TYPE1
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('ITEM1'), 'FM99999999999990D000'));   -- CS_ITEM_SUM_TYPE1
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('WGT1'), 'FM99999999999990D000'));   -- CS_WGT_SUM_TYPE1
        v_row := v_row || HTML_CELL (v_sum ('MFST2'));   -- CS_MFST_COUNT_TYPE2
        v_row := v_row || HTML_CELL (v_sum ('CNTNR2'));   -- CS_CNTNR_COUNT_TYPE2
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('ITEM2'), 'FM99999999999990D000'));   -- CS_ITEM_SUM_TYPE2
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('WGT2'), 'FM99999999999990D000'));   -- CS_WGT_SUM_TYPE2
        v_row := v_row || HTML_CELL (v_sum ('MFST4'));   -- CS_MFST_COUNT_TYPE4
        v_row := v_row || HTML_CELL (v_sum ('CNTNR4'));   -- CS_CNTNR_COUNT_TYPE4
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('ITEM4'), 'FM99999999999990D000'));   -- CS_ITEM_SUM_TYPE4
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('WGT4'), 'FM99999999999990D000'));   -- CS_WGT_SUM_TYPE4
        v_row := v_row || HTML_CELL (v_sum ('MFST5'));   -- CS_MFST_COUNT_TYPE5
        v_row := v_row || HTML_CELL (v_sum ('CNTNR5'));   -- CS_CNTNR_COUNT_TYPE5
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('ITEM5'), 'FM99999999999990D000'));   -- CS_ITEM_SUM_TYPE5
        v_row := v_row || HTML_CELL (TO_CHAR (v_sum ('WGT5'), 'FM99999999999990D000'));   -- CS_WGT_SUM_TYPE5
        dbms_lob.append (retVal, v_row || '</tr></tbody></table>');

        dbms_lob.append (retVal, '
    </td>
  </tr>
</tbody>
</table>
<div id="MRD-Footer"><table border="0" cellpadding="1" cellspacing="1" style="width:100%"><tbody><tr><td></td></tr></tbody></table></div>
</div>
</div>
');
        RETURN retVal;
    END ARD_SPSS8808;
END SPSS8808_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8808_ARD FOR LIB_APX_USR.SPSS8808_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO CUSTOMS;
