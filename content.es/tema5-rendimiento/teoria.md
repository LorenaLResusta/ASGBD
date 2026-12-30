---
title: "Teoría"
weight: 10
bookToc: true
---

# Tema 5 · Monitorización y optimización

## Resumen del tema

{{< ra "RA5:a,b,c,d,e,f,g,h" >}}

### Objetivos de aprendizaje

- Identificar las herramientas de monitorización de Oracle (RA5.a).
- Valorar ventajas e inconvenientes de los índices y crearlos en tablas y vistas (RA5.b, RA5.c).
- Optimizar la estructura de la base de datos y los recursos del gestor (RA5.d, RA5.e).
- Obtener y leer información sobre el rendimiento de las consultas (RA5.f).
- Programar alertas de rendimiento (RA5.g).
- Ajustar el sistema operativo para mejorar el rendimiento del gestor (RA5.h).

### Temporalización

{{< sesiones unidad="T5" horas="7" >}}
items:
  - {h: 1, tipo: T, t: "Online · Método de trabajo y herramientas de monitorización", ref: "§1 y §2"}
  - {h: 1, tipo: P, t: "Presencial · Panel de monitorización", ref: "Práctica 5.1"}
  - {h: 1, tipo: T, t: "Online · Índices, vistas materializadas y planes de ejecución", ref: "§3 a §5"}
  - {h: 2, tipo: P, t: "Presencial · La semana de evaluación", ref: "Práctica 5.2"}
  - {h: 1, tipo: T, t: "Online · Estructura, memoria, alertas y sistema operativo", ref: "§6 a §10"}
  - {h: 1, tipo: P, t: "Presencial · Memoria y alertas", ref: "Práctica 5.3"}
autonomo:
  - "Proyecto EduGest · informe de rendimiento"
  - "Práctica 5.4 (ajustes del sistema operativo): ampliación opcional"
{{< /sesiones >}}

---

## 1. Método: medir, cambiar una cosa, volver a medir

```mermaid
flowchart LR
    A[Síntoma<br/>'va lento'] --> B[Medir<br/>línea base]
    B --> C[Localizar el cuello de botella<br/>CPU · E/S · memoria · bloqueos · SQL]
    C --> D[Un cambio]
    D --> E[Medir otra vez]
    E -- mejora --> F[Documentar]
    E -- no mejora --> G[Deshacer] --> C
```

> [!WARNING]
> Cambiar varios parámetros a la vez impide saber cuál ha ayudado (o cuál ha empeorado las cosas). **Un cambio cada vez**, y anotado.

---

## 2. Herramientas de monitorización

| Herramienta | Qué ofrece | Ejemplo |
|---|---|---|
| **Vistas dinámicas `V$`** | Estado en tiempo real de la instancia | `V$SESSION`, `V$SQL`, `V$SYSSTAT`, `V$SGASTAT`, `V$SYSTEM_EVENT` |
| **Diccionario `DBA_`** | Estructura y estadísticas de los objetos | `DBA_TABLES`, `DBA_INDEXES`, `DBA_TAB_STATISTICS` |
| **SQL Developer · panel DBA** | Sesiones, bloqueos, almacenamiento, parámetros con gráficos | Ver → DBA → *Supervisión* |
| **`DBMS_XPLAN`, `AUTOTRACE`** | Plan de ejecución y estadísticas de una sentencia | §5 |
| **Alertas del servidor** | Umbrales y avisos automáticos | `DBMS_SERVER_ALERT`, `DBA_OUTSTANDING_ALERTS` |
| **AWR / ASH / ADDM** | Histórico de rendimiento y diagnóstico automático | Requieren el *Diagnostics Pack* en las ediciones de pago: consulta la licencia antes de usarlos fuera del aula |
| **Sistema operativo** | CPU, memoria, disco | `top`, `vmstat 2`, `iostat -x 2`, `docker stats` |

```sql
-- ¿Quién está conectado y qué hace?
SELECT sid, serial#, username, status, event, sql_id, last_call_et
FROM   v$session WHERE type = 'USER';

-- ¿En qué espera la instancia? (excluye las esperas ociosas)
SELECT event, total_waits, ROUND(time_waited_micro/1e6) segundos
FROM   v$system_event WHERE wait_class <> 'Idle'
ORDER  BY time_waited_micro DESC FETCH FIRST 10 ROWS ONLY;

-- Las 10 sentencias que más tiempo consumen
SELECT sql_id, executions, ROUND(elapsed_time/1e6, 2) seg, buffer_gets, SUBSTR(sql_text, 1, 60) texto
FROM   v$sql ORDER BY elapsed_time DESC FETCH FIRST 10 ROWS ONLY;

-- Bloqueos: quién bloquea a quién
SELECT sid, blocking_session, event, seconds_in_wait FROM v$session WHERE blocking_session IS NOT NULL;
```

