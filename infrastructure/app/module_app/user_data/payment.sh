#!/bin/bash -ex
# Plantilla de Terraform (templatefile). Las variables de Terraform van entre llaves con dólar
# (hostname, repo_url). Por eso en bash se usa $VAR sin llaves.
exec > >(tee /var/log/user-data.log | logger -t user-data) 2>&1

hostnamectl set-hostname ${hostname}

# --------------------------------------------------
# Git y Docker (esta instancia es privada, sale a Internet por el NAT Gateway)
# --------------------------------------------------
dnf -y install git docker
systemctl enable --now docker
usermod -aG docker ec2-user

# --------------------------------------------------
# Docker Compose V2 y buildx (compose build necesita buildx >= 0.17)
# --------------------------------------------------
mkdir -p /usr/local/lib/docker/cli-plugins

curl -fSL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

BUILDX_VERSION=$(basename "$(curl -fsSLI -o /dev/null -w '%%{url_effective}' https://github.com/docker/buildx/releases/latest)")
curl -fsSL "https://github.com/docker/buildx/releases/download/$BUILDX_VERSION/buildx-$BUILDX_VERSION.linux-amd64" \
  -o /usr/local/lib/docker/cli-plugins/docker-buildx
chmod +x /usr/local/lib/docker/cli-plugins/docker-buildx

docker --version
docker compose version
docker buildx version

# --------------------------------------------------
# Clonar el repo de Payment y levantar los contenedores (payment + postgres)
# --------------------------------------------------
REPO_DIR=/home/ec2-user/repo

for i in 1 2 3 4 5; do
  git clone "${repo_url}" "$REPO_DIR" && break
  echo "git clone falló, reintento $i"
  sleep 10
done

chown -R ec2-user:ec2-user "$REPO_DIR"

# La app está en la carpeta payment-app del repo (si no, en la raíz)
if [ -f "$REPO_DIR/payment-app/docker-compose.yml" ]; then
  APP_DIR="$REPO_DIR/payment-app"
else
  APP_DIR="$REPO_DIR"
fi

cd "$APP_DIR"
docker compose up -d --build

docker ps
echo "Payment desplegado"
