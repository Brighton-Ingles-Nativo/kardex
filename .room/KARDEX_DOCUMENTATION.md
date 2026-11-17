# Sistema Kardex - Arquitectura y Código (FastAPI + PostgreSQL + React)

De acuerdo a tus requerimientos, aquí tienes la estructura completa y el código para implementar el sistema Kardex con FastAPI, PostgreSQL, SQLAlchemy y React.

## 1. Estructura del Proyecto

```text
kardex-system/
âââ backend/
â   âââ api/
â   â   âââ __init__.py
â   â   âââ routes_productos.py
â   â   âââ routes_movimientos.py
â   âââ database/
â   â   âââ __init__.py
â   â   âââ connection.py
â   â   âââ schema.sql
â   âââ models/
â   â   âââ __init__.py
â   â   âââ domain_models.py
â   âââ schemas/
â   â   âââ __init__.py
â   â   âââ pydantic_schemas.py
â   âââ services/
â   â   âââ __init__.py
â   â   âââ kardex_service.py
â   âââ main.py
â   âââ requirements.txt
âââ frontend/
    âââ src/
    â   âââ components/
    â   â   âââ KardexTable.tsx
    â   â   âââ MovimientoForm.tsx
    â   âââ pages/
    â   â   âââ Dashboard.tsx
    â   â   âââ Productos.tsx
    â   âââ services/
    â   â   âââ api.ts
    â   âââ App.tsx
    â   âââ main.tsx
    âââ package.json
```

## 2. Backend Completo (FastAPI + SQLAlchemy)

### `backend/requirements.txt`
```text
fastapi==0.104.1
uvicorn==0.24.0
sqlalchemy==2.0.23
psycopg2-binary==2.9.9
pydantic==2.5.2
python-dotenv==1.0.0
```

### `backend/database/schema.sql`
```sql
CREATE TABLE productos (
    id SERIAL PRIMARY KEY,
    codigo VARCHAR(50) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    unidad_medida VARCHAR(20) NOT NULL,
    tipo_mercaderia VARCHAR(50) NOT NULL,
    stock_actual NUMERIC(10, 2) DEFAULT 0,
    costo_promedio NUMERIC(15, 4) DEFAULT 0
);

CREATE TABLE movimientos_cabecera (
    id SERIAL PRIMARY KEY,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_operacion VARCHAR(20) NOT NULL, -- 'ENTRADA', 'SALIDA', 'AJUSTE'
    tipo_comprobante VARCHAR(50),
    numero_comprobante VARCHAR(50),
    observaciones TEXT
);

CREATE TABLE movimientos_detalle (
    id SERIAL PRIMARY KEY,
    cabecera_id INTEGER REFERENCES movimientos_cabecera(id),
    producto_id INTEGER REFERENCES productos(id),
    cantidad NUMERIC(10, 2) NOT NULL,
    costo_unitario NUMERIC(15, 4) NOT NULL,
    costo_total NUMERIC(15, 4) NOT NULL
);

CREATE TABLE kardex (
    id SERIAL PRIMARY KEY,
    producto_id INTEGER REFERENCES productos(id),
    movimiento_detalle_id INTEGER REFERENCES movimientos_detalle(id),
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_operacion VARCHAR(20) NOT NULL,
    cantidad NUMERIC(10, 2) NOT NULL,
    costo_unitario NUMERIC(15, 4) NOT NULL,
    costo_total NUMERIC(15, 4) NOT NULL,
    saldo_cantidad NUMERIC(10, 2) NOT NULL,
    saldo_costo_unitario NUMERIC(15, 4) NOT NULL,
    saldo_costo_total NUMERIC(15, 4) NOT NULL
);
```

### `backend/database/connection.py`
```python
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

# DATABASE_URL = "postgresql://postgres:postgres@localhost:5432/kardex_db"
DATABASE_URL = "postgresql://postgres:73186175@localhost:5432/kardex_db"

engine = create_engine(DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
```

