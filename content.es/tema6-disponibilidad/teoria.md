---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 6 · Distribución y replicación

## Resumen del tema

{{< ra "RA6:a,b,c,d,e,f,g" >}}

### Objetivos de aprendizaje

- Reconocer la utilidad de las bases de datos distribuidas (RA6.a).
- Describir las políticas de fragmentación (RA6.b).
- Implantar una base de datos distribuida homogénea en Oracle (RA6.c).
- Integrar bases de datos preexistentes en una distribuida (RA6.d).
- Configurar un nodo maestro con varios esclavos y una replicación en cadena (RA6.e, RA6.f).
- Comprobar el efecto de la parada de nodos (RA6.g).

### Temporalización

{{< sesiones unidad="T6" horas="7" >}}
items:
  - {h: 1, tipo: T, t: "Online · Bases de datos distribuidas y fragmentación", ref: "§1 y §2"}
  - {h: 1, tipo: T, t: "Online · Enlaces, transparencia y transacciones distribuidas", ref: "§3 y §4"}
  - {h: 1, tipo: P, t: "Presencial · EduGest distribuido", ref: "Práctica 6.1"}
  - {h: 1, tipo: T, t: "Online · Integración y replicación", ref: "§5 y §6"}
  - {h: 1, tipo: P, t: "Presencial · Réplicas del catálogo", ref: "Práctica 6.3"}
  - {h: 1, tipo: T, t: "Online · Caída de nodos y autoevaluación", ref: "§7 y §8"}
  - {h: 1, tipo: P, t: "Presencial · Simulacro de caída de nodos", ref: "Práctica 6.4"}
autonomo:
  - "Proyecto EduGest · 60_distribucion.sql"
  - "Práctica 6.2 (integrar la base de datos de la sede): ampliación opcional"
{{< /sesiones >}}

