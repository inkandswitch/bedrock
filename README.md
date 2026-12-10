# Bedrock

NixOS configuration for DigitalOcean droplets running a [Subduction](https://github.com/inkandswitch/subduction) sync server with full observability. One flake, several hosts:

| Host              | Role                   | Public DNS                                 | Droplet                       |
|-------------------|------------------------|--------------------------------------------|-------------------------------|
| `bedrock`         | Production             | `subduction.sync.inkandswitch.com`         | 16 GB RAM                     |
| `bedrock-staging` | Staging (pre-release)  | `staging.subduction.sync.inkandswitch.com` | 4 vCPU, 8 GB RAM, 160 GB disk |
| `coln-sync`       | Staging (Coln project) | `coln.sync.inkandswitch.com`               | 2 vCPU, 4 GB RAM, 80 GB disk  |

To run Subduction without Nix, see [Running with Docker](#running-with-docker).

Every host runs the identical software stack from `modules/`; the per-host file in `hosts/` only sets DNS, memory caps, and any extra accounts. The one exception is the Subduction build itself: `bedrock-staging` takes it from the `subduction-staging` flake input (currently the `keyline-take-2` branch) instead of `subduction`. Grafana lives at `dashboard.<public DNS>` on each.

## Architecture

```mermaid
graph TD
    Internet -->|":80 / :443"| Caddy["Caddy (TLS)"]

    Caddy -->|subduction.sync…| Subduction[":8080 — Subduction"]
    Caddy -->|dashboard.subduction.sync…| Grafana[":3939 — Grafana"]

    Subduction -->|":9090 metrics"| Prometheus[":9092 — Prometheus"]
    Prometheus -.-> Grafana

    Alloy["Grafana Alloy"] -->|push| Loki[":3100 — Loki"]
    Alloy -.-|systemd journal| Journal(("journal"))
    Loki -.-> Grafana
```

Caddy terminates TLS via Let's Encrypt and reverse-proxies to Subduction and Grafana. Prometheus scrapes Subduction metrics. Grafana Alloy ships the systemd journal to Loki (Subduction logs only to stdout — there's no file-based log source). Tailscale provides a mesh VPN overlay for administrative access.

## Files

| File                                 | Purpose                                                                                          |
|--------------------------------------|--------------------------------------------------------------------------------------------------|
| `flake.nix`                          | Flake entry point — pins inputs; `mkHost` builds one `nixosConfiguration` per entry in `hosts`   |
| `hosts/bedrock.nix`                  | Production: DNS, 11G/13G Subduction memory caps, `auth = "keyhive"`                              |
| `hosts/bedrock-staging.nix`          | Pre-release staging: DNS, 8 GB-sized memory caps, `auth = "keyhive"`                             |
| `hosts/coln-sync.nix`                | Staging: DNS, 4 GB-sized memory caps, `auth = "open"`, extra account                             |
| `modules/options.nix`                | The `bedrock.*` option set — the _only_ things allowed to differ between hosts                    |
| `modules/common.nix`                 | System services: Subduction, Caddy, Prometheus, Loki, Grafana Alloy, Grafana, Tailscale, OpenSSH |
| `modules/accounts.nix`               | Shared human accounts + SSH keys                                                                 |
| `modules/digitalocean.nix`           | DigitalOcean platform support: cloud-init, DO metadata services, networking                      |
| `modules/disk-config.nix`            | Disko partition layout (BIOS boot + ext4 root on `/dev/vda`)                                     |
| `modules/hardware-configuration.nix` | Extra kernel modules for DO/QEMU hardware                                                        |
| `modules/home.nix`                   | Minimal home-manager config (shell, starship, git, ripgrep)                                      |
| `modules/nix.nix`                    | Nix daemon settings (flakes, GC, trusted substituters)                                           |
| `.github/workflows/image.yml`        | Builds, smoke-tests, and publishes the Subduction container image to GHCR                        |
| `nix/commands.nix`                   | Laptop dev-shell menu (SSH wrappers; `BEDROCK_TARGET` picks the host)                            |
| `nix/docker.nix`                     | Subduction container image (see [Running with Docker](#running-with-docker))                     |
| `nix/server-commands.nix`            | Same menu, installed on each server                                                              |

### Adding a host

1. Create `hosts/<name>.nix` setting `bedrock.publicHostname`, `bedrock.subduction.auth`, `bedrock.subduction.memoryHigh`/`memoryMax`, `bedrock.sshMemoryMin`, and `bedrock.stateVersion` (see `modules/options.nix` for the full set and defaults).
2. Add `<name> = { module = ./hosts/<name>.nix; inherit subduction; };` to `hosts` in `flake.nix` (point `subduction` at a different flake input to run another Subduction build).
3. Add a `Host <name>` alias to your `~/.ssh/config` so the dev-shell commands can reach it.
4. Point DNS at the droplet and provision as below with `--flake .#<name>`.

## Running with Docker

If you don't use Nix, you can run the Subduction server from a container image instead. CI builds it from the same pinned Subduction as our hosts and publishes it as `ghcr.io/inkandswitch/subduction`, tagged with the Subduction version and `latest`. The image contains only the server: TLS, metrics collection, and log shipping are up to you.

### Quick start

```bash
docker run -d --name subduction \
  --restart unless-stopped \
  -p 8080:8080 \
  -v subduction-data:/data \
  ghcr.io/inkandswitch/subduction:latest \
  --service-name sync.example.com
```

On first start the server generates a signing key and logs its peer ID:

```bash
docker logs subduction | grep 'Peer ID'
```

The server speaks WebSocket and HTTP long-poll on `:8080` without TLS. For anything beyond local testing, put it behind a TLS proxy, as in the Compose example below.

> [!IMPORTANT]
> Keep `/data` on a persistent volume. It holds the synced data _and_ the signing-key seed (`/data/key-seed`). If the volume is lost, the server comes back with a new peer ID, and peers that knew the old one won't recognise it.

### With TLS: Docker Compose and Caddy

This mirrors our production setup: [Caddy](https://caddyserver.com) obtains a Let's Encrypt certificate and proxies WebSocket traffic to Subduction. Point your domain's DNS at the host first, and open ports 80 and 443.

`compose.yml`:

```yaml
services:
  subduction:
    image: ghcr.io/inkandswitch/subduction:latest
    command: ["--service-name", "sync.example.com"]
    restart: unless-stopped
    volumes:
      - subduction-data:/data

  caddy:
    image: caddy:2
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "443:443/udp"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy-data:/data
      - caddy-config:/config

volumes:
  caddy-config:
  caddy-data:
  subduction-data:
```

`Caddyfile`:

```caddyfile
{
	key_type p384
}

sync.example.com {
	reverse_proxy subduction:8080 {
		flush_interval -1
		stream_close_delay 5m
	}
}
```

Then run `docker compose up -d`.

- `key_type p384` issues a P-384 certificate instead of Caddy's default P-256, which the December 2026 NSA guidance on post-quantum migration flags. Current Caddy releases already prefer post-quantum key exchange (X25519MLKEM768).
- `flush_interval -1` streams WebSocket frames without buffering.
- `stream_close_delay 5m` keeps open WebSocket connections alive across Caddy config reloads.

### Configuration

Arguments after the image name, or in Compose's `command:`, are passed to `subduction_cli server`. For the full list:

```bash
docker run --rm ghcr.io/inkandswitch/subduction:latest --help
```

The entrypoint sets these, and environment variables override them:

| Setting      | Default                                                    | Override               |
|--------------|------------------------------------------------------------|------------------------|
| Listen on    | `[::]:8080` (`0.0.0.0:8080` if the host has IPv6 disabled) | `SUBDUCTION_SOCKET`     |
| Data dir     | `/data`                                                    | `SUBDUCTION_DATA_DIR`   |
| Key seed     | `/data/key-seed` (generated if missing)                    | `SUBDUCTION_KEY_FILE`   |
| Log format   | `json` (the CLI's own default is `text`)                   | `SUBDUCTION_LOG_FORMAT`, or pass `--log-format` |
| Log level    | `info`                                                     | `RUST_LOG`              |

Common flags:

| Flag                            | Purpose                                                                    |
|---------------------------------|----------------------------------------------------------------------------|
| `--service-name <host>`         | Name clients connect by without knowing the peer ID, e.g. `sync.example.com` (no `wss://`). Defaults to the socket address, so set it; our hosts use their DNS name |
| `--auth keyhive` / `--auth open` | Keyhive access control (the default), or allow all peers (testing only)   |
| `--metrics --metrics-port 9090` | Expose Prometheus metrics at `/metrics`; publish the port to scrape them. The metrics server listens on IPv4 only, so scrape `127.0.0.1:9090`, not `localhost:9090` (which may resolve to IPv6) |
| `--max-message-size <bytes>`    | Largest accepted message; our hosts use `104857600` (100 MiB)              |
| `--ws-peer <url>`               | Sync with another Subduction server; repeatable                            |

The container runs as uid `65532`, not as root. If you bind-mount a host directory instead of using a named volume, make it writable by that uid: `chown 65532:65532 /path/to/data`.

### Upgrading and backups

- **Upgrade:** `docker compose pull && docker compose up -d`. Data and key carry over on the volume. Pin a version tag (e.g. `:0.22.0`) instead of `latest` if you want to choose when to upgrade.
- **Back up** the whole `subduction-data` volume. The key seed is 32 raw bytes and uses the same format as our NixOS hosts, so a server can move between Docker and NixOS by copying `/data/key-seed`.

### Building the image yourself

With Nix (x86_64 Linux):

```bash
nix build .#subduction-image
docker load < result      # or: podman load < result
```

The loaded image is tagged with the Subduction version (e.g. `ghcr.io/inkandswitch/subduction:0.22.0`), not `latest`. `latest` is only added when CI publishes.

## Deploying

### Initial provisioning

Create a DigitalOcean droplet (Ubuntu 24.04, SSH key added), point the host's public DNS name at its IP, then provision with [nixos-anywhere](https://github.com/nix-community/nixos-anywhere), substituting the host name (`bedrock`, `bedrock-staging`, `coln-sync`):

```bash
nix run github:nix-community/nixos-anywhere -- \
  --flake .#coln-sync \
  root@<droplet-ip>
```

Subduction's signing-key seed is generated automatically by an `ExecStartPre` script on the first boot — no manual `dd if=/dev/urandom` step is required. The seed lives at `/var/lib/subduction/key-seed` and is preserved across rebuilds.

### Updating the configuration

`nixos-anywhere` is only for the initial install (it wipes the disk). For ongoing changes, edit the nix files locally and use `nixos-rebuild` to apply them over SSH:

```bash
nixos-rebuild switch --flake .#bedrock \
  --target-host <USERNAME>@subduction.sync.inkandswitch.com \
  --build-host  <USERNAME>@subduction.sync.inkandswitch.com \
  --sudo
```

Or from the dev shell, where `deploy` does the above for whichever host `BEDROCK_TARGET` names:

```bash
nix develop
BEDROCK_TARGET=coln-sync deploy      # defaults to bedrock when unset
```

- `deploy` and `deploy:test` refuse to run with uncommitted changes to tracked files, so every deployed system matches a commit. Set `BEDROCK_ALLOW_DIRTY=1` to override in an emergency.
- `--sudo` escalates the remote privileged steps via passwordless sudo (root SSH is disabled).
- `--build-host` builds the closure on the droplet rather than locally — required when your laptop can't produce `x86_64-linux` derivations (e.g. Apple Silicon). On an `x86_64-linux` laptop you can drop it and let local Nix build the closure.

See [`COOKBOOK.md` § Rebuild and activate](./COOKBOOK.md#2-rebuild-and-activate) for the full deploy workflow, dry-runs, rollback, and the gotchas (including why you should _not_ prefix the command with a local `sudo`).

## Services

| Service       | Listen Address   | Notes                                                 |
| ------------- | ---------------- | ----------------------------------------------------- |
| Subduction    | `127.0.0.1:8080` | Sync server; key at `/var/lib/subduction/key-seed`    |
| Caddy         | `:80`, `:443`    | Automatic TLS via Let's Encrypt                       |
| Grafana       | `127.0.0.1:3939` | Exposed at `dashboard.<public DNS>`                   |
| Prometheus    | `:9092`          | Scrapes Subduction metrics on `:9090`                 |
| Loki          | `:3100`          | Log aggregation (TSDB, 14-day retention)              |
| Grafana Alloy | —                | Ships the systemd journal to Loki                     |
| Tailscale     | —                | Mesh VPN for admin access                             |
| OpenSSH       | `:22`            | Key-only, root login disabled                         |

### Subduction authorization

Each host must set `bedrock.subduction.auth`. There is no default, so a new host fails to evaluate until it chooses:

| Value     | Behaviour                                                                                   |
|-----------|---------------------------------------------------------------------------------------------|
| `keyhive` | Keyhive access control for keyhive-issued document IDs                                      |
| `open`    | Allow-all storage policy; keyhive disabled                                                  |

> [!WARNING]
> Under `keyhive`, legacy document IDs (16-byte Automerge IDs, zero-padded) are still allowed without any check. Keyhive is not yet a full access-control boundary.

## Firewall

Only ports **22**, **80**, and **443** are open. All other services (Grafana, Prometheus, Loki) bind to localhost and are reachable through Caddy or Tailscale.

## Day-to-day operations

See [`COOKBOOK.md`](./COOKBOOK.md) for common on-server tasks: tailing logs, filtering by severity, restarting Subduction, checking disk and inode pressure, inspecting on-disk state, deploying changes, rolling back, and the gotchas that come up most often.
