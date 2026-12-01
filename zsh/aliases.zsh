# Better ls
# (aliases only when the program exists: in containers without it the plain command stays)
if (( $+commands[eza] )); then
  alias ls='eza --icons auto'
  alias ll='eza -lh --icons auto --git'
  alias la='eza -lah --icons auto --git'
  alias tree='eza --tree --icons auto'
  compdef eza=ls
else
  alias ll='ls -lh'
  alias la='ls -lAh'
fi
alias df='df -h'

# Better cat
# Careful: aliases also apply to scripts sourced from the shell (e.g. ROS setup.zsh uses `cat`)
(( $+commands[batcat] )) && alias cat='batcat --paging=never'

# =========================================================
# Night light
# =========================================================
# gammastep -O is one-shot (sets the colour and exits): nothing to kill, `-x` resets it.
# night resets first so repeated runs don't stack.
# On X11 force the randr method: auto-detection tries wayland first and prints errors.
_gamma() {
  local m=(); [[ $XDG_SESSION_TYPE == x11 ]] && m=(-m randr)
  gammastep $m "$@"
}
night() { _gamma -x && _gamma -O ${1:-2500}; }
day()   { _gamma -x; }

# Light terminal for outdoor use: same colours as the Terminator profile "chiaro", applied to
# the current terminal with the OSC escapes (10 = foreground, 11 = background).
# `indoor` goes back to the profile colours (OSC 110/111).
outdoor() { printf '\e]11;#ffffff\a\e]10;#000000\a'; }
indoor()  { printf '\e]111\a\e]110\a'; }


# =========================================================
# Editor 
# =========================================================
(( $+commands[nvim] )) && alias vim='nvim'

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
alias lzg='lazygit'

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
