pragma ComponentBehavior: Bound

import QtQuick

// Inline select: the closed pill is 28 px high and the open list pushes
// the content below it down, never overlaying it (a Popup opens a second
// window on a layer-shell surface). The model holds strings or objects;
// textRole picks the label and valueRole the value, both defaulting to
// the string itself. Objects may carry a `badge` shown at the right.
Item {
  id: root

  property var model: []
  property string textRole: ""
  property string valueRole: ""
  property int currentIndex: 0
  property string currentValue: ""
  property string accessibleName: ""
  property bool open: false
  property int highlight: -1
  property alias pillItem: pill
  property alias listItem: list

  signal activated(int index)

  implicitWidth: 200
  width: implicitWidth
  height: pill.height + list.height

  property bool syncing: false

  function displayText(item): string {
    if (item === undefined || item === null) {
      return "";
    }
    if (typeof item === "string") {
      return item;
    }
    if (root.textRole !== "") {
      return String(item[root.textRole] ?? "");
    }
    if (item.label !== undefined) {
      return String(item.label);
    }
    if (item.name !== undefined) {
      return String(item.name);
    }
    return "";
  }

  function valueOf(item): string {
    if (item === undefined || item === null) {
      return "";
    }
    if (typeof item === "string") {
      return item;
    }
    if (root.valueRole !== "") {
      return String(item[root.valueRole] ?? "");
    }
    if (item.value !== undefined) {
      return String(item.value);
    }
    return root.displayText(item);
  }

  function syncValue(): void {
    if (root.syncing) {
      return;
    }
    root.syncing = true;
    const value = root.valueOf(root.model[root.currentIndex]);
    if (root.currentValue !== value) {
      root.currentValue = value;
    }
    root.syncing = false;
  }

  function syncIndex(): void {
    if (root.syncing) {
      return;
    }
    root.syncing = true;
    let found = -1;
    for (let i = 0; i < root.model.length; i++) {
      if (root.valueOf(root.model[i]) === root.currentValue) {
        found = i;
        break;
      }
    }
    if (found >= 0 && root.currentIndex !== found) {
      root.currentIndex = found;
    }
    root.syncing = false;
  }

  function entryAt(index: int): var {
    return entries.itemAt(index);
  }

  function toggle(): void {
    if (root.open) {
      root.open = false;
      return;
    }
    root.highlight = root.currentIndex;
    root.open = true;
  }

  function moveHighlight(delta: int): void {
    const count = root.model.length;
    if (count === 0) {
      return;
    }
    let next = root.highlight;
    if (next < 0 || next >= count) {
      next = delta > 0 ? 0 : count - 1;
    } else {
      next = (((next + delta) % count) + count) % count;
    }
    root.highlight = next;
  }

  function pick(index: int): void {
    root.open = false;
    if (index < 0 || index >= root.model.length) {
      return;
    }
    root.currentIndex = index;
    root.currentValue = root.valueOf(root.model[index]);
    pill.forceActiveFocus();
    root.activated(index);
  }

  onCurrentIndexChanged: root.syncValue()
  onModelChanged: {
    if (root.currentIndex < 0 || root.currentIndex >= root.model.length) {
      root.currentIndex = 0;
    }
    root.syncValue();
  }
  onCurrentValueChanged: root.syncIndex()

  Component.onCompleted: root.syncValue()

  Item {
    id: pill

    width: root.width
    height: 28
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.ComboBox
    Accessible.name: root.accessibleName
    Accessible.description: root.displayText(root.model[root.currentIndex])

    Rectangle {
      anchors.fill: parent
      radius: Tokens.radiusPill
      color: Theme.elevated
      border.width: pill.activeFocus ? 2 : 1
      border.color: pill.activeFocus ? Theme.primary : Theme.border
    }

    Text {
      anchors.left: parent.left
      anchors.leftMargin: 14
      anchors.right: chevron.left
      anchors.rightMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      color: Theme.foreground
      font.family: "Inter"
      font.pixelSize: 13
      text: root.displayText(root.model[root.currentIndex])
      elide: Text.ElideRight
    }

    Icon {
      id: chevron

      anchors.right: parent.right
      anchors.rightMargin: 14
      anchors.verticalCenter: parent.verticalCenter
      width: 14
      height: 14
      name: "chevron-down"
      tint: Theme.foreground
    }

    TapHandler {
      onTapped: root.toggle()
    }

    HoverHandler {
      cursorShape: Qt.PointingHandCursor
    }

    Keys.onPressed: event => {
      if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
        event.accepted = true;
        if (root.open) {
          root.pick(root.highlight);
        } else {
          root.toggle();
        }
      } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
        if (root.open) {
          event.accepted = true;
          root.moveHighlight(event.key === Qt.Key_Down ? 1 : -1);
        }
      } else if (event.key === Qt.Key_Escape) {
        if (root.open) {
          event.accepted = true;
          root.open = false;
        }
      }
    }
  }

  Column {
    id: list

    y: pill.height
    width: root.width
    height: root.open ? root.model.length * 32 + Math.max(0, root.model.length - 1) * 2 : 0
    visible: height > 0
    clip: true
    spacing: 2

    Behavior on height {
      EaseNumber {
        kind: "enter"
        surface: "popover"
      }
    }

    Repeater {
      id: entries

      model: root.model

      Item {
        id: entry

        required property var modelData
        required property int index

        readonly property bool isCurrent: index === root.currentIndex
        readonly property bool isHighlighted: index === root.highlight

        width: list.width
        height: 32

        Rectangle {
          anchors.fill: parent
          radius: 8
          color: entry.isCurrent ? Qt.alpha(Theme.primary, 0.18) : Theme.elevated
          border.width: entry.isHighlighted ? 1 : 0
          border.color: Theme.border
        }

        Text {
          anchors.left: parent.left
          anchors.leftMargin: 12
          anchors.right: badge.left
          anchors.rightMargin: 4
          anchors.verticalCenter: parent.verticalCenter
          color: entry.isCurrent ? Theme.primary : Theme.foreground
          font.family: "Inter"
          font.pixelSize: 13
          font.weight: entry.isCurrent ? Font.DemiBold : Font.Normal
          text: root.displayText(entry.modelData)
          elide: Text.ElideRight
        }

        Text {
          id: badge

          anchors.right: parent.right
          anchors.rightMargin: 12
          anchors.verticalCenter: parent.verticalCenter
          visible: entry.modelData && entry.modelData.badge !== undefined
          color: Theme.mutedForeground
          font.family: "Inter"
          font.pixelSize: 11
          text: visible ? String(entry.modelData.badge) : ""
        }

        TapHandler {
          onTapped: root.pick(entry.index)
        }

        HoverHandler {
          cursorShape: Qt.PointingHandCursor
          onHoveredChanged: {
            if (hovered) {
              root.highlight = entry.index;
            }
          }
        }
      }
    }
  }
}
