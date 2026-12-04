-- =============================================================
-- ASGBD · Tema 3 · Control de acceso a EduGest
-- SGBD: Oracle AI Database 26ai Free (23ai también)
-- Ejecutar como: SYSTEM (o un DBA nominal) conectado a FREEPDB1
--   sql system/<contraseña>@//localhost:1521/FREEPDB1 @asgbd_10_seguridad.sql
-- Requiere: esquema EDUGEST de GBD (edugest_00..02).
-- Amplía el ejemplo de roles de la UD05 de BBDD (rol_secretaria, rol_profesorado...).
-- Contraseñas de aula: cámbialas en cualquier otro entorno.
-- =============================================================
SET DEFINE OFF
SET SERVEROUTPUT ON

-- 0. Limpieza (relanzable) -------------------------------------
BEGIN
    FOR u IN (SELECT username FROM dba_users
              WHERE username IN ('SEC_ANA','PROF_MARTA','PROF_JORGE','DIR_JEFATURA','APP_EDUGEST','DBA_EDUGEST')) LOOP
        EXECUTE IMMEDIATE 'DROP USER ' || u.username || ' CASCADE';
    END LOOP;
    FOR r IN (SELECT role FROM dba_roles
              WHERE role IN ('ROL_SECRETARIA','ROL_PROFESORADO','ROL_DIRECCION','ROL_APP')) LOOP
        EXECUTE IMMEDIATE 'DROP ROLE ' || r.role;
    END LOOP;
    FOR p IN (SELECT DISTINCT profile FROM dba_profiles
              WHERE profile IN ('PF_PERSONAL','PF_APP','PF_ADMIN')) LOOP
        EXECUTE IMMEDIATE 'DROP PROFILE ' || p.profile || ' CASCADE';
    END LOOP;
    FOR s IN (SELECT synonym_name FROM dba_synonyms
              WHERE owner = 'PUBLIC' AND table_owner = 'EDUGEST') LOOP
        EXECUTE IMMEDIATE 'DROP PUBLIC SYNONYM ' || s.synonym_name;
    END LOOP;
END;
/

-- 1. Cuentas del profesorado: qué usuario de BD es cada profesor
CREATE TABLE edugest.cuenta_profesor (
    usuario     VARCHAR2(128) CONSTRAINT pk_cuenta_profesor PRIMARY KEY,
    id_profesor NUMBER(6)     CONSTRAINT nn_cuenta_profesor NOT NULL
                              CONSTRAINT uk_cuenta_profesor UNIQUE
                              CONSTRAINT fk_cuenta_profesor REFERENCES edugest.profesor (id_profesor)
);
-- Asocia dos cuentas a los dos primeros profesores que imparten clase.
INSERT INTO edugest.cuenta_profesor (usuario, id_profesor)
    SELECT DECODE(ROWNUM, 1, 'PROF_MARTA', 2, 'PROF_JORGE'), id_profesor
    FROM (SELECT DISTINCT id_profesor FROM edugest.imparte ORDER BY id_profesor)
    WHERE ROWNUM <= 2;
COMMIT;

-- 2. Vistas personalizadas por tipo de usuario (RA3.a) -----------
-- Secretaría: listado completo del alumnado con su grupo y ciclo
CREATE OR REPLACE VIEW edugest.v_sec_alumnado AS
    SELECT a.id_alumno, a.nia, a.dni, a.nombre, a.apellidos, a.fecha_nacimiento,
           a.email, a.telefono, a.localidad, a.cod_grupo, g.cod_ciclo
    FROM   edugest.alumno a LEFT JOIN edugest.grupo g ON g.cod_grupo = a.cod_grupo;

-- Profesorado: solo las matrículas de SUS módulos y grupos, sin datos personales sensibles
CREATE OR REPLACE VIEW edugest.v_prof_mis_matriculas AS
    SELECT m.id_matricula, m.curso_academico, a.cod_grupo, md.nombre AS modulo,
           a.nia, a.nombre, a.apellidos, m.nota_final
    FROM   edugest.matricula m
           JOIN edugest.alumno  a  ON a.id_alumno = m.id_alumno
           JOIN edugest.modulo  md ON md.id_modulo = m.id_modulo
           JOIN edugest.imparte i  ON i.id_modulo = m.id_modulo
                                  AND i.cod_grupo = a.cod_grupo
                                  AND i.curso_academico = m.curso_academico
    WHERE  i.id_profesor = (SELECT c.id_profesor FROM edugest.cuenta_profesor c
                            WHERE  c.usuario = SYS_CONTEXT('USERENV', 'SESSION_USER'));

-- Dirección: estadísticas agregadas, sin ningún dato personal
CREATE OR REPLACE VIEW edugest.v_dir_estadisticas AS
    SELECT a.cod_grupo, m.curso_academico, md.nombre AS modulo,
           COUNT(*)                                      AS matriculados,
           COUNT(m.nota_final)                           AS calificados,
           ROUND(AVG(m.nota_final), 2)                   AS nota_media,
           SUM(CASE WHEN m.nota_final >= 5 THEN 1 ELSE 0 END) AS aprobados
    FROM   edugest.matricula m
           JOIN edugest.alumno a  ON a.id_alumno = m.id_alumno
           JOIN edugest.modulo md ON md.id_modulo = m.id_modulo
    GROUP BY a.cod_grupo, m.curso_academico, md.nombre
    WITH READ ONLY;

