PROJECT = UR.xcodeproj
SCHEME  = UR
DEST    = platform=macOS
NOSIGN  = CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO

.PHONY: build run install test clean open generate

BUILD_DIR = $(shell xcodebuild -project $(PROJECT) -scheme $(SCHEME) -showBuildSettings $(NOSIGN) 2>/dev/null | awk -F' = ' '/^[[:space:]]+BUILT_PRODUCTS_DIR[[:space:]]/{print $$2; exit}')

build:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination "$(DEST)" build $(NOSIGN)

run: build
	open $(BUILD_DIR)/UR.app

install: build
	cp -Rf $(BUILD_DIR)/UR.app /Applications/

test:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination "$(DEST)" test $(NOSIGN)

clean:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) clean $(NOSIGN)

open:
	open $(PROJECT)

generate:
	xcodegen generate

lint:
	swiftlint
	swiftformat UR URTests --lint

format:
	swiftlint --fix
	swiftformat UR URTests
