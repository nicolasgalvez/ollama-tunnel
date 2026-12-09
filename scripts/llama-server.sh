# Source this file from Bash or Zsh.
LLAMA_SERVER_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" && pwd)"

llama-server() {
  "$LLAMA_SERVER_SCRIPT_DIR/llama-server-run.sh" "$@"
}
