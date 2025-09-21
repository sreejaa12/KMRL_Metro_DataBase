plugins {
    // The FlutterFire plugin should be applied before the Flutter Gradle Plugin.
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin applies the Android Application and Kotlin plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.kmrldb"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    // The Flutter plugin automatically configures the Kotlin JVM target.
    // kotlinOptions {
    //     jvmTarget = JavaVersion.VERSION_11.toString()
    // }

    defaultConfig {
        applicationId = "com.example.kmrldb"
        minSdk = 23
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

flutter {
    source = "../.."
}

// This is not strictly necessary for this fix but is good practice to add.
dependencies {
    // Add any specific Android dependencies here.
}
