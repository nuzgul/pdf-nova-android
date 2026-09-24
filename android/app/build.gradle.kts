import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (never committed). See docs/RELEASING.md.
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

// Google's official AdMob *test* app id. Release builds must pass -PadmobAppId=ca-app-pub-XXX~YYY.
val testAdmobAppId = "ca-app-pub-3940256099942544~3347511713"

android {
    namespace = "com.paperly.mobile"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.paperly.mobile"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // 64-bit only for now: this machine's NDK r28c armv7 runtime makes ld.lld crash (see docs/BUILDING.md).
        ndk { abiFilters += listOf("arm64-v8a", "x86_64") }
        manifestPlaceholders["admobAppId"] =
            (project.findProperty("admobAppId") as String?) ?: testAdmobAppId
    }

    // Prebuilt AARs (ML Kit, Tesseract…) still carry armeabi-v7a libs, but Flutter and plugin CMake libs are 64-bit
    // only here. A half-filled armeabi-v7a folder would let Play install on 32-bit phones and crash, so drop it.
    packaging {
        jniLibs { excludes += listOf("lib/armeabi-v7a/**", "lib/armeabi/**") }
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
            // Falls back to debug signing only so `flutter run --release` works locally;
            // a Play upload must be built with key.properties present.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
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
}
