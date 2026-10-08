# What the owner must create (round 7, item 12) — exact values

The app side is done. These need your own developer accounts, and the app secrets must be typed by you: the app never
contains a client secret, and Claude may not enter secrets. After each one, give me only the **public** id. I add it
to `config/firebase_*.json` / the build and test the real flow on the emulator and your phone.

## 1–3. Dropbox, Microsoft (OneDrive + sign-in), Facebook — superseded
Use **`docs/round9/OWNER_CLOUD_AUTH.md`** (round 9): redirect URIs are now `com.pdfnova.app.oauth://callback` and
`com.pdfnova.app.qa.oauth://callback` (double slash), OneDrive asks only `offline_access User.Read Files.ReadWrite`
(no SharePoint scopes), Microsoft sign-in uses its own Entra registration, and Facebook needs the Facebook Android SDK
(owner decision) — `PDFNOVA_FACEBOOK_SIGNIN` no longer exists.

## 4. Google Drive (you chose not to accept the Google API data policy yet)
Google Cloud console (project pdf-nova-2e8ae) → enable **Google Drive API** → **OAuth consent screen**: app name, support
e-mail, privacy policy URL, audience External + Testing, add your accounts as test users, scopes `drive.file` (+ `drive.readonly`,
restricted: needs Google verification/CASA before production). The Android OAuth clients already exist (created by Firebase).

## 5. Firebase account linking setting
Firebase console → Authentication → Settings → **User account linking**: keep *Link accounts that use the same email* (default).
The app then links a second method only after you sign in with the first one.
