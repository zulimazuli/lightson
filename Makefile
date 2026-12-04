# LightsOn menu bar app — no Xcode project, just swiftc.
#   make          build build/LightsOn.app
#   make run      build and open it from build/
#   make install  copy to ~/Applications and open it
#   make icon     regenerate assets/icon.png (README preview)

APP         := build/LightsOn.app
CONTENTS    := $(APP)/Contents
BIN         := $(CONTENTS)/MacOS/lightson
ICNS        := $(CONTENTS)/Resources/AppIcon.icns
PLIST       := $(CONTENTS)/Info.plist
SOURCES     := $(wildcard app/Sources/*.swift)
SWIFTC      := xcrun swiftc -swift-version 5 -O -target arm64-apple-macos13.0
INSTALL_DIR := $(HOME)/Applications

# Sign with a real identity when one exists: macOS then keeps the Accessibility
# grant across rebuilds. Ad-hoc ("-") gives every build a new identity, so the
# grant is lost. Override with `make SIGN_ID="Apple Development: …"`.
SIGN_ID     ?= $(shell security find-identity -v -p codesigning 2>/dev/null \
                 | awk -F'"' '/Apple Development|Developer ID Application/ {print $$2; exit}')
SIGN_ID     := $(or $(SIGN_ID),-)

.PHONY: all run install uninstall icon clean

all: $(APP)

$(APP): $(BIN) $(ICNS) $(PLIST)
	codesign --force --sign "$(SIGN_ID)" $(APP)
	@touch $(APP)

$(BIN): $(SOURCES)
	@mkdir -p $(dir $@)
	$(SWIFTC) $(SOURCES) -o $@

$(PLIST): app/Info.plist
	@mkdir -p $(dir $@)
	cp $< $@

build/make-icon: app/Sources/Glyph.swift tools/icon/main.swift
	@mkdir -p build
	$(SWIFTC) $^ -o $@

$(ICNS): build/make-icon
	@rm -rf build/AppIcon.iconset
	build/make-icon build/AppIcon.iconset
	@mkdir -p $(dir $@)
	iconutil -c icns build/AppIcon.iconset -o $@

icon: build/make-icon
	@mkdir -p assets
	build/make-icon build/AppIcon.iconset assets/icon.png

run: $(APP)
	-pkill -x lightson
	open $(APP)

install: $(APP)
	-pkill -x lightson
	@mkdir -p $(INSTALL_DIR)
	rm -rf $(INSTALL_DIR)/LightsOn.app
	cp -R $(APP) $(INSTALL_DIR)/
	open $(INSTALL_DIR)/LightsOn.app

uninstall:
	-pkill -x lightson
	rm -rf $(INSTALL_DIR)/LightsOn.app

clean:
	rm -rf build
