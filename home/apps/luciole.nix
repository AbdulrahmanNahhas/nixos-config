{ config, inputs, ... }:
{
  imports = [ inputs.luciole.homeModules.default ];

  programs.luciole = {
    enable = true;
    settings.browser = {
      view_mode = "grid";
      show_hidden = false;
    };
  };

  # Use Luciole's shipped template until Noctalia includes it in its catalog.
  xdg.configFile."noctalia/luciole.toml".text = ''
    [theme.templates.user.luciole]
    input_path = "${config.programs.luciole.package}/share/luciole/templates/colors.toml"
    output_path = "$XDG_CONFIG_HOME/luciole/colors.toml"
  '';
}
