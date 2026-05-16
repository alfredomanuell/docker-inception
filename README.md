*This project has been created as part of the 42 curriculum by achivela.*

## Description

**Inception** is a system-administration exercise: a small production-like web stack runs entirely in Docker on a Linux VM, orchestrated by **Docker Compose** and a root **`Makefile`**. The stack serves **WordPress** over **HTTPS** with **NGINX** terminating **TLS 1.2 and 1.3** only, **PHP-FPM** handling PHP outside NGINX, and **MariaDB** storing the application database. Everything required to configure the project lives under **`srcs/`**; images are built locally from **Debian** base layers—no pre-built application images from a registry.

## Instructions

### Prerequisites

- Docker Engine with **Compose v2**
- On the VM, map your subject domain to the machine that listens on **443**, e.g. in `/etc/hosts`: `127.0.0.1 your_login.42.fr` (use your **42 intra login**; the hostname must be `login.42.fr`)

### Configuration

1. Copy **`srcs/.env.example`** to **`srcs/.env`**. Set **`DOMAIN_NAME`**, **`DATA_ROOT`** (must be `/home/<your_login>/data` per your login), database identifiers, WordPress titles, and the **`WP_ADMIN_LOGIN`** value (must **not** contain `admin`, `Admin`, `administrator`, etc., per the subject).
2. Create the four **one-line** password files under **`secrets/`** listed in **`secrets/README.md`**. Do **not** commit secrets or `srcs/.env`.

### Build and run

From the **repository root**:

```bash
make         # creates host data dirs, builds images, starts all services
make down    # stops containers
make fclean  # removes project containers, images, and named volume data on disk (destructive)
```

The site is available at **`https://<login>.42.fr`** (port **443** only; expect a self-signed certificate warning). Further **user** and **developer** detail: **`USER_DOC.md`**, **`DEV_DOC.md`**.

## Project description

### Docker and sources in this repository

Each mandatory service (**`nginx`**, **`wordpress`**, **`mariadb`**) has its own **Dockerfile** under **`srcs/requirements/<service>/`**. **`srcs/docker-compose.yml`** declares services, an explicit bridge **`network`**, **named volumes** for MariaDB and WordPress files, **Docker secrets** for passwords, and builds images tagged **`service:inception`** (never **`latest`**). TLS material for NGINX is generated at image build time; configuration templates are rendered at container start. WordPress and MariaDB entrypoints bootstrap databases and **`wp core install`** once, then **`exec`** real daemons as PID 1 (no infinite loops as process managers).

### Main design choices

- **Single public entrypoint:** only the **NGINX** service publishes **443** to the host; MariaDB stays on the internal network.
- **PHP-FPM over TCP:** NGINX reaches **`wordpress:9000`**; FPM is not co-located with NGINX in one container.
- **Secrets vs plaintext in Git:** passwords are read from **`/run/secrets/*`**; non-secret settings use **`srcs/.env`** (ignored by Git for the real file).
- **Persistence:** two **Compose named volumes** are backed by directories under **`/home/<login>/data/`** on the VM so evaluators can inspect host paths while still using **`volume:`** entries in Compose (see comparison below).

### Virtual Machines vs Docker

A **VM** runs a full guest OS on emulated or virtual hardware; each VM carries its own kernel and heavy disk images. **Docker** shares the host kernel and isolates processes with namespaces and cgroups. Containers start faster, use less RAM, and are easier to rebuild from declarative Dockerfiles and Compose—ideal for this subject’s multi-service stack—while VMs remain useful when you need a different OS or kernel than the host.

### Secrets vs environment variables

**Environment variables** in **`srcs/.env`** are convenient for non-sensitive configuration (domains, DB names, usernames without passwords). **Docker secrets** (here: files under **`secrets/`**, mounted into containers) avoid passing passwords through the environment where they show up in process listings and logs. The subject requires a **`.env`** for variables and **recommends secrets** for confidential values; storing real passwords only in Git-tracked files would fail evaluation.

### Docker network vs host network

**User-defined bridge networks** (e.g. `inception_net`) give each container a stable DNS name (`mariadb`, `wordpress`), isolate traffic from unrelated containers, and avoid exposing database ports on the host. **`network_mode: host`** removes that isolation and is **forbidden** by the subject. This project uses an explicit **`networks:`** block only.

### Docker volumes vs bind mounts

A **bind mount** maps a host path directly into a container (**`-v /host/path:/container/path`**). A **named volume** is managed by Docker under a logical name; data persists even if the container is removed. The subject requires **two named volumes** (WordPress DB + files) and states that **bind mounts are not allowed for those two storages**, while still requiring data under **`/home/login/data`**. Here, each named volume uses the **`local`** driver with **`driver_opts`** so the volume’s storage is a **directory under `/home/<login>/data/`**: you still declare **`volumes: mariadb_data:`** / **`wordpress_data:`** in Compose (named volumes), and the backing path on the VM matches the subject’s layout.

## Resources

- [Docker Documentation — Overview](https://docs.docker.com/get-started/overview/)
- [Docker Compose specification](https://docs.docker.com/compose/compose-file/)
- [NGINX SSL module](http://nginx.org/en/docs/http/ngx_http_ssl_module.html)
- [WordPress Developer Resources](https://developer.wordpress.org/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/documentation/)

### Use of AI

AI assistants were used **only as a drafting and review aid** (e.g. outlining documentation sections, double-checking subject wording, suggesting Makefile and Compose patterns). All **Dockerfiles, entrypoints, and configuration** were verified, executed locally, and must be **fully understood** by the author for defense—consistent with the subject’s AI guidelines.
