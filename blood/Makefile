PREFIX ?= $(HOME)/.local
SHARE = $(PREFIX)/share/vicinae-blood
UNITS = $(HOME)/.config/systemd/user

.PHONY: build check assets appimage install uninstall clean

build:
	blood build vicinae.main -o vicinae
	$(MAKE) assets DEST=share

check:
	blood check
	blood test

# Icons and themes come from the C++ tree, so both launchers stay in step. assets/icons redraws
# the few that need SVG masks.
assets:
	mkdir -p $(DEST)/icons $(DEST)/themes
	cp ../src/server/icons/*.svg $(DEST)/icons/
	cp assets/icons/*.svg $(DEST)/icons/
	cp ../extra/themes/*.toml $(DEST)/themes/
	cp assets/glyphs.tsv $(DEST)/

install: build
	install -Dm755 vicinae $(PREFIX)/bin/vicinae-blood
	$(MAKE) assets DEST=$(SHARE)
	mkdir -p $(UNITS)
	sed 's|@BIN@|$(PREFIX)/bin/vicinae-blood|' assets/vicinae-blood.service > $(UNITS)/vicinae-blood.service

appimage: build
	tools/appimage.sh

uninstall:
	rm -f $(PREFIX)/bin/vicinae-blood $(UNITS)/vicinae-blood.service
	rm -rf $(SHARE)

clean:
	rm -rf vicinae share vicinae-blood-x86_64.AppImage
