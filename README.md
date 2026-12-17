# Devcontainers

Pre-built development containers for [@caefisica](https://github.com/caefisica)
projects: a working toolchain without a local install. Published to ghcr.io,
signed with cosign.

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace \
  ghcr.io/caefisica/devcontainers/latex-full latexmk -pdf main.tex
```

Or point a devcontainer at the image, as
[latex-templates](https://github.com/caefisica/latex-templates) does:

```json
{
    "name": "LaTeX",
    "image": "ghcr.io/caefisica/devcontainers/latex-full:master"
}
```

Two variants: `latex-full` (TeX Live full scheme; compiles the
[latex-templates](https://github.com/caefisica/latex-templates) designs with no
setup) and `latex-min` (basic scheme; add packages with `tlmgr`). Both ship TeX
Live 2026, Typst, latexmk, latexindent and chktex on Ubuntu 24.04.

[latex/README.md](latex/README.md) covers the variants and local builds.
