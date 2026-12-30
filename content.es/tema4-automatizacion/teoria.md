---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 4 · Automatización de tareas

## Resumen del tema

{{< ra "RA4:a,b,c,d,e,f,g,h" >}}

### Objetivos de aprendizaje

- Justificar qué tareas administrativas conviene automatizar (RA4.a).
- Describir los métodos de ejecución de guiones y las herramientas para escribirlos (RA4.b, RA4.c).
- Escribir guiones SQL, PL/SQL y de shell que automaticen tareas, y programarlos (RA4.d).
- Identificar los eventos que pueden activar disparadores y definir disparadores de sistema (RA4.e, RA4.f).
- Usar estructuras de control de flujo (RA4.g).
- Mantener la integridad y la consistencia de la información en los procesos automáticos (RA4.h).

### Temporalización

{{< sesiones unidad="T4" horas="8" >}}
items:
  - {h: 1, tipo: T, t: "Online · Por qué automatizar; herramientas y métodos de ejecución", ref: "§1 y §2"}
  - {h: 1, tipo: T, t: "Online · Guiones SQL*Plus y de shell; cron", ref: "§3"}
  - {h: 2, tipo: P, t: "Presencial · Copia nocturna de EduGest", ref: "Práctica 4.1"}
  - {h: 1, tipo: T, t: "Online · PL/SQL de administración y disparadores de sistema", ref: "§4 y §5"}
  - {h: 1, tipo: P, t: "Presencial · Informe diario y auditoría de DDL", ref: "Práctica 4.2"}
  - {h: 1, tipo: T, t: "Online · DBMS_SCHEDULER, integridad y autoevaluación", ref: "§6 a §8"}
  - {h: 1, tipo: P, t: "Presencial · Tareas programadas", ref: "Práctica 4.3"}
autonomo:
  - "Proyecto EduGest · 20_automatizacion.sql"
  - "Práctica 4.4 (procesos que no rompen nada): ampliación opcional"
{{< /sesiones >}}

Scripts del tema: {{< recurso "sql/asgbd_20_automatizacion.sql" >}} y {{< recurso "scripts/copia_edugest.sh" >}}.

---

## 1. Por qué automatizar

