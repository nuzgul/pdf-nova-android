"""Upload an .aab to a Play track with the play-publisher service account (Android Publisher API v3).
Usage: python tool/play/upload_bundle.py BUNDLE.aab|VERSION_CODE TRACK NOTES.json [--key PATH] [--draft | --fraction F [--halt]]
  TRACK: internal | alpha (closed testing) | beta | production.  NOTES.json: {"en-US": "...", "fr-FR": "...", ...}
  --draft keeps the release as a draft (nothing reaches testers). Default: completed rollout on that track
  (internal: live at once; alpha/beta/production: sent to Google for review).
  --fraction 0.01 = staged rollout to 1 % (raise it later with the version code and a bigger fraction; 1.0 = complete).
  --halt (with the version code and its current --fraction) stops a staged rollout; Play Console can resume it.
  Staged rollout / halt have not been run against production yet: check the track in Play Console after the first use."""
import argparse
import base64
import json
import time
from pathlib import Path

import requests
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding

PACKAGE = "com.pdfnova.android"
API = f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}"
UPLOAD = f"https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}"


def b64(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def access_token(key_path: Path) -> str:
    sa = json.loads(key_path.read_text(encoding="utf-8"))
    now = int(time.time())
    claims = {"iss": sa["client_email"], "scope": "https://www.googleapis.com/auth/androidpublisher",
              "aud": sa["token_uri"], "iat": now, "exp": now + 3600}
    unsigned = f'{b64(json.dumps({"alg": "RS256", "typ": "JWT"}).encode())}.{b64(json.dumps(claims).encode())}'
    key = serialization.load_pem_private_key(sa["private_key"].encode(), password=None)
    jwt = f"{unsigned}.{b64(key.sign(unsigned.encode(), padding.PKCS1v15(), hashes.SHA256()))}"
    r = requests.post(sa["token_uri"], data={"grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer", "assertion": jwt}, timeout=30)
    r.raise_for_status()
    return r.json()["access_token"]


def call(method: str, url: str, token: str, **kw) -> dict:
    r = requests.request(method, url, headers={"Authorization": f"Bearer {token}", **kw.pop("headers", {})}, timeout=kw.pop("timeout", 60), **kw)
    if not r.ok:
        raise SystemExit(f"{method} {url.split(PACKAGE)[-1]} -> {r.status_code}: {r.text[:500]}")
    return r.json() if r.text else {}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("bundle", type=Path)
    ap.add_argument("track")
    ap.add_argument("notes", type=Path)
    ap.add_argument("--key", type=Path, default=Path.home() / ".paperly/keys/play-publisher.json")
    ap.add_argument("--draft", action="store_true")
    ap.add_argument("--fraction", type=float, help="staged rollout share, 0 < F < 1 (production)")
    ap.add_argument("--halt", action="store_true", help="halt the staged rollout of VERSION_CODE")
    ap.add_argument("--priority", type=int, default=0, choices=range(6),
                    help="in-app update priority 0-5; >= 4 makes the app install this update at once (critical fix)")
    a = ap.parse_args()
    if a.fraction is not None and not 0 < a.fraction <= 1:
        raise SystemExit("--fraction must be in (0, 1]")
    if a.halt and (a.fraction is None or not str(a.bundle).isdigit()):
        raise SystemExit("--halt needs the version code and its current --fraction")
    notes = json.loads(a.notes.read_text(encoding="utf-8"))

    token = access_token(a.key)
    edit = call("POST", f"{API}/edits", token, json={})["id"]
    if str(a.bundle).isdigit():  # an already uploaded versionCode: promote it to this track, no upload
        code = int(str(a.bundle))
    else:
        with a.bundle.open("rb") as f:
            bundle = call("POST", f"{UPLOAD}/edits/{edit}/bundles?uploadType=media", token, data=f,
                          headers={"Content-Type": "application/octet-stream"}, timeout=1800)
        code = bundle["versionCode"]
        print(f"uploaded versionCode {code} ({a.bundle.stat().st_size // 1_000_000} MB)")
    staged = a.fraction is not None and a.fraction < 1
    status = "draft" if a.draft else "halted" if a.halt else "inProgress" if staged else "completed"
    release = {"versionCodes": [str(code)], "status": status,
               "releaseNotes": [{"language": k, "text": v} for k, v in notes.items()]}
    if staged:
        release["userFraction"] = a.fraction
    if a.priority:
        release["inAppUpdatePriority"] = a.priority  # read by lib/core/services/play_store.dart
    call("PUT", f"{API}/edits/{edit}/tracks/{a.track}", token, json={"track": a.track, "releases": [release]})
    call("POST", f"{API}/edits/{edit}:commit", token)
    print(f"committed: track {a.track}, release {status}" + (f" ({a.fraction:.0%})" if staged else ""))


if __name__ == "__main__":
    main()
