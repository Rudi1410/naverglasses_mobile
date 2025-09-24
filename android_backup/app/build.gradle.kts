plugins {
    id("com.android.application")
    // boleh tetap "kotlin-android", tapi versi AGP baru pakai id di bawah:
    id("org.jetbrains.kotlin.android")
    // Flutter plugin HARUS terakhir
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.naverglasses_mobile"
    compileSdk = flutter.compileSdkVersion

    // wajib utk maplibre_gl
    ndkVersion = "28.1.13356709"

    defaultConfig {
        applicationId = "com.example.naverglasses_mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
        // jika perlu instrumented test, tambahkan runner:
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
    }

    // Java 17 (GraphHopper & toolchain modern)
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    // kadang ada bentrok libc++_shared dari beberapa native lib
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
        resources {
            excludes += listOf(
                "META-INF/INDEX.LIST",
                "META-INF/DEPENDENCIES",
                "META-INF/AL2.0",
                "META-INF/LGPL2.1",
                "META-INF/NOTICE",
                "META-INF/LICENSE",
                "META-INF/LICENSE.txt",
                "META-INF/NOTICE.txt"
            )
        }
    }

    buildTypes {
        release {
            // biar `flutter run --release` jalan
            signingConfig = signingConfigs.getByName("debug")
            // kalau nanti aktifkan shrinker:
            // isMinifyEnabled = true
            // proguardFiles(
            //     getDefaultProguardFile("proguard-android-optimize.txt"),
            //     "proguard-rules.pro"
            // )
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // === GraphHopper (offline routing) ===
    implementation("com.graphhopper:graphhopper-core:9.1")
    implementation("org.slf4j:slf4j-android:1.7.36")
    implementation("com.carrotsearch:hppc:0.9.1")

    // (opsional) jika IDE/proguard ngeluh soal Jackson, bisa tambah:
    // implementation("com.fasterxml.jackson.core:jackson-databind:2.17.2")
    // implementation("com.fasterxml.jackson.core:jackson-core:2.17.2")
    // implementation("com.fasterxml.jackson.core:jackson-annotations:2.17.2")
}
