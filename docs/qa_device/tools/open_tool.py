"""Open a tool from the Tools tab on a fixture. Usage: open_tool.py "<tool label prefix>" [file.pdf]
Uses the tool search, then the document sheet (recent list, else Import from device -> picker Recents)."""
import sys, time
from qa import nodes, label, adb, guard


def tap(n):
    guard()
    adb("shell", "input", "swipe", str(n["x"]), str(n["y"]), str(n["x"]), str(n["y"]), "110")


def find(want, tries=8, exact_start=False):
    for _ in range(tries):
        for n in nodes():
            s = label(n)
            if (s.startswith(want) if exact_start else want.lower() in s.lower()):
                return n
        time.sleep(0.8)
    return None


tool, fname = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else None)
adb("shell", "am", "start", "-n", "com.pdfnova.app.qa/com.pdfnova.app.MainActivity")
time.sleep(1)
for _ in range(6):  # back to a tab bar
    if find("Tools", 1, True) and find("Settings", 1, True):
        break
    adb("shell", "input", "keyevent", "4")
    time.sleep(1)
tap(find("Tools", exact_start=True))
time.sleep(1.2)
tap(find("Search", exact_start=True))  # app search (top bar)
time.sleep(1.2)
adb("shell", "input", "text", tool.replace("&", "").replace("  ", " ").replace(" ", "%s"))
time.sleep(1.5)
n = find(tool, 3, True)
if n and n["y"] < 300:  # the search field itself
    n = [m for m in nodes() if label(m).startswith(tool) and m["y"] > 300]
    n = n[0] if n else None
if not n:
    print("TOOL NOT FOUND", tool)
    sys.exit(1)
tap(n)
time.sleep(2)
if fname:
    n = find(fname + ".", 3, True)
    if not n:
        tap(find("Import from device"))
        time.sleep(2.5)
        n = find(fname, 4, True)
        if not n:  # not in Recents: search the picker
            tap(find("Rechercher") or find("Search"))
            time.sleep(1)
            adb("shell", "input", "text", fname.rsplit(".", 1)[0].replace(" ", "%s"))
            adb("shell", "input", "keyevent", "66")
            time.sleep(3)
            n = find(fname, 4, True)
    if not n:
        print("FILE NOT FOUND", fname)
        sys.exit(1)
    tap(n)
    time.sleep(3)
for n in nodes()[:14]:
    print(f"({n['x']},{n['y']}) {label(n)[:110]}")
