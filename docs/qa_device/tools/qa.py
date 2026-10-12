"""Phone QA helper. Usage:
  qa.py dump [filter]        list UI nodes (text/desc, centre, flags)
  qa.py tap X Y | tapt TEXT [n]   tap coords / node whose text|desc contains TEXT (n-th match)
  qa.py shot NAME [scale]    screenshot -> shots/NAME.png (scaled, default 0.42)
  qa.py swipe X1 Y1 X2 Y2 [ms] | key KEYCODE | type TEXT | long X Y
  qa.py wait TEXT [secs]     wait until a node contains TEXT
  qa.py home                 press back until the app's Home tab
"""
import os, re, subprocess, sys, time, xml.etree.ElementTree as ET

ADB = r"C:\dev\android-sdk\platform-tools\adb.exe"
SER = os.environ.get("SER", "R5CX92TT0VB")
HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.environ.get("SHOTS", os.path.join(os.environ.get("TEMP", HERE), "novaqa_shots"))  # keep only chosen evidence in docs/qa_device/shots


def adb(*a, out=False):
    cmd = [ADB, "-s", SER] + list(a)
    if out:
        return subprocess.run(cmd, capture_output=True).stdout
    subprocess.run(cmd, capture_output=True)


def nodes():
    for _ in range(3):
        raw = adb("exec-out", "uiautomator", "dump", "/dev/tty", out=True).decode("utf-8", "replace")
        i = raw.find("<?xml")
        j = raw.rfind("</hierarchy>")
        if i >= 0 and j > 0:
            break
        time.sleep(0.7)
    else:
        return []
    root = ET.fromstring(raw[i : j + len("</hierarchy>")])
    res = []
    for n in root.iter("node"):
        t = (n.get("text") or "").strip()
        d = (n.get("content-desc") or "").strip()
        b = re.findall(r"\d+", n.get("bounds", "0,0,0,0"))
        x1, y1, x2, y2 = map(int, b)
        flags = "".join(k[0].upper() for k in ("clickable", "checked", "scrollable", "selected", "focused") if n.get(k) == "true")
        if n.get("enabled") == "false":
            flags += "x"
        if t or d or "C" in flags or "S" in flags:
            res.append(dict(t=t, d=d, x=(x1 + x2) // 2, y=(y1 + y2) // 2, b=(x1, y1, x2, y2), f=flags, cls=n.get("class", "").split(".")[-1], pkg=n.get("package", "")))
    return res


def label(n):
    s = n["t"] or ""
    if n["d"] and n["d"] != s:
        s = (s + " | " if s else "") + n["d"]
    return s.replace("\n", " / ")


def main():
    a = sys.argv[1:]
    c = a[0]
    if c == "dump":
        f = a[1].lower() if len(a) > 1 else None
        for k, n in enumerate(nodes()):
            s = label(n)
            if f and f not in s.lower():
                continue
            print(f"{k:3} [{n['f']:3}] ({n['x']},{n['y']}) {n['b'][2]-n['b'][0]}x{n['b'][3]-n['b'][1]} {s[:160]}")
    elif c == "tap":
        adb("shell", "input", "tap", a[1], a[2])
    elif c == "long":
        adb("shell", "input", "swipe", a[1], a[2], a[1], a[2], a[3] if len(a) > 3 else "900")
    elif c == "tapt":
        want = a[1].lower()
        idx = int(a[2]) if len(a) > 2 else 0
        m = [n for n in nodes() if want in label(n).lower()]
        if len(m) <= idx:
            print("NOT FOUND:", a[1])
            sys.exit(1)
        n = m[idx]
        adb("shell", "input", "tap", str(n["x"]), str(n["y"]))
        print("tapped", label(n)[:80], (n["x"], n["y"]))
    elif c == "wait":
        want = a[1].lower()
        end = time.time() + float(a[2] if len(a) > 2 else 15)
        while time.time() < end:
            if any(want in label(n).lower() for n in nodes()):
                print("found", a[1])
                return
            time.sleep(0.8)
        print("TIMEOUT waiting", a[1])
        sys.exit(1)
    elif c == "shot":
        os.makedirs(SHOTS, exist_ok=True)
        png = adb("exec-out", "screencap", "-p", out=True)
        p = os.path.join(SHOTS, a[1] + ".png")
        sc = float(a[2]) if len(a) > 2 else 0.42
        from PIL import Image
        import io
        im = Image.open(io.BytesIO(png))
        if sc < 1:
            im = im.resize((int(im.width * sc), int(im.height * sc)), Image.LANCZOS)
        im.save(p)
        print(p)
    elif c == "home":  # back until the app's Home tab (max 8 presses)
        for _ in range(8):
            if any("PDF NOVA, Accueil" in label(n) for n in nodes()):
                print("home")
                return
            adb("shell", "input", "keyevent", "KEYCODE_BACK")
            time.sleep(0.9)
        print("NOT HOME")
    elif c == "swipe":
        adb("shell", "input", "swipe", *a[1:])
    elif c == "key":
        adb("shell", "input", "keyevent", *a[1:])
    elif c == "type":
        adb("shell", "input", "text", a[1].replace(" ", "%s"))
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
