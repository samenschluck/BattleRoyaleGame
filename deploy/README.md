# Arena deployment templates

This branch only contains deployment scaffolding. Restore and test the game source and lockfile before creating the production branch.

Use a dedicated production checkout at /opt/arena/game with the read-only GitHub deploy key. Set ARENA_ORIGIN in the server environment or an untracked .env file to the HTTPS origin without a trailing slash. Run docker compose config and docker compose up -d --build --wait. Check http://127.0.0.1:3000/health before changing the Caddy site to reverse_proxy 127.0.0.1:3000 behind authentication. Keep port 3000 private.

The systemd units are optional. Restrict production branch writes to trusted maintainers before installing them since releases run with Docker privileges. The timer checks for fast-forward releases every ten minutes. Replacing the container interrupts ongoing matches. Leave the timer disabled during playtests.
