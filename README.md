# Devcontainers

Container images with a working LaTeX and Typst toolchain, for
[@caefisica](https://github.com/caefisica) projects. They run on amd64 and
arm64.

```bash
docker run --rm -v "$PWD:/workspace" \
  ghcr.io/caefisica/devcontainers/latex-standard latexmk -pdf main.tex
```

To use one as a devcontainer, name it in `.devcontainer/devcontainer.json`. The
image sets the user and the VS Code extensions.

```json
{
  "image": "ghcr.io/caefisica/devcontainers/latex-standard"
}
```

| Image            | Download | TeX Live packages                                                           |
| ---------------- | -------- | --------------------------------------------------------------------------- |
| `latex-standard` | 0.4 GB   | LaTeX, maths, pictures, Spanish, common fonts, LuaLaTeX, XeLaTeX and biber. |
| `latex-full`     | 2.2 GB   | All of them, with every font, language and publisher class.                 |
| `latex-min`      | 0.2 GB   | The basic scheme and Spanish.                                               |

Every [template](https://github.com/caefisica/latex-templates) compiles in
`latex-standard` and `latex-full`. `tlmgr install` adds a missing package to any
image.

- TeX Live 2026, latexmk, latexindent and chktex
- Typst, Pygments, Ghostscript and git
- Liberation and DejaVu fonts, and a Spanish locale (set `LANG` to change it)
- Signed with cosign, and tagged by date (`:2026-12-25`) to pin a version

[Development](docs/development.md) covers building and testing the images.
