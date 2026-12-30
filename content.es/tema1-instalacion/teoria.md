---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 1 · Instalación del sistema gestor

## Resumen del tema

Un sistema gestor de bases de datos (SGBD) no es "un programa que guarda tablas": es un conjunto de **procesos, memoria y ficheros** que colaboran para que muchos usuarios lean y escriban a la vez sin perder datos. Para instalarlo bien hay que saber qué piezas tiene, qué necesita del sistema operativo y dónde mirar cuando algo falla.

{{< ra "RA1:a,b,c,d,e,f,g,h,i,j" >}}

### Objetivos de aprendizaje

- Describir la función de cada elemento de un SGBD tomando Oracle como ejemplo (RA1.a).
- Comparar los principales gestores y elegir uno justificadamente (RA1.b, RA1.c).
- Identificar el software y el hardware necesarios para la instalación (RA1.d, RA1.e).
- Instalar Oracle AI Database 26ai Free en un contenedor y en Oracle Linux, y documentarlo (RA1.f, RA1.g).
- Interpretar los mensajes de error y los ficheros de registro para resolver incidencias (RA1.h, RA1.i).
- Verificar el funcionamiento del gestor instalado (RA1.j).

### Temporalización

{{< sesiones unidad="T1" horas="9" >}}
items:
  - {h: 2, tipo: T, t: "Online · Elementos de un SGBD: instancia y base de datos en Oracle", ref: "§1"}
  - {h: 1, tipo: T, t: "Online · Gestores, criterios de selección y requisitos", ref: "§2 y §3 · Práctica 1.1"}
  - {h: 2, tipo: P, t: "Presencial · Instalación en contenedor documentada", ref: "Práctica 1.2"}
  - {h: 1, tipo: T, t: "Online · Registros y mensajes de error", ref: "§5"}
  - {h: 1, tipo: P, t: "Presencial · Incidencias provocadas", ref: "Práctica 1.4"}
  - {h: 1, tipo: T, t: "Online · Verificación y autoevaluación", ref: "§6 a §8"}
  - {h: 1, tipo: P, t: "Presencial · Servidor de EduGest", ref: "Proyecto"}
autonomo:
  - "Práctica 1.3 (instalación en Oracle Linux): ampliación opcional"
{{< /sesiones >}}

---

## 1. Elementos de un sistema gestor

{{< figura src="sgbd-overview.svg" alt="Componentes de un SGBD" caption="Componentes de un SGBD (repaso del tema 1 de GBD)." >}}

