pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

// Segmented row of option pills: exactly one value is active. Emits
// activated(index) and picked(value); the caller writes currentValue back
// and the active pill follows. Left and Right move the focus, Enter and
// Space choose the focused option.
RowLayout {
  id: root

  property var model: []
  property string currentValue: ""
  property string accessibleName: ""
  property alias options: choices

  signal activated(int index)
  signal picked(string value)

  opacity: root.enabled ? 1 : 0.45

  function optionAt(index: int): var {
    return choices.itemAt(index);
  }

  function focusOption(index: int): void {
    const option = root.optionAt(index);
    if (option !== null) {
      option.forceActiveFocus(Qt.TabFocusReason);
    }
  }

  spacing: 4

  Repeater {
    id: choices

    model: root.model

    Button {
      id: segOption

      required property var modelData
      required property int index

      readonly property bool selected: segOption.modelData.value === root.currentValue

      label: segOption.modelData.label
      variant: selected ? "selected" : "default"
      accessibleName: root.accessibleName + ": " + segOption.modelData.label
      Accessible.role: Accessible.RadioButton
      Accessible.checked: selected

      onClicked: {
        root.activated(index);
        root.picked(segOption.modelData.value);
      }

      Keys.onPressed: event => {
        if (event.key === Qt.Key_Left) {
          event.accepted = true;
          root.focusOption(Math.max(0, index - 1));
        } else if (event.key === Qt.Key_Right) {
          event.accepted = true;
          root.focusOption(Math.min(root.model.length - 1, index + 1));
        }
      }
    }
  }
}
