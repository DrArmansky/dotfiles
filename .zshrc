# If you come from bash you might have to change your $PATH.
export PATH=$HOME/bin:/usr/local/bin:/Users/kirillsagan/.fig/bin:$PATH

# Homebrew
export PATH=/opt/homebrew/bin:$PATH

# Gopath
export PATH=$GOPATH/bin:$PATH
export GOPATH=/Users/$USER/go

# Iris Autocomplete
eval "$(iris init zsh)"

alias pst="open -a 'phpstorm.app'"
alias l="eza -loa"
alias cat="bat -p"
alias top="bpytop"

# Git alias
alias gst="git status"
alias gl="git pull"
alias ga="git add"
alias gp="git push"
alias glo="git log --pretty=format:\"%C(yellow)%h%Creset %ad | %Cgreen%s%Creset %Cred%d%Creset %Cblue[%an]\" --date=short"
alias gco="git checkout"
alias gb="git branch"

# source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# zsh-autosuggestions
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=250"

LC_ALL="en_US.UTF-8"; export LC_ALL

ulimit -n 10240

# Local settings and secrets (not in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Starship theme
eval "$(starship init zsh)"

export EDITOR="zed --wait"