En GBD viste los [componentes lógicos de un SGBD](https://lorenalresusta.github.io/GBD/tema1-introduccion/teoria/#5-arquitectura-y-componentes-de-un-sgbd) (diccionario, lenguajes, gestor de transacciones…). Como administrador te interesa cómo se **materializan** en el servidor. En Oracle se distinguen dos cosas que en el día a día se confunden:

| Concepto | Qué es | Dónde está |
|---|---|---|
| **Instancia** | Memoria (SGA y PGA) + procesos en segundo plano | En la RAM del servidor, mientras está arrancada |
| **Base de datos** | Conjunto de ficheros con los datos y su estructura | En disco: `/opt/oracle/oradata/FREE/` |

```mermaid
flowchart TB
    subgraph Instancia
      SGA["SGA (memoria compartida)<br/>buffer cache · shared pool · redo log buffer"]
      P["Procesos de fondo<br/>PMON · SMON · DBWn · LGWR · CKPT · ARCn"]
    end
    U([Sesión de usuario]) --> SP[Proceso servidor + PGA] --> SGA
    SGA --> DF[(Ficheros de datos .dbf)]
    P --> CF[(Ficheros de control .ctl)]
    P --> RL[(Redo logs en línea)]
    SP -.lee.-> PF[[spfile · fichero de contraseñas]]
```

### 1.1 Memoria

- **SGA** (*System Global Area*): compartida por todas las sesiones. Contiene la *buffer cache* (bloques de datos leídos), la *shared pool* (sentencias SQL analizadas y diccionario) y el *redo log buffer* (cambios pendientes de escribir).
- **PGA** (*Program Global Area*): privada de cada proceso servidor. Se usa para ordenar, combinar y guardar variables de sesión.

{{< ilustra id="t1-memoria" alt="Memoria de Oracle. La SGA es común: la comparten todas las sesiones y tiene la buffer cache, la shared pool y el redo log buffer. Cada sesión tiene además su propia PGA." pie="Una SGA para todos y una PGA para cada sesión." >}}

### 1.2 Procesos en segundo plano

| Proceso | Función |
|---|---|
| `DBWn` | Escribe en los ficheros de datos los bloques modificados de la buffer cache |
| `LGWR` | Escribe el redo log buffer en los redo logs en línea (al hacer `COMMIT`) |
| `CKPT` | Marca los puntos de control en los ficheros de control y de datos |
| `SMON` | Recupera la instancia al arrancar tras una caída |
| `PMON` | Limpia los recursos de las sesiones que terminan de forma anómala |
| `ARCn` | Copia los redo logs llenos (*archivelog*), si la base de datos está en ese modo |

```bash
# Dentro del contenedor: los procesos se llaman ora_<proceso>_<SID>
ps -ef | grep ora_ | grep -v grep
```

### 1.3 Ficheros

| Fichero | Contenido | Vista para consultarlo |
|---|---|---|
| Datos (`.dbf`) | Tablas, índices… agrupados en **tablespaces** | `DBA_DATA_FILES` |
| Control (`.ctl`) | Estructura física: nombres de ficheros, SCN, checkpoints | `V$CONTROLFILE` |
| Redo log | Historial de cambios para recuperar la instancia | `V$LOG`, `V$LOGFILE` |
| Parámetros (`spfile<SID>.ora`) | Configuración de la instancia ([tema 2](/tema2-configuracion/teoria#2-parámetros-de-la-instancia)) | `V$PARAMETER` |
| Contraseñas (`orapw<SID>`) | Usuarios con privilegios `SYSDBA`, `SYSOPER`… | `V$PWFILE_USERS` |
| Alert log y trazas | Registro de sucesos y errores | `V$DIAG_INFO` |

{{< ilustra id="t1-ficheros" alt="Los datos lógicos y los ficheros físicos. Una tabla está en un tablespace y el tablespace guarda sus datos en uno o varios ficheros dbf del disco." pie="La tabla se crea en un tablespace; el tablespace decide en qué ficheros del disco acaba." >}}

{{< conexiones "diccionario" >}}

### 1.4 Arquitectura multitenant: CDB y PDB

Desde 21c, Oracle **solo** admite arquitectura multitenant. Una **CDB** (`FREE`) contiene el contenedor raíz `CDB$ROOT`, la semilla `PDB$SEED` y una o varias **PDB** (`FREEPDB1`), que para las aplicaciones son bases de datos independientes. Una instancia sirve a toda la CDB.

{{< ilustra id="t1-multitenant" alt="La CDB es como un edificio: la instancia, la memoria y el redo son comunes. Cada PDB es un piso con su propia llave: PDB$SEED es el piso modelo y FREEPDB1 es donde está EduGest." pie="El edificio es común; cada piso tiene su llave." >}}

```sql
-- Como SYS en la CDB
SELECT con_id, name, open_mode FROM v$pdbs;
```

> [!TIP]
> Piensa en la CDB como un **edificio** (instancia, memoria y redo comunes) y en cada PDB como un **piso** con su propia llave: EduGest vive en el piso `FREEPDB1`.

{{< conexiones "arquitectura-sgbd" >}}

---

## 2. Principales gestores y cómo elegir

| Gestor | Modelo / licencia | Puntos fuertes | A tener en cuenta |
|---|---|---|---|
| **Oracle Database** | Relacional y multimodelo · comercial (Free gratuita con límites) | Escalabilidad, alta disponibilidad, PL/SQL, herramientas de administración | Coste de licencias de EE y opciones |
| **Microsoft SQL Server** | Relacional · comercial (Express y Developer gratuitas) | Integración con el ecosistema Microsoft | Ediciones y licencias por núcleo |
| **PostgreSQL** | Objeto-relacional · libre (licencia PostgreSQL) | Estándar SQL, extensibilidad, sin coste | Alta disponibilidad con herramientas externas |
| **MySQL / MariaDB** | Relacional · GPL / comercial | Muy extendido en web, sencillo | Diferencias entre motores de almacenamiento |
| **IBM Db2** | Relacional · comercial | Grandes sistemas (mainframe) | Menor presencia en pymes |
| **SQLite** | Embebido · dominio público | Sin servidor, cero configuración | No es multiusuario concurrente |

### 2.1 Criterios de selección

1. **Requisitos funcionales:** tipo de datos (relacional, documentos, geoespacial), volumen, concurrencia.
2. **Disponibilidad:** ¿cuánto tiempo puede estar parado? ¿hace falta replicación?
3. **Coste total:** licencias, soporte, hardware, formación del personal.
4. **Plataforma:** sistemas operativos admitidos, nube, contenedores.
5. **Ecosistema:** herramientas, comunidad, perfil profesional del equipo.

> [!NOTE]
> En estos apuntes usamos Oracle porque ya lo conoces de [GBD](https://lorenalresusta.github.io/GBD/tema3-diseno-fisico/teoria/#1-sql-y-oracle), porque es el gestor de referencia en grandes organizaciones y porque su edición Free tiene las mismas herramientas que la comercial. Los conceptos (instancia, parámetros, privilegios, planes de ejecución, réplicas) existen en todos los gestores con otros nombres.

{{< conexiones "eleccion-sgbd" >}}

---

## 3. Requisitos de software y hardware

### 3.1 Software

| Elemento | Contenedor | Oracle Linux (RPM) |
|---|---|---|
| Sistema operativo | Cualquiera con Docker/Podman (Windows necesita WSL 2) | Oracle Linux 8 o RHEL 8 de 64 bits (comprueba la versión admitida en la guía de instalación) |
| Paquetes previos | Docker Desktop o Docker Engine | `oracle-ai-database-preinstall-26ai`: crea el usuario `oracle`, los grupos y los parámetros del núcleo |
| Software del gestor | Imagen `container-registry.oracle.com/database/free` | `oracle-ai-database-free-26ai-23.26.x-1.el8.x86_64.rpm` |
| Clientes | SQL\*Plus incluido; SQLcl y SQL Developer aparte | Igual |

### 3.2 Hardware

| Recurso | Mínimo práctico | Comprobación en Linux |
|---|---|---|
| CPU | 64 bits, 2 núcleos (Free no usa más) | `lscpu` |
| RAM | 2 GB para Oracle + sistema operativo (recomendado 4 GB en la VM) | `free -h` |
| Swap | Igual a la RAM hasta 16 GB | `swapon --show` |
| Disco | ~10 GB de software y datos iniciales | `df -h /opt` |
| `/dev/shm` | Al menos el tamaño de la memoria de Oracle | `df -h /dev/shm` |

> [!WARNING]
> El error más frecuente al instalar en una VM pequeña es **quedarse sin memoria o sin swap**: el instalador termina pero la instancia no arranca. Comprueba los requisitos **antes** de instalar y anota el resultado en la documentación (RA1.e).

{{< conexiones "recursos-sistema" >}}

---

## 4. Métodos de instalación

{{< tabs >}}
{{% tab "Contenedor (recomendado)" %}}
```bash
docker pull container-registry.oracle.com/database/free:latest
docker run -d --name oracle26ai -p 1521:1521 \
  -e ORACLE_PWD=Oracle_2026 \
  -v oracle-data:/opt/oracle/oradata \
  container-registry.oracle.com/database/free:latest
docker logs -f oracle26ai          # hasta DATABASE IS READY TO USE!
```
Ventajas: rápido, reproducible y fácil de borrar. Es la opción del [entorno de trabajo](/guia/entorno).
{{% /tab %}}
{{% tab "Oracle Linux 8 (RPM)" %}}
```bash
# Como root
dnf install -y oracle-ai-database-preinstall-26ai
dnf -y localinstall /tmp/oracle-ai-database-free-26ai-23.26.0-1.el8.x86_64.rpm
/etc/init.d/oracle-free-26ai configure     # pide la contraseña de SYS/SYSTEM/PDBADMIN

# Como oracle
export ORACLE_HOME=/opt/oracle/product/26ai/dbhomeFree
export ORACLE_SID=FREE
export PATH=$ORACLE_HOME/bin:$PATH
sqlplus / as sysdba
```
Ventajas: ves todo lo que el contenedor esconde (usuario `oracle`, parámetros del núcleo, servicio del sistema).
{{% /tab %}}
{{< /tabs >}}

### 4.1 Documentar la instalación

Una instalación que no está documentada **no se puede repetir**. El documento de instalación (práctica 1.2) debe recoger como mínimo:

- Fecha, autor y objetivo.
- Comprobación de requisitos (con la salida de las órdenes).
- Versión exacta instalada (`SELECT banner_full FROM v$version;`).
- Órdenes ejecutadas, en el orden en que se ejecutaron.
- Rutas: `ORACLE_BASE`, `ORACLE_HOME`, ficheros de datos, alert log.
- Incidencias encontradas y cómo se resolvieron.
- Pruebas de verificación.

{{< conexiones "oracle-contenedor" >}}

---

## 5. Mensajes de error y ficheros de registro

| Fuente | Dónde está | Qué contiene |
|---|---|---|
| Salida del instalador / `docker logs` | Pantalla o `docker logs oracle26ai` | Progreso y errores de la creación de la base de datos |
| **Alert log** | `$ORACLE_BASE/diag/rdbms/free/FREE/trace/alert_FREE.log` | Arranques, paradas, cambios de parámetros, errores `ORA-` graves |
| Trazas | Mismo directorio, ficheros `.trc` | Detalle de un error concreto |
| Log del listener | `$ORACLE_BASE/diag/tnslsnr/<host>/listener/trace/listener.log` | Conexiones aceptadas y rechazadas |

```sql
SELECT name, value FROM v$diag_info WHERE name IN ('Diag Trace', 'Diag Alert');
```

```bash
tail -50 /opt/oracle/diag/rdbms/free/FREE/trace/alert_FREE.log
adrci exec="show alert -tail 30"      # herramienta oficial de diagnóstico
```

### 5.1 Leer un mensaje `ORA-`

Un error de Oracle tiene un **código** y un **texto**. Busca primero el código: `oerr ora 12514` (en el servidor) o la documentación *Error Messages* explican la causa y la acción recomendada.

| Error | Causa habitual en la instalación | Acción |
|---|---|---|
| `ORA-27125: unable to create shared memory segment` | Límites del núcleo o `/dev/shm` pequeño | Revisar el paquete *preinstall* y `shm_size` del contenedor |
| `ORA-00845: MEMORY_TARGET not supported on this system` | `/dev/shm` menor que la memoria configurada | Ampliar `/dev/shm` |
| `ORA-12514` / `ORA-12541` | Listener sin el servicio o parado | `lsnrctl status`, esperar a que termine de arrancar |
| `ORA-01031: insufficient privileges` al usar `/ as sysdba` | El usuario del SO no está en el grupo `dba` | Conectarse como `oracle` |
| `ORA-00442` | Segunda instalación de Free en el mismo equipo | Una sola instalación por máquina o contenedor |

{{< conexiones "registros-errores" >}}

> [!TIP]
> **Busca el primer `ORA-`, no el último.** Un fallo suele arrastrar otros. Copia el código en el buscador de errores de Oracle y lee la causa y la acción que propone.

---

## 6. Verificar el funcionamiento

```sql
-- Como SYS en la CDB
SELECT instance_name, status, database_status FROM v$instance;     -- OPEN / ACTIVE
SELECT name, open_mode FROM v$pdbs;                                -- FREEPDB1 READ WRITE
SELECT banner_full FROM v$version;
SELECT tablespace_name, status FROM dba_tablespaces;
```

```bash
lsnrctl status          # el listener ofrece los servicios FREE y FREEPDB1
```

Y una prueba funcional: crear EduGest con los [scripts de GBD](/guia/proyecto-edugest#4-scripts-descargables) y contar las matrículas (143).

---

## 7. Errores frecuentes

| Error | Causa | Solución |
|---|---|---|
| Conectar a `FREE` y crear usuarios | La CDB exige usuarios comunes `C##` | Conectar al servicio `FREEPDB1` |
| Borrar el contenedor sin volumen | Los datos estaban dentro del contenedor | Usar siempre `-v oracle-data:/opt/oracle/oradata` |
| "Instalado" sin verificar | El contenedor arranca pero la base de datos no | Esperar a `DATABASE IS READY TO USE!` y ejecutar las consultas del §6 |

## 8. Autoevaluación

{{< quiz >}}
- q: "¿Qué diferencia hay entre instancia y base de datos en Oracle?"
  options: ["Son sinónimos", "La instancia es memoria y procesos; la base de datos son los ficheros en disco", "La instancia son los ficheros y la base de datos la memoria"]
  answer: 1
  explain: "La instancia existe solo mientras está arrancada (SGA, PGA y procesos); la base de datos son los ficheros de datos, control y redo."
- q: "¿Qué proceso escribe en los redo logs cuando se hace COMMIT?"
  options: ["DBWn", "LGWR", "SMON"]
  answer: 1
  explain: "LGWR (Log Writer) vuelca el redo log buffer a los redo logs en línea; DBWn escribe los bloques de datos más tarde."
- q: "Ves ORA-65096 al crear un usuario. ¿Qué ha pasado?"
  options: ["Falta cuota en USERS", "Estás conectado a la CDB en lugar de a la PDB", "La contraseña no cumple el perfil"]
  answer: 1
  explain: "En CDB$ROOT solo se pueden crear usuarios comunes (prefijo C##). EduGest se crea en FREEPDB1."
- q: "¿Dónde buscas primero por qué la instancia no arrancó?"
  options: ["En el alert log", "En USER_TABLES", "En tnsnames.ora"]
  answer: 0
  explain: "El alert log registra cada arranque, parada y error grave de la instancia."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema1-instalacion/tema1-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [GBD · Tema 1 · Sistemas de almacenamiento y SGBD](https://lorenalresusta.github.io/GBD/tema1-introduccion/teoria/).
- [BBDD · UD01 · Introducción a las bases de datos](https://lorenalresusta.github.io/BBDD/ud01-introduccion/ud01-teoria/).
- [Docker desde cero · UD02 · Contenedores](https://lorenalresusta.github.io/Docker/ud02-contenedores/ud02-teoria/).

Documentación oficial y otras fuentes:

- [Oracle AI Database Free: guía de instalación para Linux](https://docs.oracle.com/en/database/oracle/oracle-database/26/xeinl/).
- [Oracle AI Database Concepts: arquitectura de memoria, procesos y almacenamiento](https://docs.oracle.com/en/database/oracle/oracle-database/26/cncpt/).
- [Restricciones de la licencia Free](https://docs.oracle.com/en/database/oracle/oracle-database/26/xeinw/licensing-restrictions.html).
