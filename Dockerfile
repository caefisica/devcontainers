# syntax=docker/dockerfile:1

ARG VARIANT=full

FROM ghcr.io/typst/typst:0.15.1@sha256:032e292249bcd378480cc7c142cfa324b63ef8aadeb88d7e7230320c4c9c422f AS typst

FROM texlive/texlive:latest-full@sha256:24face11dc1c64a6e650356a90ea8624d28ebabd83c2d5d7e4f611816d204b68 AS texlive-full

FROM texlive/texlive:latest-basic@sha256:a237739d3789690a138bcac3665b43fe85315b168d5e3c15aa6f187f7b3b6ad0 AS texlive-min
# The default, mirror.ctan.org, redirects to a random mirror that may be broken.
ARG TLNET=https://ftp.fau.de/ctan/systems/texlive/tlnet
# tlmgr refuses to install anything while a newer tlmgr exists.
RUN tlmgr --repository "$TLNET" update --self \
    && tlmgr --repository "$TLNET" install babel-spanish chktex hyphen-spanish latexindent latexmk

# The LaTeX collections, without the publisher classes and Asian languages: they
# depend on fonts that make up most of the full tree.
FROM texlive-min AS texlive-standard
RUN tlmgr --repository "$TLNET" install \
        biber \
        biblatex \
        collection-fontsrecommended \
        collection-langspanish \
        collection-latexextra \
        collection-latexrecommended \
        collection-luatex \
        collection-mathscience \
        collection-pictures \
        collection-plaingeneric \
        fontawesome \
        sansmathaccent \
        texcount \
        xetex

# hadolint ignore=DL3006
FROM texlive-${VARIANT} AS texlive

# The upstream images carry Java, gnuplot and more. Only their TeX tree is used.
FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS image

# The lib*-perl packages are what latexindent loads.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fontconfig \
        fonts-dejavu-core \
        fonts-liberation \
        ghostscript \
        git \
        gnupg \
        less \
        libfile-homedir-perl \
        liblog-dispatch-perl \
        liblog-log4perl-perl \
        libunicode-linebreak-perl \
        libyaml-tiny-perl \
        locales \
        openssh-client \
        perl \
        python3-pygments \
        sudo \
    && rm -rf /var/lib/apt/lists/* \
    && sed -i 's/^# \(es_ES.UTF-8\)/\1/' /etc/locale.gen \
    && locale-gen

RUN useradd --create-home --uid 1000 --shell /bin/bash vscode \
    && echo 'vscode ALL=(root) NOPASSWD:ALL' > /etc/sudoers.d/vscode \
    && chmod 0440 /etc/sudoers.d/vscode

COPY --from=typst /bin/typst /usr/local/bin/typst

# vscode owns the tree so that tlmgr installs packages without sudo.
COPY --from=texlive --chown=1000:1000 /usr/local/texlive /usr/local/texlive

# The directory of the binaries is named after the year and the architecture.
RUN ln -s /usr/local/texlive/20*/bin/*-linux /usr/local/texlive/bin \
    && ln -s /usr/local/texlive/20*/texmf-var/fonts/conf/texlive-fontconfig.conf /etc/fonts/conf.d/09-texlive.conf

ENV LANG=es_ES.UTF-8 \
    PATH=/usr/local/texlive/bin:$PATH

LABEL devcontainer.metadata='[{"remoteUser":"vscode","customizations":{"vscode":{"extensions":["james-yu.latex-workshop","myriad-dreamin.tinymist"]}}}]'

WORKDIR /workspace

FROM image AS test-min
COPY tests /tests
USER vscode
RUN /tests/toolchain.sh

FROM test-min AS test-standard
RUN /tests/engines.sh
# templates is a build context: a checkout of caefisica/latex-templates.
# hadolint ignore=DL3022
COPY --from=templates --chown=1000:1000 / /home/vscode/latex-templates
RUN /tests/templates.sh /home/vscode/latex-templates

FROM test-standard AS test-full

FROM image
