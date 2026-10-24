"""Read-only snapshot of the Play Console configuration via the play-publisher service account.
Usage: python tool/play/console_snapshot.py [--key PATH]
Opens a temporary edit, reads app details / listings / tracks / testers / country availability, reads the Pro
products and (if the account may) Android vitals, then deletes the edit: nothing is committed or changed."""
import argparse
import json
import sys
from pathlib import Path

import requests
from requests.adapters import HTTPAdapter, Retry

sys.path.insert(0, str(Path(__file__).parent))
from upload_bundle import API, PACKAGE, access_token  # noqa: E402

http = requests.Session()  # retries: this PC sees transient TLS EOFs on googleapis
http.mount("https://", HTTPAdapter(max_retries=Retry(total=4, backoff_factor=1, allowed_methods=None)))
REPORTING = f"https://playdeveloperreporting.googleapis.com/v1beta1/apps/{PACKAGE}"


def get(url: str, token: str) -> dict:
    r = http.get(url, headers={"Authorization": f"Bearer {token}"}, timeout=60)
    if not r.ok:
        return {"error": f"{r.status_code} {r.text[:200]}"}
    return r.json() if r.text else {}


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--key", type=Path, default=Path.home() / ".paperly/keys/play-publisher.json")
    a = ap.parse_args()
    token = access_token(a.key)
    out = {}
    edit = http.post(f"{API}/edits", headers={"Authorization": f"Bearer {token}"}, json={}, timeout=60).json()["id"]
    try:
        e = f"{API}/edits/{edit}"
        out["details"] = get(f"{e}/details", token)
        out["listings"] = {l["language"]: {"title": l.get("title"), "short": len(l.get("shortDescription", "")),
                                           "full": len(l.get("fullDescription", ""))}
                           for l in get(f"{e}/listings", token).get("listings", [])}
        tracks = get(f"{e}/tracks", token).get("tracks", [])
        out["tracks"] = {t["track"]: [{k: r.get(k) for k in ("name", "status", "versionCodes", "userFraction")}
                                      for r in t.get("releases", [])] for t in tracks}
        for t in out["tracks"]:
            testers = get(f"{e}/testers/{t}", token)
            out.setdefault("testers", {})[t] = {"googleGroups": len(testers.get("googleGroups", []))} if "error" not in testers else testers
            ca = get(f"{e}/countryAvailability/{t}", token)
            out.setdefault("countries", {})[t] = ca if "error" in ca else {"restOfWorld": ca.get("restOfWorld"), "countries": len(ca.get("countries", []))}
    finally:
        http.delete(f"{API}/edits/{edit}", headers={"Authorization": f"Bearer {token}"}, timeout=60)
    subs = get(f"{API}/subscriptions", token)
    out["subscriptions"] = subs if "error" in subs else [
        {"id": s["productId"], "basePlans": [(b["basePlanId"], b.get("state"), (b.get("autoRenewingBasePlanType") or {}).get("billingPeriodDuration"),
                                              (b.get("autoRenewingBasePlanType") or {}).get("gracePeriodDuration"))
                                             for b in s.get("basePlans", [])]} for s in subs.get("subscriptions", [])]
    otp = get(f"{API}/oneTimeProducts", token)
    out["oneTimeProducts"] = otp if "error" in otp else [
        {"id": p["productId"], "options": [(o.get("purchaseOptionId"), o.get("state")) for o in p.get("purchaseOptions", [])]}
        for p in otp.get("oneTimeProducts", [])]
    out["vitals_crashRate"] = get(f"{REPORTING}/crashRateMetricSet", token)
    print(json.dumps(out, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()
