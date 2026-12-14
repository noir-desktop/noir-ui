BATS ?= bats
QML ?= $(shell command -v qml || echo /usr/lib/qt6/bin/qml)
SCRIPTS := scripts/build scripts/dev-link scripts/icons-add scripts/icons-normalize $(wildcard scripts/*.sh)

.PHONY: build test test-qml lint gallery-qml gallery-rust

build:
	scripts/build

test: test-qml
	$(BATS) tests

gallery-qml:
	@if command -v qs >/dev/null 2>&1; then qs -p gallery; else $(QML) gallery/main.qml; fi

gallery-rust:
	cd rust && cargo run --example gallery

test-qml:
	@if command -v qmltestrunner >/dev/null 2>&1; then QT_QPA_PLATFORM=offscreen qmltestrunner -input tests/qml; elif [ -x /usr/lib/qt6/bin/qmltestrunner ]; then QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/qml; else echo "qmltestrunner missing, skipping qml tests"; fi

lint:
	shellcheck -x $(SCRIPTS)
