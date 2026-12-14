# DevOps Stack

Clean Docker setup for Postgres, RabbitMQ, Vault, and Kubernetes (K3s).

## Quick Start

```bash
./start.sh
./stop.sh
./stop.sh -v
```

Run a single stack:

```bash
docker compose -f postgres/docker-compose.yml up -d
docker compose -f rabbitmq/docker-compose.yml up -d
docker compose -f kubernetes/docker-compose.yml up -d
docker compose -f vault/docker-compose.yml up -d && ./vault/init-unseal.sh
```

---

## Docker

```bash
docker ps
docker ps -a
docker logs -f <container>
docker exec -it <container> sh
docker stats
docker system prune -f
docker volume ls
```

---

## Kubernetes (K3s)

```bash
export KUBECONFIG=$(pwd)/kubernetes/kubeconfig.yaml

kubectl get nodes
kubectl get all -A
kubectl get pods -n <namespace>

kubectl apply -f <file.yaml>
kubectl delete -f <file.yaml>

kubectl describe pod <pod>
kubectl logs -f <pod>
kubectl exec -it <pod> -- sh
kubectl port-forward svc/<service> 8081:80
kubectl create namespace <namespace>
```

---

## PostgreSQL

Connection: `localhost:5432` | User: `postgres` | Password: `postgres` | DB: `postgres`

```bash
docker exec -it postgres psql -U postgres
docker exec -it postgres psql -U postgres -d <db> -c "SELECT 1;"
docker exec -i postgres pg_dump -U postgres <db> > backup.sql
docker exec -i postgres psql -U postgres <db> < backup.sql
```

Inside `psql`:

```sql
\l
\c <db>
\dt
\d <table>
\q
```

---

## RabbitMQ

UI: `http://localhost:15672` | AMQP: `localhost:5672` | User: `admin` | Password: `admin`

```bash
docker exec -it rabbitmq rabbitmqctl status
docker exec -it rabbitmq rabbitmqctl list_queues
docker exec -it rabbitmq rabbitmqctl list_exchanges
docker exec -it rabbitmq rabbitmqctl list_bindings
docker exec -it rabbitmq rabbitmqctl list_connections
docker exec -it rabbitmq rabbitmqctl purge_queue <queue>
```

---

## Vault (Key Vault)

UI: `http://localhost:8200` | Auth: `Token` (`ROOT_TOKEN` in `vault/.keys.env`)

`./start.sh` initializes (first run), unseals, and persists data in the `vault_data` volume. If you reset volumes with `./stop.sh -v`, delete `vault/.keys.env` before starting again.

> **Seal / Unseal:** Vault stores data encrypted on disk and starts **sealed** (locked) on every restart because the decryption key is not kept in memory. Unsealing loads the key into memory so secrets can be accessed (`vault/init-unseal.sh` automates this using `vault/.keys.env`).

```bash
source vault/.keys.env

docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" vault vault status
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" vault vault kv list secret/
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" vault vault kv put secret/db user=postgres password=postgres
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" vault vault kv put secret/rabbitmq user=admin password=admin
docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="$ROOT_TOKEN" vault vault kv get secret/db
```
