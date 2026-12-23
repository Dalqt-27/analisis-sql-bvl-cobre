-- PASO 1: Ejecutar SOLO este bloque primero. Esto sirve para medir el rendimiento "antes" de crear cualquier índice.
EXPLAIN ANALYZE
SELECT pc.fecha, pc.precio_libra, e.ticker, pa.precio_cierre
FROM precios_cobre pc
JOIN precios_acciones pa ON pa.fecha = pc.fecha
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE e.sector = 'Minería';

-- PASO 2: Ejecutar esto para crear los índices. idx_precios_fecha acelera el JOIN por fecha (la condición
-- más repetida en mis consultas); idx_empresas_sector acelera el WHERE
-- porque es el filtro que uso en casi todas las preguntas de negocio.
CREATE INDEX idx_precios_fecha ON precios_acciones(fecha);
CREATE INDEX idx_empresas_sector ON empresas(sector);

-- PASO 3: Ejecutar EXACTAMENTE la misma consulta del paso 1, ahora con
-- los índices ya creados. Comparar el plan: si pasó de "Seq Scan" a
-- "Index Scan", el índice se está usando.
EXPLAIN ANALYZE
SELECT pc.fecha, pc.precio_libra, e.ticker, pa.precio_cierre
FROM precios_cobre pc
JOIN precios_acciones pa ON pa.fecha = pc.fecha
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE e.sector = 'Minería';