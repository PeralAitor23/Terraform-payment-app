# Terraform Payment App

Despliegue en AWS, con Terraform, del microservicio **Payment** (FastAPI + PostgreSQL) en una arquitectura con VPC, subredes públicas y privadas, NAT Gateway, Application Load Balancer, bastion, EC2 privada y RDS.

```
Internet ──► Internet Gateway ──► ALB (subredes públicas) ──► EC2 Payment (subred privada 1) ──► RDS PostgreSQL (subredes privadas)
                                                                    │
                                                                    └──► NAT Gateway ──► Internet (git clone, docker pull)

PC ──SSH──► Bastion (subred pública 1) ──SSH──► EC2 Payment
```

## Estructura

```
infrastructure/
├── global/                  Red. Se despliega primero
│   ├── main.tf              Provider aws y backend local
│   ├── variables.tf         region y name
│   ├── network.tf           VPC, 4 subredes, IGW, IP elástica, NAT, tablas de rutas
│   ├── security_groups.tf   SGs del ALB, bastion, app y RDS
│   └── outputs.tf           IDs que lee el proyecto app
└── app/                     Aplicación. Se despliega después
    ├── main.tf              Providers, terraform_remote_state, data aws_ami y module "payment"
    ├── variables.tf         region, name, key_name y repo_url
    ├── terraform.tfvars     URL del repositorio que clona la EC2
    ├── outputs.tf           URL de Swagger, IPs y endpoint del RDS
    └── module_app/
        ├── variables.tf     Entradas del módulo
        ├── ec2.tf           Bastion (subred pública) y Payment (subred privada)
        ├── user_data.sh     Arranque de Payment (Docker, git clone, docker run)
        ├── alb.tf           ALB, target group, attachment y listener 80
        ├── rds.tf           DB subnet group, contraseña aleatoria y RDS PostgreSQL 16
        └── outputs.tf       Salidas del módulo
payment-app/
├── main.py                  API FastAPI (tabla balances y 5 endpoints)
├── requirements.txt
└── Dockerfile
```

## Requisitos

- Terraform 1.5 o superior. En Windows se instala con `winget install HashiCorp.Terraform`.
- Una cuenta de AWS. Está pensado para **AWS Academy Learner Lab** (región `us-east-1` y par de claves `vockey`).
- Este repositorio **público** en GitHub, porque la EC2 lo clona al arrancar.
- Un cliente SSH (en Windows 11 viene incluido) y una red que permita el puerto 22 de salida. Algunas wifis de universidad lo bloquean, y se puede comprobar con `Test-NetConnection <IP> -Port 22` en PowerShell.

## 1. Preparar

1. En el Learner Lab pulsa **Start Lab** y espera a que se ponga en verde.
2. Copia las credenciales de **AWS Details → AWS CLI → Show** en `%USERPROFILE%\.aws\credentials`, o en otro archivo y apunta Terraform a él.
   ```
   setx AWS_SHARED_CREDENTIALS_FILE "C:\ruta\a\credentials.txt"
   ```
   `setx` solo afecta a las ventanas de cmd que se abran después. Las credenciales caducan con cada sesión del lab y hay que volver a copiarlas.
3. Descarga la clave en **AWS Details → Download PEM** (`labsuser.pem`) y quítale permisos.
   ```
   icacls "C:\ruta\a\labsuser.pem" /inheritance:r /grant:r "%USERNAME%:R"
   ```
4. Pon la URL de tu repositorio en `infrastructure/app/terraform.tfvars` y haz push antes de desplegar.
   ```hcl
   repo_url = "https://github.com/<usuario>/<repo>.git"
   ```

## 2. Desplegar la red

```
cd infrastructure\global
terraform init
terraform validate
terraform plan -out mi_plan
terraform apply mi_plan
```

Crea 18 recursos y tarda unos 3 minutos (el NAT Gateway es lo más lento).

## 3. Desplegar la aplicación

```
cd ..\app
terraform init
terraform validate
terraform plan -out mi_plan
terraform apply mi_plan
```

Crea 9 recursos y tarda unos 7 minutos (el RDS tarda unos 5). Al terminar muestra los outputs.

```
app_url            = "http://macc-payment-alb-XXXX.us-east-1.elb.amazonaws.com/docs"
bastion_public_ip  = "X.X.X.X"
payment_private_ip = "10.0.3.X"
rds_endpoint       = "macc-payment-db.XXXX.us-east-1.rds.amazonaws.com"
```

