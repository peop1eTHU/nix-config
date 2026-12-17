# Overlays

Overlays for both NixOS and Nix-Darwin.

If you don't know much about overlays, it is recommended to learn the function and usage of overlays
through [Overlays - NixOS & Flakes Book](https://nixos-and-flakes.thiscute.world/nixpkgs/overlays).

## Current Structure

```
overlays/
├── README.md
├── default.nix            # Entrypoint for all overlays
├── computer-use-linux.nix # computer-use-linux from ryan4yin/nur-packages
├── cua-driver.nix         # cua-driver from ryan4yin/nur-packages
├── go-musicfox.nix        # go-musicfox pinned to 5.3.2 for playlist API fix (WA-046)
├── hadolint.nix           # Haskell dependency bounds workaround (WA-043)
└── smartctl-exporter/     # smartctl_exporter pinned to the #329 fix
    └── default.nix
```

## Components

### 1. `default.nix`

The entrypoint imports every overlay file in this directory and applies it to the given arguments.

### 2. Package overlays

- `computer-use-linux.nix`: exposes `computer-use-linux` from the `nur-ryan4yin` flake input.
- `cua-driver.nix`: exposes `cua-driver` from the `nur-ryan4yin` flake input (used by the
  computer-use VMs).
- `go-musicfox.nix`: pins `go-musicfox` to `5.3.2` for the NetEase playlist detail API fix
  ([go-musicfox#698](https://github.com/go-musicfox/go-musicfox/issues/698)) until the locked
  nixpkgs carries it (WA-046).
- `smartctl-exporter/`: pins `prometheus-smartctl-exporter` to the upstream commit carrying PR
  [#329](https://github.com/prometheus-community/smartctl_exporter/pull/329) until nixpkgs provides
  a version containing the fix; see `overlays/smartctl-exporter/default.nix`.
