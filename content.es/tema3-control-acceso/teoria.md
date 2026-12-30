---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 3 · Control de acceso

## Resumen del tema

{{< ra "RA3:a,b,c,d,e,f,g,h" >}}

### Objetivos de aprendizaje

- Diseñar vistas adaptadas a cada tipo de usuario (RA3.a) y sinónimos para ocultar el esquema (RA3.b).
- Crear, modificar, bloquear y eliminar cuentas de usuario (RA3.c).
- Distinguir privilegios de sistema, de objeto y de esquema (RA3.d).
- Agrupar privilegios en roles y asignarlos o retirarlos (RA3.e, RA3.f, RA3.g).
- Garantizar los requisitos de seguridad con perfiles, auditoría y buenas prácticas (RA3.h).

### Temporalización

{{< sesiones unidad="T3" horas="7" >}}
items:
  - {h: 1, tipo: T, t: "Online · Mínimo privilegio, vistas por usuario y sinónimos", ref: "§1 a §3"}
  - {h: 1, tipo: P, t: "Presencial · Vistas y sinónimos de EduGest", ref: "Prácticas 3.1 y 3.2"}
  - {h: 1, tipo: T, t: "Online · Usuarios, privilegios y roles", ref: "§4 a §6"}
  - {h: 2, tipo: P, t: "Presencial · Roles y usuarios del instituto", ref: "Práctica 3.3"}
  - {h: 1, tipo: T, t: "Online · Perfiles, auditoría y requisitos de seguridad", ref: "§7 y §8"}
  - {h: 1, tipo: T, t: "Online · Auditoría de notas y autoevaluación", ref: "Práctica 3.4 · §9"}
autonomo:
  - "Proyecto EduGest · 10_seguridad.sql"
  - "Práctica 3.5 (reto de tutoría): ampliación opcional"
{{< /sesiones >}}

