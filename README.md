# bm-app-images

Docker images for Blue Mogul applications deployed through Coolify (one Dockerfile per app).

| Directory | App | Port | Notes |
|---|---|---|---|
| `opencode/` | OpenCode + OpenChamber | 3002 | headless `opencode serve` + web UI in one container; workspace and state are bind-mounted from the host |

Coolify: Public Repository -> build pack `dockerfile` -> `base_directory=/<app>`.
Secrets live in Coolify env vars, never here.
