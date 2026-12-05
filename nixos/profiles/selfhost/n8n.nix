{ config, pkgs, ... }:

let domain = "n8n.moniz.pt"; in
{
  services.n8n = {
    enable = true;
    openFirewall = true;
    
    # Environment variables passed directly to the n8n systemd service
    environment = {
      N8N_HOST = "127.0.0.1";
      WEBHOOK_URL = "https://${domain}";
      
      N8N_ENCRYPTION_KEY = "8PFRz/L4VppyoBmISqp1ocKgLb7KgNlYEPZLrXe4tX0=";
      
      DB_TYPE = "postgresdb";
      DB_POSTGRESDB_HOST = "/var/run/postgresql"; # Uses local UNIX socket for zero-config socket auth
      DB_POSTGRESDB_DATABASE = "n8n";
      DB_POSTGRESDB_USER = "n8n";
    };
  };

  # POSTGRES in resp. conf file
  services.nginx.virtualHosts.${domain} = {
    forceSSL = true;
    useACMEHost = "moniz.pt";
    locations."/".proxyPass = "http://100.83.228.83:5678";
  };
}
