---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 4 · Prácticas

{{< ra "RA4:a,b,c,d,e,f,g,h" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [4.1 Copia nocturna de EduGest](#práctica-41--copia-nocturna-de-edugest) | Guiada | ●●○ | RA4.a, b, c, d |
| [4.2 Informe diario y auditoría de DDL](#práctica-42--informe-diario-y-auditoría-de-ddl) | Guiada | ●●○ | RA4.e, f, g |
| [4.3 Tareas programadas](#práctica-43--tareas-programadas) | Autónoma | ●●○ | RA4.d |
| [4.4 Procesos que no rompen nada](#práctica-44--procesos-que-no-rompen-nada) | Autónoma · *ampliación* | ●●● | RA4.g, h |
| [Proyecto EduGest · Tema 4](#proyecto-edugest--tema-4) | Proyecto | ●●○ | RA4.a–h |

---

## Práctica 4.1 · Copia nocturna de EduGest

{{< practica num="4.1" tipo="Guiada" duracion="2 sesiones" nivel="2" ra="RA4: a, b, c, d" sgbd="Oracle AI Database 26ai Free · bash · cron" entrega="p4.1-copia.md + copia_edugest.sh" >}}

{{% steps %}}

1. Lista las tareas que hiciste a mano en GBD ([tema 6](https://lorenalresusta.github.io/GBD/tema6-aseguramiento/teoria/)) y clasifícalas: diaria, semanal, por evento. ¿Cuáles automatizarías y por qué?
2. Copia {{< recurso "scripts/copia_edugest.sh" >}} al servidor: `docker cp copia_edugest.sh oracle26ai:/opt/oracle/scripts/`.
3. Crea `~/.edugest_backup` con la clave de `dba_edugest` y `chmod 600`. Concede a `dba_edugest` lo necesario para Data Pump (`DATAPUMP_EXP_FULL_DATABASE` o permisos sobre el directorio).
4. Ejecútalo a mano y comprueba el `.dmp` y el `.log`.
5. Prográmalo: en la VM con `crontab`; en el contenedor, desde el cron del anfitrión con `docker exec`. Pon la hora a dentro de 2 minutos para probarlo.
6. **Restaura** la copia en un esquema `EDUGEST_PRUEBA` (`remap_schema`) y cuenta las matrículas.

{{% /steps %}}

#### Errores habituales

- `ORA-39087: directory name is invalid`: el objeto `DIRECTORY` no existe en la PDB o el usuario no tiene permiso.
- cron no encuentra `expdp`: cron no carga tu perfil; por eso el guion fija `ORACLE_HOME` y `PATH`.

{{< conexiones "copias" >}}

---

## Práctica 4.2 · Informe diario y auditoría de DDL

{{< practica num="4.2" tipo="Guiada" duracion="1 sesión" nivel="2" ra="RA4: e, f, g" sgbd="Oracle AI Database 26ai Free" entrega="p4.2-disparadores.sql + evidencias" >}}

1. Ejecuta {{< recurso "sql/asgbd_20_automatizacion.sql" >}} (tras el script del [tema 3](/tema3-control-acceso/teoria)).
2. Como `EDUGEST`, crea y borra una tabla de prueba y añade un comentario a `ALUMNO`. Consulta `dba_edugest.reg_ddl`.
3. Conéctate como `sec_ana` y `app_edugest`. ¿Quién aparece en `reg_conexion` y por qué?
4. Haz una tabla con **todos** los eventos que pueden activar un disparador en Oracle y un uso administrativo para cada uno.
5. Añade un disparador `AFTER SERVERERROR ON DATABASE` que registre los errores `ORA-01017` (contraseña incorrecta).

{{< conexiones "disparadores" >}}

---

## Práctica 4.3 · Tareas programadas

{{< practica num="4.3" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA4: d" sgbd="Oracle AI Database 26ai Free" entrega="p4.3-jobs.sql" >}}

1. Comprueba con `DBMS_SCHEDULER.EVALUATE_CALENDAR_STRING` las cinco próximas ejecuciones de `JOB_INFORME_DIARIO`.
2. Lanza el job con `RUN_JOB` y revisa `dba_scheduler_job_run_details`.
3. Crea un job que cada lunes a las 06:00 **recompile** los objetos inválidos de EduGest (`DBMS_UTILITY.COMPILE_SCHEMA`) y otro que el 1 de septiembre bloquee las cuentas de profesorado que no han entrado en 90 días.
4. Provoca un fallo en un job (por ejemplo, quitando un privilegio) y localiza el error en el historial.

{{< conexiones "tareas-programadas" >}}

---

## Práctica 4.4 · Procesos que no rompen nada

{{< practica num="4.4" tipo="Autónoma" duracion="1 sesión" nivel="3" ra="RA4: g, h" sgbd="Oracle AI Database 26ai Free" entrega="p4.4-promocion.sql" >}}

Escribe el procedimiento `pr_cerrar_curso(p_curso)` que, al final de curso, pasa las faltas de ese curso académico a una tabla histórica y las borra de `falta_asistencia`. Requisitos:

- Todo o nada: si falla la copia, no se borra nada.
- Idempotente: ejecutarlo dos veces no duplica el histórico.
- Por lotes, con un registro de cuántas filas mueve cada lote.
- Se niega a cerrar el curso actual.

Demuestra cada requisito con una prueba.

{{< conexiones "transacciones" >}}

---

## Proyecto EduGest · Tema 4

{{< practica num="P4" tipo="Proyecto" duracion="Trabajo personal" nivel="2" ra="RA4: a, b, c, d, e, f, g, h" sgbd="Oracle AI Database 26ai Free" entrega="edugest/20_automatizacion.sql + scripts/ + manual (cap. 4)" >}}

Añade al manual el **calendario de tareas automáticas** (qué, cuándo, cómo se comprueba que ha ido bien y qué hacer si falla) y versiona en Git todos los guiones.
