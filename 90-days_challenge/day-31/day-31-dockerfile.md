# Day 31 – Dockerfile: Build Your Own Custom Images 🐳

## 📌 Overview
Today's focus was writing custom `Dockerfile`s, mastering core Dockerfile instructions (`FROM`, `RUN`, `COPY`, `WORKDIR`, `EXPOSE`, `CMD`, `ENTRYPOINT`), optimizing build speed using layer caching, excluding unnecessary files with `.dockerignore`, and containerizing a custom static web application.

---

## 🛠️ Task 1: Your First Dockerfile

### 1. Project Setup
```bash
mkdir my-first-image && cd my-first-image
```

### 2. `Dockerfile`
```dockerfile
FROM ubuntu:latest

RUN apt-get update && apt-get install -y curl

CMD ["echo", "Hello from my custom image!"]
```

### 3. Build & Run
```bash
docker build -t my-ubuntu:v1 .
docker run my-ubuntu:v1
```
* **Output:** `Hello from my custom image!`

---

## 📋 Task 2: Core Dockerfile Instructions

### `Dockerfile` (Using All Key Instructions)
```dockerfile
# 1. Base image
FROM python:3.11-alpine

# 2. Set working directory inside the container
WORKDIR /app

# 3. Copy application files from host to container
COPY . .

# 4. Execute commands during image build time
RUN pip install --no-cache-dir -r requirements.txt

# 5. Document the port the container listens on
EXPOSE 5000

# 6. Default command executed when container starts
CMD ["python", "app.py"]
```

### Quick Revision: What Each Instruction Does

| Instruction | Purpose | Execution Phase |
| :--- | :--- | :--- |
| **`FROM`** | Sets the base image for subsequent instructions | Build time |
| **`WORKDIR`** | Sets the active directory inside the container (creates it if missing) | Build & Runtime |
| **`COPY`** | Copies files/directories from the host build context into the image | Build time |
| **`RUN`** | Executes shell commands (e.g., installing packages) and commits a new layer | Build time |
| **`EXPOSE`** | Documents which network port the containerized app uses | Metadata only |
| **`CMD`** | Defines the default command/arguments when a container launches | Runtime |

---

## ⚡ Task 3: `CMD` vs `ENTRYPOINT`

### 1. Testing `CMD` Behavior (Full Override)
```dockerfile
FROM ubuntu:latest
CMD ["echo", "hello testing env"]
```
* `docker run understand:stage1` → Prints default message: `hello testing env`
* `docker run understand:stage1 hello` → **Fails with error:** `exec: "hello": executable file not found in $PATH` (Because passing `hello` completely replaces the entire `["echo", "hello testing env"]` instruction, and `hello` is not a valid Linux binary).
* `docker run understand:stage1 echo "hello from testing"` → **Overrides** the default `CMD` and prints: `hello from testing`
* `docker run understand:stage1 date` → Replaces the command with `date` and prints the current container date/time.

### 2. Testing `ENTRYPOINT` Behavior (Argument Appending)
```dockerfile
FROM ubuntu:latest
ENTRYPOINT ["echo"]
```
* `docker run understand:stage1` → Prints an empty line (runs `echo` with no arguments).
* `docker run understand:stage1 hello i am ubuntu` → **Appends** the CLI arguments to `ENTRYPOINT` (`echo hello i am ubuntu`) and prints: `hello i am ubuntu`.

### 3. When to Use Which? (Key Takeaway)
* **Use `CMD`** when you want to set a default command or arguments that users can **completely replace/override** at runtime (`docker run <image> <new-command>`).
* **Use `ENTRYPOINT`** when you want the container to act like a **fixed executable** where anything passed after the image name in `docker run` is treated as an argument appended to that executable.
* **Best Practice Together:** Combine both—put the fixed executable in `ENTRYPOINT` and default flags in `CMD` (e.g., `ENTRYPOINT ["nginx"]` and `CMD ["-g", "daemon off;"]`).

### 🎯 Interview Questions on `CMD` vs `ENTRYPOINT`

* **Q1. What happens if you pass arguments during `docker run` when an image uses `CMD` vs `ENTRYPOINT`?**
  * **Answer:** With **`CMD`**, passing arguments at `docker run` completely **replaces** the entire `CMD` instruction (so you must include the executable name, like `docker run my-image echo "hi"`). With **`ENTRYPOINT`**, the executable remains fixed and any arguments passed at `docker run` are **appended** to it.

* **Q2. Can we override an `ENTRYPOINT` at runtime if needed?**
  * **Answer:** Yes, by explicitly using the `--entrypoint` flag during `docker run` (for example: `docker run --entrypoint /bin/bash my-image`).

