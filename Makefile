BATS ?= bats
SCRIPTS := scripts/build $(wildcard scripts/*.sh)

.PHONY: build test lint

build:
	scripts/build

test:
	$(BATS) tests

lint:
	shellcheck -x $(SCRIPTS)
