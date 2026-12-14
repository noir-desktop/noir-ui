BATS ?= bats
SCRIPTS := scripts/build scripts/icons-normalize $(wildcard scripts/*.sh)

.PHONY: build test lint

build:
	scripts/build

test:
	$(BATS) tests

lint:
	shellcheck -x $(SCRIPTS)
