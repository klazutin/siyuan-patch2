#!/usr/bin/env bash
# Patches a fresh checkout of siyuan-note/siyuan-android.
# Usage: siyuan-android.sh [path to the checkout, default: current folder]
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
cd "${1:-.}"

# --- Sign the debug build with our own key ---

change app/build.gradle "^apply from: rootProject[.]file[(]'signings[.]gradle'[)]" \
  "// apply from: rootProject.file('signings.gradle')" "don't use SiYuan's own signing file"

# The release build type refers to siyuanConfig, so it has to exist.
change app/build.gradle '^    buildFeatures [{]' '    signingConfigs {
        siyuanConfig {
            storeFile = file("../keystore/debug.jks")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }

        debug {
            storeFile = file("../keystore/debug.jks")
            storePassword = System.getenv("KEYSTORE_PASSWORD")
            keyAlias = "debug"
            keyPassword = System.getenv("KEYSTORE_PASSWORD")
        }
    }

    buildFeatures {' "add our signing key"

change app/build.gradle '^            applicationIdSuffix =' '            signingConfig = signingConfigs.debug

            applicationIdSuffix =' "sign the debug build with it"

# --- App name and shortcuts ---

change app/build.gradle '"app_name", "SiYuan-Debug"' '"app_name", "SiYuan"' "name the app SiYuan"
change app/src/main/res/xml/shortcuts.xml 'targetPackage="org[.]b3log[.]siyuan"' \
  'targetPackage="org.b3log.siyuan.debug"' "point the shortcuts at the debug package"

finish
