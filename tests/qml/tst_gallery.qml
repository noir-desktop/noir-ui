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
    compare(gallery.currentIndex, 3);
    tryCompare(findByName(gallery, "gallery-page-loader"), "status", Loader.Ready);
  }

  function test_icons_catalog_loads_and_filters() {
    var gallery = createTemporaryObject(galleryView, parent);
    gallery.currentIndex = 5;
    var loader = findByName(gallery, "gallery-page-loader");
    tryCompare(loader, "status", Loader.Ready);
    var count = findByName(loader.item, "gallery-icon-count");
    tryCompare(count, "text", "101 icons");
    loader.item.filter = "wifi";
    tryCompare(count, "text", "5 icons");
    loader.item.filter = "not-an-icon";
    tryCompare(count, "text", "0 icons");
  }

  function test_motion_replays_the_rise_and_stagger() {
    var gallery = createTemporaryObject(galleryView, parent);
    gallery.currentIndex = 6;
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

  function countByName(item, name) {
    var total = item.objectName === name ? 1 : 0;
    for (var i = 0; i < item.children.length; i++) {
      total += countByName(item.children[i], name);
    }
    return total;
  }

  function test_motion_curves_and_presets() {
    var component = Qt.createComponent("../../gallery/pages/MotionScreenPage.qml");
    tryCompare(component, "status", Component.Ready, 2000);
    var page = component.createObject(parent, { width: 960, height: 800 });
    verify(page !== null);

    var curveNames = ["curveOut", "curveIn", "curveInOut"];
    for (var i = 0; i < curveNames.length; i++) {
      var card = findByName(page, "motionCurve-" + curveNames[i]);
      verify(card !== null, "missing card " + curveNames[i]);
      compare(countByName(card, "curveDot"), 25);
    }

    var enterMs = findByName(page, "motionEnterMs");
    var exitMs = findByName(page, "motionExitMs");
    var hoverMs = findByName(page, "motionHoverMs");
    verify(enterMs !== null && exitMs !== null && hoverMs !== null);
    compare(enterMs.text, "220 ms");
    compare(exitMs.text, "140 ms");
    compare(hoverMs.text, "120 ms");

    page.selectedSpeed = 2;
    page.applyConfig();
    compare(enterMs.text, "110 ms");
    compare(exitMs.text, "70 ms");
    compare(hoverMs.text, "60 ms");

    page.reduceMotion = true;
    page.applyConfig();
    compare(enterMs.text, "0 ms");
    compare(exitMs.text, "0 ms");
    compare(hoverMs.text, "0 ms");

    page.reduceMotion = false;
    page.selectedSpeed = 1;
    page.applyConfig();

    var replayBtn = findByName(page, "replayButton");
    var animSwitch = findByName(page, "animatorsSwitch");
    verify(replayBtn !== null && animSwitch !== null);
    replayBtn.clicked();
    animSwitch.toggle();
    replayBtn.clicked();

    var demoBox = findByName(page, "demoBox");
    var kindEnter = findByName(page, "kindEnter");
    var kindExit = findByName(page, "kindExit");
    var kindHover = findByName(page, "kindHover");
    verify(demoBox !== null && kindEnter !== null && kindExit !== null && kindHover !== null);

    var startX = demoBox.x;
    kindEnter.clicked();
    tryVerify(function() { return demoBox.x !== startX; }, 1000);
    var enterX = demoBox.x;
    kindExit.clicked();
    tryVerify(function() { return demoBox.x !== enterX; }, 1000);
    var exitX = demoBox.x;
    kindHover.clicked();
    tryVerify(function() { return demoBox.x !== exitX; }, 1000);

    var swatch = findByName(page, "swatch");
    verify(swatch !== null);
    var initialColor = swatch.color.toString();
    swatch.parent.clicked();
    tryVerify(function() { return swatch.color.toString() !== initialColor; }, 1000);

    page.destroy();
  }

  function test_shape_page_shows_samples() {
    var component = Qt.createComponent("../../gallery/pages/ShapePage.qml");
    tryCompare(component, "status", Component.Ready, 2000);
    var page = component.createObject(parent, { width: 960, height: 800 });
    verify(page !== null);

    var corner = findByName(page, "gallery-shape-corner");
    var card = findByName(page, "gallery-shape-card");
    var pill = findByName(page, "gallery-shape-pill");
    var ring0 = findByName(page, "gallery-shape-ring-0");
    var ring8 = findByName(page, "gallery-shape-ring-8");
    var ring16 = findByName(page, "gallery-shape-ring-16");
    verify(corner !== null && card !== null && pill !== null);
    verify(ring0 !== null && ring8 !== null && ring16 !== null);

    compare(card.radius, Tokens.radiusCard);
    compare(pill.radius, Tokens.radiusPill);
    compare(ring8.border.width, Tokens.frameBorder);
    page.destroy();
  }
}
