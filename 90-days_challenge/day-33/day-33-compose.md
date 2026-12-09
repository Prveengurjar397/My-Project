# Day 33 – Docker Compose: Multi-Container Basics 🐳

## 📌 Overview
Today's focus was learning **Docker Compose** to define, configure, and run multi-container applications using a single declarative YAML file (`docker-compose.yml`), automating networks, persistent volumes, service dependencies, and environment variable management.

*(All individual `docker-compose.yml` files and test scripts for Tasks 1–5 are organized in separate folders inside `2026/day-33/`).*

---

## 🧠 Core Concepts & Visual Architecture

```text
                  [ docker-compose up -d ]
                             │
         ┌───────────────────┴───────────────────┐
         ▼                                       ▼
┌─────────────────────┐                 ┌─────────────────────┐
│  Service: wordpress │                 │     Service: db     │
│  (wordpress:latest) │ ── DNS: db ───► │     (mysql:8.4)     │
│  Port: 8080 -> 80   │   (Port 3306)   │  Volume: db_wpdata  │
└─────────────────────┘                 └─────────────────────┘
         └───────────────────┬───────────────────┘
                             ▼
            [ Auto-Created Default Bridge Network ]
```

### Key Takeaways for Quick Revision:
1. **Automatic Networking:** Compose automatically creates an isolated custom bridge network for your stack—services talk to each other directly using their **service names** (e.g., `WORDPRESS_DB_HOST: db:3306`).
2. **Data Persistence Across Restarts:** Running `docker-compose down` stops and removes containers and the network, **but preserves named volumes** (`db_wpdata`). Data is only deleted when `docker-compose down -v` is executed.
3. **Secrets Security (`.env`):** Never hardcode passwords inside `docker-compose.yml` when pushing to GitHub. Store secrets in a local `.env` file (added to `.gitignore`), reference them via `${VARIABLE_NAME}`, and commit only `.env.example`.

---

## 📋 Task 4 Cheatsheet: Essential Docker Compose Commands

| Command | Action / Description |
| :--- | :--- |
| `docker compose version` | Verify Docker Compose installation and version |
| `docker compose up -d` | Create and start all services in detached (background) mode |
| `docker compose ps` | List running containers managed by the current Compose file |
| `docker compose logs` | View combined logs from all services |
| `docker compose logs -f db` | Stream real-time logs for a specific service (`db`) |
| `docker compose stop` | Stop running containers without removing them |
| `docker compose start` | Restart previously stopped Compose containers |
| `docker compose down` | Stop and remove containers + default network (keeps volumes intact) |
| `docker compose down -v` | Stop and remove containers, network, **and named volumes** |
| `docker compose up -d --build` | Rebuild custom Docker images before starting containers |
| `docker compose config` | Validate YAML syntax and preview resolved `.env` variables |

---

## 🎯 Top 10 DevOps Interview Questions & Answers (Docker Compose)

### Q1. What is Docker Compose and why do we use it?
* **Answer:** Docker Compose is a tool for defining and running multi-container Docker applications using a single YAML configuration file (`docker-compose.yml`). Instead of manually running multiple `docker run`, `docker network create`, and `docker volume create` commands, Compose spins up the entire stack with a single command (`docker compose up -d`).

### Q2. What is the difference between `docker compose stop` and `docker compose down`?
* **Answer:** `docker compose stop` only **halts the running containers** (leaving containers, networks, and volumes intact so they can be resumed with `docker compose start`). `docker compose down` **stops and permanently removes** the containers and the default network, while preserving named volumes unless `-v` is specified.

### Q3. How do containers communicate with each other in Docker Compose?
* **Answer:** Docker Compose automatically creates a custom user-defined bridge network for the project and attaches all defined services to it. Because custom bridge networks have an embedded DNS server, containers can reach each other directly using their **service names** as hostnames.

### Q4. Does `depends_on` wait for a database to be completely ready to accept connections?
* **Answer:** No. `depends_on` only controls **container startup order** (it starts `db` before `wordpress`), not application readiness. To ensure a database is fully initialized before the backend connects, we use **healthchecks** (`healthcheck` + `condition: service_healthy`) or retry logic in the application.

### Q5. How do you manage environment variables and secrets securely in Docker Compose?
* **Answer:** We define sensitive values in a local `.env` file (excluded from Git via `.gitignore`) and reference them inside `docker-compose.yml` using `${VAR_NAME}` syntax, or load them via the `env_file:` directive. We verify variable substitution using `docker compose config`.

### Q6. When do you need to run `docker compose up --build`?
* **Answer:** When a service uses `build: .` (a custom `Dockerfile`) and you make changes to the source code or `Dockerfile`, Docker Compose will reuse the existing cached image unless `--build` is passed to force an image rebuild.

### Q7. How do you scale a specific service using Docker Compose?
* **Answer:** Using the `--scale` flag at runtime: `docker compose up -d --scale web=3` (Note: the service must not have a fixed `container_name` or conflicting static host port binding).

### Q8. What is the difference between `docker-compose` (V1) and `docker compose` (V2)?
* **Answer:** V1 (`docker-compose`) was a legacy standalone Python binary (now deprecated), whereas V2 (`docker compose`) is rewritten in Go and integrated directly as a native Docker CLI plugin with faster performance and better feature parity.

### Q9. How can you inspect only the logs of a single service in a 5-container Compose stack?
* **Answer:** Run `docker compose logs -f <service_name>` (for example, `docker compose logs -f wordpress`).

### Q10. What happens if you edit `docker-compose.yml` for only one service and run `docker compose up -d` again?
* **Answer:** Docker Compose detects configuration changes intelligently—it recreates **only the modified service** while leaving unchanged services running without downtime.
