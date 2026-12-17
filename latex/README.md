# LaTeX images

Two variants of the same toolchain — TeX Live + Typst, latexmk, latexindent and chktex on Ubuntu 24.04.

| Variant | TeX Live scheme | Size | Choose when |
| --- | --- | --- | --- |
| `latex-full` | `scheme-full` | Large | You want every package installed; the [caefisica templates](https://github.com/caefisica/latex-templates) compile with no extra setup |
| `latex-min` | `scheme-basic` | Small | You know which packages you need and install them with `tlmgr install` |

Both images ship with a Spanish locale (`es_ES.UTF-8`) for documents written in Spanish. Set `LANG` to override.

## Build

```bash
docker build -f latex/full/Dockerfile -t caefisica/latex-full .
docker build -f latex/min/Dockerfile -t caefisica/latex-min .
```

## Run

Mount your document directory at `/workspace`:

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace \
  caefisica/latex-full latexmk -pdf document.tex
```

Typst works the same way:

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace \
  caefisica/latex-full typst compile main.typ
```

## CI

The images build and publish to `ghcr.io` on every push to `master` that touches `latex/`, on the first of each month, and on demand. Pull requests build both variants without pushing. Published images are signed with cosign.
