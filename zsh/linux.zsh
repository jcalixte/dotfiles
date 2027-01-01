export EDITOR="zed"
alias note="cd ~/jcnote/notes && zed ~/jcnote/notes > /dev/null 2>&1 & gl & gctw &"

# Deno completions (fpath must be set before compinit)
[[ -d $HOME/.zsh/completions ]] && fpath=($HOME/.zsh/completions $fpath)

# fnm: the installer uses ~/.local/share/fnm, older ones ~/.fnm
for _fnm_dir in $HOME/.local/share/fnm $HOME/.fnm; do
  if [[ -d $_fnm_dir ]]; then
    path=($_fnm_dir $path)
    break
  fi
done
unset _fnm_dir
if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd --corepack-enabled --version-file-strategy=recursive)"
fi

# RVM
[[ -s $HOME/.rvm/scripts/rvm ]] && source $HOME/.rvm/scripts/rvm

# Erlang
[[ -d $HOME/.cache/rebar3/bin ]] && path=($HOME/.cache/rebar3/bin $path)

# Kanata
alias resetkanata='systemctl --user restart kanata'
alias rk=resetkanata

# timer of the isocast Pomodoro scene: pomo, pomo stop
alias pomo="just --justfile ~/jclab/apoena-cast/justfile pomodoro"
