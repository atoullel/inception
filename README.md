*This project has been created as part of the 42 curriculum by altoulle.*

# Inception

## Description

Inception is a system administration project from the 42 curriculum. The goal is to set up a small infrastructure composed of multiple services running inside a dedicated virtual machine using **Docker** and **Docker Compose**.

The infrastructure consists of three containerized services:

- **NGINX** — the sole entry point to the infrastructure, listening on port 443 (HTTPS only, TLSv1.2/TLSv1.3).
- **WordPress + PHP-FPM** — the web application, running without NGINX inside its own container.
- **MariaDB** — the database backend for WordPress.

Each service runs in its own container, built from a custom `Dockerfile` based on `debian:bookworm`. No pre-built images from Docker Hub are used (except the base OS image). Data is persisted via Docker volumes mounted on the host machine.

### Design Choices

#### Virtual Machines vs Docker

| | Virtual Machines | Docker |
|---|---|---|
| Isolation | Full OS-level isolation (hypervisor) | Process-level isolation (kernel namespaces + cgroups) |
| Resource usage | Heavy — each VM has its own OS kernel | Lightweight — containers share the host kernel |
| Boot time | Minutes | Milliseconds |
| Portability | Large disk images, hardware-dependent | Small images, runs anywhere Docker is installed |
| Use case | Full OS environments, strong security boundaries | Microservices, reproducible app environments |

Docker is used here because the project requires lightweight, reproducible service isolation without the overhead of full virtual machines.

#### Secrets vs Environment Variables

| | Environment Variables | Docker Secrets |
|---|---|---|
| Visibility | Visible via `docker inspect`, process environment, logs | Mounted as in-memory files at `/run/secrets/`, not exposed |
| Security | Low — leaked easily | High — only accessible inside the container that needs them |
| Use case | Non-sensitive config (domain name, DB name, usernames) | Passwords, tokens, credentials |

This project uses Docker secrets for all passwords (`db_password`, `db_root_password`, `wp_admin_password`, `wp_user_password`) and plain environment variables for non-sensitive values like `DOMAIN_NAME` and `MYSQL_USER`.

#### Docker Network vs Host Network

| | Docker Network (bridge) | Host Network |
|---|---|---|
| Isolation | Containers get their own virtual network | Containers share the host's network stack |
| Port control | Explicit port mapping required | All ports exposed directly |
| Inter-container comms | By container name (DNS) | Via localhost |
| Security | Better — containers cannot reach the host network freely | Weaker — no network isolation |

This project uses a custom **bridge network** (`inception_net`). Containers communicate with each other by name (e.g., WordPress connects to `mariadb:3306`). Only port 443 is exposed to the host.

#### Docker Volumes vs Bind Mounts

| | Docker Volumes | Bind Mounts |
|---|---|---|
| Managed by | Docker | The host filesystem |
| Location | Docker-managed path (`/var/lib/docker/volumes/`) | Any host path you specify |
| Portability | Self-contained, easy to back up | Depends on the host directory existing |
| Use case | Production data, managed lifecycle | Development (live code sync), specific host paths |

This project uses **bind mounts** configured as Docker volumes with `type: none` and `o: bind`, pointing to:
- `/home/alexis/data/db_data` — MariaDB database files
- `/home/alexis/data/wp_data` — WordPress files

This satisfies the subject requirement that data must persist on the host VM at a specific path.

---

## Instructions

### Prerequisites

- Docker and Docker Compose installed
- `sudo` access (to create data directories)
- Add your domain to `/etc/hosts`:

```bash
echo "127.0.0.1 altoulle.42.fr" | sudo tee -a /etc/hosts
```

### Setup

1. Clone the repository:
```bash
git clone <repo_url> inception
cd inception
```

2. Create a `srcs/.env` file (not tracked by git):
```env
DOMAIN_NAME=altoulle.42.fr
MYSQL_DATABASE=wordpress
MYSQL_USER=wordpress
MYSQL_ROOT_PASSWORD_FILE=/run/secrets/db_root_password
MYSQL_PASSWORD_FILE=/run/secrets/db_password
WP_TITLE=Inception
WP_ADMIN_USER=admin
WP_ADMIN_EMAIL=admin@altoulle.42.fr
WP_ADMIN_PASSWORD_FILE=/run/secrets/wp_admin_password
WP_USER=author
WP_EMAIL=author@example.com
WP_USER_PASSWORD_FILE=/run/secrets/wp_user_password
```

3. Create the secrets files in `secrets/`:
```bash
echo "your_root_password"  > secrets/db_root_password.txt
echo "your_db_password"    > secrets/db_password.txt
echo "your_admin_password" > secrets/wp_admin_password.txt
echo "your_user_password"  > secrets/wp_user_password.txt
```

### Running the project

| Command | Description |
|---|---|
| `make` | Build images and start all containers |
| `make down` | Stop containers |
| `make fclean` | Stop containers, remove volumes and data |
| `make re` | Full rebuild from scratch |
| `make logs` | Follow container logs |
| `make ps` | Show running containers |

Once running, visit: **https://altoulle.42.fr**

> Your browser will show a certificate warning because it is self-signed — this is expected.

---

## Resources

### Documentation
- [Docker official documentation](https://docs.docker.com/)
- [Docker Compose reference](https://docs.docker.com/compose/compose-file/)
- [Docker secrets](https://docs.docker.com/engine/swarm/secrets/)
- [NGINX SSL configuration](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [MariaDB Docker setup](https://mariadb.com/kb/en/installing-and-using-mariadb-via-docker/)
- [WordPress WP-CLI documentation](https://wp-cli.org/)
- [OpenSSL self-signed certificates](https://www.openssl.org/docs/)

### Articles & Tutorials
- [Docker networking overview](https://docs.docker.com/network/)
- [Volumes vs bind mounts](https://docs.docker.com/storage/volumes/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)
- [TLS 1.2 vs TLS 1.3](https://www.cloudflare.com/learning/ssl/why-use-tls-1.3/)

### AI Usage

GitHub Copilot (Claude Sonnet) was used during this project for the following tasks:

- **Debugging** — diagnosing issues with container restart behavior, TLS configuration, and MariaDB initialization errors (e.g., `mysql.user table already exists`).
- **Configuration review** — reviewing `docker-compose.yml`, `nginx.conf`, and shell init scripts for correctness and security issues (e.g., missing `env_file` causing empty `CN` in SSL certificate, missing `ssl_protocols` directive).

AI was used as a reference and debugging aid, not to generate the core implementation from scratch.
