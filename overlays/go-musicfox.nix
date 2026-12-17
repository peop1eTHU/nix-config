# WA-046: NetEase changed its playlist detail API on 2026-11-27, leaving
# playlists empty in go-musicfox 5.1.0 (go-musicfox/go-musicfox#698).
# Upstream fixed it in commit be6d839 (netease-music v1.7.0 + /api/v6/playlist/detail),
# and nixos-unstable already ships 5.3.2 with the same hashes below.
# Drop this overlay once the locked nixpkgs ships go-musicfox >= 5.3.2.
_: _final: prev: {
  go-musicfox = prev.go-musicfox.overrideAttrs (
    finalAttrs: _prev: {
      version = "5.3.2";
      src = prev.fetchFromGitHub {
        owner = "go-musicfox";
        repo = "go-musicfox";
        rev = "v${finalAttrs.version}";
        hash = "sha256-84LsnQd9SSXCV9dHJYJ8KutLJLmVi/a2/BkObNDexnw=";
      };
      vendorHash = "sha256-2rXjhMROXX3HqOvrCZqzSBj+tvBs5Wg+ZLijhoTmloc=";
    }
  );
}
