#!/usr/bin/env bats

# Motion tokens are complete and well typed.

load test_helper

MOTION="$PROJECT_ROOT/tokens/motion.json"

@test "motion: every duration is a positive integer" {
    local key val
    for key in blendMs popoverEnterMs tabSlideMs fadeMs cascadeStepMs enterMs exitMs hoverMs; do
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

@test "motion: curves are 4-number arrays with x in 0..1" {
    local key
    for key in curveOut curveIn curveInOut; do
        jq -e --arg k "$key" '
            .[$k] | type == "array" and length == 4
            and all(.[]; type == "number")
            and .[0] >= 0 and .[0] <= 1
            and .[2] >= 0 and .[2] <= 1
        ' "$MOTION" >/dev/null || { echo "bad curve: $key"; return 1; }
    done
}

@test "motion: overshoot is above 1 and spring keys are positive" {
    jq -e '.overshoot | type == "number" and . > 1' "$MOTION" >/dev/null
    local key
    for key in springStiffness springDamping springMass; do
        jq -e --arg k "$key" '.[$k] | type == "number" and . > 0' "$MOTION" >/dev/null || {
            echo "bad spring key: $key"
            return 1
        }
    done
}

@test "motion: curveOut equals the numbers inside curve" {
    local from_str from_arr
    from_str="$(jq -r '.curve | sub("^cubic-bezier\\("; "") | sub("\\)$"; "") | split(",") | map(gsub("^ +| +$"; "") | tonumber) | tojson' "$MOTION")"
    from_arr="$(jq -c '.curveOut' "$MOTION")"
    [ "$from_str" = "$from_arr" ]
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
