-- Pregunta de negocio: ¿cuál fue el precio promedio y la volatilidad (desviación estándar) de cada minera en 2026?
SELECT e.ticker,
       ROUND(AVG(pa.precio_cierre), 2) AS precio_promedio,
       ROUND(STDDEV(pa.precio_cierre), 2) AS volatilidad
FROM precios_acciones pa
JOIN empresas e ON e.empresa_id = pa.empresa_id
WHERE EXTRACT(YEAR FROM pa.fecha) = 2026
GROUP BY e.ticker
HAVING AVG(pa.precio_cierre) > 20   -- filtra solo mineras con precio promedio relevante
ORDER BY volatilidad DESC;