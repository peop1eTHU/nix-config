{
  config,
  lib,
  pkgs,
  wallpapers,
  ...
}:
let
  lyricsSource = pkgs.fetchFromGitHub {
    name = "noctalia-lyrics-1.3.0";
    owner = "noctalia-dev";
    repo = "official-plugins";
    rev = "d654bef80e9b657b333242c0e112d349db1b2ce2";
    sparseCheckout = [ "lyrics" ];
    hash = "sha256-V2NeagFHaoEWzidw6sv+rttaWSMIuU1JLJY6Z4QTMYs=";
  };
in
{
  # Use the upstream Home Manager module (shipped by home-manager itself) for
  # the package. The config file is not deployed through `programs.noctalia.settings`:
  # that writes a store symlink, so every edit needs a home-manager switch.
  # https://docs.noctalia.dev/noctalia/getting-started/nixos/#home-manager
  programs.noctalia.enable = true;
  # Deploy the baseline as an out-of-store symlink in the config layer. Noctalia
  # never rewrites files under ~/.config/noctalia/, so manual edits hot-reload
  # without a switch, while Settings UI changes stay in the state layer
  # (~/.local/state/noctalia/settings.toml), which loads last and wins - keeping
  # volatile runtime data (wallpaper rotation, widget geometry) out of the repo.
  # Host-specific tweaks are separate config-layer files (~/.config/noctalia/host-<host>.toml).
  xdg.configFile."noctalia/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nix-config/home/linux/gui/base/noctalia/config/config.toml";

  # The local source takes precedence over the official catalog and stays pinned in the store.
  xdg.dataFile."noctalia/plugins/lyrics".source = "${lyricsSource}/lyrics";
  xdg.configFile."noctalia/lyrics.toml".source =
    (pkgs.formats.toml { }).generate "noctalia-lyrics.toml"
      {
        plugins.enabled = [ "noctalia/lyrics" ];
        bar.main.center = [
          "clock"
          "lyrics"
        ];
        bar.main.end =
          lib.filter (widget: widget != "media")
            (lib.importTOML ./config/config.toml).bar.main.end;
        widget.lyrics = {
          type = "noctalia/lyrics:bar";
          display_mode = "toggle";
          auto_size = true;
          min_width = 100;
          max_width = 360;
          show_glyph = true;
          hide_when_no_media = true;
          hide_when_idle = false;
          hide_when_loading = false;
          hide_when_no_lyrics = true;
        };
      };

  # Noctalia v5 is started by niri's spawn-at-startup (see the niri conf), so
  # app2unit is still used to launch desktop entries as systemd user units.
  home.packages = [
    pkgs.app2unit # Launch Desktop Entries (or arbitrary commands) as Systemd user units
    pkgs.playerctl
    pkgs.coreutils
    # Prefer the shared Python environment when it is installed.
    (lib.lowPrio pkgs.python3)
  ]
  ++ (lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
    pkgs.gpu-screen-recorder # recoding screen
  ]);

  home.file."Pictures/Wallpapers".source = pkgs.symlinkJoin {
    name = "wallpapers-with-transparent";
    paths = [ wallpapers ];
    postBuild = ''
      ln -s ${./transparent.png} "$out/transparent.png"
    '';
  };
}
