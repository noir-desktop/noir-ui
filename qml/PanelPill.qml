import QtQuick

// Deprecated: use Button instead. Thin wrapper that maps the old
// `accentBorder` API onto the selected variant. Removed with its last
// consumer (plan task 6).
Button {
  id: pill

  property bool accentBorder: false

  variant: pill.accentBorder ? "selected" : "default"
  size: "sm"

  Component.onCompleted: {
    console.warn("noir-ui: PanelPill is deprecated, use Button");
  }
}
