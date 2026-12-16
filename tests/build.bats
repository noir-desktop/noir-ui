#!/usr/bin/env bats

# Every generated output is committed and matches a fresh build.

load test_helper

GENERATED=(
    "qml/Tokens.qml"
    "rust/src/css_tokens.rs"
    "rust/src/icons.rs"
    "rust/src/tokens.rs"
)

setup() {
    TEST_DIR="$(temp_make)"
}

teardown() {
    temp_del "$TEST_DIR"
}

@test "committed outputs match a fresh build" {
    run "$PROJECT_ROOT/scripts/build" "$TEST_DIR"
    assert_success

    local f
    for f in "${GENERATED[@]}"; do
        [ -f "$TEST_DIR/$f" ] || { echo "not built: $f"; return 1; }
        cmp -s "$TEST_DIR/$f" "$PROJECT_ROOT/$f" || {
            echo "out of date: $f (run make build)"
            return 1
        }
    done
}

@test "the build is deterministic" {
    "$PROJECT_ROOT/scripts/build" "$TEST_DIR/a"
    "$PROJECT_ROOT/scripts/build" "$TEST_DIR/b"
    diff -r "$TEST_DIR/a" "$TEST_DIR/b"
}

@test "the singleton exposes both variants and the motion values" {
    grep -q 'pragma Singleton' "$PROJECT_ROOT/qml/Tokens.qml"
    grep -q 'readonly property var dark' "$PROJECT_ROOT/qml/Tokens.qml"
    grep -q 'readonly property var light' "$PROJECT_ROOT/qml/Tokens.qml"
    grep -q 'readonly property int cascadeStepMs: 30' "$PROJECT_ROOT/qml/Tokens.qml"
    grep -q 'readonly property int radiusFrame: 26' "$PROJECT_ROOT/qml/Tokens.qml"
}

@test "qmldir lists every qml file" {
    local f base
    for f in "$PROJECT_ROOT"/qml/*.qml; do
        base="$(basename "$f")"
        grep -Eq "(^| )${base%.qml} 1.0 $base\$" "$PROJECT_ROOT/qml/qmldir" || {
            echo "missing qmldir line: $base"
            return 1
        }
    done
}
