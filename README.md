# dotfiles

Configurazione personale di shell e strumenti da terminale (zsh, nvim, tmux, lf, lazygit,
terminator).

## Contenuto 

```
dotfiles/
├── zsh/                 -> ~/.config/zsh
│   ├── .zshenv            variabili d'ambiente (XDG, EDITOR, PATH, STARSHIP_CONFIG, ...)
│   ├── .zshrc             history, completamento, fzf di sistema, carica gli altri file
│   ├── aliases.zsh        alias e funzioni 
│   ├── bindings.zsh       tasti
│   ├── fzf.zsh            opzioni di fzf, Ctrl+F
│   ├── plugins.zsh        carica i plugin da plugins/
│   ├── prompt.zsh         inizializza starship
│   ├── starship.toml      aspetto del prompt
│   └── plugins/           pluginis
├── nvim/init.vim        -> ~/.config/nvim/init.vim   (carica ~/.vimrc)
├── vim/vimrc            -> ~/.vimrc
├── lf/lfrc              -> ~/.config/lf/lfrc
├── tmux/tmux.conf       -> ~/.config/tmux/tmux.conf
├── lazygit/config.yml   -> ~/.config/lazygit/config.yml
└── terminator/config    -> ~/.config/terminator/config
```

Ordine di caricamento di zsh:
1. `~/.zshenv` (imposta `ZDOTDIR` e legge `$ZDOTDIR/.zshenv`) → `$ZDOTDIR/.zshrc`
2. `fzf.zsh`, `aliases.zsh`, `bindings.zsh`, `plugins.zsh`, `prompt.zsh`.

## Installazione

Su una macchina nuova:

```zsh
git clone <url-del-repo> ~/dotfiles
cd ~/dotfiles
./install.sh --check      # cosa manca, senza toccare niente
./install.sh --packages   # (facoltativo) installa con apt i programmi mancanti, serve sudo
./install.sh              # crea i collegamenti
```

Poi apri una nuova shell.

