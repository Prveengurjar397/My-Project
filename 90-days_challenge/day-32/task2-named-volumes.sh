#!/bin/bash
# Task 2: Persisting Database Data using Named Volumes

# 1. Create and inspect a Docker-managed Named Volume
docker volume create my-data
docker volume ls
docker volume inspect my-data

# 2. Attach 'my-data' volume to PostgreSQL data directory (/var/lib/postgresql/data)
docker run -d --name db-1 \
  -e POSTGRES_USER=root \
  -e POSTGRES_PASSWORD=test \
  -e POSTGRES_DB=first_db \
  -v my-data:/var/lib/postgresql/data \
  postgres:15-alpine

sleep 3

# 3. Create table and insert data
docker exec -it db-1 psql -U root -d first_db -c \
  "CREATE TABLE users (id SERIAL PRIMARY KEY, name VARCHAR(50)); INSERT INTO users (name) VALUES ('Praveen Gurjar'); SELECT * FROM users;"

# 4. Delete 'db-1' container completely
docker stop db-1 && docker rm db-1

# 5. Start a NEW container ('db-2') with the same 'my-data' volume -> Data survives!
docker run -d --name db-2 \
  -e POSTGRES_PASSWORD=test \
  -v my-data:/var/lib/postgresql/data \
  postgres:15-alpine

sleep 3
docker exec -it db-2 psql -U root -d first_db -c "SELECT * FROM users;"