* **Q3. Why do Dockerfiles often use both `ENTRYPOINT` and `CMD` together?**
  * **Answer:** Using them together gives the best of both worlds—`ENTRYPOINT` defines the fixed main executable (e.g., `ENTRYPOINT ["python3", "app.py"]`), while `CMD` provides default flags or arguments (e.g., `CMD ["--port", "8080"]`) that can still be easily overridden at runtime without retyping the main command.

---


## 🌐 Task 4: Build a Simple Web App Image

### 1. `index.html`
```html
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>My Custom Docker Web App</title>
</head>
<body>
  <h1>Hello from My Custom Nginx Container! 🚀</h1>
  <p>Built and shipped using a custom Dockerfile.</p>
</body>
</html>
```

### 2. `Dockerfile`
```dockerfile
FROM nginx:alpine

# Copy custom HTML file into Nginx default web root
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
```

### 3. Build, Run & Verify
```bash
docker build -t my-website:v1 .
docker run -d --name custom-web -p 8080:80 my-website:v1
```
* Verified in browser at `http://localhost:8080`.

---

## 🚫 Task 5: `.dockerignore`

### 1. Create `.dockerignore`
```text
node_modules
.git
.gitignore
*.md
.env
Dockerfile
```

### 2. Why `.dockerignore` Matters & Verification
* **Purpose:** Prevents large, sensitive, or unnecessary files (`node_modules`, `.env` secrets, `.git` history) from being sent to the Docker daemon during `docker build`.
* **Verify:**
  ```bash
  docker build -t ignore-test:v1 .
  docker run --rm ignore-test:v1 ls -la
  ```
  *(Confirmed that `.md`, `.env`, and `.git` files were excluded from the image).*

---

## 🚀 Task 6: Build Optimization & Layer Caching

### Optimized `Dockerfile` Layer Order
```dockerfile
FROM node:20-alpine

WORKDIR /app

# 1. Copy dependency manifests first (changes rarely -> cached!)
COPY package*.json ./

# 2. Install dependencies (cached unless package.json changes)
RUN npm install

# 3. Copy source code last (changes frequently)
COPY . .

EXPOSE 3000
CMD ["npm", "start"]
```

### Why Does Layer Order Matter for Build Speed?
* Docker builds images layer by layer and caches each step.
* **Cache Invalidation Rule:** Once a layer changes (for example, modifying a source code file in `COPY . .`), Docker invalidates the cache for that layer **and every subsequent layer below it**.
* By placing rarely changing instructions (`FROM`, `COPY package.json`, `RUN npm install`) at the **top** and frequently changing application code (`COPY . .`) at the **bottom**, Docker reuses the cached dependency layer—cutting rebuild times from minutes down to seconds.

---

## 🎯 DevOps Fresher Interview Questions & Answers (Day 31)

### Q1. What is the difference between `RUN`, `CMD`, and `ENTRYPOINT`?
* **Answer:**
  * **`RUN`** executes commands during the **image build process** (e.g., installing packages) and creates a new image layer.
  * **`CMD`** specifies the default command or arguments executed when a **container starts**, and it can be easily overridden via `docker run`.
  * **`ENTRYPOINT`** defines the main executable that always runs when the **container starts**; any CLI arguments passed to `docker run` are appended to it.

### Q2. What is the difference between `COPY` and `ADD` in a Dockerfile?
* **Answer:** `COPY` only copies local files and directories from the host build context into the container image. `ADD` does everything `COPY` does, plus it can automatically extract local `.tar` archives and fetch files from remote URLs. As a security and clarity best practice, `COPY` is always preferred unless tar auto-extraction is specifically needed.

### Q3. Does `EXPOSE 80` in a Dockerfile automatically publish the port to the host machine?
* **Answer:** No. `EXPOSE` acts only as documentation between the image creator and the person running the container. To actually make the port accessible from the host machine, you must map it at runtime using the `-p` flag (e.g., `docker run -p 8080:80`).

### Q4. How do you optimize a Dockerfile for faster builds and smaller image sizes?
* **Answer:**
  1. Use lightweight base images like `alpine` or `slim`.
  2. Order instructions from least frequently changed to most frequently changed to maximize layer caching.
  3. Combine related `RUN` commands using `&&` and clean up package caches in the same layer.
  4. Use a `.dockerignore` file to exclude unnecessary files and secrets.
  5. Use **Multi-stage builds** to copy only the final compiled build artifacts into a minimal runtime image.

### Q5. What does the `.` (dot) represent in `docker build -t my-app:v1 .`?
* **Answer:** The `.` specifies the **build context**—the directory path on the host machine whose files are sent to the Docker Daemon so instructions like `COPY` and `ADD` can access them.

---

## 📸 Screenshots
> *(Add your screenshot links below before pushing to GitHub)*

* **Custom Ubuntu Image Build & Run:** `![Custom Ubuntu Build](./screenshots/my-ubuntu-build.png)`
* **Nginx Custom Website in Browser:** `![Custom Website](./screenshots/my-website-browser.png)`
