-- ControlTSR - Esquema actualizado Supabase

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS camiones (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  placa TEXT UNIQUE NOT NULL,
  item INTEGER NOT NULL CHECK (item IN (9, 10)),
  estado_unidad TEXT NOT NULL DEFAULT 'operativo'
    CHECK (estado_unidad IN ('operativo', 'detenido', 'falla')),
  activo BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS personal (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  camion_id UUID NOT NULL REFERENCES camiones(id) ON DELETE CASCADE,
  nombre TEXT NOT NULL,
  rol TEXT NOT NULL CHECK (rol IN ('chofer', 'ayudante')),
  telefono TEXT NOT NULL UNIQUE,
  activo BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (camion_id, rol)
);

CREATE TABLE IF NOT EXISTS sesiones_dispositivo (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  personal_id UUID NOT NULL REFERENCES personal(id) ON DELETE CASCADE,
  device_id TEXT NOT NULL,
  token_hash TEXT NOT NULL,
  activo BOOLEAN DEFAULT TRUE,
  ultimo_acceso TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (personal_id, device_id)
);

CREATE TABLE IF NOT EXISTS destinos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  item INTEGER NOT NULL CHECK (item IN (9, 10)),
  nombre TEXT NOT NULL,
  activo BOOLEAN DEFAULT TRUE,
  UNIQUE (item, nombre)
);

CREATE TABLE IF NOT EXISTS viajes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  camion_id UUID NOT NULL REFERENCES camiones(id),
  numero_viaje INTEGER NOT NULL,
  fecha DATE NOT NULL DEFAULT CURRENT_DATE,
  item INTEGER NOT NULL CHECK (item IN (9, 10)),
  origen TEXT NOT NULL,
  destino TEXT NOT NULL,
  hora_inicio TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  hora_fin TIMESTAMPTZ,
  estado TEXT NOT NULL DEFAULT 'en_curso'
    CHECK (estado IN ('en_curso', 'completado', 'cancelado')),
  chofer_id UUID REFERENCES personal(id),
  ayudante_id UUID REFERENCES personal(id),
  iniciado_por_id UUID REFERENCES personal(id),
  foto_llenado_url TEXT,
  foto_conformidad_url TEXT,
  sin_conformidad_firmada BOOLEAN DEFAULT FALSE,
  justificacion_conformidad TEXT,
  observaciones TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (camion_id, fecha, numero_viaje)
);

-- Storage bucket: evidencias-viajes
-- Ruta: {PLACA}/{YYYY-MM-DD}/viaje-{N}/llenado.jpg
-- Ruta: {PLACA}/{YYYY-MM-DD}/viaje-{N}/conformidad.jpg

INSERT INTO camiones (placa, item) VALUES
  ('AXT700', 9),
  ('BKY812', 10),
  ('CZR345', 9)
ON CONFLICT (placa) DO NOTHING;
