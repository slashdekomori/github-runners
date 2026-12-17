#!/usr/bin/env bash
set -euo pipefail
cd /home/runner

TOKEN=$(curl -fsSX POST \
  -H "Authorization: Bearer $GH_PAT" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/$REPO/actions/runners/registration-token" | jq -r .token)

rm -f .runner .credentials .credentials_rsaparams
./config.sh --unattended --ephemeral --replace \
  --url "https://github.com/$REPO" \
  --token "$TOKEN" \
  --name "docker-$(hostname)" \
  --labels docker

unset GH_PAT TOKEN
exec ./run.sh
