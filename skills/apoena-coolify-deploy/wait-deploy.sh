#!/usr/bin/env bash
# Usage: wait-deploy.sh <app-uuid> <deployment-uuid>
# Sleeps for the app's usual deploy time (median of its last finished deploys), then checks.
# Exit 0 finished, 1 failed/cancelled (prints the last log lines), 2 still running past 2x the usual time.
set -u
APP=$1 D=$2
[ -n "${COOLIFY_API_TOKEN:-}" ] || source ~/.dotfiles/zsh/private.zsh 2>/dev/null
API=https://platform.apoena.dev/api/v1
AUTH="Authorization: Bearer $COOLIFY_API_TOKEN"
TS='sub("\\.[0-9]+Z$"; "Z") | fromdate'
get() { curl -fsS -H "$AUTH" "$API/$1"; }

USUAL=$(get "deployments/applications/$APP?take=6" | jq "[.deployments[] | select(.status == \"finished\" and .finished_at != null) | (.finished_at | $TS) - (.created_at | $TS)] | sort | if length == 0 then 120 else .[length / 2 | floor] end") || USUAL=120
START=$(get "deployments/$D" | jq ".created_at | $TS") || START=$(date +%s)
LIMIT=$(( 2 * USUAL > 600 ? 2 * USUAL : 600 ))
WAKE=$(( START + USUAL )) NOW=$(date +%s)
[ "$WAKE" -gt "$NOW" ] && sleep $(( WAKE - NOW ))

while :; do
  R=$(get "deployments/$D" || echo '{}')
  S=$(jq -r '.status // "curl-error"' <<<"$R")
  case $S in
    finished)
      echo "deploy finished in $(( $(jq ".finished_at | $TS" <<<"$R") - START ))s (usual ${USUAL}s)"
      exit 0 ;;
    failed|error|cancelled*)
      echo "deploy $S"
      jq -r '.logs | fromjson | .[] | select(.hidden | not) | .output' <<<"$R" | tail -15
      exit 1 ;;
  esac
  if [ $(( $(date +%s) - START )) -ge "$LIMIT" ]; then
    echo "deploy still $S after $(( $(date +%s) - START ))s (usual ${USUAL}s): stuck"
    exit 2
  fi
  sleep 15
done
