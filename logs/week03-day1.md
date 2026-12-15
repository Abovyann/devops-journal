## 2026-12-14 - 2026-12-15 (~6h)
**Learned:** containers are isolated processes (via namespaces and cgroups) sharing the host kernel, unlike VMs which run on their own kernel.
**Learned:** images have layered architecture, each instruction that changes files adds a new layer. 
**Learned:** run -d/--name/--rm/-p/-e/--memory, exec -it, logs, ps -a, stop, rm, inspect with jq
**Built:** Docker Engine in WSL; Postgres 17 with database, port on localhost only
**Broke:** ran an image on same port twice, the container was created but not started
**Broke:** without POSTGRES_PASSWORD the container started and exited 1. The reason was found in docker logs
**Broke:** stopped the db container and nc -zv said "Connection refused".
**Mistake:** wrong jq path gave null without error
**Unclear:** Nothing. 
**Next:** Day 2 - Dockerfile, choose a capstone app.
