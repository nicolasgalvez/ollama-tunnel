# Source this file in your .zshrc or .bashrc:
#   source /path/to/ollama-tunnel/scripts/llama.sh

LLAMA_TUNNEL_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" && pwd)"

llama() {
  "$LLAMA_TUNNEL_SCRIPT_DIR/llama-run.sh" "$@"
}

# Bash completion
if [ -n "$BASH_VERSION" ]; then
  _llama_completions() {
    local cur="${COMP_WORDS[COMP_CWORD]}"
    local cmds="serve cli download version licenses help"
    COMPREPLY=($(compgen -W "$cmds" -- "$cur"))
  }
  complete -o default -F _llama_completions llama
fi

# Zsh completion
if [ -n "$ZSH_VERSION" ]; then
  _llama_completions() {
    local cmds=(serve cli download version licenses help)
    compadd -- $cmds
  }
  compdef _llama_completions llama
fi
