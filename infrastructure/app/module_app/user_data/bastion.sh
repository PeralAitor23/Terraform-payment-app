#!/bin/bash -ex
# Plantilla de Terraform (templatefile). El bastion solo sirve para entrar por SSH a la EC2 privada.
exec > >(tee /var/log/user-data.log | logger -t user-data) 2>&1

hostnamectl set-hostname ${hostname}
