# DevOps Stack

Clean Docker setup for Postgres, RabbitMQ, and Kubernetes (K3s).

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
