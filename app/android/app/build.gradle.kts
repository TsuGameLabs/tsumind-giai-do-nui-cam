import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Cùng cờ với mã Dart: `flutter build ... --dart-define=TSU_BAN_QUOC_TE=true`. Không dùng productFlavors vì đổi tên tệp APK
// làm gãy công cụ ký và CI của bản Việt Nam.
val banQuocTe = (project.findProperty("dart-defines") as String?).orEmpty().split(",").filter { it.isNotEmpty() }
    .any { String(Base64.getDecoder().decode(it)) == "TSU_BAN_QUOC_TE=true" }

android {
    namespace = "com.tsumind.hopnhathinhtron"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Định danh chốt theo NAMING_CONVENTION.md (com.tsumind.<slug không gạch>); không đổi sau khi phát hành.
        applicationId = if (banQuocTe) "com.tsumind.dewtopeak" else "com.tsumind.hopnhathinhtron"
        manifestPlaceholders["nhanApp"] = if (banQuocTe) "Dew to Peak" else "Hợp Nhất Hình Tròn"
        // ADR-0002 game-kit mục 3.3: Android 7.0 trở lên.
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Bản quốc tế do Google Play cài và cập nhật: gỡ quyền và thành phần của cổng cập nhật APK.
    if (banQuocTe) sourceSets.getByName("release").manifest.srcFile("src/quocTe/AndroidManifest.xml")

    buildTypes {
        release {
            // Ký debug để `flutter run --release` chạy được trên máy phát triển. Bản phát hành được ký LẠI ngoại tuyến bằng khoá
            // thật trên máy chủ dự án (`ky-phat-hanh-apk.sh` của game-kit, ADR-0003 mục 2.4); agent không giữ khoá ký.
            signingConfig = signingConfigs.getByName("debug")

            // Ngân sách APK <= 15 MB mỗi ABI (ADR-0002 mục 3.3): cắt mã và tài nguyên không dùng tới.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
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