Se pueden volver a ver con `terraform output`.

## 4. Probar la API

Espera unos 5 minutos a que la EC2 instale Docker y arranque el contenedor, y a que el ALB marque el destino como *healthy*. Hasta entonces el ALB puede devolver 502 o 503.

Abre `app_url` en el navegador (Swagger) y prueba en este orden.

| Paso | Petición | Body | Resultado esperado |
| --- | --- | --- | --- |
| 1 | `GET /payment/health` | | `{"status": "UP"}` |
| 2 | `POST /payment/1/deposit` | `{"amount": 100}` | `{"client_id": 1, "money": 100}` |
| 3 | `POST /payment/1/charge` | `{"amount": 30}` | `{"client_id": 1, "money": 70}` |
| 4 | `GET /payment/1` | | `{"client_id": 1, "money": 70}` |
| 5 | `POST /payment/1/charge` | `{"amount": 500}` | `409 Saldo insuficiente` |
| 6 | `GET /payment` | | Lista de todos los saldos |

También con curl.

```bash
ALB=http://macc-payment-alb-XXXX.us-east-1.elb.amazonaws.com
curl $ALB/payment/health
curl -X POST $ALB/payment/1/deposit -H "Content-Type: application/json" -d '{"amount": 100}'
curl $ALB/payment
```

## 5. Comprobar la red privada y el RDS (opcional)

Copia la clave al bastion y entra.

```
scp -i labsuser.pem labsuser.pem ec2-user@<bastion_public_ip>:~/key.pem
ssh -i labsuser.pem ec2-user@<bastion_public_ip>
```

Desde el bastion, salta a la EC2 privada.

```
chmod 400 key.pem
ssh -i key.pem ec2-user@<payment_private_ip>
```

Dentro de la EC2 de Payment ejecuta esto.

```bash
sudo docker ps                                     # contenedor payment en marcha
curl localhost:8000/payment/health                 # la API responde
curl -s ifconfig.me                                # devuelve la IP del NAT (output nat_public_ip de global)
sudo cat /var/log/user-data.log                    # log del arranque
sudo docker exec payment env | grep DATABASE_URL   # cadena de conexión al RDS
sudo dnf install -y postgresql16
psql "<DATABASE_URL>" -c "SELECT * FROM balances;" # datos guardados en el RDS
```

## 6. Destruir

Primero la aplicación y después la red, porque la app usa la VPC.

```
cd infrastructure\app
terraform destroy
cd ..\global
terraform destroy
```

El NAT Gateway, el ALB y el RDS gastan saldo aunque no se usen, así que conviene destruirlos al terminar.

## Problemas frecuentes

| Error | Causa | Solución |
| --- | --- | --- |
| `No valid credential sources found` | Terraform no encuentra las credenciales | Revisa la ruta de `AWS_SHARED_CREDENTIALS_FILE`. En Windows comprueba que el archivo no se llame `credentials.txt.txt` |
| `explicit deny ... voc-cancel-cred` | La sesión del Learner Lab ha caducado | Arranca el lab y copia las credenciales nuevas |
| `Saved plan is stale` | El estado cambió después de generar el plan | Vuelve a ejecutar `terraform plan -out mi_plan` |
| SSH `i/o timeout` | La red bloquea el puerto 22 | Usa otra red (por ejemplo, el hotspot del móvil) |
| SSH `Permission denied (publickey)` | El `.pem` no es el de la sesión actual | Descarga la clave otra vez desde **AWS Details** |
| El ALB devuelve 502 o 503 | La EC2 todavía está arrancando | Espera unos minutos y revisa `/var/log/user-data.log` en la EC2 |

## Notas

- El estado se guarda con el **backend local** en `terraform.tfstate` dentro de cada carpeta. `app` lee el de `global` con `terraform_remote_state`, así que no hay que mover ni borrar ese archivo mientras la infraestructura exista.
- El `tfstate` contiene la contraseña del RDS en claro, y por eso el `.gitignore` excluye los `*.tfstate` y los `*.pem`.
- Para probar la API en local hace falta un PostgreSQL y la variable `DATABASE_URL`.
  ```bash
  docker run -d --name pg -e POSTGRES_USER=payment -e POSTGRES_PASSWORD=payment -e POSTGRES_DB=payments -p 5432:5432 postgres:16
  cd payment-app
  docker build -t payment .
  docker run --rm -p 8000:8000 -e DATABASE_URL=postgresql://payment:payment@host.docker.internal:5432/payments payment
  ```
