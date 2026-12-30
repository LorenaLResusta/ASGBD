---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 2 · Configuración del sistema gestor

## Resumen del tema

{{< ra "RA2:a,b,c,d,e,f,g,h" >}}

### Objetivos de aprendizaje

- Describir las fases de arranque y los modos de parada de Oracle (RA2.a).
- Elegir la organización de almacenamiento adecuada para cada tabla (RA2.b).
- Asegurar las cuentas de administración (RA2.c).
- Configurar el listener, los clientes y la conectividad en red (RA2.d, RA2.e).
- Definir las características por defecto de una base de datos nueva (RA2.f).
- Ajustar los parámetros de conexión: máximos y tiempos de espera (RA2.g).
- Documentar la configuración (RA2.h).

### Temporalización

{{< sesiones unidad="T2" horas="7" >}}
items:
  - {h: 1, tipo: T, t: "Online · Arranque, parada y parámetros", ref: "§1 y §2"}
  - {h: 1, tipo: P, t: "Presencial · Ciclo de arranque y parada", ref: "Práctica 2.1"}
  - {h: 1, tipo: T, t: "Online · Almacenamiento, cuentas de administración y Oracle Net", ref: "§3 a §5"}
  - {h: 2, tipo: P, t: "Presencial · Red, clientes y cuentas", ref: "Práctica 2.2"}
  - {h: 1, tipo: T, t: "Online · Valores por defecto, conexiones y documentación", ref: "§6 a §9"}
  - {h: 1, tipo: P, t: "Presencial · Límites de conexión", ref: "Práctica 2.4"}
autonomo:
  - "Proyecto EduGest · capítulo de configuración del manual"
  - "Práctica 2.3 (PDB para EduGest): ampliación opcional"
{{< /sesiones >}}

---

## 1. Arranque y parada

### 1.1 Fases del arranque

```mermaid
stateDiagram-v2
    [*] --> SHUTDOWN
    SHUTDOWN --> NOMOUNT: STARTUP NOMOUNT<br/>lee el spfile, reserva la SGA, arranca procesos
    NOMOUNT --> MOUNT: ALTER DATABASE MOUNT<br/>abre los ficheros de control
    MOUNT --> OPEN: ALTER DATABASE OPEN<br/>abre ficheros de datos y redo
    OPEN --> SHUTDOWN: SHUTDOWN [NORMAL | TRANSACTIONAL | IMMEDIATE | ABORT]
```

| Fase | Qué se puede hacer | Ejemplo de uso |
|---|---|---|
| `NOMOUNT` | Crear una base de datos, recrear ficheros de control | Recuperación de desastres |
| `MOUNT` | Renombrar ficheros de datos, activar `ARCHIVELOG`, recuperar | Mantenimiento físico |
| `OPEN` | Uso normal | Explotación |

```sql
-- sqlplus / as sysdba (en la CDB)
SHUTDOWN IMMEDIATE
STARTUP MOUNT
SELECT status FROM v$instance;      -- MOUNTED
ALTER DATABASE OPEN;
```

### 1.2 Modos de parada

| Modo | Nuevas conexiones | Sesiones activas | Transacciones en curso | Recuperación al arrancar |
|---|---|---|---|---|
| `NORMAL` | No | Espera a que terminen | Espera | No |
| `TRANSACTIONAL` | No | Se desconectan al acabar su transacción | Espera | No |
| `IMMEDIATE` | No | Se desconectan | Se deshacen (*rollback*) | No |
| `ABORT` | No | Se cortan | Se pierden en memoria | **Sí** (la hace SMON) |

{{< ilustra id="t2-parada" alt="Cuatro modos de parar, de más suave a más brusco. NORMAL espera a que se vayan las sesiones, TRANSACTIONAL espera a que acaben su transacción, IMMEDIATE deshace lo que esté a medias y ABORT corta y obliga a recuperar al arrancar." pie="De esperar a todos a desenchufar. Lo habitual es IMMEDIATE." >}}

> [!CAUTION]
> `SHUTDOWN ABORT` equivale a desenchufar el servidor. Solo cuando `IMMEDIATE` no responde.

### 1.3 Las PDB también se abren y se cierran

