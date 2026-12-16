import QtQuick

Item {
  Behavior on opacity {
    EaseNumber {
      kind: "enter"
    }
  }
}
