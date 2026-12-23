SHELL := /bin/bash
SWIFT := xcrun swiftc -module-cache-path "$(CURDIR)/build/ModuleCache" -swift-version 5 -target arm64-apple-macos14.0
SOURCES := $(wildcard Sources/*.swift)
CORE := $(filter-out Sources/main.swift,$(SOURCES))
APP := build/Framelet.app

.PHONY: all test screenshots release
all: $(APP)/Contents/_CodeSignature/CodeResources

build:
	mkdir -p build

build/icon: Tools/main.swift Sources/Artwork.swift | build
	$(SWIFT) $^ -o $@

$(APP)/Contents/_CodeSignature/CodeResources: $(SOURCES) Resources/Info.plist build/icon Makefile Tools/sign.sh
	mkdir -p $(APP)/Contents/{MacOS,Resources}
	cp Resources/Info.plist $(APP)/Contents/
	$(SWIFT) -O $(SOURCES) -o $(APP)/Contents/MacOS/Framelet
	build/icon $(APP)/Contents/Resources/Framelet.icns
	bash Tools/sign.sh
	codesign --verify $(APP)

build/tests: Tests/main.swift $(CORE) | build
	$(SWIFT) $^ -o $@

test: build/tests
	build/tests

screenshots: build/tests
	build/tests --screenshots

release: all test
	bash Tools/package.sh
