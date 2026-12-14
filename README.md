# Dev Image

A flexible Docker development container image that provides a consistent development environment with pre-installed tools and configurations.

## Building

The development image uses Debian 13 as its base. To build it locally:

```bash
make build
```

This produces `ghcr.io/mklbravo/devimage:dev` locally. Builds reuse cached layers by default; pass `NO_CACHE=1` to rebuild without them.

### Published Images

- Pull requests build `linux/amd64` without publishing an image.
- Builds from `main` publish `ghcr.io/mklbravo/devimage:edge` for `linux/amd64` and `linux/arm64`.
- Pushing a Git tag such as `0.2.0` publishes both architectures under `ghcr.io/mklbravo/devimage:0.2.0` and updates `ghcr.io/mklbravo/devimage:latest` to the same image. A GitHub Release is created if the image push succeeds. The Git tag must be a valid Docker tag; `edge` and `latest` are reserved.

CI reuses the Buildx cache saved by `main`. The weekly build pulls a fresh base image and rebuilds without the cache before refreshing it.

### What Gets Installed

All images include:

- **Shell**: Zsh with Oh My Zsh, Starship prompt, Tmux, Fuzzy Finder
- **Editor**: Neovim with Lazy plugin manager and Mason language servers
- **Git Tools**: Git, GitHub CLI, Lazygit
- **Development**: Build essentials, Ripgrep, Tree-sitter, Python utilities
- **Coding Agents**: Claude Code, Pi
- **Package Managers**: uv (Python), language-specific package managers
- **MCP Servers**: Context7, Git, GitHub Copilot integration

### Environment Variables

You can customize the Neovim language servers installed by setting the `NVIM_LANGUAGES` environment variable:

```bash
docker run -e NVIM_LANGUAGES="python,rust,go" ghcr.io/mklbravo/devimage:edge
```

Multiple languages should be comma-separated without spaces.

### SSH Agent

DevImages use the SSH agent of the host, so your private keys never leave your machine
and you don't need to configure SSH keys inside the container.

Make sure your keys are loaded in the host agent (`ssh-add -l`), mount the agent socket
into the container and point `SSH_AUTH_SOCK` to the mounted path:

**macOS (Docker Desktop)**

```yaml
services:
  dev:
    image: devimage
    environment:
      SSH_AUTH_SOCK: /run/ssh-agent.sock
    volumes:
      - /run/host-services/ssh-auth.sock:/run/ssh-agent.sock
```

**Linux**

```yaml
services:
  dev:
    image: devimage
    environment:
      SSH_AUTH_SOCK: /run/ssh-agent.sock
    volumes:
      - ${SSH_AUTH_SOCK}:/run/ssh-agent.sock
```

With `docker run`, use the same mount and variable, e.g.:

```bash
docker run \
  -v /run/host-services/ssh-auth.sock:/run/ssh-agent.sock \
  -e SSH_AUTH_SOCK=/run/ssh-agent.sock \
  ghcr.io/mklbravo/devimage:edge
```
