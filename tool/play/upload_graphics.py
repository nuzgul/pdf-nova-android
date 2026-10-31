"""Replace the store listing's phone screenshots and feature graphic with the generated ones (Android Publisher API v3).
Usage: python tool/play/upload_graphics.py ASSETS_DIR [--key PATH] [--commit]
  ASSETS_DIR = the make_graphics.py output (screenshots/<lang>/NN_*.png, feature-graphic/feature_graphic_<lang>.png).
  Without --commit the edit is validated and thrown away (nothing changes on Play); with it, it is committed and the
  listing changes go to Google's review like any listing edit."""
import argparse
import time
from pathlib import Path

import requests
from upload_bundle import API, UPLOAD, access_token
from upload_bundle import call as _call


def call(*args, **kw) -> dict:
    """[upload_bundle.call] with a retry: uploads of ~1 MB now and then die with an SSL EOF (2026-10-31)."""
    for attempt in range(4):
        try:
            return _call(*args, **kw)
        except requests.exceptions.ConnectionError:
            if attempt == 3:
                raise
            time.sleep(2 ** attempt)


LISTINGS = {"en-US": "en", "fr-FR": "fr", "es-ES": "es", "es-419": "es", "de-DE": "de", "it-IT": "it", "ar": "ar"}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("assets", type=Path)
    ap.add_argument("--key", type=Path, default=Path.home() / ".paperly/keys/play-publisher.json")
    ap.add_argument("--commit", action="store_true")
    a = ap.parse_args()
    plan = {play: (sorted((a.assets / "screenshots" / lang).glob("*.png")), a.assets / "feature-graphic" / f"feature_graphic_{lang}.png")
            for play, lang in LISTINGS.items()}
    for play, (shots, feature) in plan.items():
        if not 2 <= len(shots) <= 8 or not feature.exists():
            raise SystemExit(f"{play}: {len(shots)} screenshots, feature graphic {'ok' if feature.exists() else 'missing'}")
    token = access_token(a.key)
    edit = call("POST", f"{API}/edits", token)["id"]
    try:
        for play, (shots, feature) in plan.items():
            for kind, files in (("phoneScreenshots", shots), ("featureGraphic", [feature])):
                call("DELETE", f"{API}/edits/{edit}/listings/{play}/{kind}", token)
                for f in files:
                    call("POST", f"{UPLOAD}/edits/{edit}/listings/{play}/{kind}?uploadType=media", token,
                         data=f.read_bytes(), headers={"Content-Type": "image/png"}, timeout=180)
            got = call("GET", f"{API}/edits/{edit}/listings/{play}/phoneScreenshots", token).get("images", [])
            if len(got) != len(shots):  # a retried upload whose first try did land would show up here
                raise SystemExit(f"{play}: {len(got)} screenshots on Play, {len(shots)} expected")
            print(f"{play}: {len(got)} screenshots + feature graphic")
        call("POST", f"{API}/edits/{edit}:validate", token)
        if a.commit:
            call("POST", f"{API}/edits/{edit}:commit", token)
            print("committed")
        else:
            call("DELETE", f"{API}/edits/{edit}", token)
            print("validated, edit discarded (dry run)")
    except BaseException:
        call("DELETE", f"{API}/edits/{edit}", token)
        raise


if __name__ == "__main__":
    main()
