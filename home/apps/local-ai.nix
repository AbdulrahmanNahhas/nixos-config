{ lib, pkgs, ... }:
let
  llamaServer = lib.getExe' pkgs.llama-cpp-cuda "llama-server";
  presets = pkgs.writeText "local-llm-models.ini" ''
    version = 1

    [mimo]
    model = /saved/models/MiMo-V2.6-Distill-Qwen-9B-Q4_K_M.gguf

    [lfm3]
    model = /saved/models/LFM3-1.7B-Q4_K_M.gguf
  '';
in
{
  # No Install section: start explicitly with systemctl --user start local-llm.
  systemd.user.services.local-llm = {
    Unit.Description = "Local llama.cpp model router";
    Service = {
      # Do not discover models from the user's regular llama.cpp download cache.
      RuntimeDirectory = "local-llm";
      RuntimeDirectoryMode = "0700";
      Environment = "LLAMA_CACHE=%t/local-llm";
      ExecStart = lib.escapeShellArgs [
        llamaServer
        "--host"
        "127.0.0.1"
        "--port"
        "8080"
        "--offline"
        "--models-preset"
        "${presets}"
        "--models-max"
        "1"
        "--sleep-idle-seconds"
        "120"
        "--ctx-size"
        "8192"
        "--parallel"
        "1"
        "--n-gpu-layers"
        "auto"
        "--flash-attn"
        "on"
        "--cache-type-k"
        "q8_0"
        "--cache-type-v"
        "q8_0"
      ];
    };
  };
}
