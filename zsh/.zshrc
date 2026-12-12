# =============================================================================
# TERMINAL
# =============================================================================
# `docker exec -t` sets TERM=xterm (8 colours): the grey autosuggestions would show up white
[[ $TERM == xterm && -f /.dockerenv ]] && export TERM=xterm-256color
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# HISTORY
# =============================================================================
HISTSIZE=100000
SAVEHIST=100000
# In a container the home is shared with the host: keep a separate history file there
if [[ -f /.dockerenv ]]; then
  HISTFILE="$HOME/.zsh_history_docker"
else
  HISTFILE="$HOME/.zsh_history"
fi

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS 
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_VERIFY
setopt HIST_REDUCE_BLANKS
setopt EXTENDED_HISTORY
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# SHELL BEHAVIOUR 
# =============================================================================
setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT

# GPG pinentry needs the current tty 
export GPG_TTY=$TTY
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# COMPLETION
# =============================================================================
# Use modern completion system
autoload -Uz compinit
[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

# Include dotfiles in completion withou having to type the leading "."
_comp_options+=(globdots
)
# Bash-like TAB (like readline's show-all-if-ambiguous): the first TAB inserts the common
# part and lists the matches; more TABs don't cycle through them or open a menu, you type
# more letters and TAB again instead. So Enter always runs the line, never just confirms a match.
unsetopt AUTO_MENU       # more TABs don't write the matches into the line one after another
unsetopt LIST_AMBIGUOUS  # list the matches already on the first TAB

# Make completion case-insensitive
# Example: "doc" can complete to "Documents"
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'  # lowercase input matches upper and lower

# Colour completion lists like ls (falls back to zsh's default colours when LS_COLORS is unset)
zstyle ':completion:*' list-colors "${(@s.:.)LS_COLORS}"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# FUZZY FINDER SETUP 
# =============================================================================
if [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]]; then
  source /usr/share/doc/fzf/examples/key-bindings.zsh
  source /usr/share/doc/fzf/examples/completion.zsh
fi
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# CONFIG FILES SOURCED
# =============================================================================
# fzf configuration (optional: not in the containers)
(( $+commands[fzf] )) && source "$ZDOTDIR/fzf.zsh"

# zoxide configuration
(( $+commands[zoxide] )) && source "$ZDOTDIR/zoxide.zsh"

# Aliases
source "$ZDOTDIR/aliases.zsh"

# Custom keybindings
source "$ZDOTDIR/bindings.zsh"

# Plugins and plugin manager
source "$ZDOTDIR/plugins.zsh"

# Prompt/theme
source "$ZDOTDIR/prompt.zsh"
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# ROS
# =============================================================================
# Distro from ROS_DISTRO if already set (containers), otherwise the newest one in /opt/ros.
# Nothing happens when ROS is not installed.
_ros_distro=${ROS_DISTRO:-${$(print -rl -- /opt/ros/*(N/On:t))[1]}}
if [[ -n $_ros_distro && -f /opt/ros/$_ros_distro/setup.zsh ]]; then
  # The ROS argcomplete scripts call compinit again (without our cache): it rebuilds the
  # dump on every start. compinit has already run above, so make it a no-op meanwhile.
  compinit() { : }
  source /opt/ros/$_ros_distro/setup.zsh
  # catkin workspace of the containers: without it ROS does not see its packages
  [[ -f ~/catkin_ws/devel/setup.zsh ]] && source ~/catkin_ws/devel/setup.zsh
  unfunction compinit
fi
unset _ros_distro
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# =============================================================================
# LOCAL SETTINGS
# =============================================================================
# Only for this machine or container, not in the repo
[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
