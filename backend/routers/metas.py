from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db
from models import Meta, TareaAhorro
from datetime import date, timedelta
from pydantic import BaseModel

router = APIRouter(prefix="/metas", tags=["metas"])

class MetaCreate(BaseModel):
    usuario_id: int
    nombre: str
    monto_total: float
    fecha_limite: date

@router.post("/")
def crear_meta(meta: MetaCreate, db: Session = Depends(get_db)):
    nueva_meta = Meta(**meta.dict())
    db.add(nueva_meta)
    db.commit()
    db.refresh(nueva_meta)

    # Generar tareas de ahorro automáticas semanales
    hoy = date.today()
    dias_restantes = (meta.fecha_limite - hoy).days
    semanas = max(1, dias_restantes // 7)
    monto_semanal = round(meta.monto_total / semanas, 2)

    for i in range(semanas):
        tarea = TareaAhorro(
            meta_id=nueva_meta.id,
            monto=monto_semanal,
            fecha_limite=hoy + timedelta(weeks=i + 1)
        )
        db.add(tarea)

    db.commit()
    return {"meta": nueva_meta.id, "tareas_generadas": semanas, "ahorro_semanal": monto_semanal}

@router.get("/{usuario_id}")
def obtener_metas(usuario_id: int, db: Session = Depends(get_db)):
    metas = db.query(Meta).filter(Meta.usuario_id == usuario_id).all()
    resultado = []
    for m in metas:
        progreso = round((m.monto_actual / m.monto_total) * 100, 1) if m.monto_total > 0 else 0
        resultado.append({
            "id": m.id,
            "nombre": m.nombre,
            "monto_total": m.monto_total,
            "monto_actual": m.monto_actual,
            "progreso": progreso,
            "fecha_limite": m.fecha_limite,
            "estado": m.estado,
            "tareas": [{"id": t.id, "monto": t.monto, "fecha_limite": t.fecha_limite, "completada": t.completada} for t in m.tareas]
        })
    return resultado

@router.patch("/{meta_id}/abonar")
def abonar_meta(meta_id: int, monto: float, db: Session = Depends(get_db)):
    meta = db.query(Meta).filter(Meta.id == meta_id).first()
    if not meta:
        raise HTTPException(status_code=404, detail="Meta no encontrada")
    meta.monto_actual += monto
    if meta.monto_actual >= meta.monto_total:
        meta.estado = "completada"
    db.commit()
    return {"monto_actual": meta.monto_actual, "estado": meta.estado}