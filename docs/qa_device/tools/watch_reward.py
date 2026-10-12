"""Starts the rewarded test ad from the app's 'Regarder la pub' button, waits for 'Récompense accordée', closes it
with the X (never taps the ad itself), prints what the app shows next."""
import time
import qa
from qa import nodes, label, adb

b = [n for n in nodes() if label(n).startswith("Regarder la pub") and "C" in n["f"]]
qa.guard()
adb("shell", "input", "tap", str(b[0]["x"]), str(b[0]["y"]))
for _ in range(25):
    time.sleep(2)
    if any("Récompense accordée" in label(n) or "Reward granted" in label(n) for n in nodes()):
        break
time.sleep(1)
if "AdActivity" in qa.focus():
    adb("shell", "input", "tap", "1017", "157")
time.sleep(4)
print(qa.focus())
print([label(n)[:90] for n in nodes() if label(n)][:10])
