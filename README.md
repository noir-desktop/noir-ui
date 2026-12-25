# noir-ui

Shared visual library for all Noir apps, in QML and Rust.

It ships the design tokens (palette, syntax roles, motion, shape), the 101 Lucide icons, the shared QML core and the stylesheet renderer the Noir apps use. Anything can still change between releases.

## Why

The Noir apps are written in two stacks: QML (shell, greeter, SDDM theme) and Rust with GTK4 (launcher, lock). Each app copies the same hex colors, motion numbers and look by hand, and the copies drift: a tweak lands in one app and never reaches the others. A QML component does not run in GTK4, so one widget library cannot cover both stacks. noir-ui is the one visual library of the Noir apps. It holds a single source for the values both stacks share (the tokens), generates the code each stack reads, and is where each stack's shared components will live. No app copies a value or a component by hand.

## Install

Pick the line for your stack. Neither needs a build step, because the generated files are committed.

**QML** (git submodule, then a symlink to the singleton):

```sh
git submodule add https://github.com/noir-desktop/noir-ui.git vendor/noir-ui
ln -s ../vendor/noir-ui/qml/Tokens.qml Tokens.qml   # run inside the directory that holds your QML
```

QML consumers also need the `qt6-5compat` package at run time, because `Icon` tints through `Qt5Compat.GraphicalEffects`.

**Rust** (Cargo git dependency, pinned by tag):

```toml
[dependencies]
noir-ui = { git = "https://github.com/noir-desktop/noir-ui", tag = "v0.13.0" }
```

A source tarball holds no submodule contents, so a Rust consumer uses the Cargo dependency, and `cargo fetch --locked` downloads it for packagers.

## Usage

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

[docs/usage.md](docs/usage.md) covers the shared QML controls, the GTK stylesheet renderer, the icons and the token source files. [docs/components.md](docs/components.md) lists every control with its properties and signals.

## What is inside

- `tokens/`: the source of truth.
- `qml/`: the generated `Tokens` singleton plus the hand-written `Theme` and `Motion` singletons, the motion components (`Reveal`, `EaseNumber`, `EaseColor`), the shared controls and `lib/motion.js` (see [docs/components.md](docs/components.md)).
- `rust/`: the generated crate (`src/tokens.rs`, `src/icons.rs`).
- `icons/`: the 101 Lucide icons, normalized to one canonical `<svg>` form, with the `LICENSE`.
- `scripts/`: the generator (`build`, with `qml.sh`, `rust.sh` and shared `jq` helpers in `lib/`).
- `tests/`: `bats` suites. `tests/build.bats` fails when a committed output differs from a fresh build.

## Development

Requirements: `bash`, `jq`, [`bats-core`](https://github.com/bats-core/bats-core) for tests and `shellcheck` for lint.

```sh
make build   # regenerate qml/ and rust/ from tokens/
make test    # token structure, contrast floors, build freshness
make lint    # shellcheck the scripts
```

The [gallery](docs/gallery.md) shows every token, icon and component
from this checkout before a release is tagged:

```sh
make gallery-qml    # tokens, theme, icons and component pages
make gallery-rust   # token tables, icons and styled GTK widgets
```

QML tests run when `qmltestrunner` is installed, and CI skips them otherwise:

```sh
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/qml
```

To change a token, edit `tokens/`, run `make build test`, and commit the tokens together with the regenerated outputs. Then tag a release and bump the submodule or tag in each consumer.

## Security

This repository runs no network code. `scripts/build` reads `tokens/` with `jq` and writes only under `qml/` and `rust/` (or under the directory you pass as its argument). Consumers copy files only: the QML singleton holds colors and numbers, and the Rust crate holds string and number constants. Neither reads secrets, opens connections or runs other programs.

## Contributing

Issues and pull requests are welcome. For a token change, include the regenerated `qml/` and `rust/` outputs, and run `make test lint` first.

## License

[MIT](LICENSE) © 2026 Fernando Moreira
