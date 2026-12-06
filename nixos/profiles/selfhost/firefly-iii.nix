{
  self,
  config,
  pkgs,
  ...
}: let
  fire_domain = "fire.moniz.pt";
  fire_di_domain = "firedi.moniz.pt";
  import_dir = "/var/lib/firefly-iii-data-importer/imports";
in {

age.secrets.firefly-app-key = {
    owner = "firefly-iii";
    file = "${self}/secrets/firefly-app-key.age";
};
age.secrets.firefly-iii-autoimport-secret = {
    owner = "firefly-iii-data-importer";
    file = "${self}/secrets/firefly-iii-autoimport-secret.age";
};
age.secrets.firefly-iii-access-token= {
    owner = "firefly-iii-data-importer";
    file = "${self}/secrets/firefly-iii-access-token.age";
};
age.secrets.firefly-enablebanking-pk= {
    owner = "firefly-iii-data-importer";
    file = "${self}/secrets/firefly-enablebanking-pk.age";
};

services.firefly-iii = {
    enable = true;
    enableNginx = true;
    virtualHost = fire_domain;
    settings = {
        APP_URL = "https://${fire_domain}";
        APP_KEY_FILE = config.age.secrets.firefly-app-key.path;
        DB_CONNECTION = "pgsql";
    };
    poolConfig."listen.owner" = config.services.nginx.user;
    poolConfig."php_admin_value[error_log]" = "stderr";
    poolConfig."php_admin_flag[log_errors]" = true;
    poolConfig."catch_workers_output" = true;
};

services.firefly-iii-data-importer = {
    enable = true;
    enableNginx = true;
    virtualHost = fire_di_domain;
    poolConfig."listen.owner" = config.services.nginx.user;
    poolConfig."php_admin_value[error_log]" = "stderr";
    poolConfig."php_admin_flag[log_errors]" = true;
    poolConfig."catch_workers_output" = true;
    settings = {
      APP_URL = "https://${fire_di_domain}";
      APP_ENV = "local";
      LOG_CHANNEL = "syslog";
      CAN_POST_AUTOIMPORT = true;
      FIREFLY_III_URL = "https://${fire_domain}";
      FIREFLY_III_ACCESS_TOKEN_FILE = "${config.age.secrets.firefly-iii-access-token.path}";
      AUTO_IMPORT_SECRET_FILE = "${config.age.secrets.firefly-iii-autoimport-secret.path}";
      IMPORT_DIR_ALLOWLIST = "${import_dir}"; # create manually
      ENABLE_BANKING_APP_ID="48d35b4f-0a8c-44df-a041-043309b5f67d";
      ENABLE_BANKING_PRIVATE_KEY_FILE="${config.age.secrets.firefly-enablebanking-pk.path}";
    };
};

systemd.services.firefly-auto-import = {
  description = "Trigger Firefly III Data Importer auto-import";
  after = [ "network-online.target" ];
  wants = [ "network-online.target" ];
  path = [ pkgs.curl ];
  startAt = "daily"; # Or e.g. "*-*-* 22:00:00" for 10 PM daily
  serviceConfig = {
    Type = "oneshot";
  };
  script = ''
    SECRET=$(cat ${config.age.secrets.firefly-iii-autoimport-secret.path})
    curl -fsS --request POST \
      "https://${fire_di_domain}/autoimport?directory=${import_dir}&secret=$SECRET"
  '';
};

services.nginx.virtualHosts.${fire_domain} = {
  useACMEHost = "moniz.pt";
  forceSSL = true;
};
services.nginx.virtualHosts.${fire_di_domain} = {
  useACMEHost = "moniz.pt";
  forceSSL = true;
};

}
