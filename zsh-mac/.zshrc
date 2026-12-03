# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh


######################################################################################
# ALIAS
######################################################################################

alias k="kubectl"
alias dfu="docker compose -f docker-compose.dev.yml up"
alias dfd="docker compose -f docker-compose.dev.yml down"
alias dfb="docker compose -f docker-compose.dev.yml build"
alias dcb="docker compose build"
alias dcu="docker compose up"
alias dcd="docker compose down"
alias fd="fdfind"
alias bat="batcat"
alias icloud='cd ~/Library/Mobile\ Documents/com~apple~CloudDocs'

######################################################################################
# PATHS
######################################################################################

export PATH="$PATH:/opt/homebrew/bin"
export PATH="$PATH:$HOME/little-projects/unix-shell-scripts"
export PATH="$PATH:$HOME/projects/docker-apps/bin"
export PATH="$PATH:$HOME/projects/toolbox-exec"
export PATH="$PATH:$HOME/.local/scripts"

######################################################################################
# CUSTOM KEYBOARD SHORTCUTS
######################################################################################

# Alt+e
bindkey -s "^[e" "connectToContainer.sh\n"

# Alt+a
bindkey -s "^[a" "gitAdd.sh\n"

# Alt+g
bindkey -s "^[g" "gitcheckoutFZF\n"

# Ctrl+f
bindkey -s ^f "tmux-sessionizer\n"

######################################################################################
# BREW
######################################################################################

eval "$(/opt/homebrew/bin/brew shellenv)"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

######################################################################################
# P10K
######################################################################################

source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme

######################################################################################
# 
######################################################################################

export FZF_DEFAULT_COMMAND="find ~/ -maxdepth 4 -type d ! -path '*/.git/*' ! -path '*/.vscode/*' 2> /dev/null"

export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS="--height 90% --ansi"

if [[ $FIND_IT_FASTER_ACTIVE -eq 1 ]]; then
  FZF_DEFAULT_OPTS='--height=70%'
fi

source <(fzf --zsh)

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt APPEND_HISTORY             # Append to the history file, don’t overwrite
setopt INC_APPEND_HISTORY         # Write to the history file immediately
setopt SHARE_HISTORY              # Share command history across terminals
setopt HIST_IGNORE_ALL_DUPS       # Prevent duplicates

plugins=(
  git
  zsh-autosuggestions
  aliases
)

source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=9"
. "$HOME/.local/bin/env"
# claude picks its account by folder, like the VS Code extension: work (~/.claude) under ~/dash0,
# personal (~/.claude-personal) everywhere else. Logic lives in claude-vscode-account.
claude() { "$HOME/.local/scripts/claude-vscode-account" "$HOME/.local/bin/claude" "$@"; }

# Opens projects and notes together in VS Code. --new opens one more window with a new Claude chat.
# VS Code shows a workspace file in one window only, so --new opens a copy of it. The copy sits next
# to the original because its folder paths are relative. Copies older than 30 days are removed.
# hq.newChatOnStartup makes the HQ dashboard open the chat, so it always lands in the new window.
# It uses `open`, because `code --new-window` opened nothing when tested from a Claude chat.
unalias jarvis 2>/dev/null
jarvis() {
  local ws=~/projects/hq.code-workspace copy
  case "${1-}" in
    '') code "$ws" ;;
    --new)
      find ~/projects -maxdepth 1 -type f -name '.jarvis-[0-9]*.code-workspace' -mtime +30 -delete
      copy=~/projects/.jarvis-$(date +%Y%m%d-%H%M%S).code-workspace
      sed 's/"hq.openOnStartup": true,/& "hq.newChatOnStartup": true,/' "$ws" > "$copy" &&
        open -a 'Visual Studio Code' "$copy" ;;
    *) echo 'usage: jarvis [--new]' >&2; return 2 ;;
  esac
}
