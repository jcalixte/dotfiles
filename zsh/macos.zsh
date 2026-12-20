# ZSH_THEME="amuse"

# java_home forks (~19ms), so pin the path and only query if it's gone.
JAVA_HOME=/Library/Java/JavaVirtualMachines/zulu-17.jdk/Contents/Home
[[ -x $JAVA_HOME/bin/java ]] || JAVA_HOME=$(/usr/libexec/java_home -v 17)
export JAVA_HOME

export EDITOR="zed"

# Claude Code
export ENABLE_LSP_TOOL=1

# Inlined `brew shellenv` to skip its fork. path_helper is omitted because
# /etc/zprofile already runs it. fpath must be set before compinit.
if [[ -d /opt/homebrew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  export HOMEBREW_CELLAR=/opt/homebrew/Cellar
  export HOMEBREW_REPOSITORY=/opt/homebrew
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
fi

# Homebrew-installed tools
path=(/opt/homebrew/opt/erlang/bin /opt/homebrew/share/google-cloud-sdk/bin $path)

# OrbStack (docker, kubectl, orb)
[[ -d $HOME/.orbstack/bin ]] && path+=($HOME/.orbstack/bin)

# Aliases
alias podinstall="cd ios && bundle exec pod install && cd .."
alias resetkanata='sudo launchctl kickstart -k system/com.kanata'
alias rk=resetkanata
alias chgho="$EDITOR ~/.config/ghostty/config"
alias f=yazi

# teeclip — echo a command's output live AND copy it to the clipboard.
# Writes to a temp file first so the copy is deterministic (no async race
# like `tee >(pbcopy)`). Captures stdout+stderr; clipboard gets plain text.
# The `always` block runs even on Ctrl+C, so an interrupted command still
# copies whatever output it produced (and always cleans up the temp file).
#   teeclip git log --oneline -20   # runs the command
#   some_command | teeclip          # tees piped input through
function teeclip {
    local tmp rc
    tmp=$(mktemp -t teeclip) || return
    {
        if (( $# )); then
            "$@" 2>&1 | tee "$tmp"; rc=$pipestatus[1]
        else
            tee "$tmp"; rc=$pipestatus[1]
        fi
    } always {
        pbcopy < "$tmp"
        print -u2 "📋 teeclip: copied $(wc -l < "$tmp" | tr -d ' ') lines to clipboard"
        rm -f "$tmp"
    }
    return $rc
}
alias tclip=teeclip

. "/Users/julien/.deno/env"

# Images
splitimg() {
  # Default values
  input=""
  splits=2
  do_print=false
  do_preview=false

  # Parse arguments
  while [[ $# -gt 0 ]]; do
    case "$1" in
      *.png|*.jpg|*.jpeg)
        input="$1"
        shift
        ;;
      --opti)
        do_optimisation=true
        shift
        ;;
      --split)
        splits="$2"
        shift 2
        ;;
      --print)
        do_print=true
        shift
        ;;
      --preview)
        do_preview=true
        shift
        ;;
      *)
        echo "Unknown option: $1"
        echo "Usage: splitimg <image.png> [--split N] [--print] [--preview]"
        return 1
        ;;
    esac
  done

  if [ -z "$input" ]; then
    echo "No input image provided."
    echo "Usage: splitimg <image.png> [--split N] [--print] [--preview]"
    return 1
  fi

  # Preview if requested
  if [ "$do_optimisation" = true ]; then
    optipng $input
  fi

  crop_width="$((100 / splits))"
  base="${input%.*}"
  output_pattern="${base}_split_%d.png"

  # Split using `magick`
  magick "$input" -crop "${crop_width}%x100%" +repage "$output_pattern"

  # Preview if requested
  if [ "$do_preview" = true ]; then
    open "${base}_split_"*.png
  fi

  # Print if requested then delete split files
  if [ "$do_print" = true ]; then
    echo "Merge splitted prints in a pdf and send to printer..."
    img2pdf \
      --pagesize A3 \
      --fit shrink \
      --border 0 \
      "${base}_split_"*.png \
    | lp -o media=A3 -o fit-to-page -o position=center -o sides=one-sided - && \
      rm "${base}_split_"*.png
  fi
}

alias printa3="lp -o media=A3 -o fit-to-page -o position=center -o sides=one-sided"
alias printa4="lp -o media=A4 -o fit-to-page -o position=center -o sides=one-sided"

# Suffix alias
alias -s html=open
alias note="cd ~/jcnote/notes && open -a Zed ~/jcnote/notes & gl & gctw &"

## Sequoia dev
alias ioa="~/lab-cli/sequoia/packages/cli/dist/sequoia"
