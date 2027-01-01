{
  config,
  lib,
  ...
}: let
  # Имя пользователя, в чьей домашней директории лежит папка shared
  shareUser = "alukyano";
  shareDir = "/home/${shareUser}/.shared";

  nodes = {
    msc-xalukyano = "192.168.55.56";
    sputnik = "192.168.55.73";
    saturn = "192.168.55.85";
  };

  currentHost = config.networking.hostName;
  peers = lib.filterAttrs (name: _: name != currentHost) nodes;
  peerIps = lib.attrValues peers;
in {
  # 1. Имена хостов в /etc/hosts
  networking.extraHosts = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: ip: "${ip} ${name}") nodes
  );

  # 2. Порт NFSv4
  networking.firewall.allowedTCPPorts = [2049];

  # 3. Автоматически создаем ~/shared с правильным владельцем при загрузке
  systemd.tmpfiles.rules = [
    "d ${shareDir} 0755 ${shareUser} users -"
  ];

  # 4. Настраиваем NFSv4 сервер
  services.nfs.server = {
    enable = true;
    # fsid=0 делает shareDir корнем NFSv4 (клиенты монтируют его просто как "node1:/")
    # crossmnt разрешает отдавать вложенные bind-монты
    exports = let
      clientRules =
        lib.concatMapStringsSep " "
        (ip: "${ip}(rw,async,no_subtree_check,no_wdelay,crossmnt,fsid=0)")
        peerIps;
    in ''
      ${shareDir} ${clientRules}
    '';
  };

  # 5. Монтируем ~/shared двух соседей в /mnt/<имя_хоста>
  fileSystems =
    lib.mapAttrs' (
      peerName: _:
        lib.nameValuePair "/mnt/${peerName}" {
          device = "${peerName}:/"; # Благодаря fsid=0 путь теперь просто корень "/"
          fsType = "nfs";
          options = [
            "nfsvers=4.2"
            "rsize=1048576"
            "wsize=1048576"
            "nconnect=4"
            "noatime"
            "x-systemd.automount"
            "noauto"
            "x-systemd.idle-timeout=600"
            "soft"
            "timeo=30"
          ];
        }
    )
    peers;
}
