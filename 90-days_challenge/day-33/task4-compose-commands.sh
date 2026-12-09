#!/bin/bash
# Task 4: Practicing All Core Docker Compose Lifecycle Commands

# 1. Start all services in detached (background) mode
docker-compose up -d

# 2. View running services in this Compose project
docker-compose ps

# 3. View logs of ALL services
docker-compose logs

# 4. View logs of a SPECIFIC service (e.g., db or wordpress)
docker-compose logs db
docker-compose logs wordpress

# 5. Stop services WITHOUT removing containers or networks
docker-compose stop
docker-compose ps

# 6. Start stopped services again
docker-compose start

# 7. Stop and remove containers + networks (preserves named volumes)
docker-compose down

# 8. Rebuild custom images if Dockerfile/code changes
docker-compose up -d --build
