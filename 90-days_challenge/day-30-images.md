# Day 30 – Docker Images & Container Lifecycle 🐳

## 📌 Overview
Today's focus was understanding the internal relationship between Docker images and containers, how Docker uses layered architecture and caching to optimize builds and storage, managing the complete container lifecycle, and performing system cleanup.

---

## 🖼️ Task 1: Docker Images & Base Image Comparison

### 1. Pull Images from Docker Hub
```bash
docker pull nginx
docker pull ubuntu
docker pull alpine
```

### 2. List Local Images
```bash
docker images
```

### 3. `ubuntu` vs `alpine` — Why is Alpine Much Smaller?

| Feature | `ubuntu` Image | `alpine` Image |
| :--- | :--- | :--- |
| **Approximate Size** | ~75 – 80 MB | ~7 – 8 MB |
| **Core Utilities** | Full GNU Coreutils & `apt` package manager | Minimal `BusyBox` utilities & `apk` package manager |
| **C Library** | `glibc` (heavier, feature-rich) | `musl libc` (lightweight, fast) |
| **Best Use Case** | General debugging and apps needing standard Linux packages | Production containers where small size, fast pulls, and minimal attack surface are critical |

### 4. Inspect an Image
```bash
docker inspect nginx
```
* **Key Information Found:** Image ID (SHA256), creation date, OS/Architecture (`linux/amd64`), environment variables (`ENV`), exposed ports (`EXPOSE 80`), default `CMD`/`ENTRYPOINT`, and read-only layer hashes (`RootFS`).

### 5. Remove an Unused Image
```bash
docker rmi alpine
```

---

## 🥞 Task 2: Image Layers & Caching

### 1. View Image Layers
```bash
docker image history nginx
```

### 2. Understanding Image Layers & `0B` Layers
* **What are Image Layers?**
  A Docker image is built as a stack of **read-only layers**. Every instruction in a `Dockerfile` (such as `FROM`, `RUN`, `COPY`) creates a new layer representing only the filesystem changes (diffs) from the previous layer. When a container runs, Docker adds a thin **read-write container layer** on top.
* **Why Do Some Layers Show `0B`?**
  Instructions that only modify image metadata or configuration—such as `ENV`, `EXPOSE`, `WORKDIR`, `LABEL`, or `CMD`—do not add files to the filesystem, so their layer size is `0B`.
* **Why Does Docker Use Layers?**
  1. **Build Caching:** If you modify one line in a `Dockerfile`, Docker reuses cached layers above that change instead of rebuilding everything from scratch.
  2. **Storage & Bandwidth Efficiency:** Multiple images sharing the same base image (e.g., `alpine`) share those base layers on disk and don't re-download them.

---

## 🔄 Task 3: Full Container Lifecycle

Practiced every state transition on a single container (`lifecycle-demo`) and verified with `docker ps -a`:

```bash
# 1. Create a container without starting it (Status: Created)
docker create --name lifecycle-demo nginx

# 2. Start the container (Status: Up / Running)
docker start lifecycle-demo

# 3. Pause all processes inside the container (Status: Up (Paused))
docker pause lifecycle-demo

# 4. Unpause the container (Status: Up)
docker unpause lifecycle-demo

# 5. Stop the container gracefully (Status: Exited (0))
docker stop lifecycle-demo

# 6. Restart the container (Status: Up)
docker restart lifecycle-demo

# 7. Forcefully terminate the container immediately (Status: Exited (137))
docker kill lifecycle-demo

# 8. Permanently delete the container
docker rm lifecycle-demo
```

---

## 🛠️ Task 4: Working with Running Containers

### 1. Run Nginx in Detached Mode
```bash
docker run -d --name web-server -p 8080:80 nginx
```

### 2. View Container Logs & Real-Time Follow Mode
```bash
# View existing logs
docker logs web-server

# Stream live logs in real time (Press Ctrl+C to exit)
docker logs -f web-server
```

### 3. Interactive Shell Access (`exec`) vs Single Command Execution
```bash
# Enter inside the running container shell
docker exec -it web-server bash

# Run a single command inside the container without entering its shell
docker exec web-server ls -la /usr/share/nginx/html
```

### 4. Inspect Container Details (IP, Ports, Mounts)
```bash
# Full JSON metadata
docker inspect web-server

# Extract specific fields using Go templates
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web-server
docker inspect -f '{{json .NetworkSettings.Ports}}' web-server
docker inspect -f '{{json .Mounts}}' web-server
```

---

## 🧹 Task 5: Docker System Cleanup

### 1. Stop All Running Containers in One Command
```bash
# Linux / macOS / Git Bash
docker stop \$(docker ps -q)

# Windows PowerShell
docker ps -q | ForEach-Object { docker stop \$_ }
```

### 2. Remove All Stopped Containers in One Command
```bash
docker container prune -f
```

### 3. Remove All Unused Images
```bash
docker image prune -a -f
```
*(Bonus: To clean up stopped containers, unused networks, and dangling images in one step, use `docker system prune -f`)*

### 4. Check Docker Disk Space Usage
```bash
docker system df
```

---

## 🎯 DevOps Fresher Interview Questions & Answers (Day 30)

### Q1. What is the difference between `docker stop` and `docker kill`?
* **Answer:** `docker stop` performs a **graceful shutdown** by sending a `SIGTERM` signal to the container's main process (PID 1), giving it a default 10-second grace period to finish tasks and save state before sending `SIGKILL`. `docker kill` performs an **immediate, forceful shutdown** by sending `SIGKILL` directly, terminating the process without cleanup.

### Q2. What is the difference between `docker pause` and `docker stop`?
* **Answer:** `docker pause` uses Linux `cgroups` freezer to **suspend all processes** inside the container while keeping its state intact in memory (RAM). `docker stop` **terminates the processes** completely and frees up CPU and memory resources.

### Q3. Why do production teams prefer `alpine` over `ubuntu` as a base image?
* **Answer:** `alpine` is around **7–8 MB** compared to `ubuntu` (~75+ MB). Smaller images reduce CI/CD build times, lower registry storage costs, speed up container deployments/scaling, and contain far fewer pre-installed packages—which minimizes security vulnerabilities (CVEs).

### Q4. How do Docker image layers improve performance?
* **Answer:** Each layer in a Docker image is read-only and cached. If multiple images share the same base layers, Docker stores only one copy on disk. During builds, Docker reuses unchanged cached layers and only rebuilds from the modified instruction onward, dramatically speeding up image creation.

### Q5. What happens to files written inside a running container when it is deleted?
* **Answer:** When a container runs, Docker adds a thin **writable layer** on top of the read-only image layers (Copy-on-Write strategy). Any files created or modified inside the container live in this writable layer and are **permanently deleted** when `docker rm` is executed—unless persisted using Docker Volumes or Bind Mounts.

---

## 📸 Screenshots
> *(Replace paths with your actual screenshot filenames before pushing)*

* **Docker Images & History Layers:** `![Docker Images and History](./screenshots/images-history.png)`
* **Container Lifecycle States (`ps -a`):** `![Container Lifecycle](./screenshots/container-lifecycle.png)`
* **Docker Inspect & Cleanup (`system df`):** `![Docker Cleanup](./screenshots/cleanup-df.png)`
