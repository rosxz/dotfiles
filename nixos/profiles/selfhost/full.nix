{ config, lib, pkgs, profiles, ... }: {

  #TODO: is this aight here?
  users.users.media = {
    # extraGroups = [ "docker" ];
    isSystemUser = true;
    group = "media";
  };
  users.groups.media = { };

  imports = with profiles.selfhost; [
    homer
    monitoring
    nginx
    jellyfin
    nextcloud
    postgresql
    slskd
    calibre
    invidious
    n8n
    # rtorrent #### TODO!
    transmission
    betanin
    zfs_sync
    #sygnal
    dispatcharr
    firefly-iii
  ];
    #gonic
    #bazarr
    #prowlarr
    #calibre # Broken in 25.05 in mysterious ways
    # polaris
    # Arrs
    #sonarr
  #unused
    #restic
    # invidious # not using until the new helper comes out # still borked
    #thelounge
    #homer
    #sonarr
    #radarr
    ##### finance
    # firefly
    # firefly-data-importer
}
