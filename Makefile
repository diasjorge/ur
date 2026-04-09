PROJECT = UR.xcodeproj
SCHEME  = UR
DEST    = platform=macOS
NOSIGN  = CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO

.PHONY: build test clean open generate

build:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -destination "$(DEST)" build $(NOSIGN)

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
