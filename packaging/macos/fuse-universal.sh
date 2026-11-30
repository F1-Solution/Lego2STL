#!/usr/bin/env bash
#
#   fuse-universal.sh <x64-payload> <arm64-payload> <out>
#
# Turns two payloads into one that runs on any Mac. The assemblies are the bulk of it and are
# identical either way, so they are carried once; only the handful of genuinely native files -
# the two program launchers, Skia, PDFium, HarfBuzz - are doubled.
#
# Any other file that differs is an error: the only expected one is deps.json, which names its
# RID in the runtime target and is otherwise the same, so the Intel copy serves both. A managed
# assembly that differs would be x64- or arm64-only and crash on the other kind of Mac (#15).
set -euo pipefail

x64="${1:?usage: fuse-universal.sh <x64> <arm64> <out>}"
arm="${2:?}"
out="${3:?}"

command -v lipo >/dev/null 2>&1 || { echo "lipo is needed and was not found" >&2; exit 1; }

rm -rf "$out"
mkdir -p "$out"

( cd "$x64" && find . -type f ) | while IFS= read -r relative; do
    left="$x64/$relative"
    right="$arm/$relative"
    target="$out/$relative"
    mkdir -p "$(dirname "$target")"

    if [ ! -f "$right" ]; then
        echo "    only in the Intel payload, carried as it is: $relative"
        cp "$left" "$target"
        continue
    fi

    if cmp -s "$left" "$right"; then
        cp "$left" "$target"
        continue
    fi

    if file "$left" | grep -q 'Mach-O'; then
        lipo -create "$left" "$right" -output "$target"
        architectures="$(lipo -archs "$target")"
        case "$architectures" in
            *x86_64*arm64*|*arm64*x86_64*)
                printf '    fused %-40s %s\n' "$relative" "$architectures" ;;
            *)
                echo "fusing $relative produced only '$architectures'" >&2
                exit 1 ;;
        esac
        continue
    fi

    case "$relative" in
        *.deps.json)
            echo "    $relative names its RID; keeping the Intel copy, which serves both"
            cp "$left" "$target"
            continue ;;
    esac

    echo "$relative differs between the Intel and the Apple silicon builds and is not a program;" >&2
    echo "keeping either one would break the other kind of Mac" >&2
    exit 1
done

( cd "$arm" && find . -type f ) | while IFS= read -r relative; do
    if [ ! -f "$out/$relative" ]; then
        echo "    only in the Apple silicon payload, carried as it is: $relative"
        mkdir -p "$(dirname "$out/$relative")"
        cp "$arm/$relative" "$out/$relative"
    fi
done

for program in lego2stl Lego2STL.Gui; do
    [ -f "$out/$program" ] || { echo "missing from the fused payload: $program" >&2; exit 1; }
    chmod +x "$out/$program"
    architectures="$(lipo -archs "$out/$program")"
    case "$architectures" in
        *x86_64*arm64*|*arm64*x86_64*) ;;
        *) echo "$program is only $architectures; it would not run on every Mac" >&2; exit 1 ;;
    esac
done

printf '    fused payload: %s files, %s MB\n' \
    "$(find "$out" -type f | wc -l | tr -d ' ')" \
    "$(($(du -sk "$out" | cut -f1) / 1024))"
