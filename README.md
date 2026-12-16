# Administración de Sistemas Gestores de Bases de Datos · Módulo 0377 (2º ASIR)

Apuntes del módulo profesional **0377. Administración de sistemas gestores de bases de datos** de 2º del ciclo de grado superior ASIR (Real Decreto 1629/2009; 6 resultados de aprendizaje, 49 criterios de evaluación; 2 h semanales, 1 presencial y 1 online), curso 2026/27. Sitio estático generado con **Hugo** y el tema **hugo-book**, publicado en GitHub Pages: <https://lorenalresusta.github.io/ASGBD/>.

SGBD de referencia: **Oracle AI Database 26ai Free** en Docker.

## Relación con los otros repositorios

Este repositorio es la continuación de **GBD** y reutiliza ejemplos de **BBDD**. Los tres comparten estructura (Hugo + hugo-book, `content.es` / `content.val`, shortcodes) y el proyecto transversal **EduGest**.

| Repositorio | Módulo | Qué se reutiliza en ASGBD |
|---|---|---|
| [GBD](https://github.com/LorenaLResusta/GBD) · [web](https://lorenalresusta.github.io/GBD/) | 0372 Gestión de Bases de Datos (1º ASIR) | Scripts de EduGest (`static/recursos/sql/edugest_0*.sql`), entorno Oracle en Docker, copia con Data Pump (tema 6), plantilla del sitio, calendario y generador de RA/CE |
| [BBDD](https://github.com/LorenaLResusta/BBDD) · [web](https://lorenalresusta.github.io/BBDD/) | 0484 Bases de Datos (DAM/DAW) | Roles, perfiles y vistas de EduGest (UD05), PL/SQL, disparadores y `DBMS_SCHEDULER` (UD08), shortcodes `privilegios`, `plsql-trace` y `trigger-lab` |

## Mapa de los ciclos

Mapa visual de **ASIR, DAM y DAW** con los módulos de 1.º y 2.º, las relaciones entre ellos y dónde encajan los de bases de datos (GBD, BBDD, ASGBD): [docs/ciclos.md](docs/ciclos.md) (se ve en GitHub) y en la web, [guía › Mapa de los ciclos](https://lorenalresusta.github.io/ASGBD/guia/ciclos/), donde cada módulo con apuntes es un enlace. Se genera con `python3 tools/gen_ciclos.py` a partir de `data/ciclos.yaml`.

## Índice de contenidos

| Tema | RA | Contenido | Horas | Teoría | Prácticas |
|---|---|---|:-:|---|---|
| Guía | — | RA/CE, EduGest, entorno, normas de prácticas | — | [guia/](content.es/guia/) | |
| 1 · Instalación del sistema gestor | RA1 | Arquitectura de Oracle, comparativa de gestores, requisitos, instalación en contenedor y en Oracle Linux, registros | 9 | [teoria](content.es/tema1-instalacion/teoria.md) | [practicas](content.es/tema1-instalacion/practicas.md) |
| 2 · Configuración del sistema gestor | RA2 | Arranque y parada, parámetros, almacenamiento, cuentas de administración, Oracle Net, PDB, límites de conexión | 7 | [teoria](content.es/tema2-configuracion/teoria.md) | [practicas](content.es/tema2-configuracion/practicas.md) |
| 3 · Control de acceso | RA3 | Vistas por perfil, sinónimos, usuarios, privilegios, roles, perfiles, auditoría unificada | 7 | [teoria](content.es/tema3-control-acceso/teoria.md) | [practicas](content.es/tema3-control-acceso/practicas.md) |
| 4 · Automatización de tareas | RA4 | Guiones SQL y shell, cron, PL/SQL de administración, disparadores de sistema, `DBMS_SCHEDULER` | 8 | [teoria](content.es/tema4-automatizacion/teoria.md) | [practicas](content.es/tema4-automatizacion/practicas.md) |
| 5 · Monitorización y optimización | RA5 | Vistas `V$`, índices, vistas materializadas, planes de ejecución, memoria, alertas, sistema operativo | 7 | [teoria](content.es/tema5-rendimiento/teoria.md) | [practicas](content.es/tema5-rendimiento/practicas.md) |
| 6 · Distribución y replicación | RA6 | Enlaces de BD, fragmentación, 2PC, integración, réplicas maestro-esclavo y en cadena, caída de nodos | 7 | [teoria](content.es/tema6-disponibilidad/teoria.md) | [practicas](content.es/tema6-disponibilidad/practicas.md) |
| Pruebas de evaluación | — | 1ª evaluación y 2ª (final) | 4 | | |

## Estructura del repositorio

```text
content.es/
├── _index.md                     Portada: guía didáctica, calendario, temas, relación con GBD y BBDD
├── guia/                         ra-ce.md (generado), proyecto-edugest.md, entorno.md, practicas.md
├── tema1-instalacion/            _index.md, teoria.md, practicas.md
├── tema2-configuracion/
├── tema3-control-acceso/
├── tema4-automatizacion/
├── tema5-rendimiento/
└── tema6-disponibilidad/
content.val/                      Versión en valenciano (pendiente de traducir)
data/
├── curriculo.yaml                RA y CE literales del RD 1629/2009 (módulo 0377)
├── calendario_base.json          Festivos y vacaciones 2026/27 (copiados de GBD)
├── ciclos.yaml                   Módulos de 1.º y 2.º de ASIR, DAM y DAW y sus relaciones (mapa de los ciclos)
├── conexiones.yaml               Conceptos enlazados entre temas de ASGBD y con GBD, BBDD, SAD, IAW, Docker, Kubernetes y especialización
└── planificacion.json            Generado por tools/gen_planificacion.py
static/recursos/
├── sql/edugest_0*.sql            Esquema y datos de EduGest (copiados de GBD)
├── sql/asgbd_10_seguridad.sql    Tema 3: vistas, sinónimos, perfiles, roles, usuarios, auditoría
├── sql/asgbd_20_automatizacion.sql  Tema 4: disparadores de sistema, informe diario, jobs
├── scripts/copia_edugest.sh      Tema 4: copia nocturna con expdp y rotación
└── docker/compose-nodos.yaml     Tema 6: laboratorio con tres nodos Oracle
tools/
├── gen_planificacion.py          Reparte las horas en los días de clase (DIAS_CLASE: días de ejemplo, martes presencial y jueves online)
├── gen_ra_ce.py                  Regenera guia/ra-ce.md a partir del currículo y de las páginas
├── soluciones.py, cifrar_web.py  Soluciones cifradas (igual que en GBD/BBDD)
├── gen_ciclos.py                 Genera guia/ciclos.md y docs/ciclos.md a partir de data/ciclos.yaml
├── comprobar_enlaces.py          Comprueba páginas y apartados (#ancla) de los enlaces de la web construida
```

## Mantenimiento

```bash
python3 tools/gen_planificacion.py   # tras cambiar el horario
python3 tools/gen_ra_ce.py           # tras añadir o cambiar shortcodes ra / practica
```

La compilación falla si las horas de la temporalización de un tema no coinciden con `data/planificacion.json`.

### Enlaces entre conceptos

Los recuadros **🔗 Conexiones** de la teoría y las prácticas, la tabla de conexiones de la portada de cada tema y la página [Mapa de conceptos](content.es/guia/conceptos.md) salen de `data/conexiones.yaml`. Para añadir un enlace, edita solo ese fichero; para mostrar un concepto en un apartado, escribe `{{< conexiones "id" >}}`. Si una ruta interna no existe, Hugo detiene la compilación. Para comprobar también los apartados (`#ancla`) y los enlaces a las otras webs:

```bash
hugo build -d public
python3 tools/comprobar_enlaces.py public/            # enlaces internos
python3 tools/comprobar_enlaces.py public/ ../webs/   # y además las webs de GBD, BBDD, SAD… construidas en ../webs/<repo>
```

## Probar en local

```bash
hugo server -D
# http://localhost:1313/ASGBD/
```

## Pendiente (primera versión)

- [ ] Traducción al valenciano (`content.val/`, `data/curriculo_val.yaml`).
- [ ] Soluciones cifradas de las prácticas (`tools/soluciones.py`).
- [ ] Probar los scripts `asgbd_*.sql` en un Oracle 26ai Free limpio.
- [ ] Activar GitHub Pages (Settings → Pages → *GitHub Actions*).
