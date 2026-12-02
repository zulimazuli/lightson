# stayup menu bar app — no Xcode project, just swiftc.
#   make          build build/stayup.app
#   make run      build and open it from build/
#   make install  copy to ~/Applications and open it
#   make icon     regenerate assets/icon.png (README preview)

APP         := build/stayup.app
CONTENTS    := $(APP)/Contents
BIN         := $(CONTENTS)/MacOS/stayup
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

build/make-icon: app/Sources/Eye.swift tools/icon/main.swift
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
	-pkill -x stayup
	open $(APP)

install: $(APP)
	-pkill -x stayup
	@mkdir -p $(INSTALL_DIR)
	rm -rf $(INSTALL_DIR)/stayup.app
	cp -R $(APP) $(INSTALL_DIR)/
	open $(INSTALL_DIR)/stayup.app

uninstall:
	-pkill -x stayup
	rm -rf $(INSTALL_DIR)/stayup.app

clean:
	rm -rf build
