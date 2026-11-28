#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
repo="$PWD/smol-chat-offline"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

for mode in before after; do
    mkdir -p "$scratch/$mode"
    git -C "$repo" archive 9d6706d | tar -xf - -C "$scratch/$mode"

    if [[ "$mode" == before ]]; then
        test_dir="$scratch/$mode/tests/jvm/dev/smolchat"
        mkdir -p "$test_dir"

        for name in OfflineNetworkTest UnverifiedNetworkTest; do
            git -C "$repo" show "dab096d:tests/jvm/dev/smolchat/$name.java" > "$test_dir/$name.java"
        done
    else
        git -C "$repo" diff 9d6706d dab096d | (cd "$scratch/$mode" && git apply)
    fi

    (
        cd "$scratch/$mode"
        mkdir classes
        javac --release 8 -proc:none -d classes @eval-jvm-sources.txt tests/jvm/dev/smolchat/*.java

        for name in OfflineNetworkTest UnverifiedNetworkTest ValidatedNetworkTest; do
            expected=pass
            if [[ "$mode" == before && "$name" != ValidatedNetworkTest ]]; then expected=fail; fi
            actual=fail
            if java -ea -cp classes "dev.smolchat.$name" >test.log 2>&1; then actual=pass; fi

            printf '%s %s %s\n' "$mode" "$name" "$actual"

            if [[ "$actual" != "$expected" ]]; then cat test.log >&2; exit 1; fi
            if [[ "$expected" == fail ]] && ! grep -q 'AssertionError' test.log; then cat test.log >&2; exit 1; fi
        done
    )
done
