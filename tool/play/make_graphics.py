"""Google Play phone screenshots (1080x1920) + feature graphic (1024x500) from real phone captures.
Usage: python tool/play/make_graphics.py RAW_DIR OUT_DIR
  RAW_DIR/<lang>/<key>.png  full-size app screenshots (1080x2400, `adb exec-out screencap -p`)
  -> OUT_DIR/screenshots/<lang>/NN_<key>.png, OUT_DIR/feature-graphic/feature_graphic_<lang>.png,
     OUT_DIR/previews/contact_sheet_<lang>.png, OUT_DIR/source/<lang>/*.html (editable pages), OUT_DIR/logo/.
Pages are HTML rendered by headless Chrome at 2x, then downsampled (sharper text and edges). The phone screens are the
real captures; only the system status / navigation bars are replaced by a clean neutral bar."""
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
REPO = Path(__file__).resolve().parents[2]
FONTS = REPO / "assets/fonts"
# Raw rows where the status bar ends / the gesture bar starts on the Paperly_API35 emulator the captures come from
# (`adb shell dumpsys window`: statusBars, navigationBars). Re-check them when capturing on another device.
BARS = (136, 2337)
RTL = {"ar"}

# Headline ([...] = highlighted words), supporting line. Order = order on the listing.
COPY = {
    "en": {"home": ("All your PDF tools in [one app]", "Edit, scan, sign and convert. Most of it offline."),
           "edit": ("Edit the text of [any PDF]", "Font, size and colour detected for you"),
           "scan": ("Scan paper into [clean PDFs]", "Edges and perspective fixed automatically"),
           "sign": ("Sign documents [in seconds]", "Draw once, place it on any page"),
           "convert": ("PDF to [Word, Excel] & PowerPoint", "Converted right on your phone"),
           "summary": ("The key points [in seconds]", "Optional AI summaries with page references"),
           "protect": ("Protect PDFs with [AES-256]", "Passwords and true redaction"),
           "tools": ("[60+ PDF tools] in your pocket", "Merge, split, compress, OCR, translate…")},
    "fr": {"home": ("Tous vos outils PDF [en une app]", "Modifier, scanner, signer, convertir. Souvent hors ligne."),
           "edit": ("Modifiez le texte de [vos PDF]", "Police, taille et couleur détectées pour vous"),
           "scan": ("Du papier à un [PDF impeccable]", "Bords et perspective corrigés automatiquement"),
           "sign": ("Signez [en quelques secondes]", "Dessinez une fois, placez sur n'importe quelle page"),
           "convert": ("PDF vers [Word, Excel] et PowerPoint", "Converti directement sur votre téléphone"),
           "summary": ("L'essentiel [en quelques secondes]", "Résumés IA facultatifs, avec les pages"),
           "protect": ("Protégez vos PDF en [AES-256]", "Mots de passe et caviardage réel"),
           "tools": ("[60+ outils PDF] dans votre poche", "Fusionner, diviser, compresser, OCR, traduire…")},
    "es": {"home": ("Todas tus herramientas PDF [en una app]", "Edita, escanea, firma y convierte. Casi todo sin conexión."),
           "edit": ("Edita el texto de [cualquier PDF]", "Fuente, tamaño y color detectados por ti"),
           "scan": ("Escanea papel a [PDF impecables]", "Bordes y perspectiva corregidos automáticamente"),
           "sign": ("Firma documentos [en segundos]", "Dibuja una vez y colócala en cualquier página"),
           "convert": ("PDF a [Word, Excel] y PowerPoint", "Convertido directamente en tu teléfono"),
           "summary": ("Lo esencial [en segundos]", "Resúmenes con IA opcionales, con referencias de página"),
           "protect": ("Protege tus PDF con [AES-256]", "Contraseñas y censura real del texto"),
           "tools": ("[Más de 60 herramientas] en tu bolsillo", "Une, divide, comprime, OCR, traduce…")},
    "de": {"home": ("Alle PDF-Werkzeuge [in einer App]", "Bearbeiten, scannen, signieren, umwandeln. Meist offline."),
           "edit": ("Text in [jedem PDF] bearbeiten", "Schrift, Größe und Farbe werden erkannt"),
           "scan": ("Papier zu [sauberen PDFs]", "Ränder und Perspektive automatisch korrigiert"),
           "sign": ("Dokumente [in Sekunden] signieren", "Einmal zeichnen, auf jeder Seite platzieren"),
           "convert": ("PDF in [Word, Excel] und PowerPoint", "Direkt auf dem Handy umgewandelt"),
           "summary": ("Das Wichtigste [in Sekunden]", "Optionale KI-Zusammenfassungen mit Seitenangaben"),
           "protect": ("PDFs mit [AES-256] schützen", "Passwörter und echtes Schwärzen"),
           "tools": ("[Über 60 PDF-Werkzeuge] immer dabei", "Zusammenfügen, teilen, komprimieren, OCR, übersetzen…")},
    "it": {"home": ("Tutti gli strumenti PDF [in un'app]", "Modifica, scansiona, firma e converti. Quasi tutto offline."),
           "edit": ("Modifica il testo di [ogni PDF]", "Carattere, dimensione e colore rilevati per te"),
           "scan": ("Dalla carta a [PDF perfetti]", "Bordi e prospettiva corretti in automatico"),
           "sign": ("Firma documenti [in pochi secondi]", "Disegna una volta, posiziona su ogni pagina"),
           "convert": ("Da PDF a [Word, Excel] e PowerPoint", "Convertito direttamente sul telefono"),
           "summary": ("I punti chiave [in pochi secondi]", "Riassunti IA facoltativi, con riferimenti alle pagine"),
           "protect": ("Proteggi i PDF con [AES-256]", "Password e vera oscuratura"),
           "tools": ("[Oltre 60 strumenti PDF] in tasca", "Unisci, dividi, comprimi, OCR, traduci…")},
    "ar": {"home": ("كل أدوات PDF [في تطبيق واحد]", "عدّل وامسح ووقّع وحوّل، ومعظمها دون اتصال"),
           "edit": ("عدّل نص [أي ملف PDF]", "يُكتشف الخط والحجم واللون تلقائيًا"),
           "scan": ("حوّل الورق إلى [PDF نظيف]", "تصحيح الحواف والمنظور تلقائيًا"),
           "sign": ("وقّع المستندات [في ثوانٍ]", "ارسم توقيعك مرة وضعه في أي صفحة"),
           "convert": ("من PDF إلى [Word وExcel] وPowerPoint", "يتم التحويل على هاتفك مباشرة"),
           "summary": ("النقاط الأساسية [في ثوانٍ]", "ملخصات اختيارية بالذكاء الاصطناعي مع أرقام الصفحات"),
           "protect": ("احمِ ملفات PDF بتشفير [AES-256]", "كلمات مرور وحجب حقيقي للنص"),
           "tools": ("[أكثر من 60 أداة PDF] في جيبك", "دمج وتقسيم وضغط وOCR وترجمة…")},
}
TAGLINE = {"en": "Edit, scan, sign and convert PDFs", "fr": "Modifiez, scannez, signez et convertissez vos PDF",
           "es": "Edita, escanea, firma y convierte PDF", "de": "PDFs bearbeiten, scannen, signieren, umwandeln",
           "it": "Modifica, scansiona, firma e converti PDF", "ar": "عدّل ملفات PDF وامسحها ووقّعها وحوّلها"}
