# Fonts

This template requires the following fonts installed on your system
or placed in this directory.

## Required

- **Adobe Garamond Pro** — proprietary. Lund University students: download
  from lu.se/bildbank (login required) > Fonts > LU profil.
  Free alternative: **EB Garamond** (Google Fonts / CTAN). If substituting,
  update `\setmainfont` in `preamble.tex` — weight names and features differ.
- **XITS Math** — free, available from CTAN.
- **Frutiger LT Std** — proprietary, same LU download as above.

## Optional

- **Blex Mono Nerd Font Mono** — free, from nerdfonts.com.
  Used for code listings. Falls back gracefully if missing.

## Installation

- **macOS:** Copy font files to `/Library/Fonts/` or `~/Library/Fonts/`.
- **Linux:** Copy to `/usr/share/fonts/opentype/` and run `sudo fc-cache -f -v`.
- **Local to project:** Place `.otf`/`.ttf` files directly in this `fonts/` directory.
