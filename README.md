> [!IMPORTANT]
> Remove this line to confirm you've reviewed this PR before submitting.

# Delta

[![Zed](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/zed-industries/zed/main/assets/badge/v0.json)](https://zed.dev)
[![CI](https://github.com/zed-industries/zed/actions/workflows/run_tests.yml/badge.svg)](https://github.com/zed-industries/zed/actions/workflows/run_tests.yml)

Delta is a customized build of [Zed](https://github.com/zed-industries/zed), Zed's AI
coding environment. It keeps Zed's editor, agent panel and language-server
integration, and adds the QENEX seat binding described below.

This repository is a fork of `zed-industries/zed`. Upstream commits are merged in
regularly, so the delta between this fork and upstream stays small and reviewable.

---

### Delta vs. Zed

| Area | Delta |
| --- | --- |
| Application name | `Delta` (`paths::APP_NAME`) |
| Executable | `delta.exe` (Windows), `delta` (macOS, Linux) |
| User data | `%LOCALAPPDATA%\Delta`, `%APPDATA%\Delta` (Windows), `~/.config/delta` (Linux) |
| Logs | `Delta.log` |
| Windows app ID | `Delta-Editor-Stable` |
| Extra features | QENEX seat binding (see `docs/qenex-seat-binding.md`) |

The application name and the executable name are tied together: `crates/zed/src/main.rs`
asserts that `paths::APP_NAME_LOWERCASE` matches `CARGO_BIN_NAME`, so renaming one
requires renaming the other.

### Building Delta from source

Requirements are the same as upstream Zed's (see
[Building Zed for Windows](./docs/src/development/windows.md)): a Rust toolchain
(`rust-toolchain.toml` pins it), Visual Studio 2022 build tools with the Windows SDK,
and CMake.

```sh
# Release build of the editor and the CLI.
cargo build --release --package zed --package cli

# Run it.
./target/release/delta.exe
```

`script/build-delta.ps1` wraps the same build and assembles a distributable
directory (`target/delta-<version>-windows-<arch>/`) containing `delta.exe` and the
CLI under `bin/delta.exe`.

### QENEX seat binding

When `QENEX_SEAT` and `QENEX_SEAT_WORKSPACE` are set, Delta keeps all of its
writable state inside that seat's workspace instead of the user's global
directories. See [docs/qenex-seat-binding.md](./docs/qenex-seat-binding.md).

---

## Upstream Zed

Welcome to Zed, a high-performance, multiplayer code editor from the creators of [Atom](https://github.com/atom/atom) and [Tree-sitter](https://github.com/tree-sitter/tree-sitter).

---

### Installation

On macOS, Linux, and Windows you can [download Zed directly](https://zed.dev/download) or install Zed via your local package manager ([macOS](https://zed.dev/docs/installation#macos)/[Linux](https://zed.dev/docs/linux#installing-via-a-package-manager)/[Windows](https://zed.dev/docs/windows#package-managers)).

Other platforms are not yet available:

- Web ([tracking discussion](https://github.com/zed-industries/zed/discussions/26195))

### Developing Zed

- [Building Zed for macOS](./docs/src/development/macos.md)
- [Building Zed for Linux](./docs/src/development/linux.md)
- [Building Zed for Windows](./docs/src/development/windows.md)

### Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for ways you can contribute to Zed.

Also... we're hiring! Check out our [jobs](https://zed.dev/jobs) page for open roles.

### Licensing

Zed source code is licensed primarily under GPL-3.0-or-later, with Apache-2.0 components where marked.

License information for third party dependencies must be correctly provided for CI to pass.

We use [`cargo-about`](https://github.com/EmbarkStudios/cargo-about) to automatically comply with open source licenses. If CI is failing, check the following:

- Is it showing a `no license specified` error for a crate you've created? If so, add `publish = false` under `[package]` in your crate's Cargo.toml.
- Is the error `failed to satisfy license requirements` for a dependency? If so, first determine what license the project has and whether this system is sufficient to comply with this license's requirements. If you're unsure, ask a lawyer. Once you've verified that this system is acceptable add the license's SPDX identifier to the `accepted` array in `script/licenses/zed-licenses.toml`.
- Is `cargo-about` unable to find the license for a dependency? If so, add a clarification field at the end of `script/licenses/zed-licenses.toml`, as specified in the [cargo-about book](https://embarkstudios.github.io/cargo-about/cli/generate/config.html#crate-configuration).

## Sponsorship

Zed is developed by **Zed Industries, Inc.**, a for-profit company.

If you’d like to financially support the project, you can do so via GitHub Sponsors.
Sponsorships go directly to Zed Industries and are used as general company revenue.
There are no perks or entitlements associated with sponsorship.
