#!/usr/bin/env bash
# Deploy the mods in this repo to the headless server.
# Usage: ./deploy-mods.sh [--no-restart] [mod ...]
#   default mods: every directory under mods/
# Override with env vars: DEPLOY_HOST, REMOTE_MODS_DIR, SERVICE
set -euo pipefail

host="${DEPLOY_HOST:-mat@192.168.100.13}"
remote_mods_dir="${REMOTE_MODS_DIR:-.local/share/Ragnarok Offline/state/mods}"   # relative to the remote home
service="${SERVICE:-ragnarok-offline}"

restart=1
mods=()
for arg in "$@"; do
  case "$arg" in
    --no-restart) restart=0 ;;
    *) mods+=("$arg") ;;
  esac
done

cd "$(dirname "$0")"
if [ ${#mods[@]} -eq 0 ]; then
  for d in mods/*/; do mods+=("$(basename "$d")"); done
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for mod in "${mods[@]}"; do
  [ -d "mods/$mod" ] || { echo "no such mod: mods/$mod"; exit 1; }
  python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "mods/$mod/mod.json" \
    || { echo "invalid mod.json in $mod"; exit 1; }
  (cd mods && zip -qr "$tmp/$mod.zip" "$mod" -x '*.DS_Store')
  echo "packed $mod ($(du -h "$tmp/$mod.zip" | cut -f1)), version $(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "mods/$mod/mod.json")"
done

echo "uploading to $host ..."
scp -q "$tmp"/*.zip "$host:/tmp/"

# each ZIP holds the mod folder at its root; replace it whole so deleted files go away
# ssh joins its arguments into one remote command line, so quote each one (the mods dir has a space)
remote_args=$(printf ' %q' "$remote_mods_dir" "$restart" "$service" "${mods[@]}")
# shellcheck disable=SC2029
ssh "$host" "bash -s --$remote_args" <<'REMOTE'
set -euo pipefail
dir="$HOME/$1"; restart="$2"; service="$3"; shift 3
mkdir -p "$dir"
for mod in "$@"; do
  out=$(mktemp -d)
  unzip -q "/tmp/$mod.zip" -d "$out"
  rm -rf "${dir:?}/$mod"
  mv "$out/$mod" "$dir/$mod"
  rm -rf "$out" "/tmp/$mod.zip"
  echo "installed $mod"
done
if [ "$restart" = 1 ]; then
  export XDG_RUNTIME_DIR="/run/user/$(id -u)"
  systemctl --user restart "$service"
  echo "restarted $service"
else
  echo "restart to apply: systemctl --user restart $service"
fi
REMOTE

echo "done. Hard-refresh the browser (clear site data if items still show as Unknown)."
