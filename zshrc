# --- EDYTOR DOMYŚLNY (HELIX) ---
if command -v hx >/dev/null 2>&1; then
  export EDITOR='hx'
  export VISUAL='hx'
fi

# --- HISTORIA ---
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS SHARE_HISTORY INC_APPEND_HISTORY

# --- NAWIGACJA I UZUPEŁNIANIE TAB ---
setopt AUTO_CD
autoload -Uz compinit && compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# --- ANTIDOTE (MENEDŻER WTYCZEK) ---
source ${ZDOTDIR:-~}/.antidote/antidote.zsh
antidote load

# Zoxide (inteligentne cd -> komenda z)
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Skróty FZF (Ctrl+R historia, Ctrl+T pliki, Alt+C katalogi)
[[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# Strzałki góra/dół do wyszukiwania wpisanej frazy w historii
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

# --- KOLORY, EZA (LS) I BAT (CAT) ---
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons --group-directories-first --color=auto'
  alias ll='eza -lah --icons --group-directories-first --git --time-style=long-iso'
  alias lt='eza --tree --level=2 --icons --group-directories-first'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah --color=auto'
fi

if command -v batcat >/dev/null 2>&1; then
  alias cat='batcat --paging=never'
  alias catp='batcat'
fi

command -v duf >/dev/null 2>&1 && alias df='duf' || alias df='df -h'
alias free='free -m'
alias grep='grep --color=auto'

# --- BEZPIECZNIKI ---
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# --- WŁASNE ALIASY (APT + SYSTEMD + TMUX) ---
alias agu='sudo apt update'
alias agug='sudo apt update && sudo apt upgrade -y'
alias agi='sudo apt install'
alias sc='sudo systemctl'
alias scs='sudo systemctl status'
alias scr='sudo systemctl restart'
alias ta='tmux attach || tmux new -s main'

# --- DOCKER / COMPOSE ---
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dpsa='docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias dcup='docker compose up -d'
alias dcdown='docker compose down'
alias dcrestart='docker compose restart'

dlog() {
  local cid
  cid=$(docker ps -a --format "{{.Names}}\t{{.Status}}\t{{.Image}}" \
    | fzf --height=80% --layout=reverse --border \
          --prompt="Kontener > " \
          --preview="docker logs --tail 30 {1}" \
          --preview-window=right:60%:wrap \
    | awk '{print $1}')

  if [[ -n "$cid" ]]; then
    echo ">>> Logi kontenera: $cid (Ctrl+C aby wyjść)"
    docker logs -f --tail 50 "$cid"
  fi
}

# --- SIEĆ I PORTY ---
alias ipa='ip -c -br a'
alias ipr='ip -c r'
alias ports='sudo ss -tulpn'

# --- INTERAKTYWNE LOGI SYSTEMD (FZF + JOURNALCTL) ---
jlog() {
  local unit
  unit=$(systemctl list-units --type=service --all --no-legend --no-pager \
    | awk '{print $1}' \
    | fzf --height=80% --layout=reverse --border \
          --prompt="Usługa > " \
          --preview="systemctl status {} --no-pager -l -n 15" \
          --preview-window=right:60%:wrap)

  if [[ -n "$unit" ]]; then
    echo ">>> Podgląd logów: $unit (Ctrl+C aby wyjść)"
    sudo journalctl -u "$unit" -f -n 50
  fi
}

jloga() {
  local unit
  unit=$(systemctl list-units --all --no-legend --no-pager \
    | awk '{print $1}' \
    | fzf --height=80% --layout=reverse --border \
          --prompt="Jednostka > " \
          --preview="journalctl -u {} -n 25 --no-pager" \
          --preview-window=right:60%:wrap)

  if [[ -n "$unit" ]]; then
    sudo journalctl -u "$unit" -f -n 50
  fi
}

# --- PROMPT (SSH + ROOT + GIT) ---
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:git:*' formats ' (%b)'
setopt PROMPT_SUBST

if [[ $EUID -eq 0 ]]; then
  USER_COLOR="%F{red}"
  PROMPT_CHAR="#"
else
  USER_COLOR="%F{cyan}"
  PROMPT_CHAR=">"
fi

if [[ -n "$SSH_CONNECTION" ]]; then
  HOST_PART="%F{yellow}[SSH:%m]%f"
else
  HOST_PART="%F{cyan}%m%f"
fi

PROMPT="${USER_COLOR}%n%f@${HOST_PART} %F{blue}%~%f%F{magenta}\${vcs_info_msg_0_}%f
%(?.%F{green}${PROMPT_CHAR}%f.%F{red}${PROMPT_CHAR}%f) "
