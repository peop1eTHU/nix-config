{
  config,
  lib,
  pkgs,
  wallpapers,
  ...
}:
let
  lyricsSource = pkgs.fetchFromGitHub {
    name = "source";
    owner = "noctalia-dev";
    repo = "community-plugins";
    rev = "864aca42e1e38f8b6041f0139455d168049b3ae6";
    hash = "sha256-oF0kdGaqUhd2q4draUFm1BCXARBZWNNba5F6sqTqHio=";
  };
  lyricsPlugin = pkgs.runCommand "noctalia-lyrics-1.8.0" { } ''
    cp -r ${lyricsSource}/lyrics $out
    chmod -R u+w $out
    # WA-045: line-synced MPRIS lyrics do not need the upstream 33 ms animation tick.
    substituteInPlace $out/lyrics.luau \
      --replace-fail 'noctalia.setUpdateInterval(33)' 'noctalia.setUpdateInterval(250)'
  '';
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

  # The local source takes precedence over the community catalog and stays pinned in the store.
  xdg.dataFile."noctalia/plugins/lyrics".source = lyricsPlugin;
  xdg.configFile."noctalia/lyrics.toml".source =
    (pkgs.formats.toml { }).generate "noctalia-lyrics.toml"
      {
        plugins.enabled = [ "h465855hgg/lyrics" ];
        plugin_settings."h465855hgg/lyrics" = {
          lyrics_source = "mpris";
          player_allowlist = [ "musicfox*" ];
          candidate_mode = "best";
        };
        bar.main.center = [
          "clock"
          "lyrics"
        ];
        bar.main.end =
          lib.filter (widget: widget != "media")
            (lib.importTOML ./config/config.toml).bar.main.end;
        widget.lyrics = {
          type = "h465855hgg/lyrics:lyrics";
          display_mode = "lyrics";
          animation = "none";
          karaoke_enabled = false;
          show_cues = false;
          show_cover = false;
          show_glyph = true;
          selector_enabled = false;
          hide_when_paused = false;
          hide_when_no_lyrics = true;
          max_chars = 24;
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
