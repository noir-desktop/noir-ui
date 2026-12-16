# Gallery

Two galleries show the library from this checkout, so run them before
tagging a release. No consumer rebuild is needed to see a change.

## QML gallery

Shows the six Paper screens (Foundations, Theme, Controls, Panels,
Icons, Motion) plus the Shape reference page with the header, the grouped sidebar and QML snippets
under every demo.

```sh
make gallery-qml   # qs -p gallery, falls back to qml gallery/main.qml
../dev.sh ui       # same, from the workspace root
```

`gallery/shell.qml` is the Quickshell entry and hot reloads on every
save. `gallery/main.qml` opens the same view with the plain Qt `qml`
tool for contributors without Quickshell. The header switches the
`Theme` variant between Noir and Paper. Pages and chrome reach the
library through `gallery/ui`, a symlink at `../qml` like the `ui`
links in the apps. Gallery pages import the shared presentation
components from the gallery root explicitly so the Quickshell loader
resolves them when it opens a screen.

`gallery/pages.js` lists every screen with its group, icon and the
components it covers. A coverage test fails `make test` when a
`qml/qmldir` component is covered by no screen: add its name to the
`covers` list of the owning screen.

## Rust gallery

Shows the same six Paper screens with grouped navigation: the token
tables, a live theme preview with the rendered stylesheet, sample GTK
widgets, every icon and the motion previews. The header switches the
window between Noir and Paper. Theme compares both variants side by
side. Icons has a name filter, tint selector and size control. Motion
can replay the entrance and stagger at different speeds and follows
the GTK system setting for reduced motion.

```sh
make gallery-rust                              # built-in stylesheet
../dev.sh ui --rust                            # same, from the workspace root
cargo run --example gallery -- --css <file>    # preview an app template
cargo run --example gallery -- --variant light # start light
```

With `--css <file>` the gallery renders that file as a stylesheet
template with `noir_ui::css::render` (extras empty, unknown
placeholders stay as written) and restyles on every save through a
`gio::FileMonitor`. Without `--css` it uses
`rust/examples/gallery.css`. An unreadable file prints one line to
stderr. The built-in gallery stylesheet is available on startup and
the gallery keeps the last good app stylesheet after a read error.
The app stylesheet reload also updates the source preview on the
Theme screen. The library gains no dependency from this: `gtk4` is a dev-dependency, and the example never
ships to consumers.

## Testing a change inside an app

For QML, point the app at this checkout without touching git:

```sh
scripts/dev-link /path/to/noir-shell on    # shell/ui now reads this qml
scripts/dev-link /path/to/noir-shell off   # restores the pinned link
```

Works for directories with `shell/ui` (noir-shell) or `Components/ui`
(noir-sddm-theme). A second `on`, or an `off` without a pin, exits 1
and changes nothing.

For Rust, override the source in the consumer with an untracked
`.cargo/config.toml` (never committed), then run from the consumer
root so Cargo reads it:

```toml
[patch."https://github.com/noir-desktop/noir-ui"]
noir-ui = { path = "../noir-ui/rust" }
```
