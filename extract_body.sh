#!/bin/bash
# Usage: ./extract_body.sh input.tex output_body.tex [prefix]
# Extracts content between \begin{document} and \end{document},
# removing preamble commands, \maketitle, \tableofcontents, and
# \usepackage lines that would conflict with the master preamble.
#
# If a prefix is given (e.g., "p1"), all \label{x} become \label{p1-x}
# and all \ref{x}, \autoref{x}, \hyperref[x] etc. are updated to match.
# This prevents label collisions when multiple papers are combined.

INPUT="$1"
OUTPUT="$2"
PREFIX="$3"

if [ -z "$INPUT" ] || [ -z "$OUTPUT" ]; then
    echo "Usage: $0 input.tex output_body.tex [prefix]"
    exit 1
fi

if [ ! -f "$INPUT" ]; then
    echo "Error: Input file '$INPUT' not found."
    exit 1
fi

# Resolve the directory of the input file relative to this script's directory,
# so that \input{results/...} paths can be rewritten to work from thesis-build/.
INPUT_DIR=$(cd "$(dirname "$0")" && dirname "$INPUT")

# Core extraction pipeline
RESULT=$(sed -n '/\\begin{document}/,/\\end{document}/p' "$INPUT" \
  | sed '1d;$d' \
  | sed '/\\maketitle/d' \
  | sed '/\\tableofcontents/d' \
  | sed '/\\thispagestyle{empty}/d' \
  | sed '/^\\usepackage/d' \
  | sed '/^\\PassOptionsToPackage/d' \
  | sed '/^\\documentclass/d' \
  | sed '/^\\bibliography{/d' \
  | sed '/^\\bibliographystyle{/d' \
  | sed '/^\\printbibliography$/d' \
  | sed 's|{[.]/|{|g' \
  | sed "s|\\\\input{results/|\\\\input{${INPUT_DIR}/results/|g" \
  | sed "s|\\\\input{images/|\\\\input{${INPUT_DIR}/images/|g")

# Apply label prefix if provided
if [ -n "$PREFIX" ]; then
    RESULT=$(echo "$RESULT" \
      | sed "s|\\\\label{|\\\\label{${PREFIX}-|g" \
      | sed "s|\\\\ref{|\\\\ref{${PREFIX}-|g" \
      | sed "s|\\\\autoref{|\\\\autoref{${PREFIX}-|g" \
      | sed "s|\\\\hyperref\[|\\\\hyperref[${PREFIX}-|g" \
      | sed "s|\\\\cref{|\\\\cref{${PREFIX}-|g" \
      | sed "s|\\\\Cref{|\\\\Cref{${PREFIX}-|g")
fi

echo "$RESULT" > "$OUTPUT"

# Strip keywords and classification codes (e.g. JEL) from abstracts.
# These are relevant for journal submissions but not for the thesis.
perl -0777 -i -pe 's/(\\begin\{abstract\}.*?)\n\n\\textbf\{(?:Keywords|JEL)[^}]*\}[^\n]*(?:\n(?!\\end\{abstract\})[^\n]+)*/$1/gs' "$OUTPUT"

# Inside landscape blocks, add a vertical height constraint to adjustbox so that
# tall tables (e.g. regression tables) don't overflow on G5 pages.
# In landscape, \textwidth still equals the portrait text width = available vertical space.
sed -i '' '/\\begin{landscape}/,/\\end{landscape}/ s/max width=\\linewidth/max width=\\linewidth, max totalheight=\\landscapetableheight/g' "$OUTPUT"

# Ensure references start on a new page (clearpage before the heading, not the bib list)
sed -i '' 's/^\\section\*{References}/\\clearpage\\section*{References}/' "$OUTPUT"

# Ensure appendices start on a new page
sed -i '' 's/^\\section\*{Appendix}/\\clearpage\\section*{Appendix}/' "$OUTPUT"

echo "Extracted body from $INPUT -> $OUTPUT${PREFIX:+ (prefix: $PREFIX)}"
