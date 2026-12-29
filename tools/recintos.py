"""Recintos dibujados con letras y misiones cortas (ADR 0111). Los coloca tools/planos_zona.py.

Cada letra es una casilla de 40. `#` muro, `D` y `d` puertas; el resto se explica en
tools/misiones/uno.py. Los textos y los planos de las misiones están en tools/misiones/.
"""
import collections
import json
import math
import pathlib

from misiones import dos, tres, uno

ROOT = pathlib.Path(__file__).resolve().parent.parent
BOX = 40
DOORS = "Dd"
MISSIONS = {**uno.MISIONES, **dos.MISIONES, **tres.MISIONES}
ART = {"jubilado": "jubilado_hierro"}
BYE = "Sigo a lo mío."

# El recinto del caso de cada zona: aspecto del muro y planta. Las puertas van siempre en el
# mismo sitio de la rejilla de 12 × 10; en las zonas con el hueco a la izquierda se refleja.
ROOMS = {
    "antecamara": ("azulejo", """
######      
#....#      
#....#      
#....#######
#..........d
#..........d
#..........#
#..........#
#..........#
####DDD#####
"""),
    "archivo": ("archivador", """
############
#....#.....#
#....#.....#
#..........#
#..........d
#..........d
#.......##.#
#.......##.#
#..........#
####DDD#####
"""),
    "asamblea": ("telon", """
   ######   
 ###....### 
##........##
#..........#
#..........d
#..........d
#..........#
##........##
 ###....### 
   #DDD##   
"""),
    "atajo": ("seta", """
   ######   
  ##....##  
 ##......## 
##........##
#..........d
#..........d
##........##
 #........# 
 ###....### 
   #DDD##   
"""),
    "camara": ("altavoz", """
    ####    
   ##..##   
  ##....##  
 ##......###
 #.........d
 #.........d
##........##
#..........#
#..........#
####DDD#####
"""),
    "camino": ("diente", """
 ####  #### 
##..####..##
#..........#
#..........#
#..........d
#..........d
#..........#
##........##
 #........# 
 ###DDD#### 
"""),
    "canon": ("roca", """
  #####     
 ##...####  
##.......## 
#.........##
#..........d
#..........d
##.........#
 #........##
 ##......## 
  ##DDD###  
"""),
    "cementerio": ("lapida", """
    ####    
  ###..###  
###......###
#..........#
#.......##.d
#..........d
#..........#
#.......##.#
#..........#
####DDD#####
"""),
    "colmena": ("panal", """
 ####  #### 
##..####..##
#....##....#
#..........#
#..........d
#..........d
#..........#
##........##
 ##......## 
  ##DDD###  
"""),
    "cumbre": ("papel", """
##  ####  ##
#####..#####
#..........#
#..........#
#..........d
#..........d
#..........#
#..........#
#..........#
####DDD#####
"""),
    "desguace": ("chatarra", """
############
#....#.....#
#....#.....#
#..........#
#..........d
#..........d
#..........#
####...#####
   #...#    
   #DDD#    
"""),
    "el_enchufe": ("tubo", """
  ##    ##  
  ##    ##  
############
#..........#
#..........d
#..........d
#..........#
##........##
 #........# 
 ###DDD#### 
"""),
    "encrucijada": ("ladrillo", """
  ########  
 ##......## 
##........##
#..........#
#..........d
#..........d
#..........#
##........##
 ##......## 
  ##DDD###  
"""),
    "gran_cruce": ("obra", """
    ####    
   ##..##   
  ##....##  
 ##......###
##.........d
#..........d
##........##
 #........# 
 ###....### 
   #DDD##   
"""),
    "gran_mercado": ("lona", """
############
#..........#
#..........#
#..........#
#..........d
#..........d
#..........#
#..........#
##........##
 ###DDD#### 
"""),
    "instalacion": ("azulejo", """
  ########  
  #......#  
###......###
#...####...#
#..........d
#..........d
#..........#
#..........#
#..........#
####DDD#####
"""),
    "lonja": ("caja", """
############
#..........#
#..##..##..#
#..........#
#..........d
#..........d
#..........#
#.........##
#.........# 
####DDD#### 
"""),
    "paso": ("ladrillo", """
 ########## 
##........##
#..######..#
#..######..#
#..........d
#..........d
#..........#
##........##
 ##......## 
  ##DDD###  
"""),
    "poligono": ("caja", """
####  ######
#..####....#
#..........#
#..........#
#..........d
#..........d
#..........#
#..........#
#..........#
####DDD#####
"""),
    "sendero": ("seto", """
############
#....##....#
#....##....#
#..........#
#..........d
#..........d
#.......##.#
#.......##.#
#..........#
####DDD#####
"""),
    "taller": ("engranaje", """
 ##  ##  ## 
############
#..........#
#..........#
#..........d
#..........d
#..........#
#..........#
####...#####
   #DDD#    
"""),
    "ultima_ruta": ("hueso", """
####    ####
#..######..#
#..........#
##........##
#..........d
#..........d
##........##
#..........#
#..........#
####DDD#####
"""),
    "valle": ("papel", """
#####       
#...###     
#.....###   
#.......####
#..........d
#..........d
#..........#
#..........#
#..........#
####DDD#####
"""),
}