{{< conexiones "monitorizacion" >}}

---

## 3. Índices: ventajas e inconvenientes

{{< coste-busqueda >}}

{{< ilustra id="indice-arbol" alt="Árbol B+ con números. Para buscar el 57: en la raíz, 57 es mayor o igual que 50, se va a la derecha; en el nodo 70, 57 es menor, se va a la izquierda; en la hoja está el 57, que apunta a su fila. Tres pasos en lugar de recorrer toda la tabla." pie="Buscamos el 57: tres saltos, aunque la tabla tenga miles de filas." >}}

| Ventajas | Inconvenientes |
|---|---|
| Búsquedas selectivas mucho más rápidas | Ocupan espacio |
| Evitan ordenaciones (`ORDER BY`, `GROUP BY`) | Hacen más lentos `INSERT`, `UPDATE` y `DELETE` |
| Aceleran las combinaciones por clave ajena | Si la consulta devuelve muchas filas, un recorrido completo es mejor |
| Garantizan unicidad (`UNIQUE`) | Demasiados índices confunden al optimizador y complican el mantenimiento |

| Tipo de índice | Cuándo |
|---|---|
| B-tree (por defecto) | Columnas selectivas: `nia`, `dni`, claves ajenas |
| Compuesto | Filtros por varias columnas a la vez: `(curso_academico, id_modulo)` |
| Basado en función | Búsquedas con función: `UPPER(apellidos)` |
| Bitmap | Pocos valores distintos y pocas modificaciones (informes): `justificada` |
| Invisible | Probar el efecto de un índice sin que lo use todo el mundo |

```sql
CREATE INDEX ix_matricula_curso_modulo ON edugest.matricula (curso_academico, id_modulo);
CREATE INDEX ix_alumno_apellidos_up    ON edugest.alumno (UPPER(apellidos));
CREATE INDEX ix_falta_fecha            ON edugest.falta_asistencia (fecha) INVISIBLE;
ALTER SESSION SET optimizer_use_invisible_indexes = TRUE;   -- probarlo solo en mi sesión

-- ¿Se usa de verdad un índice?
ALTER INDEX edugest.ix_matricula_curso_modulo MONITORING USAGE;
SELECT name, total_access_count, last_used FROM dba_index_usage WHERE owner = 'EDUGEST';
```

---

## 4. Índices en vistas: vistas materializadas

Una vista normal no guarda datos y **no se puede indexar**. Cuando un informe sobre una vista es lento, Oracle ofrece la **vista materializada**: guarda el resultado, se refresca y **sí admite índices**. Es el equivalente de las *indexed views* de SQL Server.

{{< ilustra id="t5-vista-materializada" alt="La vista normal ejecuta la consulta sobre las tablas cada vez que se usa. La vista materializada guarda el resultado y lo lee directamente, pero hay que refrescarlo." pie="La normal siempre está al día y calcula cada vez; la materializada es rápida, pero envejece." >}}

```sql
-- Registro de cambios para poder refrescar de forma incremental (FAST)
CREATE MATERIALIZED VIEW LOG ON edugest.matricula
    WITH ROWID, SEQUENCE (id_modulo, curso_academico, nota_final) INCLUDING NEW VALUES;

CREATE MATERIALIZED VIEW edugest.mv_notas_modulo
    REFRESH FAST ON COMMIT
    ENABLE QUERY REWRITE AS
    SELECT id_modulo, curso_academico,
           COUNT(*) n, COUNT(nota_final) n_nota, SUM(nota_final) suma
    FROM   edugest.matricula
    GROUP  BY id_modulo, curso_academico;

CREATE INDEX edugest.ix_mv_notas_curso ON edugest.mv_notas_modulo (curso_academico);
```

Con `ENABLE QUERY REWRITE`, el optimizador puede usar la vista materializada **aunque la consulta pregunte a la tabla**.

{{< conexiones "vistas-sinonimos" >}}

---

## 5. Rendimiento de las consultas

```sql
EXPLAIN PLAN FOR
SELECT a.apellidos, a.nombre, m.nota_final
FROM   edugest.alumno a JOIN edugest.matricula m ON m.id_alumno = a.id_alumno
WHERE  m.curso_academico = '2025-26' AND m.id_modulo = 3;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- El plan REAL de la última ejecución, con filas estimadas y reales
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM edugest.matricula WHERE nota_final < 5;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(FORMAT => 'ALLSTATS LAST'));
```

```text
-- En SQLcl / SQL*Plus
SET AUTOTRACE TRACEONLY EXPLAIN STATISTICS
```

