{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{
  programs.lazyvim = {
    enable = true;
    appName = "nvim";
    pluginSource = "latest";
    installCoreDependencies = true;

    # LazyVim extras matching the previous lazyvim.json
    extras = {
      ai.avante.enable = true;
      coding.mini-surround.enable = true;
      coding.yanky.enable = true;
      lang.nix = {
        enable = true;
        installDependencies = true;
      };
      lang.go.enable = true;
      lang.python.enable = true;
      lang.json.enable = true;
    };

    # External binaries needed by plugins
    extraPackages = with pkgs; [
      # avante.nvim runtime deps (web scraping, build features)
      python3
      nodejs
      statix
    ];

    # Custom plugin specs — only what differs from LazyVim defaults
    plugins = {
      # Colorscheme: tokyonight-night (tokyonight is a LazyVim core plugin,
      # already resolved by lazyvim-nix — no extra plugin spec needed)
      colorscheme = inputs.lazyvim-nix.lib.lazyConfig [
        {
          plugin = "LazyVim/LazyVim";
          opts = {
            colorscheme = "tokyonight-night";
          };
        }
      ];

      # avante.nvim with Ollama backend
      avante = inputs.lazyvim-nix.lib.lazyConfig {
        plugin = "yetone/avante.nvim";
        event = "VeryLazy";
        version = false;
        opts = {
          provider = "ollama";
          providers = {
            ollama = {
              endpoint = "https://ollama.com/";
              model = "glm-5.2";
              api_key_name = "OLLAMA_API_KEY";
            };
          };
        };
      };

      # Load at startup: lazyvim-nix's dev dirs are named `owner--repo`, so
      # lazy.nvim can't map `require("trouble")` back to the plugin and never
      # adds it to the runtimepath. Trouble v3 discovers its sources by globbing
      # the runtimepath, so LazyVim's lualine breadcrumbs crash without this.
      trouble = inputs.lazyvim-nix.lib.lazyConfig {
        plugin = "folke/trouble.nvim";
        lazy = false;
      };

      blink = inputs.lazyvim-nix.lib.lazyConfig {
        plugin = "saghen/blink.cmp";
        opts = {
          keymap = {
            preset = "none";

            "<Tab>" = [
              "select_next"
              "snippet_forward"
              "fallback"
            ];
            "<S-Tab>" = [
              "select_prev"
              "snippet_backward"
              "fallback"
            ];
            "<CR>" = [
              "accept"
              "fallback"
            ];
            "<C-e>" = [
              "hide"
              "fallback"
            ];
            "<C-space>" = [
              "show"
              "show_documentation"
              "hide_documentation"
            ];
          };

          completion = {
            list = {
              selection = {
                preselect = false;
              };
            };
          };
        };
      };
    };

    # No custom options/keymaps/autocmds — sticking to LazyVim defaults
  };

  # Make nvim the default editor
  programs.neovim.defaultEditor = true;
}
