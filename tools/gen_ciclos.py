#!/usr/bin/env python3
"""ASGBD · Genera el mapa de los ciclos (ASIR, DAM y DAW) a partir de data/ciclos.yaml.

Escribe dos versiones con los mismos diagramas Mermaid:
  content.es/guia/ciclos.md  página de la web (shortcode mermaid de hugo-book, nodos con enlace)
  docs/ciclos.md             versión para leer en GitHub (bloques ```mermaid, sin clics)
"""
import os, textwrap, yaml

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
D = yaml.safe_load(open(f'{R}/data/ciclos.yaml', encoding='utf-8'))
TR, ESP = D['transversales'], D['especializacion']

# Colores legibles en modo claro y oscuro (texto oscuro sobre relleno claro).
CLASES = '''  classDef ciclo fill:#1e3a8a,stroke:#1e3a8a,color:#fff,font-weight:bold
  classDef mod fill:#f1f5f9,stroke:#64748b,color:#0f172a
  classDef propio fill:#dbeafe,stroke:#2563eb,stroke-width:2px,color:#0f172a
  classDef bd fill:#fde68a,stroke:#b45309,stroke-width:2px,color:#0f172a
  classDef aqui fill:#fbbf24,stroke:#7c2d12,stroke-width:4px,color:#0f172a
  classDef trans fill:#f8fafc,stroke:#94a3b8,stroke-dasharray:4 3,color:#334155
  classDef esp fill:#dcfce7,stroke:#15803d,color:#0f172a'''


def etiqueta(m):
    nombre = '<br/>'.join(textwrap.wrap(m['nombre'], 24))
    cab = f"<b>{m['sigla']}</b>" + (f" · {m['codigo']}" if m.get('codigo') else '')
    return f'"{cab}<br/>{nombre}"'


def clase(m):
    return 'aqui' if m.get('aqui') else 'bd' if m.get('bd') else 'propio' if m.get('url') else 'mod'


def mermaid(c, clics):
    p = c['id']
    L = ['%%{init: {"fontFamily": "system-ui, -apple-system, Segoe UI, Roboto, sans-serif", "flowchart": {"wrappingWidth": 260, "padding": 12}}}%%', 'flowchart LR', f'  {p}(("<b>{c["sigla"]}</b><br/>2 cursos")):::ciclo']
    clic = []
    for curso, mods, extra in (('1.º curso', c['primero'], ['ing', 'ipe1', 'pi1']),
                               ('2.º curso', c['segundo'], ['dig', 'sos', 'ipe2', 'opt', 'pi2', 'fe'])):
        g = f'{p}_{curso[0]}'
        L.append(f'  subgraph {g}["{curso}"]')
        for m in mods:
            L.append(f'    {p}_{m["id"]}[{etiqueta(m)}]:::{clase(m)}')
            if m.get('url'):
                clic.append(f'  click {p}_{m["id"]} "{m["url"]}" "{m["nombre"]}"')
        L.append(f'    {g}_t["<i>Transversales</i><br/>' + ' · '.join(TR[t]['sigla'] for t in extra) + '"]:::trans')
        L.append('  end')
    L.append(f'  subgraph {p}_e["Después del ciclo"]')
    for i, m in enumerate(ESP):
        L.append(f'    {p}_e{i}["{m["sigla"]}"]:::{"bd" if m.get("bd") else "esp"}')
        clic.append(f'  click {p}_e{i} "{m["url"]}" "{m["nombre"]}"')
    L.append('  end')
    L += [f'  {p} --- {p}_1', f'  {p}_2 ==> {p}_e']
    segundo = {m['id'] for m in c['segundo']}
    for a, b, txt in c['rel']:
        flecha = '-.->' if a in segundo else '-->'
        L.append(f'  {p}_{a} {flecha}|{txt}| {p}_{b}')
    L.append(CLASES)
    return '\n'.join(L + (clic if clics else []))


def enlace(m):
    return f"[{m['sigla']}]({m['url']})" if m.get('url') else m['sigla']


