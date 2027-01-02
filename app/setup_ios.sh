#!/bin/bash
# Përgatit projektin iOS (në Mac, me Flutter dhe Xcode):  cd app && bash setup_ios.sh
set -euo pipefail
cd "$(dirname "$0")"

echo "1/3 · Krijoj dosjen ios/ ..."
flutter create --platforms=ios --org com.besnikbegunca --project-name megatools .
rm -f test/widget_test.dart

echo "2/3 · Emri, orientimi, vetëm iPhone ..."
PLIST=ios/Runner/Info.plist
PB=/usr/libexec/PlistBuddy
$PB -c "Set :CFBundleDisplayName MegaTools" "$PLIST" 2>/dev/null || $PB -c "Add :CFBundleDisplayName string MegaTools" "$PLIST"
$PB -c "Set :CFBundleDevelopmentRegion sq" "$PLIST"
$PB -c "Delete :ITSAppUsesNonExemptEncryption" "$PLIST" 2>/dev/null || true
$PB -c "Add :ITSAppUsesNonExemptEncryption bool false" "$PLIST"
$PB -c "Delete :NSCameraUsageDescription" "$PLIST" 2>/dev/null || true
$PB -c "Add :NSCameraUsageDescription string Dyqani fotografon produktet që i shton në shitje." "$PLIST"
$PB -c "Delete :NSPhotoLibraryUsageDescription" "$PLIST" 2>/dev/null || true
$PB -c "Add :NSPhotoLibraryUsageDescription string Dyqani zgjedh fotot e produkteve që i shton në shitje." "$PLIST"
$PB -c "Delete :UISupportedInterfaceOrientations" "$PLIST" 2>/dev/null || true
$PB -c "Add :UISupportedInterfaceOrientations array" "$PLIST"
$PB -c "Add :UISupportedInterfaceOrientations:0 string UIInterfaceOrientationPortrait" "$PLIST"
sed -i '' 's/TARGETED_DEVICE_FAMILY = "1,2";/TARGETED_DEVICE_FAMILY = 1;/g' ios/Runner.xcodeproj/project.pbxproj

echo "3/3 · Ikona ..."
rm -f ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png
cp assets/icon/app_icon.png ios/Runner/Assets.xcassets/AppIcon.appiconset/icon.png
cat > ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json <<'J'
{"images":[{"filename":"icon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}}
J

flutter pub get
echo "Gati. Hap ios/Runner.xcworkspace në Xcode, zgjidh Team-in dhe shtyp Run."
