#!/bin/bash
# Se ejecuta la primera vez que arranca la EC2 de Payment. Sale a Internet por el NAT.
set -e
exec > /var/log/user-data.log 2>&1

dnf install -y git docker
systemctl enable --now docker

git clone ${repo_url} /home/ec2-user/repo
cd /home/ec2-user/repo/payment-app

docker build -t payment .
docker run -d --name payment --restart always -p 8000:8000 \
  -e DATABASE_URL="${database_url}" payment

echo "Payment desplegado"
