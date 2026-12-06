#!/bin/bash
# Task 6: Production-Style Setup (Custom Network + Persistent Volume + DB + App)

# 1. Create custom network and named volume
docker network create prod-net
docker volume create prod-db-data

# 2. Run PostgreSQL on custom network with persistent volume
docker run -d --name prod-postgres \
  --network prod-net \
  -e POSTGRES_USER=admin \
  -e POSTGRES_PASSWORD=secretpass \
  -e POSTGRES_DB=appdb \
  -v prod-db-data:/var/lib/postgresql/data \
  postgres:15-alpine

# 3. Run App container on the same custom network
docker run -d --name prod-app \
  --network prod-net \
  alpine sleep 1d

# 4. Verify App container can reach Database by container name
docker exec prod-app ping -c 3 prod-postgres
