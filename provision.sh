#!/bin/bash
set -e

echo "--- Iniciando provisionamento em $(hostname) ---"

# 1. Resolução de nomes local para todas as máquinas do laboratório
cat <<EOF > /etc/hosts
127.0.0.1       localhost
192.168.200.10  master.docker-lab.example   master
192.168.200.21  node01.docker-lab.example   node01
192.168.200.22  node02.docker-lab.example   node02
192.168.200.50  registry.docker-lab.example registry
EOF

# 2. Utilitários básicos, conforme a família da distribuição
if [ -f /etc/debian_version ]; then
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg
elif [ -f /etc/redhat-release ]; then
    dnf install -y ca-certificates curl
fi

echo "--- Provisionamento concluído! ---"
