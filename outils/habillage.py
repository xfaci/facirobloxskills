"""Habillage Faci à 1080 × 1920, sur l’horloge de la voix montée."""
import re
from functools import lru_cache
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
RED = "#EC1C24"
FONT = Path(__file__).resolve().parents[1] / "assets/Montserrat-ExtraBold.ttf"


@lru_cache(maxsize=128)
def font(size):
    return ImageFont.truetype(str(FONT), size)


def lettering(text, size, color, stroke, max_width):
    while size > 12 and font(size).getlength(text) + 2 * stroke > max_width:
        size -= 2
    face = font(size)
    left, top, right, bottom = face.getbbox(text, stroke_width=stroke)
    img = Image.new("RGBA", (right-left+12, bottom-top+15))
    draw = ImageDraw.Draw(img)
    draw.text((5-left, 8-top), text, font=face, fill="#00000099", stroke_fill="#00000099", stroke_width=stroke)
    draw.text((-left, -top), text, font=face, fill=color, stroke_fill="black", stroke_width=stroke)
    return img


# Sous-titres par groupes ("subtitles": "groups" dans habillage.json) : deux à quatre mots à la fois, avec leur ponctuation,
# sur une ou deux rangées. 800 px de large : le texte reste à l’écart des boutons de TikTok, à droite.
GROUP_PT, GROUP_WIDTH, GROUP_Y = 84, 800, 0.68
FAIBLES = {"a", "an", "the", "to", "of", "in", "on", "at", "by", "my", "your", "his", "her", "and", "or", "but", "so",
           "i", "we", "he", "she", "it", "you", "they", "is", "are", "was", "were", "it's", "that's", "i'm", "you're",
           "for", "with", "every", "when", "if"}  # un groupe ne finit pas sur l’un de ces mots s’il peut l’éviter


def group_rows(words, size=GROUP_PT):
    """Une rangée si elle tient, sinon deux rangées coupées à un endroit naturel. None si deux rangées sont trop larges."""
    large = lambda ws: font(size).getlength(" ".join(ws))
    if large(words) <= GROUP_WIDTH:
        return (tuple(words),)
    paires = [(tuple(words[:k]), tuple(words[k:])) for k in range(1, len(words))]
    return min((p for p in paires if max(map(large, p)) <= GROUP_WIDTH), default=None,
               key=lambda p: max(map(large, p)) + 160 * (p[0][-1].casefold() in FAIBLES))


def split_groups(words):
    """words : [(texte, début, fin)] d’une réplique. Jamais à cheval sur une fin de phrase ou une pause, puis les coupes les plus naturelles."""
    morceaux, morceau = [], []
    for i, mot in enumerate(words):
        morceau.append(mot)
        if i + 1 == len(words) or re.search(r"[.?!…:;][\"”’']?$", mot[0]) or words[i + 1][1] - mot[2] > 0.4:
            morceaux.append(morceau)
            morceau = []
    groupes = []
    for part in morceaux:
        n = len(part)
        best = [(0.0, 0)] + [(float("inf"), 0)] * n
        for j in range(1, n + 1):
            for i in range(max(0, j - 6), j):
                bloc = part[i:j]
                proposition = (i == 0 or part[i - 1][0].endswith(",")) and (j == n or bloc[-1][0].endswith(","))
                if j - i > 4 and not proposition:  # cinq ou six mots seulement pour garder entière une phrase courte
                    continue
                if group_rows([w[0] for w in bloc]) is None and j - i > 1:
                    continue
                vu = (part[j][1] if j < n else bloc[-1][2] + 0.3) - bloc[0][1]
                cout = 1.0 + (2.5 if j - i == 1 else 0.0) + 5 * max(0.0, 0.7 - vu)  # ni mot seul, ni groupe trop bref pour être lu
                if j < n:
                    dernier = bloc[-1][0]
                    cout += -0.8 if dernier.endswith(",") else 1.2 if dernier.casefold() in FAIBLES else 0.0
                if any(w[0].endswith(",") for w in bloc[:-1]):
                    cout += 2.5
                if best[i][0] + cout < best[j][0]:
                    best[j] = (best[i][0] + cout, i)
        coupes, j = [], n
        while j:
            coupes.append((best[j][1], j))
            j = best[j][1]
        groupes += [part[i:j] for i, j in reversed(coupes)]
    return groupes


def lettering_rows(rows, size, stroke):
    """rows : rangées de (mot, couleur). Ombre, contour puis lettres, en trois passes : le contour d’un mot ne mord pas son voisin."""
    face = font(size)
    espace = face.getlength(" ")
    montee, descente = face.getmetrics()
    pas = montee + descente + 8
    mesures = [[face.getlength(mot) for mot, _ in row] for row in rows]
    largeurs = [sum(m) + espace * (len(m) - 1) for m in mesures]
    width = round(max(largeurs)) + 2 * stroke + 12
    img = Image.new("RGBA", (width, pas * len(rows) + 2 * stroke + 15))
    draw = ImageDraw.Draw(img)
    for passe in range(3):
        y = stroke
        for row, mesure, largeur in zip(rows, mesures, largeurs):
            x = stroke + (width - 12 - 2 * stroke - largeur) / 2
            for (mot, couleur), w in zip(row, mesure):
                if passe == 0:
                    draw.text((x + 5, y + 8), mot, font=face, fill="#00000099", stroke_fill="#00000099", stroke_width=stroke)
                elif passe == 1:
                    draw.text((x, y), mot, font=face, fill="black", stroke_fill="black", stroke_width=stroke)
                else:
                    draw.text((x, y), mot, font=face, fill=couleur)
                x += w + espace
            y += pas
    return img