CHIPS = {"en": ["Edit", "Scan", "Sign", "Convert", "OCR"], "fr": ["Modifier", "Scanner", "Signer", "Convertir", "OCR"],
         "es": ["Editar", "Escanear", "Firmar", "Convertir", "OCR"], "de": ["Bearbeiten", "Scannen", "Signieren", "Umwandeln", "OCR"],
         "it": ["Modifica", "Scansiona", "Firma", "Converti", "OCR"], "ar": ["تعديل", "مسح", "توقيع", "تحويل", "OCR"]}

ICONS = {  # 24x24 stroke glyphs drawn for these graphics
    "camera": '<path d="M4 8h3l2-3h6l2 3h3v11H4z"/><circle cx="12" cy="13" r="3.5"/>',
    "spark": '<path d="M12 3l2.2 6.8L21 12l-6.8 2.2L12 21l-2.2-6.8L3 12l6.8-2.2z"/>',
    "lock": '<rect x="5" y="10.5" width="14" height="10" rx="2.5"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/>',
    "check": '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    "pen": '<path d="M4 20l4-1 11-11-3-3L5 16z"/><path d="M14 6l3 3"/>',
    "doc": '<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4M9 12h6M9 16h6"/>',
    "bolt": '<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>',
    "shield": '<path d="M12 3l7 3v6c0 4.5-3 7.7-7 9-4-1.3-7-4.5-7-9V6z"/><path d="M9 12l2 2 4-4"/>',
    "grid": '<rect x="4" y="4" width="7" height="7" rx="1.5"/><rect x="13" y="4" width="7" height="7" rx="1.5"/>'
            '<rect x="4" y="13" width="7" height="7" rx="1.5"/><path d="M16.5 13v7M13 16.5h7"/>',
}

