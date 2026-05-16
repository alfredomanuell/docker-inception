# Secrets (not committed)

Create four **one-line** text files in this directory before `make` (each file = password only, no quotes):

| File | Used for |
|------|----------|
| `db_password.txt` | MariaDB user `${MYSQL_USER}` and WordPress DB connection |
| `admin_password.txt` | MariaDB user `${MYSQL_ADMIN_USER}` and WordPress site administrator |
| `root_password.txt` | MariaDB `root@localhost` |
| `user_password.txt` | Second WordPress user (`${WP_AUTHOR_LOGIN}`, author role) |

Do **not** commit these files. Evaluators create them locally together with `srcs/.env` as required by the subject.
