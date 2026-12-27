{
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting

      # Add spacing only after commands, so startup and Ctrl+L stay flush.
      function __shadow_prompt_spacing --on-event fish_postexec
        if test "$status" -eq 0; and string match -rq '^\s*(?:command\s+)?(?:\S*/)?(?:clear|reset)(?:[ \t]+[^;&|\n]*)?$' -- "$argv[1]"
          return
        end

        printf '\n'
      end
    '';

    shellAbbrs = {
      ".." = "cd ..";
      "..." = "cd ../..";
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --group-directories-first --git";
      la = "eza -la --icons --group-directories-first --git";
      tree = "eza --tree --icons --level=2";
      gs = "git status";
      gd = "git diff";
      gl = "git log --oneline --graph --decorate";
    };
  };
}
