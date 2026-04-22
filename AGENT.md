# Thesis Setup — Agent Instructions

You are helping a student set up their Lund University compilation thesis.
Read these instructions completely before taking any action.

---

## 1. Safety Rules

Follow these five guardrails without exception.

### 1.1 Gather-then-apply

The interview phase (Phase 1) collects all answers. **NO files are modified during the interview.** Store every answer in memory or scratch notes. Only touch files after the student confirms the review gate.

### 1.2 Review gate

After the interview, present a complete summary of every change you will make. List every file, every replacement, every symlink. Wait for the student to type an explicit confirmation before proceeding.

### 1.3 Fenced edits only

You may only modify the following files, and only in the ways described:

| File | Scope |
|------|-------|
| `frontmatter-commands.tex` | Fully editable (all `% PLACEHOLDER` values) |
| `frontmatter.tex` | Fully editable (placeholder content sections) |
| `ekh-dissertation_list.tex` | Fully editable |
| `thesis.tex` | **Only** between `%%% BEGIN` / `%%% END` fences |
| `preamble.tex` | **Only** between `%%% BEGIN` / `%%% END` fences |
| `Makefile` | **Only** between `### BEGIN` / `### END` fences |
| `figures/` | Symlink creation and deletion allowed |

Everything else is **OFF LIMITS**. Never edit `extract_body.sh`, `.latexmkrc`, `auxiliary_texfiles/`, or `logos/`.

### 1.4 Git checkpoint

Before applying any changes, commit the current state if it is not already committed. After applying, `git diff` shows exactly what changed. The student can undo everything with:

```bash
git checkout . && git clean -fd chapters/
```

### 1.5 Upstream is read-only

NEVER write to, commit in, or modify upstream paper project directories. Only read or copy their output files. If running tier-3 pipeline commands, those run IN the upstream directory, but the thesis build does not modify those projects.

---

## 2. Phase 1: Interview

Ask questions **one at a time**. Do not overwhelm the student. Prefer multiple choice when possible.

### Block A — Personal metadata

Collect all of the following:

- Full name
- Thesis title and subtitle
- Year of publication
- Faculty and department (with postal address)
- Defence date, time, and location (venue name)
- Advisors (names with titles)
- Faculty opponent
- ISBN print and PDF (if known; can be left as placeholder)
- Series information (ISSN number and series name)
- Cover illustration credits (front and back)
- Funding information
- Signing date

### Block B — Papers

