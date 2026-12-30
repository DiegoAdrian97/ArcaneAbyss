#!/bin/bash
set -eu
cd "$(dirname "$0")/../.."
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/src/multiplayer" "$stage/tests/coop"
cp src/multiplayer/{party,invite,link,rendezvous}.gd "$stage/src/multiplayer/"
cp tests/coop/party_loopback.gd "$stage/tests/coop/"
cd "$stage"
echo config_version=5 > project.godot
for n in host a b c; do
  godot --headless --max-fps 60 --path . --script tests/coop/party_loopback.gd -- "$n" > "$n.log" 2>&1 &
  sleep .25
done
wait
cat *.log
for file in *.log; do grep -q '^PASS' "$file"; done
! grep -q ERROR *.log
