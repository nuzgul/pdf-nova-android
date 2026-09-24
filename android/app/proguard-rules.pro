# ML Kit optional script models are not bundled (Latin only); silence R8 about them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**

# Tesseract4Android: native code reads/writes these fields and calls back by name (JNI) — never rename.
-keep class com.googlecode.tesseract.android.** { *; }
-keep class com.googlecode.leptonica.android.** { *; }

# Web → PDF uses the printing plugin's helper in android.print (reaches package-private print callbacks).
-keep class android.print.PdfConvert { *; }
-keep class android.print.PdfConvert$* { *; }

# WorkManager (pulled in by Google Mobile Ads / Play services) instantiates its Room database by reflection
# (`WorkDatabase_Impl`); R8 full mode removed the constructor and the release app crashed at startup.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.** { *; }
