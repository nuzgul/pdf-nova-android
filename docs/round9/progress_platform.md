# Round 9 progress - agent "platform" (items 25-29; owner text in OWNER_REQUEST.md)
Cannot run on a device (no phone, emulator not used): the orchestrator checks the notification on the emulator at the end.
Unit/widget tests only; nothing here was seen on a real notification shade yet.

- [x] #26 notification icon: `res/drawable/ic_stat_pdfnova.xml` (VectorDrawable, white alpha-only, 24 dp viewport, mark 20 dp tall = 2 dp padding),
  traced from `assets/branding/logo.png` by `tool/branding/make_notification_icon.py` (silhouette + two ribbon-wave slots, marching squares;
  `python tool/branding/make_notification_icon.py preview.png` also draws the 24 dp preview). The five old density PNGs (a flat blob) are deleted
  (minSdk 24 = vector small icons are fine). Accent colour = `@color/notification_accent` (#C62839, brand crimson). Large icon not used (the body is
  a toolbar row). Old vs new at 24 dp on dark/light bars: `docs/round9/notification_icon_preview.png`.
- [x] #25 quick actions default ON: `AppSettings.quickActions` defaults to true (a missing value = new install; a stored 'false' stays off).
  `syncQuickActions` (lib/app/app.dart): nothing before onboarding; after it (after the ad consent form) Android 13+ is asked for the notification
  permission ONCE (flag `quickActionsAsked` in the settings table), then the notification is (re)posted on every start; off = removed and never asked.
  Settings > Notifications / Quick actions: switch (key `quickActionsToggle`); on + notifications blocked = "Notifications are blocked for PDF NOVA."
  + Open settings button (re-checked and re-posted when the user comes back). Deep links unchanged (round 8): scan -> /scanner, edit_text -> /editor,
  sign -> /sign, ask_pdf -> /ai/ask, tested. Tests: test/widget/quick_actions_notification_test.dart (11).
- [x] #27 Settings order: Account & Plan (membership card = Pro status, sign in / profile, manage account, connected account, restore purchases),
  Appearance, Documents & Viewer, Scan & OCR, Storage, Cloud Drives & Sync, Processing & AI, Security & Privacy, Notifications & Quick Actions,
  Support, About. Rows only moved (Language -> Appearance, Night reading -> Appearance, Smart categories -> Documents). Test: settings_order_test.dart.
- [x] #28 `ClampedDescription` (lib/core/design_system/clamped_description.dart): max 2 lines + ellipsis, (i) only when clamped, tap = full text in
  `showPdfNovaSheet`/`PdfNovaSheetBody` (the Tools info sheet system). Used by every `StitchRow` subtitle (all Settings rows, vault, certificates) and the
  privacy note. Tools rows (`PdfNovaToolRow`, surfaces.dart: not mine) already clamp to 2 lines and always have the (i) -> `showToolInfo`.
  Test: clamped_description_test.dart.
- [x] #29 copy audit: Settings rows that repeated their title lost the description (theme, viewer mode, keep awake, OCR language, save location, ad
  privacy, privacy policy, app lock default); long ones shortened (cloud note, page format, vault sync, background, night reading); 17 Tools descriptions
  shortened; section titles per the new order. Strings in app_en.arb + tool/l10n/{fr,ar,es,de,it}_*.json (new keys in `*_r9platform.json`); 10 keys no
  screen used any more were removed. Not touched: toolAbout / toolUseCase (the full text the (i) sheet shows).
