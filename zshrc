typeset -U path fpath

DOTFILES=$HOME/.dotfiles

path=(
  $HOME/bin
  $HOME/.local/bin
  /usr/local/bin
  $HOME/.deno/bin
  $HOME/.bun/bin
  $HOME/pnpm/bin
  $HOME/pnpm
  $HOME/.jenv/shims
  $HOME/.flashlight/bin
  $path
  $HOME/.maestro/bin
  $HOME/.lmstudio/bin
)
export DENO_INSTALL=$HOME/.deno
export BUN_INSTALL=$HOME/.bun
export PNPM_HOME=$HOME/pnpm

export scheme=dev
export OCR_SCRIPT_PATH=~/jclab/booktonote/scripts/ocr_engine.py

if [[ $OSTYPE == darwin* ]]; then
  source $DOTFILES/zsh/macos.zsh
  export ANDROID_HOME=~/Library/Android/sdk
else
  source $DOTFILES/zsh/linux.zsh
  export ANDROID_HOME=~/Android/Sdk
fi
export ANDROID_SDK_ROOT=$ANDROID_HOME
path+=($ANDROID_HOME/tools $ANDROID_HOME/platform-tools)

# Replicates `rbenv init - zsh` minus its eager `rbenv rehash`, so run
# `rbenv rehash` by hand after installing a gem binary or a new ruby.
if [[ -d $HOME/.rbenv/shims ]]; then
  path=($HOME/.rbenv/shims $path)
  export RBENV_SHELL=zsh
  rbenv() {
    case "$1" in
      rehash|shell) eval "$(command rbenv "sh-$1" "${@:2}")" ;;
      *) command rbenv "$@" ;;
    esac
  }
fi

source $DOTFILES/zsh/core.zsh
[[ -s $HOME/.bun/_bun ]] && source $HOME/.bun/_bun

source $DOTFILES/zsh/plugins/spaceship-prompt/spaceship.zsh
source $DOTFILES/zsh/plugins/zsh-autopair/autopair.zsh
source $DOTFILES/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

[[ -f $DOTFILES/zsh/private.zsh ]] && source $DOTFILES/zsh/private.zsh

export FZF_COMPLETION_TRIGGER=','

source $DOTFILES/zsh/git.zsh
source $DOTFILES/zsh/alias.zsh
source $DOTFILES/zsh/plugins/fzf-git.sh/fzf-git.sh
source $DOTFILES/zsh/notes.zsh

[[ -f ~/.config/tabtab/zsh/__tabtab.zsh ]] && source ~/.config/tabtab/zsh/__tabtab.zsh
[[ -f ~/.docker/init-zsh.sh ]] && source ~/.docker/init-zsh.sh

# Init scripts tools print, cached until the binary changes.
_source_init() {
  local cache=$HOME/.cache/zsh/$1.zsh
  if [[ ! -s $cache || $commands[$1] -nt $cache ]]; then
    mkdir -p $cache:h && "$@" >| $cache
  fi
  source $cache
}
(( $+commands[fzf] )) && [[ -t 0 ]] && _source_init fzf --zsh
(( $+commands[zoxide] )) && _source_init zoxide init zsh
unfunction _source_init

gcu() {
  git add --all
  git commit -m "$1"
  git push
}
