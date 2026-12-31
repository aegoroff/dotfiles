# Use powerline
USE_POWERLINE="true"
# Has weird character width
# Example:
#    is not a diamond
HAS_WIDECHARS="false"
# Source manjaro-zsh-configuration
if [[ -e /usr/share/zsh/manjaro-zsh-config ]]; then
  source /usr/share/zsh/manjaro-zsh-config
fi
# Use manjaro zsh prompt
if [[ -e /usr/share/zsh/manjaro-zsh-prompt ]]; then
  source /usr/share/zsh/manjaro-zsh-prompt
fi

# Load Angular CLI autocompletion.
source <(ng completion script)
alias ls='exa'
alias k='kubectl'
alias fs="fzf --preview 'bat --color=always {1}'"
eval "$(zoxide init --cmd cd zsh)"
[[ "$TERM_PROGRAM" == "vscode" ]] && unset ARGV0

# bun completions
[ -s "/home/egr/.bun/_bun" ] && source "/home/egr/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# opencode
export PATH=/home/egr/.opencode/bin:$PATH

# Added by codebase-memory-mcp install
export PATH="/home/egr/.local/bin:$PATH"

# kimi-code
export PATH="/home/egr/.kimi-code/bin:$PATH"

# Qwen Code PATH block begin
export PATH='/home/egr/.local/bin':$PATH
# Qwen Code PATH block end
