"""One Free-plan operation: Remove metadata on DOC (default one_page.pdf), Apply, Done; closes test interstitials with
their X. Prints what the tool showed instead of a result (e.g. the Free limit sheet). Usage: meta_op.py [DOC]"""
import sys, time
import qa
from qa import nodes, label, adb

DOC = sys.argv[1] if len(sys.argv) > 1 else "one_page.pdf"


def tap(n):
    qa.guard()
    adb("shell", "input", "tap", str(n["x"]), str(n["y"]))


def close_ad():
    for _ in range(3):
        if "AdActivity" not in qa.focus():
            return
        time.sleep(3)
        adb("shell", "input", "tap", "1016", "157")
        time.sleep(2)


def find(pred, tries=4):
    for _ in range(tries):
        m = [n for n in nodes() if pred(n)]
        if m:
            return m[0]
        time.sleep(1)
    return None


adb("shell", "input", "tap", "675", "2212")
time.sleep(1.5)
close_ad()
adb("shell", "input", "tap", "859", "176")
time.sleep(1)
adb("shell", "input", "text", "metadonnees")
time.sleep(1.2)
t = find(lambda n: label(n).startswith("Supprimer les métadonnées."))
tap(t)
time.sleep(1.5)
d = None
for _ in range(4):
    d = find(lambda n: label(n).startswith(DOC + ".") and n["y"] < 2250, 1)
    if d:
        break
    qa.guard()
    adb("shell", "input", "swipe", "540", "2000", "540", "1000", "400")
    time.sleep(0.8)
tap(d)
time.sleep(3)
a = find(lambda n: label(n).startswith("Appliquer") and "C" in n["f"])
if a is None:
    print("no Apply:", [label(n)[:60] for n in nodes()][:12])
    sys.exit(1)
tap(a)
time.sleep(4)
close_ad()
ns = nodes()
print([label(n)[:90] for n in ns if "créé" in label(n) or "opération" in label(n) or "Pro" in label(n) or "annonce" in label(n).lower()][:6])
done = [n for n in ns if label(n) == "Terminé" and "C" in n["f"]]
if done:
    tap(done[-1])
    time.sleep(3)
    close_ad()
for _ in range(4):
    if any("PDF NOVA, Outils" in label(n) for n in nodes()):
        break
    qa.guard()
    adb("shell", "input", "keyevent", "KEYCODE_BACK")
    time.sleep(1)
