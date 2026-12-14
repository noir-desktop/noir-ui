#!/usr/bin/env bash
# Shared helpers for the bats suites. Loaded with `load test_helper`.

PROJECT_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
export PROJECT_ROOT
export PALETTE="$PROJECT_ROOT/tokens/palette.json"
export SYNTAX="$PROJECT_ROOT/tokens/syntax.json"

temp_make() {
    mktemp -d "${BATS_TMPDIR:-/tmp}/noir-ui-test.XXXXXX"
}

temp_del() {
    [ -n "${1:-}" ] && rm -rf "$1"
}

assert_success() {
    if [ "$status" -ne 0 ]; then
        echo "expected success, got status $status"
        echo "output: $output"
        return 1
    fi
}

assert_failure() {
    if [ "$status" -eq 0 ]; then
        echo "expected failure, got success"
        echo "output: $output"
        return 1
    fi
}

# Palette color by path, e.g. `pal dark accent.primary`.
pal() {
    jq -r --arg v "$1" --arg p "$2" '.variants[$v] | getpath($p | split("."))' "$PALETTE"
}

# "#RRGGBB" -> "[r,g,b]" (compact JSON), as Chrome themes expect.
rgb() {
    local hex="${1#\#}"
    printf '[%d,%d,%d]' "0x${hex:0:2}" "0x${hex:2:2}" "0x${hex:4:2}"
}

# "#RRGGBB" -> "r g b" as 0..1 reals, for ports that store components.
srgb() {
    local hex="${1#\#}"
    jq -rn --argjson r "$((16#${hex:0:2}))" --argjson g "$((16#${hex:2:2}))" --argjson b "$((16#${hex:4:2}))" \
        '"\($r / 255) \($g / 255) \($b / 255)"'
}
