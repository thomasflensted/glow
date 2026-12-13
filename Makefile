APP := build/Glow.app
# The first code-signing identity keeps the app's identity stable across builds, so macOS
# remembers the local network permission. Falls back to ad-hoc signing.
SIGN_ID ?= $(or $(shell security find-identity -v -p codesigning | awk 'NR==1 && /"/ {print $$2}'),-)

.PHONY: app run install test clean

app:
	swift build -c release
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp .build/release/Glow $(APP)/Contents/MacOS/Glow
	cp Icon/Glow.icns $(APP)/Contents/Resources/Glow.icns
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	codesign --force --sign "$(SIGN_ID)" $(APP)

run: app
	open $(APP)

install: app
	pkill -x Glow || true
	rm -rf /Applications/Glow.app
	cp -R $(APP) /Applications/Glow.app
	open /Applications/Glow.app

test:
	swift test

clean:
	rm -rf .build build
