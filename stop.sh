#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

docker compose -f kubernetes/docker-compose.yml down "$@"
docker compose -f rabbitmq/docker-compose.yml down "$@"
docker compose -f postgres/docker-compose.yml down "$@"
docker compose -f vault/docker-compose.yml down "$@"