```sql
ALTER PLUGGABLE DATABASE freepdb1 CLOSE IMMEDIATE;
ALTER PLUGGABLE DATABASE freepdb1 OPEN;
ALTER PLUGGABLE DATABASE freepdb1 SAVE STATE;   -- que se abra sola al arrancar la CDB
```

### 1.4 Arranque con el sistema operativo

En el contenedor, `docker start`/`docker stop` arrancan y paran la instancia (con `--restart unless-stopped` se arranca con Docker). En Oracle Linux, el servicio `oracle-free-26ai` (`systemctl enable|start|stop`).

---

## 2. Parámetros de la instancia

La instancia lee al arrancar el **fichero de parámetros de servidor** (`spfile`). Los parámetros se consultan en `V$PARAMETER` (o `SHOW PARAMETER`) y se cambian con `ALTER SYSTEM`:

```sql
SHOW PARAMETER spfile
SHOW PARAMETER sga_target
ALTER SYSTEM SET open_cursors = 400 SCOPE = BOTH;     -- memoria y spfile
ALTER SYSTEM SET processes = 200 SCOPE = SPFILE;      -- estático: requiere reinicio
CREATE PFILE = '/tmp/init_respaldo.ora' FROM SPFILE;  -- copia legible para documentar
```

| `SCOPE` | Efecto |
|---|---|
| `MEMORY` | Solo hasta el próximo reinicio |
| `SPFILE` | Se guarda; actúa en el próximo arranque (obligatorio en parámetros estáticos) |
| `BOTH` | Las dos cosas (solo en parámetros dinámicos) |

> [!TIP]
> Antes de cambiar parámetros, guarda un `PFILE`. Si la instancia no arranca tras un cambio, puedes arrancar con `STARTUP PFILE='/tmp/init_respaldo.ora'`.

{{< conexiones "diccionario" >}}

---

## 3. Motor de base de datos y organización del almacenamiento

En MySQL/MariaDB "seleccionar el motor" significa elegir **InnoDB** (transaccional) o **MyISAM/Aria/MEMORY** por tabla. Oracle tiene un único motor transaccional, pero permite elegir **cómo se organiza físicamente** cada tabla:

| Opción en Oracle | Cuándo usarla | Equivalente aproximado |
|---|---|---|
| Tabla *heap* (por defecto) | Uso general | InnoDB |
| Tabla organizada por índice (`ORGANIZATION INDEX`) | Tablas pequeñas consultadas siempre por la clave | Índice agrupado de InnoDB |
| Tabla temporal global/privada | Datos de trabajo de una sesión | `MEMORY`/`TEMPORARY` |
| Tablespace por aplicación | Separar datos de EduGest de otros | Ficheros por tabla de InnoDB |
| `INMEMORY` (columnar) | Informes analíticos (opción de pago en EE) | Motores columnares |

```sql
-- Catálogo de ciclos: pequeño y siempre por clave
CREATE TABLE ciclo_iot (
    cod_ciclo VARCHAR2(8) PRIMARY KEY,
    nombre    VARCHAR2(100)
) ORGANIZATION INDEX;
```

```sql
-- MySQL / MariaDB (comparación)
SHOW ENGINES;
CREATE TABLE log_accesos (...) ENGINE = InnoDB;
```

{{< conexiones "arquitectura-sgbd" >}}

---

## 4. Asegurar las cuentas de administración

