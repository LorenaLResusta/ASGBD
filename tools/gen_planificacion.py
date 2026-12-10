#!/usr/bin/env python3
"""Genera data/planificacion.json para ASGBD (2 h por semana: 1 presencial y 1 online).

Parte del calendario escolar (festivos y vacaciones) de data/calendario_base.json
y reparte las horas de cada tema entre los días de clase del módulo.

Uso:  python3 tools/gen_planificacion.py
Cambia DIAS_CLASE o REPARTO cuando se conozca el horario definitivo.
"""
import datetime as dt, json, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIAS_CLASE = {1: "presencial", 3: "online"}   # martes presencial, jueves online (SUPOSICIÓN: ajustar al horario real)
REPARTO = [                      # (código, nombre, horas) en orden de impartición
    ("T1", "Instalación del sistema gestor", 9),
    ("T2", "Configuración del sistema gestor", 7),
    ("T3", "Control de acceso", 7),
    ("EV1", "Prueba y revisión de la 1ª evaluación", 2),
    ("T4", "Automatización de tareas", 8),
    ("T5", "Monitorización y optimización", 7),
    ("T6", "Disponibilidad: distribución y replicación", 7),
    ("EV2", "Prueba y revisión de la 2ª evaluación y final", 2),
]
base = json.load(open(f"{R}/data/calendario_base.json", encoding="utf-8"))
no_lectivos = {d["d"]: d for d in base["no_lectivos"]}
inicio = dt.date.fromisoformat(base["inicio"])
pend = [[c, n, h] for c, n, h in REPARTO]
dias, unidades, i, d = [], {}, 0, inicio
while i < len(pend):
    iso = d.isoformat()
    if d.weekday() in DIAS_CLASE:
        trim = 1 if d < dt.date.fromisoformat(base["fin_t1"]) else 2 if d < dt.date.fromisoformat(base["fin_t2"]) else 3
        if iso in no_lectivos:
            x = dict(no_lectivos[iso]); x["t"] = trim; dias.append(x)
        else:
            c = pend[i][0]
            dias.append({"d": iso, "k": "lectivo", "u": c, "t": trim, "g": c, "m": DIAS_CLASE[d.weekday()]})
            u = unidades.setdefault(c, {"c": c, "n": pend[i][1], "h": 0, "ini": iso, "fin": iso})
            u["h"] += 1; u["fin"] = iso
            pend[i][2] -= 1
            if pend[i][2] == 0:
                i += 1
    d += dt.timedelta(days=1)
total = sum(u["h"] for u in unidades.values())
fin = dias[-1]["d"]
hitos = [{"d": base["inicio"], "n": "Inicio del curso"}]
for u in unidades.values():
    if u["c"].startswith("EV"):
        hitos.append({"d": u["ini"], "n": f'{u["n"]} ({u["ini"][8:]}/{u["ini"][5:7]} a {u["fin"][8:]}/{u["fin"][5:7]})'})
hitos.append({"d": fin, "n": f"Fin de las clases del módulo ({total} h)"})
json.dump({"unidades": list(unidades.values()), "dias": dias, "hitos": hitos},
          open(f"{R}/data/planificacion.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
for u in unidades.values():
    print(f'{u["c"]:4} {u["h"]:3} h  {u["ini"]} → {u["fin"]}  {u["n"]}')
print("Total:", total, "h · fin", fin)
