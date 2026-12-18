# Week 3, Day 2: Dockerfile for the capstone

Studied in short blocks between work. Hours are estimates.

## 2026-12-16 – 2026-12-18 (~4 h)
- **Capstone repo:** copied testdrivenio/fastapi-crud-async (MIT) into my own `capstone` repo, deleted its Dockerfile and compose file.
- **Learned:** `FROM`, `WORKDIR`, `COPY src dest`, `RUN` and `CMD` differences; words after the image name replace `CMD`; `ENTRYPOINT` + `CMD`.
- **Learned:** layer cache: if one step changes, it rebuilds it and every step after. Copy `requirements.txt` and `pip install` before `COPY . .`. `.dockerignore` keeps `.env` and caches out of the image.
- **Built:** `src/Dockerfile` (python:3.11-slim, uvicorn on `0.0.0.0:8000`). Ran it with `--network host` against my `db` container; `/ping` and `POST /notes/` work.
- **Broke:** `COPY ./app .` copies the folder's contents, not the folder, so `No module named 'app'`. Found it with `docker run --rm capstone:dev ls -R /app`.
- **Broke:** tried password with `$` in double quotes: bash removed the `$@`, the URL lost its `@` and the app crashed on the port number. Fixed by single quotes.
- **Broke:** no `DATABASE_URL` and `NoneType` error from `create_engine(None)` in `db.py`. Moving `COPY . .` above `pip install` made every code change reinstall all packages.

## Still unclear
- `COPY` source vs destination. 

## Next
- Week 3 Day 3: volumes and Docker networks
