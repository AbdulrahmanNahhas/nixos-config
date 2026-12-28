{
  runCommand,
  colloid-icon-theme,
}:
runCommand "shadow-colloid-icons" { } ''
  source=${colloid-icon-theme}/share/icons/Colloid-Dark
  theme=$out/share/icons/Shadow-Colloid
  mkdir -p "$theme"
  cp -RL "$source/places" "$source/mimetypes" "$theme/"
  ln -s places "$theme/places@2x"
  ln -s mimetypes "$theme/mimetypes@2x"

  awk '
    /^\[/ { keep = /^\[(Icon Theme|places(@2x)?\/[^]]+|mimetypes(@2x)?\/[^]]+)\]$/ }
    /^Name=/ { print "Name=Shadow-Colloid"; next }
    /^Inherits=/ { print "Inherits=Adwaita,hicolor"; next }
    /^FollowsColorScheme=/ { next }
    /^(Scaled)?Directories=/ {
      split($0, keyValue, "=")
      count = split(keyValue[2], dirs, ",")
      printf "%s=", keyValue[1]
      separator = ""
      for (i = 1; i <= count; i++) {
        if (dirs[i] ~ /^(places|mimetypes)(@2x)?\//) {
          printf "%s%s", separator, dirs[i]
          separator = ","
        }
      }
      printf "\n"
      next
    }
    keep { print }
  ' "$source/index.theme" > "$theme/index.theme"
''
