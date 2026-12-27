#!/bin/sh
set -eu
cd /opt/arena/game
exec 9>/run/arena-update.lock
flock -n 9 || exit 0
test "$(git branch --show-current)" = production
test -z "$(git status --porcelain --untracked-files=no)"
git fetch origin production
git merge --ff-only FETCH_HEAD
test -f apps/server/index.ts && test -f package-lock.json || exit 1
revision=$(git rev-parse HEAD)
if [ "$(cat /opt/arena/deployed 2>/dev/null || true)" = "$revision" ]; then
  exit 0
fi
docker compose up -d --build --wait --wait-timeout 90
curl -fsS http://127.0.0.1:3000/health
printf '%s\n' "$revision" > /opt/arena/deployed
