#!/bin/sh
# Builds NLarn's terminal (ncurses) edition and its translations: out/nlarn
# and out/lib/ (help, messages, fortunes, the maze file, and compiled
# message catalogs in lib/locale), the layout NLarn looks for beside its
# binary. Uses upstream's Makefile (config=release).
#
#   asciiverse/build.sh            # Debian, Ubuntu
#   STATIC=1 asciiverse/build.sh   # Alpine: static musl binary
#   asciiverse/build.sh            # macOS with Homebrew glib and ncurses
#                                    (then bundle the dylibs, see the workflow)
#   WINCONPDCURSES=Y asciiverse/build.sh
#                                  # Windows, MSYS2 UCRT64 or CLANGARM64: PDCurses' console
#                                    port, out/nlarn.exe with its DLLs
set -eu
cd "$(dirname "$0")/.."
jobs=$(getconf _NPROCESSORS_ONLN 2>/dev/null || echo 2)
# let git describe this checkout even when it belongs to another user (a
# container's mounted folder), for the version shown in the game; set for
# this build only, not in any git config file
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0="$PWD"
make clean >/dev/null 2>&1 || true
exe=nlarn
[ "${WINCONPDCURSES:-}" = Y ] && exe=nlarn.exe
if [ -n "${STATIC:-}" ]; then
  # link glib (and what it needs), ncurses and zlib statically
  libs="$(pkg-config --static --libs glib-2.0 ncursesw panelw) -lintl -lz -lm"
  make config=release -j"$jobs" nlarn LDFLAGS="-static -s $libs"
else
  make config=release -j"$jobs" "$exe"
fi
pos=$(ls po/*.po 2>/dev/null || true)
for po in $pos; do
  lang=$(basename "$po" .po)
  mkdir -p "lib/locale/$lang/LC_MESSAGES"
  msgfmt -o "lib/locale/$lang/LC_MESSAGES/nlarn.mo" "$po"
done
rm -rf out && mkdir -p out/lib
cp "$exe" out/
if [ "$exe" = nlarn.exe ]; then
  # the MSYS2 DLLs it needs (glib, gettext, iconv, pcre2, zlib), beside it
  strip out/nlarn.exe
  ldd out/nlarn.exe | awk '$3 ~ /^\/(ucrt64|clangarm64)\// { print $3 }' | xargs -r -I{} cp {} out/
fi
cp lib/fortune* lib/maze lib/maze_doc.txt lib/nlarn.* out/lib/
[ -d lib/locale ] && cp -r lib/locale out/lib/
echo "built nlarn"
