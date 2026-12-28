#!/bin/sh
# CabCall's tests: its window run by a script with no screen, as a phone
# (CABBY_GUI_PHONE), on pretend calls and contacts (CABBY_CALLS:
# tests/store, copied afresh for each run, its times from now):
#
#   the recent calls grouped (Mum's three missed ones a line); one opened,
#   her number called; a line's green phone calls it back; the keypad's
#   5 6 finding Jo by name and a recent number with 56 in it, a number
#   typed and called; the contacts found by a name typed, one opened, and
#   unstarred; opened with a tel: link, the keypad with its number; the
#   colours, light, kept; and with no calls to read, its Allow.
#
#   tests/run.sh ./cabcall [where-to-put-the-pictures]
set -u
EXE=${1:-./cabcall}
case $EXE in /*) ;; *) EXE=$PWD/$EXE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
fails=0
fail() { echo "FAIL: $*"; echo "--- what it said"; cat "$WORK/out"; fails=$((fails + 1)); }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
said() { grep -qx -- "$1" "$WORK/out"; }
export CABCALL_TELL=1 LANG=C.UTF-8 SDL_VIDEO_DRIVER=${SDL_VIDEO_DRIVER:-offscreen}
export HOME="$WORK/home" XDG_CONFIG_HOME="$WORK/home/.config" XDG_DATA_HOME="$WORK/home/.local/share"
mkdir -p "$HOME"
# (the pretend calls, as they were, for a run: their times from now)
fresh() {
	rm -rf "$WORK/store"
	mkdir -p "$WORK/store"
	NOW=$(date +%s)
	awk -F'\t' -v now="$NOW" 'BEGIN { OFS = "\t" } { $3 = now - $3; print }' "$HERE/store/calls.tsv" >"$WORK/store/calls.tsv"
	cp "$HERE/store/contacts.tsv" "$WORK/store/contacts.tsv"
}
CALLS=$WORK/store/calls.tsv
run() { CABBY_CALLS=$WORK/store CABBY_GUI_PHONE=390x844 CABBY_GUI_SCRIPT="wait 100; $1 close" timeout 60 "$EXE" ${2:-} >"$WORK/out" 2>&1 || fail "the window: $1"; }
# (where things are, on a phone's 390 by 844: the tabs along the foot;
# the first line of the recent calls, and its green phone)
CONTACTS="200 790"; KEYPAD="330 790"

# the recent calls: five lines, Mum's three missed ones today one of them
fresh
run "$(shot recents)"
said "screen recents, lines 5, people 5" || fail "five lines (Mum's three missed calls, one), five people"
ok "the recent calls, grouped"

# Mum's line opened, her number called; a line's green phone calls it back
fresh
run "press 1 100 150; wait 50; $(shot person) press 1 72 300; wait 50; press 1 70 790; wait 50; press 1 333 242; wait 50;"
said "person Mum" || fail "Mum's line opened"
said "call 0400 111 222" || fail "Call: her number"
said "call 0412356678" || fail "the second line's green phone: its number"
[ "$(grep -c '	out	' "$CALLS")" = 3 ] || fail "two calls made, kept: $(cat "$CALLS")"
ok "a line opened, its person called; a line's phone, called back"

# the keypad: 5 6 finds Jo (by name) and a recent number; a number typed, called
fresh
run "press 1 $KEYPAD; wait 50; key 5; key 6; wait 50; $(shot keypad) key escape; key 0; key 4; key 2; key 2; key enter; wait 50;"
said "found 2 0498 765 432" || fail "5 6: Jo Lee first, and a recent number"
said "call 0422" || fail "0 4 2 2, Enter: called"
ok "the keypad: names and numbers found as it's typed; a number called"

# the contacts: found by a name typed, one opened and unstarred
fresh
run "press 1 $CONTACTS; wait 50; $(shot contacts) key s; key a; key m; wait 50; $(shot found) press 1 150 230; wait 50; press 1 348 44; wait 50;"
said "person Sam Carter" || fail "'sam' typed: Sam Carter found and opened"
said "unstarred Sam Carter" || fail "his star taken off"
grep -q "^3	Sam Carter	.*	0$" "$WORK/store/contacts.tsv" || fail "not a favourite now: $(cat "$WORK/store/contacts.tsv")"
ok "contacts found by name, opened, a favourite no more"

# a tel: link: the keypad, with its number
fresh
run "wait 50; $(shot dialled)" "tel:0412%20345%20678"
said "dial 0412345678" || fail "opened with tel:0412 345 678"
ok "a tel: link: its number on the keypad"

# the colours: light, kept
fresh
run "press 1 348 44; wait 50; press 1 250 160; wait 50; $(shot light)"
said "tap menu item 1" && grep -rqs light "$HOME/.config" || fail "light kept: $(ls -R "$HOME/.config" 2>/dev/null)"
ok "the colours, light, kept"

# no calls to read (a computer with none pretend): its Allow
CABBY_GUI_SCRIPT="wait 100; $(shot allow) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window, with no calls"
said "screen allow, lines 0, people 0" || fail "no calls: its Allow"
ok "no calls to read: its Allow"

[ "$fails" = 0 ] || { echo "$fails failed"; exit 1; }
echo "all passed"
