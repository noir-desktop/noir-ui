# Noir UI

Every Noir app copies the same colors and motion numbers by hand, and each copy drifts: a tweak lands in one app and never reaches the others. Noir UI is the single source of those tokens. Edit `tokens/`, run `scripts/build`, commit the outputs, and every consumer reads the same numbers.

Status: `0.1.0`, before 1.0. Tokens can still change between releases.

## Layout

- `tokens/`: the source of truth (`palette.json` colors per variant, `syntax.json` syntax roles as palette paths, `motion.json` motion durations and curve).
- `scripts/`: the generator (`build` writes every output; `qml.sh` and `rust.sh` hold one function each; `lib/` holds the shared `jq` helpers).
- `qml/`: generated QML singleton (`Tokens`), committed so consumers need no build step.
- `rust/`: generated crate sources plus `Cargo.toml`, committed so consumers need no build step.
- `tests/`: `bats` suites. `tests/build.bats` fails when a committed output drifts from a fresh build.

## Usage

### QML (shell, greeter, SDDM theme)

Add this repository as a submodule next to the consumer:

```sh
git submodule add https://github.com/noir-desktop/noir-ui.git vendor/noir-ui
```

Import the generated directory by path, then read the singleton:

```qml
import "../../vendor/noir-ui/qml"

Rectangle {
    color: Tokens.dark.surface.base
}
```

`Tokens` exposes `dark` and `light` objects with the roles of `palette.json` (`Tokens.dark.accent.primary`, `Tokens.dark.ansi.normal.red`) plus the motion values (`Tokens.cascadeStepMs`, `Tokens.curve`).

### Rust (launcher, lock)

Depend on the tag:

```toml
noir-ui = { git = "https://github.com/noir-desktop/noir-ui", tag = "v0.1.0" }
```

For development against a sibling checkout, override the source in the consumer `.cargo/config.toml`:

```toml
paths = ["../noir-ui/rust"]
```

The crate exposes `noir_ui::tokens::{dark, light, motion}`:

```rust
use noir_ui::tokens::{dark, motion};

let accent = dark::ACCENT_PRIMARY;
let step: u32 = motion::CASCADE_STEP_MS;
```

## Development

Requirements: `bash`, `jq`, [`bats-core`](https://github.com/bats-core/bats-core) for tests, `shellcheck` for lint.

```sh
make build   # regenerate qml/ and rust/ from tokens/
make test    # token checks, contrast, build freshness
make lint    # shellcheck the scripts
```

QML tests run when `qmltestrunner` is installed, and CI skips them otherwise:

```sh
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/qml
```

To change a token, edit `tokens/`, run `make build test` and commit the tokens together with the regenerated outputs. To add a consumer, follow the submodule (QML) or tag (Rust) steps above; do not copy values by hand.

## Security

This repository runs no network code. `scripts/build` reads `tokens/` with `jq` and writes only under `qml/` and `rust/` (or the directory you pass). Consumers copy files only: the QML singleton ships colors and numbers, the Rust crate ships string and number constants. Neither phones home, reads secrets, nor runs other programs.

## License

[MIT](LICENSE) © 2026 Fernando Moreira
