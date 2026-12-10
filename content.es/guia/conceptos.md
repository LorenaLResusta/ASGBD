---
title: "Mapa de conceptos"
weight: 5
---

# Mapa de conceptos

Lo que administras en ASGBD ya lo has visto, o lo verás, desde otro punto de vista en otros módulos: **diseñar y consultar** la base de datos en [GBD](https://lorenalresusta.github.io/GBD/) (1º ASIR) o en [BBDD](https://lorenalresusta.github.io/BBDD/) (1º DAM y DAW), **protegerla** en [SAD](https://lorenalresusta.github.io/Seguridad-y-Alta-Disponibilidad/), **usarla desde una aplicación** en [IAW](https://lorenalresusta.github.io/IAW/) y **llevarla a contenedores y a la nube** en los cursos de [Docker](https://lorenalresusta.github.io/Docker/), [Kubernetes](https://lorenalresusta.github.io/Kubernetes/) y los cursos de especialización.

Esta página reúne cada concepto con los apartados concretos donde se trabaja. Los mismos recuadros **🔗 Conexiones** aparecen dentro de la teoría y las prácticas, junto al apartado al que se refieren, y cada tema tiene un resumen de sus conceptos en su portada.

> **Cómo usarlo.** Antes de empezar un apartado, abre el enlace de GBD o BBDD para repasar lo que ya sabes. Al terminarlo, mira los enlaces de SAD, IAW o los cursos de contenedores para ver dónde vuelve a aparecer.

La tabla indica cuántos apartados enlazados hay de cada concepto en cada módulo. Pulsa un concepto para ir a su recuadro.

{{< mapa-conceptos >}}

## Cómo se mantiene este mapa

Los enlaces se guardan en `data/conexiones.yaml` (un único fichero para todo el sitio). Para enlazar un concepto nuevo:

1. Añádelo a `conceptos` con sus enlaces de ASGBD (`asgbd`) y de otros módulos (`fuera`).
2. Pon `{{</* conexiones "id-del-concepto" */>}}` en el apartado de teoría o de prácticas que corresponda.
3. Construye el sitio y comprueba los enlaces con `python3 tools/comprobar_enlaces.py public/`. Si la ruta interna de ASGBD no existe, Hugo detiene la construcción.
