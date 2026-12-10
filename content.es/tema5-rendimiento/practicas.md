---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 5 · Prácticas

{{< ra "RA5:a,b,c,d,e,f,g,h" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [5.1 Panel de monitorización](#práctica-51--panel-de-monitorización) | Guiada | ●○○ | RA5.a |
| [5.2 La semana de evaluación](#práctica-52--la-semana-de-evaluación) | Guiada | ●●○ | RA5.b, c, d, f |
| [5.3 Memoria y alertas](#práctica-53--memoria-y-alertas) | Autónoma | ●●○ | RA5.e, g |
| [5.4 Ajustes del sistema operativo](#práctica-54--ajustes-del-sistema-operativo) | Autónoma · *ampliación* | ●●○ | RA5.h |
| [Proyecto EduGest · Tema 5](#proyecto-edugest--tema-5) | Proyecto | ●●● | RA5.a–h |

---

## Práctica 5.1 · Panel de monitorización

{{< practica num="5.1" tipo="Guiada" duracion="1 sesión" nivel="1" ra="RA5: a" sgbd="Oracle AI Database 26ai Free · SQL Developer" entrega="p5.1-panel.sql + capturas" >}}

1. Reúne en `panel.sql` las consultas del §2 de la teoría (sesiones, esperas, top SQL, bloqueos) con formato de SQLcl.
2. Abre dos sesiones de `EDUGEST`: en una, `UPDATE` sin `COMMIT` de una matrícula; en la otra, el mismo `UPDATE`. Encuentra el bloqueo con tu panel y con el panel *DBA* de SQL Developer, y resuélvelo (`ALTER SYSTEM KILL SESSION 'sid,serial#'`).
3. Compara: ¿qué ve cada herramienta? ¿Qué ves con `docker stats` mientras tanto?

{{< conexiones "monitorizacion" >}}

---

## Práctica 5.2 · La semana de evaluación

{{< practica num="5.2" tipo="Guiada" duracion="2 sesiones" nivel="2" ra="RA5: b, c, d, f" sgbd="Oracle AI Database 26ai Free" entrega="p5.2-rendimiento.md + p5.2.sql" >}}

#### Contexto

EduGest tiene 143 matrículas: todo es rápido. Para ver diferencias hay que **simular un centro grande**.

{{% steps %}}

1. Genera 200 000 matrículas y 1 000 000 de faltas de prueba en tablas copia (`matricula_big`, `falta_big`) con `INSERT … SELECT … CONNECT BY LEVEL`.
2. **Línea base:** con `SET TIMING ON` y `AUTOTRACE`, mide tres consultas de evaluación: notas de un módulo y curso, faltas de un alumno entre dos fechas, y búsqueda por apellidos sin distinguir mayúsculas.
3. Lee sus planes con `DBMS_XPLAN.DISPLAY_CURSOR`. ¿Dónde hay `TABLE ACCESS FULL`?
4. Crea los índices que propongas (uno compuesto, uno basado en función). Vuelve a medir: tabla antes/después con tiempo y `consistent gets`.
5. Mide el coste de los índices: tiempo de insertar 10 000 filas con y sin ellos.
6. Crea una vista materializada indexada para el informe de notas medias por módulo y comprueba con el plan que el optimizador la usa (`MAT_VIEW REWRITE ACCESS`).
7. Desactualiza las estadísticas (carga masiva sin recopilar), observa `E-Rows` frente a `A-Rows`, recopila y repite.

{{% /steps %}}

#### Comprobación

- [ ] Tabla con las tres consultas: plan, tiempo y lecturas antes y después.
- [ ] Justificación de cada índice creado **y de alguno que decidiste no crear**.

{{< conexiones "indices-optimizacion" >}}

---

## Práctica 5.3 · Memoria y alertas

{{< practica num="5.3" tipo="Autónoma" duracion="2 sesiones" nivel="2" ra="RA5: e, g" sgbd="Oracle AI Database 26ai Free" entrega="p5.3-memoria-alertas.sql" >}}

1. Documenta el reparto de memoria actual (SGA por componentes y PGA). Consulta `v$db_cache_advice` y `v$pga_target_advice` tras la práctica 5.2 y propón un reparto dentro del límite de Free.
2. Aplica **un** cambio con `SCOPE = SPFILE`, reinicia y vuelve a medir una consulta de la práctica 5.2.
3. Define umbrales de alerta para el tablespace donde está EduGest. Llénalo (tabla de relleno) hasta superar el aviso y localiza la alerta en `dba_outstanding_alerts` y en el alert log.
4. Programa un job que cada 5 minutos registre en una tabla las sesiones bloqueadas más de 60 segundos.

---

## Práctica 5.4 · Ajustes del sistema operativo

{{< practica num="5.4" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA5: h" sgbd="Oracle Linux 8 (VM de la práctica 1.3) o contenedor" entrega="p5.4-so.md" >}}

1. En la VM, revisa `vm.swappiness`, los límites del usuario `oracle` y `/dev/shm`. Explica qué valores puso el paquete *preinstall*.
2. Reduce la memoria de la VM (o del contenedor con `--memory`) hasta que el sistema intercambie; demuéstralo con `vmstat` y mide el efecto en una consulta.
3. Restablece y aplica `vm.swappiness = 10` de forma persistente (`/etc/sysctl.d/`). Documenta qué otros ajustes aplicarías en un servidor de producción con 64 GB y por qué (HugePages).

{{< conexiones "recursos-sistema" >}}

---

## Proyecto EduGest · Tema 5

{{< practica num="P5" tipo="Proyecto" duracion="Trabajo personal" nivel="3" ra="RA5: a, b, c, d, e, f, g, h" sgbd="Oracle AI Database 26ai Free" entrega="edugest/docs/informe-rendimiento.md" >}}

Informe de rendimiento de EduGest con el volumen simulado: línea base, diagnóstico, cambios aplicados uno a uno, resultado de cada uno y alertas que dejas programadas.
