{ pkgs, ... }:

{
  programs.nixvim = {
    enable = true;

    # Reuse the system's pkgs instead of nixvim's own pinned nixpkgs,
    # to avoid the "nixpkgs.source affected by follows" warning.
    nixpkgs.pkgs = pkgs;

    # Leader must be set before keymaps are registered.
    globals = {
      mapleader = " ";
      maplocalleader = " ";
    };

    # CLI tools the plugins shell out to. Baking these in means nothing
    # has to be fetched at runtime.
    extraPackages = with pkgs; [
      ripgrep # telescope live_grep
      fd # telescope find_files
      wl-clipboard # system clipboard on Wayland (KDE + Hyprland)
      prettierd # JS/TS/HTML/CSS/JSON/MD formatting
      prettier # fallback if prettierd misbehaves
      black
      ruff
      nixfmt
    ];

    colorschemes.tokyonight = {
      enable = true;
      settings = {
        style = "night"; # storm, moon, night, day
        transparent = true;
        terminal_colors = true;
      };
    };

    plugins = {
      lualine.enable = true;

      # Icons for neo-tree / telescope. Newer nixvim split this out of the
      # consuming plugins, so it needs enabling explicitly.
      web-devicons.enable = true;

      # Shows available keybinds after a prefix key. Useful safety net
      # when memory goes blank under pressure.
      which-key.enable = true;

      # LSP
      lsp = {
        enable = true;
        servers = {
          # Python
          pyright.enable = true;
          ruff.enable = true; # fast linting + organize imports

          # Web / fullstack
          ts_ls.enable = true; # TypeScript + JavaScript
          eslint.enable = true;
          html.enable = true;
          cssls.enable = true;
          tailwindcss.enable = true;
          jsonls.enable = true;

          # Misc
          bashls.enable = true;
          nil_ls.enable = true; # Nix
          marksman.enable = true; # Markdown
        };
      };

      # Rustaceanvim - full-featured Rust support
      rustaceanvim = {
        enable = true;
        settings = {
          server.default_settings.rust-analyzer = {
            cargo.allFeatures = true;
            checkOnSave = true;
            check.command = "clippy";
            inlayHints = {
              closingBraceHints.enable = true;
              parameterHints.enable = true;
              typeHints.enable = true;
            };
            procMacro.enable = true;
          };
        };
      };

      # Formatting. Deliberately NOT format-on-save: reformatting someone
      # else's file on save produces a huge noisy diff. Format explicitly
      # with <leader>fm instead.
      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            javascript = [ "prettierd" ];
            javascriptreact = [ "prettierd" ];
            typescript = [ "prettierd" ];
            typescriptreact = [ "prettierd" ];
            html = [ "prettierd" ];
            css = [ "prettierd" ];
            scss = [ "prettierd" ];
            json = [ "prettierd" ];
            jsonc = [ "prettierd" ];
            yaml = [ "prettierd" ];
            markdown = [ "prettierd" ];
            python = [ "ruff_format" ];
            nix = [ "nixfmt" ];
          };
        };
      };

      # Completions
      cmp = {
        enable = true;
        autoEnableSources = true;
        settings.sources = [
          { name = "nvim_lsp"; }
          { name = "path"; }
          { name = "buffer"; }
        ];
        settings.mapping = {
          "<C-Space>" = "cmp.mapping.complete()";
          "<C-e>" = "cmp.mapping.close()";
          "<CR>" = "cmp.mapping.confirm({ select = false })";
          "<Tab>" = "cmp.mapping.select_next_item()";
          "<S-Tab>" = "cmp.mapping.select_prev_item()";
        };
      };

      # Treesitter for better syntax highlighting.
      # Grammars come from nix (grammarPackages defaults to allGrammars),
      # so ensure_installed is left empty to stop nvim-treesitter trying to
      # compile grammars at runtime.
      treesitter = {
        enable = true;
        settings.ensure_installed = [ ];
      };

      # File explorer
      neo-tree.enable = true;

      # Fuzzy finder
      telescope.enable = true;

      # Git integration
      gitsigns.enable = true;

      # Autopairs
      nvim-autopairs.enable = true;
    };

    # Keymaps for LSP
    keymaps = [
      { mode = "n"; key = "gd"; action = "<cmd>lua vim.lsp.buf.definition()<CR>"; options.desc = "Go to definition"; }
      { mode = "n"; key = "gr"; action = "<cmd>Telescope lsp_references<CR>"; options.desc = "Go to references"; }
      { mode = "n"; key = "gi"; action = "<cmd>lua vim.lsp.buf.implementation()<CR>"; options.desc = "Go to implementation"; }
      { mode = "n"; key = "gt"; action = "<cmd>lua vim.lsp.buf.type_definition()<CR>"; options.desc = "Go to type definition"; }
      { mode = "n"; key = "K"; action = "<cmd>lua vim.lsp.buf.hover()<CR>"; options.desc = "Hover documentation"; }
      { mode = "n"; key = "<leader>rn"; action = "<cmd>lua vim.lsp.buf.rename()<CR>"; options.desc = "Rename symbol"; }
      { mode = "n"; key = "<leader>ca"; action = "<cmd>lua vim.lsp.buf.code_action()<CR>"; options.desc = "Code action"; }
      { mode = "n"; key = "<leader>e"; action = "<cmd>lua vim.diagnostic.open_float()<CR>"; options.desc = "Show diagnostics"; }
      { mode = "n"; key = "[d"; action = "<cmd>lua vim.diagnostic.goto_prev()<CR>"; options.desc = "Previous diagnostic"; }
      { mode = "n"; key = "]d"; action = "<cmd>lua vim.diagnostic.goto_next()<CR>"; options.desc = "Next diagnostic"; }

      # Formatting (explicit, not on save)
      { mode = "n"; key = "<leader>fm"; action = "<cmd>lua require('conform').format({ lsp_fallback = true })<CR>"; options.desc = "Format buffer"; }

      # Telescope - navigation in an unfamiliar codebase
      { mode = "n"; key = "<leader>ff"; action = "<cmd>Telescope find_files<CR>"; options.desc = "Find files"; }
      { mode = "n"; key = "<leader>fg"; action = "<cmd>Telescope live_grep<CR>"; options.desc = "Live grep"; }
      { mode = "n"; key = "<leader>fb"; action = "<cmd>Telescope buffers<CR>"; options.desc = "Buffers"; }
      { mode = "n"; key = "<leader>fw"; action = "<cmd>Telescope grep_string<CR>"; options.desc = "Grep word under cursor"; }
      { mode = "n"; key = "<leader>fs"; action = "<cmd>Telescope lsp_document_symbols<CR>"; options.desc = "Document symbols"; }
      { mode = "n"; key = "<leader>fS"; action = "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>"; options.desc = "Workspace symbols"; }
      { mode = "n"; key = "<leader>fd"; action = "<cmd>Telescope diagnostics<CR>"; options.desc = "Diagnostics list"; }
      { mode = "n"; key = "<leader>fo"; action = "<cmd>Telescope oldfiles<CR>"; options.desc = "Recent files"; }

      # Git - useful for "who wrote this and why" in unfamiliar code
      { mode = "n"; key = "<leader>gb"; action = "<cmd>Gitsigns blame_line<CR>"; options.desc = "Blame line"; }
      { mode = "n"; key = "<leader>gp"; action = "<cmd>Gitsigns preview_hunk<CR>"; options.desc = "Preview hunk"; }

      # Neo-tree
      { mode = "n"; key = "<leader>n"; action = "<cmd>Neotree toggle<CR>"; options.desc = "Toggle file tree"; }

      # Quality of life
      { mode = "n"; key = "<Esc>"; action = "<cmd>nohlsearch<CR>"; options.desc = "Clear search highlight"; }
    ];

    opts = {
      number = true;
      relativenumber = true;
      shiftwidth = 2;
      tabstop = 2;
      expandtab = true;
      signcolumn = "yes";
      termguicolors = true;
      cursorline = true;

      # System clipboard - moving code between nvim, a browser, and their machine
      clipboard = "unnamedplus";

      # Searching in an unfamiliar codebase
      ignorecase = true;
      smartcase = true;
      hlsearch = true;
      incsearch = true;

      # Sane splits and scrolling
      splitright = true;
      splitbelow = true;
      scrolloff = 8;

      # Mouse on: handy when someone is pointing at your screen
      mouse = "a";

      undofile = true;
      updatetime = 250;
    };

    # Diagnostic display settings
    diagnostic.settings = {
      virtual_text = true;
      signs = true;
      underline = true;
      update_in_insert = false;
      severity_sort = true;
    };
  };
}
