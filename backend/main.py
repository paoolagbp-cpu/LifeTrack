from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from database import engine, Base, SessionLocal
from routers import metas, gastos, habitos
import models
from models import Usuario
from pydantic import BaseModel

Base.metadata.create_all(bind=engine)

app = FastAPI(title="LifeTrack API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(metas.router)
app.include_router(gastos.router)
app.include_router(habitos.router)

class UsuarioCreate(BaseModel):
    nombre: str
    contrasena: str
    presupuesto_mensual: float
    frecuencia_ingreso: str = "mensual"

class LoginData(BaseModel):
    nombre: str
    contrasena: str

@app.post("/usuarios/")
def crear_usuario(datos: UsuarioCreate):
    db = SessionLocal()
    existe = db.query(Usuario).filter(Usuario.nombre == datos.nombre).first()
    if existe:
        db.close()
        raise HTTPException(status_code=400, detail="Ya existe un usuario con ese nombre")
    usuario = Usuario(
        nombre=datos.nombre,
        contrasena=datos.contrasena,
        presupuesto_mensual=datos.presupuesto_mensual,
        frecuencia_ingreso=datos.frecuencia_ingreso
    )
    db.add(usuario)
    db.commit()
    db.refresh(usuario)
    db.close()
    return {"id": usuario.id, "nombre": usuario.nombre}

@app.post("/login/")
def login(datos: LoginData):
    db = SessionLocal()
    usuario = db.query(Usuario).filter(
        Usuario.nombre == datos.nombre,
        Usuario.contrasena == datos.contrasena
    ).first()
    db.close()
    if not usuario:
        raise HTTPException(status_code=401, detail="Nombre o contraseña incorrectos")
    return {"id": usuario.id, "nombre": usuario.nombre, "presupuesto_mensual": usuario.presupuesto_mensual}

@app.get("/dashboard/{usuario_id}")
def dashboard(usuario_id: int):
    from sqlalchemy import extract
    from datetime import date
    db = SessionLocal()
    mes = date.today().month
    anio = date.today().year
    metas_count = db.query(models.Meta).filter(models.Meta.usuario_id == usuario_id, models.Meta.estado == "activa").count()
    gastos_grandes = db.query(models.Gasto).filter(
        models.Gasto.usuario_id == usuario_id,
        models.Gasto.es_grande == True,
        extract('month', models.Gasto.fecha) == mes,
        extract('year', models.Gasto.fecha) == anio
    ).all()
    habitos_list = db.query(models.Habito).filter(models.Habito.usuario_id == usuario_id).all()
    usuario = db.query(Usuario).filter(Usuario.id == usuario_id).first()
    total_grandes = sum(g.monto for g in gastos_grandes)

    presupuesto = usuario.presupuesto_mensual if usuario else 0
    if usuario and usuario.frecuencia_ingreso == "semanal":
        presupuesto = usuario.presupuesto_mensual * 4
    elif usuario and usuario.frecuencia_ingreso == "quincenal":
        presupuesto = usuario.presupuesto_mensual * 2

    db.close()
    return {
        "nombre": usuario.nombre if usuario else "usuario",
        "metas_activas": metas_count,
        "total_gastos_grandes": total_grandes,
        "presupuesto_mensual": presupuesto,
        "alerta": total_grandes > presupuesto if usuario else False,
        "habitos": [{"nombre": h.nombre, "racha": h.racha_actual} for h in habitos_list]
    }