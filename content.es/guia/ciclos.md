---
title: "Mapa de los ciclos"
weight: 6
---

# Mapa de los ciclos: ASIR, DAM y DAW

Cada ciclo de grado superior de informática se cursa en **dos años**. El mapa de cada ciclo muestra sus módulos de **1.º** y de **2.º**, qué se lleva de un módulo a otro (flechas) y cómo se sigue después con los cursos de especialización.

**Cómo leer los mapas**

- Recuadro **amarillo**: módulo de bases de datos (GBD, BBDD, ASGBD y Bases de datos en la nube). El de borde grueso es **este módulo, ASGBD**.
- Recuadro **azul**: módulo con apuntes propios en esta red de asignaturas. Pulsa sobre él para abrir sus apuntes.
- Flecha continua: lo que se aprende en 1.º y se usa en 2.º. Flecha **punteada**: relación entre módulos del mismo curso.
- Recuadro de trazo discontinuo: módulos **transversales**, comunes a los tres ciclos.

El reparto por cursos es el de los planes de la LO 3/2022 en la Comunitat Valenciana. Los códigos son los del real decreto de cada título. El módulo optativo lo elige cada centro.

**Ir a:** [ASIR](#asir) · [DAM](#dam) · [DAW](#daw)

## ASIR · Administración de Sistemas Informáticos en Red {#asir}

Real Decreto 1629/2009. Portal del ciclo: <https://lorenalresusta.github.io/FP/asir.html>

{{< mermaid >}}
%%{init: {"fontFamily": "system-ui, -apple-system, Segoe UI, Roboto, sans-serif", "flowchart": {"wrappingWidth": 260, "padding": 12}}}%%
flowchart LR
  asir(("<b>ASIR</b><br/>2 cursos")):::ciclo
  subgraph asir_1["1.º curso"]
    asir_iso["<b>ISO</b> · 0369<br/>Implantación de sistemas<br/>operativos"]:::mod
    asir_par["<b>PAR</b> · 0370<br/>Planificación y<br/>administración de redes"]:::mod
    asir_fh["<b>FH</b> · 0371<br/>Fundamentos de hardware"]:::mod
    asir_gbd["<b>GBD</b> · 0372<br/>Gestión de bases de<br/>datos"]:::bd
    asir_lm["<b>LMSGI</b> · 0373<br/>Lenguajes de marcas y<br/>sistemas de gestión de<br/>información"]:::mod
    asir_1_t["<i>Transversales</i><br/>ING · IPE I · PI 1.º"]:::trans
  end
  subgraph asir_2["2.º curso"]
    asir_aso["<b>ASO</b> · 0374<br/>Administración de<br/>sistemas operativos"]:::mod
    asir_sri["<b>SRI</b> · 0375<br/>Servicios de red e<br/>Internet"]:::mod
    asir_iaw["<b>IAW</b> · 0376<br/>Implantación de<br/>aplicaciones web"]:::propio
    asir_asgbd["<b>ASGBD</b> · 0377<br/>Administración de<br/>sistemas gestores de<br/>bases de datos"]:::aqui
    asir_sad["<b>SAD</b> · 0378<br/>Seguridad y alta<br/>disponibilidad"]:::propio
    asir_2_t["<i>Transversales</i><br/>DIG · SOS · IPE II · OPT · PI 2.º · FE"]:::trans
  end
  subgraph asir_e["Después del ciclo"]
    asir_e0["Docker"]:::esp
    asir_e1["Kubernetes"]:::esp
    asir_e2["Despliegue"]:::esp
    asir_e3["Mantenimiento"]:::esp
    asir_e4["BBDD nube"]:::bd
  end
  asir --- asir_1
  asir_2 ==> asir_e
  asir_iso -->|administración del sistema| asir_aso
  asir_par -->|servicios de red| asir_sri
  asir_par -->|cortafuegos y VPN| asir_sad
  asir_fh -->|RAID y SAI| asir_sad
  asir_gbd -->|del diseño a la administración| asir_asgbd
  asir_gbd -->|BD de las aplicaciones web| asir_iaw
  asir_lm -->|HTML y XML| asir_iaw
  asir_asgbd -.->|copias y réplicas| asir_sad
  asir_asgbd -.->|usuarios de la aplicación| asir_iaw
  classDef ciclo fill:#1e3a8a,stroke:#1e3a8a,color:#fff,font-weight:bold
  classDef mod fill:#f1f5f9,stroke:#64748b,color:#0f172a
  classDef propio fill:#dbeafe,stroke:#2563eb,stroke-width:2px,color:#0f172a
  classDef bd fill:#fde68a,stroke:#b45309,stroke-width:2px,color:#0f172a
  classDef aqui fill:#fbbf24,stroke:#7c2d12,stroke-width:4px,color:#0f172a
  classDef trans fill:#f8fafc,stroke:#94a3b8,stroke-dasharray:4 3,color:#334155
  classDef esp fill:#dcfce7,stroke:#15803d,color:#0f172a
  click asir_gbd "https://lorenalresusta.github.io/GBD/" "Gestión de bases de datos"
  click asir_iaw "https://lorenalresusta.github.io/IAW/" "Implantación de aplicaciones web"
  click asir_asgbd "https://lorenalresusta.github.io/ASGBD/" "Administración de sistemas gestores de bases de datos"
  click asir_sad "https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/" "Seguridad y alta disponibilidad"
  click asir_e0 "https://lorenalresusta.github.io/Docker/" "Curso de Docker"
  click asir_e1 "https://lorenalresusta.github.io/Kubernetes/" "Curso de Kubernetes"
  click asir_e2 "https://lorenalresusta.github.io/Despliegue-Contenedores/" "Despliegue de productos software en contenedores"
  click asir_e3 "https://lorenalresusta.github.io/Mantenimiento-Contenedores/" "Mantenimiento de productos software en contenedores"
  click asir_e4 "https://lorenalresusta.github.io/BBDD-Nube/" "Bases de datos en la nube"
{{< /mermaid >}}

| Curso | Módulo | Código | Se relaciona con | Apuntes |
|---|---|:-:|---|---|
| 1.º | Implantación de sistemas operativos | 0369 | ASO (administración del sistema) |  |
| 1.º | Planificación y administración de redes | 0370 | SRI (servicios de red), SAD (cortafuegos y VPN) |  |
| 1.º | Fundamentos de hardware | 0371 | SAD (RAID y SAI) |  |
| 1.º | **Gestión de bases de datos** | 0372 | ASGBD (del diseño a la administración), IAW (BD de las aplicaciones web) | [GBD](https://lorenalresusta.github.io/GBD/) |
| 1.º | Lenguajes de marcas y sistemas de gestión de información | 0373 | IAW (HTML y XML) |  |
| 2.º | Administración de sistemas operativos | 0374 | — |  |
| 2.º | Servicios de red e Internet | 0375 | — |  |
| 2.º | Implantación de aplicaciones web | 0376 | — | [IAW](https://lorenalresusta.github.io/IAW/) |
| 2.º | **Administración de sistemas gestores de bases de datos** | 0377 | SAD (copias y réplicas), IAW (usuarios de la aplicación) | [ASGBD](https://lorenalresusta.github.io/ASGBD/) |
| 2.º | Seguridad y alta disponibilidad | 0378 | — | [SAD](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/) |

## DAM · Desarrollo de Aplicaciones Multiplataforma {#dam}

Real Decreto 450/2010. Portal del ciclo: <https://lorenalresusta.github.io/FP/dam.html>

{{< mermaid >}}
%%{init: {"fontFamily": "system-ui, -apple-system, Segoe UI, Roboto, sans-serif", "flowchart": {"wrappingWidth": 260, "padding": 12}}}%%
flowchart LR
  dam(("<b>DAM</b><br/>2 cursos")):::ciclo
  subgraph dam_1["1.º curso"]
    dam_si["<b>SI</b> · 0483<br/>Sistemas informáticos"]:::mod
    dam_bd["<b>BBDD</b> · 0484<br/>Bases de datos"]:::bd
    dam_pro["<b>PRO</b> · 0485<br/>Programación"]:::mod
    dam_lm["<b>LMSGI</b> · 0373<br/>Lenguajes de marcas y<br/>sistemas de gestión de<br/>información"]:::mod
    dam_ed["<b>ED</b> · 0487<br/>Entornos de desarrollo"]:::mod
    dam_1_t["<i>Transversales</i><br/>ING · IPE I · PI 1.º"]:::trans
  end
  subgraph dam_2["2.º curso"]
    dam_ad["<b>AD</b> · 0486<br/>Acceso a datos"]:::mod
    dam_di["<b>DI</b> · 0488<br/>Desarrollo de interfaces"]:::mod
    dam_pmdm["<b>PMDM</b> · 0489<br/>Programación multimedia<br/>y dispositivos móviles"]:::mod
    dam_psp["<b>PSP</b> · 0490<br/>Programación de<br/>servicios y procesos"]:::mod
    dam_sge["<b>SGE</b> · 0491<br/>Sistemas de gestión<br/>empresarial"]:::mod
    dam_2_t["<i>Transversales</i><br/>DIG · SOS · IPE II · OPT · PI 2.º · FE"]:::trans
  end
  subgraph dam_e["Después del ciclo"]
    dam_e0["Docker"]:::esp
    dam_e1["Kubernetes"]:::esp
    dam_e2["Despliegue"]:::esp
    dam_e3["Mantenimiento"]:::esp
    dam_e4["BBDD nube"]:::bd
  end
  dam --- dam_1
  dam_2 ==> dam_e
  dam_bd -->|JDBC y persistencia| dam_ad
  dam_pro -->|objetos y ficheros| dam_ad
  dam_lm -->|XML y JSON| dam_ad
  dam_pro -->|eventos y componentes| dam_di
  dam_ed -->|pruebas e informes| dam_di
  dam_pro -->|apps móviles| dam_pmdm
  dam_bd -->|SQLite| dam_pmdm
  dam_si -->|procesos e hilos| dam_psp
  dam_pro -->|concurrencia| dam_psp
  dam_bd -->|BD del ERP| dam_sge
  dam_si -->|instalación del ERP| dam_sge
  classDef ciclo fill:#1e3a8a,stroke:#1e3a8a,color:#fff,font-weight:bold
  classDef mod fill:#f1f5f9,stroke:#64748b,color:#0f172a
  classDef propio fill:#dbeafe,stroke:#2563eb,stroke-width:2px,color:#0f172a
  classDef bd fill:#fde68a,stroke:#b45309,stroke-width:2px,color:#0f172a
  classDef aqui fill:#fbbf24,stroke:#7c2d12,stroke-width:4px,color:#0f172a
  classDef trans fill:#f8fafc,stroke:#94a3b8,stroke-dasharray:4 3,color:#334155
  classDef esp fill:#dcfce7,stroke:#15803d,color:#0f172a
  click dam_bd "https://lorenalresusta.github.io/BBDD/" "Bases de datos"
  click dam_e0 "https://lorenalresusta.github.io/Docker/" "Curso de Docker"
  click dam_e1 "https://lorenalresusta.github.io/Kubernetes/" "Curso de Kubernetes"
  click dam_e2 "https://lorenalresusta.github.io/Despliegue-Contenedores/" "Despliegue de productos software en contenedores"
  click dam_e3 "https://lorenalresusta.github.io/Mantenimiento-Contenedores/" "Mantenimiento de productos software en contenedores"
  click dam_e4 "https://lorenalresusta.github.io/BBDD-Nube/" "Bases de datos en la nube"
{{< /mermaid >}}

| Curso | Módulo | Código | Se relaciona con | Apuntes |
|---|---|:-:|---|---|
| 1.º | Sistemas informáticos | 0483 | PSP (procesos e hilos), SGE (instalación del ERP) |  |
| 1.º | **Bases de datos** | 0484 | AD (JDBC y persistencia), PMDM (SQLite), SGE (BD del ERP) | [BBDD](https://lorenalresusta.github.io/BBDD/) |
| 1.º | Programación | 0485 | AD (objetos y ficheros), DI (eventos y componentes), PMDM (apps móviles), PSP (concurrencia) |  |
| 1.º | Lenguajes de marcas y sistemas de gestión de información | 0373 | AD (XML y JSON) |  |
| 1.º | Entornos de desarrollo | 0487 | DI (pruebas e informes) |  |
| 2.º | Acceso a datos | 0486 | — |  |
| 2.º | Desarrollo de interfaces | 0488 | — |  |
| 2.º | Programación multimedia y dispositivos móviles | 0489 | — |  |
| 2.º | Programación de servicios y procesos | 0490 | — |  |
| 2.º | Sistemas de gestión empresarial | 0491 | — |  |

## DAW · Desarrollo de Aplicaciones Web {#daw}

Real Decreto 686/2010. Portal del ciclo: <https://lorenalresusta.github.io/FP/daw.html>

{{< mermaid >}}
%%{init: {"fontFamily": "system-ui, -apple-system, Segoe UI, Roboto, sans-serif", "flowchart": {"wrappingWidth": 260, "padding": 12}}}%%
flowchart LR
  daw(("<b>DAW</b><br/>2 cursos")):::ciclo
  subgraph daw_1["1.º curso"]
    daw_si["<b>SI</b> · 0483<br/>Sistemas informáticos"]:::mod
    daw_bd["<b>BBDD</b> · 0484<br/>Bases de datos"]:::bd
    daw_pro["<b>PRO</b> · 0485<br/>Programación"]:::mod
    daw_lm["<b>LMSGI</b> · 0373<br/>Lenguajes de marcas y<br/>sistemas de gestión de<br/>información"]:::mod
    daw_ed["<b>ED</b> · 0487<br/>Entornos de desarrollo"]:::mod
    daw_1_t["<i>Transversales</i><br/>ING · IPE I · PI 1.º"]:::trans
  end
  subgraph daw_2["2.º curso"]
    daw_dwec["<b>DWEC</b> · 0612<br/>Desarrollo web en<br/>entorno cliente"]:::mod
    daw_dwes["<b>DWES</b> · 0613<br/>Desarrollo web en<br/>entorno servidor"]:::mod
    daw_despl["<b>DAW</b> · 0614<br/>Despliegue de<br/>aplicaciones web"]:::mod
    daw_diw["<b>DIW</b> · 0615<br/>Diseño de interfaces web"]:::mod
    daw_2_t["<i>Transversales</i><br/>DIG · SOS · IPE II · OPT · PI 2.º · FE"]:::trans
  end
  subgraph daw_e["Después del ciclo"]
    daw_e0["Docker"]:::esp
    daw_e1["Kubernetes"]:::esp
    daw_e2["Despliegue"]:::esp
    daw_e3["Mantenimiento"]:::esp
    daw_e4["BBDD nube"]:::bd
  end
  daw --- daw_1
  daw_2 ==> daw_e
  daw_pro -->|JavaScript| daw_dwec
  daw_lm -->|HTML y DOM| daw_dwec
  daw_pro -->|PHP o Java| daw_dwes
  daw_bd -->|SQL desde el servidor| daw_dwes
  daw_lm -->|HTML y CSS| daw_diw
  daw_si -->|servidores y red| daw_despl
  daw_ed -->|Git y control de versiones| daw_despl
  daw_dwes -.->|desplegar la aplicación| daw_despl
  daw_dwec -.->|interfaz del cliente| daw_diw
  classDef ciclo fill:#1e3a8a,stroke:#1e3a8a,color:#fff,font-weight:bold
  classDef mod fill:#f1f5f9,stroke:#64748b,color:#0f172a
  classDef propio fill:#dbeafe,stroke:#2563eb,stroke-width:2px,color:#0f172a
  classDef bd fill:#fde68a,stroke:#b45309,stroke-width:2px,color:#0f172a
  classDef aqui fill:#fbbf24,stroke:#7c2d12,stroke-width:4px,color:#0f172a
  classDef trans fill:#f8fafc,stroke:#94a3b8,stroke-dasharray:4 3,color:#334155
  classDef esp fill:#dcfce7,stroke:#15803d,color:#0f172a
  click daw_bd "https://lorenalresusta.github.io/BBDD/" "Bases de datos"
  click daw_e0 "https://lorenalresusta.github.io/Docker/" "Curso de Docker"
  click daw_e1 "https://lorenalresusta.github.io/Kubernetes/" "Curso de Kubernetes"
  click daw_e2 "https://lorenalresusta.github.io/Despliegue-Contenedores/" "Despliegue de productos software en contenedores"
  click daw_e3 "https://lorenalresusta.github.io/Mantenimiento-Contenedores/" "Mantenimiento de productos software en contenedores"
  click daw_e4 "https://lorenalresusta.github.io/BBDD-Nube/" "Bases de datos en la nube"
{{< /mermaid >}}

| Curso | Módulo | Código | Se relaciona con | Apuntes |
|---|---|:-:|---|---|
| 1.º | Sistemas informáticos | 0483 | DAW (servidores y red) |  |
| 1.º | **Bases de datos** | 0484 | DWES (SQL desde el servidor) | [BBDD](https://lorenalresusta.github.io/BBDD/) |
| 1.º | Programación | 0485 | DWEC (JavaScript), DWES (PHP o Java) |  |
| 1.º | Lenguajes de marcas y sistemas de gestión de información | 0373 | DWEC (HTML y DOM), DIW (HTML y CSS) |  |
| 1.º | Entornos de desarrollo | 0487 | DAW (Git y control de versiones) |  |
| 2.º | Desarrollo web en entorno cliente | 0612 | DIW (interfaz del cliente) |  |
| 2.º | Desarrollo web en entorno servidor | 0613 | DAW (desplegar la aplicación) |  |
| 2.º | Despliegue de aplicaciones web | 0614 | — |  |
| 2.º | Diseño de interfaces web | 0615 | — |  |

## Módulos comunes a los tres ciclos

| Curso | Módulo |
|---|---|
| 1.º | Inglés profesional |
| 1.º | Itinerario personal para la empleabilidad I |
| 1.º | Proyecto intermodular (1.º) |
| 2.º | Itinerario personal para la empleabilidad II |
| 2.º | [Digitalización aplicada a los sectores productivos](https://lorenalresusta.github.io/Digitalizacion/) |
| 2.º | Sostenibilidad aplicada al sistema productivo |
| 2.º | Módulo optativo (lo elige el centro) |
| 2.º | Proyecto intermodular (2.º) |
| 2.º | Formación en empresa |

## Después del ciclo

Los tres ciclos dan acceso a los cursos de especialización. Estos son los que tienen apuntes en la red:

- [Curso de Docker](https://lorenalresusta.github.io/Docker/)
- [Curso de Kubernetes](https://lorenalresusta.github.io/Kubernetes/)
- [Despliegue de productos software en contenedores](https://lorenalresusta.github.io/Despliegue-Contenedores/)
- [Mantenimiento de productos software en contenedores](https://lorenalresusta.github.io/Mantenimiento-Contenedores/)
- [Bases de datos en la nube](https://lorenalresusta.github.io/BBDD-Nube/)
