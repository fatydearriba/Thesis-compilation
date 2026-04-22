# Lund University Thesis Template (G5 Compilation)

A LaTeX template for building compilation theses (kappa + papers) at Lund University.

> **Windows users:** This template requires `make` and shell scripts. Run it inside
> [WSL 2](https://learn.microsoft.com/en-us/windows/wsl/install) (Windows Subsystem for Linux) for full
> Makefile and shell compatibility.

## Quick start

```bash
git clone <your-copy> && cd <your-copy>
# Install fonts (see fonts/README.md)
make quick-screen
open mythesis.pdf
```

## What this is

This is a build system for Lund University compilation theses in G5 format. It takes your kappa and paper `.tex` files, extracts their bodies, combines them with the university template into a single book with consistent formatting, and produces screen and print PDFs.

## Three tiers of use

**Tier 1 — Manual**: Edit files by hand, place chapters, run make. Follow the setup steps below.

**Tier 2 — Agent-assisted**: Tell your LLM agent "help me set up my thesis." It reads `AGENT.md`, interviews you about your thesis details, and fills in the placeholder values automatically.

**Tier 3 — Pipeline integration**: Wire upstream paper build pipelines (pixi, make, snakemake, etc.) into the fenced `PIPELINE CONFIG` section of the Makefile so paper PDFs are rebuilt on demand before the thesis compiles.

---

## Manual setup (Tier 1)

1. Click **Use this template** on GitHub, then clone your copy locally.

2. Run `make quick-screen` to verify the example compiles before touching anything.

3. Edit `frontmatter-commands.tex` — replace all placeholder values. Every field that needs changing is marked with a `% PLACEHOLDER` comment: your name, title, faculty, department, defence announcement, ISBN, ISSN, advisors, opponent, cover credits, funding information.

4. Edit `frontmatter.tex` — replace the dedication, popular summaries (English and Swedish), and acknowledgements with your own text.

5. Place your extracted chapter files in `chapters/`. Either copy `*_body.tex` files there manually, or run the extraction script:
   ```bash
   ./extract_body.sh input.tex chapters/output_body.tex prefix
   ```

6. Update fenced sections in `preamble.tex` (look for `%%% BEGIN ... %%% END` markers):
   - `USER INPUT PATHS` — add directories that contain files referenced via `\input{...}`
   - `FIGURE PATHS` — add figure directories (the recommended approach is symlinks inside `figures/`)
   - `USER BIB` — point to your `.bib` files

7. Update fenced sections in `Makefile` (look for `### BEGIN ... ### END` markers):
   - `USER CONFIG` — set `THESIS_NAME` and add variables for your paper source paths
   - `EXTRACT CONFIG` — add one `./extract_body.sh` line per paper

8. Run `make quick-screen` to build your PDF.

---

## Build targets

| Target | Description |
|--------|-------------|
| `make quick-screen` | Build screen PDF (fast, skips extraction) |
| `make quick-print` | Build print PDF with binding offset (fast, skips extraction) |
| `make screen` | Extract paper bodies, then build screen PDF |
| `make print` | Extract paper bodies, then build print PDF |
| `make extract` | Extract paper bodies from source `.tex` files only |
| `make clean` | Remove all build artifacts |
| `make quick-screen DEBUG_TEX=1` | Build and keep auxiliary `.tex` files for debugging |

---

## extract_body.sh

The extraction script strips everything that would conflict with the master preamble: `\documentclass`, `\usepackage`, `\maketitle`, `\begin{document}` / `\end{document}`, and bare `\printbibliography`. It also strips keywords and classification codes (e.g. JEL codes) from abstracts, adds `\clearpage` before References and Appendix sections, and prefixes all `\label` / `\ref` / `\autoref` / `\cref` / `\hyperref` commands with the given prefix to prevent label collisions when multiple papers are combined.

```bash
./extract_body.sh input.tex output_body.tex prefix
```

- `input.tex` — your paper's full `.tex` source
- `output_body.tex` — destination, typically in `chapters/`
- `prefix` — short string (e.g. `p1`, `p2`) prepended to all labels and references

---

## Fonts

The template uses two proprietary Lund University fonts and one free math font. See `fonts/README.md` for installation instructions.

- **Adobe Garamond Pro** — proprietary. Download from the LU image bank (lu.se/bildbank, login required): Fonts > LU profil. Free alternative: **EB Garamond** (Google Fonts / CTAN) — update `\setmainfont` in `preamble.tex` if substituting, as weight names and OpenType features differ.
- **Frutiger LT Std** — proprietary, same LU download as above.
- **XITS Math** — free, available from CTAN.

---

## Assumptions

- **Page format**: Lund University G5 (169 x 239 mm)
- **Compiler**: XeLaTeX via latexmk
- **Bibliography**: biber
- **Source format**: Quarto/pandoc-rendered `.tex` files are assumed. Pure LaTeX source should work — see the note at the top of `preamble.tex` for details on which commands are pandoc-specific and can be removed if they cause conflicts.

---

## Credits

Original university LaTeX template by Daniel Michalik et al. (Lund University) and Nicholas Ford (Lund University). Build pipeline and template adaptation by Jonas Kreutzer.
