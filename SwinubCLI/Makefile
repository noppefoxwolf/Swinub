PREFIX ?= $(HOME)/.local
BINDIR ?= $(PREFIX)/bin
BINARY_NAME ?= swinub
BUILD_DIR := .build/release

.PHONY: build install uninstall

build:
	swift build -c release

install: build
	install -d "$(BINDIR)"
	install -m 755 "$(BUILD_DIR)/swinub-cli" "$(BINDIR)/$(BINARY_NAME)"

uninstall:
	rm -f "$(BINDIR)/$(BINARY_NAME)"
