import java.util.Locale

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.naiyo.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.naiyo.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = 37
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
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

    // Rename release APKs directly in Gradle and mirror the renamed file into
    // outputs/flutter-apk alongside app-release.apk (which Flutter CLI expects).
    @Suppress("DEPRECATION")
    applicationVariants.configureEach {
        if (buildType.name != "release") return@configureEach

        val resolvedVersionName = (versionName ?: flutter.versionName).trim()
        val flavorPrefix =
            if (flavorName.isNotEmpty()) "_${flavorName.lowercase(Locale.ROOT)}" else ""
        val assembleTask = assembleProvider
        val packageTask = packageApplicationProvider
        val flutterApkDir = layout.buildDirectory.dir("outputs/flutter-apk")

        outputs.configureEach {
            val apkOutput = this as com.android.build.gradle.api.ApkVariantOutput
            val abi = apkOutput.getFilter(com.android.build.VariantOutput.FilterType.ABI)
            val abiSuffix = if (!abi.isNullOrEmpty()) "_$abi" else ""
            val renamedApkName = "naiyyo${flavorPrefix}_${resolvedVersionName}${abiSuffix}.apk"

            apkOutput.outputFileName = renamedApkName

            val sourceDir = packageTask.flatMap { it.outputDirectory }
            assembleTask.configure {
                doLast {
                    val sourceApk = sourceDir.get().file(renamedApkName).asFile
                    if (sourceApk.exists()) {
                        val targetDir = flutterApkDir.get().asFile
                        targetDir.mkdirs()
                        sourceApk.copyTo(targetDir.resolve(renamedApkName), overwrite = true)
                    }
                }
            }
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
