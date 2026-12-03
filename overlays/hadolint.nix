_: final: prev: {
  haskell = prev.haskell // {
    packageOverrides = final.lib.composeExtensions prev.haskell.packageOverrides (
      _hfinal: hprev: {
        # WA-043: Allow GHC 9.12's bundled time 1.14 and Cabal-syntax 3.14.
        language-docker = final.haskell.lib.doJailbreak hprev.language-docker;
        spdx = final.haskell.lib.doJailbreak hprev.spdx;
      }
    );
  };
}
