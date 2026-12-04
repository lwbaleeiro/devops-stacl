#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

docker compose -f postgres/docker-compose.yml up -d
docker compose -f rabbitmq/docker-compose.yml up -d
docker compose -f kubernetes/docker-compose.yml up -d
