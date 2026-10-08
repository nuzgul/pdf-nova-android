# Round 9 progress - agent "platform" (items 25-29; owner text in OWNER_REQUEST.md)
Cannot run on a device (no phone, emulator not used): the orchestrator checks the notification on the emulator at the end.

- [x] #26 notification icon: `res/drawable/ic_stat_pdfnova.xml` (VectorDrawable, white alpha-only, 24 dp viewport, mark 20 dp tall = 2 dp padding),
  traced from `assets/branding/logo.png` by `tool/branding/make_notification_icon.py` (silhouette + two ribbon-wave slots, marching squares).
  The five old density PNGs (a flat blob) are deleted (minSdk 24 = vector small icons are fine). Accent colour = `@color/notification_accent` (#C62839, brand crimson).
  Large icon not used (the body is a toolbar row). Old vs new at 24 dp on dark/light bars: `docs/round9/notification_icon_preview.png`.
