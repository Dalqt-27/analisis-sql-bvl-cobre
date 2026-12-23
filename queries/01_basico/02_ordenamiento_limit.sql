-- Pregunta de negocio: ¿Cuáles fueron los 5 días con mayor volumen de negociación de Buenaventura (BVN)?
SELECT fecha, volumen
FROM precios_acciones pa
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE e.ticker = 'BVN'
ORDER BY volumen DESC
LIMIT 5;