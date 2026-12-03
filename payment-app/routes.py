"""Endpoints REST de Payment (solo rutas y esquemas, la lógica está en service.py)."""
from decimal import Decimal
from typing import List

from fastapi import APIRouter, Depends
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy.orm import Session

import service
from database import get_db


class AmountRequest(BaseModel):
    amount: Decimal = Field(..., gt=0, max_digits=12, decimal_places=2)


class BalanceResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    client_id: int
    money: Decimal


router = APIRouter(prefix="/payment", tags=["payment"])


# Health check que usa el Target Group del ALB. Va antes de /{client_id}
# para que "health" no se interprete como un ID.
@router.get("/health")
def health(db: Session = Depends(get_db)):
    if service.is_database_up(db):
        return {"status": "UP", "database": "UP"}
    return JSONResponse(status_code=503, content={"status": "DOWN", "database": "DOWN"})


@router.get("", response_model=List[BalanceResponse])
def get_all_balances(db: Session = Depends(get_db)):
    return service.get_all_balances(db)


@router.get("/{client_id}", response_model=BalanceResponse)
def get_client_balance(client_id: int, db: Session = Depends(get_db)):
    return service.get_client_balance(db, client_id)


@router.post("/{client_id}/deposit", response_model=BalanceResponse)
def deposit_money(client_id: int, data: AmountRequest, db: Session = Depends(get_db)):
    return service.deposit_money(db, client_id, data.amount)


@router.post("/{client_id}/charge", response_model=BalanceResponse)
def charge_money(client_id: int, data: AmountRequest, db: Session = Depends(get_db)):
    return service.charge_money(db, client_id, data.amount)
