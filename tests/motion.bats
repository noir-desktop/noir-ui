#!/usr/bin/env bats

# Motion tokens are complete and well typed.

load test_helper

MOTION="$PROJECT_ROOT/tokens/motion.json"

@test "motion: every duration is a positive integer" {
    local key val
    for key in blendMs popoverEnterMs tabSlideMs fadeMs cascadeStepMs; do
        val="$(jq -r --arg k "$key" '.[$k]' "$MOTION")"
        [[ "$val" =~ ^[1-9][0-9]*$ ]] || { echo "bad duration: $key=$val"; return 1; }
    done
}

@test "motion: riseDistance is a positive number" {
    jq -e '.riseDistance | type == "number" and . > 0' "$MOTION" >/dev/null
}

@test "motion: curve is a cubic-bezier expression" {
    [[ "$(jq -r '.curve' "$MOTION")" =~ ^cubic-bezier\( ]] || return 1
}

@test "motion: matches the shell and lock values" {
    [ "$(jq -r '.riseDistance' "$MOTION")" = "8" ]
    [ "$(jq -r '.blendMs' "$MOTION")" = "120" ]
    [ "$(jq -r '.popoverEnterMs' "$MOTION")" = "160" ]
    [ "$(jq -r '.tabSlideMs' "$MOTION")" = "180" ]
    [ "$(jq -r '.fadeMs' "$MOTION")" = "120" ]
    [ "$(jq -r '.cascadeStepMs' "$MOTION")" = "30" ]
    [ "$(jq -r '.curve' "$MOTION")" = "cubic-bezier(0.16, 1, 0.3, 1)" ]
}

@test "motion: a missing key fails the suite" {
    run jq -e '.blendMs' <(jq 'del(.blendMs)' "$MOTION")
    assert_failure
}