| Tarea | Frecuencia | Riesgo si se olvida | Cómo se automatiza |
|---|---|---|---|
| Copia lógica de EduGest | Diaria | Perder un día de notas | Shell + `expdp` + cron |
| Informe de estado | Diaria | No ver un tablespace lleno hasta que falla | Procedimiento + `DBMS_SCHEDULER` |
| Registro de cambios de estructura | Continua | No saber quién borró una columna | Disparador `AFTER DDL` |
| Purga de registros antiguos | Semanal | Llenar el disco con registros | Procedimiento + `DBMS_SCHEDULER` |
| Estadísticas del optimizador | Diaria | Planes de ejecución malos ([tema 5](/tema5-rendimiento/teoria#5-rendimiento-de-las-consultas)) | Tarea automática de Oracle |

Automatizar aporta **regularidad**, **trazabilidad** (cada ejecución deja registro) y **menos errores humanos**. Pero un proceso automático que falla en silencio es peor que uno manual: todo guion debe **comprobar su resultado y avisar**.

---

## 2. Herramientas y métodos de ejecución

### 2.1 Herramientas para escribir guiones

| Herramienta | Uso |
|---|---|
| VS Code + extensión SQL Developer | Editar `.sql` y `.sh`, ejecutar contra la base de datos, control de versiones |
| SQL Developer | Editor PL/SQL con depurador y compilación |
| `vi`/`nano` en el servidor | Retoques rápidos dentro del contenedor |
| Git | Historial de los guiones: un guion de administración es código |

### 2.2 Métodos de ejecución

| Método | Ejemplo | Cuándo |
|---|---|---|
| Interactivo en el cliente | `@informe.sql` en SQLcl | Pruebas |
| Por lotes desde el SO | `sqlplus -s usuario@servicio @informe.sql` | Desde un shell script |
| Documento *here* | `sqlplus -s / as sysdba <<EOF … EOF` | Pequeños bloques dentro de un script |
| Bloque PL/SQL o procedimiento | `EXEC pr_informe_diario` | Lógica dentro del servidor |
| Programado por el SO | `cron`, *systemd timers*, Programador de tareas de Windows | Tareas que combinan SO y base de datos (copias a disco) |
| Programado por el gestor | `DBMS_SCHEDULER` | Tareas solo de base de datos; viajan con la base de datos |
| Por evento | Disparador | Reaccionar a un suceso (DDL, inicio de sesión, error) |

---

## 3. Guiones SQL\*Plus y de shell

### 3.1 Un guion SQL robusto

```sql
-- informe_sesiones.sql
WHENEVER SQLERROR EXIT SQL.SQLCODE    -- si algo falla, sale con código de error
SET PAGESIZE 100 LINESIZE 200 FEEDBACK OFF
COLUMN username FORMAT A20
SPOOL /tmp/sesiones_&_DATE..txt
SELECT username, status, COUNT(*) sesiones
FROM   v$session WHERE username IS NOT NULL
GROUP  BY username, status ORDER BY 3 DESC;
SPOOL OFF
EXIT
```

### 3.2 Un guion de shell que llama a la base de datos

El guion {{< recurso "scripts/copia_edugest.sh" >}} hace la copia nocturna con Data Pump (la técnica del [tema 6 de GBD](https://lorenalresusta.github.io/GBD/tema6-aseguramiento/teoria/)), comprueba el registro y borra las copias antiguas. Fíjate en:

- `set -euo pipefail`: el guion se detiene ante el primer error.
- La contraseña se lee de un fichero con permisos `600`, **nunca** está en el guion.
- Comprueba el `.log` de `expdp` antes de dar la copia por buena.
- Rota las copias para no llenar el disco.

{{< conexiones "copias" >}}

### 3.3 Programar con cron

```bash
crontab -e            # como usuario oracle
# min hora día mes día_semana  orden
30 2 * * * /opt/oracle/scripts/copia_edugest.sh >> /opt/oracle/scripts/copia.log 2>&1
```

{{< ilustra id="t4-cron" alt="Una línea de cron leída por partes: 30 es el minuto, 2 la hora, y los tres asteriscos son cualquier día, cualquier mes y cualquier día de la semana. Se ejecuta cada día a las 2:30." pie="Un asterisco quiere decir «cualquiera»." >}}

> [!NOTE]
> La imagen oficial de Oracle **no incluye cron**. En el contenedor puedes programar la copia desde el **anfitrión** (`docker exec oracle26ai /opt/oracle/scripts/copia_edugest.sh` en el cron del anfitrión) o con un job `EXECUTABLE` de `DBMS_SCHEDULER`. En la VM de Oracle Linux del tema 1, cron funciona tal cual.

> [!TIP]
> **Prueba el guion como lo ejecutará cron:** `env -i /bin/bash guion.sh`. Arranca sin tus variables y descubres los fallos de día, y no a las tres de la mañana.

---

## 4. PL/SQL al servicio de la administración

En BBDD aprendiste [PL/SQL para la lógica de la aplicación](https://lorenalresusta.github.io/BBDD/ud08-plsql/ud08-teoria/#1-programar-dentro-del-servidor) (y en GBD, los [guiones dentro del servidor](https://lorenalresusta.github.io/GBD/tema5-modificacion/guiones-teoria/)). El DBA lo usa para **consultar el diccionario y decidir**. El procedimiento `pr_informe_diario` del script recorre los tablespaces con un cursor `FOR` y clasifica el estado con `IF/ELSIF`:

```sql
FOR ts IN (SELECT m.tablespace_name, ROUND(m.used_percent, 2) pct
           FROM   sys.dba_tablespace_usage_metrics m
           JOIN   sys.dba_tablespaces t ON t.tablespace_name = m.tablespace_name
           WHERE  t.contents = 'PERMANENT') LOOP
    IF ts.pct >= 95 THEN
        v_estado := 'CRITICO';
    ELSIF ts.pct >= 85 AND v_estado = 'OK' THEN
        v_estado := 'AVISO';
    END IF;
END LOOP;
```

| Estructura | Uso típico en administración |
|---|---|
| `IF … ELSIF … ELSE` | Clasificar un estado (OK / AVISO / CRÍTICO) |
| `CASE` | Traducir códigos (`account_status`) a texto |
| `FOR registro IN (consulta) LOOP` | Recorrer usuarios, tablespaces, jobs… |
| `LOOP … EXIT WHEN` | Borrar por lotes hasta que no quede nada (`pr_purgar_registros`) |
| `EXECUTE IMMEDIATE` | Ejecutar DDL construido en tiempo de ejecución (bloquear usuarios, compilar objetos) |

```sql
-- Bloquear todas las cuentas personales que llevan 90 días sin entrar
BEGIN
    FOR u IN (SELECT username FROM dba_users
              WHERE  oracle_maintained = 'N' AND account_status = 'OPEN'
              AND    last_login < SYSDATE - 90
              AND    username LIKE 'PROF\_%' ESCAPE '\') LOOP
        EXECUTE IMMEDIATE 'ALTER USER ' || DBMS_ASSERT.ENQUOTE_NAME(u.username) || ' ACCOUNT LOCK';
        DBMS_OUTPUT.PUT_LINE('Bloqueado ' || u.username);
    END LOOP;
END;
/
```

> [!WARNING]
> Al construir sentencias con `EXECUTE IMMEDIATE` usa `DBMS_ASSERT` para los nombres: así un nombre manipulado no se convierte en inyección SQL.

> [!IMPORTANT]
> **Privilegios y roles.** Un procedimiento con derechos del definidor (el caso por defecto) **no** ve los privilegios que su propietario recibe por roles. Por eso el script concede a `DBA_EDUGEST` privilegios directos (`GRANT SELECT ON sys.dba_users …`) aunque ya tenga el rol `DBA`.

{{< conexiones "guiones-plsql" >}}

---

## 5. Disparadores de sistema

### 5.1 Eventos que pueden activar un disparador

| Nivel | Eventos | Ejemplo |
|---|---|---|
| Fila / sentencia (DML) | `INSERT`, `UPDATE`, `DELETE` sobre una tabla o vista | [Auditoría de notas de BBDD (UD08 §11.2)](https://lorenalresusta.github.io/BBDD/ud08-plsql/ud08-teoria/#112-auditoría-de-cambios-de-nota) |
| Esquema o base de datos (DDL) | `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `GRANT`, `REVOKE`, `DDL` (todos) | Registrar cambios de estructura de EduGest |
| Base de datos (sistema) | `LOGON`, `LOGOFF`, `STARTUP`, `SHUTDOWN`, `SERVERERROR` | Registrar conexiones, avisar de errores |

Dentro de estos disparadores hay **funciones de atributo de evento**: `ora_sysevent`, `ora_login_user`, `ora_dict_obj_type`, `ora_dict_obj_owner`, `ora_dict_obj_name`, `ora_server_error(1)`…

### 5.2 Ejemplo: quién cambia la estructura de EduGest

```sql
CREATE OR REPLACE TRIGGER dba_edugest.trg_ddl_edugest
AFTER DDL ON DATABASE
DECLARE
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    IF ora_dict_obj_owner = 'EDUGEST' THEN
        INSERT INTO dba_edugest.reg_ddl (usuario, equipo, evento, tipo_obj, propietario, objeto)
        VALUES (ora_login_user, SYS_CONTEXT('USERENV', 'HOST'), ora_sysevent,
                ora_dict_obj_type, ora_dict_obj_owner, ora_dict_obj_name);
        COMMIT;
    END IF;
END;
/
```

> [!CAUTION]
> Un disparador `AFTER LOGON` con un error puede **impedir que nadie se conecte** (salvo quien tiene `ADMINISTER DATABASE TRIGGER`). Por eso `trg_logon_personal` captura cualquier excepción con `WHEN OTHERS THEN NULL`. Prueba estos disparadores siempre con un snapshot a mano.

```sql
ALTER TRIGGER dba_edugest.trg_logon_personal DISABLE;   -- desactivar sin borrar
SELECT trigger_name, triggering_event, status FROM dba_triggers WHERE owner = 'DBA_EDUGEST';
```

{{< conexiones "disparadores" "auditoria" >}}

---

## 6. Tareas programadas con DBMS_SCHEDULER

`DBMS_SCHEDULER` (visto en la [UD08 de BBDD, §12](https://lorenalresusta.github.io/BBDD/ud08-plsql/ud08-teoria/#12-eventos-tareas-programadas)) separa **qué** se ejecuta de **cuándo**:

```sql
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'DBA_EDUGEST.JOB_INFORME_DIARIO',
        job_type        => 'STORED_PROCEDURE',
        job_action      => 'DBA_EDUGEST.PR_INFORME_DIARIO',
        start_date      => SYSTIMESTAMP AT TIME ZONE 'Europe/Madrid',
        repeat_interval => 'FREQ=WEEKLY; BYDAY=MON,TUE,WED,THU,FRI; BYHOUR=7; BYMINUTE=0; BYSECOND=0',
        enabled         => TRUE);
END;
/
EXEC DBMS_SCHEDULER.RUN_JOB('DBA_EDUGEST.JOB_INFORME_DIARIO')     -- ejecutar ya, para probar
```

| Vista | Qué muestra |
|---|---|
| `DBA_SCHEDULER_JOBS` | Jobs, estado y próxima ejecución |
| `DBA_SCHEDULER_JOB_RUN_DETAILS` | Historial: resultado, duración y error de cada ejecución |
| `DBA_AUTOTASK_CLIENT` | Tareas automáticas de Oracle (estadísticas, asesores) |

```sql
SELECT job_name, status, error#, actual_start_date, run_duration
FROM   dba_scheduler_job_run_details
WHERE  owner = 'DBA_EDUGEST' ORDER BY actual_start_date DESC FETCH FIRST 10 ROWS ONLY;
```

### 6.1 ¿cron o DBMS_SCHEDULER?

| | cron | DBMS_SCHEDULER |
|---|---|---|
| Ejecuta | Cualquier programa del SO | PL/SQL, programas del SO (`EXECUTABLE`), cadenas |
| Si la base de datos está parada | Se ejecuta (y falla) | No se ejecuta |
| Historial | El que escribas en un log | Automático en el diccionario |
| Se copia con la base de datos | No | Sí |

{{< conexiones "tareas-programadas" >}}

---

## 7. Integridad y consistencia en los procesos automáticos

| Medida | Ejemplo en los scripts |
|---|---|
| **Transacción completa o nada** | `pr_informe_diario` hace `ROLLBACK` y relanza la excepción si algo falla |
| **Idempotencia**: ejecutar dos veces da el mismo resultado | `MERGE` del informe; `DROP … IF EXISTS` al inicio de los scripts |
| **Transacción autónoma** solo para registros | Los disparadores guardan el registro aunque la operación principal falle |
| **Lotes** para operaciones masivas | La purga borra de 1 000 en 1 000 con `COMMIT` entre lotes |
| **Comprobación del resultado** | El shell busca `successfully completed` en el log de `expdp` |
| **Límites de seguridad** | `pr_purgar_registros` se niega a borrar menos de 30 días (`RAISE_APPLICATION_ERROR`) |
| **Bloqueos explícitos** cuando hace falta | `SELECT … FOR UPDATE` antes de un proceso que modifica muchas filas |

{{< ilustra id="t4-idempotencia" alt="Un script que se ejecuta dos veces por error. Con INSERT deja la fila repetida. Con MERGE, la segunda vez actualiza la misma fila y el resultado es igual que ejecutarlo una vez." pie="Una tarea automática puede repetirse: el resultado debe ser el mismo." >}}

{{< conexiones "transacciones" >}}

---

## 8. Autoevaluación

{{< quiz >}}
- q: "Tu procedimiento consulta DBA_USERS y falla con ORA-00942 aunque el propietario tiene el rol DBA. ¿Por qué?"
  options: ["DBA_USERS no existe en la PDB", "En los procedimientos de definidor no cuentan los privilegios recibidos por roles", "Falta COMMIT"]
  answer: 1
  explain: "Hay que conceder SELECT sobre la vista directamente al propietario del procedimiento."
- q: "¿Qué evento usarías para registrar cada DROP TABLE en EduGest?"
  options: ["AFTER LOGON ON DATABASE", "AFTER DDL ON DATABASE (o AFTER DROP)", "BEFORE INSERT ON matricula"]
  answer: 1
  explain: "DROP es una sentencia DDL; los disparadores DDL se definen a nivel de esquema o de base de datos."
- q: "¿Por qué los disparadores de registro usan PRAGMA AUTONOMOUS_TRANSACTION?"
  options: ["Para ser más rápidos", "Para que su COMMIT no afecte a la transacción del usuario y el registro se guarde siempre", "Porque es obligatorio en los disparadores"]
  answer: 1
  explain: "La transacción autónoma es independiente de la que disparó el evento."
- q: "La base de datos estuvo parada a las 07:00. ¿Qué pasa con JOB_INFORME_DIARIO?"
  options: ["Se ejecuta igualmente", "No se ejecuta en ese momento; Oracle lo lanza al arrancar si la ejecución no ha caducado", "Se borra"]
  answer: 1
  explain: "El planificador vive dentro del gestor; las ejecuciones pendientes se recuperan al arrancar según su configuración."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema4-automatizacion/tema4-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [GBD · Tema 5 · Guiones dentro del servidor](https://lorenalresusta.github.io/GBD/tema5-modificacion/guiones-teoria/).
- [GBD · Tema 6 · Aseguramiento de la información](https://lorenalresusta.github.io/GBD/tema6-aseguramiento/teoria/).
- [SAD · UD02 · Copias de seguridad](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud02/ud02-teoria/#7-copias-de-seguridad-estrategia).
- [Mantenimiento de contenedores · UD04 · Copias y actualizaciones](https://lorenalresusta.github.io/Mantenimiento-Contenedores/ud04-backup-actualizaciones/ud04-teoria/).

Documentación oficial y otras fuentes:

- [Oracle AI Database PL/SQL Language Reference: disparadores](https://docs.oracle.com/en/database/oracle/oracle-database/26/lnpls/).
- [Oracle AI Database Administrator's Guide: Oracle Scheduler](https://docs.oracle.com/en/database/oracle/oracle-database/26/admin/).
- [BBDD · UD08 · PL/SQL](https://lorenalresusta.github.io/BBDD/ud08-plsql/ud08-teoria/).
