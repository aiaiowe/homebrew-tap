<img src="https://aiaiowe.uk/img/sensor-mark.svg" width="72" alt="AIAIOWE Sensor logo">

# aiaiowe/homebrew-tap

The Homebrew tap for the [AIAIOWE sensor](https://github.com/aiaiowe/sensor).

```sh
brew install aiaiowe/tap/aiaiowe-sensor
aiaiowe-install
```

`brew` downloads a signed release. `aiaiowe-install` checks its hardware-key
signature and starts it. Upgrades, rollback and why there are two commands:
[upgrade.md](https://github.com/aiaiowe/sensor/blob/main/docs/upgrade.md).

## Rules

- `Formula/aiaiowe-sensor.rb` is generated from the release's root-signed `SHA256SUMS`. Nobody edits it by hand: CI generates it again and compares.
- Every commit on `main` is signed by a hardware-held root key listed in `trust/allowed_signers`. No CI token or AI agent can write to `main`.
- `trust/` is a copy of the keys in [aiaiowe/trust](https://github.com/aiaiowe/trust). CI fails if they differ.
- The genesis commit of this repository is pinned in the sensor repository, in `release/tap-genesis`.
