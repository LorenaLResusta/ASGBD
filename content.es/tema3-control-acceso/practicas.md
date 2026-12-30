---
title: "Prácticas"
weight: 20
bookToc: true
---

# Tema 3 · Prácticas

{{< ra "RA3:a,b,c,d,e,f,g,h" >}}

> [!NOTE]
> **Con 2 horas semanales (1 presencial y 1 online)** las prácticas guiadas se hacen en la sesión **presencial**; la sesión **online** es para la teoría, la autoevaluación y las prácticas marcadas como *online*. Las marcadas como **ampliación** son opcionales: para quien quiera profundizar o subir nota.

| Práctica | Tipo | Nivel | CE principales |
|---|---|---|---|
| [3.1 Matriz de permisos y vistas](#práctica-31--matriz-de-permisos-y-vistas) | Guiada | ●○○ | RA3.a, d |
| [3.2 Sinónimos](#práctica-32--sinónimos) | Guiada | ●○○ | RA3.b |
| [3.3 Roles y usuarios del instituto](#práctica-33--roles-y-usuarios-del-instituto) | Guiada | ●●○ | RA3.c, e, f, g |
| [3.4 Auditoría de notas y revisión de seguridad](#práctica-34--auditoría-de-notas-y-revisión-de-seguridad) | Autónoma · *online* | ●●○ | RA3.h |
| [3.5 Reto: tutoría](#práctica-35--reto-tutoría) | Reto · *ampliación* | ●●● | RA3.a, e, g |
| [Proyecto EduGest · Tema 3](#proyecto-edugest--tema-3) | Proyecto | ●●○ | RA3.a–h |

---

## Práctica 3.1 · Matriz de permisos y vistas

{{< practica num="3.1" tipo="Guiada" duracion="1 sesión" nivel="1" ra="RA3: a, d" sgbd="Oracle AI Database 26ai Free" entrega="p3.1-vistas.sql + matriz.md" >}}

{{% steps %}}

1. Copia la matriz de permisos de la teoría y añade una fila para `IMPARTE` y otra para `PROFESOR`. Indica para cada celda si el privilegio es de sistema, de objeto o de columna.
2. Ejecuta las secciones 1 y 2 de {{< recurso "sql/asgbd_10_seguridad.sql" >}} y explica qué hace `cuenta_profesor`.
3. Conectado como `SYSTEM`, simula a un profesor: `ALTER SESSION SET CURRENT_SCHEMA = edugest;` no basta, ¿por qué? (pista: `SESSION_USER`).
4. Consulta `dba_updatable_columns` de `v_prof_mis_matriculas`. ¿Qué columnas son actualizables y por qué?

{{% /steps %}}

{{< conexiones "vistas-sinonimos" >}}

---

## Práctica 3.2 · Sinónimos

{{< practica num="3.2" tipo="Guiada" duracion="1 sesión" nivel="1" ra="RA3: b" sgbd="Oracle AI Database 26ai Free" entrega="p3.2-sinonimos.sql" >}}

1. Crea los sinónimos públicos del script y un sinónimo **privado** `alumnos` para `sec_ana`.
2. Demuestra con una sesión de `prof_marta` que el sinónimo sin privilegio da `ORA-00942`.
3. Cambia `estadisticas` para que apunte a una vista nueva `v_dir_estadisticas_2027` **sin** que dirección cambie su consulta.

---

## Práctica 3.3 · Roles y usuarios del instituto

{{< practica num="3.3" tipo="Guiada" duracion="2 sesiones" nivel="2" ra="RA3: c, e, f, g" sgbd="Oracle AI Database 26ai Free" entrega="p3.3-roles.sql + evidencias" >}}

{{% steps %}}

1. Ejecuta las secciones 4 a 6 del script. Conéctate con cada usuario y cambia la contraseña cuando lo pida.
2. Para cada usuario, prueba **una sentencia permitida y una prohibida** y guarda el error (`ORA-01031`, `ORA-00942`, `ORA-01045`).
3. `prof_marta` pone un 7,5 a una matrícula suya. Intenta ponerlo en otra que no sea suya: ¿qué ocurre?
4. Desagrupa: quita a `rol_profesorado` el `INSERT` sobre faltas. ¿Afecta a sesiones ya abiertas?
5. Retira `rol_profesorado` a `prof_jorge` y bloquea su cuenta. Elimina `prof_jorge` y explica si hace falta `CASCADE`.

{{% /steps %}}

{{< ilustra id="t3-p-capas" alt="Orden de trabajo de la práctica: crear usuario, crear rol, dar permisos al rol, dar el rol al usuario y probar conectándose como ese usuario." pie="Se prueba siempre entrando como el usuario, no como administrador." >}}

#### Comprobación

- [ ] Tabla usuario × sentencia × resultado esperado × resultado obtenido.
- [ ] `SELECT * FROM session_roles;` de cada usuario.

{{< conexiones "usuarios-privilegios" >}}

---

## Práctica 3.4 · Auditoría de notas y revisión de seguridad

{{< practica num="3.4" tipo="Autónoma" duracion="1 sesión" nivel="2" ra="RA3: h" sgbd="Oracle AI Database 26ai Free" entrega="p3.4-auditoria.md" >}}

1. Activa la política `ap_edugest_notas`, haz tres cambios de nota con usuarios distintos y obtén el informe de `unified_audit_trail`.
2. Provoca seis inicios de sesión fallidos con `sec_ana`: ¿qué estado tiene la cuenta? ¿Dónde queda registrado?
3. Recorre la lista de comprobación del §8.2 de la teoría con consultas al diccionario y entrega el resultado.

{{< conexiones "auditoria" >}}

---

## Práctica 3.5 · Reto: tutoría

{{< practica num="3.5" tipo="Reto" duracion="Trabajo personal" nivel="3" ra="RA3: a, e, g" sgbd="Oracle AI Database 26ai Free" entrega="p3.5-tutoria.sql" >}}

Los **tutores** (columna `grupo.id_tutor`) necesitan ver las faltas de **todo su grupo** en cualquier módulo y justificarlas, pero no cambiar notas. Diseña la vista, el rol y la asignación para que un profesor que además es tutor tenga los dos roles, y demuestra que un profesor que no es tutor no ve nada.

---

## Proyecto EduGest · Tema 3

{{< practica num="P3" tipo="Proyecto" duracion="Trabajo personal" nivel="2" ra="RA3: a, b, c, d, e, f, g, h" sgbd="Oracle AI Database 26ai Free" entrega="edugest/10_seguridad.sql + manual (cap. 3)" >}}

Adapta el script del tema a tu EduGest (incluyendo el reto 3.5) y añade al manual del DBA la matriz de permisos, el procedimiento de alta y baja de personal y cómo revisar la auditoría.
