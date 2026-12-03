#!/bin/sh
# Checks scripts/deckmate-connect against a stand-in for Node in a temporary home
# folder. Runs nothing from Deckmate. Usage: sh tests/launcher-test.sh
set -u
root=$(cd "$(dirname "$0")/.." && pwd -P)
launcher="$root/scripts/deckmate-connect"
work=$(mktemp -d "${TMPDIR:-/tmp}/deckmate-connect-test.XXXXXX")
trap 'rm -rf "$work"' EXIT
failures=0
check() { if [ "$2" = 0 ]; then echo "PASS  $1"; else echo "FAIL  $1"; failures=$((failures + 1)); fi; }

home="$work/home with space"
app="$work/Deckmate Test.app/Contents/Resources"
conn="$work/state/mcp-claude-launches-v1/connection-active"
mkdir -p "$home" "$app/node/bin" "$app/claude-native" "$conn"
cat > "$app/node/bin/node" <<'EOF'
#!/bin/sh
printf 'args:'; for a in "$@"; do printf ' [%s]' "$a"; done; printf '\n'
printf 'stdin:'; cat; printf '\n'
EOF
chmod 755 "$app/node/bin/node"
: > "$app/claude-native/native-sdk-entry.mjs"; : > "$app/claude-native/native-hook-entry.mjs"
: > "$conn/claude-sdk.json"; : > "$conn/claude-hook.json"
pointer_dir="$home/Library/Application Support/Deckmate/claude-plugin"
write_pointer() {
  mkdir -p "$pointer_dir"
  printf '%s\n' "$1" "$app/node/bin/node" "$app/claude-native/native-sdk-entry.mjs" "$conn/claude-sdk.json" \
    "$app/claude-native/native-hook-entry.mjs" "$conn/claude-hook.json" "0b6f6a7e-8a1d-4c3e-9f2a-5d7c1e9b3a40" > "$pointer_dir/connection"
}

out=$(HOME="$home" "$launcher" sdk < /dev/null 2>&1); code=$?
[ $code = 1 ] && echo "$out" | grep -q "Deckmate is not connected"; check "no connection: the server stops with the connect message, status 1" $?
out=$(HOME="$home" "$launcher" hook < /dev/null 2>&1); code=$?
[ $code = 2 ] && echo "$out" | grep -q "Deckmate is not connected"; check "no connection: the hook blocks the call with the message, status 2" $?

write_pointer deckmate-claude-plugin-connection-v1
out=$(HOME="$home" "$launcher" sdk < /dev/null 2>&1); code=$?
[ $code = 0 ] && [ "$(echo "$out" | head -1)" = "args: [$app/claude-native/native-sdk-entry.mjs] [--native-config] [$conn/claude-sdk.json]" ]
check "connected: the server runs Deckmate's Node with the SDK entry and its configuration" $?
out=$(printf '{"tool":"x"}' | HOME="$home" "$launcher" hook 2>&1); code=$?
[ $code = 0 ] && echo "$out" | grep -qF "args: [$app/claude-native/native-hook-entry.mjs] [--native-config] [$conn/claude-hook.json]" \
  && echo "$out" | grep -qF 'stdin:{"tool":"x"}'
check "connected: the hook runs the hook entry and passes Claude's input through" $?

rm "$conn/claude-sdk.json"
out=$(HOME="$home" "$launcher" sdk < /dev/null 2>&1); code=$?
[ $code = 1 ] && echo "$out" | grep -q "Deckmate is not connected"; check "a connection that has ended: the connect message" $?
: > "$conn/claude-sdk.json"

write_pointer deckmate-claude-plugin-connection-v2
out=$(HOME="$home" "$launcher" sdk < /dev/null 2>&1); code=$?
[ $code = 1 ] && echo "$out" | grep -q "Update the Deckmate plugin"; check "a newer Deckmate's file asks to update the plugin" $?
write_pointer something-else
out=$(HOME="$home" "$launcher" hook < /dev/null 2>&1); code=$?
[ $code = 2 ] && echo "$out" | grep -q "Deckmate is not connected"; check "an unreadable file reads as not connected" $?

out=$(HOME="$home" "$launcher" other < /dev/null 2>&1); code=$?
[ $code = 2 ]; check "an unknown role is refused" $?

[ $failures = 0 ] && echo "ALL PASS" || echo "$failures FAILED"
exit $failures
