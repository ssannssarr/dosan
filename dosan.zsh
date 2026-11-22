# Dosan plugin and alias loader.
# Source this file from ~/.zshrc to load plugins and aliases immediately in
# the current interactive shell.

: ${DOSAN_HOME:=${${(%):-%N}:A:h}}
: ${DOSAN_PLUGIN_DIR:="$DOSAN_HOME/src/plugins"}
: ${DOSAN_ALIAS_DIR:="$DOSAN_HOME/src/aliases"}

autoload -Uz add-zsh-hook

typeset -ga DOSAN_PLUGINS=()
typeset -ga DOSAN_ALIASES=()

# Print installed plugin directory names, one per line.
dosan_plugins() {
  local dir
  for dir in "$DOSAN_PLUGIN_DIR"/*(N/); do
    print -r -- "${dir:t}"
  done
}

# Print available alias files, one per line.
dosan_aliases() {
  local file
  for file in "$DOSAN_ALIAS_DIR"/*.zsh(N); do
    print -r -- "${file:t:r}"
  done
}

# Source a named plugin by its standard plugin entrypoint filename.
dosan_load_plugin() {
  emulate -L zsh
  local name="$1" file
  [[ -n "$name" ]] || { print -u2 'usage: dosan_load_plugin <name>'; return 2; }
  [[ -d "$DOSAN_PLUGIN_DIR/$name" ]] || { print -u2 "dosan: plugin not found: $name"; return 1; }
  for file in "$DOSAN_PLUGIN_DIR/$name/$name.plugin.zsh" \
              "$DOSAN_PLUGIN_DIR/$name/$name.zsh" \
              "$DOSAN_PLUGIN_DIR/$name/plugin.zsh"; do
    if [[ -f "$file" ]]; then
      source "$file"
      return $?
    fi
  done
  print -u2 "dosan: no plugin entrypoint found for $name"
  return 1
}

# Source a named alias file from src/aliases (name may omit .zsh).
dosan_load_alias() {
  emulate -L zsh
  local name="$1"
  [[ -n "$name" ]] || { print -u2 'usage: dosan_load_alias <name>'; return 2; }
  name=${name%.zsh}
  [[ -f "$DOSAN_ALIAS_DIR/$name.zsh" ]] || { print -u2 "dosan: alias file not found: $name"; return 1; }
  source "$DOSAN_ALIAS_DIR/$name.zsh"
}

# Capture installed files and source them now in the current shell.
dosan_init() {
  local item
  DOSAN_PLUGINS=(${(f)"$(dosan_plugins)"})
  DOSAN_ALIASES=(${(f)"$(dosan_aliases)"})
  for item in "${DOSAN_PLUGINS[@]}"; do
    dosan_load_plugin "$item" || true
  done
  for item in "${DOSAN_ALIASES[@]}"; do
    dosan_load_alias "$item" || true
  done
}

dosan_init
