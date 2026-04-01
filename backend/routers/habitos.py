from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db
from models import Habito, RegistroHabito
from datetime import date, timedelta
from pydantic import BaseModel

router = APIRouter(prefix="/habitos", tags=["habitos"])

class HabitoCreate(BaseModel):
    usuario_id: int
    nombre: str
    frecuencia: str = "diaria"

@router.post("/")
def crear_habito(habito: HabitoCreate, db: Session = Depends(get_db)):
    nuevo = Habito(**habito.dict())
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    return nuevo

@router.get("/{usuario_id}")
def obtener_habitos(usuario_id: int, db: Session = Depends(get_db)):
    habitos = db.query(Habito).filter(Habito.usuario_id == usuario_id).all()
    hoy = date.today()
    resultado = []
    for h in habitos:
        completado_hoy = h.ultimo_registro == hoy
        resultado.append({
            "id": h.id,
            "nombre": h.nombre,
            "racha_actual": h.racha_actual,
            "racha_maxima": h.racha_maxima,
            "completado_hoy": completado_hoy,
            "ultimo_registro": h.ultimo_registro
        })
    return resultado

@router.post("/{habito_id}/completar")
def completar_habito(habito_id: int, db: Session = Depends(get_db)):
    habito = db.query(Habito).filter(Habito.id == habito_id).first()
    if not habito:
        raise HTTPException(status_code=404, detail="Hábito no encontrado")

    hoy = date.today()
    if habito.ultimo_registro == hoy:
        return {"mensaje": "Ya completaste este hábito hoy", "racha": habito.racha_actual}

    ayer = hoy - timedelta(days=1)
    if habito.ultimo_registro == ayer:
        habito.racha_actual += 1
    else:
        habito.racha_actual = 1  # racha rota, reinicia

    if habito.racha_actual > habito.racha_maxima:
        habito.racha_maxima = habito.racha_actual

    habito.ultimo_registro = hoy
    registro = RegistroHabito(habito_id=habito_id, fecha=hoy, completado=True)
    db.add(registro)
    db.commit()

    return {"racha_actual": habito.racha_actual, "racha_maxima": habito.racha_maxima}