Laboratorio: {{< recurso "docker/compose-nodos.yaml" >}} (ver [entorno §7](/guia/entorno#7-laboratorio-de-varios-nodos-tema-6)).

---

## 1. Bases de datos distribuidas

Una **base de datos distribuida** es un conjunto de bases de datos en distintos nodos de una red que el usuario ve como **una sola**.

| Ventajas | Inconvenientes |
|---|---|
| Los datos están cerca de quien los usa (cada sede, sus alumnos) | Más complejidad de administración |
| Si cae un nodo, los demás siguen trabajando | Las consultas que cruzan nodos dependen de la red |
| Crecimiento añadiendo nodos | Transacciones distribuidas más lentas (confirmación en dos fases) |
| Refleja la organización real | Seguridad: más puntos de acceso |

| Tipo | Descripción | Ejemplo |
|---|---|---|
| **Homogénea** | Mismo SGBD en todos los nodos | Oracle en central y sede |
| **Heterogénea** | SGBD distintos | Oracle + PostgreSQL mediante *Database Gateway* |

### Transparencia

| Transparencia | El usuario no necesita saber… | Cómo se consigue en Oracle |
|---|---|---|
| De localización | En qué nodo está el dato | Sinónimos sobre `tabla@enlace` |
| De fragmentación | Que la tabla está partida | Vistas con `UNION ALL` de los fragmentos |
| De replicación | Que hay copias | Vistas materializadas con el mismo nombre que la tabla |

---

## 2. Fragmentación

```mermaid
flowchart TB
    T[ALUMNO global] --> H1["Fragmento horizontal<br/>alumnos de la central<br/>(cod_grupo de la central)"]
    T --> H2["Fragmento horizontal<br/>alumnos de la sede"]
    T --> V1["Fragmento vertical<br/>datos académicos<br/>(id, nia, grupo)"]
    T --> V2["Fragmento vertical<br/>datos de contacto<br/>(id, email, teléfono)"]
```

| Política | Cómo se parte | Cómo se reconstruye | Ejemplo en EduGest |
|---|---|---|---|
| **Horizontal** | Por filas, con una condición (selección) | `UNION ALL` | Alumnado de cada sede |
| **Vertical** | Por columnas, repitiendo la clave (proyección) | `JOIN` por la clave | Datos de contacto en un nodo protegido |
| **Mixta** | Horizontal y luego vertical (o al revés) | Combinación de ambas | Contacto del alumnado de la sede |
| **Replicación** (asignación) | Copia completa en varios nodos | Cualquiera de las copias | Catálogo de ciclos y módulos |

Una fragmentación es correcta si cumple **completitud** (todo dato está en algún fragmento), **reconstrucción** (se puede rehacer la tabla original) y **disyunción** (en la horizontal, ninguna fila está en dos fragmentos).

{{< conexiones "distribuidas" >}}

---

## 3. Base de datos distribuida homogénea con enlaces

Un **enlace de base de datos** (*database link*) permite a una sesión de un nodo usar objetos de otro: `tabla@enlace`.

```mermaid
flowchart LR
    subgraph central[Nodo central · //central:1521/FREEPDB1]
      C1[(ciclo · modulo)]
      C2[(alumno central)]
      V[v_alumno_global]
    end
    subgraph sede[Nodo sede · //sede:1521/FREEPDB1]
      S1[(alumno sede)]
      R1[(mv_ciclo · mv_modulo)]
    end
    V -- "@sede" --> S1
    R1 -- "@central (refresco)" --> C1
```

```sql
-- En CENTRAL, como EDUGEST (necesita CREATE DATABASE LINK)
CREATE DATABASE LINK sede
    CONNECT TO edugest IDENTIFIED BY "Edugest_2026"
    USING '//sede:1521/FREEPDB1';

SELECT COUNT(*) FROM alumno@sede;                 -- probar el enlace
SELECT * FROM dual@sede;

-- Transparencia de localización
CREATE SYNONYM alumno_sede FOR alumno@sede;

-- Transparencia de fragmentación: el alumnado de las dos sedes como una tabla
CREATE OR REPLACE VIEW v_alumno_global AS
    SELECT 'CENTRAL' sede, id_alumno, nia, nombre, apellidos, cod_grupo FROM alumno
    UNION ALL
    SELECT 'SEDE'    sede, id_alumno, nia, nombre, apellidos, cod_grupo FROM alumno_sede;
```

| Vista | Qué muestra |
|---|---|
| `USER_DB_LINKS` / `DBA_DB_LINKS` | Enlaces definidos |
| `V$DBLINK` | Enlaces abiertos en la sesión |
| `DBA_2PC_PENDING` | Transacciones distribuidas pendientes |

> [!WARNING]
> Un enlace con `CONNECT TO … IDENTIFIED BY` guarda la contraseña en el diccionario. Usa en el nodo remoto un usuario con **solo** los privilegios que necesita el enlace (por ejemplo, `SELECT` sobre las tablas a compartir), nunca `SYSTEM`. Y evita los enlaces `PUBLIC` salvo que todos los usuarios deban usarlos.

{{< conexiones "red-conexiones" >}}

---

## 4. Transacciones distribuidas

Si una transacción modifica datos en **dos nodos**, Oracle usa la **confirmación en dos fases** (*two-phase commit*, 2PC) de forma automática:

```mermaid
sequenceDiagram
    participant C as Central (coordinador)
    participant S as Sede
    C->>S: 1. PREPARE (¿puedes confirmar?)
    S-->>C: Preparado
    C->>S: 2. COMMIT
    S-->>C: Confirmado
```

```sql
-- Trasladar un alumno de la central a la sede: dos nodos, una transacción
INSERT INTO alumno@sede SELECT * FROM alumno WHERE id_alumno = 15;
DELETE FROM alumno WHERE id_alumno = 15;
COMMIT;      -- 2PC: o se hace en los dos nodos o en ninguno
```

Si un nodo cae entre las dos fases, la transacción queda **en duda** (`DBA_2PC_PENDING`). Oracle la resuelve sola al volver el nodo (proceso `RECO`); el DBA puede forzarla con `COMMIT FORCE` o `ROLLBACK FORCE`.

{{< conexiones "transacciones" >}}

---

## 5. Integrar bases de datos preexistentes

La sede no empieza de cero: ya tenía su propia base de datos (otro esquema, otros nombres de columnas). Integrarla consiste en:

1. **Conectar** los nodos con enlaces (y, si el gestor es distinto, con *Oracle Database Gateway* o *Heterogeneous Services* vía ODBC).
2. **Mapear** el esquema local al global con vistas que renombran y convierten columnas.
3. **Resolver conflictos**: claves que se repiten en los dos nodos, códigos distintos para lo mismo, formatos de fecha.
4. **Ofrecer una vista global** en el nodo que la necesite.

```sql
-- La sede usaba la tabla ESTUDIANTES (codigo, nombre_completo, curso)
CREATE OR REPLACE VIEW v_alumno_sede_integrado AS
    SELECT 100000 + codigo                     AS id_alumno,   -- evita choques de clave
           LPAD(codigo, 8, '0')                AS nia,
           REGEXP_SUBSTR(nombre_completo, '^[^,]+')         AS apellidos,
           TRIM(REGEXP_SUBSTR(nombre_completo, '[^,]+$'))   AS nombre,
           DECODE(curso, 'PRIMERO', '1ASIR-S', 'SEGUNDO', '2ASIR-S') AS cod_grupo
    FROM   estudiantes@sede_antigua;
```

---

## 6. Replicación

| Esquema | Descripción | Herramienta en Oracle |
|---|---|---|
| **Maestro → esclavos** | Un nodo recibe los cambios y los propaga a copias de solo lectura | Vistas materializadas de solo lectura; Data Guard (EE) |
| **En cadena** | Un esclavo es a su vez maestro de otro (A → B → C) | Vistas materializadas multinivel; *cascaded standby* (EE) |
| **Multimaestro** | Varios nodos aceptan cambios y se sincronizan | GoldenGate (producto aparte) |

> [!NOTE]
> **Data Guard** (réplica física completa de la base de datos) es la solución de alta disponibilidad de Oracle, pero no forma parte de la edición Free. En el laboratorio replicamos **objetos** con vistas materializadas, que sí funcionan en Free y muestran los mismos conceptos: maestro, réplica, retraso, refresco y caída de nodos.

### 6.1 Maestro y varios esclavos

```sql
-- En CENTRAL (maestro): registro de cambios para refrescos incrementales
CREATE MATERIALIZED VIEW LOG ON edugest.modulo WITH PRIMARY KEY;
CREATE MATERIALIZED VIEW LOG ON edugest.ciclo  WITH PRIMARY KEY;
-- Usuario de réplica con solo lectura sobre el catálogo
CREATE USER repl_catalogo IDENTIFIED BY "Repl_2026!";
GRANT CREATE SESSION TO repl_catalogo;
GRANT SELECT ON edugest.ciclo TO repl_catalogo;
GRANT SELECT ON edugest.modulo TO repl_catalogo;
GRANT SELECT ON edugest.mlog$_ciclo TO repl_catalogo;
GRANT SELECT ON edugest.mlog$_modulo TO repl_catalogo;

-- En SEDE (esclavo 1) y en ARCHIVO (esclavo 2), como EDUGEST
CREATE DATABASE LINK central CONNECT TO repl_catalogo IDENTIFIED BY "Repl_2026!"
    USING '//central:1521/FREEPDB1';
CREATE MATERIALIZED VIEW mv_modulo
    REFRESH FAST START WITH SYSDATE NEXT SYSDATE + 5/1440   -- cada 5 minutos
    AS SELECT * FROM edugest.modulo@central;

SELECT mview_name, last_refresh_type, last_refresh_date, staleness FROM user_mviews;
EXEC DBMS_MVIEW.REFRESH('MV_MODULO', 'F')   -- refresco manual incremental
```

{{< ilustra id="t6-replicacion" alt="El maestro recibe las escrituras y envía copias a dos esclavos de solo lectura. Las consultas se reparten entre los esclavos." pie="Se escribe en un sitio y se lee en varios." >}}

### 6.2 Replicación en cadena

`ARCHIVO` no se conecta a la central: replica **desde la sede**, que a su vez replica de la central (central → sede → archivo). Así la central solo atiende a un esclavo y la sede hace de *relevo*.

```sql
-- En SEDE: permitir que otros repliquen su copia
GRANT SELECT ON edugest.mv_modulo TO repl_catalogo;   -- usuario de réplica creado también en la sede

-- En ARCHIVO
CREATE DATABASE LINK sede CONNECT TO repl_catalogo IDENTIFIED BY "Repl_2026!"
    USING '//sede:1521/FREEPDB1';
CREATE MATERIALIZED VIEW mv_modulo_archivo
    REFRESH COMPLETE START WITH SYSDATE NEXT SYSDATE + 1/24  -- cada hora
    AS SELECT * FROM edugest.mv_modulo@sede;
```

> [!TIP]
> El segundo nivel usa refresco **completo** porque es el más sencillo y funciona siempre. Los refrescos incrementales sobre otra vista materializada (vistas materializadas *multinivel*) exigen registros de cambios también en el nivel intermedio: es una buena ampliación.

{{< conexiones "replicacion-ha" >}}

---

## 7. Efecto de la parada de nodos

| Nodo parado | Central | Sede | Archivo |
|---|---|---|---|
| **Central** | — | Trabaja con su alumnado; el catálogo replicado sigue legible pero **no se refresca** (`staleness = STALE` tras cambios); `v_alumno_global` no existe aquí | Sigue leyendo su copia; la cadena no recibe novedades |
| **Sede** | `v_alumno_global` falla (`ORA-12541`/`ORA-02063`); el resto funciona | — | El refresco falla; se reintenta (`DBA_JOBS`/`DBA_SCHEDULER_JOBS` con fallos) |
| **Archivo** | Sin efecto | Sin efecto | — |

Al volver un nodo, los refrescos pendientes se ejecutan y las transacciones distribuidas en duda se resuelven. Comprobarlo es parte del simulacro (práctica 6.4).

```bash
docker stop sede          # simular la caída
docker start sede         # volver
```

```sql
-- Diagnóstico tras la caída
SELECT mview_name, staleness, last_refresh_date FROM user_mviews;
SELECT local_tran_id, state FROM dba_2pc_pending;
SELECT job, what, failures, broken FROM user_jobs;   -- refrescos programados por la vista materializada
```

> [!IMPORTANT]
> Diseña pensando en la caída: lo que una sede necesita para trabajar **sola** (su alumnado, el catálogo) debe estar en ella, local o replicado. Lo que solo hace falta a veces (estadísticas globales) puede consultarse a distancia.

{{< conexiones "copias" >}}

> [!WARNING]
> **Error típico:** montar la réplica y no probar nunca la caída. Apaga el nodo principal en el laboratorio, cronometra y apunta los pasos. Ese papel vale más que cualquier esquema.

---

## 8. Autoevaluación

{{< quiz >}}
- q: "Separar ALUMNO en los alumnos de la central y los de la sede es una fragmentación…"
  options: ["Vertical", "Horizontal", "Mixta"]
  answer: 1
  explain: "Se parte por filas con una condición; se reconstruye con UNION ALL."
- q: "¿Qué objeto da transparencia de localización en Oracle?"
  options: ["Un sinónimo sobre tabla@enlace", "Un índice", "Un perfil"]
  answer: 0
  explain: "El usuario escribe el sinónimo sin saber en qué nodo está la tabla."
- q: "Cae la sede durante un COMMIT que afectaba a dos nodos. ¿Dónde lo ves?"
  options: ["DBA_2PC_PENDING", "USER_TABLES", "V$PARAMETER"]
  answer: 0
  explain: "Las transacciones distribuidas en duda se registran en DBA_2PC_PENDING."
- q: "En la cadena central → sede → archivo, se para la central. ¿Qué le pasa al archivo?"
  options: ["Pierde los datos", "Sigue leyendo su copia, que no recibe cambios nuevos", "Se convierte en maestro"]
  answer: 1
  explain: "Las réplicas de solo lectura conservan la última versión refrescada."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema6-disponibilidad/tema6-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [BBDD · UD01 · Bases de datos distribuidas](https://lorenalresusta.github.io/BBDD/ud01-introduccion/ud01-teoria/#10-bases-de-datos-distribuidas-y-fragmentación).
- [SAD · UD07 · Alta disponibilidad](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/ud07/ud07-teoria/).
- [BBDD en la nube · UD06 · Nube híbrida](https://lorenalresusta.github.io/BBDD-Nube/ud06-nube-hibrida/ud06-teoria/).

Documentación oficial y otras fuentes:

- [Oracle AI Database Administrator's Guide: bases de datos distribuidas](https://docs.oracle.com/en/database/oracle/oracle-database/26/admin/).
- [Oracle AI Database Data Warehousing Guide: vistas materializadas](https://docs.oracle.com/en/database/oracle/oracle-database/26/dwhsg/).
