# ~/.config/zsh/.zshenv

# ========================================================= 
# XDG 
# ========================================================= 
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ========================================================= 
# PATH 
# ========================================================= 
# keep path entries unique
typeset -U path PATH

export PATH="$HOME/.local/bin:$PATH"
# Add custom bin folder to path
export PATH="/usr/bin/custom:$PATH"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ========================================================= 
# EDITORS (after PATH: it looks for nvim)
# ========================================================= 
# vim where there is no nvim build (32-bit ARM containers)
if (( $+commands[nvim] )); then export EDITOR="nvim"; else export EDITOR="vim"; fi
export VISUAL="$EDITOR"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# ========================================================= 
# Cool MAN formatting
# ========================================================= 
if command -v batcat >/dev/null 2>&1; then
  export MANPAGER="sh -c 'col -bx | batcat -l man -p'"
  export MANROFFOPT="-c"
fi
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =========================================================
# RCLONE
# =========================================================
# Disable certificate checking for rclone to avoid issues with nextcloud
export RCLONE_NO_CHECK_CERTIFICATE=true
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =========================================================
# COMPLETION
# =========================================================
# Ubuntu's /etc/zsh/zshrc runs its own compinit (without a cache): .zshrc already does it
skip_global_compinit=1
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =========================================================
# STARSHIP DIR
# ========================================================= 
export STARSHIP_CONFIG="$ZDOTDIR/starship.toml"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =========================================================
# ALIASES IN NVIM :!cmd
# =========================================================
# nvim runs :!cmd with a non-interactive `zsh -c`, which skips .zshrc.
# init.vim sets NVIM_SHELL_ALIASES; unset right away so scripts started from there don't inherit it.
if [[ -n $NVIM_SHELL_ALIASES && ! -o interactive ]]; then
  unset NVIM_SHELL_ALIASES
  source "$ZDOTDIR/aliases.zsh"
fi
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
