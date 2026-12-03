"""Microservicio Payment (versión mínima). La BD es el RDS que indica DATABASE_URL."""
import os
from decimal import Decimal

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import Column, Integer, Numeric, create_engine, text
from sqlalchemy.orm import declarative_base, sessionmaker

engine = create_engine(os.environ["DATABASE_URL"], pool_pre_ping=True)
Session = sessionmaker(bind=engine)
Base = declarative_base()


class Balance(Base):
    __tablename__ = "balances"
    client_id = Column(Integer, primary_key=True)
    money = Column(Numeric(12, 2), nullable=False)


Base.metadata.create_all(engine)  # crea la tabla en el RDS si no existe


class Amount(BaseModel):
    amount: Decimal = Field(gt=0, decimal_places=2)


app = FastAPI(title="Payment")


def to_dict(balance: Balance) -> dict:
    return {"client_id": balance.client_id, "money": float(balance.money)}


@app.get("/payment/health")
def health():
    # El health check del ALB. Si el RDS no responde, da error y el ALB marca la EC2 como unhealthy
    with engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    return {"status": "UP"}


@app.get("/payment")
def list_balances():
    with Session() as db:
        return [to_dict(b) for b in db.query(Balance).order_by(Balance.client_id)]


@app.get("/payment/{client_id}")
def get_balance(client_id: int):
    with Session() as db:
        balance = db.get(Balance, client_id)
        if balance is None:
            raise HTTPException(404, "El cliente no tiene saldo")
        return to_dict(balance)


@app.post("/payment/{client_id}/deposit")
def deposit(client_id: int, data: Amount):
    with Session() as db:
        balance = db.get(Balance, client_id, with_for_update=True)
        if balance is None:
            balance = Balance(client_id=client_id, money=0)
            db.add(balance)
        balance.money += data.amount
        db.commit()
        return to_dict(balance)


@app.post("/payment/{client_id}/charge")
def charge(client_id: int, data: Amount):
    with Session() as db:
        balance = db.get(Balance, client_id, with_for_update=True)
        if balance is None:
            raise HTTPException(404, "El cliente no tiene saldo")
        if balance.money < data.amount:
            raise HTTPException(409, "Saldo insuficiente")
        balance.money -= data.amount
        db.commit()
        return to_dict(balance)
