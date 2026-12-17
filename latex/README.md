# LaTeX images

```bash
docker build -f latex/full/Dockerfile -t caefisica/latex-full .
docker build -f latex/min/Dockerfile -t caefisica/latex-min .
```

Two variants of the same toolchain: TeX Live 2026, Typst, latexmk, latexindent
and chktex on Ubuntu 24.04.

| Variant | TeX Live scheme | Choose when |
| --- | --- | --- |
| `latex-full` | `scheme-full` | Every package installed; the [caefisica templates](https://github.com/caefisica/latex-templates) compile with no extra setup |
| `latex-min` | `scheme-basic` | You know which packages you need and install them with `tlmgr install` |

Mount the document directory at `/workspace` to compile:

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace \
  caefisica/latex-full latexmk -pdf document.tex
docker run --rm -v "$PWD:/workspace" -w /workspace \
  caefisica/latex-full typst compile main.typ
```

Both images carry a Spanish locale (`es_ES.UTF-8`); set `LANG` to override. CI
builds and signs them on pushes to `latex/` and on the first of each month.