| Opzione | Effetto |
|---|---|
| (nessuna) | crea i collegamenti; ciò che esiste già viene spostato in `<nome>.bak` (o `.bak.<ora>` se c'è già) |
| `--dry-run` | mostra cosa farebbe, senza modificare niente |
| `--check` | solo controlli: collegamenti e programmi mancanti (esce con errore se manca zsh o git, o un collegamento) |
| `--packages` | installa con `apt-get` i programmi mancanti che hanno un pacchetto |

Lo script è idempotente: rilanciarlo non cambia niente se è già tutto a posto. Non scarica né
esegue niente da internet: `starship` e `lazygit` vanno installati a mano (lo script lo segnala).
Le voci da collegare e i programmi controllati sono due elenchi in cima a `install.sh`.

**Come zsh trova `~/.config/zsh`:** zsh cerca i suoi file in `$ZDOTDIR` (di default la home) e
nessuna distribuzione la imposta su `~/.config/zsh`: il file `/etc/zsh/zshenv` del pacchetto
Debian/Ubuntu non contiene `ZDOTDIR`. Per questo `install.sh` crea (se non esiste) un `~/.zshenv`
di tre righe:

```zsh
export ZDOTDIR="$HOME/.config/zsh"
[[ -f $ZDOTDIR/.zshenv ]] && source $ZDOTDIR/.zshenv
```

La seconda riga serve: zsh legge `.zshenv` una sola volta, dalla home, e senza il `source` il
`.zshenv` di questo repo (XDG, `EDITOR`, `PATH`, `STARSHIP_CONFIG`) verrebbe saltato. Se
`~/.zshenv` esiste già, lo script non lo tocca e stampa le due righe da aggiungere.
(Sul PC dell'autore `ZDOTDIR` è impostata invece a mano in `/etc/zsh/zshenv`; funziona, ma non è
portabile e `dpkg` lo segnala come file modificato.)

## Programmi richiesti

| Programma | A cosa serve | Pacchetto (Ubuntu 24.04) |
|---|---|---|
| `zsh` | shell | `zsh` |
| `starship` | prompt | binario da GitHub (non in apt) |
| `fzf` | ricerca interattiva (`Ctrl+R`, `Ctrl+T`, `Ctrl+F`) | `fzf` |
| `eza` | `ls`, `ll`, `la`, `tree` | `eza` |
| `bat` | `cat` con colori e anteprima fzf | `bat` (il comando è `batcat`) |
| `fd` | elenco file di fzf | `fd-find` (il comando è `fdfind`) |
| `nvim` / `vim` | editor | `neovim`, `vim` |
| `lf` | file manager | `lf` |
| `tmux`, `lazygit`, `terminator` | | `tmux`, binario/`lazygit`, `terminator` |
| `xclip` | clipboard di tmux su X11 | `xclip` |
| `gammastep` | alias `night` / `day` | `gammastep` |
| Iosevka Nerd Font | icone di starship, eza e lf | da nerdfonts.com, cartella `~/.local/share/fonts` |

Note:
- `fzf.zsh` e `aliases.zsh` usano i nomi di Ubuntu `fdfind` e `batcat`. Con i binari scaricati da
  GitHub si chiamano `fd` e `bat`: cambiare i nomi nei due file o creare dei collegamenti.
- Terminator usa `Iosevka Nerd Font Ultra-Bold 12` (la variante senza `Mono`, con le icone più
  grandi).

## Plugin zsh

Sono copiati nel repo (senza `.git`, test e documentazione), caricati da `plugins.zsh` con
`_zplugin_load <nome>`. Non c'è aggiornamento automatico.

| Plugin | Commit copiato | Cosa fa |
|---|---|---|
| `zsh-autosuggestions` | `85919cd` (2025-06-24) | suggerimento grigio dalla history, poi dal completamento |
| `zsh-vi-mode` | `91cafe4` (2026-07-19) | modalità vi nella riga di comando (cursore, surround, `vv`) |
| `fast-syntax-highlighting` | `4672ad5` (2026-08-31) | colori mentre scrivi |

Per aggiornarne uno: clonarlo altrove, copiare i file necessari al posto della cartella in
`zsh/plugins/` e aggiornare la tabella qui sopra.

## Tasti principali

| Tasto | Azione |
|---|---|
| `Ctrl+R` | cerca nella history con fzf (ricerca esatta, solo in modalità inserimento) |
| `Ctrl+T` | sceglie un file (anche nascosti) e ne inserisce il percorso |
| `Ctrl+F` | come `Ctrl+T`, senza file nascosti |
| `↑` / `↓` | history per inizio comando (prefisso) |
| `Ctrl+←` / `Ctrl+→` | una parola indietro / avanti (con un suggerimento, accetta una parola) |
| `→` / `End` | accetta il suggerimento grigio |
| `Ctrl+\` | spegne e riaccende i suggerimenti |
| `Esc` | modalità normale (cursore a blocco); `i`, `a`, `A`, ... per tornare a scrivere |
| `vv` (in modalità normale) | apre la riga di comando in `$EDITOR` |
| `ys`, `cs`, `ds` / `S` | surround, in `zsh-vi-mode` (`S"` su una selezione visuale) |

Prefisso di tmux: `Ctrl+a`.

## Alias e funzioni

| Nome | Fa |
|---|---|
| `ls`, `ll`, `la`, `tree` | `eza` con icone (`ll` e `la` anche con stato git) |
| `cat` | `batcat --paging=never` |
| `vim` | `nvim` |
| `up [N]` | sale di N cartelle |
| `lf` | `lf`, poi si sposta nella cartella in cui sei uscito |
| `glog`, `gc`, `gs`, `gb`, `gpush`, `gpull`, `gcheckout` | scorciatoie git |
| `docker ps` | sempre con `-a` (per i soli attivi: `command docker ps`) |
| `dex <container> <cmd>` | `docker exec -it` |
| `night` / `day` | filtro luce blu con `gammastep` |

## Cosa non va in questo repo

Mai committare: chiavi (`~/.ssh`, `~/.gnupg`), `~/.docker/config.json` (token), la config di
rclone, profili dei browser, `.zsh_history`. Il `.gitignore` esclude `.zcompdump` e `*.bak`.

## Da fare

- Estendere `install.sh` per i container (profilo leggero, binari per architettura).
- Dividere la parte comune da quella solo-PC (`host.zsh`) e da quella ROS 1 (`ros1.zsh`):
  oggi `.zshrc` fa il `source` di `/opt/ros/jazzy/setup.zsh` senza controllare che esista.
- Profilo leggero per le immagini Docker (ROS 1, bionic, anche ARM): niente `nvim`, `starship` e
  `fzf` opzionali, `fzf` da binario recente.
- Portare dentro `cooperation/core` come submodule.
