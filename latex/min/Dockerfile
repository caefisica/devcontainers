# syntax=docker/dockerfile:1.5

FROM ubuntu:mantic as chktex-builder
ARG CHKTEX_VERSION=1.7.6
ARG CHKTEX_MIRROR="http://download.savannah.gnu.org/releases/chktex"

WORKDIR /tmp/chktex-builder
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends g++ make curl wget && \
    curl -fL -o- ${CHKTEX_MIRROR}/chktex-${CHKTEX_VERSION}.tar.gz | tar xz --strip-components=1 && \
    ./configure && \
    make

FROM ubuntu:mantic
ARG VARIANT="mantic"
ARG TARGETPLATFORM
ARG TARGETOS
ARG TARGETARCH

LABEL org.opencontainers.image.title="LaTeX-min" \
      org.opencontainers.image.authors="David Duran <contacto@altmails.com>" \
      org.opencontainers.image.url="https://github.com/caefisica/devcontainers/" \
      org.opencontainers.image.documentation="https://github.com/caefisica/devcontainers/blob/master/latex/README.md" \
      org.opencontainers.image.source="https://github.com/caefisica/devcontainers/tree/master/latex" \
      org.opencontainers.image.description="Un entorno mínimo de desarrollo de LaTeX. Ideal para usuarios avanzados que deseen una configuración liviana y rápida. Perfecto si ya sabes cómo agregar paquetes según lo necesites."

ARG SCHEME="scheme-basic"
ARG DOCFILES=0
ARG SRCFILES=0
ARG TEXLIVE_VERSION=2023
ARG TEXLIVE_MIRROR="https://mirror.ctan.org/systems/texlive/tlnet"
ARG DEBIAN_FRONTEND="noninteractive"
ENV LANG="es_ES.UTF-8" \
    LANGUAGE="es_ES.UTF-8" \
    TERM="xterm" \
    TEXDIR="/usr/local/texlive/${TEXLIVE_VERSION}" \
    TEXUSERDIR="/texlive-user" \
    PATH="${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends fontconfig vim neovim python3-pygments ttf-mscorefonts-installer ghostscript locales perl perl-modules libencode-locale-perl && \
    locale-gen ${LANG} && \
    update-locale LANG=${LANG} && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/texlive

RUN wget --no-check-certificate "${TEXLIVE_MIRROR}/install-tl-unx.tar.gz" && \
    echo "05c8404a82bfa0d1c4cc6d8a00b0505f4c3408d6975de1d14673623eb00b81521a1fc52de69cf5086208676bc65f0b3cbfcdfbb8c72584738979f313afdef9af *install-tl-unx.tar.gz" | sha512sum --check && \
    tar xzf install-tl-unx.tar.gz --strip-components=1 && \
    rm install-tl-unx.tar.gz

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

RUN echo "PATH=$PATH"
RUN echo "Debugging PATH: ${PATH}" && \
    ls -la /usr/local/texlive/${TEXLIVE_VERSION}/bin/x86_64-linux/ && \
    find /usr/local/texlive -name tlmgr -type f
ENV PATH="${PATH}:/usr/local/texlive/${TEXLIVE_VERSION}/bin/${TARGETARCH}-linux"
ENV PERL5LIB=/usr/local/texlive/${TEXLIVE_VERSION}/texmf-dist/scripts/texlive:/usr/local/texlive/${TEXLIVE_VERSION}/tlpkg

RUN perl /usr/local/texlive/2023/texmf-dist/scripts/texlive/tlmgr.pl update --self --all && \
    perl /usr/local/texlive/2023/texmf-dist/scripts/texlive/tlmgr.pl install latexmk latexindent && \
    perl /usr/local/texlive/2023/texmf-dist/scripts/texlive/tlmgr.pl update --all && \
    texhash

COPY --from=chktex-builder /tmp/chktex-builder/chktex /usr/local/bin/chktex

RUN tlmgr version && \
    latexmk -version && \
    texhash --version && \
    chktex --version

WORKDIR /workspace