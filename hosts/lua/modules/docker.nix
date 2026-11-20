{
  systemModule = { user, ... }: {
    virtualisation.docker.enable = true;
    users.users.${user}.extraGroups = [ "docker" ];

    # Containers reach the host's published ports through `host.docker.internal`, which arrives
    # on `docker0`, and the firewall drops traffic from interfaces it doesn't trust.
    networking.firewall.trustedInterfaces = [ "docker0" ];

    # Upstream kind builds mount /lib/modules into their nodes.
    systemd.tmpfiles.rules = [
      "L+ /lib/modules - - - - /run/booted-system/kernel-modules/lib/modules"
    ];
  };
}
