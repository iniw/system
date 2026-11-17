{
  systemModule = { user, ... }: {
    virtualisation.docker.enable = true;
    users.users.${user}.extraGroups = [ "docker" ];

    # Upstream kind builds mount /lib/modules into their nodes.
    systemd.tmpfiles.rules = [
      "L+ /lib/modules - - - - /run/booted-system/kernel-modules/lib/modules"
    ];
  };
}
