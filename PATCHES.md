# Asciiverse changes

Upstream: Joachim de Groot's NLarn, github.com/nlarn/nlarn (GPL-3.0-or-later),
remote `upstream`, branch `master` at `fd0913e` (2026-11-14), merged on
2026-12-06: the 0.8.0 release of 2026-09-05 and 44 commits since (faster
path-finding, a better field of view, saved games robust against item
changes and damaged files, crash and hang fixes). Upstream
calls this 0.8.1 in development; the game shows `0.8.1-g<commit>`. Our
work is on the `asciiverse` branch. We build NLarn's terminal (ncurses)
edition; its SDL window edition is not built.

NLarn already finds its data in `lib/` beside its binary, then in
`/usr/share/nlarn`, and keeps settings and saves in `~/.nlarn`, which is
how av and the system packages lay it out, so no change was needed there.

## Changes

- **Warnings stay warnings** (`Makefile`): upstream builds with `-Werror`, so a
  new warning from a newer compiler stops the build. On ARM, where `wchar_t`
  is unsigned, GCC 14 warns about comparing a glyph with an `int` key
  (`display.c`) and the release build failed. Release builds drop `-Werror`,
  as distributions usually do; the warnings are still shown.
- **Builds on macOS with Homebrew's ncurses** (`Makefile`): it linked
  `pkg-config --libs ncursesw panelw` but took no `--cflags`, so on macOS the
  game compiled against the system's ncurses 5.7 headers and failed to link
  with Homebrew's ncurses 6 (`_wvline$NCURSES60` not found). On macOS it now
  takes those headers too. As a fallback for a build against ncurses 5.7,
  `inc/display.h` defines `BUTTON5_PRESSED` (the wheel turned down) as 0
  when the headers lack it.
- **Builds with musl** (`src/nlarn.c`): the crash handler and the
  assertion handler printed a backtrace with glibc's `execinfo.h`, which
  musl does not have; that part is now used only where the header exists.
  Elsewhere the handlers do everything as before, without the backtrace.
- **Upstream's `.github/workflows/build.yml` is replaced by our
  `release.yml`**: upstream's runs on every tag created and publishes its
  builds to that tag's release.

## Building

`asciiverse/build.sh` (`STATIC=1` in Alpine for the static musl binary)
builds `out/nlarn` with upstream's Makefile (`config=release`) and
`out/lib/` with the help, messages, fortunes, maze file and the compiled
translations (German, Spanish, French, Portuguese);
`asciiverse/package.sh <target>` makes the av archive;
`.github/workflows/release.yml` builds Linux x86_64 and aarch64 on a
`v<version>-av.<n>` tag, with .deb, .rpm, .apk and Arch packages
(`asciiverse/nfpm.yaml`), and tries macOS with Homebrew's glib bundled
beside the binary.