def band(label, is_tag, color):
    margin, height, skew = (38, 78, 26) if is_tag else (58, 140, 44)
    art = lettering(label.upper(), 50 if is_tag else 92, "white", 0 if is_tag else 6, 780)
    width = art.width + margin * 2 + skew
    img = Image.new("RGBA", (width+12, height+14))
    draw = ImageDraw.Draw(img)
    pts = [(skew, 0), (width, 0), (width-skew, height), (0, height)]
    draw.polygon([(x+9, y+10) for x,y in pts], fill="#00000082")
    draw.polygon(pts, fill=color, outline="white" if is_tag else "black", width=4 if is_tag else 7)
    img.alpha_composite(art, ((width-art.width)//2, (height-art.height)//2))
    return img


def anchor(obj, timing):
    if "at" in obj:
        return float(obj["at"])
    line, word = obj["line"], obj["word"]
    if min(line, word) < 1:
        raise ValueError("Les lignes et les mots commencent à 1.")
    return timing["lines"][line-1]["words"][word-1]["start"]


class Overlays:
    def __init__(self, timing, style):
        self.words = []
        self.cards = []
        self.index = 0
        self.keywords = {x.casefold() for x in style["keywords"]}
        mode = style.get("subtitles", "words")
        if mode not in ("words", "groups"):
            raise ValueError('"subtitles" vaut "words" (un mot à la fois) ou "groups" (deux à quatre mots).')
        self.y = GROUP_Y if mode == "groups" else 0.64
        if mode == "groups":  # ce qui s’affiche : les rangées de mots d’un groupe, du premier mot au dernier
            shown = [(group_rows([w[0] for w in g]) or (tuple(w[0] for w in g),), g[0][1], g[-1][2])
                     for line in timing["lines"]
                     for g in split_groups([(w["text"], w["start"], w["end"]) for w in line["words"]])]
        else:
            shown = [(w["text"], w["start"], w["end"]) for line in timing["lines"] for w in line["words"]]
        for i, (what, start, end) in enumerate(shown):
            next_t = shown[i+1][1]-0.03 if i+1 < len(shown) else timing["duration"]
            self.words.append((what, start-0.03, min(next_t, end+(0.25 if i+1 == len(shown) else 0.5))))
        for item in style["cards"]:
            t = max(0, anchor(item, timing) - 0.05)
            end = t + float(item.get("duration", 1.8))
            self.cards.append((t, end, band(item["name"], False, item["color"]), band(item["tag"], True, "#121212")))
        self.end_card = [lettering(s, 112, RED if i else "white", 12, 954) for i,s in enumerate(style.get("end_card", "").split("|")) if s]

    def nu(self, text):
        return text.strip(" .,:;?!…’‘“”\"")

    @lru_cache(maxsize=128)
    def caption(self, text):
        if isinstance(text, tuple):  # un groupe : la ponctuation reste, les mots clés sont rouges
            rows = [[(mot, RED if self.nu(mot).casefold() in self.keywords else "white") for mot in row] for row in text]
            return lettering_rows(rows, GROUP_PT, 11)
        clean = self.nu(text)
        if not clean:
            return None
        return lettering(clean[:1].upper() + clean[1:], 104, RED if clean.casefold() in self.keywords else "white", 13, 980)

    def paint(self, frame, t):
        for start, end, main, tag in self.cards:
            if not start <= t < end:
                continue
            for img, left, top, delay in ((main,44,144,0), (tag,114,298,0.07)):
                u = min(1.0, (t-start-delay)/0.24)
                if u <= 0:
                    continue
                ease = 1 + 2.5*(u-1)**3 + 1.5*(u-1)**2
                x = -img.width + (left+img.width)*ease
                exit_u = max(0, (t-end+0.18)/0.18)
                x -= (left+img.width+40)*exit_u**2
                frame.paste(img, (round(x),top), img)
        while self.index < len(self.words) and self.words[self.index][2] <= t:
            self.index += 1
        if self.index < len(self.words):
            text, start, _ = self.words[self.index]
            if t >= start:
                img = self.caption(text)
                if img:
                    frame.paste(img, ((W-img.width)//2, round(H*self.y-img.height/2)), img)
        elif self.end_card:
            top = (H - sum(img.height for img in self.end_card) - 14*(len(self.end_card)-1))//2
            for img in self.end_card:
                frame.paste(img, ((W-img.width)//2, top), img)
                top += img.height+14
