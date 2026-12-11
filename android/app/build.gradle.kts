import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase Crashlytics (relatório de crash): só liga quando existir
// android/app/google-services.json (baixado do console do Firebase) — sem
// ele o build segue normal e o app roda sem relatório de crash.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

// Assinatura de release: android/key.properties + o keystore que ele aponta
// (ambos fora do git). GUARDE o keystore e as senhas — perder qualquer um
// impede atualizar o app na Play Store. Sem key.properties, a release sai
// assinada com a chave de debug (serve pra testar, não pra publicar).
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        load(FileInputStream(keystorePropertiesFile))
    }
}

android {
    namespace = "com.smokinghillstudios.arcchain"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.smokinghillstudios.arcchain"
        // google_mobile_ads e Firebase exigem minSdk >= 23.
        minSdk = maxOf(flutter.minSdkVersion, 23)
        targetSdk = flutter.targetSdkVersion
        // versionCode sempre crescente mesmo quando o build (+N do pubspec)
        // volta a 0 ao subir o minor: major*10000 + minor*100 + build.
        // Ex.: 1.0.0+1 -> 10001; 1.2.0+5 -> 10205. O BUILD vem direto do
        // pubspec: o Flutter grava versionCode=1 quando o build é +0.
        val versionParts = flutter.versionName.split(".")
        val pubspecBuild = rootProject.file("../pubspec.yaml").readLines()
            .first { it.startsWith("version:") }
            .substringAfter("+").trim().toInt()
        versionCode =
            versionParts[0].toInt() * 10000 +
            versionParts[1].toInt() * 100 +
            pubspecBuild
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 shrinking (ativado por padrão pelo plugin do Flutter) quebra o
            // WorkManager em runtime — "Failed to create an instance of
            // androidx.work.impl.WorkDatabase" — porque a classe Room gerada por
            // reflexão (WorkDatabase_Impl) é removida/renomeada sem keep rules.
            // Desligado: o app é pequeno, a economia de tamanho não compensa o risco.
            isMinifyEnabled = false
            isShrinkResources = false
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
