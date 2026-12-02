rootProject.name = "flutter_antplus"

pluginManagement {
    repositories {
        google()      // Required for Android plugins
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("com.android.library") version "9.3.1" apply false // Match your required AGP version
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
}