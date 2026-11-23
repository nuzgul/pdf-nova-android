"""Replace the store listing's 512 px app icon in every listing language (Android Publisher API v3).
Usage: python tool/play/upload_icon.py [ICON] [--key PATH] [--commit]
  ICON defaults to assets/branding/icon_play.png (make_logo.py). Without --commit the edit is validated and discarded."""
import argparse
import time
from pathlib import Path

import requests

from upload_bundle import API, UPLOAD, access_token
from upload_graphics import LISTINGS, call


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("icon", type=Path, nargs="?", default=Path("assets/branding/icon_play.png"))
    ap.add_argument("--key", type=Path, default=Path.home() / ".paperly/keys/play-publisher.json")
    ap.add_argument("--commit", action="store_true")
    a = ap.parse_args()
    data = a.icon.read_bytes()
    for attempt in range(7):  # the first TLS handshake of a process to Google now and then dies with an SSL EOF (2026-11-23)
        try:
            token = access_token(a.key)
            break
        except requests.exceptions.ConnectionError:
            if attempt == 6:
                raise
            time.sleep(2 ** attempt)
    edit = call("POST", f"{API}/edits", token)["id"]
    try:
        for play in LISTINGS:
            call("DELETE", f"{API}/edits/{edit}/listings/{play}/icon", token)
            call("POST", f"{UPLOAD}/edits/{edit}/listings/{play}/icon?uploadType=media", token,
                 data=data, headers={"Content-Type": "image/png"}, timeout=120)
            got = call("GET", f"{API}/edits/{edit}/listings/{play}/icon", token).get("images", [])
            if len(got) != 1:
                raise SystemExit(f"{play}: {len(got)} icons on Play, 1 expected")
            print(f"{play}: icon {got[0].get('sha256', '')[:12]}")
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
