"""Microservicio Payment simplificado (sin chassis, RabbitMQ, Consul ni JWT)."""
from contextlib import asynccontextmanager

from fastapi import FastAPI

import models  # noqa: F401  (registra los modelos en Base)
from database import Base, engine
from routes import router


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Crea las tablas al arrancar si no existen
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(title="Payment", version="1.0.0", lifespan=lifespan)
app.include_router(router)
