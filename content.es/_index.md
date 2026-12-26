---
title: "ASGBD"
bookToc: true
---

# Administración de Sistemas Gestores de Bases de Datos · Módulo 0377

Apuntes del módulo profesional **0377. Administración de sistemas gestores de bases de datos**, de **segundo curso** del ciclo formativo de grado superior **Administración de Sistemas Informáticos en Red (ASIR)**. Curso **2026/27**.

| Característica | Valor |
|---|---|
| **Referencia curricular** | Real Decreto 1629/2009, de 30 de octubre (título de ASIR y enseñanzas mínimas) |
| **Duración** | 2 horas semanales: 1 presencial y 1 online (49 sesiones en el curso) |
| **Resultados de aprendizaje** | 6 (RA1 a RA6) con 49 criterios de evaluación |
| **SGBD** | Oracle AI Database 26ai Free (23.26) |
| **Proyecto común** | [EduGest: gestión de un centro educativo](/guia/proyecto-edugest), el mismo de GBD |

> [!NOTE]
> **Este módulo continúa [Gestión de Bases de Datos](https://lorenalresusta.github.io/GBD/) (GBD, 1º ASIR).** En GBD diseñaste, creaste y consultaste la base de datos EduGest; en ASGBD te pones en el papel del **administrador (DBA)**: instalas el gestor, lo configuras, decides quién accede a qué, automatizas tareas, vigilas el rendimiento y lo haces disponible en varios nodos. Los ejemplos de PL/SQL y de control de acceso amplían los de los apuntes de [Bases de Datos](https://lorenalresusta.github.io/BBDD/) (DAM/DAW).

## Temas

<div class="bd-cards">
  <div class="bd-card"><span class="bd-card-ra">RA1</span><h3>Tema 1 · Instalación del sistema gestor</h3><p>Elementos de un SGBD, comparativa de gestores, requisitos, instalación de Oracle Free en contenedor y en Linux, registros y verificación.</p><div class="bd-card-links"><a href="tema1-instalacion/">Ver el tema</a> · <a href="tema1-instalacion/tema1-juego/">Juego</a></div></div>
  <div class="bd-card"><span class="bd-card-ra">RA2</span><h3>Tema 2 · Configuración del sistema gestor</h3><p>Arranque y parada, CDB y PDB, cuentas de administración, listener y clientes, parámetros por defecto y de conexión.</p><div class="bd-card-links"><a href="tema2-configuracion/">Ver el tema</a> · <a href="tema2-configuracion/tema2-juego/">Juego</a></div></div>
  <div class="bd-card"><span class="bd-card-ra">RA3</span><h3>Tema 3 · Control de acceso</h3><p>Vistas por perfil de usuario, sinónimos, usuarios, privilegios, roles, perfiles y auditoría sobre EduGest.</p><div class="bd-card-links"><a href="tema3-control-acceso/">Ver el tema</a> · <a href="tema3-control-acceso/tema3-juego/">Juego</a></div></div>
  <div class="bd-card"><span class="bd-card-ra">RA4</span><h3>Tema 4 · Automatización de tareas</h3><p>Guiones SQL y de shell, PL/SQL de administración, disparadores de sistema y DBMS_SCHEDULER.</p><div class="bd-card-links"><a href="tema4-automatizacion/">Ver el tema</a> · <a href="tema4-automatizacion/tema4-juego/">Juego</a></div></div>
  <div class="bd-card"><span class="bd-card-ra">RA5</span><h3>Tema 5 · Monitorización y optimización</h3><p>Vistas dinámicas, índices, vistas materializadas, estadísticas, planes de ejecución, memoria, alertas y sistema operativo.</p><div class="bd-card-links"><a href="tema5-rendimiento/">Ver el tema</a> · <a href="tema5-rendimiento/tema5-juego/">Juego</a></div></div>
  <div class="bd-card"><span class="bd-card-ra">RA6</span><h3>Tema 6 · Distribución y replicación</h3><p>Enlaces de base de datos, fragmentación, vistas materializadas replicadas, replicación en cadena y caída de nodos.</p><div class="bd-card-links"><a href="tema6-disponibilidad/">Ver el tema</a> · <a href="tema6-disponibilidad/tema6-juego/">Juego</a></div></div>
</div>

## Tu progreso

Cada tema tiene un **juego** con tres retos: quiz, parejas y caza de errores. Complétalos para ganar su medalla y subir de nivel. Las marcas se guardan solo en este navegador.

{{< progreso >}}

## El trabajo de un administrador de bases de datos

```mermaid
flowchart LR
    A[Instalar<br/>Tema 1] --> B[Configurar<br/>Tema 2]
    B --> C[Controlar el acceso<br/>Tema 3]
    C --> D[Automatizar<br/>Tema 4]
    D --> E[Monitorizar y optimizar<br/>Tema 5]
    E --> F[Distribuir y replicar<br/>Tema 6]
    G[(EduGest<br/>de GBD)] -.-> C
```

## Guía didáctica del curso 2026/27

El módulo se organiza en **6 temas, uno por cada resultado de aprendizaje (RA)**: el tema 1 desarrolla el RA1, el tema 2 el RA2, y así hasta el tema 6 y el RA6.

| Tema | RA | Resultado de aprendizaje (resumen) | Horas | Del | Al |
|---|---|---|:-:|---|---|
| [Tema 1](/tema1-instalacion) · Instalación del sistema gestor | **RA1** | Implanta sistemas gestores de bases de datos | 9 | 10/09/2026 | 08/10/2026 |
| [Tema 2](/tema2-configuracion) · Configuración del sistema gestor | **RA2** | Configura el sistema gestor según los requisitos de explotación | 7 | 13/10/2026 | 03/11/2026 |
| [Tema 3](/tema3-control-acceso) · Control de acceso | **RA3** | Vistas, sinónimos, usuarios, privilegios, roles y seguridad | 7 | 05/11/2026 | 26/11/2026 |
| | | *Prueba y revisión de la 1ª evaluación* | 2 | 01/12/2026 | 03/12/2026 |
| [Tema 4](/tema4-automatizacion) · Automatización de tareas | **RA4** | Guiones, disparadores y tareas programadas | 8 | 10/12/2026 | 21/01/2027 |
| [Tema 5](/tema5-rendimiento) · Monitorización y optimización | **RA5** | Monitorización, índices, planes de ejecución y alertas | 7 | 26/01/2027 | 16/02/2027 |
| [Tema 6](/tema6-disponibilidad) · Distribución y replicación | **RA6** | Bases de datos distribuidas, fragmentación y replicación | 7 | 18/02/2027 | 11/03/2027 |
| | | *Prueba y revisión de la 2ª evaluación y final* | 2 | 16/03/2027 | 18/03/2027 |
| | | **Total** | **49** | | |

{{< calendario >}}

> [!CAUTION]
> **Fechas orientativas.** El calendario es **un ejemplo**: supone una sesión presencial (martes) y una online (jueves) hasta el final del segundo trimestre, con el calendario escolar provisional 2026/27 de la Comunitat Valenciana. Lo que vale es el **reparto de horas por tema**; los días concretos dependen del horario de cada grupo. Para adaptarlo, cambia `DIAS_CLASE` (y el reparto) en `tools/gen_planificacion.py` y ejecútalo: se regenera `data/planificacion.json`, el calendario se actualiza solo y la compilación falla si las horas de un tema dejan de sumar.

### Cómo se trabaja con 2 horas semanales

Es un módulo **corto**, así que cada semana tiene un papel fijo:

| Sesión | Modalidad | Qué se hace |
|---|---|---|
| 1 h | **Online** | Teoría del tema (lectura guiada de estos apuntes), autoevaluación y prácticas cortas marcadas como *online* |
| 1 h | **Presencial** | Práctica guiada en el aula sobre el contenedor Oracle de cada alumno y tarea de EduGest |

- **Un tema por RA**, con horas proporcionales a sus criterios de evaluación (45 horas para 49 CE).
- **Dos evaluaciones** de 2 horas: la prueba en la sesión presencial y la revisión en la online.
- **Núcleo y ampliación.** Cada tema marca qué prácticas son el núcleo (se hacen en clase) y cuáles son *ampliación* opcional.

## Relación con los otros módulos

| Repositorio | Módulo | Qué se reutiliza aquí |
|---|---|---|
| [GBD](https://github.com/LorenaLResusta/GBD) · [web](https://lorenalresusta.github.io/GBD/) | 0372 Gestión de Bases de Datos (1º ASIR) | Esquema y datos de EduGest, entorno Oracle en Docker, copias con Data Pump (tema 6 de GBD) |
| [BBDD](https://github.com/LorenaLResusta/BBDD) · [web](https://lorenalresusta.github.io/BBDD/) | 0484 Bases de Datos (DAM/DAW) | Roles y perfiles de EduGest (UD05), PL/SQL, disparadores y `DBMS_SCHEDULER` (UD08) |

## Cómo leer estos apuntes

> [!TIP]
> **Consejo.** Una forma más cómoda o profesional de hacer algo.

> [!WARNING]
> **Atención.** Un error habitual o algo que puede dar problemas.

> [!CAUTION]
> **Peligro.** Una orden que puede dejar la base de datos sin servicio o perder datos. En ASGBD trabajas como `SYS`: lee dos veces antes de pulsar Intro.

{{< sgbd "Oracle 26ai" >}} indica que el ejemplo está probado en Oracle AI Database 26ai Free. Las órdenes de sistema operativo se ejecutan **dentro del contenedor** (`docker exec -it oracle26ai bash`) salvo que se indique otra cosa.
