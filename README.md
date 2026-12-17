# GitHub Runners

Ephemeral, self-hosted GitHub Actions runners in Docker, one container per repository.

## Setup

1. Create a GitHub personal access token that can manage repository Actions runners
   (classic PAT with `repo` scope, or fine-grained PAT with
   **Administration: Read and write** on the repository).
2. Create your env file:

   ```bash
   cp .env.example .env
   ```

3. Fill in `.env`:

   - `GH_PAT` — the token from step 1
   - `DOCKER_GID` — host docker group ID: `getent group docker | cut -d: -f3`
   - `USERNAME` — GitHub username or org owning the repositories

4. Add a service per repository in `compose.yaml`:

   ```yaml
   services:
     slashokane:
       <<: *runner
       environment:
         REPO: ${USERNAME}/slashokane
         GH_PAT: ${GH_PAT}
   ```

## Run

```bash
docker compose up -d --build
```

Each container registers an ephemeral runner named `docker-<hostname>` with the
`docker` label, runs one job, then exits and is restarted by Docker to register
again. It mounts `/var/run/docker.sock`, so jobs can run Docker commands.

View logs:

```bash
docker compose logs -f
```

## Files

- `compose.yaml` — runner services (one per repo)
- `Dockerfile` — runner image with custom entrypoint
- `entrypoint.sh` — fetches a registration token and starts an ephemeral runner
- `.env` — secrets and host settings (gitignored)
- `.env.example` — template for `.env`
