# zed.nix
{ config, ... }:

{
  programs.zed-editor = {
    enable = true;
    # zed-editor is installed system-wide in apps/apps.nix (desktop targets only).
    package = null;

    extensions = [
      "colored-zed-icons-theme"
      "dockerfile"
      "html"
      "java"
      "nix"
      "toml"
    ];

    userSettings = {
      # Appearance
      proxy = "";
      search = {
        center_on_match = true;
        regex = true;
      };
      diagnostics = {
        inline = {
          enabled = true;
        };
      };
      prettier = {
        allowed = true;
      };
      semantic_tokens = "combined";
      middle_click_paste = false;
      colorize_brackets = true;
      completion_menu_scrollbar = "always";
      inlay_hints = { };
      completion_menu_item_kind = "symbol";
      format_on_save = "on";
      indent_guides = {
        enabled = true;
      };
      soft_wrap = "editor_width";
      toolbar = {
        code_actions = true;
      };
      mouse_wheel_zoom = true;
      scroll_beyond_last_line = "vertical_scroll_margin";
      reveal_if_open = true;
      accessible_mode = true;
      theme = {
        mode = "system";
        light = "Ayu Light";
        dark = "Ayu Dark";
      };
      icon_theme = "Colored Zed Icons Theme Dark";

      # Workspace & UI
      title_bar = {
        show_menus = true;
        show_branch_status_icon = true;
      };
      tabs = {
        file_icons = true;
        git_status = true;
      };
      status_bar = {
        line_endings_button = true;
        active_encoding_button = "enabled";
      };
      project_panel = {
        sort_order = "extension";
        folder_indicator = "both";
        dock = "left";
        git_status_indicator = true;
        diagnostic_badges = true;
      };
      git_panel = {
        file_icons = true;
      };
      terminal = {
        show_count_badge = true;
        starts_open = true;
      };
      diff_view_style = "unified";

      # AI & Agents
      disable_ai = false;
      agent = {
        dock = "right";
        threads_sidebar = {
          position = "right";
        };
      };
      agent_servers = {
        antigravity-acp = {
          favorite_config_option_values = {
            mode = [ "auto" ];
          };
          type = "custom";
          command = "${config.home.homeDirectory}/.nix-profile/bin/agy";
          args = [
            "acp"
            "--process-per-session"
          ];
          default_config_options = {
            mode = "auto";
          };
        };
      };

      # Language Servers
      lsp = {
        jdtls = {
          settings = {
            jdtls_launcher = "${config.home.homeDirectory}/.nix-profile/bin/jdtls";
            lombok_jar = "${config.home.homeDirectory}/.nix-profile/share/java/lombok.jar";
          };
        };
      };
    };
  };
}
