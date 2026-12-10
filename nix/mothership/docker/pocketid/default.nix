{config, ...}: {
  age.secrets.pocketid.file = ./pocketid.age;

  virtualisation.oci-containers.containers.pocketid = {
    image = "pocketid/pocket-id:v3";
    hostname = "pocketid";
    autoStart = true;
    autoRemoveOnStop = false;
    user = "1000:100";
    networks = ["pub"];
    ports = ["1411:1411"];
    environment = {
      SESSION_DURATION = "1440";
    };
    environmentFiles = [config.age.secrets.pocketid.path];
    volumes = [
      "/docker/pocketid/data:/app/data"
      "/docker/pocketid/cache:/app/cache"
    ];
    labels = {
      "caddy" = "auth.{$URL}";
      "caddy.import" = "common";
      "caddy.reverse_proxy" = "pocketid:1411";
    };
  };
}
