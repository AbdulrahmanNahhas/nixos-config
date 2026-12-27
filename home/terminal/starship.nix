_: {
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      "$schema" = "https://starship.rs/config-schema.json";
      add_newline = false;
      palette = "moonlit";
      format = "$username$hostname$directory$git_branch$git_commit$character";
      # Fish hides the right prompt when it would overlap the input.
      right_format = "$git_status$git_state$nix_shell$container$rust$nodejs$bun$deno$python$java$golang$package$cmd_duration$jobs$sudo$status";
      # ANSI colors follow the active Ghostty/Noctalia palette.
      palettes = {
        moonlit = {
          lavender = "bright-purple";
          blue = "bright-blue";
          mint = "bright-green";
          amber = "bright-yellow";
          red = "bright-red";
          muted = "bright-black";
        };
      };
      username = {
        style_user = "fg:amber";
        style_root = "bold fg:red";
        format = "[$user]($style) ";
      };
      hostname = {
        ssh_only = true;
        style = "fg:amber";
        format = "[@$hostname]($style) ";
      };
      directory = {
        style = "bold fg:blue";
        format = "[󰉋 $path]($style)[$read_only](fg:red) ";
        home_symbol = "~";
        read_only = " ";
        truncation_length = 3;
        truncation_symbol = "…/";
        truncate_to_repo = true;
      };
      git_branch = {
        symbol = "";
        style = "fg:lavender";
        format = "[$symbol $branch]($style) ";
        only_attached = true;
        truncation_length = 16;
        truncation_symbol = "…";
      };
      git_commit = {
        only_detached = true;
        tag_disabled = true;
        style = "fg:lavender";
        format = "[@$hash]($style) ";
      };
      git_status = {
        style = "fg:mint";
        format = "([$all_status$ahead_behind]($style))";
        conflicted = "=$count ";
        stashed = "*$count ";
        staged = "+$count ";
        modified = "~$count ";
        renamed = "»$count ";
        deleted = "-$count ";
        untracked = "?$count ";
        ahead = "↑$count ";
        behind = "↓$count ";
        diverged = "↑$ahead_count ↓$behind_count ";
      };
      git_state = {
        style = "bold fg:mint";
        format = "[$state( $progress_current/$progress_total)]($style) ";
      };
      nix_shell = {
        disabled = false;
        symbol = "";
        style = "fg:lavender";
        format = "[$symbol dev]($style) ";
      };
      container = {
        symbol = "";
        style = "fg:blue";
        format = "[$symbol $name]($style) ";
      };
      rust = {
        symbol = " ";
        style = "fg:amber";
        format = "[$symbol$version]($style) ";
      };
      nodejs = {
        symbol = " ";
        style = "fg:mint";
        format = "[$symbol$version]($style) ";
      };
      python = {
        symbol = " ";
        style = "fg:blue";
        format = "[\${symbol}\${version}( $virtualenv)]($style) ";
      };
      cmd_duration = {
        min_time = 2000;
        style = "fg:amber";
        format = "[󰔟 $duration]($style) ";
      };
      jobs = {
        symbol = "";
        number_threshold = 1;
        style = "fg:amber";
        format = "[$symbol $number]($style) ";
      };
      sudo = {
        disabled = false;
        symbol = "󰌾";
        style = "fg:amber";
        format = "[$symbol]($style) ";
      };
      status = {
        disabled = false;
        symbol = "×";
        style = "fg:red";
        format = "[$symbol $status]($style) ";
      };
      character = {
        success_symbol = "[❯](bold fg:mint)";
        error_symbol = "[❯](bold fg:red)";
        vimcmd_symbol = "[❮](bold fg:mint)";
        vimcmd_replace_one_symbol = "[❮](bold fg:amber)";
        vimcmd_replace_symbol = "[❮](bold fg:amber)";
        vimcmd_visual_symbol = "[❮](bold fg:blue)";
      };
      bun = {
        symbol = " ";
        style = "fg:amber";
        format = "[$symbol$version]($style) ";
      };
      deno = {
        symbol = " ";
        style = "fg:mint";
        format = "[$symbol$version]($style) ";
      };
      java = {
        symbol = " ";
        style = "fg:red";
        format = "[$symbol$version]($style) ";
      };
      golang = {
        symbol = " ";
        style = "fg:blue";
        format = "[$symbol$version]($style) ";
      };
      package = {
        disabled = false;
        symbol = "󰏗 ";
        style = "fg:muted";
        format = "[$symbol$version]($style) ";
      };
    };
  };
}
