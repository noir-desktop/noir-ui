import QtQuick

// Checkable frame pill: checked applies the selected variant and unchecked
// falls back to default. `selected` is an alias of `checked`.
Button {
  id: root

  property alias selected: root.checked

  checkable: true
  size: "sm"
  variant: root.checked ? "selected" : "default"
}
