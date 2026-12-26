# Changelog

All notable changes to this project are documented in this file.

This project adheres to [Keep a Changelog](https://keepachangelog.com/en/1.0.0/) and follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.14.0](https://github.com/noir-desktop/noir-ui/compare/v0.13.0...v0.14.0) (2026-12-26)


### Features

* **icons:** add the arrow-up icon ([2c539d8](https://github.com/noir-desktop/noir-ui/commit/2c539d8b050b19caf2e2b0796c890f44423c545b))
* **textfield:** add the pill variant with a round action button ([86c6c9a](https://github.com/noir-desktop/noir-ui/commit/86c6c9a442b7f93ed6e34cf3dc38e2f8233d3f1c))

## [0.13.0](https://github.com/noir-desktop/noir-ui/compare/v0.12.0...v0.13.0) (2026-12-24)


### Features

* **qml:** add a dark animated Tooltip for icons without a label ([f245c45](https://github.com/noir-desktop/noir-ui/commit/f245c45395f59dbeaff2b2646289a8165edc3612))
* **qml:** let Tooltip show rows and serve many items, and name icon buttons on hover ([40e068b](https://github.com/noir-desktop/noir-ui/commit/40e068b567ac0030a624efb9aebf5cb0942b5916))


### Bug Fixes

* **qml:** keep the Tooltip above hover-enabled siblings so it sees the pointer ([2edb715](https://github.com/noir-desktop/noir-ui/commit/2edb715556eaaa069794f2181c3a3d90e6d77407))
* **qml:** keep the Tooltip from swallowing clicks on its control ([33f2976](https://github.com/noir-desktop/noir-ui/commit/33f29760875f5723a66c90fa9239db5b8ab49a09))

## [0.12.0](https://github.com/noir-desktop/noir-ui/compare/v0.11.0...v0.12.0) (2026-12-23)


### Features

* **rust:** add noir-entry-pill and noir-send primitives for the lock input ([1bb3419](https://github.com/noir-desktop/noir-ui/commit/1bb3419eb76ce18d1cf60f8882aa2dd6d95bb98e))

## [0.11.0](https://github.com/noir-desktop/noir-ui/compare/v0.10.0...v0.11.0) (2026-12-23)


### Features

* **gtk:** render frame primitives stylesheet from tokens ([6992bb8](https://github.com/noir-desktop/noir-ui/commit/6992bb8b04bb22289e6fcdc610e9e6e68d273a41))
* **qml:** add Button, IconButton and Chip, PanelPill becomes a wrapper ([9880b7d](https://github.com/noir-desktop/noir-ui/commit/9880b7dc7573242ae8a6c037c36b2a563bbce204))
* **qml:** add Select, SegmentedControl, Row and Card plus shape tokens ([584f410](https://github.com/noir-desktop/noir-ui/commit/584f410c4d755cc42a46cffe8b5423dee001ab65))
* **qml:** add TextField with focus ring and Theme outline/primaryForeground ([70b942b](https://github.com/noir-desktop/noir-ui/commit/70b942bd7e0feaa0f5286f103368434b072901a8))


### Bug Fixes

* **qml:** Card body is a Column so width: parent.width children fill the card ([362514a](https://github.com/noir-desktop/noir-ui/commit/362514ae6dac2325325605fc910b2532dc188262))
* **qml:** error border wins over focus in TextField ([6a594df](https://github.com/noir-desktop/noir-ui/commit/6a594df15746ac09b1b03d74168fab9e744d5570))
* **qml:** Row and Card claim Layout.fillWidth ([4f4c03f](https://github.com/noir-desktop/noir-ui/commit/4f4c03f2126729377ac147199efd528cbed38738))

## [0.10.0](https://github.com/noir-desktop/noir-ui/compare/v0.9.0...v0.10.0) (2026-12-23)


### Features

* **icons:** add pencil, panel-left, panel-right and rotate-ccw ([1469300](https://github.com/noir-desktop/noir-ui/commit/1469300a804ea7dfbfc78859168f7eb7d5a089d2))

## [0.9.0](https://github.com/noir-desktop/noir-ui/compare/v0.8.2...v0.9.0) (2026-12-23)


### Features

* **avatar:** add shared QML Avatar component and Rust avatar CSS helper ([47face5](https://github.com/noir-desktop/noir-ui/commit/47face583f749cf07adf7fd5f6724e5153f72027))

## [0.8.2](https://github.com/noir-desktop/noir-ui/compare/v0.8.1...v0.8.2) (2026-12-18)


### Bug Fixes

* **qml:** preserve SVG icon antialiasing ([0c24524](https://github.com/noir-desktop/noir-ui/commit/0c24524755ecacc3ede7364e4d5c3b586dd177e3))

## [Unreleased]

## [0.8.1] - 2026-12-17

### Fixed

- Rasterize `Ui.Icon` SVGs at 3x the display size (minimum 48 px) so large icons stay sharp instead of upscaling a small cached bitmap.

## [0.8.0] - 2026-12-16

### Added

- Add `tokens/shape.json` (`radiusFrame`, `radiusCard`, `radiusPill`, `frameBorder`, `frameBorderMax`, `frameRadiusMax`) generated into `qml/Tokens.qml`, `rust/src/tokens.rs` (`tokens::shape`) and four `px` CSS placeholders (`radius_frame`, `radius_card`, `radius_pill`, `frame_border`).
- Add the Shape reference page (`gallery/pages/ShapePage.qml`) to the QML gallery.

### Changed

- Use `Tokens.radiusPill` in `PanelPill`, `Slider` track and `StateRow` action button.

## [0.7.0] - 2026-12-16

### Added

- Add a QML gallery (`gallery/`, `make gallery-qml`) with pages for the tokens, the theme, the icons, the motion rules and every shared component, plus a coverage test that fails when a component has no page.
- Add a GTK4 gallery (`rust/examples/gallery.rs`, `make gallery-rust`) with the token tables, every icon and styled sample widgets, previewing an app stylesheet with `--css <file>` and live reload.
- Add `noir_ui::css::tokens(variant)` with the rendered placeholder tables, and `scripts/dev-link` to test QML from this checkout inside an app.
- Restyle both galleries as the six Paper screens (Foundations, Theme, Controls, Panels, Icons, Motion) with header, grouped sidebar and QML snippets; the Rust gallery gains a theme preview with the rendered stylesheet and a timing table.
- Add motion tokens (`curveOut`, `curveIn`, `curveInOut`, `overshoot`, `springStiffness`, `springDamping`, `springMass`, `enterMs`, `exitMs`, `hoverMs`) to `tokens/motion.json`, `qml/Tokens.qml`, `rust/src/tokens.rs` and `Ui.Motion`.
- Add `Ui.Reveal`, `Ui.EaseNumber` and `Ui.EaseColor` QML components with pure helper rules in `qml/lib/motion.js` and Curves/Presets previews on the gallery Motion screen.

### Changed

- Refactor `Toggle`, `Slider`, `StateRow`, `PanelStateCard` and `PanelPill` to use `EaseNumber`, `EaseColor` and `RotationAnimator` instead of linear defaults.

## [0.6.0] - 2026-12-14

### Added

- Add 24 Lucide icons for the shell plans: `bell`, `bell-off`, `chevron-up`, `battery`, `battery-low`, `battery-medium`, `battery-full`, `battery-charging`, `battery-warning`, `leaf`, `chart-line`, `zap`, `circle-help`, `copy`, `monitor`, `palette`, `panel-top`, `eye-off`, `pin`, `history`, `download`, `newspaper`, `triangle-alert` and `loader-circle`. The set grows from 72 to 96 SVGs.
- Add `accessibleDescription` to the shared QML `Slider`: empty by default (the screen reader hears the value as a percent), otherwise read as the accessible description.
- Add a POSIX `scripts/icons-add` that copies Lucide SVGs into `icons/` in the canonical form, with fixture tests.

## [0.5.0] - 2026-12-14

### Changed

- Tint the shared QML `Icon` with a `Qt5Compat.GraphicalEffects` `OpacityMask` instead of the previous effect, so the tint renders in the SDDM greeter on X11 (needs the `qt6-5compat` package at run time).

## [0.4.0] - 2026-12-14

### Added

- Add a `noir_ui::css` stylesheet renderer with generated per-variant placeholder tables (`surface_base`, `surface_base_rgb`) and `extras` for app values.

## [0.3.0] - 2026-12-14

### Added

- Add the shared QML core: `Theme` and `Motion` singletons with `apply` and `configure`, and the `Icon`, `Toggle`, `Slider`, `StateRow`, `PanelStateCard`, `PanelPill` and `PanelSection` controls with tests and a component catalog.

## [0.2.0] - 2026-12-14

### Added

- Add `icons/` with the 72 Lucide icons the Noir apps use, normalized to one canonical `<svg>` form, with a POSIX `scripts/icons-normalize` and drift tests.
- Add a `noir_ui::icons` module generated from the icon set, with `ICONS` and `svg(name)`.

## [0.1.0] - 2026-12-14

### Added

- Add `tokens/` with the Terminal Noir palette, syntax roles and motion values as the single source of truth.
- Add a QML `Tokens` singleton generated from the tokens, with `dark` and `light` objects and the motion values.
- Add a `noir-ui` Rust crate generated from the tokens, with `dark`, `light` and `motion` modules.
- Add contrast, drift and token-shape tests, plus Qt and Rust consumer tests.
