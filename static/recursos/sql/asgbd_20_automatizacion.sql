-- =============================================================
-- ASGBD · Tema 4 · Automatización de tareas de administración
-- SGBD: Oracle AI Database 26ai Free
-- Ejecutar como: SYSTEM conectado a FREEPDB1, DESPUÉS de asgbd_10_seguridad.sql
-- Crea en el esquema DBA_EDUGEST: registro de DDL y conexiones, informe diario,
-- purga de registros y tareas de DBMS_SCHEDULER.
-- Reutiliza las ideas de la UD08 de BBDD (auditoría con disparadores y DBMS_SCHEDULER).
-- =============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON

-- 1. Privilegios DIRECTOS para DBA_EDUGEST ------------------------
-- Los privilegios recibidos por un rol (DBA) no valen dentro de PL/SQL con
-- derechos del definidor: los objetos de abajo necesitan concesiones directas.
ALTER USER dba_edugest QUOTA 50M ON users;
GRANT CREATE TABLE, CREATE PROCEDURE, CREATE TRIGGER, CREATE JOB,
      ADMINISTER DATABASE TRIGGER TO dba_edugest;
GRANT SELECT ON edugest.matricula        TO dba_edugest;
GRANT SELECT ON edugest.falta_asistencia TO dba_edugest;
GRANT SELECT ON sys.dba_users            TO dba_edugest;
GRANT SELECT ON sys.dba_tablespace_usage_metrics TO dba_edugest;
GRANT SELECT ON sys.dba_tablespaces      TO dba_edugest;

-- 2. Tablas de registro -------------------------------------------
BEGIN
    FOR t IN (SELECT table_name FROM dba_tables WHERE owner = 'DBA_EDUGEST'
              AND table_name IN ('REG_DDL','REG_CONEXION','INFORME_DIARIO')) LOOP
        EXECUTE IMMEDIATE 'DROP TABLE dba_edugest.' || t.table_name || ' PURGE';
    END LOOP;
END;
/
CREATE TABLE dba_edugest.reg_ddl (
    id         NUMBER GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_reg_ddl PRIMARY KEY,
    momento    TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    usuario    VARCHAR2(128) NOT NULL,
    equipo     VARCHAR2(128),
    evento     VARCHAR2(30)  NOT NULL,
    tipo_obj   VARCHAR2(30),
    propietario VARCHAR2(128),
    objeto     VARCHAR2(128)
);
CREATE TABLE dba_edugest.reg_conexion (
    id       NUMBER GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_reg_conexion PRIMARY KEY,
    momento  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    usuario  VARCHAR2(128) NOT NULL,
    equipo   VARCHAR2(128),
    programa VARCHAR2(128)
);
CREATE TABLE dba_edugest.informe_diario (
    fecha              DATE          CONSTRAINT pk_informe_diario PRIMARY KEY,
    sin_nota           NUMBER        NOT NULL,
    faltas_ayer        NUMBER        NOT NULL,
    cuentas_bloqueadas NUMBER        NOT NULL,
    max_uso_ts_pct     NUMBER(5,2),
    estado             VARCHAR2(10)  NOT NULL CONSTRAINT ck_informe_estado CHECK (estado IN ('OK','AVISO','CRITICO')),
    detalle            VARCHAR2(4000)
);

-- 3. Disparadores de sistema (RA4.e, RA4.f) -----------------------
-- 3.1 Cualquier DDL sobre EDUGEST queda registrado
CREATE OR REPLACE TRIGGER dba_edugest.trg_ddl_edugest
AFTER DDL ON DATABASE
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;   -- el registro no depende de la sentencia DDL
BEGIN
    IF ora_dict_obj_owner = 'EDUGEST' THEN
        INSERT INTO dba_edugest.reg_ddl (usuario, equipo, evento, tipo_obj, propietario, objeto)
        VALUES (ora_login_user, SYS_CONTEXT('USERENV', 'HOST'), ora_sysevent,
                ora_dict_obj_type, ora_dict_obj_owner, ora_dict_obj_name);
        COMMIT;
    END IF;
END;
/
-- 3.2 Registro de conexiones del personal (no de la aplicación, para no llenar la tabla)
CREATE OR REPLACE TRIGGER dba_edugest.trg_logon_personal
AFTER LOGON ON DATABASE
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    IF ora_login_user LIKE 'SEC\_%' ESCAPE '\'
       OR ora_login_user LIKE 'PROF\_%' ESCAPE '\'
       OR ora_login_user LIKE 'DIR\_%' ESCAPE '\' THEN
        INSERT INTO dba_edugest.reg_conexion (usuario, equipo, programa)
        VALUES (ora_login_user, SYS_CONTEXT('USERENV', 'HOST'), SYS_CONTEXT('USERENV', 'MODULE'));
        COMMIT;
    END IF;
EXCEPTION
    WHEN OTHERS THEN NULL;   -- un fallo del registro NUNCA debe impedir conectarse
END;
/

-- 4. Procedimientos de administración (RA4.d, RA4.g, RA4.h) -------
CREATE OR REPLACE PROCEDURE dba_edugest.pr_informe_diario (p_fecha IN DATE DEFAULT TRUNC(SYSDATE)) AS
    v_sin_nota   NUMBER;
    v_faltas     NUMBER;
    v_bloqueadas NUMBER;
    v_max_uso    NUMBER := 0;
    v_estado     VARCHAR2(10) := 'OK';
    v_detalle    VARCHAR2(4000);
