#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ">>> [1/5] Instalacja pakietów (zsh, git, fzf, eza, zoxide, bat, btop, duf, tmux, helix)..."
sudo apt-get update
sudo apt-get install -y zsh git fzf eza zoxide bat btop duf tmux
if apt-cache show helix >/dev/null 2>&1; then
  # Debian trixie / Ubuntu >= 24.04 — helix jest w oficjalnych repozytoriach
  sudo apt-get install -y helix
elif command -v add-apt-repository >/dev/null 2>&1; then
  # Starszy Ubuntu — PPA (nie działa na Debianie)
  sudo add-apt-repository -y ppa:maveonair/helix-editor
  sudo apt-get update
  sudo apt-get install -y helix
else
  # Fallback — oficjalny tarball z GitHuba do /usr/local
  HX_VER="$(curl -fsSL https://api.github.com/repos/helix-editor/helix/releases/latest | grep -oP '"tag_name":\s*"\K[^"]+')"
  curl -fsSL "https://github.com/helix-editor/helix/releases/download/${HX_VER}/helix-${HX_VER}-x86_64-linux.tar.xz" \
    | sudo tar -xJ -C /usr/local/lib
  sudo ln -sf /usr/local/lib/helix-*/hx /usr/local/bin/hx
fi

echo ">>> [2/5] Instalacja Antidote..."
if [[ ! -d "${HOME}/.antidote" ]]; then
  git clone --depth=1 https://github.com/mattmc3/antidote.git "${HOME}/.antidote"
else
  git -C "${HOME}/.antidote" pull
fi

echo ">>> [3/5] Tworzenie kopii zapasowych i dowiązań symbolicznych..."
[[ -f "${HOME}/.zshrc" && ! -L "${HOME}/.zshrc" ]] && mv "${HOME}/.zshrc" "${HOME}/.zshrc.bak"
[[ -f "${HOME}/.zsh_plugins.txt" && ! -L "${HOME}/.zsh_plugins.txt" ]] && mv "${HOME}/.zsh_plugins.txt" "${HOME}/.zsh_plugins.txt.bak"

ln -sf "${REPO_DIR}/zshrc" "${HOME}/.zshrc"
ln -sf "${REPO_DIR}/zsh_plugins.txt" "${HOME}/.zsh_plugins.txt"

mkdir -p "${HOME}/.config/helix"
[[ -f "${HOME}/.config/helix/config.toml" && ! -L "${HOME}/.config/helix/config.toml" ]] && mv "${HOME}/.config/helix/config.toml" "${HOME}/.config/helix/config.toml.bak"
ln -sf "${REPO_DIR}/helix/config.toml" "${HOME}/.config/helix/config.toml"

echo ">>> [4/5] Wstępne pobranie i kompilacja wtyczek Antidote..."
rm -f "${HOME}/.zsh_plugins.zsh"
zsh -c 'source "${HOME}/.antidote/antidote.zsh" && antidote bundle < "${HOME}/.zsh_plugins.txt" > "${HOME}/.zsh_plugins.zsh"'

echo ">>> [5/5] Ustawienie Zsh jako domyślnej powłoki..."
ZSH_PATH="$(command -v zsh)"
if [[ "$SHELL" != "$ZSH_PATH" ]]; then
  sudo chsh -s "$ZSH_PATH" "$USER"
fi

echo ">>> Gotowe! Uruchamiam nową powłokę Zsh..."
exec zsh
