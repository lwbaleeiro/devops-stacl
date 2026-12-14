# DevOps Stack

Clean Docker setup for Postgres, RabbitMQ, Vault, and Kubernetes (K3s).

## Quick Start

```bash
# Start all services and initialize/unseal Vault
./start.sh
# Stop and remove containers (keep volumes)
./stop.sh
# Stop containers and remove all volumes
./stop.sh -v
```

Run a single stack:

```bash
# Start only PostgreSQL
docker compose -f postgres/docker-compose.yml up -d
# Start only RabbitMQ
docker compose -f rabbitmq/docker-compose.yml up -d
# Start only Kubernetes (K3s)
docker compose -f kubernetes/docker-compose.yml up -d
# Start and unseal only Vault
docker compose -f vault/docker-compose.yml up -d && ./vault/init-unseal.sh
```

---

## Docker

```bash
# List running containers
docker ps
# List all containers (including stopped)
docker ps -a
# Follow container logs
docker logs -f <container>
# Open an interactive shell inside a container
docker exec -it <container> sh
# Show live CPU and memory usage
docker stats
# Remove unused containers, networks, and images
docker system prune -f
# List Docker volumes
docker volume ls
```

---

## Kubernetes (K3s)

```bash
# Point kubectl to the local K3s cluster
export KUBECONFIG=$(pwd)/kubernetes/kubeconfig.yaml

# List cluster nodes
kubectl get nodes
# List all resources across all namespaces
kubectl get all -A
# List pods in a specific namespace
kubectl get pods -n <namespace>

# Apply a manifest file
kubectl apply -f <file.yaml>
# Delete resources from a manifest file
kubectl delete -f <file.yaml>

# Show detailed pod info and events
kubectl describe pod <pod>
# Follow pod logs
kubectl logs -f <pod>
# Open a shell inside a pod
kubectl exec -it <pod> -- sh
# Forward a local port to a Kubernetes service
kubectl port-forward svc/<service> 8081:80
# Create a new namespace
kubectl create namespace <namespace>
```

---

## PostgreSQL

Connection: `localhost:5432` | User: `postgres` | Password: `postgres` | DB: `postgres`

```bash
# Open an interactive psql session
docker exec -it postgres psql -U postgres
# Run a single SQL query
docker exec -it postgres psql -U postgres -d <db> -c "SELECT 1;"
# Export a database backup to a SQL file
docker exec -i postgres pg_dump -U postgres <db> > backup.sql
# Restore a database from a SQL backup file
docker exec -i postgres psql -U postgres <db> < backup.sql
```

Inside `psql`:

```sql
-- List all databases
\l
-- Switch to a database
\c <db>
-- List tables in the current database
\dt
-- Describe a table schema
\d <table>
-- Quit psql
\q
```

---

## RabbitMQ

UI: `http://localhost:15672` | AMQP: `localhost:5672` | User: `admin` | Password: `admin`

```bash
# Show RabbitMQ node status
docker exec -it rabbitmq rabbitmqctl status
# List all queues and message counts
docker exec -it rabbitmq rabbitmqctl list_queues
# List all exchanges
docker exec -it rabbitmq rabbitmqctl list_exchanges
# List all queue bindings
docker exec -it rabbitmq rabbitmqctl list_bindings
# List active client connections
docker exec -it rabbitmq rabbitmqctl list_connections
# Delete all messages from a queue
docker exec -it rabbitmq rabbitmqctl purge_queue <queue>
```

---

## Vault (Key Vault)

Container: `key-vault` | UI: `http://localhost:8200` | Auth: `Token` (`ROOT_TOKEN` in `vault/.keys.env`)

`./start.sh` initializes (first run), unseals, and persists data in the `vault_data` volume. If you reset volumes with `./stop.sh -v`, delete `vault/.keys.env` before starting again.

> **Seal / Unseal:** Vault stores data encrypted on disk and starts **sealed** (locked) on every restart because the decryption key is not kept in memory. Unsealing loads the key into memory so secrets can be accessed (`vault/init-unseal.sh` automates this using `vault/.keys.env`).

```bash
# Load UNSEAL_KEY and ROOT_TOKEN into the shell
source vault/.keys.env

# Check Vault seal and initialization status
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" key-vault vault status
# List secret paths under secret/
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" key-vault vault kv list secret/
# Store PostgreSQL credentials in Vault
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" key-vault vault kv put secret/db user=postgres password=postgres
# Store RabbitMQ credentials in Vault
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" key-vault vault kv put secret/rabbitmq user=admin password=admin
# Read stored PostgreSQL credentials from Vault
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" key-vault vault kv get secret/db
```
