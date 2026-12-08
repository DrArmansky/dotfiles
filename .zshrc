# If you come from bash you might have to change your $PATH.
export PATH=$HOME/bin:/usr/local/bin:/Users/kirillsagan/.fig/bin:$PATH

# Homebrew
export PATH=/opt/homebrew/bin:$PATH

# Gopath
export GOPATH=/Users/$USER/go
export PATH=$GOPATH/bin:$PATH

# Iris Autocomplete
if command -v iris >/dev/null 2>&1; then
    eval "$(iris init zsh)"
fi

alias pst="open -a 'phpstorm.app'"
alias l="eza -la --icons --git --group-directories-first --time-style=relative"
alias lt="eza -T -L2 --icons --git-ignore"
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

# Net
alias net="sudo bandwhich"

# source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

LC_ALL="en_US.UTF-8"; export LC_ALL

ulimit -n 10240

# Local settings and secrets (not in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Starship theme
eval "$(starship init zsh)"

export EDITOR="zed --wait"
