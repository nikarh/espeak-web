# espeak-web

This is a primitive web application that listens on `0.0.0.0` on a given `$PORT`, and for every incoming POST request parses the body as text and calls `espeak` CLI command with it as an argument. The command call to `espeak` happens in a mutex lock, so that conflicting texts can not be sent twice.

The purpose of this project is to serve as a glue between `espeak` on my [Roborock] vacuum cleaner and [Home Assistant] without giving [Home Assistant] too much control over the vacuum.

## Download

Every push to `main` builds the binary for the vacuum (armv7, static musl) and publishes it to the
[`latest` release](https://github.com/nikarh/espeak-web/releases/tag/latest):

| File | What |
| --- | --- |
| `espeak-web` | The binary |
| `espeak-web.spdx.json` | Its SBOM (SPDX JSON): the crates it is built from, also embedded in the binary (`cargo auditable`) |
| `SHA256SUMS`, `SHA256SUMS.asc` | Checksums of both, and their GPG signature |

### Verify downloads

The files are signed with the project's release key (ed25519, `3936DD6B3DEE51EF43A744CF1CC08C927F13DFD8`,
[`docs/signing-key.asc`](docs/signing-key.asc)), and the binary carries GitHub attestations of where it was built:

```sh
base=https://github.com/nikarh/espeak-web/releases/download/latest
curl -fLO "$base/espeak-web" -fLO "$base/SHA256SUMS" -fLO "$base/SHA256SUMS.asc"
curl -fsSL https://raw.githubusercontent.com/nikarh/espeak-web/main/docs/signing-key.asc | gpg --import
gpg --verify SHA256SUMS.asc SHA256SUMS
sha256sum --check --ignore-missing SHA256SUMS
gh attestation verify espeak-web -R nikarh/espeak-web
```

[docs/releasing.md](docs/releasing.md) says how it is built and published.

## Related

- https://github.com/Hypfer/Valetudo/issues/114

## License
 
Except where noted (below and/or in individual files), all code in this repository is dual-licensed at your option under either:

* MIT License ([LICENSE-MIT](LICENSE-MIT) or [http://opensource.org/licenses/MIT](http://opensource.org/licenses/MIT))
* Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or [http://www.apache.org/licenses/LICENSE-2.0](http://www.apache.org/licenses/LICENSE-2.0))

[Roborock]: https://en.wikipedia.org/wiki/Roborock
[Home Assistant]: https://www.home-assistant.io/
