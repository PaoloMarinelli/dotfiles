# =========================================================
# Navigation 
# =========================================================
# lf setup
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

# Better ls
if (( $+commands[eza] )); then
  alias ll='eza --long --all --git --icons=always --group-directories-first'
  alias dir='eza --icons --only-dirs'
  alias ls='eza --icons --group-directories-first'
  alias la='eza --all --icons=always --group-directories-first'
  alias tree='eza --tree --icons auto'
  (( $+functions[compdef] )) && compdef eza=ls
else
  alias ll='ls -lh'
  alias la='ls -lAh'
fi
alias df='df -h'

# Better cat
(( $+commands[batcat] )) && alias cat='batcat --paging=never'

# Better cd with zoxide
(( $+functions[__zoxide_z] )) && alias cd='z'

# =========================================================
# Night light
# =========================================================
_gamma() {
  local m=(); [[ $XDG_SESSION_TYPE == x11 ]] && m=(-m randr)
  gammastep $m "$@"
}
night() { _gamma -x && _gamma -O ${1:-2500}; }
day()   { _gamma -x; }

# =========================================================
# Themes for outdoor and indoor use
# =========================================================
# Light terminal for outdoor use
_theme() { 
  remotinator switch_profile_all -p $1 &>/dev/null
  local s
  for s in $XDG_RUNTIME_DIR/nvim.*.0(N=); do
    nvim --server $s --remote-expr 'v:lua.Theme()' &>/dev/null
  done
}
outdoor() { touch ~/.local/state/outdoor; _theme chiaro &! }
indoor()  { rm -f ~/.local/state/outdoor; _theme default &! }

# A new terminal reads current profile
[[ -e ~/.local/state/outdoor && -n $TERMINATOR_UUID && -z $TMUX ]] &&
  remotinator switch_profile -p chiaro &>/dev/null &!
# =========================================================
# Editor 
# =========================================================
(( $+commands[nvim] )) && alias n='nvim'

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
alias lg='lazygit'

# =========================================================
# Docker
# =========================================================
alias dex='docker exec -it'

# `docker ps` mostra sempre anche i container fermi (-a)
docker() {
  if [[ $1 == ps ]]; then
    shift
    command docker ps -a "$@"
  else
    command docker "$@"
  fi
}

# =========================================================
# Claude
# =========================================================
alias c="claude"
alias ccon="claude --continue"
alias cres="claude --resume"
