{
  lib,
  pkgs,
  ...
}:
let
  plannotatorVersion = "0.29.17";
  plannotatorAssets = {
    "x86_64-linux" = {
      asset = "linux-x64";
      hash = "sha256-ioJfytqitjMM1nuEGmun836zvRxMG1ePrxbKKLET1rs=";
    };
    "aarch64-linux" = {
      asset = "linux-arm64";
      hash = "sha256-fFoQY5fDExKYf4UjQmW3l19X0Z58SGM/rrkOJ1WVKX4=";
    };
  };
  plannotatorAsset =
    plannotatorAssets.${pkgs.stdenv.hostPlatform.system}
      or (throw "plannotator: no pinned asset/hash for ${pkgs.stdenv.hostPlatform.system}");
  plannotator = pkgs.stdenvNoCC.mkDerivation {
    pname = "plannotator";
    version = plannotatorVersion;
    src = pkgs.fetchurl {
      url = "https://github.com/backnotprop/plannotator/releases/download/v${plannotatorVersion}/plannotator-${plannotatorAsset.asset}";
      inherit (plannotatorAsset) hash;
    };
    dontUnpack = true;
    dontStrip = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    buildInputs = [ pkgs.glibc ];
    installPhase = ''
      mkdir -p $out/bin
      cp $src $out/bin/plannotator
      chmod +x $out/bin/plannotator
    '';
  };

  projectmem = pkgs.python3Packages.buildPythonPackage rec {
    pname = "projectmem";
    version = "0.3.7";
    format = "wheel";
    src = pkgs.fetchurl {
      url = "https://files.pythonhosted.org/packages/bd/0c/e7e78c360bc82a622128a7812dc7eeff0909bdd3f84b9a2d2a365e568a40/projectmem-0.3.7-py3-none-any.whl";
      hash = "sha256-DezUWVswHZ/um3mknAFRQ7VO1Thr9Ll3LKWA0DsB0ls=";
    };
    propagatedBuildInputs = with pkgs.python3Packages; [
      mcp
      typer
      watchdog
    ];
    doCheck = false;
    pythonImportsCheck = [ "projectmem" ];
    meta = with pkgs.lib; {
      homepage = "https://projectmem.dev";
      license = licenses.mit;
      mainProgram = "pjm";
    };
  };

  wayfinderSrc = pkgs.fetchFromGitHub {
    owner = "mattpocock";
    repo = "skills";
    rev = "1f8d61cb8488f474a657391d7d7bdb78a36642d7";
    hash = "sha256-8d1HbbAKN5CIq2dzSpKOCoar/HFWhslqxN1TfFJx8TE=";
  };

  simpleEnglishSrc = pkgs.fetchFromGitHub {
    owner = "AminBlg";
    repo = "SimpleEnglish";
    rev = "300432a9e4c473229a7049ab61b8ca2522d9214c";
    hash = "sha256-/2IZGQg5RaXsbB2a+anFlD6lLFIOuBzJxXCZVDNhW8I=";
  };

  skills = [
    {
      name = "simple-english";
      source = "${simpleEnglishSrc}/skills/simple-english";
    }
    {
      name = "wayfinder";
      source = "${wayfinderSrc}/skills/engineering/wayfinder";
    }
    {
      name = "grilling";
      source = "${wayfinderSrc}/skills/productivity/grilling";
    }
    {
      name = "domain-modeling";
      source = "${wayfinderSrc}/skills/engineering/domain-modeling";
    }
    {
      name = "research";
      source = "${wayfinderSrc}/skills/engineering/research";
    }
    {
      name = "prototype";
      source = "${wayfinderSrc}/skills/engineering/prototype";
    }
    {
      name = "handoff";
      source = "${wayfinderSrc}/skills/productivity/handoff";
    }
    {
      name = "improve-codebase-architecture";
      source = "${wayfinderSrc}/skills/engineering/improve-codebase-architecture";
    }
    {
      name = "setup-matt-pocock-skills";
      source = "${wayfinderSrc}/skills/engineering/setup-matt-pocock-skills";
    }
    {
      name = "grill-with-docs";
      source = "${wayfinderSrc}/skills/engineering/grill-with-docs";
    }
    {
      name = "wait-what";
      source = "${wayfinderSrc}/skills/productivity/wait-what";
    }
    {
      name = "tdd";
      source = "${wayfinderSrc}/skills/engineering/tdd";
    }
    {
      name = "to-spec";
      source = "${wayfinderSrc}/skills/engineering/to-spec";
    }
    {
      name = "to-tickets";
      source = "${wayfinderSrc}/skills/engineering/to-tickets";
    }
    {
      name = "implement";
      source = "${wayfinderSrc}/skills/engineering/implement";
    }
    {
      name = "implement-spec";
      source = "${wayfinderSrc}/skills/engineering/implement-spec";
    }
    {
      name = "code-review";
      source = "${wayfinderSrc}/skills/engineering/code-review";
    }
    {
      name = "pr";
      source = "${wayfinderSrc}/skills/engineering/pr";
    }
    {
      name = "retro";
      source = "${wayfinderSrc}/skills/engineering/retro";
    }
    {
      name = "codebase-design";
      source = "${wayfinderSrc}/skills/engineering/codebase-design";
    }
    {
      name = "diagnosing-bugs";
      source = "${wayfinderSrc}/skills/engineering/diagnosing-bugs";
    }
    {
      name = "triage";
      source = "${wayfinderSrc}/skills/engineering/triage";
    }
    {
      name = "wizard";
      source = "${wayfinderSrc}/skills/engineering/wizard";
    }
    {
      name = "to-questionnaire";
      source = "${wayfinderSrc}/skills/productivity/to-questionnaire";
    }
    {
      name = "writing-for-agents";
      source = "${wayfinderSrc}/skills/productivity/writing-for-agents";
    }
  ];
in
{
  home = {
    packages = [
      plannotator
      projectmem
      pkgs.codegraph
      pkgs.context-mode
      pkgs.herdr
      pkgs.opencode
      pkgs.opencode-desktop
    ];

    sessionVariables = {
      NO_ANON_PING = "1";
      PLANNOTATOR_UPDATE_CHECK = "0";
      PLANNOTATOR_SHARE = "disabled";
      PLANNOTATOR_JINA = "0";
    };

    file = lib.listToAttrs (
      map (s: {
        name = ".agents/skills/${s.name}";
        value = {
          inherit (s) source;
          recursive = true;
        };
      }) skills
    );
  };

  xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai/config.json";
    plugin = [
      "context-mode@1.0.143"
    ];
    mcp = {
      codegraph = {
        type = "local";
        command = [
          "codegraph"
          "serve"
          "--mcp"
        ];
        enabled = true;
      };
      projectmem = {
        type = "local";
        command = [ "${projectmem}/bin/pjm-mcp" ];
        enabled = true;
      };
    };
    lsp = {
      nix = {
        command = [ "nil" ];
        extensions = [ ".nix" ];
      };
    };
  };
}
