# Asciiverse changes

Upstream: Joachim de Groot's NLarn, github.com/nlarn/nlarn (GPL-3.0-or-later),
remote `upstream`, branch `master`: release 0.8.1 (tag `NLarn-0.8.1`,
2026-12-19), merged on 2026-12-21. It brings dozens of fixes to rules,
shops, saves and spheres since 0.8.0, and the vorpal blade can behead the
player. Our work is on the `asciiverse` branch. We build NLarn's terminal edition
(ncurses; PDCurses' console port on Windows); its SDL window edition is not
built.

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
- **Starts on a Mac without Homebrew's ncurses** (`src/display.c`): the
  macOS build bundles Homebrew's ncurses, which looks for terminal
  descriptions only under Homebrew's prefix, so on a Mac without it the
  game stopped with "cannot initialize terminal type". On macOS the
  terminal edition now adds the system's `/usr/share/terminfo` to
  `TERMINFO_DIRS` before starting curses (only when `TERMINFO_DIRS` is not
  already set; ncurses' built-in default stays first).
- **Builds with musl** (`src/nlarn.c`): the crash handler and the
  assertion handler printed a backtrace with glibc's `execinfo.h`, which
  musl does not have; that part is now used only where the header exists.
  Elsewhere the handlers do everything as before, without the backtrace.
- **A terminal edition for Windows** (`Makefile`): upstream builds Windows
  only with PDCurses for SDL2 (a window of its own) and refused anything
  else there. A third mode, `WINCONPDCURSES=Y`, builds with PDCurses'
  Windows console port (`PDCurses/wincon`, from the same submodule) in
  MSYS2 UCRT64 or CLANGARM64, with wide characters, UTF-8 and the
  ncurses-style mouse. The game's code needed no change: what is SDL-only
  is already under `SDLPDCURSES`, and its Windows paths are about the OS
  (file locking, settings and saves in `%LOCALAPPDATA%\nlarn`). The
  PDCurses library is built with the same compiler as the game.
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
beside the binary, and Windows x86-64 and ARM64 in MSYS2 with the DLLs
`nlarn.exe` needs beside it, in a zip.
