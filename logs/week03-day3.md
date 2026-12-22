# Week 3, Day 3: Volumes and Docker networks

Studied in short blocks between work. Hours are estimates.

## 2026-12-21 (~5 h)
- **Learned:** how to create, inspect, list, remove volumes. Rename, stop, containers, show its port forward. List, create, inspect networks. Usage of nicolaka/netshoot.
- **Learned:** container files die with `docker rm`. Named volume (`-v pgdata:/path`) lives outside the container. Bind mount (`-v ~/dir:/path`) shows a host folder. The postgres image has `VOLUME`, so without `-v` it makes an anonymous volume with a random name, and a new container gets a new empty one.
- **Learned:** `-p` is a port forward (DNAT) from host to container. Containers on the same network talk directly, without `-p`. A user-defined network has Docker DNS (`127.0.0.11`), so containers find each other by name. The default bridge has no DNS, so `bad address 'web'`.
- **Built:** copied db data from the anonymous volume to `pgdata` with an alpine `cp -a /from/. /to/`, recreated `db` with it. The old container kept as `db-old`.
- **Built:** `capstone-net` with `db` and `api`. `DATABASE_URL` uses host `db`, and not `--network host`. POST/GET/DELETE notes with curl. Removed both containers, started them again and the notes were still there.
- **Checked:** nicolaka/netshoot in api's namespace: `ss -tlnp` shows uvicorn on `0.0.0.0:8000`, `ss -tn` shows api (ephemeral port) → db:5432. `dig db` IP matches `docker network inspect`.
- **Broke:** `'...postgres:'<password>'@db...'`: quotes don't nest, `$'...'` ate the `$`, wrong password, curl could not connect. Fixed by using just one pair of single quotes around the whole URL. First tried with `echo` the value.

## 2026-12-22 (~2 h)
**Broke:** disconnected db from the network, /ping was OK, but /notes/ failed with ConnectionDoesNotExistError. Reconnecting was not enough, the app kept a dead connection, and docker restart api fixed it.
**Broke:** host database - DNS error, container exited 1, port 8001 refused. dig showed SERVFAIL.
**Unplanned:** db didn't resolve: for some reason db was stopped and api 2's logs showed a DNS error. The continer was removed from DNS when it was stopped. Fixed by starting it.
**Broke C:** uvicorn on 127.0.0.1: started api2 with uvicorn --host 127.0.0.1 (CMD override). Container stays up, logs say running on http://127.0.0.1:8000. From the host, curl localhost:8002/ping - curl: (56) Recv failure: Connection reset by peer. From inside api2's namespace (netshoot), curl works. ss -tlnp shows 127.0.0.1:8000 (api has 0.0.0.0:8000). Reason: the port forward goes to the container's eth0 IP, and nothing listens there. Fix: --host 0.0.0.0.
**Mistakes:** dg typo instead of db + +short hid NXDOMAIN; missed the status line; forgot /capstone in the URL
**Next:** Day 4 Compose

## Still unclear
Nothing unclear.

## Next
- Finish Day 3: break (disconnect network, wrong hostname, listen on 127.0.0.1). Delete `db-old`.
- Week 3 Day 4: Docker Compose. Put api + db (+ a cache) in one `compose.yaml`, with healthchecks and an env file for the password, instead of long `docker run` commands.