class Site:
    """Una planta leída: muros, puertas, suelo de dentro y dónde cae cada letra."""

    def __init__(self, drawing, mirror=False):
        rows = drawing.strip("\n").split("\n")
        width = max(len(line) for line in rows)
        rows = [line.ljust(width) for line in rows]
        if mirror:
            rows = [line[::-1] for line in rows]
        self.size = [width * BOX, len(rows) * BOX]
        self.cells = {(x, y): mark for y, line in enumerate(rows) for x, mark in enumerate(line)}
        closed = {at for at, mark in self.cells.items() if mark in "#Dd"}
        outside, queue = set(), collections.deque()
        for x, y in self.cells:
            if (x in (0, width - 1) or y in (0, len(rows) - 1)) and (x, y) not in closed:
                outside.add((x, y))
                queue.append((x, y))
        while queue:
            x, y = queue.popleft()
            for step in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if step in self.cells and step not in closed and step not in outside:
                    outside.add(step)
                    queue.append(step)
        for (x, y), mark in self.cells.items():
            assert mark not in "NX" or (x, y) not in outside, f"{mark} se ha quedado fuera:\n{drawing}"
            assert not (mark == "G" or mark == "K" or mark.islower() and mark != "d") or (x, y) in outside, f"{mark} se ha quedado dentro:\n{drawing}"
        self.walls = rects({at for at, mark in self.cells.items() if mark == "#"}, True)
        self.doors = {mark: rects({at for at, one in self.cells.items() if one == mark}) for mark in DOORS}
        self.inside = rects(set(self.cells) - closed - outside)
        self.marks = {mark: [x * BOX + BOX // 2, y * BOX + BOX // 2]
                      for (x, y), mark in self.cells.items() if mark not in "#Dd. "}
        self.outer = [at for mark, at in self.marks.items() if ((at[0] - BOX // 2) // BOX, (at[1] - BOX // 2) // BOX) in outside]


def rects(cells, thin=False):
    """Rectángulos que cubren las casillas. `thin`: tiras de una casilla, para que cada muro se ordene bien."""
    left, result = set(cells), []
    while left:
        x, y = min(left, key=lambda at: (at[1], at[0]))
        wide = 1
        while (x + wide, y) in left:
            wide += 1
        high = 1
        if not thin or wide == 1:
            while all((x + step, y + high) in left for step in range(wide)) and (
                    not thin or ((x - 1, y + high) not in left and (x + 1, y + high) not in left)):
                high += 1
        left -= {(x + dx, y + dy) for dx in range(wide) for dy in range(high)}
        result.append([x * BOX, y * BOX, wide * BOX, high * BOX])
    return result


def shifted(area, at):
    return [area[0] + at[0], area[1] + at[1], *area[2:]]


def lay_room(zone_id, shape, case, at):
    """Cambia los muros y las puertas del caso por su planta, con la esquina en `at`."""
    skin, drawing = ROOMS[zone_id]
    main, side = case["doors"]
    site = Site(drawing, side["rect"][0] < main["rect"][0])
    shape["walls"] = [shifted(wall, at) for wall in site.walls]
    shape["wall_skin"] = skin
    shape["room_at"] = list(at)
    shape["room_inside"] = [shifted(area, at) for area in site.inside]
    main["rect"], side["rect"] = (shifted(site.doors[mark][0], at) for mark in DOORS)
    for challenge in case["challenges"]:
        if "area" in challenge["goal"]:
            challenge["goal"]["area"] = [at[0] + 120, at[1] + 120, 240, 220]


def cell_of(at):
    return int(at[0] // 20), int(at[1] // 20)


def close_to(cells, at):
    """Se llega a un punto si se puede estar de pie a menos de 60."""
    cx, cy = cell_of(at)
    return any((cx + dx, cy + dy) in cells for dx in range(-2, 3) for dy in range(-2, 3))


def place(zone_id, ground_of, solids, keep_out, busy, homes):
    """Busca sitio a los recintos de las misiones. Devuelve [(misión, planta, esquina)]."""
    result = []
    for mission in MISSIONS[zone_id]:
        site = Site(mission["plano"])
        ground = ground_of(solids + homes, keep_out)
        wide, high = site.size
        taken = [[at[0], at[1], one.size[0], one.size[1]] for _, one, at in result]
        far_from = [[k[0] + k[2] / 2, k[1] + k[3] / 2] for k in keep_out[:1] + taken]
        options = []
        for cx, cy in ground.cells:
            corner = [cx * 20 - wide // 2 // 20 * 20, cy * 20 - high // 2 // 20 * 20]
            area = [corner[0] - 70, corner[1] - 70, wide + 140, high + 140]
            if area[0] < 20 or area[1] < 20 or area[0] + area[2] > ground.size[0] - 20 or area[1] + area[3] > ground.size[1] - 20:
                continue
            if any(area[0] < s[0] + s[2] and s[0] < area[0] + area[2] and area[1] < s[1] + s[3] and s[1] < area[1] + area[3]
                   for s in solids + homes + keep_out):
                continue
            if any(area[0] < b[0] < area[0] + area[2] and area[1] < b[1] < area[1] + area[3] for b in busy):
                continue
            middle = [corner[0] + wide / 2, corner[1] + high / 2]
            options.append((-min(math.dist(middle, other) for other in far_from), corner))
        for _, corner in sorted(options)[::max(1, len(options) // 60)]:
            walls = [shifted(wall, corner) for wall in site.walls + site.doors["D"] + site.doors["d"]]
            after = ground.reached_with(walls)
            if all(cell_of(b) in after for b in busy if ground.is_reached(b)) and all(
                    close_to(after, [corner[0] + at[0], corner[1] + at[1]]) for at in site.outer):
                result.append((mission, site, corner))
                solids = solids + walls
                keep_out = keep_out + [[corner[0] - 40, corner[1] - 40, wide + 80, high + 80]]
                break
        else:
            raise SystemExit(f"{zone_id}: no cabe el recinto de «{mission['nombre']}» ({len(options)} sitios)")
    return result


def art_of(person):
    if "arte" in person:
        return person["arte"]
    return [f"res://art/shared/{ART.get(person['raza'], person['raza'])}.svg", 77, 77]


def option(text, to="", needs=(), without=(), sets=(), **more):
    return {"text": text, "next": to, "requires": list(needs), "forbids": list(without), "sets": list(sets), **more}


def build(mission, site, at):
    """Una misión, en el mismo formato que los casos de data/investigation/."""
    me = f"m_{mission['id']}"
    flag = lambda name: f"{me}_{name}"
    spot = lambda mark: [site.marks[mark][0] + at[0], site.marks[mark][1] + at[1]]
    out = {"enclosures": [], "npcs": [], "evidence": [], "objects": [], "doors": [], "dialogue": {}, "challenges": []}
    out["enclosures"].append({
        "id": me, "skin": mission["muro"], "walls": [shifted(wall, at) for wall in site.walls],
        "inside": [shifted(area, at) for area in site.inside],
    })
    for mark in DOORS:
        for part, area in enumerate(site.doors[mark]):
            out["doors"].append({"id": flag(f"puerta_{mark}{part or ''}"), "rect": shifted(area, at), "flag": flag(mark), "name": mission["nombre"]})

    done = flag("hecha")
    nodes = out["dialogue"]

    def person(role, mark, data, start, later):
        out["npcs"].append({"id": flag(role), "patient": True, "name": data["nombre"], "race": data["raza"], "pos": spot(mark),
                            "dialogue": flag(role), "art": art_of(data), "later": later})
        nodes[flag(role)] = {"speaker": flag(role), "text": data["hola"], "options": start + [option(BYE)]}

    def say(role, name, text, options=None):
        nodes[flag(name)] = {"speaker": flag(role), "text": text, "options": options or [option("Adiós.")]}

    def endings(role, needs):
        choices = []
        for index, end in enumerate(mission["fin"]):
            say(role, f"fin{index}_dicho", end["responde"])
            say(role, f"fin{index}_luego", end["luego"])
            effect = {"mission": me, "standing": end.get("razas", {}), "piece": end.get("pieza", False)}
            choices.append(option(end["digo"], flag(f"fin{index}_dicho"), needs + [flag(n) for n in end.get("pide", [])],
                                  [done], [done, flag(f"fin{index}")], ending=effect))
        return choices

    after = lambda name: [{"requires": [flag(f"fin{i}")], "dialogue": flag(f"fin{i}_{name}")} for i in range(len(mission["fin"]))]
    giver, inner = mission["da"], mission.get("dentro")
    decides = mission["decide"]
    start = [option(giver["pregunta"], flag("da_cuenta"))]
    if decides == "da":
        start = endings("da", [flag("visto")]) + start
    else:
        for index, end in enumerate(mission["fin"]):
            say("da", f"fin{index}_otro", end["otro"])
    person("da", "G", giver, start, after("luego" if decides == "da" else "otro"))
    say("da", "da_cuenta", giver["cuenta"], [option(giver["vale"], sets=[flag("oido")])])

    if inner:
        assert decides == "dentro", me
        person("dentro", "N", inner, [option(inner["pregunta"], flag("dentro_cuenta"))], after("luego"))
        say("dentro", "dentro_cuenta", inner["cuenta"], endings("dentro", []) + [option(inner["vale"])])
    keeper = mission.get("portero")
    if keeper:
        door = flag(keeper["abre"])
        ways = [option(keeper["clave"], flag("portero_pasa"), [flag("oido")], [door], [door])]
        say("portero", "portero_pasa", keeper["responde"])
        if "pieza" in keeper:
            ways.append(option(keeper["pieza"]["digo"], flag("portero_pieza"), [], [door], [door], when=[f"piece:{keeper['pieza']['raza']}"]))
            say("portero", "portero_pieza", keeper["pieza"]["responde"])
        person("portero", "K", keeper, ways, [{"requires": [door], "dialogue": flag("portero_abierto")}])
        say("portero", "portero_abierto", keeper["abierto"])
    if "visto" in mission:
        seen = mission["visto"]
        out["evidence"].append({"id": flag("visto"), "name": seen["nombre"], "pos": spot("X"), "art": seen["arte"],
                                "text": seen["texto"], "observation": seen["ojo"]})
    for mark, thing in mission["cosas"].items():
        needs = [flag(one) for one in thing.get("pide", [])]
        # El texto de lo que falta vale para todo, o va por separado para cada cosa.
        lacks = thing.get("falta", "No pasa nada.")
        if isinstance(lacks, dict):
            lacks = {(flag(key) if key in mission["cosas"] else key): text for key, text in lacks.items()}
        entry = {"id": flag(mark), "name": thing["nombre"], "pos": spot(mark), "art": thing["arte"],
                 "sets": [flag(mark)] + [flag(one) for one in thing.get("pone", [])], "requires": needs, "missing": lacks, "done": thing["hecho"]}
        if "cuando" in thing:
            entry["when"] = thing["cuando"]
        if thing.get("cobra"):
            entry["cost_piece"] = True
        if "ruido" in thing:
            entry["noise"] = thing["ruido"]
        out["objects"].append(entry)
    # Sin haber hablado con quien lo pide, lo que se decide dentro también cuenta.
    out["challenges"].append({"id": me, "name": mission["nombre"], "done": mission["logro"], "ai": mission["ia"],
                              "goal": {"flags": [done]}, "at": spot("G"), "heard": flag("oido")})
    return out


def write(zone_id, placed):
    whole = {}
    for mission, site, at in placed:
        for key, value in build(mission, site, at).items():
            if isinstance(value, list):
                whole.setdefault(key, []).extend(value)
            else:
                whole.setdefault(key, {}).update(value)
    path = ROOT / "data" / "short_missions" / f"{zone_id}.json"
    path.parent.mkdir(exist_ok=True)
    path.write_text(json.dumps(whole, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return f"res://data/short_missions/{zone_id}.json"
