{lib, ...}: let
  # Local xray HTTP inbound (see modules/xray.nix / ~/xray/*.json).
  proxyUrl = "http://127.0.0.1:3333";
  noProxy = "localhost,127.0.0.1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12,.local,.ru";
in {
  # networking.proxy.envVars is consumed by:
  #   - environment.sessionVariables  -> shells, curl, wget, git, ...
  #   - systemd.services.nix-daemon.environment -> package/substituter downloads
  networking.proxy = {
    httpProxy = lib.mkDefault proxyUrl;
    httpsProxy = lib.mkDefault proxyUrl;
    noProxy = lib.mkDefault noProxy;
  };
}
