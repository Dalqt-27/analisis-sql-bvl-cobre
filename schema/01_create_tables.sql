CREATE TABLE empresas (
    empresa_id   SERIAL PRIMARY KEY,
    ticker       VARCHAR(10) NOT NULL,
    nombre       VARCHAR(100) NOT NULL,
    sector       VARCHAR(50) NOT NULL   -- 'Minería', 'Otro'
);

CREATE TABLE precios_acciones (
    precio_id    SERIAL PRIMARY KEY,
    empresa_id   INT REFERENCES empresas(empresa_id),
    fecha        DATE NOT NULL,
    precio_cierre NUMERIC(10,2) NOT NULL,
    volumen      BIGINT
);

CREATE TABLE precios_cobre (
    fecha        DATE PRIMARY KEY,
    precio_libra NUMERIC(10,4) NOT NULL
);
