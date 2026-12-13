#!/usr/bin/env bash
set -eo pipefail

usage() {
  cat <<'USAGE'
Build the MowooTv Apple Silicon (arm64) release DMG.

Usage:
  ./scripts/build-macos-release-dmgs.sh [options] [-- extra-gradle-args...]

Options:
  --package-only   Build the DMG without notarizing. This is the default.
  --notarize       Build, notarize, and staple the DMG (needs an Apple Developer
                   signing identity and notarization credentials).
  --clean          Clean composeApp before building.
  -h, --help       Show this help.
USAGE
}

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"

task=":composeApp:packageReleaseDmg"
clean=false
extra_gradle_args=()

while (($#)); do
  case "$1" in
    --package-only)
      task=":composeApp:packageReleaseDmg"
      ;;
    --notarize)
      task=":composeApp:notarizeReleaseDmgWithKeychain"
      ;;
    --clean)
      clean=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      extra_gradle_args+=("$@")
      break
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  echo "MowooTv is an Apple Silicon port: build it on an arm64 Mac." >&2
  exit 1
fi

gradle_tasks=()
if [[ "$clean" == true ]]; then
  gradle_tasks+=(":composeApp:clean")
fi
gradle_tasks+=("$task")

echo
echo "Building MowooTv arm64 release DMG..."
./gradlew "${gradle_tasks[@]}" \
  "-Pnuvio.macos.arch=arm64" \
  "-Pcompose.desktop.packaging.checkJdkVendor=false" \
  "--no-configuration-cache" \
  "${extra_gradle_args[@]}"

echo
echo "MowooTv release DMG:"
ls -lh composeApp/build/compose/release-dmgs/*.dmg 2>/dev/null \
  || find composeApp/build/compose/binaries -name '*.dmg' -exec ls -lh {} +
