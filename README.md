# CabCall

A phone's calls and contacts, in Cabpatch's look, written in
[Cabby](https://github.com/cabby-lang/cabby) (its `calls` library).

- **Recents:** the calls made and taken, newest first, with the days
  between them.
  - Several calls in a row from one number, of one kind, on one day, are
    one line, with how many (Mum (3)).
  - Missed calls are in red.
  - The green phone calls back, and the line opens the person.
- **Contacts:**
  - a box to find people by name or number;
  - your favourites (starred) as big tiles at the top;
  - everyone else, A to Z.
- **Keypad:** the number typed, with the contacts and recent numbers it
  finds as you type, by number or by name (5 6 finds "Jo"). The green
  button calls; with nothing typed, it brings back the last number you
  called.
- **A person:**
  - their photo, name and star (tap it to make them a favourite);
  - Call, Message (in your messages app) and Edit (Android's own contact
    editor), or Add to contacts for a number that isn't one;
  - each of their numbers;
  - their recent calls.

Everything is big for a phone, with nothing to tap smaller than 48
points. The menu (top right) has the colours (dark, light or the
desktop's), and on a phone, Make CabCall the phone app.

It's a companion to the phone's own phone app: a call made goes to
Android's own call screen, so CabCall works without being the default.
It's offered for `tel:` links and the phone's Call button, opening on
the keypad with the number typed. The first time, it asks to read your
calls, make calls, and read and star your contacts.

On a computer there are no calls, but pretend ones, to try it:
`CABBY_CALLS=tests/store ./cabcall` (the calls library says how).
Working on the desktop too, with a phone's calls, is planned.

## Building

Needs Cabby 1.130.0 or newer (notifications that do something).

## Its own call screen

In the menu, **Make CabCall the phone app** makes it your phone's default
phone app (Android asks). Android then hands every call to CabCall and
shows no call screen of its own: a call ringing comes up full screen, over
the lock screen too, with **Decline** and **Answer** (also on its
notification); a call going on shows who and how long, with **Mute**,
**Keypad** (for "press 1 for…" menus), **Speaker**, **Hold** and **Swap**
(with two calls), and a big **Hang up**. Held to your ear, the screen goes
off. Choosing Android's own phone app again (Settings → Apps → Default
apps) puts its call screen back.

## On a computer

CabCall on a computer shows your phone's calls and contacts, over your
Wi-Fi: link it once (on the phone, open CabMessage, tap ⋯, then **Link a
computer**, and type the address and code it shows). Then a call clicked
on the computer is made on the phone, and while the phone rings, who's
calling shows on the computer (and in a notification). Linking CabMessage
or CabCall links both. **Unlink**, in the menu, ends it. To hear of calls with CabCall closed, turn on **Tell me of texts and
calls when closed** in CabMessage's ⋯ (on the computer). The ringing
notification has **Decline**, which turns the call down on the phone
(when CabCall is the phone's phone app).

```sh
make            # cabcall (on a computer: pretend calls)
make test       # its tests: its window run by a script, on pretend calls
make apk        # cabcall.apk, the Android app
```

Made by Thomas Paul Whalan, with Cabby.
