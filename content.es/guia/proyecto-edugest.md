---
title: "Proyecto EduGest"
weight: 2
---

# Proyecto transversal: EduGest

**EduGest** es la base de datos de gestión académica de un instituto de Formación Profesional ficticio, el *IES Serra Gelada*. En **[GBD (1º ASIR)](https://lorenalresusta.github.io/GBD/guia/proyecto-edugest/)** se diseñó y construyó (y en [BBDD](https://lorenalresusta.github.io/BBDD/guia/proyecto-edugest/), de DAM y DAW, se programó con PL/SQL); en **ASGBD** el centro nos contrata como **administradores**: hay que instalar el servidor, darle acceso a secretaría, profesorado y dirección, automatizar las tareas nocturnas, vigilar el rendimiento en plena evaluación y abrir una segunda sede que comparte datos con la central.

> [!NOTE]
> El esquema y los datos son **los mismos que en [GBD](https://lorenalresusta.github.io/GBD/guia/proyecto-edugest/)**. Si ya los tienes cargados en tu contenedor, no hace falta volver a crearlos.

> [!IMPORTANT]
> Diseñar y administrar una base de datos no es un conjunto de temas aislados. Es un proceso continuo. Cada tema añade una capa a EduGest y **usa lo que se hizo en la anterior**. Guarda tu trabajo en un repositorio Git desde el primer día.

## 1. Enunciado: entrevista con la jefatura de estudios

> «En el instituto impartimos varios **ciclos formativos** (DAM, DAW, ASIR y, el año que viene, SMR). De cada ciclo guardamos un código, el nombre, el grado (básico, medio o superior) y su duración total en horas.
>
> Cada ciclo se compone de **módulos profesionales**. Un módulo tiene un código oficial de cuatro cifras, un nombre, el curso en el que se imparte (primero o segundo) y sus horas. **Ojo:** hay módulos con el mismo código que están en varios ciclos, como *0484 Bases de datos*, que está en DAM y en DAW. Para nosotros son módulos distintos, porque tienen grupos y profesorado distintos.
>
> El alumnado se organiza en **grupos** (1DAM, 2DAW...). Cada grupo pertenece a un ciclo y a un curso, tiene turno de mañana o de tarde y puede tener un **tutor**, que es un profesor. Un profesor solo puede tutorizar un grupo.
>
> De cada **alumno** necesitamos el NIA (número de identificación del alumnado, obligatorio y único), el DNI o NIE si lo tiene, nombre, apellidos, fecha de nacimiento, correo, teléfono, localidad y su grupo de referencia. Algunos alumnos acaban de llegar y todavía no tienen grupo.
>
> El alumno se **matricula** en módulos, cada curso académico (2025-26, 2026-27...). Guardamos la fecha de matrícula, la convocatoria (de la 1 a la 4) y la nota final, que puede no existir todavía. Un alumno no puede matricularse dos veces del mismo módulo en el mismo curso.
>
> Del **profesorado** guardamos DNI, nombre, apellidos, correo, fecha de alta en el centro, especialidad y el **departamento** al que pertenece. Cada departamento tiene un nombre único y un jefe de departamento, que es uno de sus profesores.
>
> Necesitamos saber **qué profesor imparte cada módulo a cada grupo** en cada curso académico y cuántas horas semanales.
>
> Por último, el profesorado registra las **faltas de asistencia**: día, número de horas y si está justificada. Una falta se refiere a la matrícula de un alumno en un módulo concreto.»

## 2. EduGest en ASGBD: el encargo del administrador

> «El instituto va a llevar EduGest a un **servidor propio**. Necesitamos que lo instaléis y lo dejéis documentado. Secretaría graba matrículas y faltas; el profesorado solo pone notas y faltas de **sus** grupos; dirección consulta estadísticas, pero no debe ver datos personales. Queremos que cada noche se haga una copia y se envíe un informe, y saber quién cambia una nota. En evaluación todo va lento, así que hay que averiguar por qué. Y el año que viene abrimos una **sede en otra localidad** que trabajará con su alumnado pero debe ver el catálogo de ciclos y módulos de la central.»

| Tema | Lo que se añade a EduGest | Entregable |
|---|---|---|
| Tema 1 | Instalación del servidor de EduGest y carga del esquema de GBD. | Manual de instalación + verificación |
| Tema 2 | Configuración: arranque, red, clientes, PDB de EduGest y límites de conexión. | `config/` y capítulo de configuración del manual |
| Tema 3 | Seguridad: vistas por perfil, sinónimos, roles, perfiles de contraseña y auditoría de notas. | `10_seguridad.sql` + matriz de permisos |
| Tema 4 | Automatización: copia nocturna, informe diario, auditoría de DDL y limpieza programada. | `20_automatizacion.sql` + `scripts/*.sh` |
| Tema 5 | Rendimiento: diagnóstico de las consultas de evaluación, índices y alertas. | Informe de rendimiento antes/después |
| Tema 6 | Sede nueva: base de datos distribuida y réplica del catálogo. | `60_distribucion.sql` + prueba de caída de nodo |

{{< conexiones "edugest" >}}

## 3. Modelo de referencia

El diagrama siguiente es la **solución de referencia** que se publica cuando termina el tema 2. Hasta entonces, cada estudiante trabaja con su propio diseño.

{{% details title="Ver el diagrama de la solución de referencia (no lo abras hasta acabar el tema 2)" %}}

```mermaid
erDiagram
    DEPARTAMENTO ||--|{ PROFESOR : "agrupa"
    DEPARTAMENTO |o--o| PROFESOR : "es jefe de"
    CICLO ||--|{ MODULO : "se compone de"
    CICLO ||--o{ GRUPO : "organiza"
    PROFESOR |o--o| GRUPO : "tutoriza"
    GRUPO |o--o{ ALUMNO : "pertenece"
    ALUMNO ||--o{ MATRICULA : "realiza"
    MODULO ||--o{ MATRICULA : "es objeto de"
    MATRICULA ||--o{ FALTA_ASISTENCIA : "acumula"
    PROFESOR ||--o{ IMPARTE : "imparte"
    MODULO ||--o{ IMPARTE : "se imparte en"
    GRUPO ||--o{ IMPARTE : "recibe"

    DEPARTAMENTO {
        number id_departamento PK
        varchar nombre UK
        number id_jefe FK
    }
    PROFESOR {
        number id_profesor PK
        char dni UK
        varchar email UK
        date fecha_alta
        number id_departamento FK
    }
    CICLO {
        varchar cod_ciclo PK
        varchar grado
    }
    MODULO {
        number id_modulo PK
        char codigo
        varchar cod_ciclo FK
        number curso
    }
    GRUPO {
        varchar cod_grupo PK
        char turno
        number id_tutor FK
    }
    ALUMNO {
        number id_alumno PK
        char nia UK
        char dni UK
        varchar cod_grupo FK
    }
    MATRICULA {
        number id_matricula PK
        number id_alumno FK
        number id_modulo FK
        char curso_academico
        number nota_final
    }
    IMPARTE {
        number id_modulo PK
        varchar cod_grupo PK
        char curso_academico PK
        number id_profesor FK
    }
    FALTA_ASISTENCIA {
        number id_falta PK
        number id_matricula FK
        date fecha
        char justificada
    }
```

**Esquema relacional** (subrayado = clave primaria, *cursiva* = clave ajena):

- DEPARTAMENTO(<u>id_departamento</u>, nombre, *id_jefe*)
- PROFESOR(<u>id_profesor</u>, dni, nombre, apellidos, email, fecha_alta, especialidad, *id_departamento*)
- CICLO(<u>cod_ciclo</u>, nombre, grado, horas_totales)
- MODULO(<u>id_modulo</u>, codigo, nombre, *cod_ciclo*, curso, horas) · UNIQUE(codigo, cod_ciclo)
- GRUPO(<u>cod_grupo</u>, *cod_ciclo*, curso, turno, *id_tutor*) · UNIQUE(id_tutor)
- ALUMNO(<u>id_alumno</u>, nia, dni, nombre, apellidos, fecha_nacimiento, email, telefono, localidad, *cod_grupo*)
- MATRICULA(<u>id_matricula</u>, *id_alumno*, *id_modulo*, curso_academico, fecha_matricula, convocatoria, nota_final) · UNIQUE(id_alumno, id_modulo, curso_academico)
- IMPARTE(<u>*id_modulo*, *cod_grupo*, curso_academico</u>, *id_profesor*, horas_semanales)
- FALTA_ASISTENCIA(<u>id_falta</u>, *id_matricula*, fecha, horas, justificada) · UNIQUE(id_matricula, fecha)

{{% /details %}}

### Restricciones que no recoge el diagrama

Algunas reglas de negocio no se pueden expresar con claves ni con `CHECK` de una sola fila. Se documentan en el [tema 2](/tema2-configuracion/teoria) (RA2.i) y se comprueban en el [tema 5](/tema5-rendimiento/teoria) con guiones de sentencias:

1. El jefe de un departamento debe **pertenecer** a ese departamento.
2. Un alumno solo puede matricularse en módulos del **ciclo de su grupo**, salvo autorización.
3. No se puede registrar una falta en una fecha **anterior a la matrícula**.
4. Un profesor no debería superar **20 horas lectivas** semanales en un curso académico.
5. La nota final solo puede modificarse si el módulo está **en un curso académico abierto**.

## 4. Scripts descargables

Los scripts están escritos para **Oracle AI Database 26ai Free**. También funcionan en 23ai y, salvo lo que se indica en sus comentarios, en 19c y 21c.

| Script | Contenido | Se ejecuta como |
|---|---|---|
| {{< recurso "sql/edugest_00_usuario.sql" >}} | Crea el usuario/esquema `EDUGEST` | `SYSTEM` en `FREEPDB1` |
| {{< recurso "sql/edugest_01_esquema.sql" >}} | Tablas, restricciones, índices y comentarios | `EDUGEST` |
| {{< recurso "sql/edugest_02_datos.sql" >}} | Datos de ejemplo del curso 2025-26 | `EDUGEST` |
| {{< recurso "sql/asgbd_10_seguridad.sql" >}} | Vistas, sinónimos, roles, perfiles y usuarios de ejemplo ([tema 3](/tema3-control-acceso/teoria)) | `SYSTEM` en `FREEPDB1` |
| {{< recurso "sql/asgbd_20_automatizacion.sql" >}} | Auditoría de DDL, informe y tareas programadas ([tema 4](/tema4-automatizacion/teoria)) | `SYSTEM` en `FREEPDB1` |

```bash
# Desde la carpeta donde hayas descargado los scripts (SQLcl)
sql system/<contraseña>@//localhost:1521/FREEPDB1 @edugest_00_usuario.sql
sql edugest/Edugest_2026@//localhost:1521/FREEPDB1 @edugest_01_esquema.sql
sql edugest/Edugest_2026@//localhost:1521/FREEPDB1 @edugest_02_datos.sql
```

Al final del script 02 se muestra un recuento de filas. Si todo ha ido bien debes obtener:

| tabla | filas |
|---|---:|
| departamento | 5 |
| profesor | 12 |
| ciclo | 4 |
| modulo | 24 |
| grupo | 6 |
| alumno | 32 |
| matricula | 143 |
| imparte | 24 |
| falta_asistencia | 46 |

> [!TIP]
> Los datos están preparados para que las consultas den resultados interesantes. Hay un departamento sin profesorado (Matemáticas), un ciclo sin módulos ni grupos (SMR), un grupo sin alumnado ni tutor (2ASIR), un profesor que no imparte clase, alumnado sin grupo, sin DNI, sin correo o sin teléfono, y notas sin calificar (`NULL`). Así se pueden practicar las composiciones externas y el tratamiento de los valores nulos.

> [!WARNING]
> Todos los datos personales de EduGest son **ficticios**. En un proyecto real, los datos del alumnado son datos personales y deben protegerse. Nunca uses datos reales en entornos de prueba.
