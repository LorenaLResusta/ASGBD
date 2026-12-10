#!/usr/bin/env python3
"""Comprueba los enlaces de la web construida: páginas y anclas (#apartado).

Uso:
    hugo build -d public
    python3 tools/comprobar_enlaces.py public/ [WEBS]

- Enlaces internos de ASGBD: se comprueba que existe la página y el apartado.
- Enlaces a otras webs de lorenalresusta.github.io (GBD, BBDD, SAD…): si se indica WEBS, una carpeta
  con esas webs construidas (WEBS/GBD, WEBS/BBDD…), también se comprueban. Para obtenerlas:
      git clone https://github.com/LorenaLResusta/GBD && cd GBD && hugo build -d ../webs/GBD
Devuelve 1 si hay algún enlace roto.
"""
import html
import os
import re
import sys
from urllib.parse import unquote, urlsplit

SITIO = "https://lorenalresusta.github.io/"
BASE = "/ASGBD/"
HREF = re.compile(r'href="([^"]+)"')
ID = re.compile(r'\bid="([^"]+)"')
_ids = {}


def ids_de(fichero):
    if fichero not in _ids:
        with open(fichero, encoding="utf-8") as f:
            _ids[fichero] = {html.unescape(unquote(i)) for i in ID.findall(f.read())}
    return _ids[fichero]


def pagina(raiz, ruta):
    ruta = unquote(ruta).lstrip("/")
    candidato = os.path.join(raiz, ruta)
    if os.path.isdir(candidato):
        candidato = os.path.join(candidato, "index.html")
    return candidato if os.path.isfile(candidato) else None


def comprobar(raiz, origen, ruta, ancla):
    destino = origen if ruta is None else pagina(raiz, ruta)
    if not destino:
        return "página no encontrada"
    if ancla and html.unescape(unquote(ancla)) not in ids_de(destino):
        return "apartado no encontrado"
    return None


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    public = sys.argv[1]
    webs = sys.argv[2] if len(sys.argv) > 2 else None
    rotos, internos, externos, sin_comprobar = [], 0, 0, set()
    for dp, _, fns in os.walk(public):
        for fn in fns:
            if not fn.endswith(".html"):
                continue
            origen = os.path.join(dp, fn)
            with open(origen, encoding="utf-8") as f:
                hrefs = set(HREF.findall(f.read()))
            for href in hrefs:
                href = html.unescape(href)
                if href.startswith(SITIO):
                    resto = href[len(SITIO):]
                    web, _, dentro = resto.partition("/")
                    if web == BASE.strip("/"):
                        href = "/" + resto
                    else:
                        if not webs or not os.path.isdir(os.path.join(webs, web)):
                            sin_comprobar.add(web)
                            continue
                        externos += 1
                        u = urlsplit("/" + dentro)
                        error = comprobar(os.path.join(webs, web), None, u.path or "/", u.fragment)
                        if error:
                            rotos.append((origen, href, error))
                        continue
                u = urlsplit(href)
                if u.scheme or u.netloc or href.startswith(("mailto:", "javascript:")):
                    continue
                if u.path.startswith(BASE):
                    ruta = u.path[len(BASE):]
                elif u.path == "":
                    ruta = None  # solo ancla: la misma página
                else:
                    continue  # rutas relativas de recursos (css, js)
                if u.path.endswith((".css", ".js", ".json", ".xml", ".svg", ".png", ".sql", ".sh", ".zip", ".pdf", ".webmanifest", ".ico")):
                    continue
                internos += 1
                error = comprobar(public, origen, ruta, u.fragment)
                if error:
                    rotos.append((origen, href, error))
    for origen, href, error in sorted(rotos):
        print(f"{os.path.relpath(origen, public)}: {href} ({error})")
    print(f"Enlaces internos comprobados: {internos}. Externos comprobados: {externos}. Rotos: {len(rotos)}.")
    if sin_comprobar:
        print("Webs sin comprobar (falta su carpeta en WEBS): " + ", ".join(sorted(sin_comprobar)))
    sys.exit(1 if rotos else 0)


if __name__ == "__main__":
    main()
