#!/bin/bash
# Task 5: Custom Bridge Network with Automatic DNS Name Resolution

# 1. Create a custom user-defined bridge network
docker network create my-app-net

# 2. Run two containers attached to 'my-app-net'
docker run -d --name app-backend --network my-app-net alpine sleep 1d
docker run -d --name app-db --network my-app-net alpine sleep 1d

# 3. Ping by container name -> SUCCEEDS via embedded DNS (127.0.0.11)
docker exec app-backend ping -c 2 app-db
docker exec app-db ping -c 2 app-backend
