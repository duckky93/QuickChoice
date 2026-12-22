#!/usr/bin/env bash
# Builds the signed app bundle to upload to Google Play.
#   tool/build_play.sh              real AdMob IDs from store/play.json
#   tool/build_play.sh --test-ads   Google's test ads, for internal testing
set -euo pipefail
cd "$(dirname "$0")/.."

die() { echo "Error: $*" >&2; exit 1; }

test_ads=false
case "${1:-}" in
  '') ;;
  --test-ads) test_ads=true ;;
  *) die "unknown option $1 (only --test-ads is supported)" ;;
esac

[ -f android/key.properties ] ||
  die "android/key.properties is missing, so Google Play would refuse the bundle. See README."

config=store/play.json
value() { sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" "$config"; }

if $test_ads; then
  echo "Using Google's test ads: do not release this bundle to the public."
  flutter build appbundle --release
else
  app_id=$(value ADMOB_ANDROID_APP_ID)
  unit_id=$(value ADMOB_ANDROID_INTERSTITIAL_ID)
  [[ $app_id =~ ^ca-app-pub-[0-9]{16}~[0-9]+$ ]] ||
    die "ADMOB_ANDROID_APP_ID in $config is not an AdMob app ID (ca-app-pub-...~...): '$app_id'"
  [[ $unit_id =~ ^ca-app-pub-[0-9]{16}/[0-9]+$ ]] ||
    die "ADMOB_ANDROID_INTERSTITIAL_ID in $config is not an ad unit ID (ca-app-pub-.../...): '$unit_id'"
  [ "${app_id%%~*}" = "${unit_id%%/*}" ] ||
    die "the two IDs in $config belong to different AdMob accounts"
  case $app_id in
    ca-app-pub-3940256099942544*) die "$config has Google's test IDs; use --test-ads for a test build" ;;
  esac
  flutter build appbundle --release --dart-define-from-file="$config"
fi

echo
echo "Upload this file in Play Console:"
echo "  $PWD/build/app/outputs/bundle/release/app-release.aab"
grep '^version:' pubspec.yaml
