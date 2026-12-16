#!/usr/bin/env bats

# Every Behavior block under qml/ uses an Ease preset, explicit easing, or Reveal.

load test_helper

audit_file() {
    local file="$1"
    awk '
        /Behavior on / {
            in_behavior = 1
            start_line = NR
            found = 0
            next
        }
        in_behavior {
            if ($0 ~ /(Ease|easing|Reveal)/) {
                found = 1
            }
            if (NR - start_line >= 6) {
                if (!found) {
                    printf "%s:%d: Behavior without Ease, easing, or Reveal\n", FILENAME, start_line > "/dev/stderr"
                    bad = 1
                }
                in_behavior = 0
            }
        }
        END {
            if (in_behavior && !found) {
                printf "%s:%d: Behavior without Ease, easing, or Reveal\n", FILENAME, start_line > "/dev/stderr"
                bad = 1
            }
            exit bad
        }
    ' "$file"
}

@test "motion-audit: every Behavior in qml/*.qml uses a preset or easing" {
    local f
    for f in "$PROJECT_ROOT"/qml/*.qml; do
        audit_file "$f"
    done
}

@test "motion-audit: self-test passes good fixture and fails bad fixture" {
    run audit_file "$PROJECT_ROOT/tests/fixtures/motion-audit-good.qml"
    assert_success

    run audit_file "$PROJECT_ROOT/tests/fixtures/motion-audit-bad.qml"
    assert_failure
}
