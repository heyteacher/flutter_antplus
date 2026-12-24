group = "me.heyteacher.flutter_antplus"
version = "1.0"

buildscript {
    val kotlinVersion by extra("2.4.20")
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        mavenLocal()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.5.3")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
        mavenLocal()
    }
}

plugins {
    id("com.android.library")
}

android {

    namespace = "me.heyteacher.flutter_antplus"
    compileSdk =  37 //flutter.compileSdkVersion
    ndkVersion = "28.2.13676358" //flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_24
        targetCompatibility = JavaVersion.VERSION_24
    }

    defaultConfig {
        minSdk = 24
    }

    testOptions {
        unitTests.all {
            it.outputs.upToDateWhen { false }

            it.testLogging {
                events("passed", "skipped", "failed", "standardOut", "standardError")
                showStandardStreams = true
            }
        }
    }
}

tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget("24"))
    }
}

/**
 * set the system property "platform" as "android" for j-antplus
 */
tasks.withType<JavaExec> {
    systemProperty("platform", "android")
}

dependencies {
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.11.0")
    implementation("io.github.heyteacher:j-antplus:0.4.3-SNAPSHOT")
    implementation("com.github.tony19:logback-android:3.0.0")
    compileOnly(files("libs/flutter.jar"))
    compileOnly("androidx.annotation:annotation:1.11.0")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.mockito:mockito-core:5.25.0")
}
