"""Lógica de negocio de Payment."""
from decimal import Decimal
from typing import List

from fastapi import HTTPException, status
from sqlalchemy import text
from sqlalchemy.orm import Session

from models import ClientBalance


def is_database_up(db: Session) -> bool:
    try:
        db.execute(text("SELECT 1"))
        return True
    except Exception:
        return False


def get_all_balances(db: Session) -> List[ClientBalance]:
    return db.query(ClientBalance).order_by(ClientBalance.client_id).all()


def get_client_balance(db: Session, client_id: int) -> ClientBalance:
    balance = db.query(ClientBalance).filter(ClientBalance.client_id == client_id).first()
    if balance is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No existe saldo registrado para el cliente indicado.",
        )
    return balance


def deposit_money(db: Session, client_id: int, amount: Decimal) -> ClientBalance:
    """Ingresa dinero. Si el cliente no tiene cuenta, se crea en ese momento
    (en el proyecto de AAS se creaba con el evento client.created)."""
    balance = (
        db.query(ClientBalance)
        .filter(ClientBalance.client_id == client_id)
        .with_for_update()
        .first()
    )
    if balance is None:
        balance = ClientBalance(client_id=client_id, money=0)
        db.add(balance)

    balance.money = (balance.money or 0) + amount
    db.commit()
    db.refresh(balance)
    return balance


def charge_money(db: Session, client_id: int, amount: Decimal) -> ClientBalance:
    """Cobra dinero si hay saldo suficiente."""
    balance = (
        db.query(ClientBalance)
        .filter(ClientBalance.client_id == client_id)
        .with_for_update()
        .first()
    )
    if balance is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="El cliente no tiene cuenta de saldo.",
        )
    if balance.money < amount:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Saldo insuficiente.",
        )

    balance.money -= amount
    db.commit()
    db.refresh(balance)
    return balance
