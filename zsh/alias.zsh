alias ze='zed .'
alias v='vim .'
alias lsc='ls -lah | lolcat'
alias chgho="$EDITOR ~/.config/ghostty/config.ghostty"
alias chzsh="$EDITOR ~/.zshrc"
alias srczsh="source ~/.zshrc"
alias ide="tmux"
alias tux="tuxedo ~/jcnote/notes/todo.txt"

alias signal='gurk'

# git
alias lz="lazygit"
alias gcz="git cz"
alias gpf='git push --force-with-lease=$(git symbolic-ref --short HEAD):$(git rev-parse @{u})'
alias gcaf="gaa && git commit --amend --no-edit && gpf"
alias gpuo='git push --set-upstream origin $(git branch --show-current)'
alias gitfiles='git log --pretty=format: --name-only --since="7 days ago" | sort | uniq'
# gcgh owner/repo [folder]: clone from GitHub and cd into it
gcgh() {
  local folder=${2:-${1:t}}
  git clone "https://github.com/$1.git" "$folder" && cd "$folder"
}

# folder shortcuts
alias lab="cd ~/lab"
alias labcli="cd ~/lab-cli"
alias jc="cd ~/jclab"
alias chdot="~/.dotfiles && gl & $EDITOR . &"

# Utils
function tf {
    for f in "$@"; do
        mkdir -p "$(dirname "$f")" && touch "$f"
    done
}

alias tct="tiny-care-terminal"
alias sshpi="ssh pi"
alias sshapo="ssh apo"

# pnpm commands
alias p='pnpm'
alias pin='p i'
alias pc='p commit'
alias pu='p uninstall'
alias px="pnpx"

# Markdown
alias mdz="px mdzilla"

# yarn commands
alias y='yarn'

# Weather
alias wtr='curl "wttr.in/Paris?lang=fr"'

# Python
alias python=python3

searchgit() {
  STRING_TO_SEARCH=$1
  shift;

  git log -S"$STRING_TO_SEARCH" --color=always \
      --format="%C(auto)%h%d %s %C(black)%C(bold)%cr" "$@" |
  fzf --ansi --reverse --tiebreak=index \
      --bind "ctrl-m:execute:
                (grep -o '[a-f0-9]\{7\}' | head -1 |
                xargs -I % sh -c 'git show --color=always % | less -R') << 'FZF-EOF'
                {}
                FZF-EOF
              "
}

alias sgit=searchgit

# Suffix alias
alias -s json=jless
alias -s md=bat
alias -s txt=bat
alias -s log=bat
alias -s css='$EDITOR'
alias -s vue='$EDITOR'
alias -s js='$EDITOR'
alias -s ts='$EDITOR'

function killport {
	echo '🚨 Killing all processes at port' $1
	lsof -ti tcp:$1 | xargs kill
}
