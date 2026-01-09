plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")

    // 🔥 WAJIB
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.caption"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.caption"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {

    // ✅ Firebase BOM (STABIL)
    implementation(platform("com.google.firebase:firebase-bom:33.4.0"))

    // ✅ Firebase Auth (TANPA -ktx)
    implementation("com.google.firebase:firebase-auth")

    // ✅ Google Sign-In (TANPA versi)
    implementation("com.google.android.gms:play-services-auth")
}

flutter {
    source = "../.."
}
