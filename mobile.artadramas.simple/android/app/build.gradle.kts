plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.picasso.artadramas"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        getByName("debug") {
            // Galaxy A04 installs from Downloads with a parser that rejects
            // APKs signed only with scheme v2.
            enableV1Signing = true
            enableV2Signing = true
            enableV3Signing = true
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.picasso.artadramas"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // Galaxy A04 (Android 12–14) rejects sideloaded packages that target 36.
        targetSdk = 34
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Galaxy A04 (Android 12) rejects the package when native libs are stored
    // uncompressed. Compress them so the installer can extract them.
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }
}

flutter {
    source = "../.."
}

gradle.projectsEvaluated {
    tasks.named("assembleRelease").configure {
        doLast {
            val version = android.defaultConfig.versionName ?: "0"
            val dir = layout.buildDirectory.dir("outputs/flutter-apk").get().asFile
            val src = dir.resolve("app-release.apk")
            if (!src.exists()) {
                return@doLast
            }
            val sdk = android.sdkDirectory.resolve("build-tools")
            val tools = sdk.listFiles()
                ?.filter { it.isDirectory && it.resolve("apksigner.bat").exists() }
                ?.maxByOrNull { it.name }
                ?: return@doLast
            val keystore = File(System.getProperty("user.home"), ".android/debug.keystore")
            if (!keystore.exists()) {
                return@doLast
            }
            exec {
                commandLine("python", rootProject.file("patch_so_align.py").absolutePath, src.absolutePath)
            }
            val aligned = dir.resolve("app-release-aligned.apk")
            exec {
                commandLine(tools.resolve("zipalign.exe").absolutePath, "-f", "-p", "4", src.absolutePath, aligned.absolutePath)
            }
            aligned.copyTo(src, overwrite = true)
            aligned.delete()
            exec {
                commandLine(
                    tools.resolve("apksigner.bat").absolutePath,
                    "sign",
                    "--ks", keystore.absolutePath,
                    "--ks-pass", "pass:android",
                    "--key-pass", "pass:android",
                    "--ks-key-alias", "androiddebugkey",
                    "--alignment-preserved", "true",
                    "--min-sdk-version", "21",
                    "--v1-signing-enabled", "true",
                    "--v2-signing-enabled", "true",
                    "--v3-signing-enabled", "true",
                    src.absolutePath,
                )
            }
            src.copyTo(dir.resolve("mobile.artadramas.simple.$version.apk"), overwrite = true)
        }
    }
}
