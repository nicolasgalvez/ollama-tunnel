#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# The CLIs to wrap: scripts/<name>.sh and scripts/<name>.fish.
WRAPPERS="ollama llama llama-server"

detect_shell() {
  shell="$(basename "$SHELL")"
  case "$shell" in
    fish)
      RC_FILE="$HOME/.config/fish/conf.d/$NAME.fish"
      SHELL_NAME="fish"
      ;;
    zsh)
      RC_FILE="$HOME/.zshrc"
      SHELL_NAME="zsh"
      ;;
    bash)
      RC_FILE="$HOME/.bashrc"
      SHELL_NAME="bash"
      ;;
    *)
      echo "Unsupported shell: $shell"
      echo "Supported: bash, zsh, fish"
      exit 1
      ;;
  esac
}

install_fish() {
  mkdir -p "$(dirname "$RC_FILE")"
  if [ -e "$RC_FILE" ] && [ "$(readlink "$RC_FILE" 2>/dev/null)" = "$SCRIPT_DIR/$NAME.fish" ]; then
    echo "Already installed in $RC_FILE"
    return
  fi
  ln -sf "$SCRIPT_DIR/$NAME.fish" "$RC_FILE"
  echo "Symlinked $RC_FILE -> $SCRIPT_DIR/$NAME.fish"
}

uninstall_fish() {
  if [ ! -e "$RC_FILE" ]; then
    echo "Not found: $RC_FILE"
    return
  fi
  rm "$RC_FILE"
  echo "Removed $RC_FILE"
}

install_posix() {
  SOURCE_LINE="source \"$SCRIPT_DIR/$NAME.sh\""
  if grep -qF "$SOURCE_LINE" "$RC_FILE" 2>/dev/null; then
    echo "Already installed in $RC_FILE"
    return
  fi
  printf '\n# ollama-tunnel: %s\n%s\n' "$NAME" "$SOURCE_LINE" >> "$RC_FILE"
  echo "Added to $RC_FILE"
  echo "Run: source $RC_FILE"
}

uninstall_posix() {
  SOURCE_LINE="source \"$SCRIPT_DIR/$NAME.sh\""
  if ! grep -qF "$SOURCE_LINE" "$RC_FILE" 2>/dev/null; then
    echo "Not found in $RC_FILE"
    return
  fi
  tmp="$(mktemp)"
  sed -e '/^# ollama-tunnel$/d' -e "/^# ollama-tunnel: ${NAME}\$/d" "$RC_FILE" | sed "\|^${SOURCE_LINE}$|d" > "$tmp"
  mv "$tmp" "$RC_FILE"
  echo "Removed from $RC_FILE"
  echo "Run: source $RC_FILE"
}

install() {
  case "$SHELL_NAME" in
    fish)  install_fish ;;
    *)     install_posix ;;
  esac
}

uninstall() {
  case "$SHELL_NAME" in
    fish)  uninstall_fish ;;
    *)     uninstall_posix ;;
  esac
}

usage() {
  echo "Usage: $0 {install|uninstall} [ollama|llama|llama-server]" >&2
  exit 1
}

[ "$#" -le 2 ] || usage
case "${1:-}" in
  install | uninstall) action="$1" ;;
  *) usage ;;
esac

if [ "$#" -eq 2 ]; then
  case "$2" in
    ollama | llama | llama-server) WRAPPERS="$2" ;;
    *) usage ;;
  esac
fi

for NAME in $WRAPPERS; do
  detect_shell
  "$action"
done
