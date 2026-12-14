#!/usr/bin/env bats

# The gallery shows every shared component: each qmldir component is
# covered by at least one screen, and every registry entry has a file.

load test_helper

GALLERY_QMLDIR="${GALLERY_QMLDIR:-$PROJECT_ROOT/qml/qmldir}"
GALLERY_DIR="${GALLERY_DIR:-$PROJECT_ROOT/gallery}"

@test "gallery: every qmldir component is covered by a screen" {
    local line name missing=0 covered
    covered="$(grep -o 'covers: \[[^]]*\]' "$GALLERY_DIR/pages.js")"
    while IFS= read -r line; do
        case "$line" in
            singleton*|"#"*|"") continue ;;
        esac
        name="${line%% *}"
        if ! grep -q "\"$name\"" <<<"$covered"; then
            echo "uncovered component: $name"
            missing=1
        fi
    done < "$GALLERY_QMLDIR"
    [ "$missing" -eq 0 ]
}

@test "gallery: every registry entry points at an existing screen" {
    local files missing=0 f
    files="$(grep -o 'file: "[A-Za-z]*Page.qml"' "$GALLERY_DIR/pages.js" | sed 's/file: "//; s/"//')"
    for f in $files; do
        if [ ! -f "$GALLERY_DIR/pages/$f" ]; then
            echo "missing file for registry entry: $f"
            missing=1
        fi
    done
    [ "$missing" -eq 0 ]
}
