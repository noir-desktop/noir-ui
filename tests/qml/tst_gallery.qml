import QtQuick
import QtTest
import "../../qml"
import "../../gallery/ui" as GalleryUi
import "../../gallery" as Gallery
import "../../gallery/pages.js" as GalleryPages

TestCase {
  name: "Gallery"

  function findByName(item, name) {
    if (item.objectName === name) {
      return item;
    }
    for (var i = 0; i < item.children.length; i++) {
      var found = findByName(item.children[i], name);
      if (found !== null) {
        return found;
      }
    }
    return null;
  }

  function test_pages_load_without_error() {
    for (var i = 0; i < GalleryPages.PAGES.length; i++) {
      var file = GalleryPages.PAGES[i].file;
      var component = Qt.createComponent("../../gallery/pages/" + file);
      verify(component !== null, "null component for " + file);
      if (component.status === Component.Error) {
        fail("page " + file + ": " + component.errorString());
      }
      tryCompare(component, "status", Component.Ready, 2000);
      if (component.status === Component.Error) {
        fail("page " + file + ": " + component.errorString());
      }
      var page = component.createObject(null, {});
      verify(page !== null, "create failed for " + file);
      page.destroy();
    }
    GalleryUi.Theme.reset();
    GalleryUi.Theme.variant = "dark";
  }

  Component {
    id: galleryView
    Gallery.GalleryView { width: 960; height: 640 }
  }

  function test_keyboard_navigation_opens_a_screen() {
    var gallery = createTemporaryObject(galleryView, parent);
    verify(gallery !== null);
    var controls = findByName(gallery, "gallery-nav-controls");
    verify(controls !== null, "Controls must have a named keyboard target");
    controls.forceActiveFocus(Qt.TabFocusReason);
    keyClick(Qt.Key_Space);
    compare(gallery.currentIndex, 2);
    tryCompare(findByName(gallery, "gallery-page-loader"), "status", Loader.Ready);
  }

  function test_icons_catalog_loads_and_filters() {
    var gallery = createTemporaryObject(galleryView, parent);
    gallery.currentIndex = 4;
    var loader = findByName(gallery, "gallery-page-loader");
    tryCompare(loader, "status", Loader.Ready);
    var count = findByName(loader.item, "gallery-icon-count");
    tryCompare(count, "text", "72 icons");
    loader.item.filter = "wifi";
    tryCompare(count, "text", "5 icons");
    loader.item.filter = "not-an-icon";
    tryCompare(count, "text", "0 icons");
  }

  function test_motion_replays_the_rise_and_stagger() {
    var gallery = createTemporaryObject(galleryView, parent);
    gallery.currentIndex = 5;
    var loader = findByName(gallery, "gallery-page-loader");
    tryCompare(loader, "status", Loader.Ready);
    var rise = findByName(loader.item, "gallery-motion-rise-preview");
    var stagger = findByName(loader.item, "gallery-motion-stagger-preview");
    verify(rise !== null && stagger !== null);
    findByName(loader.item, "gallery-motion-rise-replay").clicked();
    tryVerify(function() { return rise.opacity < 1; });
    tryCompare(rise, "opacity", 1);
    findByName(loader.item, "gallery-motion-stagger-replay").clicked();
    tryVerify(function() { return stagger.opacity < 1; });
    tryCompare(stagger, "opacity", 1);
  }

  function test_motion_page_follows_speed() {
    var component = Qt.createComponent("../../gallery/pages/MotionScreenPage.qml");
    tryCompare(component, "status", Component.Ready, 2000);
    var page = component.createObject(null, {});
    verify(page !== null);
    var durationText = findByName(page, "motionDuration");
    var staggerText = findByName(page, "motionStagger");
    verify(durationText !== null);
    verify(staggerText !== null);
    page.selectedSpeed = 2;
    page.applyConfig();
    compare(durationText.text, "80 ms");
    page.reduceMotion = true;
    page.applyConfig();
    compare(durationText.text, "0 ms");
    compare(staggerText.text, "0 ms");
    page.destroy();
  }
}
