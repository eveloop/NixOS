final: prev: {
  vesktop = prev.vesktop.override {
    withSystemVencord = true;
    vencord = prev.vencord.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        mkdir -p src/userplugins/WayAFKNext
        cp -r ${
          final.fetchFromGitHub {
            owner = "MuffinTastic";
            repo = "WayAFKNext";
            tag = "v0.3.3";
            hash = "sha256-hSziksogiUxHHmhIdVcrXz8betu3p97LGXsJ0MUti44=";
          }
        }/* src/userplugins/WayAFKNext/
      '';
    });
  };
}
