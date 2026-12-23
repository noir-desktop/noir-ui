import QtQuick
import QtTest
import "../../qml" as Ui

TestCase {
  name: "UiAvatar"

  Component {
    id: avatarComp

    Ui.Avatar {}
  }

  function test_defaults_and_border() {
    const item = createTemporaryObject(avatarComp, this, {
      size: 56,
      fallbackName: "Ada"
    });
    verify(item !== null);
    compare(item.width, 56);
    compare(item.height, 56);
    compare(item.borderWidth, 2);
    compare(item.borderColor, Ui.Theme.primary);
    compare(item.ready, false);
    compare(item.initialLetter("  ada "), "A");
    compare(item.initialLetter(""), "?");
  }

  function test_compact_border_width() {
    const item = createTemporaryObject(avatarComp, this, {
      size: 28,
      fallbackIcon: "user"
    });
    verify(item !== null);
    compare(item.borderWidth, 1);
    compare(item.fallbackIcon, "user");
  }
}
