#!/usr/bin/env bash
set -euo pipefail

# ── helpers ──────────────────────────────────────────────────────────────────
has() { command -v "$1" &>/dev/null; }
info() { echo "==> $*"; }

# ── system packages ───────────────────────────────────────────────────────────
info "Installing system packages"
sudo apt-get update -q
sudo apt-get install -y -q \
    build-essential curl wget git tmux \
    software-properties-common

# gh CLI
if ! has gh; then
    info "Installing gh"
    sudo mkdir -p -m 755 /etc/apt/keyrings
    wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt-get update -q && sudo apt-get install -y gh
fi

# helix editor (PPA)
if ! has hx; then
    info "Installing helix"
    sudo add-apt-repository -y ppa:maveonair/helix-editor
    sudo apt-get update -q && sudo apt-get install -y helix
fi

# ── rust ──────────────────────────────────────────────────────────────────────
if ! has cargo; then
    info "Installing Rust"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
# shellcheck source=/dev/null
source "${HOME}/.cargo/env"

# ── cargo tools ───────────────────────────────────────────────────────────────
for tool in starship zoxide; do
    if ! has "$tool"; then
        info "Installing $tool"
        cargo install "$tool"
    fi
done

# yazi (cargo)
if ! has yazi; then
    info "Installing yazi"
    cargo install --locked yazi-fm yazi-cli
fi

# ── go ────────────────────────────────────────────────────────────────────────
GO_VERSION="1.22.4"
if ! has go; then
    info "Installing Go ${GO_VERSION}"
    wget -q "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz" -O /tmp/go.tar.gz
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf /tmp/go.tar.gz
    rm /tmp/go.tar.gz
fi
export PATH="/usr/local/go/bin:${HOME}/go/bin:${PATH}"

# go tools
if ! has lazygit; then
    info "Installing lazygit"
    go install github.com/jesseduffield/lazygit@latest
fi

if ! has fzf; then
    info "Installing fzf"
    go install github.com/junegunn/fzf@latest
fi

# ── node / npm ────────────────────────────────────────────────────────────────
if ! has node; then
    info "Installing Node.js via NodeSource"
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi

mkdir -p "${HOME}/.npm-global"
npm config set prefix "${HOME}/.npm-global"

if ! has claude; then
    info "Installing Claude Code"
    npm install -g @anthropic-ai/claude-code
fi

info "All done. Restart your shell or run: source ~/.bashrc"
