#!/bin/bash
# Task 4: Testing Default 'bridge' Network (IP Ping Works, Name Ping Fails)

# 1. List and inspect default Docker networks
docker network ls
docker inspect bridge

# 2. Start 2 containers on default bridge ('sleep 1d' keeps alpine alive)
docker run -d --name c1 alpine sleep 1d
docker run -d --name c2 alpine sleep 1d

# 3. Get internal IP address of c2 (usually 172.17.0.3)
C2_IP=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' c2)
echo "Container c2 IP: $C2_IP"

# 4. Ping by container name -> FAILS (No DNS on default bridge)
docker exec c1 ping -c 2 c2

# 5. Ping by IP address -> SUCCEEDS
docker exec c1 ping -c 2 "$C2_IP"
