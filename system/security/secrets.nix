{
  config,
  username,
  ...
}:
let
  secretRoot = ../../secrets;
  noctaliaConfig = builtins.readFile ../../home/desktop/noctalia/config.toml;
in
{
  sops = {
    age = {
      # Provision and back up the existing identity outside this repository.
      keyFile = "/saved/var/lib/sops-nix/key.txt";
      generateKey = false;
    };

    secrets = {
      aqua-password-hash = {
        sopsFile = secretRoot + /aqua-password-hash.enc;
        format = "binary";
        # User creation happens before normal activation secrets are installed.
        neededForUsers = true;
      };

      nix-config = {
        sopsFile = secretRoot + /nix.conf.enc;
        format = "binary";
        owner = username;
        group = "users";
        mode = "0400";
      };

      noctalia-wallhaven-api-key = {
        sopsFile = secretRoot + /noctalia-wallhaven-api-key.enc;
        format = "binary";
      };
    };

    templates."noctalia-config.toml" = {
      content =
        builtins.replaceStrings
          [
            "@WALLHAVEN_API_KEY@"
            "@SHADOW_PLUGIN_SOURCE@"
          ]
          [
            config.sops.placeholder."noctalia-wallhaven-api-key"
            "${../../home/desktop/menu/plugins}"
          ]
          noctaliaConfig;
      owner = username;
      group = "users";
      mode = "0600";
    };
  };
}
