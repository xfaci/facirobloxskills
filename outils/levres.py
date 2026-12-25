"""Bouches calées sur la voix montée. Appelé par « voix.py monter », qui écrit Studio/Lips.lua à côté de Timing.lua.

Les lettres de chaque mot donnent la forme de la bouche (closed, small, mid, wide, round, teeth). Le volume réel de la
voix décide de l’ouverture et referme la bouche dans chaque silence. Le Director fait parler le rig qui porte le nom du
rôle (`who`), ou ceux que `Config.roles` lui donne. Une ligne de script avec `"bouche": false` (pensée, voix hors champ)
ne fait bouger personne.
"""
import array
import re
import wave

MIN = 0.075  # durée minimale d’une forme à l’écran : deux ou trois images
REGLES = [
    (r"eigh|ai|ay|ey(?=e)", [("mid", 1.2), ("teeth", 1.2)]),
    (r"igh|eye|uy|(?<=\b[a-z])y\b", [("wide", 1.4), ("teeth", 1)]),
    (r"oi|oy", [("round", 1.4), ("teeth", 1)]),
    (r"ou(?!r)|ow", [("wide", 1.2), ("round", 1.2)]),
    (r"ee|ea|ie|y\b", [("teeth", 2)]),
    (r"oo|oa|o|u|wh?|qu", [("round", 2)]),
    (r"a|e(?=r)", [("wide", 2)]),
    (r"e", [("mid", 1.8)]),
    (r"i|y", [("teeth", 1.6)]),
    (r"m+|b+|p(?!h)p?", [("closed", .9)]),
    (r"ph|f+|v", [("small", .8)]),
    (r"sh|ch|th|[a-z]", [("small", .6)]),
]
REGLES = [(re.compile(motif), formes) for motif, formes in REGLES]


def formes(mot):
    """Les formes d’un mot anglais, avec leur poids dans la durée du mot."""
    w = re.sub(r"[^a-z]", "", mot.lower().replace("’", "'").replace("'ve", "v").replace("'s", "s"))
    w = re.sub(r"(?<=[aeiouy][bcdfgklmnprstvz])e(d|s)?$", lambda m: m[1] or "", w) or w
    sortie, i = [], 0
    while i < len(w):
        for motif, f in REGLES:
            m = motif.match(w, i)
            if m and m.end() > i:
                sortie += f
                i = m.end()
                break
        else:
            i += 1
    return sortie


def volume(chemin, pas=0.01):
    """Niveau de la voix par tranche de 10 ms."""
    with wave.open(str(chemin)) as w:
        code = {2: "h", 4: "i"}[w.getsampwidth()]
        x = array.array(code, w.readframes(w.getnframes()))[::w.getnchannels()]
        n = max(1, round(w.getframerate() * pas))
    return [(sum(v * v for v in x[i:i + n]) / n) ** 0.5 for i in range(0, len(x) - n + 1, n)], pas


def centile(valeurs, p):
    v = sorted(valeurs)
    if not v:
        return 0.0
    k = (len(v) - 1) * p / 100
    bas = int(k)
    haut = min(bas + 1, len(v) - 1)
    return v[bas] + (v[haut] - v[bas]) * (k - bas)


def piste(ligne, niveaux, pas):
    """[[début, fin, forme], ...] pour une ligne : {"start", "end", "words": [{"word", "start", "end"}]}."""
    def fort(a, b):
        i = int(a / pas)
        return max(niveaux[i:max(i + 1, int(b / pas))], default=0)

    haut = centile(niveaux[int(ligne["start"] / pas):int(ligne["end"] / pas) + 1], 92) + 1e-9
    suite = []
    for w in ligne["words"]:
        u = formes(w["word"])
        d = w["end"] - w["start"]
        while len(u) > 1 and d / len(u) < MIN:  # trop rapide : les sons faibles sautent, les lèvres se touchent encore sur m, b, p
            u.pop(min(range(len(u)), key=lambda k: u[k][1] + (.35 if u[k][0] == "closed" else 0)))
        t, total = w["start"], sum(x[1] for x in u)
        for forme, poids in u:
            suite.append([t, t + d * poids / total, forme])
            t += d * poids / total
    sortie = []
    for a, b, s in suite:
        v = fort(a, b) / haut
        if s != "closed":
            if v < .06:
                s = "closed"
            elif v < .3:
                s = {"wide": "small", "mid": "small", "teeth": "small"}.get(s, s)
            elif s == "wide" and v < .62:
                s = "mid"
        if sortie and a - sortie[-1][1] > .1:
            sortie.append([sortie[-1][1], a, "closed"])
        if sortie and sortie[-1][2] == s:
            sortie[-1][1] = b
        else:
            sortie.append([a, b, s])
    fin = []
    for a, b, s in sortie:
        if b - a > .3 and s in ("wide", "round", "teeth"):  # une longue voyelle respire : à moitié refermée vers la fin
            coupe = a + (b - a) * .62
            fin += [[a, coupe, s], [coupe, b, "small" if s == "teeth" else "mid" if s == "wide" else "round"]]
        elif fin and b - a < MIN * .8 and s != "closed":
            fin[-1][1] = b
        elif fin and fin[-1][2] == s and a - fin[-1][1] < .01:
            fin[-1][1] = b
        else:
            fin.append([a, b, s])
    return fin


def ecrire(lignes, voix, sortie):
    """lignes : [{"who", "text", "start", "end", "words"}]. Écrit le module Lips et renvoie (lignes, formes)."""
    niveaux, pas = volume(voix)
    rangs, n = [], 0
    for l in lignes:
        f = piste(l, niveaux, pas) if l["words"] else []
        if not f:
            continue
        n += len(f)
        formes_lua = ", ".join(f'{max(a - .03, 0):.3f}, "{s}"' for a, _, s in f)
        texte = " ".join(str(l.get("text", "")).split())
        qui = str(l["who"]).replace("\\", "").replace('"', "")
        rangs.append(f'\t{{{max(l["start"] - .03, 0):.3f}, {f[-1][1] + .02:.3f}, "{qui}", {{{formes_lua}}}}},   -- {texte}')
    entete = '-- Mouths on the voice, written by "outils/voix.py monter": {start, end, who, {time, shape, time, shape...}}'
    sortie.write_text("\n".join([entete, "return {"] + rangs + ["}", ""]), encoding="utf-8")
    return len(rangs), n
