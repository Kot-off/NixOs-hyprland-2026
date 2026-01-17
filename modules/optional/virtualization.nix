{
  virtualisation = {
    # Docker
    docker = {
      enable = true;
      autoPrune.enable = true;
      enableOnBoot = true;
      daemon.settings = {
        "log-driver" = "json-file";
        "log-opts" = { "max-size" = "10m"; "max-file" = "3"; };
      };
    };
    
    # Podman (rootless)
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
    };
    
    # Libvirt (KVM/QEMU)
    libvirtd = {
      enable = true;
      onBoot = "ignore";
      onShutdown = "shutdown";
      qemu = {
        swtpm.enable = true;
        ovmf.enable = true;
        runAsRoot = false;
      };
    };
    
    # LXC/LXD
    lxd.enable = true;
  };
  
  # Пользовательские группы
  users.extraGroups = {
    docker.members = [ "user" ];
    libvirtd.members = [ "user" ];
    lxd.members = [ "user" ];
  };
  
  # Сетевой мост для виртуальных машин
  networking.bridges = {
    br0.interfaces = [ ];
  };
  networking.interfaces.br0.ipv4.addresses = [{
    address = "192.168.100.1";
    prefixLength = 24;
  }];
}