"""Play Store graphics from phone screenshots, rendered with headless Chrome.
Usage: python tool/play/make_graphics.py PLAY_DIR
  PLAY_DIR/raw/<lang>/<key>.png  full-size phone screenshots (1080x2400, `adb exec-out screencap -p`)
  -> PLAY_DIR/feature_graphic_<lang>.png (1024x500) and PLAY_DIR/<lang>/NN_<key>.png (1080x1920, captioned)."""
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

CHROME = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
REPO = Path(__file__).resolve().parents[2]
STATUS_BAR, NAV_BAR = 110, 140  # px cut from the 1080x2400 screenshots (clock / notification icons, gesture bar)

TAGLINE = {"en": "Edit, scan, sign and convert PDFs", "fr": "Modifiez, scannez, signez et convertissez vos PDF",
           "es": "Edita, escanea, firma y convierte PDF", "de": "PDFs bearbeiten, scannen, unterschreiben, umwandeln",
           "it": "Modifica, scansiona, firma e converti PDF", "ar": "عدّل ملفات PDF وامسحها ووقّعها وحوّلها"}
CHIPS = {"en": ["Edit", "Scan", "Sign", "Convert", "OCR"], "fr": ["Modifier", "Scanner", "Signer", "Convertir", "OCR"],
         "es": ["Editar", "Escanear", "Firmar", "Convertir", "OCR"], "de": ["Bearbeiten", "Scannen", "Signieren", "Umwandeln", "OCR"],
         "it": ["Modifica", "Scansiona", "Firma", "Converti", "OCR"], "ar": ["تعديل", "مسح", "توقيع", "تحويل", "OCR"]}
# key: (EN headline, EN line, FR headline, FR line) — order = order on the listing
CAPTIONS = {
    "home": ("All your PDF tools in one app", "Most of them work offline",
             "Tous vos outils PDF dans une app", "La plupart fonctionnent hors ligne"),
    "edit": ("Edit the text of any PDF", "Keep the original style",
             "Modifiez le texte de vos PDF", "Le style d'origine est conservé"),
    "scan": ("Scan paper to clean PDFs", "Edges, perspective and filters done for you",
             "Numérisez vos documents en PDF", "Bords, perspective et filtres automatiques"),
    "sign": ("Sign in seconds", "Draw once, place on any page",
             "Signez en quelques secondes", "Dessinez une fois, placez partout"),
    "tools": ("More than 50 PDF tools", "Merge, split, compress, protect…",
              "Plus de 50 outils PDF", "Fusionner, diviser, compresser, protéger…"),
    "convert": ("Word, Excel, PowerPoint ⇄ PDF", "Converted right on your phone",
                "Word, Excel, PowerPoint ⇄ PDF", "Converti directement sur le téléphone"),
    "summary": ("The key points in seconds", "Optional AI summaries with page references",
                "L'essentiel en quelques secondes", "Résumés IA facultatifs, avec les pages"),
    "protect": ("Protect what matters", "Passwords and true redaction",
                "Protégez l'essentiel", "Mot de passe et caviardage réel"),
}

BASE_CSS = f"""
@font-face {{ font-family: Inter; font-weight: 400; src: url('{(REPO / "assets/fonts/Inter-Regular.ttf").as_uri()}'); }}
@font-face {{ font-family: Inter; font-weight: 600; src: url('{(REPO / "assets/fonts/Inter-SemiBold.ttf").as_uri()}'); }}
@font-face {{ font-family: Inter; font-weight: 700; src: url('{(REPO / "assets/fonts/Inter-Bold.ttf").as_uri()}'); }}
* {{ margin: 0; box-sizing: border-box; }}
body {{ font-family: Inter, sans-serif; color: white; overflow: hidden;
  background: radial-gradient(circle at 78% 30%, #8c1f36 0%, transparent 55%),
              radial-gradient(circle at 10% 100%, #4a1230 0%, transparent 50%), #17080e; }}
.phone {{ position: absolute; border: 12px solid #050507; border-radius: 64px; overflow: hidden; background: #050507;
  box-shadow: 0 30px 80px rgba(0,0,0,.55), 0 0 0 2px #3a2a30; }}
.phone img {{ display: block; width: 100%; }}
"""


