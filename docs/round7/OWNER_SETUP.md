# What the owner must create (round 7, item 12) — exact values

The app side is done. These need your own developer accounts, and the app secrets must be typed by you: the app never
contains a client secret, and Claude may not enter secrets. After each one, give me only the **public** id. I add it
to `config/firebase_*.json` / the build and test the real flow on the emulator and your phone.

## 1. Dropbox (connect, browse, import, save back)
1. https://www.dropbox.com/developers/apps → **Create app** → *Scoped access* → **Full Dropbox** → name `PDF NOVA`.
2. **Permissions** tab: tick `account_info.read`, `files.metadata.read`, `files.content.read`, `files.content.write` → *Submit*.
3. **Settings** tab → OAuth 2 → **Redirect URIs**: add both `com.pdfnova.app.oauth:/callback` and `com.pdfnova.app.qa.oauth:/callback`.
   **Allow public clients (Implicit Grant & PKCE)**: *Allow*.
4. Send me the **App key** (→ `PDFNOVA_DROPBOX_APP_KEY`). Do NOT send the App secret (not used).
5. Before going public, apply for **Production** status in the same console.

## 2. Microsoft — OneDrive / SharePoint (and optionally "Continue with Microsoft")
1. https://entra.microsoft.com → *App registrations* → **New registration**: name `PDF NOVA`; supported account types
   **Accounts in any organizational directory and personal Microsoft accounts**.
2. **Authentication** → *Add a platform* → **Mobile and desktop applications** → custom redirect URIs
   `com.pdfnova.app.oauth:/callback` and `com.pdfnova.app.qa.oauth:/callback`. If the portal refuses the single-slash form,
   add `com.pdfnova.app.oauth://callback` / `com.pdfnova.app.qa.oauth://callback` instead and tell me (one-line app change).
   **Allow public client flows: Yes**.
3. **API permissions** → Microsoft Graph → *Delegated*: `User.Read`, `offline_access`, `Files.ReadWrite` (OneDrive),
   `Files.ReadWrite.All` + `Sites.Read.All` (SharePoint; a work tenant admin may have to consent).
4. Send me the **Application (client) ID** (→ `PDFNOVA_MS_CLIENT_ID`). No secret for OneDrive.
5. Optional "Continue with Microsoft" sign-in: in the same registration add platform **Web** with redirect
   `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`, create a **client secret**. Then, in the Firebase console
   (project pdf-nova-2e8ae → Authentication → Sign-in method → Microsoft), paste the client id and the secret **yourself**.
   Tell me and I build with `PDFNOVA_MICROSOFT_SIGNIN=true`.

## 3. Facebook ("Continue with Facebook")
1. https://developers.facebook.com → My Apps → **Create app** → use case *Authenticate and request data from users with
   Facebook Login* → name `PDF NOVA`.
2. Facebook Login → Settings → **Valid OAuth Redirect URIs**: `https://pdf-nova-2e8ae.firebaseapp.com/__/auth/handler`.
3. Settings → Basic: add **Privacy Policy URL** and **User data deletion** URL (needed for Live mode). Add platform **Android**:
   packages `com.pdfnova.app` and `com.pdfnova.app.qa`, class `com.pdfnova.app.MainActivity`, **Key Hashes**
   `12tsfJp3M5hIefFW6V5vuxfCPWs=` (release/QA upload key) and `Rh9GJYHqIZHh1U7b79xqW1jAdbw=` (debug). Add the Google Play
   app-signing key hash later (Play Console → App integrity).
4. Permissions: `email`, `public_profile` (no review needed). Switch the app to **Live**.
5. Firebase console → Authentication → Sign-in method → **Facebook**: enable, paste **App ID + App secret yourself**.
   Tell me and I build with `PDFNOVA_FACEBOOK_SIGNIN=true`.

## 4. Google Drive (you chose not to accept the Google API data policy yet)
Google Cloud console (project pdf-nova-2e8ae) → enable **Google Drive API** → **OAuth consent screen**: app name, support
e-mail, privacy policy URL, audience External + Testing, add your accounts as test users, scopes `drive.file` (+ `drive.readonly`,
restricted: needs Google verification/CASA before production). The Android OAuth clients already exist (created by Firebase).

## 5. Firebase account linking setting
Firebase console → Authentication → Settings → **User account linking**: keep *Link accounts that use the same email* (default).
The app then links a second method only after you sign in with the first one.
