# Payment (versión simplificada)

Microservicio Payment del proyecto de AAS, reducido a un FastAPI con su PostgreSQL para desplegarlo en AWS con Terraform.

## Arrancar en local

```bash
docker compose up -d --build
```

Swagger en http://localhost:8000/docs

## Endpoints

| Método | Ruta | Qué hace |
|---|---|---|
| GET | /payment/health | Estado del servicio y de la BD (lo usa el ALB) |
| GET | /payment | Lista todos los saldos |
| GET | /payment/{client_id} | Saldo de un cliente |
| POST | /payment/{client_id}/deposit | Ingresa dinero (crea la cuenta si no existe) |
| POST | /payment/{client_id}/charge | Cobra dinero si hay saldo suficiente |

Body de deposit y charge

```json
{ "amount": 50.00 }
```
