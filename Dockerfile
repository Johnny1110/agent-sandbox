FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG TZ=UTC

# ── System packages ──────────────────────────────────────────────────────────
# Essentials + networking + shell + utilities
RUN apt-get update && apt-get install -y --no-install-recommends \
    # base & build
    build-essential \
    ca-certificates \
    curl \
    wget \
    gnupg \
    lsb-release \
    software-properties-common \
    # shell & terminal
    zsh \
    bash \
    tmux \
    # text editing
    vim \
    nano \
    # version control
    git \
    git-lfs \
    gh \
    # code search & navigation
    ripgrep \
    fd-find \
    fzf \
    silversearcher-ag \
    # json / yaml / text processing
    jq \
    yq \
    bat \
    tree \
    # compression
    unzip \
    zip \
    xz-utils \
    # process & system
    procps \
    htop \
    sudo \
    # networking / debugging
    less \
    openssh-client \
    netcat-openbsd \
    dnsutils \
    iputils-ping \
    # Python (system)
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    # misc
    locales \
    && ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && ln -sf /usr/bin/batcat /usr/local/bin/bat \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ── Locale ───────────────────────────────────────────────────────────────────
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# ── Node.js 22 (LTS, includes npm) ──────────────────────────────────────────
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && apt-get clean && rm -rf /var/lib/apt/lists/* \
    && npm --version && node --version

# ── Go ───────────────────────────────────────────────────────────────────────
ARG GO_VERSION=1.24.4
RUN curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -o /tmp/go.tar.gz \
    && tar -C /usr/local -xzf /tmp/go.tar.gz \
    && rm /tmp/go.tar.gz
ENV PATH="/usr/local/go/bin:${PATH}"
ENV GOPATH="/home/dev/go"
ENV PATH="${GOPATH}/bin:${PATH}"

# ── Non-root user ────────────────────────────────────────────────────────────
# uid 501 aligns with default macOS user, avoiding bind-mount permission issues
ARG USERNAME=dev
RUN groupadd --system --gid 501 ${USERNAME} \
    && useradd --system --create-home --uid 501 --gid 501 --shell /bin/zsh ${USERNAME} \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

# ── Shell setup ──────────────────────────────────────────────────────────────
COPY --chown=${USERNAME}:${USERNAME} config/zshrc /home/${USERNAME}/.zshrc
COPY --chown=${USERNAME}:${USERNAME} config/tmux.conf /home/${USERNAME}/.tmux.conf
COPY config/shell-init.sh /etc/agent-sandbox/shell-init.sh

# ── Workspace ────────────────────────────────────────────────────────────────
RUN mkdir -p /workspace && chown -R ${USERNAME}:${USERNAME} /workspace

# ── Environment ──────────────────────────────────────────────────────────────
ENV SHELL=/bin/zsh
ENV EDITOR=vim
ENV VISUAL=vim
ENV DEVCONTAINER=true
ENV PIP_ROOT_USER_ACTION=ignore

# ── Entrypoint ───────────────────────────────────────────────────────────────
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

USER ${USERNAME}
WORKDIR /workspace

# ── User-level tooling ───────────────────────────────────────────────────────
# pipx for isolated Python CLI tools
RUN pip3 install --user --break-system-packages pipx \
    && ~/.local/bin/pipx ensurepath

# ── Global npm tools (useful LSP-related) ────────────────────────────────────
RUN npm config set prefix "${HOME}/.local" \
    && npm install -g \
        typescript \
        typescript-language-server \
        pyright \
        bash-language-server \
        vscode-langservers-extracted \
        prettier \
        eslint \
    && npm cache clean --force

# ── Go LSP & tools (pure Go, no cgo needed) ───────────────────────────────────
ENV CGO_ENABLED=0
RUN go install golang.org/x/tools/gopls@latest \
    && go install github.com/go-delve/delve/cmd/dlv@latest \
    && go install mvdan.cc/gofumpt@latest \
    && go install honnef.co/go/tools/cmd/staticcheck@latest

# ── Clean up Go module cache to reduce image size ────────────────────────────
RUN go clean -modcache

ENV PATH="/home/${USERNAME}/.local/bin:${PATH}"

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/bin/zsh"]
