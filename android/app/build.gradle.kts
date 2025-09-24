plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android") // boleh "kotlin-android", tapi ini yang direkomendasikan
    // Flutter Gradle Plugin harus setelah Android & Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.naverglasses_mobile"
    compileSdk = flutter.compileSdkVersion

    // Jika kamu masih pakai MapLibre/native lib: gunakan NDK versi ini.
    // Aman juga kalau tidak dipakai (akan diabaikan).
    ndkVersion = "28.1.13356709"

    defaultConfig {
        applicationId = "com.example.naverglasses_mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Multidex aman diaktifkan
        multiDexEnabled = true

        // Ambil API key Google Maps dari local.properties
        // Tambahkan: GOOGLE_MAPS_API_KEY=PASTE_KEY di android/local.properties
        manifestPlaceholders["GOOGLE_MAPS_API_KEY"] =
            (project.findProperty("GOOGLE_MAPS_API_KEY") as String?) ?: ""
    }

    // Gunakan toolchain modern (Java 17)
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    // Hindari konflik resource dari lib besar
    packaging {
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
            // sementara pakai debug keystore agar `flutter run --release` tetap jalan
            signingConfig = signingConfigs.getByName("debug")
            // Jika nanti aktifkan shrinking/proguard, tambahkan rules:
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

// dependencies khusus tidak wajib untuk google_maps_flutter.
// Tambah ini hanya jika minSdk < 21 atau kena error multidex.
// dependencies {
//     implementation("androidx.multidex:multidex:2.0.1")
// }
