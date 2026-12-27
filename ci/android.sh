#!/bin/bash
# CabCall on Android, in the emulator (CI's android job): installed, its
# permissions given (as a person would, when it asks), a contact and a
# missed call from them put in the phone's own stores; started (its test
# hook, CABCALL_TELL, saying what it does): the call listed, with the
# contact's name; the keypad, a number typed (the phone's keys) and
# called, Android's own call screen taking it. Its screens shown in the
# log as text (by Cabby's tests/android/look.py), and checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cabcall
APK=cabcall.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
for p in READ_CALL_LOG CALL_PHONE READ_CONTACTS WRITE_CONTACTS; do
	adb shell pm grant "$PKG" "android.permission.$p" || true
done
# (a contact, and a missed call from them, a minute ago)
adb shell content insert --uri content://com.android.contacts/raw_contacts --bind account_type:n: --bind account_name:n:
RAW=$(adb shell content query --uri content://com.android.contacts/raw_contacts --projection _id | tail -1 | sed 's/.*_id=\([0-9]*\).*/\1/' | tr -d '\r')
adb shell content insert --uri content://com.android.contacts/data --bind raw_contact_id:i:"$RAW" \
	--bind mimetype:s:vnd.android.cursor.item/name --bind data1:s:"Ava Guitar"
adb shell content insert --uri content://com.android.contacts/data --bind raw_contact_id:i:"$RAW" \
	--bind mimetype:s:vnd.android.cursor.item/phone_v2 --bind data1:s:5551234 --bind data2:i:2
NOW=$(( $(date +%s) * 1000 - 60000 ))
adb shell content insert --uri content://call_log/calls --bind number:s:5551234 --bind type:i:3 \
	--bind date:l:"$NOW" --bind duration:l:0 --bind new:i:1
echo "--- the call log: $(adb shell content query --uri content://call_log/calls --projection number:type | tr '\r\n' '  ')"
adb logcat -c
adb shell am start -W -n "$PKG/org.cabby.app.CabbyActivity" -e CABCALL_TELL 1
sleep 12
adb exec-out screencap -p > shots/android-recents.png
echo "--- the recent calls"
python3 "$LOOK" shots/android-recents.png || true
# the keypad (its tab: two thirds of the way along the foot), a number
# typed with the phone's keys and called (Enter): Android's call screen
read -r W H < <(adb shell wm size | sed 's/.*: \([0-9]*\)x\([0-9]*\).*/\1 \2/' | tr -d '\r')
adb shell input tap $((W * 82 / 100)) $((H - H * 50 / 844))
sleep 2
adb shell input text "5550100"
sleep 2
adb exec-out screencap -p > shots/android-keypad.png
echo "--- the keypad"
python3 "$LOOK" shots/android-keypad.png || true
adb shell input keyevent KEYCODE_ENTER
sleep 6
adb exec-out screencap -p > shots/android-calling.png
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG|AndroidRuntime| F DEBUG" shots/android-logcat.txt | grep -v "glBind" | tail -40
adb shell input keyevent KEYCODE_ENDCALL || true
fail=0
for want in "screen recents, lines [1-9]" "screen keypad" "call 5550100"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
# (the contact's name on the missed call's line: looked up from its number)
grep -qE " cabby +: screen recents, lines [1-9], people [1-9]" shots/android-logcat.txt && echo "ok: the contact read" || { echo "MISSING: the contact read"; fail=1; }
exit $fail
