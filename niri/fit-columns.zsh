# Sourced by balance and resize.
# fit_columns <window id> <percent>...: sets one window per column to its share of the width.
# An app with a minimum width can refuse its share. niri doesn't report minimums, so this looks
# for the columns that stayed wider than asked and splits what they leave between the others.
gap=10  # `gaps` in niri's layout

tile_width() {
  niri msg --json windows | jq --argjson id "$1" '.[] | select(.id == $id) | .layout.tile_size[0]'
}

fit_columns() {
  local -A want=("$@") got=()
  local -a free=() refused
  local id full total left=100.0 asked try

  for id full in "$@"; do free+=($id); done

  while (( $#free )); do
    asked=0
    for id in $free; do (( asked += want[$id] )); done
    for id in $free; do
      want[$id]=$(( want[$id] * left / asked ))
      niri msg action set-window-width --id "$id" "${want[$id]}%"
    done

    # Apps take a moment to redraw: only one still too wide after 300 ms has refused.
    for try in {1..10}; do
      sleep 0.03
      for id in $free; do got[$id]=$(( $(tile_width "$id") + gap )); done
      # The whole width, according to the columns that took their share.
      if (( left == 100 )); then
        total=1e9
        for id in $free; do
          full=$(( got[$id] * 100 / want[$id] ))
          (( full < total )) && total=$full
        done
      fi
      refused=()
      for id in $free; do
        (( got[$id] > total * want[$id] / 100 + 3 )) && refused+=($id)
      done
      (( $#refused )) || return 0
    done

    for id in $refused; do (( left -= got[$id] * 100 / total )); done
    (( left > 0 )) || return 0
    free=(${free:|refused})
  done
}
