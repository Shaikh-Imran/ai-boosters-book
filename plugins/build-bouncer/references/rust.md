# Rust: Cargo

| Task | Command |
|---|---|
| Build | `cargo build -q --message-format=short 2>&1 | grep -E '(^|: )error'` |
| Check | `cargo check -q --message-format=short 2>&1 | grep -E '(^|: )error'` |
| Test | `cargo test -q 2>&1 | grep -vE '^(running |test result: ok|\s*$|\.+$)'` |
| Clippy | `cargo clippy -q --message-format=short -- -D warnings` (lints are the point, so warnings stay) |
| Clean | `cargo clean -q` |

`-q` hides `Compiling ...` lines but not warnings, so grep for errors. Take the verdict from `${PIPESTATUS[0]}`.
