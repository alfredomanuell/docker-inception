## Developer documentation

### Layout

| Path | Role |
|------|------|
| `Makefile` | Runs `docker compose` against `srcs/docker-compose.yml` with `srcs/.env` for variable substitution; sources `srcs/.env` to create/remove host dirs under **`DATA_ROOT`**. |
| `srcs/docker-compose.yml` | Services, explicit `networks`, named volumes, **Docker secrets** mounted as files. |
| `srcs/requirements/<service>/` | One **Dockerfile** per service (NGINX, WordPress, MariaDB). |
| `srcs/.env.example` | Template for `srcs/.env` (tracked); real `srcs/.env` is gitignored. |
| `secrets/` | Runtime password files (ignored by Git); see `secrets/README.md`. |

### Images and base OS

- Images are **built locally** from **`debian:bookworm-slim`**. At the time of writing this matches the subject’s **“penultimate stable Debian”** if **Debian 13** is the current stable—verify against your campus copy of the subject if Debian releases shift.  
- Compose names each image **`service:inception`** (repository = service name; tag **`inception`**, never **`latest`**).

### Networking

- All services attach to **`inception_net`**.  
- **NGINX** is the only service publishing **443** to the host.  
- **php-fpm** listens on **TCP 9000** inside the network; NGINX forwards PHP requests with `fastcgi_pass wordpress:9000`.  
- **MariaDB** is reachable only on the internal network as `mariadb:3306`.

### TLS

- Self-signed certificate is generated at **build** time for `nginx`, with `TLS_CN` taken from `DOMAIN_NAME` so the CN matches your `*.42.fr` host.  
- NGINX allows only **`TLSv1.2`** and **`TLSv1.3`**. No listener on port 80.

### Volumes and persistence

- **`DATA_ROOT`** in `srcs/.env` must be **`/home/<login>/data`** (subject requirement). The **`up`** target creates **`${DATA_ROOT}/mariadb`** and **`${DATA_ROOT}/wordpress`** before Compose starts.  
- **`mariadb_data`** and **`wordpress_data`** are **Compose named volume** entries using the **`local`** driver with **`driver_opts`** so persistence lands under **`DATA_ROOT`** on the host—see **`README.md`** (*Docker volumes vs bind mounts*) for how this maps to the subject.  
- WordPress files are copied from `/opt/wp-base` in the image into the volume on first start so the volume does not hide the application tree.

### Secrets vs `.env`

- **`.env`** (in `srcs/`) holds **non-secret** configuration (`DOMAIN_NAME`, `DATA_ROOT`, database names, usernames without passwords).  
- **Docker Compose `secrets`** supply passwords to containers as **`/run/secrets/*`**. Password files must stay out of Git.

### MariaDB bootstrap

- On an empty datadir, the entrypoint installs system tables, runs a **temporary** `mariadbd` bound to a socket only, imports the SQL produced from `init.template.sql` via **`envsubst`**, shuts it down, then **`exec mariadbd`** for normal networked operation.

### WordPress bootstrap

- Waits until **MariaDB accepts TCP connections**, creates `wp-config.php` using **`MYSQL_USER`** / **`MYSQL_PASSWORD`**, runs **`wp core install`** once, and ensures the author user exists idempotently.  
- The **site administrator** login is **`WP_ADMIN_LOGIN`**; the **privileged MariaDB login** configured in SQL is **`MYSQL_ADMIN_USER`** (different concerns).

### Common issues

| Symptom | Likely cause |
|---------|--------------|
| Build fails on `TLS_CN` | Missing `DOMAIN_NAME` in `srcs/.env` or forgot `--env-file` (use `Makefile` targets). |
| Compose missing secrets file | Files under `secrets/*.txt` not created locally. |
| Volume path wrong | **`DATA_ROOT`** in `srcs/.env` must match `/home/<login>/data` and exist before bind-backed volumes are used. |
| Redirect or cookie oddities behind HTTPS | Check `DOMAIN_NAME` matches browser URL and `https://` is used consistently. |

### TLS protocol demo (evaluation)

Run against the NGINX container host/port, for example:

```bash
openssl s_client -connect "${DOMAIN_NAME}:443" -tls1_3 </dev/null
openssl s_client -connect "${DOMAIN_NAME}:443" -tls1_2 </dev/null
```

A failed handshake for **TLS 1.0/1.1** is expected when the server is configured correctly.