THEMES = {
    "light": dict(bg="radial-gradient(900px 700px at 100% 0%, #ffe3e7 0%, transparent 70%),"
                     "radial-gradient(800px 800px at 0% 100%, #fbe7e2 0%, transparent 70%), #fbf7f4",
                  ink="#21141a", sub="#6e5c62", em="color:#d51f35", rib="rgba(213,31,53,.07)", line="rgba(213,31,53,.28)",
                  badge="background:#fff;color:#d51f35"),
    "red": dict(bg="radial-gradient(900px 900px at 85% 10%, rgba(255,120,130,.45) 0%, transparent 60%),"
                   "linear-gradient(165deg, #e52b42 0%, #bd1531 50%, #7c0a22 100%)",
                ink="#ffffff", sub="rgba(255,255,255,.86)", em="color:#c3132f;background:#fff;padding:0 .22em;border-radius:.2em",
                rib="rgba(255,255,255,.07)", line="rgba(255,255,255,.32)", badge="background:#fff;color:#d51f35"),
    "dark": dict(bg="radial-gradient(1000px 900px at 80% 25%, #6a1028 0%, transparent 65%),"
                    "radial-gradient(800px 700px at 0% 100%, #3b0a1a 0%, transparent 70%), #160a0f",
                 ink="#ffffff", sub="rgba(255,236,240,.8)", em="color:#ff6b7f", rib="rgba(255,80,100,.08)",
                 line="rgba(255,90,110,.35)", badge="background:linear-gradient(145deg,#ff4d63,#c0122f);color:#fff"),
}


def font_face() -> str:
    return "".join(f"@font-face{{font-family:Inter;font-weight:{w};src:url('{(FONTS / f'Inter-{n}.ttf').as_uri()}')}}"
                   for w, n in ((400, "Regular"), (500, "Medium"), (600, "SemiBold"), (700, "Bold")))


