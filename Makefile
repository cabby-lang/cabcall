# CabCall: a phone's calls, in Cabby.
#
#   make            cabcall, compiled (on a computer: pretend calls, from
#                   $CABBY_CALLS; the calls library says how)
#   make check      type- and ownership-check it, and its style
#   make test       its tests (tests/run.sh): its window run by a script with
#                   no screen, on pretend calls
#   make apk        cabcall.apk, the Android app (Cabby's android/README.md
#                   says what that needs)
#   make install    into $(PREFIX)/bin, with a .desktop file
#   make uninstall  takes them out again
#
# Needs Cabby 1.122.0 or newer (the calls library).

CABBY   ?= cabby
PREFIX  ?= /usr/local
SOURCES := $(wildcard src/*.cby)

all: cabcall

cabcall: $(SOURCES)
	$(CABBY) -c src/cabcall.cby -o $@

apk: cabcall.apk

cabcall.apk: $(SOURCES)
	$(CABBY) -c src/cabcall.cby --android --app-name CabCall --app-id org.cabby.cabcall --app-dialer -o $@

check:
	$(CABBY) --check src/cabcall.cby
	$(CABBY) --style $(SOURCES)

test: cabcall
	tests/run.sh ./cabcall

install: cabcall
	install -d $(DESTDIR)$(PREFIX)/bin $(DESTDIR)$(PREFIX)/share/applications $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps
	install -m 755 cabcall $(DESTDIR)$(PREFIX)/bin/cabcall
	install -m 644 cabcall.desktop $(DESTDIR)$(PREFIX)/share/applications/cabcall.desktop
	install -m 644 data/cabcall.svg $(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabcall.svg

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/bin/cabcall $(DESTDIR)$(PREFIX)/share/applications/cabcall.desktop \
		$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/cabcall.svg

.PHONY: all apk check test install uninstall clean

clean:
	rm -f cabcall cabcall.apk
	rm -rf shots

# A newer Cabby: the programs built again with it. Each carries Cabby's
# runtime inside it, so a fix in Cabby (a library's, the gui's) reaches a
# program only when it's built again, not when only Cabby is.
CABBY_BUILT := $(firstword $(shell command -v $(CABBY) 2>/dev/null))
cabcall cabcall.apk: $(CABBY_BUILT)
