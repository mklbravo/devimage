# syntax=docker/dockerfile:1

FROM debian:13.8

ARG TARGETARCH

# --- Locale ---
ENV LANG=C.UTF-8
ENV LANGUAGE=C.UTF-8
ENV LC_ALL=C.UTF-8

# --- Debian packages ---
RUN apt-get update \
    && apt-get upgrade --yes \
    && apt-get install --no-install-recommends --yes \
        build-essential \
        ca-certificates \
        curl \
        git \
        openssh-client \
        python3 \
        python3-venv \
        ripgrep \
        tar \
        tmux \
        tmuxinator \
        tree-sitter-cli \
        wget \
        xz-utils \
        zsh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# --- GitHub CLI (upstream APT repository) ---
RUN mkdir -p /etc/apt/keyrings \
    && wget -qO /etc/apt/keyrings/githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    && chmod 0644 /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && printf '%s\n' "deb [arch=${TARGETARCH:?TARGETARCH must be set by Docker BuildKit} signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install --no-install-recommends --yes gh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# --- Container init (s6-overlay) ---
RUN --mount=type=bind,source=build-scripts/setup-s6overlay.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh

# --- Runtime files and shell setup ---
# The shell and tmux installers use the existing dotfiles.
COPY rootfs/ /
RUN chmod +x /usr/local/bin/devimage-*

RUN --mount=type=bind,source=build-scripts/setup-shell.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh

# --- Node.js and coding agents ---
RUN --mount=type=bind,source=build-scripts/setup-nodejs.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh
RUN --mount=type=bind,source=build-scripts/setup-claude-code.sh,target=/tmp/setup-claude-code.sh \
    --mount=type=bind,source=build-scripts/setup-pi.sh,target=/tmp/setup-pi.sh \
    sh -e /tmp/setup-claude-code.sh && sh -e /tmp/setup-pi.sh

# --- Editor and version control tools ---
RUN --mount=type=bind,source=build-scripts/setup-nvim.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh
RUN --mount=type=bind,source=build-scripts/setup-lazygit.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh
RUN --mount=type=bind,source=build-scripts/setup-ssh.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh

# --- Runtime and package managers ---
RUN --mount=type=bind,source=build-scripts/setup-uv.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh
RUN --mount=type=bind,source=build-scripts/setup-mise.sh,target=/tmp/setup.sh \
    sh -e /tmp/setup.sh

# --- Container startup ---
ENTRYPOINT ["/init"]
