# Usage

Read tokens, controls, stylesheets and icons from QML and Rust.

Read a token in QML. `Tokens` is a singleton:

```qml
Rectangle {
    color: Tokens.dark.surface.base
    Behavior on opacity { NumberAnimation { duration: Tokens.fadeMs } }
}
```

Read the same token in Rust:

```rust
use noir_ui::tokens::{dark, motion};

let base = dark::SURFACE_BASE;           // "#0B0B0C"
let step: u32 = motion::CASCADE_STEP_MS; // 30
```

Read a shared control in QML through one directory symlink (`ui` links to
`vendor/noir-ui/qml`). Every control reads `Theme` for color and `Motion`
for timing; `Theme.apply` recolors at run time and `Motion.configure`
follows the app config. The full list with properties, signals and examples
is [components.md](components.md):

```qml
import "ui" as Ui

Ui.Theme.apply({ primary: "#112233" })
Ui.Motion.configure({ reduce: false, speed: 1, surfaces: {} })
Ui.Toggle { checked: true }
```

Render a GTK stylesheet in Rust. `noir_ui::css::render` fills `extras`
first, then the token placeholders of the variant. A placeholder is the
snake-case token path (`surface_base`, `ansi_normal_red`); the `_rgb` form
holds `r, g, b`. Unknown placeholders stay as written:

```rust
let css = noir_ui::css::render(
    "window { background: {{surface_base}}; color: {{accent}}; }",
    noir_ui::css::Variant::Dark,
    &[("accent", "#F5A623")],
);
```

Read an icon in Rust (one of the 101 Lucide SVGs in `icons/`, by kebab-case name):

```rust
let moon = noir_ui::icons::svg("moon").expect("noir-ui icon set has moon");
```

| Source file | What it holds | QML | Rust |
|---|---|---|---|
| `tokens/palette.json` | Colors per variant (`dark`, `light`): surface, text, accent, ANSI | `Tokens.dark.accent.primary` | `dark::ACCENT_PRIMARY` |
| `tokens/syntax.json` | Syntax roles as paths into the palette | used by the checks and by the ports in `noir-ports` | not generated |
| `tokens/motion.json` | Durations (`enterMs`, `exitMs`, `hoverMs`, etc.), rise distance, overshoot, spring values and easing curves (`curve`, `curveOut`, `curveIn`, `curveInOut`) | `Tokens.enterMs`, `Tokens.curveOut`, `Tokens.overshoot` | `motion::ENTER_MS`, `motion::CURVE_OUT`, `motion::OVERSHOOT` |
| `tokens/shape.json` | Corner radii (`radiusFrame`, `radiusCard`, `radiusPill`) and frame ring limits (`frameBorder`, `frameBorderMax`, `frameRadiusMax`); CSS placeholders carry `px` (`{{radius_frame}}`, `{{radius_card}}`, `{{radius_pill}}`, `{{frame_border}}`) | `Tokens.radiusFrame`, `Tokens.radiusPill` | `shape::RADIUS_FRAME`, `shape::FRAME_BORDER` |

To develop a Rust consumer against a sibling checkout, override the source in the consumer's `.cargo/config.toml` (not committed):

```toml
[patch."https://github.com/noir-desktop/noir-ui"]
noir-ui = { path = "../noir-ui/rust" }
```

Run `cargo` from the consumer's root, because Cargo reads that file from the current directory.
