---
title: "Entorno de trabajo"
weight: 3
---

# Entorno de trabajo

En ASGBD se usa **Oracle AI Database 26ai Free**, el mismo gestor que en [GBD](https://lorenalresusta.github.io/GBD/guia/entorno/). La diferencia es el **punto de vista**: ya no te conectas solo como `EDUGEST`, sino como **administrador** (`SYS` y `SYSTEM`), entras en el sistema operativo del servidor y tocas su configuración. Por eso necesitas un entorno que puedas **romper y reconstruir** sin miedo.

| | Puesto del alumno | Laboratorio de varios nodos ([tema 6](/tema6-disponibilidad)) |
|---|---|---|
| **SGBD** | Oracle AI Database 26ai Free (23.26.x) | Dos o tres contenedores Oracle Free en una red Docker |
| **Instalación** | Contenedor Docker o Podman (tema 1 también en máquina virtual Oracle Linux) | `docker compose` (ver §7) |
| **Cliente de línea de órdenes** | SQL\*Plus (dentro del contenedor) y SQLcl (`sql`) | Igual |
| **Cliente gráfico** | Oracle SQL Developer (panel *DBA*) o su extensión para VS Code | Igual |

> [!NOTE]
> **Límites de la edición Free:** como máximo 2 núcleos de CPU, 2 GB de RAM y 12 GB de datos de usuario, y **una sola instalación por máquina, máquina virtual o contenedor**. Para tener varios servidores (tema 6) se usan varios contenedores. Algunas opciones de Enterprise Edition (por ejemplo Data Guard) no forman parte de Free: en esos casos los apuntes indican la alternativa.

## 1. Requisitos

- Sistema operativo de 64 bits: Windows 10/11, macOS (Apple Silicon o Intel) o Linux.
- Al menos **8 GB de RAM** (Oracle Free reserva hasta 2 GB) y **15 GB libres** en disco.
- **Docker Desktop** (Windows y macOS) o **Docker Engine / Podman** (Linux). En Windows, Docker Desktop necesita **WSL 2**.

> [!TIP]
> Si tu equipo no puede ejecutar contenedores, en Windows puedes instalar Oracle AI Database Free con el instalador ZIP oficial. También puedes usar una máquina virtual Linux del aula. Los scripts del curso son los mismos en todos los casos.

## 2. Oracle AI Database 26ai Free en un contenedor

{{% steps %}}

1. **Descarga la imagen oficial** desde el registro de contenedores de Oracle:

    ```bash
    docker pull container-registry.oracle.com/database/free:latest
    ```

2. **Crea y arranca el contenedor.** La variable `ORACLE_PWD` fija la contraseña de `SYS`, `SYSTEM` y `PDBADMIN`. El volumen `oracle-data` conserva los datos aunque borres el contenedor.

    ```bash
    docker run -d --name oracle26ai \
      -p 1521:1521 \
      -e ORACLE_PWD=Oracle_2026 \
      -v oracle-data:/opt/oracle/oradata \
      container-registry.oracle.com/database/free:latest
    ```

    En PowerShell, sustituye `\` por el carácter de continuación `` ` `` o escribe la orden en una sola línea.

3. **Espera a que la base de datos esté lista.** La primera vez tarda unos minutos. Sigue el registro hasta ver `DATABASE IS READY TO USE!`:

    ```bash
    docker logs -f oracle26ai
    ```

4. **Comprueba la conexión** con SQL\*Plus, que viene dentro del contenedor:

    ```bash
    docker exec -it oracle26ai sqlplus system/Oracle_2026@//localhost:1521/FREEPDB1
    ```

    ```sql
    SELECT banner_full FROM v$version;
    SHOW CON_NAME
    ```

    El resultado debe mostrar `Oracle AI Database 26ai Free` y el contenedor `FREEPDB1`.

{{% /steps %}}

> [!IMPORTANT]
> Oracle Free usa una arquitectura **multitenant**. `FREE` es la base de datos contenedora (CDB) y `FREEPDB1` es la base de datos conectable (PDB) donde trabajaremos. **Conéctate siempre al servicio `FREEPDB1`.** Si creas usuarios en la CDB obtendrás el error `ORA-65096: invalid common user or role name`.

### Gestión diaria del contenedor

```bash
docker stop oracle26ai      # detener al terminar la clase
docker start oracle26ai     # arrancar de nuevo (los datos se conservan)
docker ps -a                # ver el estado de los contenedores
```

{{< conexiones "oracle-contenedor" >}}

## 3. Clientes para Oracle

{{< tabs >}}
{{% tab "SQL Developer (gráfico)" %}}
1. Descarga **Oracle SQL Developer** desde la web de Oracle. Es una aplicación Java que no necesita instalación: basta con descomprimirla.
2. Crea una conexión nueva:
   - **Nombre:** `EduGest`
   - **Usuario:** `edugest` · **Contraseña:** `Edugest_2026`
   - **Nombre de host:** `localhost` · **Puerto:** `1521`
   - **Nombre del servicio:** `FREEPDB1` (marca *Nombre del servicio*, no *SID*)
3. Pulsa **Probar** y después **Conectar**.

Ejecuta una sentencia con `Ctrl+Intro` y el script completo con `F5`.
{{% /tab %}}
{{% tab "VS Code" %}}
1. Instala la extensión **SQL Developer for VS Code** (publicada por Oracle).
2. En el panel de la extensión, crea una conexión con los mismos datos: `localhost`, puerto `1521`, servicio `FREEPDB1`, usuario `edugest`.
3. Abre un fichero `.sql`, selecciona la conexión y ejecuta con `Ctrl+Intro` (sentencia) o `F5` (script).

Es una buena opción si ya usas VS Code en otros módulos y trabajas los scripts con Git.
{{% /tab %}}
{{% tab "SQLcl (terminal)" %}}
**SQLcl** es el cliente moderno de línea de órdenes de Oracle. Necesita Java 11 o superior.

```bash
sql edugest/Edugest_2026@//localhost:1521/FREEPDB1
```

Órdenes útiles de SQLcl y SQL\*Plus (no son SQL, son órdenes del cliente):

| Orden | Para qué sirve |
|---|---|
| `DESC tabla` | Muestra la estructura de una tabla |
| `@fichero.sql` | Ejecuta un script |
| `SET SERVEROUTPUT ON` | Muestra la salida de `DBMS_OUTPUT` ([tema 4](/tema4-automatizacion/teoria#4-plsql-al-servicio-de-la-administración)) |
| `SPOOL salida.txt` / `SPOOL OFF` | Guarda la salida en un fichero (evidencias) |
| `SET SQLFORMAT ansiconsole` | Tablas más legibles (solo SQLcl) |
| `HISTORY` | Historial de órdenes (solo SQLcl) |
{{% /tab %}}
{{< /tabs >}}

## 4. Crear el esquema EduGest

Descarga los scripts del [proyecto EduGest](/guia/proyecto-edugest#4-scripts-descargables) y ejecútalos en orden: `00` como `SYSTEM`, y `01` y `02` como `EDUGEST`.

```sql
-- Comprobación final, conectado como EDUGEST
SELECT table_name, num_rows FROM user_tables ORDER BY table_name;
SELECT COUNT(*) FROM matricula;   -- 143
```

> [!WARNING]
> `num_rows` de `USER_TABLES` muestra las **estadísticas** del optimizador. Puede valer `NULL` hasta que Oracle las recopile. Para contar filas de verdad usa `COUNT(*)`.

## 5. Entrar como administrador

Dentro del contenedor, el usuario del sistema operativo `oracle` pertenece al grupo `dba`, así que puede conectarse como `SYS` **sin contraseña** (autenticación por sistema operativo):

```bash
docker exec -it oracle26ai bash        # shell del servidor
sqlplus / as sysdba                     # conectado a la CDB (FREE) como SYS
```

```sql
SHOW CON_NAME                           -- CDB$ROOT
ALTER SESSION SET CONTAINER = FREEPDB1; -- pasar a la PDB
SHOW CON_NAME                           -- FREEPDB1
```

Desde fuera del contenedor, con contraseña:

```bash
sql sys/Oracle_2026@//localhost:1521/FREE as sysdba        # CDB
sql system/Oracle_2026@//localhost:1521/FREEPDB1           # PDB
```

> [!CAUTION]
> `SYS` puede **parar la base de datos y borrar cualquier cosa**. Úsalo solo para lo que lo exige (arranque, parada, parámetros de instancia). Para el resto del trabajo crea en el [tema 3](/tema3-control-acceso/teoria#4-cuentas-de-usuario) un **DBA nominal** (`dba_tunombre`).

## 6. Snapshots: volver atrás

Antes de cada práctica que toque la configuración, guarda una copia del volumen de datos. Si algo sale mal, la restauras en un minuto:

```bash
docker stop oracle26ai
docker run --rm -v oracle-data:/datos -v "$PWD":/copia alpine \
       tar czf /copia/oracle-data-$(date +%F).tgz -C /datos .
docker start oracle26ai
```

## 7. Laboratorio de varios nodos (tema 6)

{{< recurso "docker/compose-nodos.yaml" >}} levanta dos servidores (`central` y `sede`) en la misma red; el tercero (`archivo`) se añade para la replicación en cadena.

```bash
docker compose -f compose-nodos.yaml up -d central sede
docker compose -f compose-nodos.yaml logs -f        # esperar a DATABASE IS READY TO USE!
```

Entre contenedores, cada nodo se alcanza por su **nombre de servicio**: `//central:1521/FREEPDB1`, `//sede:1521/FREEPDB1`. Desde tu equipo, por los puertos 1521, 1522 y 1523.

> [!TIP]
> Si tu equipo no tiene memoria para dos contenedores, haced el tema 6 **por parejas**: cada uno es un nodo y os conectáis por la red del aula (`//IP-del-compañero:1521/FREEPDB1`).

## 8. Problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| `ORA-12514: listener does not currently know of service` | La base de datos aún está arrancando o el servicio es incorrecto | Espera a `DATABASE IS READY TO USE!` y usa `FREEPDB1` |
| `ORA-01017: invalid username/password` | Contraseña incorrecta o usuario creado en otra PDB | Revisa a qué servicio te conectas al crear el usuario |
| `ORA-65096: invalid common user or role name` | Estás conectado a la CDB (`FREE`) | Conéctate a `FREEPDB1` |
| `ORA-01950: no privileges on tablespace 'USERS'` | El usuario no tiene cuota | `ALTER USER edugest QUOTA UNLIMITED ON users;` |
| El puerto 1521 está ocupado | Hay otra instancia ejecutándose | `docker ps` y detén la otra o cambia el puerto (`-p 1522:1521`) |
| El contenedor se detiene solo | Falta memoria | Asigna al menos 4 GB a Docker Desktop o WSL 2 |

## Referencias

- [Oracle AI Database Free: guía de inicio](https://www.oracle.com/database/free/get-started/).
- [Registro de contenedores de Oracle: imagen `database/free`](https://container-registry.oracle.com/ords/ocr/ba/database/free).
- [Oracle AI Database Free: restricciones de la licencia](https://docs.oracle.com/en/database/oracle/oracle-database/26/xeinw/licensing-restrictions.html).