### `backend/models/domain_models.py`
```python
from sqlalchemy import Column, Integer, String, Numeric, ForeignKey, DateTime, Text
from sqlalchemy.orm import relationship
from datetime import datetime
from database.connection import Base

class Producto(Base):
    __tablename__ = "productos"
    id = Column(Integer, primary_key=True, index=True)
    codigo = Column(String(50), unique=True, index=True, nullable=False)
    nombre = Column(String(200), nullable=False)
    unidad_medida = Column(String(20), nullable=False)
    tipo_mercaderia = Column(String(50), nullable=False)
    stock_actual = Column(Numeric(10, 2), default=0)
    costo_promedio = Column(Numeric(15, 4), default=0)

class MovimientoCabecera(Base):
    __tablename__ = "movimientos_cabecera"
    id = Column(Integer, primary_key=True, index=True)
    fecha = Column(DateTime, default=datetime.utcnow)
    tipo_operacion = Column(String(20), nullable=False)
    tipo_comprobante = Column(String(50))
    numero_comprobante = Column(String(50))
    observaciones = Column(Text)
    detalles = relationship("MovimientoDetalle", back_populates="cabecera")

class MovimientoDetalle(Base):
    __tablename__ = "movimientos_detalle"
    id = Column(Integer, primary_key=True, index=True)
    cabecera_id = Column(Integer, ForeignKey("movimientos_cabecera.id"))
    producto_id = Column(Integer, ForeignKey("productos.id"))
    cantidad = Column(Numeric(10, 2), nullable=False)
    costo_unitario = Column(Numeric(15, 4), nullable=False)
    costo_total = Column(Numeric(15, 4), nullable=False)
    cabecera = relationship("MovimientoCabecera", back_populates="detalles")
    producto = relationship("Producto")

class Kardex(Base):
    __tablename__ = "kardex"
    id = Column(Integer, primary_key=True, index=True)
    producto_id = Column(Integer, ForeignKey("productos.id"))
    movimiento_detalle_id = Column(Integer, ForeignKey("movimientos_detalle.id"))
    fecha = Column(DateTime, default=datetime.utcnow)
    tipo_operacion = Column(String(20), nullable=False)
    cantidad = Column(Numeric(10, 2), nullable=False)
    costo_unitario = Column(Numeric(15, 4), nullable=False)
    costo_total = Column(Numeric(15, 4), nullable=False)
    saldo_cantidad = Column(Numeric(10, 2), nullable=False)
    saldo_costo_unitario = Column(Numeric(15, 4), nullable=False)
    saldo_costo_total = Column(Numeric(15, 4), nullable=False)
```

### `backend/schemas/pydantic_schemas.py`
```python
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime
from decimal import Decimal

class ProductoBase(BaseModel):
    codigo: str
    nombre: str
    unidad_medida: str
    tipo_mercaderia: str

class ProductoCreate(ProductoBase):
    pass

class ProductoResponse(ProductoBase):
    id: int
    stock_actual: Decimal
    costo_promedio: Decimal
    class Config:
        from_attributes = True

class MovimientoDetalleCreate(BaseModel):
    producto_id: int
    cantidad: Decimal
    costo_unitario: Decimal

class MovimientoCabeceraCreate(BaseModel):
    tipo_operacion: str
    tipo_comprobante: Optional[str] = None
    numero_comprobante: Optional[str] = None
    observaciones: Optional[str] = None
    detalles: List[MovimientoDetalleCreate]
```

### `backend/services/kardex_service.py`
```python
from sqlalchemy.orm import Session
from models.domain_models import Producto, MovimientoCabecera, MovimientoDetalle, Kardex
from schemas.pydantic_schemas import MovimientoCabeceraCreate
from fastapi import HTTPException
from decimal import Decimal

def registrar_movimiento(db: Session, movimiento: MovimientoCabeceraCreate):
    # 1. Crear Cabecera
    db_cabecera = MovimientoCabecera(
        tipo_operacion=movimiento.tipo_operacion,
        tipo_comprobante=movimiento.tipo_comprobante,
        numero_comprobante=movimiento.numero_comprobante,
        observaciones=movimiento.observaciones
    )
    db.add(db_cabecera)
    db.flush() # Para obtener el ID de cabecera

    for det in movimiento.detalles:
        producto = db.query(Producto).filter(Producto.id == det.producto_id).first()
        if not producto:
            raise HTTPException(status_code=404, detail=f"Producto {det.producto_id} no encontrado")

        cantidad = Decimal(det.cantidad)
        costo_unitario = Decimal(det.costo_unitario)
        
        if movimiento.tipo_operacion == 'SALIDA':
            if producto.stock_actual < cantidad:
                raise HTTPException(status_code=400, detail=f"Stock insuficiente para producto {producto.nombre}")
            # En salidas, forzamos el costo unitario al costo promedio actual
            costo_unitario = producto.costo_promedio
            cantidad_kardex = -cantidad
        else:
            cantidad_kardex = cantidad

        costo_total = cantidad * costo_unitario

        # 2. Crear Detalle
        db_detalle = MovimientoDetalle(
            cabecera_id=db_cabecera.id,
            producto_id=producto.id,
            cantidad=cantidad,
            costo_unitario=costo_unitario,
            costo_total=costo_total
        )
        db.add(db_detalle)
        db.flush()

        # 3. Calcular nuevo saldo y costo promedio ponderado
        nuevo_stock = producto.stock_actual + cantidad_kardex
        
        if movimiento.tipo_operacion == 'ENTRADA':
            saldo_costo_total = (producto.stock_actual * producto.costo_promedio) + costo_total
            nuevo_costo_promedio = saldo_costo_total / nuevo_stock if nuevo_stock > 0 else 0
        else:
            nuevo_costo_promedio = producto.costo_promedio
            saldo_costo_total = nuevo_stock * nuevo_costo_promedio

        # 4. Registrar en Kardex
        db_kardex = Kardex(
            producto_id=producto.id,
            movimiento_detalle_id=db_detalle.id,
            tipo_operacion=movimiento.tipo_operacion,
            cantidad=cantidad_kardex,
            costo_unitario=costo_unitario,
            costo_total=costo_total if movimiento.tipo_operacion == 'ENTRADA' else -costo_total,
            saldo_cantidad=nuevo_stock,
            saldo_costo_unitario=nuevo_costo_promedio,
            saldo_costo_total=saldo_costo_total
        )
        db.add(db_kardex)

        # 5. Actualizar Producto
        producto.stock_actual = nuevo_stock
        producto.costo_promedio = nuevo_costo_promedio

    db.commit()
    return db_cabecera
```