| Medida | Orden |
|---|---|
| Cambiar las contraseñas de instalación | `ALTER USER sys IDENTIFIED BY "…";` · `ALTER USER system IDENTIFIED BY "…";` |
| Revisar quién tiene privilegios administrativos | `SELECT * FROM v$pwfile_users;` |
| Bloquear cuentas que no se usan | `SELECT username, account_status FROM dba_users WHERE oracle_maintained = 'N';` |
| No trabajar como `SYS`: DBA nominal | `CREATE USER dba_ana …; GRANT DBA TO dba_ana;` ([tema 3](/tema3-control-acceso/teoria#4-cuentas-de-usuario)) |
| Perfil de contraseñas para administradores | `CREATE PROFILE pf_admin LIMIT FAILED_LOGIN_ATTEMPTS 3 …` |
| Limitar `/ as sysdba` a quien tiene acceso al SO | Solo el usuario `oracle` está en el grupo `dba` |

> [!WARNING]
> En la imagen de contenedor, `ORACLE_PWD` fija **la misma contraseña** para `SYS`, `SYSTEM` y `PDBADMIN`. Es la primera cosa que hay que cambiar en un servidor que no sea de aula. El contenedor ofrece `docker exec oracle26ai ./setPassword.sh <nueva>`.

{{< conexiones "contrasenas-perfiles" >}}

---

## 5. Red y clientes: Oracle Net

```mermaid
flowchart LR
    C[Cliente<br/>SQLcl · SQL Developer · app] -- "1. //host:1521/FREEPDB1" --> L[Listener<br/>puerto 1521]
    L -- "2. entrega la conexión" --> S[Proceso servidor de la instancia]
    S --> DB[(FREEPDB1)]
```

### 5.1 El listener

```bash
lsnrctl status        # servicios que ofrece y fichero de configuración
lsnrctl services
cat $ORACLE_HOME/network/admin/listener.ora
```

{{< ilustra id="t2-listener" alt="La instancia registra su servicio en el listener. El cliente llama al listener por el puerto 1521 y pide un servicio; el listener lo pone en contacto con un proceso servidor y se aparta." pie="El listener es la recepción: atiende la llamada, la pasa y ya no interviene." >}}

La instancia **registra** sus servicios en el listener automáticamente (parámetro `LOCAL_LISTENER`).

### 5.2 Métodos de nombrado en el cliente

| Método | Ejemplo | Fichero |
|---|---|---|
| *Easy Connect* | `sql edugest@//servidor:1521/FREEPDB1` | Ninguno |
| Nombres locales | `sql edugest@EDUGEST` | `tnsnames.ora` |

```text
# tnsnames.ora (en el cliente; carpeta indicada por TNS_ADMIN)
EDUGEST =
  (DESCRIPTION =
    (ADDRESS = (PROTOCOL = TCP)(HOST = servidor-edugest)(PORT = 1521))
    (CONNECT_DATA = (SERVICE_NAME = FREEPDB1)))
```

### 5.3 Restringir quién se conecta

```text
# sqlnet.ora del servidor: solo la red del aula y el servidor de aplicaciones
TCP.VALIDNODE_CHECKING = YES
TCP.INVITED_NODES = (127.0.0.1, 172.17.0.0/16, 10.0.2.0/24)
```

> [!IMPORTANT]
> El puerto del listener **nunca** debe estar abierto a Internet. Con contenedores, publícalo solo en la interfaz local: `-p 127.0.0.1:1521:1521`.

{{< conexiones "red-conexiones" "cifrado" >}}

> [!TIP]
> **Diagnostica la conexión por partes:** ¿responde la máquina?, ¿escucha el listener (`lsnrctl status`)?, ¿conoce el servicio?, ¿entra el usuario? Cada pregunta descarta un código `ORA-` distinto.

---

## 6. Características por defecto de las bases de datos

Al crear una PDB (o una base de datos) se fijan valores que heredarán todos los usuarios y objetos:

| Característica | Cómo se fija | Cómo se consulta |
|---|---|---|
| Juego de caracteres | Al crear la CDB (`AL32UTF8`) | `SELECT value FROM nls_database_parameters WHERE parameter = 'NLS_CHARACTERSET';` |
| Tablespace por defecto | `ALTER DATABASE DEFAULT TABLESPACE edugest_data;` | `database_properties` |
| Tablespace temporal | `ALTER DATABASE DEFAULT TEMPORARY TABLESPACE temp;` | `database_properties` |
| Idioma y formato de fecha | `NLS_LANGUAGE`, `NLS_TERRITORY`, `NLS_DATE_FORMAT` | `nls_session_parameters` |
| Zona horaria | `ALTER DATABASE SET TIME_ZONE = 'Europe/Madrid';` | `SELECT dbtimezone FROM dual;` |
| Perfil por defecto | `ALTER PROFILE DEFAULT LIMIT …` | `dba_profiles` |

```sql
-- Como SYS en la CDB: una PDB propia para EduGest
CREATE PLUGGABLE DATABASE edugestpdb
    ADMIN USER pdbadmin IDENTIFIED BY "Pdb_2026"
    FILE_NAME_CONVERT = ('/pdbseed/', '/edugestpdb/');
ALTER PLUGGABLE DATABASE edugestpdb OPEN;
ALTER PLUGGABLE DATABASE edugestpdb SAVE STATE;

ALTER SESSION SET CONTAINER = edugestpdb;
CREATE TABLESPACE edugest_data DATAFILE SIZE 100M AUTOEXTEND ON NEXT 50M MAXSIZE 2G;
ALTER DATABASE DEFAULT TABLESPACE edugest_data;
```

---

## 7. Parámetros relativos a las conexiones

| Qué se limita | Dónde | Ejemplo |
|---|---|---|
| Procesos y sesiones máximas de la instancia | Parámetros `PROCESSES`, `SESSIONS` | `ALTER SYSTEM SET processes = 150 SCOPE = SPFILE;` |
| Sesiones simultáneas por usuario | Perfil `SESSIONS_PER_USER` | `ALTER PROFILE pf_app LIMIT SESSIONS_PER_USER 20;` |
| Tiempo de inactividad | Perfil `IDLE_TIME` (minutos) | `ALTER PROFILE pf_personal LIMIT IDLE_TIME 30;` |
| Duración máxima de una sesión | Perfil `CONNECT_TIME` | `… CONNECT_TIME 480` |
| Tiempo para completar el inicio de sesión | `sqlnet.ora`: `SQLNET.INBOUND_CONNECT_TIMEOUT` | `= 60` |
| Detectar clientes caídos | `sqlnet.ora`: `SQLNET.EXPIRE_TIME` (minutos) | `= 10` |

```sql
-- Los límites de recursos de los perfiles necesitan este parámetro
SHOW PARAMETER resource_limit       -- TRUE por defecto en versiones recientes
SELECT resource_name, current_utilization, max_utilization, limit_value
FROM v$resource_limit WHERE resource_name IN ('processes', 'sessions');
```

---

## 8. Documentar la configuración

El capítulo de configuración del manual del DBA recoge: parámetros cambiados (valor anterior, nuevo y motivo), ficheros de red (`listener.ora`, `sqlnet.ora`, `tnsnames.ora`), cuentas administrativas y su política, y cómo arrancar y parar el servicio. Exporta el `PFILE` y guárdalo en Git junto al manual.

## 9. Autoevaluación

{{< quiz >}}
- q: "¿En qué fase de arranque se puede activar el modo ARCHIVELOG?"
  options: ["NOMOUNT", "MOUNT", "OPEN"]
  answer: 1
  explain: "Con la base de datos montada se leen los ficheros de control pero los de datos están cerrados: es cuando se cambian aspectos físicos."
- q: "Cambias PROCESSES con SCOPE=BOTH y obtienes ORA-02095. ¿Por qué?"
  options: ["PROCESSES es estático: hay que usar SCOPE=SPFILE y reiniciar", "Falta COMMIT", "No eres SYSTEM"]
  answer: 0
  explain: "Los parámetros estáticos no se pueden cambiar en memoria."
- q: "¿Qué perfil de recursos desconecta a un usuario inactivo?"
  options: ["CONNECT_TIME", "IDLE_TIME", "SESSIONS_PER_USER"]
  answer: 1
  explain: "IDLE_TIME mide minutos sin actividad; CONNECT_TIME es la duración total de la sesión."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema2-configuracion/tema2-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [GBD · Entorno de trabajo · Clientes para Oracle](https://lorenalresusta.github.io/GBD/guia/entorno/#3-clientes-para-oracle).
- [SAD · UD06 · Seguridad perimetral](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud06/ud06-teoria/).
- [IAW · UD01 · MariaDB junto al servidor web](https://lorenalresusta.github.io/IAW/ud01-servidores-web/ud01-teoria/#7-mariadb-ce-ra1c-ra1f).

Documentación oficial y otras fuentes:

- [Oracle AI Database Administrator's Guide: arranque y parada](https://docs.oracle.com/en/database/oracle/oracle-database/26/admin/).
- [Oracle AI Database Net Services Administrator's Guide](https://docs.oracle.com/en/database/oracle/oracle-database/26/netag/).
- [Oracle AI Database Reference: parámetros de inicialización](https://docs.oracle.com/en/database/oracle/oracle-database/26/refrn/).
