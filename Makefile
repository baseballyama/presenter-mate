APP := build/PresenterMate.app
BIN := $(APP)/Contents/MacOS/PresenterMate
INSTALLED := /Applications/PresenterMate.app
AGENT := $(HOME)/Library/LaunchAgents/io.github.baseballyama.presenter-mate.plist

.PHONY: build run install uninstall clean
build: $(BIN)

$(BIN): $(wildcard Sources/*.swift) Info.plist Makefile
	mkdir -p $(dir $@)
	cp Info.plist $(APP)/Contents/Info.plist
	swiftc -O -swift-version 6 -target $(shell uname -m)-apple-macos13.0 Sources/*.swift -o $@
	codesign --force --sign - $(APP)

run: build
	open $(APP)

# ログイン時の起動は LaunchAgent が行う（次のログインから有効）
install: build
	rm -rf $(INSTALLED)
	ditto $(APP) $(INSTALLED)
	mkdir -p $(dir $(AGENT))
	cp LaunchAgent.plist $(AGENT)
	-pkill -x PresenterMate && sleep 1
	open $(INSTALLED)

uninstall:
	rm -f $(AGENT)
	rm -rf $(INSTALLED)
	-pkill -x PresenterMate

clean:
	rm -rf build
