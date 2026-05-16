## User documentation

### What this stack provides

| Service | Role |
|--------|------|
| **NGINX** | Public HTTPS entry on port **443** only; terminates TLS (**1.2** and **1.3**); forwards PHP to WordPress. |
| **WordPress + PHP-FPM** | Runs the CMS and application code; **no** NGINX inside this container. |
| **MariaDB** | Stores the WordPress database; **not** exposed on the host (internal network only). |

### Setup before first run

1. **Environment** — Copy `srcs/.env.example` to `srcs/.env`. Set **`DOMAIN_NAME`** to `<login>.42.fr`, **`DATA_ROOT`** to `/home/<login>/data` (your 42 VM username), and choose **`WP_ADMIN_LOGIN`** so it does **not** contain forbidden substrings such as `admin` or `administrator`.

2. **Secrets** — In `secrets/`, create the four newline-free password files listed in `secrets/README.md`. These are **never** pushed to Git.

3. **`/etc/hosts`** — On the workstation or VM browser, resolve your domain to the machine that publishes port 443 (often `127.0.0.1` when testing locally).

4. **Start** — From the repository root, run `make`.

### Access

- Open **`https://<login>.42.fr`** in a browser. Expect a self-signed certificate warning; that is acceptable for the subject.  
- **HTTP on port 80** is not served; only **443** is exposed for the site.

### Locating and managing credentials

- **WordPress site owner (administrator):** username from **`WP_ADMIN_LOGIN`** in `srcs/.env`; password in **`secrets/admin_password.txt`** (one line, no quotes).  
- **Second WordPress user (author):** username **`WP_AUTHOR_LOGIN`**; password in **`secrets/user_password.txt`**.  
- **Database application user** (`MYSQL_USER`): password in **`secrets/db_password.txt`** (used by WordPress to connect to MariaDB).  
- **MariaDB `root`:** password in **`secrets/root_password.txt`** (used for DB administration; not for routine WordPress logins).

Never commit `srcs/.env` or `secrets/*.txt`. If you rotate a password, update the matching secret file and recreate the stack (or apply DB changes) as needed.

### Checking that services are running

From the repository root:

```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps
```

All three services should show **`running`**. You can confirm TLS and the vhost with:

```bash
openssl s_client -connect "<login>.42.fr:443" -tls1_3 </dev/null
```

(Use the same hostname as in `DOMAIN_NAME` and `/etc/hosts`.)

### Evaluation checklist (user side)

- WordPress should open **already installed** (no installation wizard).  
- Log in with the **site owner** account (`WP_ADMIN_LOGIN` + password from `admin_password.txt`).  
- Log in with the **author** account (`WP_AUTHOR_LOGIN` + password from `user_password.txt`) to post comments.  
- After a VM reboot, run `make` again and confirm that previous edits to pages and comments remain (persistence).

### Stopping and cleaning

- `make down` stops the stack.  
- `make fclean` removes Compose volumes and local data under the host directory configured as **DATA_ROOT** in `srcs/.env` — use only when you intend to wipe databases and files.
