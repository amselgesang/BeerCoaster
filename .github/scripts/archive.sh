#!/bin/bash
# Builds the release archive. It is signed ad hoc, which keeps the entitlements in the archive
# without creating a new development certificate on every run. The real signature is added on export.
set -euo pipefail

archive="$1"
build_number="$2"

xcodebuild archive \
  -project BeerCoaster.xcodeproj \
  -scheme BeerCoaster \
  -destination "generic/platform=iOS" \
  -archivePath "$archive" \
  CURRENT_PROJECT_VERSION="$build_number" \
  CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY=- \
  AD_HOC_CODE_SIGNING_ALLOWED=YES \
  PROVISIONING_PROFILE_SPECIFIER= > archive.log 2>&1 || { grep -E "error:" archive.log | sort -u; tail -n 60 archive.log; exit 1; }

app="$archive/Products/Applications/BeerCoaster.app"
watch="$app/Watch/BeerCoaster Watch App.app"
for bundle in "$app" "$watch"; do
  echo "$bundle"
  /usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" -c "Print :CFBundleShortVersionString" -c "Print :CFBundleVersion" "$bundle/Info.plist"
  codesign -d --entitlements - --xml "$bundle" 2>/dev/null | grep -q "group.eu.tamascom.concepts.BeerCoaster" || {
    echo "::error::The App Group entitlement is missing from $bundle"
    exit 1
  }
done

# App Store Connect rejects an app that runs on iPad without these keys.
for key in UILaunchScreen "UISupportedInterfaceOrientations~ipad"; do
  /usr/libexec/PlistBuddy -c "Print :$key" "$app/Info.plist" || {
    echo "::error::$key is missing from the iPhone app"
    exit 1
  }
done
