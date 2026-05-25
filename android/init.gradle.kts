// Applied via android/gradle.properties → applies to all Gradle builds from this project.
allprojects {
    buildscript {
        repositories {
            google()
            maven { url = uri("https://repo1.maven.org/maven2/") }
            gradlePluginPortal()
        }
    }
    repositories {
        google()
        maven { url = uri("https://repo1.maven.org/maven2/") }
    }
}
