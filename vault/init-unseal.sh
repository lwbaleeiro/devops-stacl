#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
KEYS_FILE="${SCRIPT_DIR}/.keys.env"

echo "Waiting for Vault to respond..."
STATUS=""
for _ in $(seq 1 30); do
  STATUS="$(docker exec -e VAULT_ADDR=http://127.0.0.1:8200 key-vault vault status 2>&1 || true)"
  if echo "${STATUS}" | grep -q "Initialized"; then
    break
  fi
  sleep 1
done

if ! echo "${STATUS}" | grep -q "Initialized"; then
  echo "Vault did not become ready in time." >&2
  exit 1
fi

if echo "${STATUS}" | grep -qE "Initialized[[:space:]]+false"; then
  echo "Initializing Vault for the first time..."
  INIT_OUTPUT="$(docker exec -e VAULT_ADDR=http://127.0.0.1:8200 key-vault vault operator init -key-shares=1 -key-threshold=1)"
  UNSEAL_KEY="$(echo "${INIT_OUTPUT}" | awk '/Unseal Key 1:/ {print $4}')"
  ROOT_TOKEN="$(echo "${INIT_OUTPUT}" | awk '/Initial Root Token:/ {print $4}')"

  cat > "${KEYS_FILE}" <<EOF
UNSEAL_KEY=${UNSEAL_KEY}
ROOT_TOKEN=${ROOT_TOKEN}
EOF
  chmod 600 "${KEYS_FILE}" 2>/dev/null || true

  docker exec -e VAULT_ADDR=http://127.0.0.1:8200 key-vault vault operator unseal "${UNSEAL_KEY}" >/dev/null
  docker exec -e VAULT_ADDR=http://127.0.0.1:8200 -e VAULT_TOKEN="${ROOT_TOKEN}" key-vault \
    vault secrets enable -path=secret kv-v2 >/dev/null

  echo "Vault initialized, unsealed, and 'secret/' (kv-v2) enabled."
  echo "Root Token saved in vault/.keys.env: ${ROOT_TOKEN}"
elif echo "${STATUS}" | grep -qE "Sealed[[:space:]]+true"; then
  if [ ! -f "${KEYS_FILE}" ]; then
    echo "Vault is initialized and sealed, but ${KEYS_FILE} was not found." >&2
    echo "Run './stop.sh -v && ./start.sh' if you want to reset Vault." >&2
    exit 1
  fi
  # shellcheck disable=SC1090
  source "${KEYS_FILE}"
  docker exec -e VAULT_ADDR=http://127.0.0.1:8200 key-vault vault operator unseal "${UNSEAL_KEY}" >/dev/null
  echo "Vault unsealed."
else
  echo "Vault is already initialized and unsealed."
fi
