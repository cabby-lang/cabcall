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

# its own call screen (as the phone's default phone app, Android's calls
# handed to it; pretend ones here, $CABBY_CALLS/call, what's done noted in
# $CABBY_CALLS/done): a call ringing, answered; one going, muted, on the
# speaker, two keys pressed, hung up; one ringing, declined
fresh
printf 'ringing\t0400111222\tAnna Lee\t0\t0\t0\t1\t\t\n' >"$WORK/store/call"
run "wait 300; $(shot ringing) press 1 295 741; wait 100"
said "call ringing 0400111222" || fail "a call ringing: its screen"
grep -qx "incall answer" "$WORK/store/done" || fail "Answer: answered ($(cat "$WORK/store/done" 2>/dev/null))"
rm -f "$WORK/store/done"
printf 'active\t0400111222\tAnna Lee\t%s\t0\t0\t1\t\t\n' "$(( $(date +%s) * 1000 - 65000 ))" >"$WORK/store/call"
run "wait 300; $(shot in-call) press 1 75 473; press 1 314 473; press 1 195 473; wait 100; $(shot call-keys) key 1; key 2; key escape; wait 100; press 1 195 741; wait 100"
[ "$(cat "$WORK/store/done" 2>/dev/null | paste -sd,)" = "incall mute 1,incall speaker 1,incall key 1,incall key 2,incall hang up" ] || fail "a call: muted, the speaker, two keys, hung up ($(cat "$WORK/store/done" 2>/dev/null | paste -sd,))"
rm -f "$WORK/store/done"
printf 'ringing\t0499888777\t\t0\t0\t0\t0\t\t\n' >"$WORK/store/call"
run "wait 300; press 1 95 741; wait 100"
grep -qx "incall decline" "$WORK/store/done" || fail "Decline: declined ($(cat "$WORK/store/done" 2>/dev/null))"
rm -f "$WORK/store/call" "$WORK/store/done"
ok "its own call screen: answered, muted, the speaker, keys, hung up, declined"

# a computer's mouse wheel: the recent calls, many, scrolled down
fresh
for i in $(seq 10 49); do printf '04000000%02d\tin\t%s\t60\n' "$i" "$((NOW - 100000 - i * 600))" >>"$CALLS"; done
run "wheel 1 200 400 -3; wait 50"
grep -q "^scrolled 180" "$WORK/out" || fail "the wheel down three steps: the calls scrolled ($(grep scrolled "$WORK/out"))"
ok "a computer's mouse wheel scrolls the calls"

# no calls to read (a computer with none pretend, and no phone linked): Link your phone
CABBY_GUI_SCRIPT="wait 100; $(shot allow) close" timeout 60 "$EXE" >"$WORK/out" 2>&1 || fail "the window, with no calls"
said "screen link, lines 0, people 0" || fail "no calls: Link your phone"
ok "no calls to read: Link your phone"

# on a computer, with no pretend calls: a phone linked over the Wi-Fi (a
# pretend one here, on 127.0.0.1), its address and code typed; then its
# calls, one made on it, and it ringing shown
if python3 -c "import cryptography" 2>/dev/null; then
	python3 "$HERE/fakephone.py" 123456789 "$WORK/phone.log" "$WORK/ring" &
	PHONE=$!
	sleep 1
	(unset CABBY_CALLS; CABBY_GUI_SCRIPT="wait 100; $(shot link) text 127.0.0.1; key tab; text 123456789; key enter; wait 100; $(shot linked) close" timeout 60 "$EXE" >"$WORK/out" 2>&1) || fail "linking: the window"
	said "screen link, lines 0, people 0" || fail "linking: a computer with no phone linked starts at Link your phone"
	said "join: linked to Fake Phone" || fail "linking: address and code typed, linked"
	(unset CABBY_CALLS; CABBY_GUI_SCRIPT="wait 100; key enter; wait 100; close" timeout 60 "$EXE" tel:0400555666 >"$WORK/out" 2>&1) || fail "linked: the window"
	said "screen recents, lines 2, people 1" || fail "linked: the phone's calls and contacts ($(head -2 "$WORK/out"))"
	grep -q "^calls place	0400555666" "$WORK/phone.log" || fail "linked: a call made on the phone ($(tail -3 "$WORK/phone.log"))"
	(sleep 2; touch "$WORK/ring"; sleep 3; rm -f "$WORK/ring") &
	(unset CABBY_CALLS; CABBY_GUI_SCRIPT="wait 100; pause 3000; wait 1500; $(shot ringing) pause 2500; wait 1500; close" timeout 60 "$EXE" >"$WORK/out" 2>&1) || fail "ringing: the window"
	said "ringing Anna" || fail "ringing: Anna calling the phone, shown"
	said "ringing stopped" || fail "ringing: it stopped, the card gone"
	kill $PHONE 2>/dev/null
	ok "on a computer: a phone linked, its calls read, one made on it, it ringing shown"
else
	echo "skip a phone linked (python3's cryptography isn't here, for a pretend phone)"
fi

[ "$fails" = 0 ] || { echo "$fails failed"; exit 1; }
echo "all passed"
