# Argent Cloud CLI

[Argent Cloud](https://argent.swmansion.com/cloud/) gives you iOS simulators hosted in the cloud. This repository hosts the releases of `argent-cloud`, the command-line client for Argent Cloud.

Read the [Argent Cloud docs](https://docs.swmansion.com/argent/docs/cloud/fundamentals/installation/) to set it up.

## Install

```sh
curl -fsSL https://github.com/software-mansion/argent-cloud/releases/latest/download/install.sh | sh
```

The script installs the latest release to `~/.local/bin/argent-cloud` and checks it against `SHA256SUMS`. If `~/.local/bin` is missing from your `PATH`, the script prints the line to add to your shell profile. If you have `~/.local/bin/sim-remote`, the script replaces it with a link to `argent-cloud`.

To install a specific version, set `ARGENT_CLOUD_VERSION`:

```sh
curl -fsSL https://github.com/software-mansion/argent-cloud/releases/latest/download/install.sh | ARGENT_CLOUD_VERSION=v1.4.0 sh
```

Supported platforms:

- macOS on Apple silicon
- Linux on x86_64 or arm64, with glibc 2.35 or newer

To log in and boot your first simulator, follow the [installation guide](https://docs.swmansion.com/argent/docs/cloud/fundamentals/installation/) and [Getting started](https://docs.swmansion.com/argent/docs/cloud/fundamentals/getting-started/).

### Manual download

Download the asset for your platform from the [latest release](https://github.com/software-mansion/argent-cloud/releases/latest), check it against `SHA256SUMS`, make it executable, and save it as `argent-cloud` on your `PATH`.

| Asset                                    | Platform             |
| ---------------------------------------- | -------------------- |
| `argent-cloud-aarch64-apple-darwin`      | macOS, Apple silicon |
| `argent-cloud-x86_64-unknown-linux-gnu`  | Linux, x86_64        |
| `argent-cloud-aarch64-unknown-linux-gnu` | Linux, arm64         |

## Previous name

The CLI was named `sim-remote` and this repository was `sim-remote-releases`. Old download links keep working, and releases still include `sim-remote-<triple>` assets for now.
