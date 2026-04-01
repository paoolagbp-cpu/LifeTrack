from sqlalchemy import Column, Integer, String, Float, Boolean, Date, ForeignKey
from sqlalchemy.orm import relationship
from database import Base
from datetime import date

class Usuario(Base):
    __tablename__ = "usuarios"
    id = Column(Integer, primary_key=True, index=True)
    nombre = Column(String, nullable=False, unique=True)
    contrasena = Column(String, nullable=False)
    presupuesto_mensual = Column(Float, default=0.0)
    frecuencia_ingreso = Column(String, default="mensual")
    creado_en = Column(Date, default=date.today)
    metas = relationship("Meta", back_populates="usuario")
    gastos = relationship("Gasto", back_populates="usuario")
    habitos = relationship("Habito", back_populates="usuario")

class Meta(Base):
    __tablename__ = "metas"
    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"))
    nombre = Column(String, nullable=False)
    monto_total = Column(Float, nullable=False)
    monto_actual = Column(Float, default=0.0)
    fecha_limite = Column(Date, nullable=False)
    estado = Column(String, default="activa")
    usuario = relationship("Usuario", back_populates="metas")
    tareas = relationship("TareaAhorro", back_populates="meta")

class TareaAhorro(Base):
    __tablename__ = "tareas_ahorro"
    id = Column(Integer, primary_key=True, index=True)
    meta_id = Column(Integer, ForeignKey("metas.id"))
    monto = Column(Float, nullable=False)
    fecha_limite = Column(Date, nullable=False)
    completada = Column(Boolean, default=False)
    meta = relationship("Meta", back_populates="tareas")

class Gasto(Base):
    __tablename__ = "gastos"
    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"))
    descripcion = Column(String, nullable=False)
    monto = Column(Float, nullable=False)
    categoria = Column(String, default="general")
    fecha = Column(Date, default=date.today)
    es_grande = Column(Boolean, default=False)
    usuario = relationship("Usuario", back_populates="gastos")

class Habito(Base):
    __tablename__ = "habitos"
    id = Column(Integer, primary_key=True, index=True)
    usuario_id = Column(Integer, ForeignKey("usuarios.id"))
    nombre = Column(String, nullable=False)
    frecuencia = Column(String, default="diaria")
    racha_actual = Column(Integer, default=0)
    racha_maxima = Column(Integer, default=0)
    ultimo_registro = Column(Date, nullable=True)
    usuario = relationship("Usuario", back_populates="habitos")
    registros = relationship("RegistroHabito", back_populates="habito")

class RegistroHabito(Base):
    __tablename__ = "registros_habito"
    id = Column(Integer, primary_key=True, index=True)
    habito_id = Column(Integer, ForeignKey("habitos.id"))
    fecha = Column(Date, default=date.today)
    completado = Column(Boolean, default=True)
    habito = relationship("Habito", back_populates="registros")