-- 3. Sinónimos (RA3.b) -------------------------------------------
-- Públicos: cualquier usuario escribe el nombre corto (pero sigue necesitando privilegios)
CREATE PUBLIC SYNONYM mis_matriculas FOR edugest.v_prof_mis_matriculas;
CREATE PUBLIC SYNONYM estadisticas   FOR edugest.v_dir_estadisticas;
CREATE PUBLIC SYNONYM alumnado       FOR edugest.v_sec_alumnado;

-- 4. Perfiles: contraseñas y recursos (RA3.h) -------------------
CREATE PROFILE pf_personal LIMIT
    FAILED_LOGIN_ATTEMPTS 5  PASSWORD_LOCK_TIME 1/24
    PASSWORD_LIFE_TIME 180   PASSWORD_GRACE_TIME 7
    PASSWORD_REUSE_MAX 5     PASSWORD_REUSE_TIME 365
    SESSIONS_PER_USER 3      IDLE_TIME 30
    PASSWORD_VERIFY_FUNCTION ora12c_verify_function;
CREATE PROFILE pf_app LIMIT
    FAILED_LOGIN_ATTEMPTS UNLIMITED  PASSWORD_LIFE_TIME UNLIMITED
    SESSIONS_PER_USER 30;
CREATE PROFILE pf_admin LIMIT
    FAILED_LOGIN_ATTEMPTS 3  PASSWORD_LOCK_TIME 1
    PASSWORD_LIFE_TIME 90    SESSIONS_PER_USER 2   IDLE_TIME 15
    PASSWORD_VERIFY_FUNCTION ora12c_strong_verify_function;

-- 5. Roles: grupos de privilegios (RA3.d, RA3.e) -----------------
CREATE ROLE rol_secretaria;
GRANT CREATE SESSION TO rol_secretaria;
GRANT SELECT ON edugest.v_sec_alumnado TO rol_secretaria;
GRANT SELECT, INSERT, UPDATE ON edugest.alumno    TO rol_secretaria;
GRANT SELECT, INSERT, UPDATE, DELETE ON edugest.matricula TO rol_secretaria;
GRANT SELECT, INSERT, UPDATE, DELETE ON edugest.falta_asistencia TO rol_secretaria;
GRANT SELECT ON edugest.grupo  TO rol_secretaria;
GRANT SELECT ON edugest.modulo TO rol_secretaria;

CREATE ROLE rol_profesorado;
GRANT CREATE SESSION TO rol_profesorado;
GRANT SELECT, UPDATE (nota_final) ON edugest.v_prof_mis_matriculas TO rol_profesorado;
GRANT SELECT, INSERT, UPDATE ON edugest.falta_asistencia TO rol_profesorado;

CREATE ROLE rol_direccion;
GRANT CREATE SESSION TO rol_direccion;
GRANT SELECT ON edugest.v_dir_estadisticas TO rol_direccion;

-- La aplicación usa el mismo conjunto que secretaría
CREATE ROLE rol_app;
GRANT rol_secretaria TO rol_app;

-- 6. Usuarios (RA3.c) y asignación (RA3.f, RA3.g) ---------------
CREATE USER sec_ana      IDENTIFIED BY "Sec_Ana_2026!"      PROFILE pf_personal PASSWORD EXPIRE QUOTA 0 ON users;
CREATE USER prof_marta   IDENTIFIED BY "Prof_Marta_2026!"   PROFILE pf_personal PASSWORD EXPIRE QUOTA 0 ON users;
CREATE USER prof_jorge   IDENTIFIED BY "Prof_Jorge_2026!"   PROFILE pf_personal PASSWORD EXPIRE QUOTA 0 ON users;
CREATE USER dir_jefatura IDENTIFIED BY "Dir_Jefatura_2026!" PROFILE pf_personal PASSWORD EXPIRE QUOTA 0 ON users;
CREATE USER app_edugest  IDENTIFIED BY "App_Edugest_2026!"  PROFILE pf_app;
-- DBA nominal: para no trabajar como SYS/SYSTEM
CREATE USER dba_edugest  IDENTIFIED BY "Dba_Edugest_2026!"  PROFILE pf_admin;

GRANT rol_secretaria  TO sec_ana;
GRANT rol_profesorado TO prof_marta, prof_jorge;
GRANT rol_direccion   TO dir_jefatura;
GRANT rol_app         TO app_edugest;
GRANT DBA             TO dba_edugest;

-- 7. Auditoría unificada de los cambios de notas (RA3.h) ---------
BEGIN EXECUTE IMMEDIATE 'NOAUDIT POLICY ap_edugest_notas'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP AUDIT POLICY ap_edugest_notas'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE AUDIT POLICY ap_edugest_notas
    ACTIONS UPDATE ON edugest.matricula,
            DELETE ON edugest.matricula;
AUDIT POLICY ap_edugest_notas;

-- 8. Comprobaciones ----------------------------------------------
SELECT grantee, granted_role FROM dba_role_privs
WHERE  grantee IN ('SEC_ANA','PROF_MARTA','PROF_JORGE','DIR_JEFATURA','APP_EDUGEST','DBA_EDUGEST')
ORDER  BY grantee;
SELECT role, owner, table_name, privilege, column_name
FROM   role_tab_privs WHERE role LIKE 'ROL\_%' ESCAPE '\' ORDER BY role, table_name;
SELECT column_name, updatable FROM dba_updatable_columns
WHERE  owner = 'EDUGEST' AND table_name = 'V_PROF_MIS_MATRICULAS';
PROMPT Seguridad de EduGest creada. Los usuarios personales deben cambiar la contraseña al entrar.
