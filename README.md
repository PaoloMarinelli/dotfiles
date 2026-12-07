# dotfiles

Configurazione personale di shell e strumenti da terminale (zsh, nvim, tmux, lf, lazygit,
terminator).

Repo: `git@github.com:PaoloMarinelli/dotfiles.git`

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
│   ├── zoxide.zsh         output di `zoxide init zsh` (da rigenerare se zoxide si aggiorna)
│   └── plugins/           pluginis
├── nvim/                -> ~/.config/nvim
│   ├── init.lua           carica i moduli di lua/
│   ├── lua/               keybinds, lsp, treesitter, options, colors, netrw, statusline, markdown
│   ├── pack/plugins/start/  plugin copiati nel repo, caricati da nvim all'avvio
│   └── parsers.sh         compila i parser di treesitter (non è config: lanciato a mano)
├── lf/lfrc              -> ~/.config/lf/lfrc
├── tmux/tmux.conf       -> ~/.config/tmux/tmux.conf
├── lazygit/config.yml   -> ~/.config/lazygit/config.yml
└── terminator/config    -> ~/.config/terminator/config
```

Ordine di caricamento di zsh:
1. `~/.zshenv` (imposta `ZDOTDIR` e legge `$ZDOTDIR/.zshenv`) → `$ZDOTDIR/.zshrc`
2. `fzf.zsh`, `zoxide.zsh`, `aliases.zsh`, `bindings.zsh`, `plugins.zsh`, `prompt.zsh`.

## Installazione

Su una macchina nuova:

```zsh
git clone git@github.com:PaoloMarinelli/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --check      # cosa manca, senza toccare niente
./install.sh --packages   # (facoltativo) installa con apt i programmi mancanti
./install.sh              # configurazione ambiente 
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

## Programmi richiesti

| Programma | A cosa serve | Pacchetto (Ubuntu 24.04) |
|---|---|---|
| `zsh` | shell | `zsh` |
| `starship` | prompt | binario da GitHub (non in apt) |
| `fzf` | ricerca interattiva (`Ctrl+R`, `Ctrl+T`, `Ctrl+F`) | `fzf` |
| `eza` | `ls`, `ll`, `la`, `tree` | `eza` |
| `zoxide` | `cd`, `z`, `zi` | `zoxide` |
| `bat` | `cat` con colori e anteprima fzf | `bat` (il comando è `batcat`) |
| `fd` | elenco file di fzf | `fd-find` (il comando è `fdfind`) |
| `nvim` | editor | binario da GitHub (apt ha la 0.9.5, vedi sotto) |
| `lf` | file manager | `lf` |
| `tmux`, `lazygit`, `terminator` | | `tmux`, binario/`lazygit`, `terminator` |
| `xclip` | clipboard di tmux e di nvim su X11 (su Wayland `wl-clipboard`) | `xclip` |
| `gammastep` | alias `night` / `day` | `gammastep` |
| VictorMono Nerd Font | icone di starship, eza e lf | da nerdfonts.com, cartella `~/.local/share/fonts` |

Note:
- `fzf.zsh` e `aliases.zsh` usano i nomi di Ubuntu `fdfind` e `batcat`. Con i binari scaricati da
  GitHub si chiamano `fd` e `bat`: cambiare i nomi nei due file o creare dei collegamenti.
- **Neovim**: serve la 0.10 o successiva (schema colori nuovo, `termguicolors` automatico); apt su
  Ubuntu 24.04 ha la 0.9.5. Installazione senza sudo:
  ```zsh
  mkdir -p ~/.local/opt ~/.local/bin
  tar xzf nvim-linux-<arch>.tar.gz -C ~/.local/opt && mv ~/.local/opt/nvim-linux-<arch> ~/.local/opt/nvim
  ln -s ~/.local/opt/nvim/bin/nvim ~/.local/bin/nvim
  ```
  Quale archivio scaricare (`<arch>` = `x86_64` o `arm64`, da `uname -m`):
  - glibc 2.34 o più recente (Ubuntu 22.04+): release ufficiali, https://github.com/neovim/neovim/releases
  - glibc più vecchia, es. **Ubuntu 18.04/20.04 o container Docker basati su di esse**: build
    compilate con glibc 2.17, https://github.com/neovim/neovim-releases/releases ("unsupported",
    stesse versioni, x86_64 e arm64; c'è anche il `.deb`).
  - ARM a 32 bit (`armv7l`): nessun binario, solo compilazione da sorgente.

  La glibc si controlla con `ldd --version`. Il binario ufficiale v0.12.7 x86_64 richiede
  `GLIBC_2.34` (verificato con `objdump -T`).

## Neovim: LSP

Configurato in `nvim/lua/lsp.lua` con il client integrato (nessun plugin). Ogni server parte solo se
il suo comando è nel PATH: quelli non installati vengono saltati. Lo stato si vede con
`:checkhealth vim.lsp`.

