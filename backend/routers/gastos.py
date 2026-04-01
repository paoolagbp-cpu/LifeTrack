from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import extract
from database import get_db
from models import Gasto, Usuario
from datetime import date
from pydantic import BaseModel

router = APIRouter(prefix="/gastos", tags=["gastos"])

class GastoCreate(BaseModel):
    usuario_id: int
    descripcion: str
    monto: float
    categoria: str = "general"
    es_grande: bool = False
    fecha: date = None

@router.post("/")
def crear_gasto(gasto: GastoCreate, db: Session = Depends(get_db)):
    datos = gasto.dict()
    if not datos["fecha"]:
        datos["fecha"] = date.today()

    nuevo_gasto = Gasto(**datos)
    db.add(nuevo_gasto)
    db.commit()

    usuario = db.query(Usuario).filter(Usuario.id == gasto.usuario_id).first()
    mes_actual = date.today().month
    anio_actual = date.today().year

    total_gastos_grandes = db.query(Gasto).filter(
        Gasto.usuario_id == gasto.usuario_id,
        Gasto.es_grande == True,
        extract('month', Gasto.fecha) == mes_actual,
        extract('year', Gasto.fecha) == anio_actual
    ).all()

    total = sum(g.monto for g in total_gastos_grandes)
    presupuesto = usuario.presupuesto_mensual if usuario else 0

    # Ajustar presupuesto según frecuencia de ingreso
    if usuario and usuario.frecuencia_ingreso == "semanal":
        presupuesto = usuario.presupuesto_mensual * 4
    elif usuario and usuario.frecuencia_ingreso == "quincenal":
        presupuesto = usuario.presupuesto_mensual * 2

    alerta = total > presupuesto if usuario else False

    return {
        "gasto_id": nuevo_gasto.id,
        "alerta_presupuesto": alerta,
        "total_gastos_grandes": total,
        "presupuesto_mensual": presupuesto
    }

@router.get("/{usuario_id}")
def obtener_gastos(usuario_id: int, db: Session = Depends(get_db)):
    mes_actual = date.today().month
    anio_actual = date.today().year

    gastos = db.query(Gasto).filter(
        Gasto.usuario_id == usuario_id,
        extract('month', Gasto.fecha) == mes_actual,
        extract('year', Gasto.fecha) == anio_actual
    ).all()

    usuario = db.query(Usuario).filter(Usuario.id == usuario_id).first()
    total_grandes = sum(g.monto for g in gastos if g.es_grande)

    presupuesto = usuario.presupuesto_mensual if usuario else 0
    if usuario and usuario.frecuencia_ingreso == "semanal":
        presupuesto = usuario.presupuesto_mensual * 4
    elif usuario and usuario.frecuencia_ingreso == "quincenal":
        presupuesto = usuario.presupuesto_mensual * 2

    alerta = total_grandes > presupuesto if usuario else False

    return {
        "gastos": [{"id": g.id, "descripcion": g.descripcion, "monto": g.monto,
                    "categoria": g.categoria, "fecha": g.fecha, "es_grande": g.es_grande} for g in gastos],
        "total_grandes": total_grandes,
        "presupuesto_mensual": presupuesto,
        "alerta": alerta
    }