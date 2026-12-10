---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 2 · Prácticas

{{< ra "RA2:a,b,c,d,e,f,g,h" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [2.1 Ciclo de arranque y parada](#práctica-21--ciclo-de-arranque-y-parada) | Guiada | ●○○ | RA2.a |
| [2.2 Red, clientes y cuentas de administración](#práctica-22--red-clientes-y-cuentas-de-administración) | Guiada | ●●○ | RA2.c, d, e |
| [2.3 Una PDB para EduGest](#práctica-23--una-pdb-para-edugest) | Autónoma · *ampliación* | ●●○ | RA2.b, f |
| [2.4 Límites de conexión](#práctica-24--límites-de-conexión) | Autónoma | ●●○ | RA2.g |
| [Proyecto EduGest · Tema 2](#proyecto-edugest--tema-2) | Proyecto · *online* | ●○○ | RA2.h |

> [!IMPORTANT]
> Antes de empezar, haz un **snapshot** del volumen (ver [entorno §6](/guia/entorno#6-snapshots-volver-atrás)).

---

## Práctica 2.1 · Ciclo de arranque y parada

{{< practica num="2.1" tipo="Guiada" duracion="1 sesión" nivel="1" ra="RA2: a" sgbd="Oracle AI Database 26ai Free" entrega="p2.1-arranque.sql + spool" >}}

{{% steps %}}

1. Abre **dos** terminales. En la primera, conéctate como `EDUGEST` y deja una transacción abierta: `UPDATE matricula SET nota_final = nota_final WHERE id_matricula = 1;` (sin `COMMIT`).
2. En la segunda, como `SYS`, prueba `SHUTDOWN TRANSACTIONAL`. ¿Qué pasa? Haz `ROLLBACK` en la primera y observa.
3. Arranca por fases: `STARTUP NOMOUNT`, consulta `v$instance.status`; `ALTER DATABASE MOUNT`, consulta `v$database.open_mode`; `ALTER DATABASE OPEN`.
4. ¿En qué estado queda `FREEPDB1` tras el arranque? Ábrela y usa `SAVE STATE`. Reinicia y compruébalo.
5. Busca en el alert log las líneas de cada paso.

{{% /steps %}}

#### Comprobación

- [ ] Tabla con cada fase, la orden y el valor de `v$instance.status`.
- [ ] Líneas del alert log que lo demuestran.

---

## Práctica 2.2 · Red, clientes y cuentas de administración

{{< practica num="2.2" tipo="Guiada" duracion="2 sesiones" nivel="2" ra="RA2: c, d, e" sgbd="Oracle AI Database 26ai Free · SQLcl · SQL Developer" entrega="p2.2-red.md + config/" >}}

{{% steps %}}

1. **Cuentas.** Cambia las contraseñas de `SYS` y `SYSTEM`, lista las cuentas no mantenidas por Oracle y bloquea las que no se usen. Consulta `v$pwfile_users`.
2. **Listener.** Inspecciona `lsnrctl status` y `listener.ora`. ¿Qué servicios ofrece? ¿En qué puerto?
3. **Cliente.** En tu equipo, crea una carpeta `config/` con un `tnsnames.ora` que tenga dos alias: `EDUGEST` (FREEPDB1) y `ADMINCDB` (FREE). Define `TNS_ADMIN` y conéctate con `sql edugest@EDUGEST`.
4. **SQL Developer.** Crea la conexión con tipo *TNS* usando el mismo fichero. Abre el panel *DBA* (Ver → DBA) y localiza instancia, parámetros y sesiones.
5. **Restricción por IP.** Añade `TCP.VALIDNODE_CHECKING` en el `sqlnet.ora` del servidor, recarga (`lsnrctl reload`) y comprueba que un cliente no invitado recibe `ORA-12537`.

{{% /steps %}}

#### Errores habituales

- Un `tnsnames.ora` con paréntesis desequilibrados da `ORA-12154`: valida con `tnsping EDUGEST`.
- Dejar fuera de `TCP.INVITED_NODES` tu propia IP: te quedas sin acceso remoto (entra con `docker exec`).

{{< conexiones "red-conexiones" >}}

---

## Práctica 2.3 · Una PDB para EduGest

{{< practica num="2.3" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA2: b, f" sgbd="Oracle AI Database 26ai Free" entrega="p2.3-pdb.sql" >}}

1. Crea la PDB `EDUGESTPDB` (teoría §6) con tablespace por defecto `EDUGEST_DATA`, zona horaria `Europe/Madrid` y formato de fecha `DD/MM/YYYY` para las sesiones del esquema (disparador de inicio de sesión o `NLS_DATE_FORMAT` del cliente: justifica cuál).
2. Crea en ella el usuario `EDUGEST` con los [scripts de GBD](/guia/proyecto-edugest#4-scripts-descargables) **sin** indicar tablespace: comprueba que hereda `EDUGEST_DATA`.
3. Convierte `CICLO` en una tabla organizada por índice y justifica si compensa para `MATRICULA`.

---

## Práctica 2.4 · Límites de conexión

{{< practica num="2.4" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA2: g" sgbd="Oracle AI Database 26ai Free" entrega="p2.4-conexiones.sql" >}}

1. Crea el perfil `PF_PERSONAL` con `SESSIONS_PER_USER 2`, `IDLE_TIME 5` y `CONNECT_TIME 480`. Asígnalo a un usuario de prueba.
2. Abre tres sesiones con ese usuario: ¿qué error recibe la tercera?
3. Deja una sesión inactiva 6 minutos y ejecuta una consulta: ¿qué ocurre?
4. Configura `SQLNET.EXPIRE_TIME = 10` y `SQLNET.INBOUND_CONNECT_TIMEOUT = 60` y explica qué problema resuelve cada uno.
5. Consulta `v$resource_limit` y propón un valor de `PROCESSES` para 30 usuarios de secretaría y un servidor de aplicaciones con 20 conexiones.

{{< conexiones "contrasenas-perfiles" >}}

---

## Proyecto EduGest · Tema 2

{{< practica num="P2" tipo="Proyecto" duracion="Trabajo personal" nivel="1" ra="RA2: h" sgbd="Oracle AI Database 26ai Free" entrega="edugest/docs/manual-dba.md (cap. 2) + config/" >}}

Añade al manual el capítulo *Configuración*: arranque y parada del servicio, tabla de parámetros modificados (anterior, nuevo, motivo), ficheros de red, cuentas administrativas y política de contraseñas. Incluye el `PFILE` exportado.
