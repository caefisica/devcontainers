# Devcontainers

Pre-built development containers for [@caefisica](https://github.com/caefisica) projects — a working toolchain without a local install.

## Images

| Image | Contents | Use it for |
| --- | --- | --- |
| `ghcr.io/caefisica/devcontainers/latex-full` | TeX Live full + Typst, chktex, latexindent, latexmk | Everything — the [templates](https://github.com/caefisica/latex-templates) compile out of the box |
| `ghcr.io/caefisica/devcontainers/latex-min` | TeX Live basic + Typst, chktex, latexindent, latexmk | CI and advanced users who add packages with `tlmgr` |

Published to the GitHub Container Registry, signed with cosign.

## Use

Compile a document without installing TeX Live:

```bash
docker run --rm -v "$PWD:/workspace" -w /workspace \
  ghcr.io/caefisica/devcontainers/latex-full latexmk -pdf main.tex
```

Or point a devcontainer at it — this is what
[latex-templates](https://github.com/caefisica/latex-templates) does:

```json
{
    "name": "LaTeX",
    "image": "ghcr.io/caefisica/devcontainers/latex-full:master"
}
```

## Build locally

```bash
docker build -f latex/full/Dockerfile -t latex-full .   # or latex/min/Dockerfile
```

## What's inside

- **TeX Live 2025** (`scheme-full` / `scheme-basic`) on Ubuntu 24.04, with `latexmk`, `latexindent`, `biber` and a Spanish locale.
- **Typst** — the compiler for the `.typ` templates.
- **chktex** for linting.

See [latex/README.md](latex/README.md) for the variant details.
