// cSpell: ignore flavorizr proguard androiddebugkey

import java.util.Properties
// import com.android.build.gradle.internal.dsl.SigningConfig
import com.android.build.api.dsl.SigningConfig

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.kakabaev.mk_template_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.kakabaev.mk_template_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Create default signing configs. 
    signingConfigs {

        // For debug version, we use standard SDK's debug.keystore file for all builds.
        // This is safe as all builds are not for public distribution.
        // This is already defined in signingConfigs and looks like this:
        // create("debug") {
        //     storeFile = file("${System.getProperty("user.home")}/.android/debug.keystore")
        //     storePassword = "android"
        //     keyAlias = "androiddebugkey"
        //     keyPassword = "android"
        // }

        fun addSigningConfigForFlavor(flavorName: String) {
            val signingConfigName = "${flavorName}"
            create(signingConfigName) {
                // println("Adding signing config for flavor '$flavorName'")
                val keystoreProps = Properties()
                val keystoresDirectory = "../../../other/secrets/android/keystores"
                val keystorePropsFile = file("$keystoresDirectory/${flavorName}.keystore.properties")
    
                if (keystorePropsFile.exists()) {
                    keystoreProps.load(keystorePropsFile.inputStream())
                    storeFile = file("$keystoresDirectory/${keystoreProps.getProperty("storeFile")}")
                    storePassword = keystoreProps.getProperty("storePassword")
                    keyAlias = keystoreProps.getProperty("keyAlias")
                    keyPassword = keystoreProps.getProperty("keyPassword")
                } else {
                    error("Keystore properties file not found for flavor '$flavorName' at $keystorePropsFile. " +
                          "Please generate the keystore using the provided script before building this flavor.")
                }
            }       
        }

        // Warning: for new flavors, you need to add the signing config manually here. flavorizr will not do it.
        addSigningConfigForFlavor("dev")
        addSigningConfigForFlavor("stage")
        addSigningConfigForFlavor("prod")
    }

    buildTypes {
        debug {
            // applicationIdSuffix = ".debug"
            // isDebuggable = true
            signingConfig = signingConfigs.getByName("debug")
        }
        
        release {
            // isMinifyEnabled = true
            // proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            // Signing config is created and assigned by flavor
        }
    }
}


flutter {
    source = "../.."
}

// Print build configuration information
afterEvaluate {
    // Add build summary to all assemble tasks
    tasks.matching { it.name.startsWith("assemble") }.configureEach {
        doFirst {
            val divider = "-".repeat(60)
            println("$divider")
            println("BUILD CONFIGURATION SUMMARY")
            println("$divider")
            println(" • App ID: ${android.defaultConfig.applicationId}")
            println(" • Version: ${android.defaultConfig.versionName} (${android.defaultConfig.versionCode})")
            println(" • Target SDK: ${android.defaultConfig.targetSdk}")
            println(" • Min SDK: ${android.defaultConfig.minSdk}")
            println(" • Java Version: ${android.compileOptions.sourceCompatibility}")
            println(" • Build Type: ${name}")
            
            // Signing info - try to determine from task name
            val isDebug = name.contains("Debug")
            val isRelease = name.contains("Release")
            val buildTypeName = when {
                isDebug -> "debug"
                isRelease -> "release"
                else -> "unspecified"
            }
            
            fun printSigningConfigForFlavor(signingConfig: SigningConfig?) {
                // println(" • Signing Name: ${signingConfig?.name}")
                println(" • Keystore: ${signingConfig?.storeFile?.path ?: "default"}")
                println(" • Keystore Alias: ${signingConfig?.keyAlias ?: "default"}")
            }

            val buildType = android.buildTypes.findByName(buildTypeName)
            val signingConfig = buildType?.signingConfig            
            if (signingConfig != null) {
                printSigningConfigForFlavor(signingConfig)
            }

            // Flavor info (if available)
            try {
                val flavorDimensions = android.flavorDimensions
                if (flavorDimensions.isNotEmpty()) {
                    println(" • Flavor Dimensions: ${flavorDimensions.joinToString(", ")}")
                    
                    // Extract flavor from task name (e.g., "assembleDevDebug" -> "Dev")
                    val flavorMatch = Regex("assemble([A-Z][a-zA-Z]*)(Debug|Release)").find(name)
                    if (flavorMatch != null) {
                        val flavor = flavorMatch.groupValues[1]
                        println(" • Current Flavor: $flavor")
                        if (isRelease) {                         
                            printSigningConfigForFlavor(android.signingConfigs.getByName(flavor.lowercase()))
                        }
                    }
                }
            } catch (e: Exception) {
                // Flavor dimensions might not be available yet
                println("Flavor Fetch Error: ${e.message}")
            }
            
            println("$divider")
        }
    }
}

// ----- BEGIN flavorDimensions (autogenerated by flutter_flavorizr) -----
apply { from("flavorizr.gradle.kts") }
// ----- END flavorDimensions (autogenerated by flutter_flavorizr) -----