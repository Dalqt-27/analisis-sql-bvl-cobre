-- Pregunta de negocio: ¿Cuáles fueron los precios de cierre de Southern Copper (SCCO) en enero 2026?
SELECT fecha, precio_cierre, volumen
FROM precios_acciones pa
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE e.ticker = 'SCCO'
  AND fecha BETWEEN '2026-01-01' AND '2026-01-31'
ORDER BY fecha;