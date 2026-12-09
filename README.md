# Argent Cloud CLI

[Argent Cloud](https://argent.swmansion.com/cloud/) gives you iOS simulators hosted in the cloud. This repository hosts the releases of `argent-cloud`, the command-line client for Argent Cloud.

Read the [Argent Cloud docs](https://docs.swmansion.com/argent/docs/cloud/fundamentals/installation/) to set it up.

## Install

Install the CLI with npm. This needs Node.js 18 or newer, and on a Mac the Apple silicon build of Node.js:

```sh
npm install -g argent-cloud
```

On a computer without Node.js, or in CI, use the install script:

```sh
curl -fsSL https://github.com/software-mansion/argent-cloud/releases/latest/download/install.sh | sh
```

The script installs the latest release to `~/.local/bin/argent-cloud` and checks it against `SHA256SUMS`. If `~/.local/bin` is missing from your `PATH`, the script prints the line to add to your shell profile. If you have `~/.local/bin/sim-remote`, the script replaces it with a link to `argent-cloud`. The npm package installs only the `argent-cloud` name.

To install a specific version, add it to the npm command (`npm install -g argent-cloud@1.5.1`) or set `ARGENT_CLOUD_VERSION` for the script:

```sh
curl -fsSL https://github.com/software-mansion/argent-cloud/releases/latest/download/install.sh | ARGENT_CLOUD_VERSION=v1.5.1 sh
```

To update to the latest release, run the npm command or the install script again without a version.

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

## License

`argent-cloud` is proprietary software of Software Mansion S.A. Releases from 1.5.2 on include the terms as `LICENSE`, and so do the npm packages.

## Previous name

The CLI was named `sim-remote` and this repository was `sim-remote-releases`. Old download links keep working, and releases still include `sim-remote-<triple>` assets for now.