CSS = font_face() + """
*{margin:0;box-sizing:border-box}
html,body{width:1080px;height:1920px;overflow:hidden}
body{font-family:Inter,'Segoe UI',sans-serif;position:relative;-webkit-font-smoothing:antialiased}
.rib{position:absolute;inset:0;width:100%;height:100%}
.cap{position:absolute;top:118px;left:70px;right:70px;text-align:center;z-index:5}
h1{font-weight:700;letter-spacing:-.025em;line-height:1.08;text-wrap:balance}
h1 em{font-style:normal;white-space:nowrap}
.cap p{margin-top:26px;font-size:38px;font-weight:500;line-height:1.3;text-wrap:balance}
.dev{position:absolute;transform-style:preserve-3d}
.dev .edge{position:absolute;inset:0;border-radius:var(--r);background:#0a0a0d;transform:translate(9px,7px)}
.dev .body{position:relative;padding:var(--b);border-radius:var(--r);
  background:linear-gradient(140deg,#4a4a52 0%,#16161b 18%,#0e0e12 60%,#2c2c33 100%);
  box-shadow:0 0 0 1.5px #5a5a63 inset,0 60px 90px -30px rgba(60,5,20,.45),0 30px 50px -25px rgba(0,0,0,.45)}
.dev .scr{position:relative;border-radius:calc(var(--r) - var(--b));overflow:hidden;background:#000}
.dev .scr img{display:block;width:100%}
.dev .cam{position:absolute;top:2.1%;left:50%;width:3.6%;aspect-ratio:1;margin-left:-1.8%;border-radius:50%;
  background:radial-gradient(circle at 35% 35%,#3b3f55 0%,#0b0b10 60%)}
.dev .btn{position:absolute;right:-5px;width:6px;border-radius:3px;background:linear-gradient(90deg,#2a2a30,#55555d)}
.call{position:absolute;border-radius:26px;overflow:hidden;background:#fff;z-index:6;
  box-shadow:0 0 0 5px #fff,0 40px 70px -20px rgba(70,8,25,.45),0 12px 24px -8px rgba(0,0,0,.25)}
.call img{position:absolute;display:block}
.badge{position:absolute;border-radius:50%;display:flex;align-items:center;justify-content:center;z-index:7;
  box-shadow:0 22px 40px -14px rgba(90,10,30,.45),0 4px 10px rgba(0,0,0,.1)}
.badge svg{width:52%;height:52%;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
.blob{position:absolute;border-radius:50%;z-index:0}
"""

# One wave crossing all 8 slides, so the set reads as one panorama on the listing.
WAVE_Y = [1480, 1150, 1380, 1720, 1260, 1060, 1460, 1680, 1220, 1420, 1760, 1300, 1100, 1520, 1680, 1260, 1460]


def wave_path() -> str:
    pts = [(i * 540, y) for i, y in enumerate(WAVE_Y)]
    d = f"M{pts[0][0]} {pts[0][1]}"
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        d += f" C{x0 + 220} {y0} {x1 - 220} {y1} {x1} {y1}"
    return d


def ribbon(i: int, t: dict) -> str:
    d = wave_path()
    return (f'<svg class="rib" viewBox="{i * 1080} 0 1080 1920" preserveAspectRatio="none">'
            f'<path d="{d}" fill="none" stroke="{t["rib"]}" stroke-width="170" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="{t["line"]}" stroke-width="3" transform="translate(0,-60)"/>'
            f'<path d="{d}" fill="none" stroke="{t["line"]}" stroke-width="1.5" opacity=".6" transform="translate(0,70)"/></svg>')


