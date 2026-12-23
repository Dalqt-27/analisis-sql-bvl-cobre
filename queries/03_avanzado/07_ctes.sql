-- Pregunta de negocio: ranking mensual de qué minera tuvo mejor rendimiento, usando un CTE para separar el cálculo en pasos legibles.

-- Primero calculo, por empresa y por mes, el precio más bajo y más alto del periodo (MIN/MAX no son el precio de apertura/cierre real del mes,
-- son una aproximación simple de rendimiento con los datos que tengo).
WITH rendimiento_mensual AS (
    SELECT
        e.ticker,
        DATE_TRUNC('month', pa.fecha) AS mes,
        MIN(pa.precio_cierre) AS precio_inicio,
        MAX(pa.precio_cierre) AS precio_fin
    FROM precios_acciones pa
    JOIN empresas e ON e.empresa_id = pa.empresa_id
    GROUP BY e.ticker, DATE_TRUNC('month', pa.fecha)
)
-- Con el CTE ya resuelto, el SELECT final solo tiene que calcular el % de rendimiento y aplicarle RANK() para ordenar dentro de cada mes.
-- Si hubiera metido todo esto en una sola consulta sin el CTE, el cálculo del rendimiento se habría repetido dos veces (una para el RANK, otra
-- para mostrarlo), que es justo lo que un CTE evita.
SELECT
    ticker, mes,
    ROUND((precio_fin - precio_inicio) / precio_inicio * 100, 2) AS rendimiento_pct,
    RANK() OVER (PARTITION BY mes ORDER BY (precio_fin - precio_inicio) / precio_inicio DESC) AS ranking_mes
FROM rendimiento_mensual
ORDER BY mes, ranking_mes;