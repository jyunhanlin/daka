#!/bin/bash
set -euo pipefail

if [ -z "${1:-}" ]; then
  echo "Usage: ./scripts/release.sh <version>"
  echo "Example: ./scripts/release.sh 0.2.0"
  exit 1
fi

VERSION="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Update tauri.conf.json
sed -i '' "s/\"version\": \".*\"/\"version\": \"$VERSION\"/" "$ROOT/app/src-tauri/tauri.conf.json"

# Update Cargo.toml (only the package version line under [package])
awk -v ver="$VERSION" '/^\[package\]/{found=1} found && /^version = /{sub(/version = ".*"/, "version = \"" ver "\""); found=0} 1' "$ROOT/app/src-tauri/Cargo.toml" > "$ROOT/app/src-tauri/Cargo.toml.tmp"
mv "$ROOT/app/src-tauri/Cargo.toml.tmp" "$ROOT/app/src-tauri/Cargo.toml"

# Update Cargo.lock (only the daka entry, dependencies stay locked)
cargo update -p daka --manifest-path "$ROOT/app/src-tauri/Cargo.toml"

echo "Updated version to $VERSION"
echo ""
echo "Files changed:"
git -C "$ROOT" diff --name-only
echo ""
echo "Next steps:"
echo "  1. Commit and push main:"
echo "       git add app/src-tauri/{Cargo.toml,Cargo.lock,tauri.conf.json}"
echo "       git commit -m \"chore: bump version to $VERSION\""
echo "       git push origin main"
echo "  2. Wait for App CI to pass."
echo "  3. Push the tag. This starts App Release, which creates a draft release:"
echo "       git tag -a v$VERSION -m \"v$VERSION\""
echo "       git push origin v$VERSION"
echo "  4. Check the draft on GitHub, add notes, then click Publish:"
echo "       https://github.com/jyunhanlin/daka/releases"
