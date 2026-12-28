# Week 3, Day 4: Docker Compose

## 2026-12-23,24,25,28 (~2 hours per day, in short blocks)
- **Learned:** Compose reads one `compose.yaml` and starts all containers. It creates its own network, so services find each other by name.
- **Learned:** `docker compose down` removes containers and the network, but not the named volumes. `down -v` also deletes the volumes.
- **Learned:** `${DB_PASSWORD}` comes from `.env`, which goes to `.gitignore`. `.env.example` with a fake password is just an example that goes to the repo.
- **Learned:** plain `depends_on` only sets the start order. To wait until the database is ready: healthcheck + `condition: service_healthy`.
- **Learned:** YAML lists use a dash (`ports`), name and value uses a colon (`environment`).
- **Built:** `compose.yaml` for the capstone: `api`, `db` and `cache` (Redis, but not used by the app yet). Healthchecks, named volume, only `api` has a port and only on `127.0.0.1`. 
- **Mistakes:** wrong host and database name in `DATABASE_URL`, wrong `build` path. `docker compose config -q` finds syntax mistakes, but not a wrong host or path.
- **Broke A:** healthcheck asked port 5433. `db` was `Up (unhealthy)`, `api` stayed `Created` and curl could not connect. Postgres was fine, only the check was wrong. Found it in `docker inspect` (`127.0.0.1:5433 - no response`).
- **Broke B:** changed the password in `.env`. `db` was healthy, but `api` was in a restart loop: `password authentication failed`. Postgres saves the password in the volume on the first start, so `api` had the new password but `db` still had the old one.
- **Broke C:** `kill 1` in `cache`: it started again by itself. `docker compose stop cache`: it stayed stopped, because of `unless-stopped`.

## Still unclear
- `localhost` in a container and on my PC. Need more practice.

## Next
- Week 3, Day 5: smaller images, multi-stage builds, non-root user, tags, registry, Trivy.