| Qué mirar en el plan | Señal de alarma |
|---|---|
| `TABLE ACCESS FULL` sobre una tabla grande con filtro selectivo | Falta un índice o no se puede usar (función, conversión de tipos) |
| `E-Rows` muy distinto de `A-Rows` | Estadísticas desactualizadas |
| `Cost` | Solo sirve para comparar planes de **la misma** sentencia |
| `consistent gets` en AUTOTRACE | Bloques leídos: la medida más fiable del trabajo de una consulta |

{{< conexiones "indices-optimizacion" >}}

> [!TIP]
> **Compara lo que el optimizador creía con lo que pasó.** Si `E-Rows` y `A-Rows` se parecen, el plan es razonable. Si difieren mil veces, empieza por las estadísticas.

---

## 6. Optimizar la estructura de la base de datos

| Técnica | Ejemplo |
|---|---|
| **Estadísticas al día** | `EXEC DBMS_STATS.GATHER_SCHEMA_STATS('EDUGEST');` (Oracle lo hace cada noche con su tarea automática) |
| Tipos de datos adecuados | No guardar fechas en `VARCHAR2` (impide usar índices y obliga a convertir) |
| Índices en claves ajenas | Ya están en el [script de GBD](https://lorenalresusta.github.io/GBD/tema3-diseno-fisico/practicas/#práctica-36--índices-y-secuencias-en-edugest): evitan [bloqueos](https://lorenalresusta.github.io/GBD/tema5-modificacion/dml-teoria/#8-concurrencia-y-bloqueos) al borrar en la tabla padre |
| Particionado | `falta_asistencia` particionada por curso académico: las consultas de un curso leen solo su partición |
| Recuperar espacio | `ALTER TABLE … ENABLE ROW MOVEMENT; ALTER TABLE … SHRINK SPACE;` tras purgas masivas |
| Desnormalización controlada | Resúmenes con vistas materializadas en lugar de recalcular |
| Tablas organizadas por índice | Tablas pequeñas consultadas por clave ([tema 2](/tema2-configuracion/teoria#3-motor-de-base-de-datos-y-organización-del-almacenamiento)) |

{{< ilustra id="t5-particiones" alt="Una tabla grande partida por curso académico en tres particiones. Una consulta sobre 2025 lee solo esa partición y se salta las otras dos." pie="La consulta de un curso no toca las particiones de los demás." >}}

```sql
SELECT table_name, num_rows, last_analyzed, stale_stats
FROM   dba_tab_statistics WHERE owner = 'EDUGEST';
```

{{< conexiones "diseno-desnormalizacion" >}}

---

## 7. Optimizar los recursos del gestor

En Free la memoria total está limitada a 2 GB; el trabajo es **repartirla bien**.

```sql
SHOW PARAMETER sga_target
SHOW PARAMETER pga_aggregate_target
SELECT component, ROUND(current_size/1024/1024) mb FROM v$sga_dynamic_components WHERE current_size > 0;

-- ¿Qué pasaría con más o menos buffer cache?
SELECT size_for_estimate mb, estd_physical_read_factor FROM v$db_cache_advice WHERE name = 'DEFAULT';
SELECT pga_target_for_estimate/1024/1024 mb, estd_pga_cache_hit_percentage FROM v$pga_target_advice;
```

| Recurso | Parámetro / técnica |
|---|---|
| Memoria compartida | `SGA_TARGET` (gestión automática de sus componentes) |
| Memoria de ordenación | `PGA_AGGREGATE_TARGET` |
| Sentencias repetidas | Variables de enlace en las aplicaciones (evitan analizar cada vez: `V$SQL.executions`) |
| Conexiones | `PROCESSES` ([tema 2](/tema2-configuracion/teoria#7-parámetros-relativos-a-las-conexiones)) y [perfiles](/tema3-control-acceso/teoria#7-perfiles); *pool* de conexiones en la aplicación |
| Prioridades | *Resource Manager*: limitar la CPU de los informes de dirección frente a secretaría |

{{< conexiones "arquitectura-sgbd" >}}

---

## 8. Alertas de rendimiento

```sql
-- Aviso al 80 % y crítico al 95 % de ocupación del tablespace USERS
BEGIN
    DBMS_SERVER_ALERT.SET_THRESHOLD(
        metrics_id              => DBMS_SERVER_ALERT.TABLESPACE_PCT_FULL,
        warning_operator        => DBMS_SERVER_ALERT.OPERATOR_GE, warning_value  => '80',
        critical_operator       => DBMS_SERVER_ALERT.OPERATOR_GE, critical_value => '95',
        observation_period      => 1, consecutive_occurrences => 1,
        instance_name           => NULL,
        object_type             => DBMS_SERVER_ALERT.OBJECT_TYPE_TABLESPACE,
        object_name             => 'USERS');
END;
/
SELECT object_name, reason, suggested_action FROM dba_outstanding_alerts;
SELECT * FROM dba_thresholds WHERE object_name = 'USERS';
```

Las alertas que Oracle no trae se **programan**: el [informe diario del tema 4](/tema4-automatizacion/practicas#práctica-42--informe-diario-y-auditoría-de-ddl) o un [job](/tema4-automatizacion/teoria#6-tareas-programadas-con-dbms_scheduler) cada 5 minutos que revise `V$SESSION` y registre las sesiones bloqueadas más de 60 segundos.

---

## 9. El sistema operativo

| Ajuste | Por qué | Dónde |
|---|---|---|
| Memoria del contenedor / VM suficiente | Si el SO intercambia (*swap*), Oracle se arrastra | `docker run --memory`, configuración de la VM |
| `/dev/shm` (o `shm_size`) adecuado | La SGA usa memoria compartida | `--shm-size=1g` |
| `vm.swappiness` bajo | Que el núcleo no saque a disco la memoria de Oracle | `sysctl -w vm.swappiness=10` |
| *HugePages* | Páginas de 2 MB para la SGA: menos sobrecarga | `vm.nr_hugepages` (en servidores grandes; incompatible con `MEMORY_TARGET`) |
| Límites del usuario `oracle` | Ficheros abiertos y procesos | `/etc/security/limits.d/` (lo hace el paquete *preinstall*) |
| Sistema de ficheros y disco | `noatime`, discos SSD, separar datos y redo | `/etc/fstab` |
| CPU | Free usa como máximo 2 núcleos | `docker run --cpus=2` |

```bash
vmstat 2 5        # columnas si/so distintas de 0 = el sistema está intercambiando
iostat -x 2 3     # %util cercano a 100 = disco saturado
docker stats oracle26ai
```

{{< conexiones "recursos-sistema" >}}

---

## 10. Autoevaluación

{{< quiz >}}
- q: "Una consulta de secretaría tarda 20 s. ¿Qué haces primero?"
  options: ["Subir SGA_TARGET", "Obtener su plan de ejecución y sus lecturas", "Crear índices en todas las columnas"]
  answer: 1
  explain: "Primero se mide y se localiza la causa."
- q: "¿Por qué no conviene indexar la columna justificada (S/N) con un B-tree?"
  options: ["Porque solo tiene dos valores: el índice apenas filtra", "Porque es CHAR", "Porque no tiene restricción"]
  answer: 0
  explain: "Un índice es útil cuando la condición es selectiva."
- q: "En DISPLAY_CURSOR ves E-Rows = 1 y A-Rows = 40 000. ¿Qué sospechas?"
  options: ["Índice corrupto", "Estadísticas desactualizadas", "Falta memoria"]
  answer: 1
  explain: "El optimizador estimó con datos viejos; recopila estadísticas."
- q: "¿Cómo se 'indexa una vista' en Oracle?"
  options: ["CREATE INDEX sobre la vista", "Con una vista materializada, que sí admite índices", "No se puede de ninguna forma"]
  answer: 1
  explain: "La vista materializada almacena el resultado y se puede indexar."
{{< /quiz >}}

> [!TIP]
> **Ponte a prueba.** ¿Has terminado el tema? Intenta ganar la medalla en el [juego](/tema5-rendimiento/tema5-juego/): quiz, parejas y caza de errores.

## Referencias

Apuntes de otros módulos relacionados con este tema (más en el [mapa de conceptos](/guia/conceptos)):

- [BBDD · UD06 · Optimización de consultas](https://lorenalresusta.github.io/BBDD/ud06-consultas/ud06-teoria-avanzada/#10-optimización-de-consultas-y-plan-de-ejecución).
- [Mantenimiento de contenedores · UD01 · Monitorización y alarmas](https://lorenalresusta.github.io/Mantenimiento-Contenedores/ud01-monitorizacion-alarmas/ud01-teoria/).
- [BBDD en la nube · UD04 · Bases de datos administradas](https://lorenalresusta.github.io/BBDD-Nube/ud04-bases-datos/ud04-teoria/).

Documentación oficial y otras fuentes:

- [Oracle AI Database Performance Tuning Guide](https://docs.oracle.com/en/database/oracle/oracle-database/26/tgdba/).
- [Oracle AI Database SQL Tuning Guide](https://docs.oracle.com/en/database/oracle/oracle-database/26/tgsql/).
- [GBD · Tema 4 · Consultas](https://lorenalresusta.github.io/GBD/tema4-consultas/) (plan de ejecución, introducción).
