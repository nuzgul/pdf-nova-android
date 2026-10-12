"""Opens page tools with a sample PDF and lists the bottom action buttons shown before any change (owner rule: no
Save / Apply until a real change). Usage: dirty_check.py "Tool title 1" "Tool title 2" ...  (search words typed ASCII)"""
import sys, time
from qa import nodes, label, adb

ACTION = ("Appliquer", "Enregistrer", "Exporter", "Ajouter", "Signer", "Créer", "Insérer", "Rogner", "Diviser", "Fusionner", "Compresser", "Convertir")


def tap(n):
    adb("shell", "input", "tap", str(n["x"]), str(n["y"]))


for spec in sys.argv[1:]:
    query, title = spec.split("=") if "=" in spec else (spec, spec)
    adb("shell", "input", "tap", "859", "176")  # Tools search
    time.sleep(1)
    adb("shell", "input", "text", query.replace(" ", "%s"))
    time.sleep(1.2)
    m = [n for n in nodes() if label(n).startswith(title + ".")]
    if not m:
        print("NOT FOUND", title)
    else:
        tap(m[0])
        time.sleep(1.5)
        for _ in range(4):
            p = [n for n in nodes() if label(n).startswith("sample_10p.pdf") and n["y"] < 2250]
            if p:
                break
            adb("shell", "input", "swipe", "540", "2000", "540", "1000", "400")
            time.sleep(0.8)
        if p:
            tap(p[0])
            time.sleep(3)
        ns = nodes()
        btns = [label(n)[:40] for n in ns if "C" in n["f"] and n["y"] > 1950 and n["b"][2] - n["b"][0] > 500]
        print(f"{title}: bottom buttons {btns or 'none'}", flush=True)
    for _ in range(4):  # back to the search page / Tools
        if any("PDF NOVA, Outils" in label(n) for n in nodes()):
            break
        adb("shell", "input", "keyevent", "KEYCODE_BACK")
        time.sleep(1)
