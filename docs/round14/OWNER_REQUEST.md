# Round 14 — owner request (2026-10-12, full text)

Context: the "Image scan test" chat (2026-10-12 ~00:15). After trying Google's ML Kit scanner (QA button) side by
side with ours, the owner wrote:

> well google scan better for object and same files , how about switch automaticly ,in where our scan fail google
> step in automaticly and with no adding extra time like if its object or doc on hand or busy desk (where our scan
> fail )? can that be possible ? also important is no add time to scan which is already taking so much

Claude's answer (summary): Google's scanner cannot take a photo our camera already shot (it only works through its own
camera screen), so the switch must happen BEFORE the shutter: our live analysis decides "object / busy background /
not finding the edges" in the first second and hands over to Google's camera; normal documents cost zero extra time;
ID / double-sided / book modes stay ours; phones without Google Play services keep ours; the Play Data safety form must
mention ML Kit's usage data. Measure the trigger on the 10 real object photos and our document photos before building.
Choice: (a) automatic switch, (b) a suggested "Use Google for objects" chip.

Owner's answer (new chat, 2026-10-12, full text):

> a) Automatic: the app switches by itself, as you asked.
> plus add button right of take photo button , switch mode which can also switch manualy