def clean_screen(raw: Path, out: Path, sb: int, nb: int) -> Path:
    """Replace the system bars (clock, notification icons, navigation) with a neutral status bar and gesture pill."""
    im = Image.open(raw).convert("RGB")
    w, h = im.size
    im.paste(im.crop((0, sb, w, sb + 1)).resize((w, sb)), (0, 0))
    im.paste(im.crop((0, nb - 1, w, nb)).resize((w, h - nb)), (0, nb))
    top = im.crop((0, sb, w, sb + 1)).resize((1, 1), Image.BOX).getpixel((0, 0))
    bot = im.crop((0, nb - 1, w, nb)).resize((1, 1), Image.BOX).getpixel((0, 0))
    fg = (30, 24, 28) if sum(top) > 380 else (245, 245, 248)
    d = ImageDraw.Draw(im)
    y = sb // 2 - 56  # icons below are laid out for a bar centred on y=56
    d.text((64, 56 + y), "9:30", font=ImageFont.truetype(str(FONTS / "Inter-SemiBold.ttf"), 40), fill=fg, anchor="lm")
    x = w - 64  # battery, wifi, signal (right to left)
    d.rounded_rectangle((x - 52, 40 + y, x - 6, 72 + y), 7, outline=fg, width=3)
    d.rounded_rectangle((x - 47, 45 + y, x - 18, 67 + y), 3, fill=fg)
    d.rectangle((x - 4, 50 + y, x, 62 + y), fill=fg)
    d.pieslice((x - 132, 30 + y, x - 72, 90 + y), 225, 315, fill=fg)
    for k in range(4):
        d.rounded_rectangle((x - 196 + k * 13, 62 - k * 7 + y, x - 187 + k * 13, 72 + y), 2, fill=fg)
    pill = (40, 36, 40) if sum(bot) > 380 else (235, 235, 240)
    d.rounded_rectangle((w // 2 - 150, h - 44, w // 2 + 150, h - 32), 6, fill=pill)
    im.save(out)
    return out


def phone(src: Path, left: int, top: int, width: int, tf: str = "", z: int = 2) -> str:
    b, r = round(width * .022), round(width * .125)
    return (f'<div class="dev" style="left:{left}px;top:{top}px;width:{width}px;--b:{b}px;--r:{r}px;z-index:{z};'
            f'transform:{tf or "none"}"><div class="edge"></div><div class="body"><div class="scr">'
            f'<img src="{src.as_uri()}"><div class="cam"></div></div></div>'
            f'<i class="btn" style="top:{width * .38:.0f}px;height:{width * .2:.0f}px"></i>'
            f'<i class="btn" style="top:{width * .64:.0f}px;height:{width * .12:.0f}px"></i></div>')


def callout(src: Path, box: tuple, left: int, top: int, scale: float, rot: float = 0, fade: int = 0) -> str:
    """A real UI region, enlarged; fade softens the edge that cuts through a line of text."""
    x0, y0, x1, y1 = box[:4]
    side = "270deg" if box[4:] == ("rtl",) else "90deg"  # fade the edge where the cut line of text starts
    return (f'<div class="call" style="left:{left}px;top:{top}px;width:{(x1 - x0) * scale:.0f}px;'
            f'height:{(y1 - y0) * scale:.0f}px;transform:rotate({rot}deg)'
            + (f';-webkit-mask-image:linear-gradient({side},transparent,#000 {fade}px)' if fade else '') + '">'
            f'<img src="{src.as_uri()}" style="width:{1080 * scale:.0f}px;left:{-x0 * scale:.0f}px;top:{-y0 * scale:.0f}px"></div>')


def badge(icon: str, left: int, top: int, size: int, t: dict, rot: float = 0) -> str:
    return (f'<div class="badge" style="left:{left}px;top:{top}px;width:{size}px;height:{size}px;{t["badge"]};'
            f'transform:rotate({rot}deg)"><svg viewBox="0 0 24 24">{ICONS[icon]}</svg></div>')


def blob(left: int, top: int, size: int, color: str) -> str:
    return f'<div class="blob" style="left:{left}px;top:{top}px;width:{size}px;height:{size}px;background:{color}"></div>'


# Callout regions in raw 1080x2400 pixels (English captures); BOXES_LANG overrides where text length moves a row.
BOXES = {
    "edit.field": (22, 1670, 1058, 2010), "scan.detect": (550, 2008, 1038, 2150), "sign.sig": (480, 800, 1040, 1205),
    "convert.word": (22, 900, 1038, 1094), "convert.excel": (22, 1110, 1038, 1300), "convert.ppt": (22, 1316, 1038, 1504),
    "summary.points": (40, 1615, 1040, 2100), "protect.aes": (40, 690, 1040, 924),
    "tools.a": (380, 484, 700, 756), "tools.b": (380, 1350, 700, 1622), "tools.c": (36, 772, 356, 1042),
    "tools.d": (380, 1638, 700, 1908),
}
BOXES_LANG = {
    "fr": {"edit.field": (22, 1620, 1058, 2005), "convert.word": (22, 900, 1038, 1134),
           "convert.excel": (22, 1150, 1038, 1340), "convert.ppt": (22, 1356, 1038, 1544),
           "summary.points": (40, 1560, 1040, 2060)},
    "es": {"edit.field": (22, 1620, 1058, 2005), "sign.sig": (480, 840, 1040, 1205),
           "convert.excel": (22, 1110, 1038, 1334), "convert.ppt": (22, 1352, 1038, 1540),
           "summary.points": (40, 1560, 1040, 2005)},
    "de": {"sign.sig": (480, 840, 1040, 1245), "summary.points": (40, 1615, 1040, 2045)},
    "it": {"edit.field": (22, 1495, 1058, 1875), "summary.points": (40, 1505, 1040, 2000)},
    "ar": {"scan.detect": (40, 2008, 530, 2150), "sign.sig": (122, 800, 660, 1200, "rtl"),
           "convert.word": (22, 926, 1038, 1124), "convert.excel": (22, 1142, 1038, 1328),
           "convert.ppt": (22, 1350, 1038, 1534), "summary.points": (40, 1395, 1040, 1870),
           "protect.aes": (40, 712, 1040, 904)},
}
# The Arabic Edit-text sheet showed no text for Arabic PDFs printed by Chrome (fixed in code 2026-10-31, not yet in a
# release): no Arabic "edit" slide until a release has the fix; then retake raw/ar/edit.png and drop this.
SKIP = {"ar": {"edit"}}

P3 = "perspective(2600px)"
# key: (theme, extra keys needed, body(s, t, b)) — s[key] = clean screen path, b = callout boxes.
SLIDES = {
    "home": ("light", ["scan"], lambda s, t, b: (
        blob(-160, 820, 760, "radial-gradient(circle,#ffd2d9 0%,rgba(255,210,217,0) 70%)")
        + phone(s["scan"], 50, 640, 480, f"{P3} rotateY(22deg) rotateZ(-9deg)", 1)
        + phone(s["home"], 410, 470, 600, f"{P3} rotateY(-10deg) rotateZ(4deg)", 3)
        + badge("camera", 70, 520, 124, t, -8) + badge("spark", 900, 1440, 112, t, 10))),
    "edit": ("red", [], lambda s, t, b: (
        phone(s["edit"], 330, 540, 610, f"{P3} rotateY(-16deg) rotateZ(3deg)")
        + callout(s["edit"], b["edit.field"], 46, 1240, .72, -3)
        + badge("pen", 110, 1000, 120, t, -10))),
    "scan": ("light", [], lambda s, t, b: (
        blob(620, 420, 620, "radial-gradient(circle,#ffd6dc 0%,rgba(255,214,220,0) 70%)")
        + phone(s["scan"], 205, 520, 670, "rotateZ(-2deg)")
        + callout(s["scan"], b["scan.detect"], 560, 1560, 1.0, 4)
        + badge("camera", 70, 760, 128, t, -8) + badge("check", 900, 690, 104, t, 8))),
    "sign": ("light", [], lambda s, t, b: (
        blob(-200, 1100, 760, "radial-gradient(circle,#ffdbe0 0%,rgba(255,219,224,0) 70%)")
        + phone(s["sign"], 80, 560, 590, f"{P3} rotateY(14deg) rotateZ(-4deg)")
        + callout(s["sign"], b["sign.sig"], 470, 1110, 1.15, 4, 110)
        + badge("pen", 860, 820, 118, t, 12))),
    "convert": ("red", [], lambda s, t, b: (
        phone(s["convert"], 50, 560, 590, f"{P3} rotateY(12deg) rotateZ(-3deg)")
        + callout(s["convert"], b["convert.word"], 380, 930, .64, -2)
        + callout(s["convert"], b["convert.excel"], 410, 1110, .64, 1.5)
        + callout(s["convert"], b["convert.ppt"], 380, 1290, .64, -1.5)
        + badge("bolt", 880, 760, 110, t, 10))),
    "summary": ("light", [], lambda s, t, b: (
        blob(500, 380, 700, "radial-gradient(circle,#e9e4ff 0%,rgba(233,228,255,0) 70%)")
        + phone(s["summary"], 450, 560, 590, f"{P3} rotateY(-14deg) rotateZ(4deg)")
        + callout(s["summary"], b["summary.points"], 34, 1330, .6, -3)
        + badge("spark", 110, 920, 132, t, -6))),
    "protect": ("dark", [], lambda s, t, b: (
        phone(s["protect"], 250, 560, 600, "rotateZ(2deg)")
        + callout(s["protect"], b["protect.aes"], 40, 850, .74, -4)
        + badge("lock", 840, 1300, 140, t, 8) + badge("shield", 110, 760, 104, t, -10))),
    "tools": ("red", [], lambda s, t, b: (
        phone(s["tools"], 230, 560, 620, "none")
        + callout(s["tools"], b["tools.a"], 36, 760, .72, -8)
        + callout(s["tools"], b["tools.b"], 820, 900, .72, 7)
        + callout(s["tools"], b["tools.c"], 50, 1420, .72, 6)
        + callout(s["tools"], b["tools.d"], 800, 1500, .72, -6)
        + badge("grid", 890, 650, 104, t, 10))),
}


def headline(text: str, t: dict, lang: str) -> str:
    size = 88 if len(text) <= 30 else 80 if len(text) <= 36 else 72
    html = text.replace("[", f'<em style="{t["em"]}">').replace("]", "</em>")
    return f'<h1 style="font-size:{size}px;color:{t["ink"]}">{html}</h1>'


def page(lang: str, body: str, bg: str, size: tuple[int, int]) -> str:
    css = CSS.replace("width:1080px;height:1920px", f"width:{size[0]}px;height:{size[1]}px")
    return (f'<!doctype html><html lang="{lang}" dir="{"rtl" if lang in RTL else "ltr"}"><meta charset="utf-8">'
            f'<style>{css}</style><body style="background:{bg}">{body}</body></html>')


def render(html: str, size: tuple[int, int], out: Path, src: Path) -> None:
    src.parent.mkdir(parents=True, exist_ok=True)
    src.write_text(html, encoding="utf-8")  # kept as the editable source of the image
    with tempfile.TemporaryDirectory() as tmp:
        shot = Path(tmp) / "shot.png"
        for _ in range(3):  # headless Chrome now and then exits without writing the file
            subprocess.run([CHROME, "--headless=new", "--hide-scrollbars", "--force-device-scale-factor=2",
                            f"--user-data-dir={tmp}/profile", f"--window-size={size[0]},{size[1]}",
                            f"--screenshot={shot}", "--allow-file-access-from-files", src.as_uri()],
                           check=True, capture_output=True)
            if shot.exists():
                break
        im = Image.open(shot).convert("RGB")  # Play wants 24-bit, no alpha
        assert im.size == (size[0] * 2, size[1] * 2), im.size
        out.parent.mkdir(parents=True, exist_ok=True)
        im.resize(size, Image.LANCZOS).save(out, optimize=True)


def slide(lang: str, n: int, i: int, key: str, screens: dict, out: Path) -> Path:
    theme, _, body = SLIDES[key]
    t = THEMES[theme]
    head, sub = COPY[lang][key]
    cap = f'<div class="cap">{headline(head, t, lang)}<p style="color:{t["sub"]}">{sub}</p></div>'
    body = f'<div style="position:absolute;inset:0;transform:translateY(-40px)">{body(screens, t, BOXES | BOXES_LANG.get(lang, {}))}</div>'
    dest = out / "screenshots" / lang / f"{n:02d}_{key}.png"
    render(page(lang, ribbon(i, t) + cap + body, t["bg"], (1080, 1920)), (1080, 1920), dest,
           out / "source" / lang / f"{n:02d}_{key}.html")
    return dest


def feature(lang: str, screens: dict, out: Path) -> None:
    t = THEMES["light"]
    rtl = lang in RTL
    side = "right" if rtl else "left"
    chips = "".join(f'<span>{c}</span>' for c in CHIPS[lang])
    css = f"""<style>
      .fg-logo{{position:absolute;{side}:64px;top:118px;width:400px}}
      .fg-txt{{position:absolute;{side}:68px;top:262px;width:480px;text-align:start}}
      .fg-txt h2{{font-size:34px;line-height:1.2;font-weight:700;color:{t['ink']};letter-spacing:-.01em;text-wrap:balance}}
      .fg-chips{{margin-top:22px;display:flex;flex-wrap:wrap;gap:9px}}
      .fg-chips span{{font-size:17px;font-weight:600;padding:7px 15px;border-radius:999px;background:#fff;color:#c3132f;
        box-shadow:0 6px 14px -6px rgba(120,10,30,.35)}}
    </style>"""
    px = 40 if rtl else 600
    deco = blob(px - 60, -120, 560, "radial-gradient(circle,#e52b42 0%,#b5122e 60%,rgba(181,18,46,0) 71%)")
    phones = (phone(screens["tools"], px + 200, 70, 215, f"{P3} rotateY(-12deg) rotateZ(8deg)", 1)
              + phone(screens["home"], px + 20, 40, 230, f"{P3} rotateY(-8deg) rotateZ(-5deg)", 2))
    body = (css + ribbon(0, t).replace("viewBox=\"0 0 1080 1920\"", 'viewBox="0 900 2160 1000"') + deco + phones
            + f'<img class="fg-logo" src="{(REPO / "assets/branding/logo_light.png").as_uri()}">'
            + f'<div class="fg-txt"><h2>{TAGLINE[lang]}</h2><div class="fg-chips">{chips}</div></div>')
    render(page(lang, body, t["bg"], (1024, 500)), (1024, 500),
           out / "feature-graphic" / f"feature_graphic_{lang}.png", out / "source" / lang / "feature_graphic.html")


def contact_sheet(files: list[Path], out: Path) -> None:
    tw, th, gap = 360, 640, 28
    sheet = Image.new("RGB", (gap + len(files) * (tw + gap), th + 2 * gap), (236, 232, 230))
    for k, f in enumerate(files):
        sheet.paste(Image.open(f).resize((tw, th), Image.LANCZOS), (gap + k * (tw + gap), gap))
    out.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out, optimize=True)


def main(raw: Path, out: Path) -> None:
    (out / "logo").mkdir(parents=True, exist_ok=True)
    shutil.copy(REPO / "assets/branding/icon_play.png", out / "logo" / "icon_play_512.png")
    with tempfile.TemporaryDirectory() as tmp:
        for lang in COPY:
            have = {p.stem: p for p in (raw / lang).glob("*.png")} if (raw / lang).is_dir() else {}
            screens = {k: clean_screen(p, Path(tmp) / f"{lang}_{k}.png", *BARS) for k, p in have.items()}
            # Slides render only when every capture they show exists in this language (no mixed-language UI).
            keys = [k for k in SLIDES if k not in SKIP.get(lang, ()) and all(x in screens for x in [k, *SLIDES[k][1]])]
            made = [slide(lang, n, i, k, screens, out) for n, (i, k) in enumerate(
                ((list(SLIDES).index(k), k) for k in keys), 1)]
            if made:
                contact_sheet(made, out / "previews" / f"contact_sheet_{lang}.png")
            if {"home", "tools"} <= screens.keys():
                feature(lang, screens, out)
            print(lang, len(made), "screenshots", "+ feature graphic" if {"home", "tools"} <= screens.keys() else "")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
