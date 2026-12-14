#!/usr/bin/env bats

# dev-link points an app checkout at this checkout's qml and back.

load test_helper

setup() {
    APP="$(temp_make)"
    mkdir -p "$APP/shell"
    mkdir -p "$APP/vendor/noir-ui"
    ln -s "$APP/vendor/noir-ui" "$APP/shell/ui"
}

teardown() {
    temp_del "$APP"
}

@test "dev-link: on pins the link and points it at this checkout" {
    run "$PROJECT_ROOT/scripts/dev-link" "$APP" on
    assert_success
    [ -L "$APP/shell/ui.pin" ]
    [ "$(readlink "$APP/shell/ui")" = "$PROJECT_ROOT/qml" ]
}

@test "dev-link: off restores the pinned link" {
    "$PROJECT_ROOT/scripts/dev-link" "$APP" on
    run "$PROJECT_ROOT/scripts/dev-link" "$APP" off
    assert_success
    [ "$(readlink "$APP/shell/ui")" = "$APP/vendor/noir-ui" ]
    [ ! -e "$APP/shell/ui.pin" ]
}

@test "dev-link: a second on without off fails and changes nothing" {
    "$PROJECT_ROOT/scripts/dev-link" "$APP" on
    run "$PROJECT_ROOT/scripts/dev-link" "$APP" on
    [ "$status" -ne 0 ]
    [ "$(readlink "$APP/shell/ui")" = "$PROJECT_ROOT/qml" ]
}

@test "dev-link: off without a pin fails and changes nothing" {
    run "$PROJECT_ROOT/scripts/dev-link" "$APP" off
    [ "$status" -ne 0 ]
    [ "$(readlink "$APP/shell/ui")" = "$APP/vendor/noir-ui" ]
}
