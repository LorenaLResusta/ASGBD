---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 1 · Prácticas

{{< ra "RA1:a,b,c,d,e,f,g,h,i,j" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [1.1 Comparativa y selección de gestor](#práctica-11--comparativa-y-selección-de-gestor) | Autónoma · *online* | ●○○ | RA1.a, b, c |
| [1.2 Instalación en contenedor documentada](#práctica-12--instalación-en-contenedor-documentada) | Guiada | ●○○ | RA1.d, e, f, g, j |
| [1.3 Instalación en Oracle Linux](#práctica-13--instalación-en-oracle-linux) | Guiada · *ampliación* | ●●○ | RA1.d, e, f, g |
| [1.4 Incidencias provocadas](#práctica-14--incidencias-provocadas) | Reto | ●●○ | RA1.h, i |
| [Proyecto EduGest · Tema 1](#proyecto-edugest--tema-1) | Proyecto | ●○○ | RA1.f, g, j |

---

## Práctica 1.1 · Comparativa y selección de gestor

{{< practica num="1.1" tipo="Autónoma" duracion="Trabajo personal" nivel="1" ra="RA1: a, b, c" sgbd="Documentación oficial de cada gestor" entrega="p1.1-seleccion.md" >}}

#### Contexto

Tres clientes piden consejo: (1) la **secretaría de un instituto** (EduGest, 600 alumnos, 30 usuarios a la vez, presupuesto cero); (2) una **tienda online** con picos de 2 000 pedidos por hora y que no puede parar; (3) una **app móvil** que guarda los datos en el propio teléfono.

#### Enunciado

1. Dibuja (Mermaid o draw.io) los elementos de un SGBD y explica en una frase la función de cada uno, usando los nombres de Oracle (instancia, SGA, PGA, procesos, ficheros).
2. Elabora una tabla comparativa de **cuatro** gestores (Oracle, PostgreSQL, MySQL/MariaDB y SQL Server) con: licencia y ediciones, sistemas operativos, herramientas de alta disponibilidad, lenguaje procedimental y límites de la edición gratuita.
3. Recomienda un gestor para cada cliente justificándolo con al menos tres criterios del §2.1 de la teoría.

#### Comprobación

- [ ] Cada fila de la tabla cita la fuente (documentación oficial) de la que sale el dato.
- [ ] Las tres recomendaciones son distintas o, si coinciden, se justifica por qué.

{{< conexiones "eleccion-sgbd" >}}

---

## Práctica 1.2 · Instalación en contenedor documentada

{{< practica num="1.2" tipo="Guiada" duracion="2 sesiones" nivel="1" ra="RA1: d, e, f, g, j" sgbd="Oracle AI Database 26ai Free · Docker" entrega="p1.2-instalacion.md + evidencias/" >}}

#### Objetivo

Instalar Oracle en un contenedor **comprobando requisitos** y dejando un documento que otra persona pueda seguir.

#### Desarrollo

{{% steps %}}

1. **Requisitos del equipo anfitrión.** Anota sistema operativo, RAM, núcleos y espacio libre (`systeminfo` en Windows, `free -h`, `nproc` y `df -h` en Linux). Comprueba la versión de Docker: `docker version`.

2. **Software necesario.** Indica qué imagen vas a usar y de qué registro, y descárgala:

    ```bash
    docker pull container-registry.oracle.com/database/free:latest
    docker image inspect container-registry.oracle.com/database/free:latest --format '{{.Created}} {{.Size}}'
    ```

3. **Instalación.** Crea el contenedor con volumen y contraseña (ver [entorno](/guia/entorno)). Mide cuánto tarda en aparecer `DATABASE IS READY TO USE!`.

4. **Exploración.** Entra en el contenedor y localiza cada elemento de la teoría:

    ```bash
    docker exec -it oracle26ai bash
    echo $ORACLE_BASE $ORACLE_HOME $ORACLE_SID
    ps -ef | grep ora_ | grep -v grep | wc -l
    ls -lh /opt/oracle/oradata/FREE/
    ```

    ```sql
    -- sqlplus / as sysdba
    SELECT name FROM v$controlfile;
    SELECT group#, member FROM v$logfile;
    SELECT file_name, tablespace_name, bytes/1024/1024 mb FROM cdb_data_files;
    SELECT name, value FROM v$diag_info WHERE name = 'Diag Trace';
    ```

5. **Verificación.** Ejecuta las consultas del §6 de la teoría y `lsnrctl status`.

{{% /steps %}}

#### Comprobación

- [ ] El documento recoge requisitos, órdenes, rutas, versión e incidencias.
- [ ] `v$instance.status = 'OPEN'` y `FREEPDB1` está en `READ WRITE`.
- [ ] Otra persona del grupo ha seguido tu documento y ha obtenido el mismo resultado.

#### Errores habituales

- Copiar órdenes con `\` en PowerShell: usa una sola línea o el carácter `` ` ``.
- Documentar "de memoria" al final: escribe el documento **mientras** instalas.

{{< conexiones "oracle-contenedor" >}}

---

## Práctica 1.3 · Instalación en Oracle Linux

{{< practica num="1.3" tipo="Guiada" duracion="2 sesiones" nivel="2" ra="RA1: d, e, f, g" sgbd="Oracle Linux 8 (VM) · Oracle AI Database 26ai Free RPM" entrega="p1.3-instalacion-rpm.md" >}}

#### Contexto

El contenedor esconde la preparación del sistema operativo. En un servidor real la haces tú.

#### Desarrollo

{{% steps %}}

1. Crea una VM con Oracle Linux 8 (2 CPU, 4 GB de RAM, 4 GB de swap, 30 GB de disco).
2. Instala el paquete de preinstalación y **documenta qué cambia**: compara antes y después `id oracle`, `sysctl kernel.shmmax` y `cat /etc/security/limits.d/*oracle*`.
3. Descarga el RPM de Oracle AI Database Free para tu versión de Linux e instálalo con `dnf localinstall`.
4. Ejecuta `/etc/init.d/oracle-free-26ai configure`, configura las variables de entorno del usuario `oracle` en `~/.bash_profile` y conéctate con `sqlplus / as sysdba`.
5. Habilita el arranque automático (`systemctl enable oracle-free-26ai`) y reinicia la VM para probarlo.

{{% /steps %}}

#### Comprobación

- [ ] Tras reiniciar la VM, `lsnrctl status` muestra `FREEPDB1` sin intervención manual.
- [ ] El documento explica qué hace el paquete *preinstall* y por qué es necesario.

#### Ampliación

Compara en una tabla la instalación en contenedor y en VM: tiempo, control, facilidad para repetirla y para actualizarla.

---

## Práctica 1.4 · Incidencias provocadas

{{< practica num="1.4" tipo="Reto" duracion="1 sesión" nivel="2" ra="RA1: h, i" sgbd="Oracle AI Database 26ai Free · Docker" entrega="p1.4-incidencias.md" >}}

#### Enunciado

Tu compañero o compañera provoca **una** de estas averías en tu contenedor sin decirte cuál. Tienes que diagnosticarla **solo con los registros** (`docker logs`, alert log, `adrci`, `lsnrctl`, `oerr`) y resolverla.

| Avería | Cómo se provoca |
|---|---|
| Memoria insuficiente | Crear el contenedor con `--memory=1g` |
| Puerto ocupado | Arrancar otro servicio en el 1521 antes que Oracle |
| Listener parado | `lsnrctl stop` dentro del contenedor |
| PDB cerrada | `ALTER PLUGGABLE DATABASE freepdb1 CLOSE;` |
| Volumen sin permisos | Montar una carpeta del anfitrión sin permisos para el usuario `oracle` |

#### Comprobación

- [ ] Para cada incidencia: síntoma, registro consultado (con la línea exacta), causa y solución.

{{< conexiones "registros-errores" >}}

---

## Proyecto EduGest · Tema 1

{{< practica num="P1" tipo="Proyecto" duracion="1 sesión" nivel="1" ra="RA1: f, g, j" sgbd="Oracle AI Database 26ai Free" entrega="edugest/docs/manual-dba.md (cap. 1)" >}}

1. Crea el contenedor definitivo del curso, `oracle26ai`, con volumen.
2. Carga EduGest con los [scripts de GBD](/guia/proyecto-edugest#4-scripts-descargables) y comprueba los recuentos.
3. Empieza el **manual del DBA** de EduGest: capítulo 1, *Instalación*, con lo aprendido en las prácticas 1.2 y 1.4.
