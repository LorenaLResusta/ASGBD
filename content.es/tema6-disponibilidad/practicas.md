---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 6 · Prácticas

{{< ra "RA6:a,b,c,d,e,f,g" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [6.1 EduGest distribuido](#práctica-61--edugest-distribuido) | Guiada | ●●○ | RA6.a, b, c |
| [6.2 Integrar la base de datos de la sede](#práctica-62--integrar-la-base-de-datos-de-la-sede) | Autónoma · *ampliación* | ●●○ | RA6.d |
| [6.3 Réplicas del catálogo](#práctica-63--réplicas-del-catálogo) | Guiada | ●●● | RA6.e, f |
| [6.4 Simulacro de caída de nodos](#práctica-64--simulacro-de-caída-de-nodos) | Guiada | ●●○ | RA6.g |
| [Proyecto EduGest · Tema 6](#proyecto-edugest--tema-6) | Proyecto | ●●● | RA6.a–g |

> [!NOTE]
> Necesitas el [laboratorio de varios nodos](/guia/entorno#7-laboratorio-de-varios-nodos-tema-6). Si tu equipo no tiene memoria suficiente, trabajad por parejas o tríos: cada persona es un nodo.

---

## Práctica 6.1 · EduGest distribuido

{{< practica num="6.1" tipo="Guiada" duracion="1 sesión" nivel="2" ra="RA6: a, b, c" sgbd="2 × Oracle AI Database 26ai Free" entrega="p6.1-distribuida.sql + diseño.md" >}}

{{% steps %}}

1. **Diseño.** Decide qué tablas de EduGest van a cada nodo y con qué política (horizontal, vertical, replicada). Justifica la completitud, la reconstrucción y la disyunción.
2. Levanta `central` y `sede`. Carga EduGest completo en la central y, en la sede, solo las tablas de alumnado, matrícula y faltas (vacías).
3. Traslada a la sede el alumnado del grupo que elijas con una **transacción distribuida** (`INSERT … @sede` + `DELETE` + `COMMIT`).
4. Crea en la central el enlace `sede`, el sinónimo `alumno_sede` y la vista `v_alumno_global`. Comprueba que `SELECT COUNT(*) FROM v_alumno_global` da el total original (32).
5. Haz el plan de ejecución de una consulta sobre `v_alumno_global`: ¿qué operación indica que parte se ejecuta en remoto?

{{% /steps %}}

{{< conexiones "distribuidas" >}}

---

## Práctica 6.2 · Integrar la base de datos de la sede

{{< practica num="6.2" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA6: d" sgbd="2 × Oracle AI Database 26ai Free" entrega="p6.2-integracion.sql" >}}

La sede ya tenía una base de datos propia antes de unirse. Créala en un esquema `SEDE_ANTIGUA` del nodo `sede` con la tabla `ESTUDIANTES (codigo NUMBER, nombre_completo VARCHAR2(120) -- "Apellidos, Nombre", curso VARCHAR2(10), alta VARCHAR2(10) -- fecha 'DD-MM-YYYY')` y 10 filas.

1. Crea en la central el enlace `sede_antigua` y una vista que presente esos datos con el formato de `ALUMNO`, resolviendo claves, nombres y fechas.
2. Añádela a `v_alumno_global` y comprueba que no hay NIA repetidos.
3. Explica qué cambiaría si la base de datos antigua fuese PostgreSQL (*Database Gateway* / ODBC).

---

## Práctica 6.3 · Réplicas del catálogo

{{< practica num="6.3" tipo="Guiada" duracion="2 sesiones" nivel="3" ra="RA6: e, f" sgbd="3 × Oracle AI Database 26ai Free" entrega="p6.3-replicacion.sql + evidencias" >}}

{{% steps %}}

1. **Maestro.** En la central, crea los registros de vistas materializadas de `CICLO` y `MODULO` y el usuario `repl_catalogo`.
2. **Esclavos.** En `sede` y en `archivo`, crea el enlace a la central y las vistas materializadas `mv_ciclo` y `mv_modulo` con refresco incremental cada 5 minutos. Ya tienes un maestro con dos esclavos.
3. Añade un módulo nuevo en la central y comprueba **cuánto tarda** en aparecer en cada esclavo. Fuerza el refresco con `DBMS_MVIEW.REFRESH`.
4. Intenta modificar `mv_modulo` en un esclavo: ¿qué error da? ¿Por qué es una réplica de solo lectura?
5. **Cadena.** Borra las vistas materializadas de `archivo` y créalas de nuevo replicando **desde la sede** (central → sede → archivo). Dibuja el flujo y mide el retraso total de un cambio.

{{% /steps %}}

#### Comprobación

- [ ] `user_mviews` de cada nodo con `last_refresh_date` y `staleness`.
- [ ] Tabla de retrasos: central → sede, sede → archivo, central → archivo.

{{< conexiones "replicacion-ha" >}}

---

## Práctica 6.4 · Simulacro de caída de nodos

{{< practica num="6.4" tipo="Guiada" duracion="1 sesión" nivel="2" ra="RA6: g" sgbd="3 × Oracle AI Database 26ai Free" entrega="p6.4-simulacro.md" >}}

Rellena la tabla del §7 de la teoría **con lo que observes**, no con lo que esperas:

1. Para `sede` (`docker stop sede`) y desde la central consulta `v_alumno_global`, haz un `COMMIT` distribuido y anota los errores. ¿Puede secretaría de la central seguir trabajando?
2. Con `sede` parada, cambia un módulo en la central. ¿Qué ve `archivo`?
3. Para la central en mitad de una transacción distribuida iniciada desde la sede (pista: haz el `INSERT @central`, para el contenedor y luego `COMMIT`). Consulta `dba_2pc_pending` y resuélvela.
4. Arranca todos los nodos y comprueba que las réplicas se ponen al día solas.

#### Comprobación

- [ ] Para cada caída: qué funciona, qué falla (error exacto) y cómo se recupera.

---

## Proyecto EduGest · Tema 6

{{< practica num="P6" tipo="Proyecto" duracion="Trabajo personal" nivel="3" ra="RA6: a, b, c, d, e, f, g" sgbd="Oracle AI Database 26ai Free" entrega="edugest/60_distribucion.sql + manual (cap. 6)" >}}

Último capítulo del manual del DBA: arquitectura de la sede nueva, fragmentación elegida, réplicas, procedimiento ante la caída de un nodo y comparación con la solución que usarías en producción (Data Guard o GoldenGate) y su coste.
