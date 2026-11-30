alias cat="bat"
alias catp="bat -pp"  # plain: no line numbers, grid or pager, so it can be copied
alias ggb="./gradlew clean && ./gradlew build"
alias ls="eza --color=always --long --git --icons=always --no-user --no-permissions"
alias lst="eza --tree --level=2"
alias vim="nvim"
alias vi="nvim"

# Git aliases (complement the ones in .gitconfig)
alias g="git"
alias gs="git status"
alias gd="git diff"
alias ga="git add"
alias gc="git commit"
alias gp="git push"
alias gl="git pull"
alias gco="git checkout"
alias gb="git branch"
alias gf="git fetch"
alias gr="git rebase"
alias gm="git merge"
alias glog="git log --oneline --graph --decorate"

# Git utility scripts
alias git-cleanup="~/personal-dotfiles/scripts/git-cleanup"
alias git-stats="~/personal-dotfiles/scripts/git-stats"

# SSH utilities
alias ssh-helper="~/personal-dotfiles/scripts/ssh-helper"


# Load development-specific aliases and functions
if [[ -f ~/.dev-aliases.sh ]]; then
  source ~/.dev-aliases.sh
fi