Todo el tema se apoya en el script {{< recurso "sql/asgbd_10_seguridad.sql" >}}, que puedes ejecutar como `SYSTEM` sobre el [EduGest de GBD](https://lorenalresusta.github.io/GBD/guia/proyecto-edugest/).

---

## 1. Mínimo privilegio y matriz de permisos

Cada usuario debe tener **solo** lo imprescindible para su trabajo. Antes de escribir un solo `GRANT`, el administrador dibuja una **matriz de permisos** con el cliente:

| Objeto | Secretaría | Profesorado | Dirección | Aplicación |
|---|---|---|---|---|
| `ALUMNO` | S, I, U | — | — | S, I, U |
| `MATRICULA` | S, I, U, D | U (`nota_final`) de sus grupos, vía vista | — | S, I, U, D |
| `FALTA_ASISTENCIA` | S, I, U, D | S, I, U | — | S, I, U, D |
| Estadísticas | — | — | S (vista agregada) | — |

```mermaid
flowchart LR
    subgraph EDUGEST[Esquema EDUGEST]
      T[(Tablas)]
      V1[v_sec_alumnado]
      V2[v_prof_mis_matriculas]
      V3[v_dir_estadisticas]
    end
    RS[rol_secretaria] --> T & V1
    RP[rol_profesorado] --> V2
    RD[rol_direccion] --> V3
    RA[rol_app] --> RS
    sec_ana([sec_ana]) --> RS
    prof([prof_marta · prof_jorge]) --> RP
    dir([dir_jefatura]) --> RD
    app([app_edugest]) --> RA
```

---

## 2. Vistas personalizadas para cada tipo de usuario

En BBDD viste las [vistas como herramienta de diseño](https://lorenalresusta.github.io/BBDD/ud05-ddl-dcl/ud05-teoria/#9-vistas). Para el administrador son una **barrera de seguridad**: se concede acceso a la vista, nunca a la tabla.

{{< ilustra id="t3-vistas" alt="La tabla de matrículas tiene nombre, módulo, profesor y nota. A Marta se le da permiso sobre una vista que solo enseña las filas de sus grupos y no la tabla. Las demás filas y columnas quedan ocultas." pie="La vista es una ventana: deja ver un trozo de la tabla y nada más." >}}

| Técnica | Qué oculta | Ejemplo en EduGest |
|---|---|---|
| Proyección (columnas) | Datos personales | `v_dir_estadisticas` no tiene nombres |
| Selección (filas) | Filas de otros | `v_prof_mis_matriculas` filtra por el profesor conectado |
| Agregación | Detalle individual | Notas medias por grupo |
| `WITH READ ONLY` / `WITH CHECK OPTION` | Modificaciones indebidas | Dirección no puede cambiar nada |

La vista del profesorado usa el **contexto de la sesión** para saber quién pregunta:

```sql
WHERE i.id_profesor = (SELECT c.id_profesor FROM edugest.cuenta_profesor c
                       WHERE  c.usuario = SYS_CONTEXT('USERENV', 'SESSION_USER'))
```

Así **una sola vista** sirve a todo el claustro: cada profesor ve solo sus filas.

```sql
-- ¿Qué columnas de la vista se pueden modificar?
SELECT column_name, updatable FROM dba_updatable_columns
WHERE owner = 'EDUGEST' AND table_name = 'V_PROF_MIS_MATRICULAS';
```

> [!TIP]
> Para filtrar filas en **todas** las consultas de una tabla sin depender de vistas, Oracle ofrece *Virtual Private Database* (`DBMS_RLS`) y, desde 23ai, *SQL Firewall* para bloquear sentencias no previstas. Son ampliaciones del tema.

---

## 3. Sinónimos

Un **sinónimo** es un alias de un objeto. Evita escribir el esquema y permite cambiar el objeto real sin tocar las aplicaciones.

```sql
-- Público: lo ve cualquier usuario (pero necesita privilegios sobre el objeto)
CREATE PUBLIC SYNONYM mis_matriculas FOR edugest.v_prof_mis_matriculas;

-- Privado: solo en el esquema donde se crea
CREATE SYNONYM sec_ana.alumnos FOR edugest.v_sec_alumnado;

DROP PUBLIC SYNONYM mis_matriculas;
SELECT owner, synonym_name, table_owner, table_name FROM dba_synonyms WHERE table_owner = 'EDUGEST';
```

> [!WARNING]
> Un sinónimo **no concede permisos**: si `prof_marta` no tiene `SELECT` sobre la vista, `SELECT * FROM mis_matriculas` devuelve `ORA-00942`. Y crear sinónimos públicos exige el privilegio `CREATE PUBLIC SYNONYM`, que solo debe tener el DBA.

{{< conexiones "vistas-sinonimos" >}}

---

## 4. Cuentas de usuario

```sql
CREATE USER prof_marta IDENTIFIED BY "Prof_Marta_2026!"
    PROFILE pf_personal
    PASSWORD EXPIRE            -- debe cambiarla al entrar
    QUOTA 0 ON users;          -- no puede crear objetos

ALTER USER prof_marta ACCOUNT LOCK;      -- baja temporal
ALTER USER prof_marta ACCOUNT UNLOCK;
DROP USER prof_marta;                    -- falla si tiene objetos
DROP USER prof_marta CASCADE;            -- borra también sus objetos

SELECT username, account_status, profile, expiry_date
FROM   dba_users WHERE oracle_maintained = 'N';
```

| Tipo de cuenta | Ejemplo | Características |
|---|---|---|
| Esquema propietario | `EDUGEST` | Tiene las tablas; **nadie** debería conectarse con ella en explotación (puede bloquearse o ser *schema-only*: `CREATE USER … NO AUTHENTICATION`) |
| Personal | `sec_ana`, `prof_marta` | Una por persona, con perfil y caducidad |
| De aplicación | `app_edugest` | Sin caducidad, contraseña guardada fuera del código |
| Administrador nominal | `dba_edugest` | Rol `DBA`, perfil estricto, auditada |

---

## 5. Privilegios

| Tipo | Qué permite | Ejemplos | Vista |
|---|---|---|---|
| **De sistema** | Acciones en toda la base de datos | `CREATE SESSION`, `CREATE TABLE`, `SELECT ANY TABLE` | `DBA_SYS_PRIVS` |
| **De objeto** | Acciones sobre un objeto concreto | `SELECT`, `INSERT`, `UPDATE (col)`, `DELETE`, `EXECUTE`, `REFERENCES` | `DBA_TAB_PRIVS`, `DBA_COL_PRIVS` |
| **De esquema** (23ai) | Un privilegio `ANY` limitado a un esquema | `GRANT SELECT ANY TABLE ON SCHEMA edugest TO …` | `DBA_SCHEMA_PRIVS` |
| **Administrativos** | Arrancar, parar, copias… | `SYSDBA`, `SYSOPER`, `SYSBACKUP`, `SYSDG`, `SYSKM` | `V$PWFILE_USERS` |

```sql
GRANT CREATE SESSION TO prof_marta;
GRANT SELECT, UPDATE (nota_final) ON edugest.v_prof_mis_matriculas TO prof_marta;
REVOKE UPDATE ON edugest.v_prof_mis_matriculas FROM prof_marta;
```

| Opción | Se aplica a | Al revocar |
|---|---|---|
| `WITH ADMIN OPTION` | Privilegios de sistema y roles | **No** se revoca en cascada |
| `WITH GRANT OPTION` | Privilegios de objeto | **Sí** se revoca en cascada |

---

## 6. Roles: agrupar y desagrupar privilegios

```sql
CREATE ROLE rol_profesorado;
GRANT CREATE SESSION TO rol_profesorado;                         -- agrupar
GRANT SELECT, UPDATE (nota_final) ON edugest.v_prof_mis_matriculas TO rol_profesorado;
REVOKE INSERT ON edugest.falta_asistencia FROM rol_profesorado;  -- desagrupar

GRANT rol_profesorado TO prof_marta, prof_jorge;                 -- asignar grupo
REVOKE rol_profesorado FROM prof_jorge;                          -- retirar grupo

-- Un rol puede contener otro
CREATE ROLE rol_app;
GRANT rol_secretaria TO rol_app;
```

{{< ilustra id="t3-roles" alt="Sin roles, cuatro permisos por tres personas son doce órdenes GRANT. Con un rol, se dan los cuatro permisos al rol y el rol a las tres personas: siete órdenes. Si llega alguien nuevo, basta una más." pie="4 permisos y 3 personas: 12 GRANT sueltos o 7 con un rol." >}}

| Vista | Información |
|---|---|
| `DBA_ROLES` | Roles existentes |
| `DBA_ROLE_PRIVS` | Qué roles tiene cada usuario (o rol) |
| `ROLE_SYS_PRIVS`, `ROLE_TAB_PRIVS` | Qué contiene cada rol |
| `SESSION_ROLES`, `SESSION_PRIVS` | Qué tiene activo la sesión actual |

> [!WARNING]
> Los privilegios recibidos **a través de un rol** no sirven dentro de procedimientos PL/SQL con derechos del definidor ni para crear vistas sobre objetos de otro esquema (lo verás al [automatizar con PL/SQL en el tema 4](/tema4-automatizacion/teoria#4-plsql-al-servicio-de-la-administración) y en la [UD08 de BBDD](https://lorenalresusta.github.io/BBDD/ud08-plsql/ud08-teoria/#104-procedimientos-transacciones-y-privilegios)). Por eso a veces hace falta concederlos directamente (lo verás en el tema 4).

### Taller de roles y privilegios

{{< privilegios >}}

{{< conexiones "usuarios-privilegios" >}}

> [!TIP]
> **Prueba siempre con la cuenta de la persona.** Conéctate como ella y comprueba dos cosas: que puede hacer su trabajo y que **no** puede hacer lo demás. La segunda es la que se olvida.

---

## 7. Perfiles

Un **perfil** fija la política de contraseñas y límites de recursos de un grupo de usuarios:

```sql
CREATE PROFILE pf_personal LIMIT
    FAILED_LOGIN_ATTEMPTS 5  PASSWORD_LOCK_TIME 1/24
    PASSWORD_LIFE_TIME 180   PASSWORD_GRACE_TIME 7
    PASSWORD_REUSE_MAX 5     PASSWORD_REUSE_TIME 365
    SESSIONS_PER_USER 3      IDLE_TIME 30
    PASSWORD_VERIFY_FUNCTION ora12c_verify_function;

ALTER USER sec_ana PROFILE pf_personal;
SELECT resource_name, limit FROM dba_profiles WHERE profile = 'PF_PERSONAL';
```

{{< conexiones "contrasenas-perfiles" >}}

---

## 8. Garantizar los requisitos de seguridad

### 8.1 Auditoría unificada

```sql
CREATE AUDIT POLICY ap_edugest_notas
    ACTIONS UPDATE ON edugest.matricula, DELETE ON edugest.matricula;
AUDIT POLICY ap_edugest_notas;

-- ¿Quién cambió notas y cuándo?
SELECT event_timestamp, dbusername, action_name, object_name, sql_text
FROM   unified_audit_trail
WHERE  unified_audit_policies LIKE '%AP_EDUGEST_NOTAS%'
ORDER  BY event_timestamp DESC;

-- Inicios de sesión fallidos (política predefinida)
SELECT policy_name FROM audit_unified_enabled_policies;
```

{{< conexiones "auditoria" >}}

### 8.2 Lista de comprobación del administrador

- [ ] Ninguna aplicación ni persona usa `SYS`, `SYSTEM` ni la cuenta propietaria del esquema.
- [ ] Nadie salvo los DBA tiene privilegios `ANY` ni el rol `DBA`.
- [ ] `PUBLIC` no tiene privilegios sobre objetos de EduGest (`SELECT * FROM dba_tab_privs WHERE grantee = 'PUBLIC' AND owner = 'EDUGEST'`).
- [ ] Las cuentas personales tienen perfil con caducidad y bloqueo.
- [ ] Los cambios de notas se auditan y alguien revisa la auditoría.
- [ ] El puerto 1521 no es accesible desde fuera ([tema 2](/tema2-configuracion/teoria#53-restringir-quién-se-conecta)) y el tráfico va [cifrado](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud03/ud03-teoria/#7-protocolos-seguros-tls-https-y-acme) si sale del servidor.
- [ ] Los datos personales solo los ven quienes los necesitan (minimización del RGPD).

{{< conexiones "cifrado" >}}

---

## 9. Autoevaluación

{{< quiz >}}
- q: "prof_marta ejecuta SELECT * FROM mis_matriculas y obtiene ORA-00942. El sinónimo público existe. ¿Qué falta?"
  options: ["CREATE SYNONYM", "El privilegio SELECT sobre la vista (directo o por rol)", "Un COMMIT"]
  answer: 1
  explain: "El sinónimo es solo un nombre; el acceso lo da el privilegio de objeto."
- q: "Revocas a un usuario un privilegio de objeto que había concedido WITH GRANT OPTION a otros. ¿Qué pasa con ellos?"
  options: ["Lo conservan", "Lo pierden en cascada", "Oracle no permite revocarlo"]
  answer: 1
  explain: "Los privilegios de objeto se revocan en cascada; los de sistema con ADMIN OPTION no."
- q: "¿Qué vista te dice qué roles tiene activos tu sesión?"
  options: ["SESSION_ROLES", "DBA_ROLES", "USER_TABLES"]
  answer: 0
  explain: "SESSION_ROLES muestra los roles habilitados en la sesión actual."
- q: "¿Por qué la vista del profesorado usa SYS_CONTEXT('USERENV','SESSION_USER')?"
  options: ["Para que sea más rápida", "Para que cada profesor vea solo sus filas con una única vista", "Porque es obligatorio en las vistas"]
  answer: 1
  explain: "El filtro depende de quién está conectado."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema3-control-acceso/tema3-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [SAD · UD01 · Autenticación y control de acceso](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud01/ud01-teoria/#8-autenticación-y-control-de-acceso).
- [SAD · UD04 · Control de acceso y gestión de permisos](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud04/ud04-teoria/#4-control-de-acceso-y-gestión-de-permisos).
- [IAW · UD03 · PHP y bases de datos](https://lorenalresusta.github.io/IAW/ud03-php-bases-datos/ud03-teoria/).

Documentación oficial y otras fuentes:

- [Oracle AI Database Security Guide](https://docs.oracle.com/en/database/oracle/oracle-database/26/dbseg/).
- [BBDD · UD05 · Control de datos](https://lorenalresusta.github.io/BBDD/ud05-ddl-dcl/ud05-teoria/) (apuntes de DAM/DAW en los que se basa este tema).