def tabla(c):
    todos = {m['id']: m for m in c['primero'] + c['segundo']}
    filas = ['| Curso | Módulo | Código | Se relaciona con | Apuntes |', '|---|---|:-:|---|---|']
    for curso, mods in (('1.º', c['primero']), ('2.º', c['segundo'])):
        for m in mods:
            rel = [f"{todos[b]['sigla']} ({t})" for a, b, t in c['rel'] if a == m['id']]
            apuntes = f"[{m['sigla']}]({m['url']})" if m.get('url') else ''
            nombre = f"**{m['nombre']}**" if m.get('bd') else m['nombre']
            filas.append(f"| {curso} | {nombre} | {m['codigo']} | {', '.join(rel) or '—'} | {apuntes} |")
    return '\n'.join(filas)


INTRO = '''Cada ciclo de grado superior de informática se cursa en **dos años**. El mapa de cada ciclo muestra sus módulos de **1.º** y de **2.º**, qué se lleva de un módulo a otro (flechas) y cómo se sigue después con los cursos de especialización.

**Cómo leer los mapas**

- Recuadro **amarillo**: módulo de bases de datos (GBD, BBDD, ASGBD y Bases de datos en la nube). El de borde grueso es **este módulo, ASGBD**.
- Recuadro **azul**: módulo con apuntes propios en esta red de asignaturas.{clic}
- Flecha continua: lo que se aprende en 1.º y se usa en 2.º. Flecha **punteada**: relación entre módulos del mismo curso.
- Recuadro de trazo discontinuo: módulos **transversales**, comunes a los tres ciclos.

El reparto por cursos es el de los planes de la LO 3/2022 en la Comunitat Valenciana. Los códigos son los del real decreto de cada título. El módulo optativo lo elige cada centro.'''

TRANSV = '''## Módulos comunes a los tres ciclos

| Curso | Módulo |
|---|---|
''' + '\n'.join(f"| {'1.º' if k in ('ing', 'ipe1', 'pi1') else '2.º'} | {enlace(dict(v, sigla=v['nombre']))} |"
                for k, v in TR.items()) + '''

## Después del ciclo

Los tres ciclos dan acceso a los cursos de especialización. Estos son los que tienen apuntes en la red:

''' + '\n'.join(f"- [{m['nombre']}]({m['url']})" for m in ESP)


def pagina(web):
    out = []
    if web:
        out.append('---\ntitle: "Mapa de los ciclos"\nweight: 6\n---\n\n# Mapa de los ciclos: ASIR, DAM y DAW\n')
    else:
        out.append('# Mapa de los ciclos: ASIR, DAM y DAW\n\n> Generado por `tools/gen_ciclos.py` a partir de `data/ciclos.yaml`. '
                   'En la web ([guía › Mapa de los ciclos](https://lorenalresusta.github.io/ASGBD/guia/ciclos/)) los módulos de los mapas son enlaces.\n')
    out.append(INTRO.format(clic=' Pulsa sobre él para abrir sus apuntes.' if web else ''))
    out.append('\n**Ir a:** ' + ' · '.join(f"[{c['sigla']}](#{c['id']})" for c in D['ciclos']) + '\n')
    for c in D['ciclos']:
        ancla = ' {#' + c['id'] + '}' if web else f'\n\n<a id="{c["id"]}"></a>'
        out.append(f"## {c['sigla']} · {c['nombre']}{ancla}\n")
        out.append(f"{c['rd']}. Portal del ciclo: <{c['portal']}>\n")
        g = mermaid(c, web)
        out.append(f'{{{{< mermaid >}}}}\n{g}\n{{{{< /mermaid >}}}}\n' if web else f'```mermaid\n{g}\n```\n')
        out.append(tabla(c) + '\n')
    out.append(TRANSV + '\n')
    return '\n'.join(out)


if __name__ == '__main__':
    os.makedirs(f'{R}/docs', exist_ok=True)
    for ruta, web in ((f'{R}/content.es/guia/ciclos.md', True), (f'{R}/docs/ciclos.md', False)):
        open(ruta, 'w', encoding='utf-8').write(pagina(web))
        print('escrito', os.path.relpath(ruta, R))
