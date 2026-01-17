{
  # Брандмауэр
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 
      22    # SSH
      80    # HTTP
      443   # HTTPS
      8000  # Dev серверы
      8080  # Альтернативный HTTP
    ];
    allowedUDPPorts = [ ];
    allowPing = false;
  };
  
  # SSH
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      X11Forwarding = false;
      AllowTcpForwarding = false;
      GatewayPorts = "no";
      MaxAuthTries = 3;
      MaxSessions = 5;
    };
    openFirewall = true;
  };
  
  # Sudo без пароля для wheel группы
  security.sudo.extraRules = [{
    users = [ "user" ];
    commands = [
      { command = "ALL"; options = [ "NOPASSWD" ]; }
    ];
  }];
  
  # Аудит
  security.audit = {
    enable = true;
    rules = [
      "-a exit,always -F arch=b64 -S execve"
      "-w /etc/passwd -p wa"
      "-w /etc/shadow -p wa"
    ];
  };
  
  # Политики паролей
  security.pam.services.sshd.passwordAuth = false;
  security.pam.services.login.passwordAuth = false;
}