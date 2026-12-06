#!/usr/bin/env bash
# parsers.sh — download, compile and install the treesitter parsers and queries used by
# lua/treesitter.lua.
#
# Usage:
#   ./parsers.sh                 install into ~/.local/share/nvim/site
#   ./parsers.sh /some/dir       install into /some/dir (e.g. /usr/local/share/nvim/site in a
#                                Docker image: any "site" dir on Neovim's runtimepath works)
#
# Needs curl, tar and a C compiler (cc). Downloads go to a temporary dir, deleted at the end.
# Parsers and queries are pinned to the same nvim-treesitter commit, so they always match:
# to update, change NVIM_TS_REV and copy the new revisions from its lua/nvim-treesitter/parsers.lua.

set -euo pipefail

DEST="${1:-${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site}"

# Queries (highlights, folds, injections) come from this nvim-treesitter commit
NVIM_TS_REV=5cd21b87616e532f40c0dea11ec35b42e3301d17

# "language|grammar repo|revision|subdir with src/ (empty = repo root)"
# c and dtd are needed because cpp and xml queries are built on top of theirs
PARSERS=(
  "c|tree-sitter-grammars/tree-sitter-c|f3202ac4f1041e0b0a2b908147d5dd0e951da7b1|"
  "cpp|tree-sitter/tree-sitter-cpp|c009222808634c1014f82438d4883753516a2c24|"
  "python|tree-sitter/tree-sitter-python|v0.25.0|"
  "bash|tree-sitter/tree-sitter-bash|a06c2e4415e9bc0346c6b86d401879ffb44058f7|"
  "yaml|tree-sitter-grammars/tree-sitter-yaml|a1c4812a73ec5e089de8e441fdea3a921e8d5079|"
  "xml|tree-sitter-grammars/tree-sitter-xml|5000ae8f22d11fbe93939b05c1e37cf21117162d|xml"
  "dtd|tree-sitter-grammars/tree-sitter-xml|5000ae8f22d11fbe93939b05c1e37cf21117162d|dtd"
  "cmake|uyha/tree-sitter-cmake|a3ec2b2144daf7132e7ee824d8cab9610523d10f|"
  "dockerfile|camdencheek/tree-sitter-dockerfile|971acdd908568b4531b0ba28a445bf0bb720aba5|"
  "json|tree-sitter/tree-sitter-json|254c42a6476413b776221e03982ac8ae159eeb72|"
)

# Only the queries Neovim itself uses (indents and locals are for the nvim-treesitter plugin)
QUERIES=(highlights folds injections)

for cmd in curl tar cc; do
  command -v "$cmd" >/dev/null || { echo "missing: $cmd" >&2; exit 1; }
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# fetch <owner/repo> <revision>: extract the GitHub tarball once, print the dir
fetch() {
  local dir="$TMP/${1//\//_}-$2"
  if [ ! -d "$dir" ]; then
    mkdir -p "$dir"
    curl -fsSL "https://github.com/$1/archive/$2.tar.gz" | tar xz -C "$dir" --strip-components=1
  fi
  echo "$dir"
}

echo "== queries: nvim-treesitter @ ${NVIM_TS_REV:0:7}"
NTS="$(fetch nvim-treesitter/nvim-treesitter "$NVIM_TS_REV")"

mkdir -p "$DEST/parser" "$DEST/queries"
for entry in "${PARSERS[@]}"; do
  IFS='|' read -r lang repo rev sub <<<"$entry"
  printf '   %-11s' "$lang"
  src="$(fetch "$repo" "$rev")/${sub:+$sub/}src"

  files=("$src/parser.c")
  [ -f "$src/scanner.c" ] && files+=("$src/scanner.c")
  # build next to the target, then rename: a running Neovim never sees a half-written .so
  cc -O2 -shared -fPIC -std=c11 -I "$src" -o "$DEST/parser/$lang.so.tmp" "${files[@]}"
  mv "$DEST/parser/$lang.so.tmp" "$DEST/parser/$lang.so"

  rm -rf "$DEST/queries/$lang"
  mkdir -p "$DEST/queries/$lang"
  for q in "${QUERIES[@]}"; do
    [ -f "$NTS/runtime/queries/$lang/$q.scm" ] && cp "$NTS/runtime/queries/$lang/$q.scm" "$DEST/queries/$lang/"
  done
  echo "$(du -h "$DEST/parser/$lang.so" | cut -f1)"
done

echo "== installed in $DEST: parsers $(du -sh "$DEST/parser" | cut -f1), queries $(du -sh "$DEST/queries" | cut -f1)"