### `backend/main.py`
```python
from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from database.connection import engine, Base, get_db
from models import domain_models
from schemas import pydantic_schemas
from services import kardex_service

# Crear tablas
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Kardex API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/api/productos", response_model=pydantic_schemas.ProductoResponse)
def create_producto(producto: pydantic_schemas.ProductoCreate, db: Session = Depends(get_db)):
    db_producto = domain_models.Producto(**producto.model_dump())
    db.add(db_producto)
    db.commit()
    db.refresh(db_producto)
    return db_producto

@app.get("/api/productos", response_model=list[pydantic_schemas.ProductoResponse])
def get_productos(db: Session = Depends(get_db)):
    return db.query(domain_models.Producto).all()

@app.post("/api/movimientos")
def create_movimiento(movimiento: pydantic_schemas.MovimientoCabeceraCreate, db: Session = Depends(get_db)):
    return kardex_service.registrar_movimiento(db, movimiento)

@app.get("/api/kardex/{producto_id}")
def get_kardex(producto_id: int, db: Session = Depends(get_db)):
    return db.query(domain_models.Kardex).filter(domain_models.Kardex.producto_id == producto_id).order_by(domain_models.Kardex.fecha.asc()).all()
```

## 3. Frontend (React + Material UI)

### `frontend/package.json`
```json
{
  "name": "kardex-frontend",
  "version": "1.0.0",
  "dependencies": {
    "@emotion/react": "^11.11.1",
    "@emotion/styled": "^11.11.0",
    "@mui/icons-material": "^5.14.18",
    "@mui/material": "^5.14.18",
    "axios": "^1.6.2",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.20.0"
  }
}
```

### `frontend/src/services/api.ts`
```typescript
import axios from 'axios';

const api = axios.create({
    baseURL: 'http://localhost:8000/api'
});

export const getProductos = () => api.get('/productos');
export const createProducto = (data: any) => api.post('/productos', data);
export const createMovimiento = (data: any) => api.post('/movimientos', data);
export const getKardex = (productoId: number) => api.get(`/kardex/${productoId}`);

export default api;
```

### `frontend/src/App.tsx`
```typescript
import React from 'react';
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import { ThemeProvider, createTheme, CssBaseline, Box, AppBar, Toolbar, Typography, Drawer, List, ListItem, ListItemText } from '@mui/material';
import Dashboard from './pages/Dashboard';
import Productos from './pages/Productos';

const theme = createTheme({
  palette: { mode: 'light', primary: { main: '#1976d2' } }
});

export default function App() {
  return (
    <ThemeProvider theme={theme}>
      <CssBaseline />
      <BrowserRouter>
        <Box sx={{ display: 'flex' }}>
          <AppBar position="fixed" sx={{ zIndex: theme.zIndex.drawer + 1 }}>
            <Toolbar><Typography variant="h6">Sistema Kardex</Typography></Toolbar>
          </AppBar>
          <Drawer variant="permanent" sx={{ width: 240, flexShrink: 0, '& .MuiDrawer-paper': { width: 240, boxSizing: 'border-box' } }}>
            <Toolbar />
            <List>
              <ListItem button component="a" href="/"><ListItemText primary="Dashboard" /></ListItem>
              <ListItem button component="a" href="/productos"><ListItemText primary="Productos" /></ListItem>
            </List>
          </Drawer>
          <Box component="main" sx={{ flexGrow: 1, p: 3 }}>
            <Toolbar />
            <Routes>
              <Route path="/" element={<Dashboard />} />
              <Route path="/productos" element={<Productos />} />
            </Routes>
          </Box>
        </Box>
      </BrowserRouter>
    </ThemeProvider>
  );
}
```

