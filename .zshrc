eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(mise activate zsh)"
eval "$(starship init zsh)"
eval "$(zoxide init zsh)"
source <(fzf --zsh)

export PATH="$HOME/bin:/opt/homebrew/opt/postgresql@17/bin:$PATH"
export LANG="en_AU.UTF-8"
export EDITOR="zed --wait"
export ERL_AFLAGS="-kernel shell_history enabled"

# history
export HISTFILE=~/.zsh_history
export HISTSIZE=1000000
export SAVEHIST=1000000
setopt hist_ignore_dups append_history inc_append_history
setopt prompt_subst extendedglob notify
unsetopt autocd
bindkey -e

# completions
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh/site-functions:$FPATH
  autoload -Uz compinit && compinit
  setopt complete_in_word
fi
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# word navigation
bindkey "\e\e[C" forward-word
bindkey "\e\e[D" backward-word
export WORDCHARS='*?[]~=&;!#$%^(){}'

# git — muscle memory
alias s='git status -sb'
alias ga='git add -A'
alias gap='git add -A -p'
alias gd='git diff -M'
alias gdc='git diff --cached -M'
alias gl='git log --graph --date-order --pretty="format:%C(yellow)%h%Cblue%d%Creset %s %C(white) %an, %ar%Creset"'
alias gla='gl --all'
alias gco='git checkout'
alias gp='git push'
alias gf='git fetch'
alias gm='git merge --no-ff'
alias gmf='git merge --ff-only'
alias gst='git stash'
alias gstp='git stash pop'
alias grbi='git rebase -i'
alias gbr='git branch -v'

gc() {
  git diff --cached | grep '\btap[ph]\b' >/dev/null &&
    echo "\e[0;31;29mOops, there's a tapp in that diff.\e[0m" ||
    git commit -v "$@"
}

git_current_branch() {
  git symbolic-ref --short HEAD 2>/dev/null
}
alias gpthis='gp origin $(git_current_branch)'

# shortcuts
alias be='bundle exec'
alias ll='ls -lh'
alias la='ls -lah'
