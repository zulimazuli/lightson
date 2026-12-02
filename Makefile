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

.PHONY: all run install uninstall icon clean

all: $(APP)

$(APP): $(BIN) $(ICNS) $(PLIST)
	codesign --force --sign - $(APP)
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
