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
PKG = os.environ.get("PKG", "com.pdfnova.app.qa")  # com.pdfnova.android for the Play-installed prod build
HERE = os.path.dirname(os.path.abspath(__file__))
SHOTS = os.environ.get("SHOTS", os.path.join(os.environ.get("TEMP", HERE), "novaqa_shots"))  # keep only chosen evidence in docs/qa_device/shots


def adb(*a, out=False):
    cmd = [ADB, "-s", SER] + list(a)
    if out:
        return subprocess.run(cmd, capture_output=True).stdout
    subprocess.run(cmd, capture_output=True)


# Inputs go only to PDF NOVA or windows it opened (system file picker, permission dialogs, Google sign-in / share):
# the owner may be using the phone (2026-10-12: a WhatsApp reply was being typed in the notification shade).
ALLOWED = (PKG, "com.google.android.documentsui", "com.android.documentsui", "permissioncontroller", "com.google.android.gms",
           "com.android.intentresolver", "com.android.camera", "com.sec.android.app.camera", "com.google.android.apps.photos", "photopicker")


def focus():
    out = subprocess.run([ADB, "-s", SER, "shell", "dumpsys", "window", "displays"], capture_output=True).stdout.decode("utf-8", "replace")
    m = re.search(r"mCurrentFocus=Window\{\S+ \S+ ([^}\s]+)", out)
    return m.group(1) if m else "?"


def guard():
    time.sleep(0.5)  # HyperOS (Xiaomi) drops a tap sent right after a uiautomator dump
    f = focus()
    if not any(a in f for a in ALLOWED) or "NotificationShade" in f or "AdActivity" in f:  # never interact with ads
        print("BLOCKED: focused window is", f)
        sys.exit(3)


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
        guard()
        adb("shell", "input", "swipe", a[1], a[2], a[1], a[2], "110")  # a 0 ms tap is often dropped on HyperOS
    elif c == "long":
        guard()
        adb("shell", "input", "swipe", a[1], a[2], a[1], a[2], a[3] if len(a) > 3 else "900")
    elif c == "tapt":
        want = a[1].lower()
        idx = int(a[2]) if len(a) > 2 else 0
        m = [n for n in nodes() if want in label(n).lower()]
        if len(m) <= idx:
            print("NOT FOUND:", a[1])
            sys.exit(1)
        n = m[idx]
        guard()
        adb("shell", "input", "swipe", str(n["x"]), str(n["y"]), str(n["x"]), str(n["y"]), "110")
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
    elif c == "closead":  # the test interstitial's X (top-right), only when an ad has focus
        if "AdActivity" in focus():
            time.sleep(3)
            adb("shell", "input", "tap", "1016", "157")
            time.sleep(2)
        print(focus())
    elif c == "home":  # back until the app's Home tab (max 8 presses)
        for _ in range(8):
            ns = nodes()
            if any("PDF NOVA, Accueil" in label(n) for n in ns):
                print("home")
                return
            if not any(n["pkg"] == PKG for n in ns):  # never press back outside the app: bring it to the front instead
                adb("shell", "am", "start", "-n", PKG + "/com.pdfnova.app.MainActivity")
                time.sleep(2)
                continue
            adb("shell", "input", "keyevent", "KEYCODE_BACK")
            time.sleep(0.9)
        print("NOT HOME")
    elif c == "swipe":
        guard()
        # A swipe across an open keyboard glide-types (stray "6"s): close it first.
        ime = lambda: "mInputShown=true" in subprocess.run([ADB, "-s", SER, "shell", "dumpsys", "input_method"], capture_output=True).stdout.decode("utf-8", "replace")
        if ime():
            adb("shell", "input", "keyevent", "KEYCODE_BACK")  # with the keyboard up, back only hides it
            time.sleep(0.6)
            if ime():
                print("BLOCKED: keyboard still open, swipe skipped")
                sys.exit(3)
        adb("shell", "input", "swipe", *a[1:])
    elif c == "key":
        guard()
        adb("shell", "input", "keyevent", *a[1:])
    elif c == "type":
        guard()
        adb("shell", "input", "text", a[1].replace(" ", "%s"))
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
