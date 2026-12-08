{ self, config, pkgs, ... }:


let domain = "n8n.moniz.pt"; in
{
  age.secrets.n8n-runners-auth-token.file = "${self}/secrets/n8n-runners-auth-token.age";
  age.secrets.n8n-runners-auth-token.file = "${self}/secrets/n8n-encryption-key.age";

  services.n8n = {
    enable = true;
    openFirewall = false; # Nginx proxies locally, so port 5678 doesn't need to be public
    taskRunners.enable = true;

    environment = {
      N8N_LISTEN_ADDRESS = "127.0.0.1"; # Local bind interface
      N8N_HOST = "n8n.moniz.pt";        # Public hostname (or "${domain}")
      N8N_PROTOCOL = "https";
      N8N_PROXY_HOPS = "1";             # Trust X-Forwarded-* headers from Nginx
      WEBHOOK_URL = "https://n8n.moniz.pt";

      N8N_ENCRYPTION_KEY_FILE = config.age.secrets.n8n-encryption-key.path;
      N8N_RUNNERS_AUTH_TOKEN_FILE = config.age.secrets.n8n-runners-auth-token.path;

      DB_TYPE = "postgresdb";
      DB_POSTGRESDB_HOST = "/var/run/postgresql";
      DB_POSTGRESDB_DATABASE = "n8n";
      DB_POSTGRESDB_USER = "n8n";
    };
  };


  # POSTGRES in resp. conf file
  services.nginx.virtualHosts."n8n.moniz.pt" = {
    forceSSL = true;
    useACMEHost = "moniz.pt";
    locations."/" = {
      proxyPass = "http://127.0.0.1:5678";
      proxyWebsockets = true;
      recommendedProxySettings = true;
      extraConfig = ''
        proxy_buffering off;
        proxy_request_buffering off;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
      '';
    };
  };
}
