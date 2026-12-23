-- Pregunta de negocio: comparar, día a día, el precio del cobre contra el precio de cada minera.
SELECT pc.fecha, pc.precio_libra, e.ticker, pa.precio_cierre
FROM precios_cobre pc
INNER JOIN precios_acciones pa ON pa.fecha = pc.fecha
INNER JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE e.sector = 'Minería'
ORDER BY pc.fecha;