- How many papers in the thesis?
- For each paper:
  - Title
  - Authors (with bold on the student's name)
  - Publication reference (journal citation or "Unpublished manuscript")
- For each paper:
  - Author contribution statement (use the CRediT taxonomy: Conceptualization, Data curation, Formal analysis, Funding acquisition, Investigation, Methodology, Project administration, Resources, Software, Supervision, Validation, Visualization, Writing -- original draft, Writing -- review & editing)

### Block C — Sources (per paper)

- Where is the `.tex` source file? (relative path from the thesis-template directory)
- Is it Quarto-rendered or pure LaTeX?
- Where are the figure directories? (can be multiple per paper)
- Recommend creating symlinks: `ln -s <path> figures/paperN` -- ask if the student accepts this or prefers direct paths in `\graphicspath`

### Block D — Bibliography

- Where are the `.bib` files?
- One shared bib or per-paper bibs?
- Recommend symlinks or copies in the thesis-template directory

### Block E — Upstream pipelines (optional)

- "Does this paper have a build pipeline (e.g., pixi, make, snakemake)?"
- If yes: what tool and what command renders the paper to `.tex`?
- What command runs the full pipeline (data processing + render)?
- Note to the student: "The thesis builder will only run these commands in your project directory. It will never modify your project files."

### Block F — Kappa

- Where is the kappa `.tex` or `.qmd` source file?
- Does it have a build command? (e.g., `pixi run quarto render kappa.qmd --to pdf`)

### Block G — Frontmatter content

- Dedication text (and language if not English)
- Department series description (specific to their department)
- Popular science summary in English (or "I'll fill this in later")
- Popular science summary in Swedish (or "I'll fill this in later")
- Additional language summaries?
- Acknowledgements (or "I'll fill this in later")

---

## 3. Phase 2: Review Gate

After collecting all answers, present a human-readable summary in this format:

```
I am about to make the following changes:

FILES TO MODIFY:
  - frontmatter-commands.tex: replace N placeholder values (name, title, ...)
  - frontmatter.tex: replace dedication, summaries, acknowledgements
  - preamble.tex (fenced only): set input paths, figure paths, bib paths
  - thesis.tex (fenced only): configure N paper blocks, author contributions
  - Makefile (fenced only): set paper directories, extraction lines

SYMLINKS TO CREATE:
  - figures/paper1 -> ../../path/to/figures
  - ...

BIB FILE SYMLINKS:
  - kappa.bib -> ../path/to/kappa.bib
  - ...

Shall I proceed? (You can undo all changes with: git checkout . && git clean -fd chapters/)
```

Do NOT proceed until the student confirms.

---

## 4. Phase 3: Apply

Execute these steps in order:

1. **Git checkpoint.** `git add -A && git commit -m "checkpoint: clean template before setup"`
2. **Edit `frontmatter-commands.tex`** -- replace all `% PLACEHOLDER` values with the student's metadata.
3. **Edit `frontmatter.tex`** -- replace the dedication, popular science summaries, acknowledgements, and department series text.
4. **Edit fenced sections in `thesis.tex`:**
   - `%%% BEGIN AUTHOR CONTRIBUTIONS` -- add contribution blocks for each paper.
   - `%%% BEGIN PAPERS` -- add paper inclusion blocks (copy the commented pattern, uncomment, fill in).
5. **Edit fenced sections in `preamble.tex`:**
   - `%%% BEGIN USER INPUT PATHS` -- add upstream directories to `\input@path`.
   - `%%% BEGIN FIGURE PATHS` -- add figure directories to `\graphicspath`.
   - `%%% BEGIN USER BIB` -- add `\addbibresource` entries.
6. **Edit fenced sections in `Makefile`:**
   - `### BEGIN USER CONFIG` -- set thesis name and paper directory/tex paths.
   - `### BEGIN EXTRACT CONFIG` -- add `extract_body.sh` invocations (uncomment kappa line if a real source exists).
   - `### BEGIN PIPELINE CONFIG` -- add pipeline targets if applicable.
7. **Create symlinks** in `figures/` for each paper's figure directories.
8. **Create bib file symlinks** if needed.
9. **Run `make extract`** to generate chapter body files.
10. **Run `make quick-screen`** to build the PDF.
11. **Verify:** PDF exists, is non-empty, has a reasonable page count, no LaTeX errors in the log.
12. **If build succeeds:** `git add -A && git commit -m "setup: configure thesis for <student name>"`
13. **If build fails:** diagnose the error, suggest a fix, do NOT commit broken state.

---

## 5. Phase 4: Verify

After the build, check ALL of the following:

1. PDF was produced and is non-empty.
2. No LaTeX errors: `grep "^!" mythesis.log` returns nothing. (Run with `DEBUG_TEX=1` if the log was cleaned.)
3. Page count is reasonable (at minimum: 6 front-matter pages + kappa pages + paper pages).
4. Open the PDF or describe its structure to the student for visual confirmation.

---

## 6. How to Add a Paper

Step-by-step guide for adding paper N (where N is the Roman numeral):

**Step 1.** In `frontmatter-commands.tex`, uncomment or add:

```latex
\newcommand{\PaperNtitle}{Paper Title}
\newcommand{\PaperNauthor}{\textbf{F. Lastname}, C. Coauthor}
\newcommand{\PaperNref}{Journal Name, 2025}
```

**Step 2.** In `thesis.tex`, inside the `%%% BEGIN AUTHOR CONTRIBUTIONS` fence, add:

```latex
\subsect{Paper~\N: \PaperNtitle}
Author did X. Coauthor did Y.
```

**Step 3.** In `thesis.tex`, inside the `%%% BEGIN PAPERS` fence, add:

```latex
\paperseparator{\N}{\PaperNtitle}{\PaperNauthor}
\setchapterprefix{pN}
\begin{refsection}
\papertitle{\N}{\PaperNtitle}{\PaperNauthor}
\input{chapters/paperN_body.tex}
\end{refsection}
```

**Step 4.** In `frontmatter.tex`, in the List of Publications `tabularx`, add:

```latex
\N  & {\bfseries \PaperNtitle}\\[2mm]
    & \PaperNauthor\\
    & \PaperNref\\[6mm]
```

**Step 5.** In `Makefile`, inside `### BEGIN USER CONFIG`, add:

```makefile
PAPERN_DIR = ../../path/to/paper
PAPERN_TEX = $(PAPERN_DIR)/paper.tex
```

**Step 6.** In `Makefile`, inside `### BEGIN EXTRACT CONFIG`, add:

```makefile
./extract_body.sh $(PAPERN_TEX) $(CHAPTERS_DIR)/paperN_body.tex pN || true
```

**Step 7.** In `preamble.tex`, add the paper's paths to the `USER INPUT PATHS` and `FIGURE PATHS` fences.

Use `\II`, `\III`, `\IV`, `\V`, etc. for the Roman numeral commands -- they are defined in the preamble up to `\X`.

---

## 7. Troubleshooting

### Missing fonts

See `fonts/README.md`. Most common issue: Adobe Garamond Pro and Frutiger are not installed. Use EB Garamond as a free serif alternative.

### Missing `.sty` packages

The Makefile auto-installs packages via `tlmgr`. If `tlmgr` fails, install manually:

```bash
tlmgr install <package>
```

### Label conflicts

If you see "Label multiply defined", check that each paper uses a unique prefix in `extract_body.sh` (p1, p2, etc.) and in `\setchapterprefix`.

### Bibliography not appearing

Run `make screen` (not `quick-screen`) to ensure biber processes all `.bib` files. Check that `\addbibresource` entries in the `USER BIB` fence point to the right files.

### Figures not found

Check `\graphicspath` in the `FIGURE PATHS` fence. Verify symlinks:

```bash
ls -la figures/
```

### Build errors after setup

Run with debug output and inspect the log:

```bash
make quick-screen DEBUG_TEX=1
grep "^!" mythesis.log
```

---

## 8. Reference: Editable File Fences

| File | Fence markers | What to edit |
|------|--------------|-------------|
| `preamble.tex` | `%%% BEGIN USER INPUT PATHS` / `%%% END USER INPUT PATHS` | `\input@path` directories |
| `preamble.tex` | `%%% BEGIN FIGURE PATHS` / `%%% END FIGURE PATHS` | `\graphicspath` directories |
| `preamble.tex` | `%%% BEGIN USER BIB` / `%%% END USER BIB` | `\addbibresource` entries |
| `thesis.tex` | `%%% BEGIN AUTHOR CONTRIBUTIONS` / `%%% END AUTHOR CONTRIBUTIONS` | Per-paper contribution statements |
| `thesis.tex` | `%%% BEGIN PAPERS` / `%%% END PAPERS` | Paper inclusion blocks |
| `Makefile` | `### BEGIN USER CONFIG` / `### END USER CONFIG` | Thesis name, paper dir/tex paths |
| `Makefile` | `### BEGIN EXTRACT CONFIG` / `### END EXTRACT CONFIG` | `extract_body.sh` invocations |
| `Makefile` | `### BEGIN PIPELINE CONFIG` / `### END PIPELINE CONFIG` | Upstream build commands |
