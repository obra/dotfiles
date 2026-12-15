#!/bin/sh
# test_stockyardd_plist.sh — the stockyardd LaunchAgent deploys to every Mac,
# but only hosts with ~/git/stockyard built run the daemon. Verify the plist is
# well-formed and stays quiet (clean exit, no respawn) where stockyardd is absent.
set -u
HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
. "$HERE/assert.sh"

PLIST="$HERE/../Library/LaunchAgents/com.fsck.stockyardd.plist"
TMP=$(mktempd)

# plist_get <key> — print a top-level plist value as JSON, or PARSE_ERROR.
plist_get() {
  python3 -I -c 'import json, plistlib, sys
try:
    p = plistlib.load(open(sys.argv[1], "rb"))
except Exception:
    print("PARSE_ERROR"); sys.exit()
print(json.dumps(p.get(sys.argv[2])))' "$PLIST" "$1"
}

# --- well-formed --------------------------------------------------------------
assert_eq '"com.fsck.stockyardd"' "$(plist_get Label)" "plist parses and has the stockyardd label"

# --- launchd respawns only after a failure, not a clean exit -----------------
assert_eq '{"SuccessfulExit": false}' "$(plist_get KeepAlive)" \
  "KeepAlive restarts only on unsuccessful exit"

# --- absent stockyardd: the command exits 0 without touching anything --------
# ProgramArguments is ["/bin/sh", "-c", <command>]; run <command> the same way.
cmd=$(plist_get ProgramArguments | python3 -I -c 'import json, sys
try:
    print(json.load(sys.stdin)[2])
except Exception:
    pass')
case "$cmd" in
  *'$HOME/git/stockyard/bin/stockyardd'*) assert_eq "runs" "runs" "command runs ~/git/stockyard/bin/stockyardd" ;;
  *) assert_eq "runs" "[$cmd]" "command runs ~/git/stockyard/bin/stockyardd" ;;
esac
HOME="$TMP" /bin/sh -c "$cmd"
assert_eq 0 $? "command exits 0 when ~/git/stockyard/bin/stockyardd is absent"
assert_eq "" "$(ls -A "$TMP")" "command creates nothing in \$HOME when stockyardd is absent"

rm -rf "$TMP"
printf 'RESULT run=%s failed=%s\n' "$TESTS_RUN" "$TESTS_FAILED"