| Linguaggio | Server (comando) | Installazione (Ubuntu 24.04) |
|---|---|---|
| C/C++ | `clangd` | `apt install clangd` |
| Python | `basedpyright-langserver` | `npm i -g basedpyright` (usa il node già installato; con pipx si porta dietro una sua copia di node da 206 MB) |
| Python (lint, format) | `ruff` | `pipx install ruff` |
| Lua | `lua-language-server` | binario da https://github.com/LuaLS/lua-language-server/releases |
| Bash/sh (zsh parziale) | `bash-language-server` | `npm i -g bash-language-server` (node 20+), più `apt install shellcheck` |
| Dockerfile, compose | `docker-language-server` | binario da https://github.com/docker/docker-language-server/releases |
| CMake | `neocmakelsp` | binario da https://github.com/neocmakelsp/neocmakelsp/releases |
| XML (package.xml, launch, URDF, xacro) | `lemminx` | `lemminx-linux.zip` da https://github.com/redhat-developer/vscode-xml/releases |
| YAML | `yaml-language-server` | `npm i -g yaml-language-server` (node 22.13+) |

Note:
- `pipx` viene da apt. **node non da apt**: Ubuntu 24.04 ha la v18, mentre bash-language-server
  vuole la 20 o più recente e yaml-language-server la 22.13 o più recente (con la 18 non parte:
  `SyntaxError: Unexpected token 'with'`). Si scarica da https://nodejs.org/dist/ (LTS,
  `node-v<versione>-linux-x64.tar.xz`), si estrae in `~/.local/opt/node` e si collegano
  `node`, `npm` e `npx` in `~/.local/bin`. Per `npm i -g` senza sudo:
  `npm config set prefix ~/.local`.
- I binari scaricati vanno in `~/.local/bin` (o in `~/.local/opt/<nome>` con un link in
  `~/.local/bin`, come per nvim).
- **ROS (Melodic, nei Docker di `~/docker/cooperation`)**: ROS non è installato sul PC. Ogni
  `vehicles/<nome>/docker/build_local.sh` lancia `tools/lsp_export.sh`, che copia dall'immagine
  quello che serve a clangd e a basedpyright: `compile_commands.json`, i messaggi generati (C++ e
  Python), `pyrightconfig.json` e, in `~/.cache/ros-melodic`, gli header di sistema dell'immagine
  (ROS, protobuf 3.0, DCCL 4, log4cxx, Poco) e i moduli Python di ROS (`rospy`...). L'editor segue
  l'ultimo veicolo costruito. Non installare quelle librerie con apt né fare il downgrade di
  protobuf: sul PC ci sono protobuf 3.21 e DCCL 5, che servono ad altri pacchetti.
- `.msg`, `.srv` e `.action` non hanno un server LSP.

## Neovim: treesitter

Highlighting e fold basati sulla struttura del codice, configurati in `nvim/lua/treesitter.lua`
(nessun plugin). nvim include solo i parser di c, lua, markdown, vim e vimdoc: gli altri li compila
`nvim/parsers.sh`, che serve `curl`, `tar` e `cc`:

```sh
./nvim/parsers.sh               # in ~/.local/share/nvim/site (parser/ e queries/)
./nvim/parsers.sh <cartella>    # altrove, p.es. /usr/local/share/nvim/site in un'immagine Docker
```

- Linguaggi: c, cpp, python, bash (anche `sh` e `zsh`), yaml, xml (con dtd; anche launch, URDF, xacro),
  cmake, dockerfile, json. Su disco circa 8.5 MB, di cui 5.4 MB per cpp.
- Parser e query sono fissati alla stessa versione di nvim-treesitter, così vanno sempre
  d'accordo. Per aggiornare: cambiare `NVIM_TS_REV` e le revisioni dei parser, presi da
  `lua/nvim-treesitter/parsers.lua` di quella versione, poi rilanciare lo script.
- I `.so` sono compilati per l'architettura della macchina: non si copiano tra amd64 e arm64.
- Senza parser, o per file oltre 1 MB, nvim resta sull'highlighting classico a regex.
- Fold: `zc` chiude il blocco sotto il cursore, `zo` lo apre, `zR` apre tutto.
- Controllo: `:checkhealth vim.treesitter`; `:InspectTree` mostra l'albero del file aperto.

## Plugin nvim

Copiati nel repo come quelli di zsh (senza `.git`, test e demo; tenuti `lua/`, `plugin/`, `doc/` e
la licenza), in `nvim/pack/plugins/start/`: nvim li carica da solo, senza gestore di plugin. Così
arrivano anche nei container insieme alla config, senza scaricare niente.

| Plugin | Versione copiata | Cosa fa |
|---|---|---|
| [`render-markdown.nvim`](https://github.com/MeanderingProgrammer/render-markdown.nvim) | `v8.15.0` | mostra i `.md` formattati (richiede nvim 0.11+) |
| [`mini.icons`](https://github.com/echasnovski/mini.icons) | `v0.18.0` | icone dei linguaggi sui blocchi di codice di render-markdown |

Per aggiornarne uno: clonarlo altrove, fare checkout dell'ultimo tag, copiare le stesse cartelle al
posto di quella in `nvim/pack/plugins/start/` e aggiornare la tabella qui sopra. Stato:
`:checkhealth render-markdown`. Configurazione in `nvim/lua/markdown.lua`.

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
| `n` | `nvim` |
| `cd`, `z` | `zoxide`: va nella cartella, o in quella più usata che corrisponde alle parole date |
| `zi` | come `z`, ma scegli la cartella con fzf |
| `lf` | `lf`, poi si sposta nella cartella in cui sei uscito |
| `glog`, `gc`, `gs`, `gb`, `gpush`, `gpull`, `gcheckout` | scorciatoie git |
| `docker ps` | sempre con `-a` (per i soli attivi: `command docker ps`) |
| `dex <container> <cmd>` | `docker exec -it` |
| `night` / `day` | filtro luce blu con `gammastep` |

