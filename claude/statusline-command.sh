#!/usr/bin/env bash
# Claude Code statusLine command — mirrors the nanotech Oh My Zsh theme
# PROMPT='%F{green}%2c%F{blue} [%f '
# RPROMPT='$(git_prompt_info) %F{blue}] %F{green}%D{%L:%M} %F{yellow}%D{%p}%f'

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')

# Replicate %2c: last 2 path components
short_path=$(echo "$cwd" | awk -F'/' '{
  n = NF
  if (n >= 2) print $(n-1) "/" $n
  else print $n
}')

# Git branch + dirty flag (skip optional locks)
git_branch=""
if git -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || git -C "$cwd" rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    dirty=""
    if ! git -C "$cwd" diff --quiet 2>/dev/null || ! git -C "$cwd" diff --cached --quiet 2>/dev/null; then
      dirty=" *"
    fi
    git_branch="${branch}${dirty}"
  fi
fi

# Time: hour:minute am/pm  (mirrors %D{%L:%M} %D{%p})
time_hm=$(date +"%l:%M" | tr -d ' ')
time_ampm=$(LC_TIME=C date +"%p" | tr '[:upper:]' '[:lower:]')

# Token usage percentage
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# --- Available width ---
# Claude Code exports COLUMNS as the full terminal width, but draws the status
# line inside its own horizontal padding: a line as wide as the terminal gets
# cut with an ellipsis. Reserve that margin.
margin=4
term_width="${COLUMNS:-0}"
case "$term_width" in ''|*[!0-9]*) term_width=0 ;; esac
if [ "$term_width" -eq 0 ]; then
  # No COLUMNS: read the pane size off the parent claude process's tty.
  ancestor=$PPID
  for _ in 1 2 3; do
    [ -z "$ancestor" ] || [ "$ancestor" = "0" ] || [ "$ancestor" = "1" ] && break
    tty_name=$(ps -o tty= -p "$ancestor" 2>/dev/null | tr -d ' ')
    if [ -n "$tty_name" ] && [ "$tty_name" != "??" ] && [ "$tty_name" != "?" ]; then
      # BSD stty takes -f, GNU stty takes -F.
      term_width=$( { stty -F "/dev/$tty_name" size 2>/dev/null || stty -f "/dev/$tty_name" size 2>/dev/null; } | awk '{print $2}')
      break
    fi
    ancestor=$(ps -o ppid= -p "$ancestor" 2>/dev/null | tr -d ' ')
  done
  case "$term_width" in ''|*[!0-9]*|0) term_width=80 ;; esac
fi
avail=$(( term_width - margin ))

# --- Left section: path [ branch ] time ---
# green=32, blue=34, yellow=33, reset=0
build_left() { # $1 = 1 to show the time
  if [ -n "$git_branch" ]; then
    left_plain="${short_path} [ ${git_branch} ]"
    left_colored=$(printf '\033[32m%s\033[34m [\033[0m \033[33m%s\033[34m ]\033[0m' "$short_path" "$git_branch")
  else
    left_plain="${short_path} [ ]"
    left_colored=$(printf '\033[32m%s\033[34m [ ]\033[0m' "$short_path")
  fi
  if [ "$1" = 1 ]; then
    left_plain="${left_plain} ${time_hm} ${time_ampm}"
    left_colored="${left_colored}$(printf ' \033[32m%s \033[33m%s\033[0m' "$time_hm" "$time_ampm")"
  fi
}

# --- Right section: percentage + progress bar ---
build_right() { # $1 = bar width, 0 for the percentage alone
  right_plain=""
  right_colored=""
  [ -z "$used_pct" ] && return
  # Round to nearest integer
  pct_int=$(LC_NUMERIC=C printf '%.0f' "$used_pct")
  right_plain="${pct_int}%"
  right_colored=$(printf '\033[35m%s%%\033[0m' "$pct_int")
  [ "$1" -eq 0 ] && return

  filled=$(( pct_int * $1 / 100 ))
  empty=$(( $1 - filled ))

  # Color: green <= 60%, yellow <= 85%, red > 85%
  if [ "$pct_int" -le 60 ]; then
    bar_color='\033[32m'   # green
  elif [ "$pct_int" -le 85 ]; then
    bar_color='\033[33m'   # yellow
  else
    bar_color='\033[31m'   # red
  fi

  # Not `tr ' ' '█'`: GNU tr works on bytes and emits only the first byte of
  # the character, which is invalid UTF-8.
  bar_filled=$(printf "%${filled}s" "")
  bar_filled=${bar_filled// /█}
  bar_empty=$(printf "%${empty}s" "")
  bar_empty=${bar_empty// /░}

  right_plain="${right_plain} [${bar_filled}${bar_empty}]"
  right_colored="${right_colored}$(printf ' \033[34m[\033[0m%s%s\033[34m]\033[0m' \
    "$(printf "${bar_color}%s\033[0m" "$bar_filled")" \
    "$(printf '\033[2m%s\033[0m' "$bar_empty")")"
}

# --- Pick the richest layout that fits, as "show_time:bar_width" ---
for layout in 1:10 1:5 0:5 0:0; do
  build_left "${layout%%:*}"
  build_right "${layout##*:}"
  pad=$(( avail - ${#left_plain} - ${#right_plain} ))
  [ "$pad" -ge 1 ] && break
done
[ "$pad" -lt 1 ] && pad=1

printf '%s%*s%s' "$left_colored" "$pad" "" "$right_colored"
