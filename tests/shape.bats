#!/usr/bin/env bats

# Shape tokens are complete, positive integers, and within bounds.

load test_helper

SHAPE="$PROJECT_ROOT/tokens/shape.json"

@test "shape: every value is a positive integer" {
    local key val
    for key in radiusFrame radiusCard radiusPill frameBorder frameBorderMax frameRadiusMax rowHeight rowRadius cardPadding cardSpacing; do
        val="$(jq -r --arg k "$key" '.[$k]' "$SHAPE")"
        [[ "$val" =~ ^[1-9][0-9]*$ ]] || { echo "bad shape integer: $key=$val"; return 1; }
    done
}

@test "shape: values match the contract and bounds" {
    [ "$(jq -r '.radiusFrame' "$SHAPE")" = "26" ]
    [ "$(jq -r '.radiusCard' "$SHAPE")" = "16" ]
    [ "$(jq -r '.radiusPill' "$SHAPE")" = "9999" ]
    [ "$(jq -r '.frameBorder' "$SHAPE")" = "8" ]
    [ "$(jq -r '.frameBorderMax' "$SHAPE")" = "24" ]
    [ "$(jq -r '.frameRadiusMax' "$SHAPE")" = "40" ]
    [ "$(jq -r '.rowHeight' "$SHAPE")" = "48" ]
    [ "$(jq -r '.rowRadius' "$SHAPE")" = "12" ]
    [ "$(jq -r '.cardPadding' "$SHAPE")" = "16" ]
    [ "$(jq -r '.cardSpacing' "$SHAPE")" = "8" ]
    jq -e '.radiusFrame <= .frameRadiusMax and .radiusCard <= .radiusFrame and .frameBorder <= .frameBorderMax and .radiusPill >= .frameRadiusMax and .rowHeight >= .radiusCard and .rowRadius <= .radiusCard' "$SHAPE" >/dev/null
}

@test "shape: a missing key fails the integer check" {
    run jq -e '.radiusFrame' <(jq 'del(.radiusFrame)' "$SHAPE")
    assert_failure
}
