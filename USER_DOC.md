# User Documentation — Inception

## What services are provided?

The Inception stack runs three services:

| Service | Role |
|---|---|
| **NGINX** | Web server and HTTPS entry point. All traffic goes through it on port 443. |
| **WordPress** | The website and blog platform. Runs PHP-FPM in its own container. |
| **MariaDB** | The database that stores all WordPress content, users, and settings. |

There is no direct access to MariaDB or WordPress from outside — everything goes through NGINX.

---

## Starting and stopping the project

All commands are run from the root of the repository (`/home/alexis/inception`).

### Start
```bash
make
```
This builds the Docker images (if needed) and starts all containers. The site will be available once all containers are healthy (usually 30–60 seconds on first run).

### Stop (keep data)
```bash
make down
```
Stops all containers. All data (database, WordPress files) is preserved.

### Full reset (deletes all data)
```bash
make fclean
```
Stops all containers and **permanently deletes** all stored data (database and WordPress files). Use this only if you want a clean slate.

### Restart after a clean
```bash
make re
```
Equivalent to `make fclean` followed by `make`.

---

## Accessing the website

Open your browser and go to:

```
https://altoulle.42.fr
```

> Your browser will display a security warning because the SSL certificate is self-signed. This is expected — click "Advanced" and proceed.

### Accessing the WordPress administration panel

```
https://altoulle.42.fr/wp-admin
```

Log in with the admin credentials (see [Credentials](#credentials) below).

---

## Credentials

Credentials are stored in plain text files inside the `secrets/` directory at the root of the repository:

| File | Contents |
|---|---|
| `secrets/db_root_password.txt` | MariaDB root password |
| `secrets/db_password.txt` | MariaDB password for the WordPress user |
| `secrets/wp_admin_password.txt` | WordPress administrator password |
| `secrets/wp_user_password.txt` | WordPress secondary user (author) password |

The WordPress admin username is set in `srcs/.env` as `WP_ADMIN_USER` (default: `admin`).

> These files are listed in `.gitignore` and are never committed to the repository.

---

## Checking that services are running correctly

### See all running containers
```bash
make ps
# or
docker ps
```

All three containers (`nginx`, `wordpress`, `mariadb`) should show status `Up`.

### Follow live logs
```bash
make logs
```

### Check a specific container
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### Test HTTPS is working
```bash
curl -k https://altoulle.42.fr
```

Should return the WordPress HTML page.

### Verify TLS version
```bash
openssl s_client -connect altoulle.42.fr:443 -tls1_2 </dev/null 2>&1 | grep Protocol
openssl s_client -connect altoulle.42.fr:443 -tls1_3 </dev/null 2>&1 | grep Protocol
```

Both should succeed. TLS 1.1 and below are rejected:
```bash
openssl s_client -connect altoulle.42.fr:443 -tls1_1 </dev/null 2>&1 | grep -E "alert|Protocol"
```
