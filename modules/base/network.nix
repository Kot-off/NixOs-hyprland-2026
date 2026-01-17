{
  networking = {
    networkmanager.enable = true;
    wireless.enable = false;
    useHostname = false;
    useNetworkd = false;
    
    # DNS
    nameservers = [
      "1.1.1.1"  # Cloudflare
      "8.8.8.8"  # Google
      "9.9.9.9"  # Quad9
    ];
    
    # Прокси
    proxy.default = "http://127.0.0.1:8080/";
    proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  };
  
  # systemd-resolved для DNS-over-TLS
  services.resolved = {
    enable = true;
    dnssec = "allow-downgrade";
    domains = [ "~." ];
    fallbackDns = [ "1.1.1.1#cloudflare-dns.com" "8.8.8.8#dns.google" ];
    extraConfig = ''
      DNSOverTLS=opportunistic
      Cache=yes
      DNSSEC=yes
    '';
  };
  
  # NTP
  services.timesyncd.enable = true;
  time.timeZone = "Europe/Moscow";
}