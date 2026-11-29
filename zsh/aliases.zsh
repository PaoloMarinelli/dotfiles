# Better ls
alias ls='eza --icons auto'
alias ll='eza -lh --icons auto --git'
alias la='eza -lah --icons auto --git'
alias tree='eza --tree --icons auto'
alias df='df -h'

compdef eza=ls

# Better cat
alias cat='batcat --paging=never'

# =========================================================
# Night light
# =========================================================
alias night='gammastep -O 2500 &'
alias day='pkill gammastep'


# =========================================================
# Editor 
# =========================================================
alias vim='nvim'

# =========================================================
# Navigation 
# =========================================================
# lf setup per zsh
lf() { 
    local tmp dir
    tmp=$(mktemp)
    command lf -last-dir-path="$tmp" "$@"
    if [ -f "$tmp" ]; then
        dir=$(cat "$tmp")
        rm -f "$tmp"
        [ -d "$dir" ] && [ "$dir" != "$(pwd)" ] && cd "$dir"
    fi
}

# Funzione per tornare indietro di N cartelle
# up N: torna indientro di N passi
up() {
  local n=${1:-1} dest=""
  [[ $n == <-> ]] || { echo "uso: up [N]" >&2; return 1; }
  repeat $n dest+="../"
  cd "$dest"
}

# =========================================================
# Git
# =========================================================
alias glog='PAGER="less -F -X" git log --all --decorate --oneline --graph'
alias gc='git commit -m'
alias gs='git status'
alias gb='git branch'
alias gpush='git push'
alias gpull='git pull'
alias gcheckout='git checkout'

# =========================================================
# Docker
# =========================================================
alias dex='docker exec -it'

# `docker ps` mostra sempre anche i container fermi (-a). Un alias non puo' farlo
# (e' una parola sola), quindi si avvolge `docker` in una funzione; gli altri
# sottocomandi passano invariati. Per i soli container attivi: `command docker ps`.
docker() {
  if [[ $1 == ps ]]; then
    shift
    command docker ps -a "$@"
  else
    command docker "$@"
  fi
}
