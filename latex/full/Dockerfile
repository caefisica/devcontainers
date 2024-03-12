# syntax=docker/dockerfile:1.5

FROM ubuntu:mantic as chktex-builder
ARG CHKTEX_VERSION=1.7.6
ARG CHKTEX_MIRROR="http://download.savannah.gnu.org/releases/chktex"

WORKDIR /tmp/chktex-builder
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends g++ make curl && \
    curl -fL -o- ${CHKTEX_MIRROR}/chktex-${CHKTEX_VERSION}.tar.gz | tar xz --strip-components=1 && \
    ./configure && \
    make

FROM ubuntu:mantic
ARG VARIANT="mantic"
ARG TARGETPLATFORM
ARG TARGETOS
ARG TARGETARCH

LABEL org.opencontainers.image.title="LaTeX-full" \
      org.opencontainers.image.authors="David Duran <contacto@altmails.com>" \
      org.opencontainers.image.url="https://github.com/caefisica/devcontainers/" \
      org.opencontainers.image.documentation="https://github.com/caefisica/devcontainers/blob/master/latex/README.md" \
      org.opencontainers.image.source="https://github.com/caefisica/devcontainers/tree/master/latex" \
      org.opencontainers.image.description="Un entorno completo de desarrollo de LaTeX. Perfecto para utilizar plantillas sin tener que instalar paquetes adicionales."

ARG SCHEME="scheme-full"
ARG DOCFILES=0
ARG SRCFILES=0
ARG TEXLIVE_VERSION=2023
ARG TEXLIVE_MIRROR="https://mirror.ctan.org/systems/texlive/tlnet"
ARG DEBIAN_FRONTEND="noninteractive"

ENV LANG="es_ES.UTF-8" \
    LANGUAGE="es_ES:es" \
    TERM="xterm" \
    TEXDIR="/usr/local/texlive" \
    TEXUSERDIR="/texlive-user" \
    PATH="${TEXDIR}/bin/aarch64-linux:${TEXDIR}/bin/x86_64-linux:${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig vim neovim python3-pygments ttf-mscorefonts-installer ghostscript locales perl-modules libencode-locale-perl && \
    locale-gen ${LANG} && \
    update-locale LANG=${LANG} && \
    apt-get clean autoclean && \
    apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/texlive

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

RUN wget --no-check-certificate -qO- "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz" | tar xz --strip-components=1 && \
    export TEXLIVE_INSTALL_NO_CONTEXT_CACHE=1 && \
    export TEXLIVE_INSTALL_NO_WELCOME=1 && \
    ./install-tl -profile /tmp/texlive/profile.txt -no-interaction -texdir ${TEXDIR} -texuserdir ${TEXUSERDIR} && \
    rm -rf /tmp/texlive ${TEXDIR}/*.log

# Install `latexindent` dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends cpanminus make gcc libc6-dev && \
    cpanm -n -q Log::Log4perl && \
    cpanm -n -q XString && \
    cpanm -n -q Log::Dispatch::File && \
    cpanm -n -q YAML::Tiny && \
    cpanm -n -q File::HomeDir && \
    cpanm -n -q Unicode::GCString && \
    apt-get remove -y cpanminus make gcc libc6-dev && \
    apt-get clean autoclean && \
    apt-get autoremove -y && \
    rm -rf /var/lib/{apt,dpkg,cache,log}/

ENV PATH="/usr/local/texlive/${TEXLIVE_VERSION}/bin/x86_64-linux:${PATH}"

RUN tlmgr update --self --all && \
    tlmgr update --all && \
    texhash

COPY --from=chktex-builder /tmp/chktex-builder/chktex /usr/local/bin/chktex

RUN tlmgr version && \
    latexmk -version && \
    texhash --version && \
    chktex --version

WORKDIR /workspace