#!/bin/bash
# Move to frontend directory
cd "$(dirname "$0")/frontend"

echo "=========================================="
echo "1. Building debug APK..."
echo "=========================================="
flutter build apk --debug

if [ $? -ne 0 ]; then
  echo "Build failed! Please check the compile errors above."
  exit 1
fi

echo "=========================================="
echo "2. Installing to connected device..."
echo "=========================================="
~/Android/Sdk/platform-tools/adb install -r -d -g build/app/outputs/flutter-apk/app-debug.apk

if [ $? -ne 0 ]; then
  echo "Installation failed!"
  echo "Please check if your phone is connected, unlocked, and USB debugging is allowed."
  exit 1
fi

echo "=========================================="
echo "3. Launching application on phone..."
echo "=========================================="
~/Android/Sdk/platform-tools/adb shell am start -n com.example.mindful/com.example.mindful.MainActivity

echo "=========================================="
echo "Done! The app is now running on your phone."
echo "=========================================="
