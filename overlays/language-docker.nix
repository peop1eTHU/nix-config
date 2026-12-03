_: final: prev: {
  haskell = prev.haskell // {
    packageOverrides = final.lib.composeExtensions prev.haskell.packageOverrides (
      _hfinal: hprev: {
        # WA-043: Allow GHC's time 1.14 until nixpkgs includes 5e68fa497a66.
        language-docker = final.haskell.lib.doJailbreak hprev.language-docker;
      }
    );
  };
}
