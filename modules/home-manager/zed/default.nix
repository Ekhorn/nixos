{ pkgs, lib, ... }:

let
  tools = import ./tools.nix { inherit lib; };
  generate = import ./generate-skill.nix { inherit lib; };
  patch = rec {
    name = "openai-compatible-model-discovery";
    base = "610ea4b8de1c6e887f03563f067278002f41256e"; # compat-v1.30.2
    head_ = "012d6d5c775940d1205103030bd716fb6680cfd4";
    url = "https://github.com/ekhorn/zed/compare/${base}...${head_}.patch";
    hash = "sha256-0R14XrMEDQEzF4qOOoOIa3K/A8tw8P6YUNT3uGbr8Kw=";
  };
in
{
  programs.zed-editor = {
    enable = true;
    mutableUserSettings = false;
    extensions = [
      "groovy"
      "java"
      "latex"
      "ltex"
      "mdx"
      "nix"
      "toml"
    ];
    package = pkgs.zed-editor.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ (pkgs.fetchpatch { inherit (patch) url hash; }) ];
    });
    themes = {
      dark = ./theme.json;
    };
    mutableUserKeymaps = false; # setting to true is unreliable
    userKeymaps = import ./keymap.nix;
    userSettings = {
      auto_update = false;
      format_on_save = "off";

      ui_font_size = 14;
      buffer_font_size = 14;
      theme = {
        mode = "dark";
        light = "One Light";
        dark = "Zed Dark";
      };
      show_whitespaces = "all";
      soft_wrap = "editor_width";
      scrollbar = {
        axes = {
          horizontal = false;
        };
      };
      outline_panel = {
        button = false;
      };
      collaboration_panel = {
        button = false;
      };
      language_models = {
        ollama = {
          api_url = "http://desktop:32103";
          auto_discover = true;
        };
        openai_compatible = {
          gufo = {
            api_url = "http://desktop:32100/v1";
          };
        };
      };

      agent = {
        enable_feedback = false;
        show_turn_stats = true;
        sandbox_permissions = {
          allow_unsandboxed = true;
        };
        tool_permissions = {
          default = "confirm";
          tools = tools.gated;
        };
      };

      languages = {
        Nix = {
          format_on_save = "on";
          language_servers = [
            "nil"
            "!nixd"
          ];
          formatter = {
            external = {
              command = "${pkgs.nixfmt-rs}/bin/nixfmt";
              arguments = [
                "--quiet"
                "--"
              ];
            };
          };
        };
      };

      lsp = {
        nil = {
          settings = {
            # Run `nix flake archive` automatically instead of asking whenever
            # flake inputs are missing from the store.
            nix.flake.autoArchive = true;
          };
        };
        texlab = {
          settings = {
            texlab = {
              build = {
                onSave = true;
                forwardSearchAfter = true;
                executable = "pdflatex";
                args = [
                  "-synctex=1"
                  "-recorder"
                  "%f"
                ];
              };
              forwardSearch = {
                executable = "zathura";
                args = [
                  "--synctex-forward"
                  "%l:1:%f"
                  "-x"
                  "zed %%{input}:%%{line}"
                  "%p"
                ];
              };
            };
          };
        };
      };

    };
  };

  home.file = {
    # Global agent rules for the Zed agent
    ".config/zed/AGENTS.md".source = pkgs.replaceVars ./GLOBAL.md {
      patterns = generate.mkList tools.patterns;
    };
    # Global agent skills
    ".agents/skills/ask-expert/SKILL.md".source = ./skills/ask-expert.md;
    ".agents/skills/unattended/SKILL.md".source = pkgs.replaceVars ./skills/unattended.md {
      allowed = generate.mkList tools.allowed;
      notAllowed = generate.mkList tools.notAllowed;
    };
    ".agents/skills/nix/SKILL.md".source = ./skills/nix.md;
  };
}
