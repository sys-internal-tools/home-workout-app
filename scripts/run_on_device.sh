#!/usr/bin/env bash
# Build the debug APK, install it on the connected Huawei, and launch it.
# Prereqs: USB passthrough attached (from Windows PowerShell, admin):
#   usbipd attach --wsl --busid 1-5
set -eo pipefail

export JAVA_HOME=${JAVA_HOME:-/home/omoinjm/jdk/jdk-21.0.13.1+2}
export ANDROID_HOME=${ANDROID_HOME:-$HOME/Android/Sdk}
export PATH=$JAVA_HOME/bin:$HOME/flutter/bin:$ANDROID_HOME/platform-tools:$PATH

cd "$(dirname "$0")/.."

SERIAL=$(adb devices | awk 'NR>1 && $2=="device"{print $1; exit}')
if [ -z "$SERIAL" ]; then
  echo "No device attached. From Windows PowerShell (admin):"
  echo "  usbipd attach --wsl --busid 1-5"
  exit 1
fi
echo "Device: $SERIAL"

echo "===== flutter run (hot-reload attached) ====="
exec flutter run -d "$SERIAL"
