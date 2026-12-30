import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseSigning = keystorePropertiesFile.exists()
if (hasReleaseSigning) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

android {
    namespace = "com.traspac.vetclinic"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.traspac.vetclinic"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                val requiredKeys = listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
                val missing = requiredKeys.filter { keystoreProperties.getProperty(it).isNullOrBlank() }
                if (missing.isEmpty()) {
                    storeFile = file(keystoreProperties.getProperty("storeFile"))
                    storePassword = keystoreProperties.getProperty("storePassword")
                    keyAlias = keystoreProperties.getProperty("keyAlias")
                    keyPassword = keystoreProperties.getProperty("keyPassword")
                }
            }
        }
    }

    buildTypes {
        release {
            // Never sign release APKs/AABs with the debug keystore.
            if (hasReleaseSigning && signingConfigs.findByName("release")?.storeFile != null) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

gradle.taskGraph.whenReady {
    val buildingRelease = allTasks.any {
        val name = it.name.lowercase()
        name.contains("release") && (name.contains("assemble") || name.contains("bundle") || name.contains("package"))
    }
    if (buildingRelease) {
        val missingOrIncomplete = !hasReleaseSigning ||
            listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
                .any { keystoreProperties.getProperty(it).isNullOrBlank() }
        if (missingOrIncomplete) {
            throw GradleException(
                "Release signing configuration missing: create android/key.properties (see android/key.properties.example) and never sign release builds with debug keys."
            )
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
