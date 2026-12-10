# OCI image of the Subduction sync server, for operators who don't run Nix.
#
# Built from the same pinned `subduction` flake input as our NixOS hosts, so
# the image and the droplets never drift apart. CI publishes it to GHCR; see
# `.github/workflows/image.yml` and "Running with Docker" in the README.
#
# Only the server is packaged. TLS termination, metrics scraping and log
# shipping are left to the operator (our hosts use Caddy, Prometheus, Loki).
#
# The entrypoint generates a signing-key seed on first start if none exists,
# so `/data` must be a persistent volume: losing it changes the server's
# peer identity.
{ pkgs, subduction }:
let
  server = subduction.packages.${pkgs.stdenv.hostPlatform.system}.subduction_cli;

  uid = "65532";

  entrypoint = pkgs.writeShellApplication {
    name = "subduction-entrypoint";
    runtimeInputs = [ pkgs.coreutils server ];
    text = ''
      data_dir="''${SUBDUCTION_DATA_DIR:-/data}"
      key_file="''${SUBDUCTION_KEY_FILE:-$data_dir/key-seed}"

      # Raw 32 bytes, matching the NixOS hosts' ExecStartPre (common.nix), so
      # a key-seed file moves between Docker and NixOS deployments unchanged.
      if [[ ! -s "$key_file" ]]; then
        umask 077
        mkdir -p "$(dirname "$key_file")"
        head -c 32 /dev/urandom > "$key_file"
        chmod 0400 "$key_file"
        echo "subduction-entrypoint: generated new signing key seed at $key_file" >&2
      fi

      # Listen dual-stack where IPv6 exists: Podman and Docker forward
      # `localhost` (::1) to the container over IPv6, which an IPv4-only
      # listener resets. Hosts booted with IPv6 disabled can't bind `[::]`.
      if [[ -e /proc/net/if_inet6 ]]; then
        default_socket="[::]:8080"
      else
        default_socket="0.0.0.0:8080"
      fi

      exec subduction_cli server \
        --socket   "''${SUBDUCTION_SOCKET:-$default_socket}" \
        --data-dir "$data_dir" \
        --key-file "$key_file" \
        "$@"
    '';
  };
in
pkgs.dockerTools.buildLayeredImage {
  name = "ghcr.io/inkandswitch/subduction";
  tag  = server.version;

  contents = [
    entrypoint
    pkgs.cacert # outbound TLS, e.g. `--ws-peer wss://…`
  ];

  enableFakechroot = true;
  fakeRootCommands = ''
    mkdir -p /data /tmp
    chown ${uid}:${uid} /data
    chmod 1777 /tmp
  '';

  config = {
    Entrypoint   = [ "${entrypoint}/bin/subduction-entrypoint" ];
    # The CLI reads SUBDUCTION_LOG_FORMAT natively; `--log-format` overrides it.
    Env          = [ "RUST_LOG=info" "SUBDUCTION_LOG_FORMAT=json" ];
    ExposedPorts = { "8080/tcp" = { }; };
    User         = "${uid}:${uid}";
    Volumes      = { "/data" = { }; };
    WorkingDir   = "/data";

    Labels = {
      "org.opencontainers.image.description" = "Subduction sync server";
      "org.opencontainers.image.revision"    = subduction.rev or "dirty";
      "org.opencontainers.image.source"      = "https://github.com/inkandswitch/bedrock";
      "org.opencontainers.image.version"     = server.version;
    };
  };
}
