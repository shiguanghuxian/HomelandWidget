#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

MODE="${1:---run-mac}"
APP_BUNDLE_ID="com.shiguanghuxian.HomelandWidget"
WIDGET_BUNDLE_ID="com.shiguanghuxian.HomelandWidget.widgets"
APP_PROCESS="HomelandWidget"
LEGACY_APP_NAME="HomelandWidget.app"
LOCALIZED_APP_NAME="山河屏.app"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Versions/Current/Frameworks/LaunchServices.framework/Versions/Current/Support/lsregister"

usage() {
  cat <<'EOF'
Usage:
  scripts/build_and_run.sh [--run-mac|--verify|--refresh-widgets]

Options:
  --run-mac           Build the macOS app with signing, launch it, and refresh widget discovery.
  --verify            Run unsigned command-line build checks for macOS and iOS simulator sources.
  --refresh-widgets   Refresh Notification Center after the app has already been launched.
EOF
}

mac_app_path() {
  local settings
  local target_build_dir
  local wrapper_name

  settings="$(xcodebuild -project HomelandWidget.xcodeproj -scheme HomelandWidget -destination 'platform=macOS' -showBuildSettings 2>/dev/null)"
  target_build_dir="$(printf '%s\n' "$settings" | awk -F ' = ' '/TARGET_BUILD_DIR = / { print $2; exit }')"
  wrapper_name="$(printf '%s\n' "$settings" | awk -F ' = ' '/WRAPPER_NAME = / { print $2; exit }')"

  printf '%s/%s\n' "$target_build_dir" "${wrapper_name:-HomelandWidget.app}"
}

unregister_stale_debug_apps() {
  local stale_apps=(
    "$ROOT_DIR/dist/HomelandWidget.app"
    "$ROOT_DIR/dist/山河屏.app"
    "$ROOT_DIR/build/DerivedData/Build/Products/Debug/HomelandWidget.app"
    "$ROOT_DIR/build/DerivedData/Build/Products/Debug/山河屏.app"
    "$ROOT_DIR/build/DerivedData/Build/Products/Release/HomelandWidget.app"
    "$ROOT_DIR/build/DerivedData/Build/Products/Release/山河屏.app"
    "$ROOT_DIR/build/DerivedData-mac/Build/Products/Debug/HomelandWidget.app"
    "$ROOT_DIR/build/DerivedData-mac/Build/Products/Debug/山河屏.app"
    "$ROOT_DIR/build/DerivedData-mac/Build/Products/Release/HomelandWidget.app"
    "$ROOT_DIR/build/DerivedData-mac/Build/Products/Release/山河屏.app"
    "$ROOT_DIR/build/UnsignedDerivedData/Build/Products/Debug/HomelandWidget.app"
    "$ROOT_DIR/build/UnsignedDerivedData/Build/Products/Debug/山河屏.app"
  )

  for app_path in "${stale_apps[@]}"; do
    if [ -d "$app_path" ]; then
      "$LSREGISTER" -u "$app_path" >/dev/null 2>&1 || true
    fi
  done

  while IFS= read -r app_path; do
    "$LSREGISTER" -u "$app_path" >/dev/null 2>&1 || true
  done < <(find "$HOME/Library/Developer/Xcode/DerivedData" -path "*/Build/Products/*/$LEGACY_APP_NAME" -type d 2>/dev/null)

  while IFS= read -r app_path; do
    "$LSREGISTER" -u "$app_path" >/dev/null 2>&1 || true
  done < <(find "$HOME/Library/Developer/Xcode/DerivedData" -path "*/Build/Products/*/$LOCALIZED_APP_NAME" -type d 2>/dev/null)
}

print_widget_registration_hint() {
  local app_path="$1"

  "$LSREGISTER" -f -R -trusted "$app_path" >/dev/null 2>&1 || true

  echo "Launched $app_path"
  echo "Widget bundle id: $WIDGET_BUNDLE_ID"
  echo "Check the macOS widget gallery by searching 山河屏."
  echo "If it still does not appear, run: scripts/build_and_run.sh --refresh-widgets"

  if command -v rg >/dev/null 2>&1; then
    "$LSREGISTER" -dump 2>/dev/null | rg -C 2 "$WIDGET_BUNDLE_ID|山河屏小组件" || true
    pluginkit -m -A -p com.apple.widgetkit-extension 2>/dev/null | rg "$APP_BUNDLE_ID|$WIDGET_BUNDLE_ID|山河屏" || true
  fi
}

run_mac() {
  xcodegen --quiet
  unregister_stale_debug_apps
  xcodebuild -project HomelandWidget.xcodeproj -scheme HomelandWidget -destination 'platform=macOS' build

  local app_path
  app_path="$(mac_app_path)"

  pkill -x "$APP_PROCESS" >/dev/null 2>&1 || true
  /usr/bin/open -n "$app_path"
  print_widget_registration_hint "$app_path"
}

refresh_widgets() {
  killall pkd >/dev/null 2>&1 || true
  killall chronod >/dev/null 2>&1 || true
  killall NotificationCenter >/dev/null 2>&1 || true
  echo "Widget services refreshed. Reopen Edit Widgets and search 山河屏."
}

verify_builds() {
  local unsigned_derived_data="$ROOT_DIR/build/UnsignedDerivedData"
  local unsigned_mac_app="$unsigned_derived_data/Build/Products/Debug/山河屏.app"

  xcodegen --quiet
  xcodebuild -project HomelandWidget.xcodeproj -scheme HomelandWidget -destination 'platform=macOS' -derivedDataPath "$unsigned_derived_data" build CODE_SIGNING_ALLOWED=NO
  if [ -d "$unsigned_mac_app" ]; then
    "$LSREGISTER" -u "$unsigned_mac_app" >/dev/null 2>&1 || true
  fi

  local ios_log
  ios_log="$(mktemp)"
  if ! xcodebuild -project HomelandWidget.xcodeproj -scheme HomelandWidget -destination 'generic/platform=iOS Simulator' -derivedDataPath "$unsigned_derived_data" build CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$ios_log"; then
    if grep -Eq "No simulator runtime version|CoreSimulator is out of date|Unable to find a destination matching" "$ios_log"; then
      echo "iOS Simulator runtime is mismatched on this Mac; running iOS source typechecks instead."
      SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
      xcrun swiftc -target arm64-apple-ios17.0-simulator -sdk "$SDK" -typecheck $(find App Features Shared -name '*.swift' | sort)
      xcrun swiftc -target arm64-apple-ios17.0-simulator -sdk "$SDK" -application-extension -typecheck $(find Shared Widgets -name '*.swift' | sort)
    else
      exit 1
    fi
  fi
}

case "$MODE" in
  --run-mac)
    run_mac
    ;;
  --verify)
    verify_builds
    ;;
  --refresh-widgets)
    refresh_widgets
    ;;
  --help|-h)
    usage
    ;;
  *)
    usage
    exit 64
    ;;
esac
