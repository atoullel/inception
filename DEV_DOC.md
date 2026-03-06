# Developer Documentation — Inception

## Prerequisites

The following must be installed on your machine before setting up the project:

- **Docker** (v20.10+) — [Install guide](https://docs.docker.com/get-docker/)
- **Docker Compose** (v2+) — included with Docker Desktop, or install separately
- **make**
- **sudo** access (required to create bind-mount directories)
- **openssl** — used for certificate generation inside the nginx container

Check versions:
```bash
docker --version
docker-compose --version
make --version
```

---

## Setting up from scratch

### 1. Clone the repository

```bash
git clone <repo_url> inception
cd inception
```

### 2. Add the domain to `/etc/hosts`

```bash
echo "127.0.0.1 altoulle.42.fr" | sudo tee -a /etc/hosts
```

### 3. Create the secrets files

These are not tracked by git. Create them manually:

```bash
echo "your_root_password"  > secrets/db_root_password.txt
echo "your_db_password"    > secrets/db_password.txt
echo "your_admin_password" > secrets/wp_admin_password.txt
echo "your_user_password"  > secrets/wp_user_password.txt
```

Passwords must meet WordPress requirements: at least 8 characters, mixing letters, numbers, and symbols is recommended.

### 4. Create the environment file

Create `srcs/.env` (not tracked by git):

```env
DOMAIN_NAME=altoulle.42.fr

# Database
MYSQL_DATABASE=wordpress
MYSQL_USER=wordpress
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
MYSQL_PASSWORD_FILE=/run/secrets/db_password

# WordPress admin
WP_TITLE=Inception
WP_ADMIN_USER=admin
WP_ADMIN_EMAIL=admin@altoulle.42.fr
WP_ADMIN_PASSWORD_FILE=/run/secrets/wp_admin_password

# WordPress secondary user
WP_USER=author
WP_EMAIL=author@example.com
WP_USER_PASSWORD_FILE=/run/secrets/wp_user_password
```

---

## Project structure

```
inception/
├── Makefile
├── secrets/              # Plaintext secret files (gitignored)
└── srcs/
    ├── .env              # Environment variables (gitignored)
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile
        │   └── tools/init_db.sh
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf
        │   └── tools/init_nginx.sh
        └── wordpress/
            ├── Dockerfile
            └── tools/init_wp.sh
```

Each service has:
- A `Dockerfile` — builds the image from `debian:bookworm`
- An entrypoint shell script in `tools/` — handles first-run initialization

---

## Building and launching

### Build images and start containers
```bash
make
# equivalent to: docker-compose -f srcs/docker-compose.yml up --build
```

### Start without rebuilding
```bash
docker-compose -f srcs/docker-compose.yml up
```

### Build images only (no start)
```bash
make build
```

---

## Makefile reference

| Target | Description |
|---|---|
| `make` / `make up` | Create data dirs, build images, and start containers |
| `make down` | Stop containers (data preserved) |
| `make build` | Build images without starting |
| `make clean` | Stop containers (alias for `down`) |
| `make fclean` | Stop containers, remove volumes, delete host data dirs |
| `make re` | `fclean` + `up` — full rebuild from scratch |
| `make logs` | Follow logs from all containers |
| `make ps` | Show status of all containers |

---

## Managing containers

### Open a shell inside a container
```bash
docker exec -it mariadb bash
docker exec -it wordpress bash
docker exec -it nginx bash
```

### Restart a single container
```bash
docker restart mariadb
```

### Simulate a crash (test restart policy)
```bash
docker kill --signal=SIGKILL mariadb
```
The container should restart automatically due to `restart: unless-stopped`.

### View resource usage
```bash
docker stats
```

---

## Managing volumes

### List Docker volumes
```bash
docker volume ls
```

### Inspect a volume
```bash
docker volume inspect inception_db_data
docker volume inspect inception_wp_data
```

### Remove volumes (done automatically by `make fclean`)
```bash
docker-compose -f srcs/docker-compose.yml down -v
```

---

## Where data is stored and how it persists

Data is stored on the **host machine** using bind mounts, at:

| Data | Host path |
|---|---|
| MariaDB database files | `/home/alexis/data/db_data` |
| WordPress files | `/home/alexis/data/wp_data` |

These paths are mounted into the containers via Docker volumes defined in `docker-compose.yml` with `type: none` and `o: bind`. This means:

- Data survives container restarts and rebuilds (`make down` / `make up`)
- Data is **deleted** only when you run `make fclean` (which calls `sudo rm -rf` on those directories)
- You can inspect or back up the data directly from the host at those paths

The MariaDB init script (`init_db.sh`) checks for the existence of `/var/lib/mysql/mysql` (the MariaDB system database directory) before running `mariadb-install-db`, preventing re-initialization on restart.
