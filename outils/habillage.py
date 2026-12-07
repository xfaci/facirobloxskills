"""Habillage Faci à 1080 × 1920, sur l’horloge de la voix montée."""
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
        all_words = [w for line in timing["lines"] for w in line["words"]]
        for i, word in enumerate(all_words):
            next_t = all_words[i+1]["start"]-0.03 if i+1 < len(all_words) else timing["duration"]
            self.words.append((word["text"], word["start"]-0.03, min(next_t, word["end"]+(0.25 if i+1 == len(all_words) else 0.5))))
        for item in style["cards"]:
            t = max(0, anchor(item, timing) - 0.05)
            end = t + float(item.get("duration", 1.8))
            self.cards.append((t, end, band(item["name"], False, item["color"]), band(item["tag"], True, "#121212")))
        self.end_card = [lettering(s, 112, RED if i else "white", 12, 954) for i,s in enumerate(style.get("end_card", "").split("|")) if s]

    @lru_cache(maxsize=128)
    def caption(self, text):
        clean = text.strip(" .,:;?!’‘“”\"")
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
                    frame.paste(img, ((W-img.width)//2, round(H*0.64-img.height/2)), img)
        elif self.end_card:
            top = (H - sum(img.height for img in self.end_card) - 14*(len(self.end_card)-1))//2
            for img in self.end_card:
                frame.paste(img, ((W-img.width)//2, top), img)
                top += img.height+14
