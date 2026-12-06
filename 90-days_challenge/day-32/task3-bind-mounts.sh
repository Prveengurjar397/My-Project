#!/bin/bash
# Task 3: Live Host-to-Container File Sync using Bind Mounts

# 1. Create a folder and index.html on the host machine
mkdir -p ~/bind-demo && cd ~/bind-demo
echo "<h1>Version 1: Running from Host Bind Mount!</h1>" > index.html

# 2. Bind mount host folder (~/bind-demo) directly to Nginx web root
docker run -d --name nginx-bind -p 8085:80 -v ~/bind-demo:/usr/share/nginx/html nginx:alpine

# 3. Verify Version 1
curl http://localhost:8085

# 4. Edit file on host WITHOUT restarting or rebuilding container
echo "<h1>Version 2: Updated Live Without Rebuilding Image!</h1>" > index.html

# 5. Verify Version 2 immediately appears
curl http://localhost:8085
