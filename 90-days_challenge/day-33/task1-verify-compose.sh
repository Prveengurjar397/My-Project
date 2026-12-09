#!/bin/bash
# Task 1: Verify Docker Compose Installation & Version

# 1. Check Docker Compose V2 plugin
docker compose version

# 2. Fallback check for standalone Compose V1 (used in environments like Killercoda)
docker-compose version