def crop(raw: Path, out: Path) -> Path:
    im = Image.open(raw).convert("RGB")
    im.crop((0, STATUS_BAR, im.width, im.height - NAV_BAR)).save(out)
    return out


def render(html: str, size: tuple[int, int], out: Path) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        page, shot = Path(tmp) / "page.html", Path(tmp) / "shot.png"
        page.write_text(html, encoding="utf-8")
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
                        f"--window-size={size[0]},{size[1]}", f"--screenshot={shot}", "--allow-file-access-from-files",
                        page.as_uri()], check=True, capture_output=True)
        im = Image.open(shot).convert("RGB")  # Play wants 24-bit, no alpha
        assert im.size == size, (im.size, size)
        out.parent.mkdir(parents=True, exist_ok=True)
        im.save(out, optimize=True)


def feature(lang: str, play: Path, tmp: Path) -> None:
    raw = play / "raw" / lang / "home.png"  # languages without their own phone shots reuse the English home screen
    shot = crop(raw if raw.exists() else play / "raw" / "en" / "home.png", tmp / f"home_{lang}.png")
    chips = "".join(f"<span>{c}</span>" for c in CHIPS[lang])
    render(f"""<!doctype html><meta charset="utf-8"><style>{BASE_CSS}
      .logo {{ position: absolute; left: 64px; top: 120px; width: 470px; }}
      .txt {{ position: absolute; left: 70px; top: 290px; width: 600px; }}
      h1 {{ font-size: 32px; font-weight: 600; line-height: 1.25; text-wrap: balance; }}
      .chips {{ margin-top: 26px; display: flex; gap: 10px; }}
      .chips span {{ font-size: 18px; font-weight: 600; padding: 7px 14px; border-radius: 999px;
        background: rgba(255,255,255,.1); border: 1px solid rgba(255,255,255,.22); }}
      .phone {{ left: 690px; top: 42px; width: 270px; transform: rotate(6deg); border-width: 8px; border-radius: 38px; }}
    </style><body><img class="logo" src="{(REPO / 'assets/branding/logo_dark.png').as_uri()}">
      <div class="txt" dir="auto"><h1>{TAGLINE[lang]}</h1><div class="chips">{chips}</div></div>
      <div class="phone"><img src="{shot.as_uri()}"></div></body>""", (1024, 500), play / f"feature_graphic_{lang}.png")


def screen(lang: str, n: int, key: str, play: Path, tmp: Path) -> None:
    head, line = CAPTIONS[key][0:2] if lang == "en" else CAPTIONS[key][2:4]
    shot = crop(play / "raw" / lang / f"{key}.png", tmp / f"{key}_{lang}.png")
    render(f"""<!doctype html><meta charset="utf-8"><style>{BASE_CSS}
      .cap {{ position: absolute; top: 120px; width: 100%; text-align: center; padding: 0 60px; }}
      h1 {{ font-size: 76px; font-weight: 700; line-height: 1.08; letter-spacing: -1px; text-wrap: balance; }}
      p {{ margin-top: 22px; font-size: 40px; color: #ffc7d0; }}
      .phone {{ left: 110px; top: 420px; width: 860px; }}
    </style><body><div class="cap"><h1>{head}</h1><p>{line}</p></div>
      <div class="phone"><img src="{shot.as_uri()}"></div></body>""", (1080, 1920), play / lang / f"{n:02d}_{key}.png")


if __name__ == "__main__":
    play = Path(sys.argv[1])
    with tempfile.TemporaryDirectory() as t:
        for lang in TAGLINE:
            feature(lang, play, Path(t))
            for n, key in enumerate((k for k in CAPTIONS if (play / "raw" / lang / f"{k}.png").exists()), 1):
                screen(lang, n, key, play, Path(t))
    for p in sorted(play.rglob("*.png")):
        if "raw" not in p.parts:
            print(p.relative_to(play), Image.open(p).size)
