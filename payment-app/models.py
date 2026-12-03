"""Modelo de datos de Payment: el saldo de cada cliente."""
from sqlalchemy import Column, Integer, Numeric

from database import Base


class ClientBalance(Base):
    __tablename__ = "client_balances"

    id = Column(Integer, primary_key=True, index=True)
    client_id = Column(Integer, unique=True, nullable=False, index=True)
    # Numeric para guardar dinero sin errores de redondeo
    money = Column(Numeric(12, 2), nullable=False, default=0)
