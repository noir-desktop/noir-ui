# Noir UI

Every Noir app copies the same colors and motion numbers by hand, and each copy drifts: a tweak lands in one app and never reaches the others. Noir UI is the single source of those tokens. Edit `tokens/`, run `scripts/build`, commit the outputs, and every consumer reads the same numbers.

## Layout

- `tokens/`: the source of truth (`palette.json` colors per variant, `syntax.json` syntax roles as palette paths, `motion.json` motion durations and curve).
- `scripts/`: the generator (`build` writes every output; `qml.sh` and `rust.sh` hold one function each; `lib/` holds the shared `jq` helpers).
- `qml/`: generated QML singleton (`Tokens`), committed so consumers need no build step.
- `rust/`: generated crate sources plus `Cargo.toml`, committed so consumers need no build step.
- `tests/`: `bats` suites. `tests/build.bats` fails when a committed output drifts from a fresh build.

## Development

Requirements: `bash`, `jq`, [`bats-core`](https://github.com/bats-core/bats-core) for tests, `shellcheck` for lint.

```sh
make build   # regenerate qml/ and rust/ from tokens/
make test    # token checks, contrast, build freshness
make lint    # shellcheck the scripts
```

To change a token, edit `tokens/`, run `make build test` and commit the tokens together with the regenerated outputs.
