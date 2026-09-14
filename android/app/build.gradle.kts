plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// Read properties using Gradle's file reading
fun readProperty(propertyFile: File, key: String): String? {
    if (!propertyFile.exists()) return null
    return propertyFile.readLines()
        .find { it.startsWith("$key=") }
        ?.substringAfter("=")
        ?.trim()
}

val localPropertiesFile = rootProject.file("local.properties")
val flutterVersionCode = readProperty(localPropertiesFile, "flutter.versionCode") ?: "1"
val flutterVersionName = readProperty(localPropertiesFile, "flutter.versionName") ?: "1.0"

// Read keystore properties
val keystorePropertiesFile = rootProject.file("key.properties")

android {
    namespace = "com.isoil.krishimanage"
    compileSdk = 36
    ndkVersion = "30.0.14904198"

//    splits {
//        abi {
//            isEnable = true
//            reset()
//            include("armeabi-v7a", "arm64-v8a")
//            isUniversalApk = false
//        }
//    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    sourceSets {
        getByName("main").java.srcDirs("src/main/kotlin")
    }

    defaultConfig {
        applicationId = "com.isoil.krishimanage"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutterVersionCode.toInt()
        versionName = flutterVersionName
        multiDexEnabled = true
    }

//    packaging {
//        jniLibs {
//            // This tells the Android Gradle Plugin to NOT strip debug symbols from all native libraries (*.so)
//            // This is a temporary workaround for the 'failed to strip debug symbols' error.
//            keepDebugSymbols.add("**/*.so")
//        }
//    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {

                val keyAlias =
                    readProperty(keystorePropertiesFile, "keyAlias")
                        ?: ""

                val keyPassword =
                    readProperty(keystorePropertiesFile, "keyPassword")
                        ?: ""

                val storeFilePath =
                    readProperty(keystorePropertiesFile, "storeFile")
                        ?: ""

                val storePassword =
                    readProperty(keystorePropertiesFile, "storePassword")
                        ?: ""

                this.keyAlias = keyAlias
                this.keyPassword = keyPassword
                this.storeFile = file(storeFilePath)
                this.storePassword = storePassword
            }
        }
    }

    buildTypes {
        getByName("debug") {
            // Use the default debug signing config created by Flutter
            isDebuggable = true
            signingConfig = signingConfigs.getByName("debug")
        }
        getByName("release") {

            signingConfig = signingConfigs.getByName("debug")

            isDebuggable = false

            isMinifyEnabled = false
            isShrinkResources = false

            isCrunchPngs = true
            isZipAlignEnabled = true
        }
    }

    buildFeatures {
        buildConfig = true
    }

    lint {
        checkReleaseBuilds = false
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk7:1.9.22")
    implementation(platform("com.google.firebase:firebase-bom:32.2.0"))
    implementation("com.google.firebase:firebase-messaging-ktx")
    implementation("com.google.firebase:firebase-analytics-ktx")
}
