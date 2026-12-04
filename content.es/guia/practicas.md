---
title: "Cómo son las prácticas"
weight: 4
---

# Cómo son las prácticas

Cada tema tiene una página de **prácticas**. Las prácticas son la parte principal del módulo: todos los criterios de evaluación del módulo se demuestran **haciendo**, no memorizando.

## 1. Tipos de práctica

| Tipo | Qué es | Cómo se trabaja |
|---|---|---|
| **Guiada** | Se presenta el procedimiento paso a paso. Su objetivo es aprender la técnica. | En clase. Se comprueba al final de la sesión con la lista de comprobación. |
| **Autónoma** | Se plantea un problema parecido sin el procedimiento. Su objetivo es aplicar la técnica. | Individual. Se entrega y se evalúa. |
| **Reto** | Un problema abierto o con una dificultad extra. Exige analizar y decidir. | Opcional o para subir nota. Se defiende oralmente. |
| **Proyecto** | La tarea de EduGest del tema. | Individual o por parejas. Forma parte del proyecto final. |

La dificultad se indica con tres puntos: ●○○ básico, ●●○ intermedio y ●●● avanzado.

## 2. Estructura de una práctica

Todas las prácticas siguen el mismo esquema. Así sabes qué se espera en cada apartado:

{{< practica num="X.Y" tipo="Guiada" duracion="Tiempo orientativo" nivel="2" ra="RAx: criterios" sgbd="Software y versión" entrega="Qué hay que entregar" >}}

1. **Objetivo.** Qué competencia o resultado se pretende desarrollar.
2. **Contexto.** La situación profesional que se plantea.
3. **Requisitos.** Software, versiones y conocimientos previos.
4. **Enunciado.** El problema que debes resolver.
5. **Desarrollo.** El procedimiento guiado (solo en prácticas guiadas).
6. **Comprobación.** Pruebas que permiten verificar que el resultado es correcto.
7. **Errores habituales.** Problemas frecuentes y cómo diagnosticarlos.
8. **Ampliación.** Una modificación que te obliga a aplicar lo aprendido por tu cuenta.

> [!TIP]
> Lee la **Comprobación** antes de empezar. Te dice exactamente qué resultado tienes que obtener y te ahorra tiempo.

## 3. Organización del repositorio

Crea un repositorio Git privado para el módulo con esta estructura:

```text
asgbd-<tu-usuario>/
├── README.md                 # nombre, grupo y estado de cada práctica
├── tema1/
│   ├── p1.2-instalacion.md   # documentación de la instalación (RA1.g)
│   └── evidencias/
├── tema2/
│   ├── p2.1-arranque.sql
│   └── config/               # tnsnames.ora, sqlnet.ora, init/spfile exportado
├── tema3/
│   └── p3.1-roles.sql
├── tema4/
│   ├── p4.1-informe.sh
│   └── p4.2-ddl_audit.sql
├── tema5/ ...
├── tema6/ ...
└── edugest/                  # el proyecto transversal (heredado de GBD)
    ├── 00_usuario.sql ... 02_datos.sql
    ├── 10_seguridad.sql      # tema 3
    ├── 20_automatizacion.sql # tema 4
    └── docs/manual-dba.md    # manual de explotación que crece tema a tema
```

> [!CAUTION]
> **Nunca subas contraseñas reales al repositorio.** En los scripts usa variables de sustitución (`&clave`) o variables de entorno, y añade a `.gitignore` los ficheros con credenciales (`*.env`, `wallet/`).

## 4. Normas para los scripts SQL

Un script entregado debe poder **ejecutarse de principio a fin** en una base de datos limpia sin errores inesperados. Por eso:

```sql
-- =============================================================
-- Práctica 3.1 · Roles de EduGest
-- Autor/a: Nombre Apellidos (2ASIR)
-- SGBD: Oracle AI Database 26ai Free 23.26
-- Fecha: 2026-10-28
-- =============================================================

-- Ejecutar como: SYSTEM (o un DBA nominal) en FREEPDB1
-- =============================================================

-- 1. Limpieza para poder relanzar el script
WHENEVER SQLERROR CONTINUE
DROP ROLE rol_profesorado;
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- 2. Creación
CREATE ROLE rol_profesorado;
GRANT CREATE SESSION TO rol_profesorado;

-- 3. Comprobaciones
SELECT privilege FROM role_sys_privs WHERE role = 'ROL_PROFESORADO';
```

- Una sentencia por bloque, terminada en `;`.
- Comentarios que expliquen el **porqué**, no solo el qué.
- Indica siempre **con qué usuario y en qué contenedor** (CDB o `FREEPDB1`) se ejecuta.
- Objetos con prefijos coherentes (`rol_`, `pf_`, `v_`, `trg_`, `job_`).
- Identificadores en minúsculas y con guion bajo (`fecha_nacimiento`), sin tildes ni espacios.
- Las evidencias de ejecución se guardan con `SPOOL` o con capturas en la carpeta `evidencias/`.

## 5. Autoevaluación de las prácticas

Las prácticas autónomas y las de proyecto se autoevalúan con esta rúbrica común. Cada práctica indica qué criterios de evaluación (CE) trabaja.

| Aspecto | Excelente (4) | Adecuado (3) | Mejorable (2) | Insuficiente (1) |
|---|---|---|---|---|
| **Resultado** | Funciona y supera todas las comprobaciones | Errores menores que no afectan al resultado | Funciona parcialmente | No funciona o no se ejecuta |
| **Diseño y decisiones** | Justifica cada decisión y valora alternativas | Decisiones correctas con poca justificación | Decisiones discutibles sin justificar | Decisiones incorrectas |
| **Calidad del código o del diagrama** | Legible, comentado, con nombres coherentes | Legible con pocos comentarios | Difícil de seguir | Desordenado |
| **Comprobación y evidencias** | Pruebas propias además de las pedidas | Incluye las comprobaciones pedidas | Comprobaciones incompletas | Sin evidencias |

> [!WARNING]
> **Integridad académica.** Puedes consultar documentación, foros y asistentes de IA, pero debes **entender y poder defender** todo lo que entregas. En la defensa oral se te puede pedir que modifiques tu solución en directo. Indica en el `README.md` las fuentes y herramientas que hayas usado.
