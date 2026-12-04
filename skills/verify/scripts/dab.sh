#!/usr/bin/env bash
# Manage one shared, read-only Data API builder instance per project and environment.
#
#   dab.sh up|status|restart|down <project> <env>
#
# Reads from the project's pack:
#   ~/.config/lyc-env/<project>/dab/dab-config.json   pinned config (read-only entities)
#   ~/.config/lyc-env/<project>/dab/<env>.env          DAB_PORT=<port> and DAB_SQL_CONNECTION_STRING=<secret>
# Writes state to ~/.local/state/lyc-env/<project>/dab-<env>.{pid,log}.
# Prints no secrets.
set -euo pipefail

usage() { echo "usage: dab.sh up|status|restart|down <project> <env>" >&2; exit 2; }
[[ $# -eq 3 ]] || usage
cmd=$1 project=$2 env=$3
case $env in dev|qat) ;; *) echo "dab.sh: only dev and qat are allowed, got '$env'" >&2; exit 2 ;; esac

pack="$HOME/.config/lyc-env/$project/dab"
state="$HOME/.local/state/lyc-env/$project"
config="$pack/dab-config.json"
envfile="$pack/$env.env"
pidfile="$state/dab-$env.pid"
logfile="$state/dab-$env.log"

port() {
  [[ -f $envfile ]] || { echo "dab.sh: missing $envfile (run /setup-verify)" >&2; exit 1; }
  local p
  p=$(sed -n 's/^DAB_PORT=//p' "$envfile")
  [[ -n $p ]] || { echo "dab.sh: DAB_PORT not set in $envfile" >&2; exit 1; }
  echo "$p"
}

answering() { curl -s -o /dev/null -m 3 "http://localhost:$1/" ; }

ours() {
  [[ -f $pidfile ]] || return 1
  local pid
  pid=$(cat "$pidfile")
  ps -p "$pid" -o command= 2>/dev/null | grep -q 'dab\|Azure.DataApiBuilder'
}

status() {
  local p
  p=$(port)
  if answering "$p"; then
    if ours; then echo "up: $project $env on port $p (pid $(cat "$pidfile"))"
    else echo "up: $project $env on port $p (started outside dab.sh)"; fi
    return 0
  fi
  echo "down: $project $env (port $p)"
  return 1
}

up() {
  local p dab
  p=$(port)
  if answering "$p"; then status; return 0; fi
  [[ -f $config ]] || { echo "dab.sh: missing $config (run /setup-verify)" >&2; exit 1; }
  dab=$(command -v dab || echo "$HOME/.dotnet/tools/dab")
  [[ -x $dab ]] || { echo "dab.sh: dab CLI not found (dotnet tool install --global Microsoft.DataApiBuilder)" >&2; exit 1; }
  mkdir -p "$state"
  (
    set -a; source "$envfile"; set +a
    export ASPNETCORE_URLS="http://localhost:$p"
    cd "$pack"
    nohup "$dab" start -c "$config" >"$logfile" 2>&1 &
    echo $! >"$pidfile"
  )
  for _ in $(seq 1 60); do
    if answering "$p"; then status; return 0; fi
    if ! ours; then break; fi
    sleep 1
  done
  echo "dab.sh: $project $env did not come up; last log lines:" >&2
  tail -n 20 "$logfile" | grep -vi 'password\|connection string\|Server=' >&2 || true
  exit 1
}

down() {
  if ours; then
    local p
    p=$(port)
    kill "$(cat "$pidfile")"
    rm -f "$pidfile"
    for _ in $(seq 1 15); do answering "$p" || break; sleep 1; done
    echo "stopped: $project $env"
  else
    echo "dab.sh: no instance started by dab.sh for $project $env; leaving any other process alone" >&2
  fi
}

case $cmd in
  up) up ;;
  status) status ;;
  restart) down || true; up ;;
  down) down ;;
  *) usage ;;
esac
