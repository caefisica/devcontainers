#!/bin/bash
# Checks that every tool the README names does its job in the image.
set -euo pipefail

cd "$(mktemp -d)"

cat > document.tex <<'TEX'
\documentclass{article}
\usepackage[T1]{fontenc}
\usepackage{lmodern}
\usepackage[spanish]{babel}
\begin{document}
\begin{equation}
E = mc^2
\end{equation}
La energía de un cuerpo en reposo.
\end{document}
TEX

cat > document.typ <<'TYP'
La energía de un cuerpo en reposo: $E = m c^2$.
TYP

latexmk -pdf -interaction=nonstopmode -halt-on-error document.tex
typst compile document.typ typst.pdf

latexindent document.tex > indented.tex
grep -qP '^\tE = mc' indented.tex
chktex document.tex

git --version
pygmentize -V
gs --version

[[ $(locale charmap) == UTF-8 ]]
[[ -w $(kpsewhich -var-value TEXMFDIST) ]]
[[ $(fc-match 'Liberation Sans' family) == 'Liberation Sans' ]]
