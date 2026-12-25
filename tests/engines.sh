#!/bin/bash
# Compiles a document with a biber bibliography and an OpenType font in
# LuaLaTeX and in XeLaTeX.
set -euo pipefail

cd "$(mktemp -d)"

cat > document.tex <<'TEX'
\documentclass{article}
\usepackage{fontspec}
\setmainfont{Liberation Serif}
\usepackage[spanish]{babel}
\usepackage[backend=biber]{biblatex}
\addbibresource{references.bib}
\begin{document}
La energía de un cuerpo en reposo \cite{einstein}.
\printbibliography
\end{document}
TEX

cat > references.bib <<'BIB'
@article{einstein,
  author = {Einstein, Albert},
  title = {Zur Elektrodynamik bewegter Körper},
  journaltitle = {Annalen der Physik},
  date = {1905},
}
BIB

for engine in lualatex xelatex; do
  latexmk "-$engine" -outdir="$engine" -interaction=nonstopmode -halt-on-error document.tex
  [[ -s $engine/document.pdf ]]
  grep -q 'entry{einstein}' "$engine/document.bbl"
done