## 4. Instrucciones de Ejecución

1. **Base de datos**: Asegúrate de tener PostgreSQL corriendo en el puerto 5432 y crea una base de datos llamada `kardex_db`.
2. **Backend**:
   ```bash
   cd backend
   pip install -r requirements.txt
   uvicorn main:app --reload
   ```
3. **Frontend**:
   ```bash
   cd frontend
   npm install
   npm start
   ```

---
*Nota: En este entorno de AI Studio, he implementado una versión funcional adaptada usando Node.js (Express) y SQLite para que puedas probar el sistema inmediatamente en la vista previa.*

## Actualización Fase 2.1 (Finanzas y Moneda)

Para soportar múltiples monedas, tipos de cambio, impuestos y descuentos, se añadieron las siguientes columnas a la base de datos. Si estás migrando a PostgreSQL / SQLAlchemy, asegúrate de incluir estos campos en tus modelos:

### Cambios en Modelos SQLAlchemy (Python)

```python
# En models/domain_models.py

class MovimientoCabecera(Base):
    __tablename__ = "movimientos_cabecera"
    # ... campos existentes ...
    estado = Column(String(20), default="CONFIRMADO") # BORRADOR, CONFIRMADO, ANULADO
    moneda = Column(String(3), default="PEN") # PEN, USD, EUR, MXN
    tipo_cambio = Column(Numeric(10, 4), default=1.0)

class MovimientoDetalle(Base):
    __tablename__ = "movimientos_detalle"
    # ... campos existentes ...
    precio_unitario = Column(Numeric(12, 4), default=0)
    porcentaje_descuento = Column(Numeric(5, 2), default=0)
    porcentaje_impuesto = Column(Numeric(5, 2), default=0)
    # Nota: costo_unitario y costo_total ahora representan el costo NETO en la moneda del documento.
```

### Script SQL Directo (PostgreSQL)

Si necesitas alterar tablas existentes en PostgreSQL:

```sql
ALTER TABLE movimientos_cabecera ADD COLUMN estado VARCHAR(20) DEFAULT 'CONFIRMADO';
ALTER TABLE movimientos_cabecera ADD COLUMN moneda VARCHAR(3) DEFAULT 'PEN';
ALTER TABLE movimientos_cabecera ADD COLUMN tipo_cambio NUMERIC(10, 4) DEFAULT 1.0;

ALTER TABLE movimientos_detalle ADD COLUMN precio_unitario NUMERIC(12, 4) DEFAULT 0;
ALTER TABLE movimientos_detalle ADD COLUMN porcentaje_descuento NUMERIC(5, 2) DEFAULT 0;
ALTER TABLE movimientos_detalle ADD COLUMN porcentaje_impuesto NUMERIC(5, 2) DEFAULT 0;
```

### Lógica de Conversión Kardex
Es crucial recordar que el **Kardex siempre se valoriza en moneda local**. 
La fórmula utilizada en el backend es:

1. `costo_unitario_neto_doc = precio_unitario * (1 - porcentaje_descuento / 100)`
2. `costo_unitario_kardex = costo_unitario_neto_doc * tipo_cambio` *(Solo para Entradas)*
3. Para Salidas, el `costo_unitario_kardex` es el `costo_promedio` actual del producto, sin importar el precio de venta ni la moneda.

## Actualización Fase 2.2 (Control de Inventario y Alertas)

Para soportar alertas de stock bajo, se añadió la siguiente columna a la tabla de productos:

### Script SQL Directo (PostgreSQL)

```sql
ALTER TABLE productos ADD COLUMN stock_minimo NUMERIC(10, 2) DEFAULT 0;
```

### Cambios en Modelos SQLAlchemy (Python)

```python
# En models/domain_models.py

class Producto(Base):
    __tablename__ = "productos"
    # ... campos existentes ...
    stock_minimo = Column(Numeric(10, 2), default=0)
```
