# Home Server Stacks

Personal home server infrastructure managed with Docker Compose and [`just`](https://github.com/casey/just).

## Layout

```text
.
├── justfile                # Convenience commands for managing stacks
├── host/
│   └── docker/daemon.json  # Docker daemon config (log rotation)
├── stacks/                 # Tracked in Git
│   ├── proxy/              # Nginx reverse proxy, static website, /files
│   ├── artifactory/        # JFrog Artifactory C++ CE + PostgreSQL
│   ├── minecraft/          # NeoForge Minecraft server + automated RCON backups
│   └── conan-notifier/     # GitHub release Telegram bot (Git submodule in app/)
├── data/                   # Ignored by Git — persistent service data
├── backups/                # Ignored by Git — Minecraft world backups
└── secrets/                # Ignored by Git — Docker Secrets (chmod 700)
```

## Stacks

| Stack            | Services                    | Notes                                                                                                                                            |
| ---------------- | --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ |
| `proxy`          | `nginx`                     | Reverse proxy (`80`/`443`), serves `www.grinlexstudios.ru`, `/files`, `/files/private` (Basic Auth), and proxies `artifactory.grinlexstudios.ru` |
| `artifactory`    | `artifactory`, `postgresql` | JFrog Artifactory C++ CE backed by PostgreSQL on an isolated `internal` network                                                                  |
| `minecraft`      | `minecraft`, `mc-backup`    | NeoForge 1.21.1 server (`25565`, `24454/udp`, RCON on `127.0.0.1:25575`) with daily automated backups (7-day retention)                          |
| `conan-notifier` | `conan-notifier`            | Tracks C/C++ library updates from `stacks/conan-notifier/libraries.toml` via GitHub API (ETag) and SQLite state                                  |

## Initial Setup

1. **Clone with submodules:**

   ```bash
   git clone --recurse https://github.com/GrinlexGH/laptop-servers
   cd servers
   ```

2. **Install Docker daemon config (log rotation):**

   ```bash
   sudo cp host/docker/daemon.json /etc/docker/daemon.json
   sudo systemctl restart docker
   ```

3. **Create secrets (`chmod 700 secrets`):**
   - `secrets/nginx-basic-auth-password`
   - `secrets/postgresql-password`
   - `secrets/minecraft-rcon-password`
   - `secrets/conan-notifier-telegram-bot-token`
   - `secrets/telegram-chat-id`
   - `secrets/github-token`

4. **Prepare host data directories:**
   - Place TLS certificates at `data/website/server/ssl/cert.pem` and `key.pem`.
   - For a fresh Artifactory install, create `data/artifactory/etc/system.yaml` owned by `1030:1030`:
     ```bash
     mkdir -p data/artifactory/etc
     touch data/artifactory/etc/system.yaml
     sudo chown -R 1030:1030 data/artifactory
     ```

5. **Start everything:**
   ```bash
   just up
   ```
   `just up` automatically creates the shared external `proxy` Docker network (`10.200.0.0/24`) if it does not exist.

## Usage

```bash
just                        # List available recipes
just up                     # Start all stacks
just up proxy artifactory   # Start specific stacks
just down minecraft         # Stop specific stacks
just restart proxy          # Restart specific stacks
just pull                   # Pull latest images for all stacks
just ps                     # Show running container status
just logs artifactory       # Tail logs for a stack
just backup-mc              # Trigger an on-demand Minecraft world backup
```

### Updating the `conan-notifier` Submodule

```bash
git submodule update --remote stacks/conan-notifier/app
docker compose -f stacks/conan-notifier/compose.yaml up -d --build
```
