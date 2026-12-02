# =========================================================
# Plugins
# =========================================================

ZPLUGINDIR="${ZDOTDIR:-$HOME/.config/zsh}/plugins"

# The plugins are copied in this repo (plugins/<name>/): just source them.
_zplugin_load() {
  local plugin_file="${ZPLUGINDIR}/${1}/${1}.plugin.zsh"
  if [[ -f "$plugin_file" ]]; then
    source "$plugin_file"
  else
    echo "plugin not found: ${plugin_file}" >&2
    return 1
  fi
}

# Suggest from history first, then fall back to tab completion (e.g. folders you've
# never cd'd into). Must be set before the plugin loads.
# ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# After TAB completion the cursor sits after the added space: don't suggest anything until you type again
# ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(expand-or-complete fzf-completion complete-word)
# _zplugin_load zsh-autosuggestions
_zplugin_load zsh-vi-mode
_zplugin_load fast-syntax-highlighting
