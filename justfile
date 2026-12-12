all_stacks := "proxy artifactory minecraft conan-notifier"

# Show available recipes
default:
    @just --list

# Ensure the shared proxy network exists
[private]
ensure-network:
    @docker network inspect proxy >/dev/null 2>&1 || docker network create --subnet 10.200.0.0/24 proxy

# Start all stacks or specific ones (e.g. just up proxy artifactory)
up *stacks: ensure-network
    #!/usr/bin/env bash
    set -euo pipefail
    targets="{{stacks}}"
    for s in ${targets:-{{all_stacks}}}; do
        echo "==> Starting $s"
        docker compose -f "stacks/$s/compose.yaml" up -d
    done

# Stop all stacks or specific ones (e.g. just down proxy artifactory)
down *stacks:
    #!/usr/bin/env bash
    set -euo pipefail
    targets="{{stacks}}"
    for s in ${targets:-{{all_stacks}}}; do
        echo "==> Stopping $s"
        docker compose -f "stacks/$s/compose.yaml" down
    done

# Restart all stacks or specific ones
restart *stacks:
    #!/usr/bin/env bash
    set -euo pipefail
    targets="{{stacks}}"
    for s in ${targets:-{{all_stacks}}}; do
        echo "==> Restarting $s"
        docker compose -f "stacks/$s/compose.yaml" restart
    done

# Pull images for all stacks or specific ones
pull *stacks:
    #!/usr/bin/env bash
    set -euo pipefail
    targets="{{stacks}}"
    for s in ${targets:-{{all_stacks}}}; do
        echo "==> Pulling $s"
        docker compose -f "stacks/$s/compose.yaml" pull
    done

# Show status of all containers
ps:
    docker ps --format "table {{'{{'}}.Names{{'}}'}}\t{{'{{'}}.Status{{'}}'}}\t{{'{{'}}.Image{{'}}'}}"

# Tail logs for a specific stack (just logs minecraft)
logs stack:
    docker compose -f "stacks/{{stack}}/compose.yaml" logs -f --tail=100

# Trigger an on-demand Minecraft world backup
backup-mc:
    docker exec mc-backup backup now
