# Day 29 – Introduction to Docker 🐳

## 📌 Overview
Today's focus was understanding the core fundamentals of containerization, how Docker differs from traditional Virtual Machines, its client-server architecture, and hands-on practice running and managing containers.

---

## 🧠 Task 1: What is Docker?

**Docker** is an open-source containerization platform used to package an application along with all its dependencies, libraries, and configuration files into a standardized, portable unit called a **container**. It ensures that the application runs consistently across different environments (development, testing, and production).

### 1. What is a Container and Why Do We Need Them?
* **Container:** A lightweight, standalone, executable package of software that includes everything needed to run an application—code, runtime, system tools, libraries, and settings.
* **Why We Need Them:**
  * **Eliminates Environment Issues:** Solves the classic *"it works on my machine"* problem by packaging dependencies with the app.
  * **Fast & Lightweight:** Shares the host OS kernel instead of booting a full OS, starting in seconds.
  * **Isolation:** Multiple containers can run on the same host with different library versions without conflicts.
  * **Portability & Scalability:** Runs identically on a laptop, on-premise server, or any cloud provider (AWS, Azure, GCP).

---

### 2. Containers vs Virtual Machines (VMs)

| Feature | Docker Containers | Virtual Machines (VMs) |
| :--- | :--- | :--- |
| **Virtualization Layer** | Virtualizes the **Operating System** | Virtualizes the **Hardware** (via Hypervisor) |
| **OS Kernel** | **Shares** the host machine's OS kernel | Runs a **separate, full Guest OS** per VM |
| **Size** | Lightweight (**Megabytes**) | Heavy (**Gigabytes**) |
| **Startup Time** | **Seconds** (or milliseconds) | **Minutes** (requires full OS boot) |
| **Resource Overhead** | Low CPU & RAM usage | High CPU & RAM usage |

---

### 3. Docker Architecture

Docker follows a **client-server architecture** consisting of three primary components: **Docker Client**, **Docker Host**, and **Docker Registry**.

```text
+-------------------+        REST API        +-----------------------------------+        Pull/Push        +---------------------+

|   DOCKER CLIENT   | ---------------------> |            DOCKER HOST            | <-----------------------> |   DOCKER REGISTRY   |
|  (docker CLI)     |  docker build/pull/run |                                   |                           |   (Docker Hub)      |
+-------------------+                        |  +-----------------------------+  |                           +---------------------+

                                             |  |   Docker Daemon (dockerd)   |  |                           |  [nginx]  [ubuntu]  |
                                             |  +-----------------------------+  |                           +---------------------+
                                             |     |                       |     |
                                             |     v                       v     |
                                             |  [Images]  ---------> [Containers]|
                                             +-----------------------------------+
```

#### Core Components:
* **Docker Client (`docker` CLI):** The primary interface where users execute commands (like `docker run` or `docker build`), which are sent to the daemon via a REST API.
* **Docker Daemon (`dockerd`):** The background server process running on the Docker Host that listens for API requests and manages images, containers, networks, and volumes.
* **Docker Images:** Read-only templates or blueprints containing the application code and instructions required to create a container.
* **Docker Containers:** Live, runnable instances of Docker images executing in isolated environments.
* **Docker Registry:** A central repository (such as **Docker Hub** or **AWS ECR**) used to store, share, and distribute Docker images.

#### How It Works in My Own Words:
When I run a command like `docker run nginx`, the **Docker Client** sends this request via a REST API to the **Docker Daemon**. The daemon checks if the `nginx` image exists locally on the **Docker Host**. If not, it pulls the image from the **Docker Registry (Docker Hub)** and launches a live, isolated **Container** from that image.

---

## ⚙️ Task 2: Install Docker & Verify

1. **Verify Installation:**
   ```bash
   docker --version
   ```
2. **Run `hello-world` Container:**
   ```bash
   docker run hello-world
   ```
   * **What Happened:** Docker checked locally for `hello-world`, didn't find it, pulled it from Docker Hub, created a new container, ran the executable that printed the confirmation message, and exited.

---

## 🚀 Task 3: Run Real Containers

1. **Run an Nginx Web Server & Map Port:**
   ```bash
   docker run -d -p 8080:80 nginx
   ```
   *(Accessed via browser at `http://localhost:8080`)*

2. **Run Ubuntu in Interactive Mode (`-it`):**
   ```bash
   docker run -it ubuntu bash
   ```
   *(Explored the container filesystem using Linux commands like `ls`, `pwd`, `cat /etc/os-release`, and exited using `exit`)*

3. **List Running Containers:**
   ```bash
   docker ps
   ```

4. **List All Containers (Running + Stopped):**
   ```bash
   docker ps -a
   ```

5. **Stop and Remove a Container:**
   ```bash
   docker stop <container_id_or_name>
   docker rm <container_id_or_name>
   ```

---

## 🔍 Task 4: Explore Docker Flags & Operations

1. **Detached Mode (`-d`) vs Interactive Mode (`-it`):**
   * **Interactive (`-it`):** Runs the container in the foreground and attaches our terminal to it (useful for debugging/CLI access).
   * **Detached (`-d`):** Runs the container in the background and returns the container ID, freeing up the terminal for other tasks (ideal for servers/databases).

2. **Custom Container Naming (`--name`), Port Mapping (`-p`), & Detached Mode (`-d`):**
   ```bash
   docker run -d --name nginx-demo -p 8081:80 nginx
   ```

3. **Check Container Logs:**
   ```bash
   docker logs nginx-demo
   ```

4. **Execute a Command Inside a Running Container:**
   ```bash
   docker exec -it nginx-demo bash
   ```

---

## 📸 Screenshots
> *(Add your screenshots below before pushing to GitHub)*

* **Hello World & Docker Version:**
  `![Docker Hello World](./screenshots/hello-world.png)`
* **Nginx Running in Browser:**
  `![Nginx Browser](./screenshots/nginx-browser.png)`
* **Docker PS & Logs Output:**
  `![Docker PS and Logs](./screenshots/docker-ps-logs.png)`

---

## 💡 Key Takeaways
* Containers are ephemeral by default—once a container is removed (`docker rm`), its internal data and logs are also deleted.
* Docker's lightweight architecture makes it essential for modern CI/CD pipelines, microservices, and Kubernetes deployments.
