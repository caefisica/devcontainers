#!/bin/bash
# Compiles every template of a latex-templates checkout, in LaTeX and in Typst.
# usage: templates.sh CHECKOUT
set -euo pipefail

cd "$1"

for source in templates/*/main.tex; do
  echo "== $source"
  latexmk -cd -pdf -interaction=nonstopmode -halt-on-error "$source"
done

for source in templates/*/main.typ; do
  echo "== $source"
  typst compile --root . "$source" "${source%.typ}.typst.pdf"
done
