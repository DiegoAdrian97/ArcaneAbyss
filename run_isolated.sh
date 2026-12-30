set -eu
cd "$(dirname "$0")"
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/src/multiplayer" "$stage/tests"
cp src/multiplayer/party.gd "$stage/src/multiplayer/"
cp tests/party_loopback.gd "$stage/tests/"
cd "$stage"
echo config_version=5 > project.godot
for n in host a b c; do
  godot --headless --max-fps 60 --path . --script tests/party_loopback.gd -- "$n" > "$n.log" 2>&1 &
  sleep .25
done
wait
cat *.log
for file in *.log; do grep -q '^PASS' "$file"; done
! grep -q ERROR *.log
