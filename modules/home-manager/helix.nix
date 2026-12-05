{ pkgs, ... }:

{
  programs.helix = {
    enable = true;
    settings = {
      theme = "dark_plus";
      editor = {
        cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };
        soft-wrap.enable = true;
        file-picker = {
          hidden = false;
        };
      };
    };
    # themes = {
    #   autumn_night_transparent = {
    #     "inherits" = "autumn_night";
    #     "ui.background" = { };
    #   };
    # };
    languages = {
      language = [
        {
          name = "nix";
          auto-format = true;
          formatter.command = "${pkgs.nixfmt-rs}/bin/nixfmt";
        }
        {
          name = "rust";
          language-servers = [ "rust-analyzer" ];
        }
        {
          name = "java";
          language-servers = [ "jdtls" ];
        }
        {
          name = "typescript";
          auto-format = true;
        }
        {
          name = "tsx";
          auto-format = true;
        }
        {
          name = "javascript";
          auto-format = true;
        }
        {
          name = "jsx";
          auto-format = true;
        }
      ];
      language-server = {
        jdtls = {
          command = "${pkgs.jdt-language-server}/bin/jdtls";
        };
        typescript-language-server = {
          command = "${pkgs.typescript-language-server}/bin/typescript-language-server";
          args = [ "--stdio" ];
          config.hostInfo = "helix";
        };
      };
    };
  };
}
