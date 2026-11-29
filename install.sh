#!/usr/bin/env bash
# install.sh — collega i file di questo repo nelle posizioni in cui i programmi li cercano
# e controlla che i programmi necessari siano installati.
#
# Uso:
#   ./install.sh               crea i collegamenti (l'esistente va in <nome>.bak)
#   ./install.sh --dry-run     mostra cosa farebbe, senza toccare niente
#   ./install.sh --check       solo controlli: collegamenti e programmi mancanti
#   ./install.sh --packages    installa con apt i programmi mancanti (serve sudo), poi collega
#
# Non scarica ed esegue niente da internet: starship e lazygit vanno installati a mano
# (vedi i suggerimenti stampati dal controllo).

set -u

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

DRY=0; CHECK_ONLY=0; PACKAGES=0
for arg in "$@"; do
  case "$arg" in
    --dry-run)  DRY=1 ;;
    --check)    CHECK_ONLY=1 ;;
    --packages) PACKAGES=1 ;;
    -h|--help)  sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "opzione sconosciuta: $arg (usa --help)" >&2; exit 2 ;;
  esac
done

# --- cosa va dove: "sorgente nel repo|destinazione" ------------------------------------------
LINKS=(
  "zsh|$HOME/.config/zsh"
  "nvim|$HOME/.config/nvim"
  "lf|$HOME/.config/lf"
  "tmux|$HOME/.config/tmux"
  "lazygit|$HOME/.config/lazygit"
  "terminator|$HOME/.config/terminator"
  "vim/vimrc|$HOME/.vimrc"
)

# --- programmi: "comando (alternative con :)|pacchetto apt|obbligatorio(1/0)|suggerimento" ----
PROGRAMS=(
  "zsh|zsh|1|"
  "git|git|1|"
  "fzf|fzf|0|"
  "eza|eza|0|"
  "batcat:bat|bat|0|il comando si chiama batcat su Ubuntu"
  "fdfind:fd|fd-find|0|il comando si chiama fdfind su Ubuntu"
  "nvim|neovim|0|"
  "vim|vim|0|"
  "lf|lf|0|"
  "tmux|tmux|0|"
  "xclip|xclip|0|clipboard di tmux su X11"
  "terminator|terminator|0|"
  "gammastep|gammastep|0|alias night/day"
  "starship||0|non e' in apt: https://starship.rs (binario in /usr/local/bin)"
  "lazygit||0|non e' in apt: https://github.com/jesseduffield/lazygit/releases"
)

say()  { printf '%s\n' "$*"; }
run()  { if [ "$DRY" -eq 1 ]; then say "   [dry-run] $*"; else "$@"; fi; }
has()  { local c; for c in ${1//:/ }; do command -v "$c" >/dev/null 2>&1 && return 0; done; return 1; }

# --- collegamenti ----------------------------------------------------------------------------
link_one() {
  local src="$REPO/$1" dst="$2"
  if [ ! -e "$src" ]; then say "  !! manca nel repo: $1"; return 1; fi
  if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
    say "  ok       $dst"; return 0
  fi
  if [ "$CHECK_ONLY" -eq 1 ]; then say "  DA FARE  $dst -> $src"; return 1; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local bak="$dst.bak"; [ -e "$bak" ] || [ -L "$bak" ] && bak="$dst.bak.$(date +%s)"
    say "  backup   $dst -> $bak"; run mv "$dst" "$bak" || return 1
  fi
  run mkdir -p "$(dirname "$dst")" || return 1
  say "  link     $dst -> $src"; run ln -s "$src" "$dst"
}

do_links() {
  say "== collegamenti (repo: $REPO)"
  local entry rc=0
  for entry in "${LINKS[@]}"; do link_one "${entry%%|*}" "${entry#*|}" || rc=1; done
  return $rc
}

# --- programmi -------------------------------------------------------------------------------
MISSING_APT=()
check_programs() {
  say "== programmi"
  local entry cmds pkg req hint rc=0
  MISSING_APT=()
  for entry in "${PROGRAMS[@]}"; do
    IFS='|' read -r cmds pkg req hint <<<"$entry"
    if has "$cmds"; then
      say "  ok       ${cmds//:/ o }"
    else
      [ "$req" = 1 ] && { say "  MANCA    ${cmds//:/ o } (obbligatorio)"; rc=1; } \
                     || say "  manca    ${cmds//:/ o }${hint:+  -- $hint}"
      [ -n "$pkg" ] && MISSING_APT+=("$pkg")
    fi
  done
  # Nerd Font (icone di starship/eza/lf)
  if command -v fc-list >/dev/null 2>&1 && ! fc-list | grep -qi "Nerd Font"; then
    say "  manca    un Nerd Font (Iosevka Nerd Font) -- https://www.nerdfonts.com"
  fi
  # zsh trova ~/.config/zsh solo grazie a /etc/zsh/zshenv (Debian/Ubuntu)
  if ! grep -qs 'ZDOTDIR' /etc/zsh/zshenv; then
    say "  nota     /etc/zsh/zshenv non imposta ZDOTDIR: crea ~/.zshenv con"
    say "           export ZDOTDIR=\"\$HOME/.config/zsh\""
  fi
  return $rc
}

install_packages() {
  [ "${#MISSING_APT[@]}" -eq 0 ] && { say "== apt: niente da installare"; return 0; }
  command -v apt-get >/dev/null 2>&1 || { say "== apt non disponibile: installa a mano ${MISSING_APT[*]}"; return 1; }
  say "== apt: ${MISSING_APT[*]}"
  run sudo apt-get install -y "${MISSING_APT[@]}"
}

# --- main ------------------------------------------------------------------------------------
status=0
if [ "$PACKAGES" -eq 1 ]; then
  check_programs >/dev/null; install_packages || status=1
fi
if [ "$CHECK_ONLY" -eq 1 ]; then
  do_links || status=1
  check_programs || status=1
else
  do_links || status=1
  check_programs || status=1
fi
[ "$DRY" -eq 1 ] && say "(dry-run: non e' stato modificato niente)"
exit $status
