#!/bin/bash
# Task 1: Proof that container data is temporary (ephemeral) without volumes

# 1. Start PostgreSQL WITHOUT a volume (-v)
# Note: POSTGRES_PASSWORD is mandatory; POSTGRES_DB auto-creates 'devops_db'
docker run -d --name postgres-test -p 5432:5432 \
  -e POSTGRES_USER=praveen \
  -e POSTGRES_PASSWORD=randombutprivate \
  -e POSTGRES_DB=devops_db \
  postgres:15-alpine

sleep 3

# 2. Create a table and insert a row inside the running container
docker exec -it postgres-test psql -U praveen -d devops_db -c \
  "CREATE TABLE projects (id SERIAL PRIMARY KEY, name VARCHAR(100)); INSERT INTO projects (name) VALUES ('This is my first table'); SELECT * FROM projects;"

# 3. Stop and remove the container
docker rm -f postgres-test

# 4. Launch a brand new container (still no volume) -> Table will NOT exist!
docker run -d --name postgres-new \
  -e POSTGRES_USER=praveen \
  -e POSTGRES_PASSWORD=randombutprivate \
  -e POSTGRES_DB=devops_db \
  postgres:15-alpine

sleep 3
docker exec -it postgres-new psql -U praveen -d devops_db -c "SELECT * FROM projects;"
