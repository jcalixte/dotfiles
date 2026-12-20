
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

[[ -s "$HOME/.rvm/scripts/rvm" ]] && source "$HOME/.rvm/scripts/rvm" # Load RVM into a shell session *as a function*
source ~/.bashrc


if [[ -f "/Users/julien/.docker/init-zsh.sh" ]]; then
  source /Users/julien/.docker/init-zsh.sh || true # Added by Docker Desktop
fi
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

export PATH=$PATH:$HOME/.maestro/bin
[ -f "/Users/julien/.deno/env" ] && . "/Users/julien/.deno/env"
[ -f "/home/julien/.deno/env" ] && . "/home/julien/.deno/env"
[ -f "/home/julien/.local/share/bash-completion/completions/deno.bash" ] && source "/home/julien/.local/share/bash-completion/completions/deno.bash"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/julien/.lmstudio/bin"
# End of LM Studio CLI section

