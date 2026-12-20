# Releasing

There are no versioned releases: every push to `main` publishes the binary to the `latest` release
(`.github/workflows/latest.yml`), and moves its tag to that commit.

## What is published

| Asset | What |
| --- | --- |
| `espeak-web` | armv7 (`armv7-unknown-linux-musleabihf`), static, built with `cargo auditable` |
| `espeak-web.spdx.json` | SBOM of the binary (Syft, SPDX JSON) |
| `SHA256SUMS` | Checksums of the two files above |
| `SHA256SUMS.asc` | Detached GPG signature of `SHA256SUMS` |

The binary has a provenance attestation and an SBOM attestation (`gh attestation verify espeak-web -R
nikarh/espeak-web`, add `--predicate-type https://spdx.dev/Document/v2.3` for the SBOM).

## How it is built

`scripts/build.sh` (`mise run build`): the dated nightly of `rust-toolchain.toml` rebuilds std for the target
(`-Z build-std`, `panic = "immediate-abort"`), zig links it (`cargo zigbuild`), and the script checks that the binary
is static, ARM and carries its list of crates, then writes the SBOM. The tools come from `mise.toml` at pinned
versions. CI runs the same build on every pull request.

Each job of the workflow holds one credential at most: the build has a read-only token and no secrets; the attest job
only GitHub's OIDC token (`actions/attest`); the sign job only the GPG key (`release` environment, no token,
`scripts/sign-release.sh`); the upload job only `contents: write` (`gh`).

## Signing key

| | |
| --- | --- |
| Fingerprint | `3936DD6B3DEE51EF43A744CF1CC08C927F13DFD8` |
| Algorithm | ed25519 (sign) |
| Created | 2026-12-20 |
| Expires | 2029-12-19 |
| Public key | [`signing-key.asc`](signing-key.asc) |

The private key and its passphrase are the `GPG_PRIVATE_KEY` and `GPG_PASSPHRASE` secrets of the `release` environment,
which only `main` and `v*` tags may use.
