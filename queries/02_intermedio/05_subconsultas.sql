-- Pregunta de negocio: ¿qué días el precio de cada minera superó su propio promedio histórico? (subconsulta correlacionada)
SELECT pa.fecha, e.ticker, pa.precio_cierre
FROM precios_acciones pa
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE pa.precio_cierre > (
    SELECT AVG(pa2.precio_cierre)
    FROM precios_acciones pa2
    WHERE pa2.empresa_id = pa.empresa_id
)
ORDER BY pa.fecha;