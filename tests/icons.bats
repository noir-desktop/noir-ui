#!/usr/bin/env bats

# The shared Lucide set: one canonical SVG per icon, plus the normalizer.

load test_helper

ICONS="$PROJECT_ROOT/icons"

@test "icons: the set holds 101 SVGs and one LICENSE" {
    [ "$(ls "$ICONS"/*.svg | wc -l)" -eq 101 ]
    [ -f "$ICONS/LICENSE" ]
}

@test "icons: every file name is kebab-case" {
    local f base
    for f in "$ICONS"/*.svg; do
        base="$(basename "$f" .svg)"
        [[ "$base" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "bad name: $f"; return 1; }
    done
}

@test "icons: every file is one canonical svg element" {
    local f
    for f in "$ICONS"/*.svg; do
        grep -q '<!--' "$f" && { echo "comment in $f"; return 1; }
        grep -q 'class=' "$f" && { echo "class in $f"; return 1; }
        grep -q 'viewBox="0 0 24 24"' "$f" || { echo "no viewBox in $f"; return 1; }
        grep -q 'stroke="currentColor"' "$f" || { echo "no currentColor in $f"; return 1; }
        [ "$(grep -c '<svg' "$f")" -eq 1 ] || { echo "not one svg in $f"; return 1; }
    done
}

@test "icons: every file parses as XML" {
    python3 - "$ICONS" <<'EOF'
import glob
import sys
import xml.etree.ElementTree as ET
for path in glob.glob(sys.argv[1] + '/*.svg'):
    ET.parse(path)
EOF
}

@test "icons-add: copies lucide files in canonical form" {
    local dest="$BATS_TEST_TMPDIR/icons-add-ok"
    rm -rf "$dest"
    mkdir -p "$dest"
    run env ICONS_DIR="$dest" "$PROJECT_ROOT/scripts/icons-add" "$PROJECT_ROOT/tests/fixtures/lucide" alpha beta
    assert_success
    [ "$output" = "$(printf 'added alpha\nadded beta')" ]
    [ -f "$dest/alpha.svg" ]
    [ -f "$dest/beta.svg" ]
    grep -q '<!--' "$dest/alpha.svg" && { echo "comment in alpha.svg"; return 1; }
    grep -q 'class=' "$dest/alpha.svg" && { echo "class in alpha.svg"; return 1; }
    grep -q 'viewBox="0 0 24 24"' "$dest/alpha.svg"
    grep -q 'stroke="currentColor"' "$dest/beta.svg"
}

@test "icons-add: missing source, bad name and existing icon fail without writing" {
    local dest="$BATS_TEST_TMPDIR/icons-add-fail"
    rm -rf "$dest"
    mkdir -p "$dest"
    printf '<svg></svg>\n' >"$dest/alpha.svg"
    run env ICONS_DIR="$dest" "$PROJECT_ROOT/scripts/icons-add" "$PROJECT_ROOT/tests/fixtures/lucide" missing BadName a/b alpha
    assert_failure
    [ ! -f "$dest/missing.svg" ]
    [ ! -f "$dest/BadName.svg" ]
    [ ! -f "$dest/a/b.svg" ]
    [ "$(cat "$dest/alpha.svg")" = '<svg></svg>' ]
}

@test "icons-normalize: strips the lucide header and the class line" {
    # The SDDM and some shell files carry this header; the launcher files
    # carry none, so the normalizer must handle both layouts.
    run "$PROJECT_ROOT/scripts/icons-normalize" <<'EOF'
<!-- @license lucide-static v1.91.0 - ISC -->
<svg
  class="lucide lucide-moon"
  xmlns="http://www.w3.org/2000/svg"
  width="24"
  height="24"
  viewBox="0 0 24 24"
  fill="none"
  stroke="currentColor"
  stroke-width="2"
  stroke-linecap="round"
  stroke-linejoin="round"
>
  <path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z" />
</svg>
EOF
    assert_success
    [ "$output" = "$(printf '<svg\n  xmlns="http://www.w3.org/2000/svg"\n  width="24"\n  height="24"\n  viewBox="0 0 24 24"\n  fill="none"\n  stroke="currentColor"\n  stroke-width="2"\n  stroke-linecap="round"\n  stroke-linejoin="round"\n>\n  <path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z" />\n</svg>')" ]
}
