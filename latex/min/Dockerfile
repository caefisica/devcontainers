# syntax=docker/dockerfile:1.5

FROM ubuntu:noble AS chktex-builder
ARG CHKTEX_VERSION=1.7.9
ARG CHKTEX_MIRROR="https://download.savannah.gnu.org/releases/chktex"

WORKDIR /tmp/chktex-builder
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends g++ make curl wget ca-certificates perl && \
    curl -fL --retry 5 -o- ${CHKTEX_MIRROR}/chktex-${CHKTEX_VERSION}.tar.gz | tar xz --strip-components=1 && \
    ./configure && \
    make

FROM ubuntu:noble AS typst-builder
ARG TYPST_VERSION=0.13.1
ARG TARGETARCH

WORKDIR /tmp/typst-builder

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl ca-certificates xz-utils && \
    case ${TARGETARCH} in amd64) ARCH=x86_64 ;; arm64) ARCH=aarch64 ;; *) ARCH=x86_64 ;; esac && \
    curl -fL -o- "https://github.com/typst/typst/releases/download/v${TYPST_VERSION}/typst-${ARCH}-unknown-linux-musl.tar.xz" | tar xJ --strip-components=1

FROM ubuntu:noble
ARG VARIANT="noble"
ARG TARGETPLATFORM
ARG TARGETOS
ARG TARGETARCH

LABEL org.opencontainers.image.title="LaTeX-min" \
      org.opencontainers.image.authors="@caefisica" \
      org.opencontainers.image.url="https://github.com/caefisica/devcontainers/" \
      org.opencontainers.image.documentation="https://github.com/caefisica/devcontainers/blob/master/latex/README.md" \
      org.opencontainers.image.source="https://github.com/caefisica/devcontainers/tree/master/latex" \
      org.opencontainers.image.description="A minimal LaTeX + Typst development environment. Add packages with tlmgr as needed."

ARG SCHEME="scheme-basic"
ARG DOCFILES=0
ARG SRCFILES=0
ARG TEXLIVE_VERSION=2026
ARG TEXLIVE_MIRROR="https://mirror.ctan.org/systems/texlive/tlnet"
ARG DEBIAN_FRONTEND="noninteractive"

ENV LANG="es_ES.UTF-8" \
    LANGUAGE="es_ES.UTF-8" \
    TERM="xterm" \
    TEXDIR="/usr/local/texlive/${TEXLIVE_VERSION}" \
    TEXUSERDIR="/texlive-user" \
    PATH="${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig vim neovim python3-pygments ttf-mscorefonts-installer ghostscript locales perl libencode-locale-perl wget curl ca-certificates xz-utils && \
    locale-gen ${LANG} && \
    update-locale LANG=${LANG} && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/texlive

RUN wget --no-check-certificate "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz" && \
    wget --no-check-certificate "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz.sha512" && \
    sha512sum -c install-tl-unx.tar.gz.sha512 && \
    tar xzf install-tl-unx.tar.gz --strip-components=1 && \
    rm install-tl-unx.tar.gz install-tl-unx.tar.gz.sha512

COPY <<EOF /tmp/texlive/profile.txt
selected_scheme ${SCHEME}
instopt_letter 1
instopt_adjustpath 0
tlpdbopt_autobackup 0
tlpdbopt_desktop_integration 0
tlpdbopt_file_assocs 0
tlpdbopt_install_docfiles ${DOCFILES}
tlpdbopt_install_srcfiles ${SRCFILES}
EOF

RUN export TEXLIVE_INSTALL_NO_CONTEXT_CACHE=1 && \
    export TEXLIVE_INSTALL_NO_WELCOME=1 && \
    ./install-tl -profile /tmp/texlive/profile.txt -no-interaction -texdir ${TEXDIR} -texuserdir ${TEXUSERDIR} && \
    rm -rf /tmp/texlive ${TEXDIR}/*.log

RUN apt-get update && \
    apt-get install -y --no-install-recommends cpanminus make gcc libc6-dev && \
    cpanm -n -q --local-lib "${TEXDIR}/perl5" Log::Log4perl XString Log::Dispatch::File YAML::Tiny File::HomeDir Unicode::GCString && \
    apt-get remove -y cpanminus make gcc libc6-dev && \
    apt-get clean autoclean && \
    apt-get autoremove -y && \
    rm -rf /var/lib/{apt,dpkg,cache,log}/

ENV PATH="/usr/local/texlive/${TEXLIVE_VERSION}/bin/x86_64-linux:${PATH}"

RUN tlmgr update --self --all && \
    tlmgr install latexmk latexindent && \
    tlmgr update --all && \
    texhash

COPY --from=chktex-builder /tmp/chktex-builder/chktex /usr/local/bin/chktex
COPY --from=typst-builder /tmp/typst-builder/typst /usr/local/bin/typst

RUN tlmgr version && \
    latexmk -version && \
    texhash --version && \
    chktex --version && \
    typst --version

WORKDIR /workspace
