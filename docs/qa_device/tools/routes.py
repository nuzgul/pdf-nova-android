"""Tools-screen routing check: open every tool from the Tools list (list view, "All"), pick a sample PDF when the
document sheet appears, record the first labels of the screen that opens, go back. Usage: routes.py [skip-substrings,...]
"""
import sys, time
from qa import nodes, label, adb

PICK = "sample_10p.pdf"
SKIP = [s for s in (sys.argv[1].split(",") if len(sys.argv) > 1 else []) if s]


def title(n):
    return label(n).split(" / ")[0].split(". ")[0]


def tap(n):
    adb("shell", "input", "tap", str(n["x"]), str(n["y"]))


def screen(k=7):
    ns = nodes()
    return ns, " | ".join(label(n)[:50] for n in ns[:k] if label(n))


def on_tools(ns):
    return any("PDF NOVA, Outils" in label(n) for n in ns)


def back_to_tools():
    for _ in range(6):
        ns = nodes()
        if on_tools(ns):
            return True
        for want in ("Quitter", "Abandonner", "Ignorer les modifications", "Ne pas enregistrer"):
            m = [n for n in ns if label(n).startswith(want) and "C" in n["f"]]
            if m:
                tap(m[0])
                time.sleep(1)
                break
        else:
            adb("shell", "input", "keyevent", "KEYCODE_BACK")
            time.sleep(1.2)
    return on_tools(nodes())


done, still = [], 0
while still < 3:
    ns = nodes()
    tools = [n for n in ns if "C" in n["f"] and n["b"][2] - n["b"][0] > 900 and ". " in label(n) and 700 < n["y"] < 2080]
    new = [t for t in tools if title(t) not in done]
    if not new:
        adb("shell", "input", "swipe", "540", "1900", "540", "1100", "500")
        time.sleep(1)
        still += 1
        continue
    still = 0
    t = new[0]
    name = title(t)
    done.append(name)
    if any(s.lower() in name.lower() for s in SKIP):
        print(f"SKIP  {name}")
        continue
    tap(t)
    time.sleep(1.8)
    ns, s1 = screen()
    s2 = ""
    pick = [n for n in ns if label(n).startswith(PICK)]
    if any("Choisir un document" in label(n) or "Choisir des documents" in label(n) for n in ns) and pick:
        tap(pick[0])
        time.sleep(2.8)
        ns2, s2 = screen(9)
        # multi-pick sheets: confirm
        conf = [n for n in ns2 if label(n).startswith(("Continuer", "Suivant", "Valider", "Fusionner")) and "C" in n["f"]]
        if conf and "Choisir" in s2:
            tap(conf[0])
            time.sleep(2.5)
            _, s2 = screen(9)
    ok = back_to_tools()
    print(f"TOOL  {name}\n  open: {s1}\n  doc : {s2}\n  back: {'ok' if ok else 'STUCK'}", flush=True)
    if not ok:
        break
