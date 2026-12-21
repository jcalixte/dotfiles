# Shell behaviour that oh-my-zsh's lib/ used to provide.

# History
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history hist_expire_dups_first hist_ignore_dups \
  hist_ignore_space hist_verify share_history

# Directories
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus
alias -g ...='../..'
alias -g ....='../../..'
alias -- -='cd -'
alias l='ls -lah'
alias ll='ls -lh'
alias la='ls -lAh'
alias md='mkdir -p'

# Misc
setopt interactive_comments long_list_jobs
unsetopt flow_control
autoload -Uz zmv url-quote-magic bracketed-paste-magic
zle -N self-insert url-quote-magic
zle -N bracketed-paste bracketed-paste-magic

# Completion
zmodload -i zsh/complist
WORDCHARS=''
unsetopt menu_complete
setopt auto_menu complete_in_word always_to_end
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*' list-colors ''
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path $HOME/.cache/zsh
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"
bindkey -M menuselect '^o' accept-and-infer-next-history

# Full security check only once a day, the rest of the time trust the dump.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  local dump=$HOME/.cache/zsh/zcompdump
  mkdir -p $dump:h
  local -a stale=($dump(N.mh+24))
  if (( $#stale )) || [[ ! -s $dump ]]; then
    compinit -u -d $dump
  else
    compinit -C -d $dump
  fi
}
autoload -Uz bashcompinit && bashcompinit

# Key bindings (emacs mode, prefix history search on arrows)
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[Z' reverse-menu-complete
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[1;3C' forward-word
bindkey '^[[1;3D' backward-word
bindkey '^r' history-incremental-search-backward
bindkey ' ' magic-space
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^x^e' edit-command-line

# Colours
export CLICOLOR=1
export LSCOLORS=gx
if ls --color=auto / >/dev/null 2>&1; then
  alias ls='ls --color=auto'
fi
alias grep='grep --color=auto'

# Terminal title: current directory, or the running command
_title_precmd() { print -Pn '\e]0;%~\a' }
_title_preexec() { print -Pn '\e]0;%~ — ' && print -rn -- "${1%% *}" && print -n '\a' }
autoload -Uz add-zsh-hook
add-zsh-hook precmd _title_precmd
add-zsh-hook preexec _title_preexec
