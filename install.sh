#!/usr/bin/env bash
# install.sh — collega i file di questo repo nelle posizioni in cui i programmi li cercano
# e controlla che i programmi necessari siano installati.
#
# Uso:
#   ./install.sh               crea i collegamenti (l'esistente va in <nome>.bak)
#                              e attiva in GNOME il touchpad spento mentre si scrive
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
    -h|--help)  sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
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
  "lf|lf|0|"
  "tmux|tmux|0|"
  "xclip|xclip|0|clipboard di tmux e nvim su X11"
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
    say "  manca    un Nerd Font (VictorMono Nerd Font) -- https://www.nerdfonts.com"
  fi
  return $rc
}

# --- ZDOTDIR ---------------------------------------------------------------------------------
# zsh cerca la sua configurazione in $ZDOTDIR (default: la home). Il pacchetto zsh NON la imposta
# su ~/.config/zsh: serve un ~/.zshenv che la imposti e legga poi $ZDOTDIR/.zshenv (zsh legge
# .zshenv una volta sola, dalla home, quindi senza il source quel file verrebbe saltato).
zdotdir_ok() {
  command -v zsh >/dev/null 2>&1 || return 0   # lo segnala gia' il controllo dei programmi
  [ "$(env -i HOME="$HOME" PATH="$PATH" zsh -c 'print -r -- $ZDOTDIR' 2>/dev/null)" = "$HOME/.config/zsh" ]
}

ensure_zdotdir() {
  say "== ZDOTDIR"
  if zdotdir_ok; then say "  ok       zsh trova $HOME/.config/zsh"; return 0; fi
  if [ "$CHECK_ONLY" -eq 1 ]; then say "  DA FARE  ZDOTDIR non impostata: serve $HOME/.zshenv (vedi README)"; return 1; fi
  if [ -s "$HOME/.zshenv" ]; then
    say "  !! $HOME/.zshenv esiste gia': aggiungi a mano queste due righe:"
    say '       export ZDOTDIR="$HOME/.config/zsh"'
    say '       [[ -f $ZDOTDIR/.zshenv ]] && source $ZDOTDIR/.zshenv'
    return 1
  fi
  say "  scrive   $HOME/.zshenv"
  if [ "$DRY" -eq 1 ]; then say "   [dry-run] scrittura di $HOME/.zshenv"; return 0; fi
  printf '%s\n' '# ZDOTDIR: la config di zsh sta in ~/.config/zsh (repo dotfiles)' \
    'export ZDOTDIR="$HOME/.config/zsh"' \
    '[[ -f $ZDOTDIR/.zshenv ]] && source $ZDOTDIR/.zshenv' > "$HOME/.zshenv"
}

# Touchpad off while typing on the laptop's keyboard (external keyboards are not paired by libinput)
gnome_settings() {
  command -v gsettings >/dev/null 2>&1 || return 0   # non e' GNOME: niente da fare
  local key="org.gnome.desktop.peripherals.touchpad disable-while-typing"
  say "== GNOME"
  # shellcheck disable=SC2086  # $key sono due parole: schema e chiave
  if [ "$(gsettings get $key 2>/dev/null)" = "true" ]; then say "  ok       touchpad disattivato mentre si scrive"; return 0; fi
  if [ "$CHECK_ONLY" -eq 1 ]; then say "  DA FARE  touchpad attivo mentre si scrive"; return 1; fi
  say "  imposta  touchpad disattivato mentre si scrive"
  # shellcheck disable=SC2086
  run gsettings set $key true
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
do_links || status=1
ensure_zdotdir || status=1
gnome_settings || status=1
check_programs || status=1
[ "$DRY" -eq 1 ] && say "(dry-run: non e' stato modificato niente)"
exit $status
