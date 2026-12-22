#!/bin/sh
# Packs NLarn into its archive for av: dist/nlarn-<target>.tar.gz, with
# the binary, lib/ beside it (NLarn looks there first), and the licence,
# README, changelog and PATCHES.md. On macOS, out/libs/ (bundled dylibs)
# goes in as well. For Windows (a target with "windows") it is
# dist/nlarn-<target>.zip, with nlarn.exe and its DLLs.
#
#   asciiverse/package.sh x86_64-unknown-linux-musl
set -eu
cd "$(dirname "$0")/.."
target="$1"
stage="stage/nlarn"
rm -rf "$stage" && mkdir -p "$stage" dist
cp LICENSE README.md Changelog.md PATCHES.md "$stage/"
cp -r out/lib "$stage/lib"
[ -d out/libs ] && cp -r out/libs "$stage/libs"
case "$target" in
  *windows*)
    cp out/nlarn.exe out/*.dll "$stage/"
    rm -f "dist/nlarn-$target.zip"
    (cd "$stage" && zip -qr "../../dist/nlarn-$target.zip" .)
    ls -l dist
    exit 0 ;;
esac
cp out/nlarn "$stage/"
tar --owner=0 --group=0 --numeric-owner -czf "dist/nlarn-$target.tar.gz" -C "$stage" . 2>/dev/null \
  || tar -czf "dist/nlarn-$target.tar.gz" -C "$stage" .
ls -l dist