BEGIN
    SELECT COUNT(*) INTO v_sin_nota FROM edugest.matricula WHERE nota_final IS NULL;
    SELECT COUNT(*) INTO v_faltas   FROM edugest.falta_asistencia WHERE fecha = p_fecha - 1;
    SELECT COUNT(*) INTO v_bloqueadas FROM sys.dba_users
    WHERE  account_status LIKE '%LOCKED%' AND oracle_maintained = 'N';

    -- Bucle con condición: el tablespace más lleno decide el estado
    FOR ts IN (SELECT m.tablespace_name, ROUND(m.used_percent, 2) pct
               FROM   sys.dba_tablespace_usage_metrics m
               JOIN   sys.dba_tablespaces t ON t.tablespace_name = m.tablespace_name
               WHERE  t.contents = 'PERMANENT') LOOP
        IF ts.pct > v_max_uso THEN
            v_max_uso := ts.pct;
        END IF;
        IF ts.pct >= 95 THEN
            v_estado  := 'CRITICO';
            v_detalle := v_detalle || ts.tablespace_name || ' al ' || ts.pct || '%; ';
        ELSIF ts.pct >= 85 AND v_estado = 'OK' THEN
            v_estado  := 'AVISO';
            v_detalle := v_detalle || ts.tablespace_name || ' al ' || ts.pct || '%; ';
        END IF;
    END LOOP;

    IF v_bloqueadas > 0 AND v_estado = 'OK' THEN
        v_estado := 'AVISO';
    END IF;

    -- Idempotente: si ya existe el informe del día, se actualiza (MERGE)
    MERGE INTO dba_edugest.informe_diario d
    USING (SELECT p_fecha fecha FROM dual) s ON (d.fecha = s.fecha)
    WHEN MATCHED THEN UPDATE SET sin_nota = v_sin_nota, faltas_ayer = v_faltas,
         cuentas_bloqueadas = v_bloqueadas, max_uso_ts_pct = v_max_uso, estado = v_estado, detalle = v_detalle
    WHEN NOT MATCHED THEN INSERT (fecha, sin_nota, faltas_ayer, cuentas_bloqueadas, max_uso_ts_pct, estado, detalle)
         VALUES (p_fecha, v_sin_nota, v_faltas, v_bloqueadas, v_max_uso, v_estado, v_detalle);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Informe ' || TO_CHAR(p_fecha, 'DD/MM/YYYY') || ': ' || v_estado);
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;     -- consistencia: o se guarda el informe entero o nada
        RAISE;
END;
/

CREATE OR REPLACE PROCEDURE dba_edugest.pr_purgar_registros (p_dias IN PLS_INTEGER DEFAULT 90) AS
    v_borradas PLS_INTEGER := 0;
BEGIN
    IF p_dias < 30 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Por seguridad, no se purgan registros de menos de 30 días');
    END IF;
    -- Borrado por lotes para no bloquear la tabla ni llenar el undo
    LOOP
        DELETE FROM dba_edugest.reg_conexion
        WHERE  momento < SYSTIMESTAMP - NUMTODSINTERVAL(p_dias, 'DAY') AND ROWNUM <= 1000;
        EXIT WHEN SQL%ROWCOUNT = 0;
        v_borradas := v_borradas + SQL%ROWCOUNT;
        COMMIT;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(v_borradas || ' conexiones purgadas');
END;
/

-- 5. Tareas programadas con DBMS_SCHEDULER (RA4.d) -----------------
BEGIN
    FOR j IN (SELECT job_name FROM dba_scheduler_jobs WHERE owner = 'DBA_EDUGEST') LOOP
        DBMS_SCHEDULER.DROP_JOB('DBA_EDUGEST.' || j.job_name, force => TRUE);
    END LOOP;
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'DBA_EDUGEST.JOB_INFORME_DIARIO',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'DBA_EDUGEST.PR_INFORME_DIARIO',
        start_date      => SYSTIMESTAMP AT TIME ZONE 'Europe/Madrid',
        repeat_interval => 'FREQ=WEEKLY; BYDAY=MON,TUE,WED,THU,FRI; BYHOUR=7; BYMINUTE=0; BYSECOND=0',
        enabled         => TRUE,
        comments        => 'Informe de estado de EduGest antes de abrir secretaría');
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'DBA_EDUGEST.JOB_PURGA_SEMANAL',
        job_type        => 'PLSQL_BLOCK',
        job_action      => 'BEGIN dba_edugest.pr_purgar_registros(90); END;',
        start_date      => SYSTIMESTAMP AT TIME ZONE 'Europe/Madrid',
        repeat_interval => 'FREQ=WEEKLY; BYDAY=SUN; BYHOUR=3; BYMINUTE=0; BYSECOND=0',
        enabled         => TRUE,
        comments        => 'Purga de registros de conexión de más de 90 días');
END;
/

-- 6. Comprobaciones -------------------------------------------------
EXEC dba_edugest.pr_informe_diario
SELECT * FROM dba_edugest.informe_diario;
SELECT trigger_name, triggering_event, status FROM dba_triggers WHERE owner = 'DBA_EDUGEST';
SELECT job_name, state, next_run_date FROM dba_scheduler_jobs WHERE owner = 'DBA_EDUGEST';
