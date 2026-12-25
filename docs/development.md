# Development

[mise](https://mise.jdx.dev) installs the linters. The image tests need Docker.

```bash
mise run check          # lint
mise run test:min       # build latex-min and check its tools
mise run test:standard  # build latex-standard and compile every template
mise run test:full      # build latex-full and compile every template
```

One [Dockerfile](../Dockerfile) builds every image. `VARIANT` picks the TeX Live
tree, `full`, `standard` or `min`, and the rest is shared. The tests are stages
of the same file, so a build that reaches `test-<variant>` has passed them.

## Updates

The base images are pinned by digest. Dependabot opens a pull request when one
changes, and CI tests every image on both architectures.

A merge to `master` that changes an image publishes it as `latest`, `master` and
the date.
