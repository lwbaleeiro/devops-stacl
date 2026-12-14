#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

docker network inspect devops-net >/dev/null 2>&1 || docker network create devops-net

docker compose -f postgres/docker-compose.yml up -d
docker compose -f rabbitmq/docker-compose.yml up -d
docker compose -f kubernetes/docker-compose.yml up -d
docker compose -f vault/docker-compose.yml up -d
./vault/init-unseal.sh