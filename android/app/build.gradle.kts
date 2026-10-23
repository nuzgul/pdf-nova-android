import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (never committed) pointing at the upload keystore. See
// docs/PLAY_STORE_READINESS.md. Without it a release build stops, unless PDFNOVA_DEBUG_SIGNED_RELEASE=1 is set for
// a local test build: an app signed with the public Android debug key is what Play Protect blocks when sideloaded,
// and Play Console refuses it.
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val debugSignedRelease = System.getenv("PDFNOVA_DEBUG_SIGNED_RELEASE") == "1"

// `flutter build apk --target-platform android-arm64` passes -Ptarget-platform: package only those ABIs, so the
// prebuilt ML Kit / Tesseract libraries don't add an x86_64 copy to a phone APK. App bundles keep both (Play
// delivers one ABI per device).
val abiFor = mapOf("android-arm64" to "arm64-v8a", "android-x64" to "x86_64")
val targetAbis = (project.findProperty("target-platform") as String?)
    ?.split(',')?.mapNotNull { abiFor[it.trim()] }?.takeIf { it.isNotEmpty() }
    ?: listOf("arm64-v8a", "x86_64")

// Google's official AdMob *test* app id: used only while realAdmobAppId is still empty.
val testAdmobAppId = "ca-app-pub-3940256099942544~3347511713"
// ADMOB_REAL_IDS: the PDF NOVA app id from the AdMob console (account pub-5253905403745879, hanoonlabs), used by
// both flavors (Google's sample ad units work under any app id). -PadmobAppId=… still overrides it.
val realAdmobAppId = "ca-app-pub-5253905403745879~1499686366"

// The build's --dart-define values (Flutter hands them to Gradle base64-encoded): the Facebook app id / client token
// reach the manifest from the same defines the Dart side reads (FirebaseSetup.facebookConfigured), one source of truth.
val dartDefines: Map<String, String> = (project.findProperty("dart-defines") as String?)
    ?.split(',')
    ?.mapNotNull { runCatching { String(Base64.getDecoder().decode(it)) }.getOrNull() }
    ?.mapNotNull { d -> d.split('=', limit = 2).takeIf { it.size == 2 }?.let { it[0] to it[1] } }
    ?.toMap() ?: emptyMap()
val facebookAppId = dartDefines["PDFNOVA_FACEBOOK_APP_ID"].orEmpty()

android {
    namespace = "com.pdfnova.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.pdfnova.app"
        minSdk = 24
        targetSdk = 36 // Google Play: new apps and updates must target Android 16 (API 36)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // 64-bit only for now: this machine's NDK r28c armv7 runtime makes ld.lld crash (see docs/BUILDING.md).
        ndk { abiFilters += targetAbis }
        manifestPlaceholders["admobAppId"] =
            (project.findProperty("admobAppId") as String?) ?: realAdmobAppId.ifEmpty { testAdmobAppId }
        // "fb" + id: an all-digit meta-data value would be read as a number, which the Facebook SDK rejects. Without an
        // id the login return scheme is a dead one, never plain "fb" (the Facebook app's own links would offer us).
        manifestPlaceholders["facebookAppId"] = "fb$facebookAppId"
        manifestPlaceholders["facebookClientToken"] = dartDefines["PDFNOVA_FACEBOOK_CLIENT_TOKEN"].orEmpty()
        manifestPlaceholders["facebookScheme"] = if (facebookAppId.isEmpty()) "pdfnova-facebook-unset" else "fb$facebookAppId"
    }

    // Prebuilt AARs (ML Kit, Tesseract…) still carry armeabi-v7a libs, but Flutter and plugin CMake libs are 64-bit
    // only here. A half-filled armeabi-v7a folder would let Play install on 32-bit phones and crash, so drop it.
    packaging {
        jniLibs {
            excludes += listOf("lib/armeabi-v7a/**", "lib/armeabi/**")
            // An APK built for some ABIs carries only those (the Flutter plugin resets ndk.abiFilters, not this).
            excludes += listOf("arm64-v8a", "x86_64").filter { it !in targetAbis }.map { "lib/$it/**" }
        }
    }

    // prod: the Play Store app (real Google Play Billing entitlement), id com.pdfnova.android (com.pdfnova.app was
    // already taken on Play, 2026-10-23).
    // qa: internal testing only. Its own application id (com.pdfnova.app.qa, installs beside prod and can never be
    // uploaded as the store app) and the only build where the Dart side unlocks Pro (AppConfig.qaPro checks appFlavor).
    // Flavor-specific app names (resValue) need the feature switched on explicitly since AGP 8.
    buildFeatures {
        resValues = true
    }

    flavorDimensions += "channel"
    productFlavors {
        // flutter_appauth (Dropbox / Microsoft OAuth with PKCE): the custom scheme of the redirect URI, one per flavor so
        // a login started in the QA app never lands in the prod app (lib/core/cloud/cloud_drives.dart CloudConfig.redirectUri;
        // both URIs are registered with Dropbox and Microsoft).
        create("prod") {
            dimension = "channel"
            applicationId = "com.pdfnova.android"
            resValue("string", "app_name", "PDF NOVA")
            manifestPlaceholders["appAuthRedirectScheme"] = "com.pdfnova.app.oauth"
        }
        create("qa") {
            dimension = "channel"
            applicationIdSuffix = ".qa"
            versionNameSuffix = "-qa"
            resValue("string", "app_name", "PDF NOVA QA")
            manifestPlaceholders["appAuthRedirectScheme"] = "com.pdfnova.app.qa.oauth"
        }
    }

    signingConfigs {
        if (keystoreProperties.isNotEmpty()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug").takeIf { debugSignedRelease }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

gradle.taskGraph.whenReady {
    // The QA flavor unlocks Pro for testers: it must never become a Play upload.
    if (allTasks.any { it.project == project && it.name.startsWith("bundleQa") }) {
        throw GradleException("The qa flavor is for internal APKs only; build the Play bundle with --flavor prod.")
    }
    val release = allTasks.any { it.project == project && Regex("^(assemble|bundle|package)(Prod|Qa)?Release$").matches(it.name) }
    if (release && keystoreProperties.isEmpty && !debugSignedRelease) {
        throw GradleException(
            "Release builds need android/key.properties (the upload keystore); see docs/PLAY_STORE_READINESS.md. " +
                "For a local test build only: set PDFNOVA_DEBUG_SIGNED_RELEASE=1 (debug key, blocked by Play Protect).",
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Tesseract 4 (Apache-2.0) for Arabic OCR — ML Kit has no Arabic model. Bridged in MainActivity.
    implementation(files("libs/tesseract4android-release.aar"))
    // Biometric app lock (local_auth): its prompt needs an AppCompat window theme on Android 8 and older.
    implementation("androidx.appcompat:appcompat:1.7.1")
    // Round 14: MainActivity asks Play services whether Google's document scanner module is ready (the plugin
    // google_mlkit_document_scanner uses the same artifact; ModuleInstall comes from play-services-base).
    implementation("com.google.android.gms:play-services-mlkit-document-scanner:16.0.0")
    implementation("com.google.android.gms:play-services-base:18.5.0")
}
