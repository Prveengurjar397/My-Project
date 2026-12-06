# Day 32 – Docker Volumes & Networking (Revision Notes & Interview Q&A) 🐳

## 📌 Overview
Today's focus was mastering **Persistent Storage** (saving database data across container restarts/deletions) and **Container Networking** (how containers communicate via IP addresses vs. Container Names).

*(All executable shell scripts for Tasks 1–6 are saved separately in this folder for quick hands-on practice).*

---

## 💾 Part 1: Storage & Data Persistence Notes

### 1. Why Do Containers Lose Data by Default? (Task 1)
* Containers are **ephemeral (stateless)**.
* When a container runs, Docker adds a thin **read-write layer** on top of read-only image layers.
* Any data written inside the container goes into this writable layer—when `docker rm` runs, that layer and all data inside it are permanently deleted.

### 2. Named Volumes vs. Bind Mounts (Task 2 & Task 3)

| Feature | Named Volume (`-v my-data:/path`) | Bind Mount (`-v /host/path:/container/path`) |
| :--- | :--- | :--- |
| **Managed By** | **Docker** (`/var/lib/docker/volumes/...`) | **Host OS / User** (any local folder path) |
| **Portability** | High (OS-independent, works on any server) | Low (depends on exact host folder path) |
| **Best Use Case** | **Production Databases** (PostgreSQL, MySQL, MongoDB) | **Local Development** (live code changes without rebuilds) |
| **CLI Commands** | `docker volume create`, `ls`, `inspect`, `rm` | Standard Linux commands (`mkdir`, `ls`, `cp`, `rm`) |

---

## 🌐 Part 2: Docker Networking Notes (Task 4, 5 & 6)

### Visual Revision: Default `bridge` vs. Custom `bridge` Network

```text
1. DEFAULT BRIDGE NETWORK (No Phonebook / No DNS Server)
   [ c1 (172.17.0.2) ]  --- ping 172.17.0.3 --->  [ c2 (172.17.0.3) ]  ✅ WORKS (By IP)
   [ c1 (172.17.0.2) ]  --- ping c2 ----------->  [ c2 (172.17.0.3) ]  ❌ FAILS (bad address)

2. CUSTOM BRIDGE NETWORK (Built-in DNS Server 127.0.0.11)
   [ app-backend ]      --- ping app-db ------->  [ app-db ]           ✅ WORKS (By Name!)
```

### Key Takeaways for Revision:
* **Default `bridge`:** Containers can ping each other by **IP address**, but **not by container name** because there is no built-in DNS server.
* **Custom `bridge` (`docker network create`):** Docker attaches an **embedded DNS server (`127.0.0.11`)**, allowing containers to talk using **container names** (which never change even if container IPs change on restart).
* **Network Isolation:** Containers on a custom network are isolated from containers on the default bridge.

---

## 🎯 Top 10 DevOps Interview Questions & Answers (Day 32)

### Q1. Why do we need Docker Volumes if containers already have a filesystem?
* **Answer:** A container's writable layer is tied to its lifecycle—when `docker rm` runs, all data inside it is lost. Docker Volumes decouple storage from the container lifecycle, keeping data safe on the host across restarts, updates, and deletions.

### Q2. What is the difference between a Named Volume and a Bind Mount?
* **Answer:** A **Named Volume** is managed by Docker inside `/var/lib/docker/volumes/` and is portable across environments (ideal for databases). A **Bind Mount** maps a specific host directory path directly into a container (ideal for local development live-reloading).

### Q3. What happens to a Named Volume when you delete a container using `docker rm`?
* **Answer:** Named volumes remain intact on the host machine even after the container is deleted. They are only removed when explicitly deleted using `docker volume rm <name>` or `docker volume prune`.

### Q4. Why can't containers ping each other by container name on the default `bridge` network?
* **Answer:** The default `bridge` network exists for backward compatibility and lacks an embedded DNS server. Custom user-defined bridge networks include an automatic DNS resolver (`127.0.0.11`) that translates container names to IP addresses.

### Q5. Why is hardcoded IP communication bad between containers?
* **Answer:** Container IP addresses are dynamically assigned and change whenever containers restart or scale. Using container names on a custom bridge network ensures reliable service discovery regardless of IP changes.

### Q6. Explain the main Docker Network Drivers (`bridge`, `host`, `none`, `overlay`).
* **Answer:**
  * **`bridge`:** Default isolated virtual network for containers on a single host.
  * **`host`:** Removes network isolation; container directly uses the host's IP and ports.
  * **`none`:** Disables all networking for maximum isolation.
  * **`overlay`:** Enables multi-host container communication across cluster nodes.

### Q7. How do you connect an already running container to a custom network without restarting it?
* **Answer:** Using `docker network connect <network-name> <container-name>`.

### Q8. How do you mount a volume in Read-Only mode, and why use it?
* **Answer:** By appending `:ro` (e.g., `-v ./nginx.conf:/etc/nginx/nginx.conf:ro`). It prevents a container from modifying sensitive host configuration files or SSL certificates.

### Q9. What is `127.0.0.11` inside a Docker container?
* **Answer:** It is Docker's embedded DNS server IP inside `/etc/resolv.conf` for containers on custom networks, responsible for resolving container names to internal IPs.

### Q10. How do you find a container's IP address using `docker inspect`?
* **Answer:** `docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' <container-name>`
