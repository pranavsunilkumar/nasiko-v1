#!/usr/bin/env bash
set -euxo pipefail

repo="/d/ai-projects/nasiko-java-replay/smol-chat-offline"
tmp=$(mktemp -d)

echo "BASELINE FILES:"
git -C "$repo" archive 9d6706d | tar -xf - -C "$tmp"
find "$tmp/tests/jvm" -type f

echo "APPLYING PATCH:"
git -C "$repo" diff 9d6706d dab096d -- tests/jvm | (cd "$tmp" && git apply --verbose)

echo "FILES AFTER PATCH:"
find "$tmp/tests/jvm" -type f

echo "COMPLETE"
rm -rf "$tmp"
