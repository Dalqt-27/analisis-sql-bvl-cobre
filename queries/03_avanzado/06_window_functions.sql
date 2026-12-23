-- Pregunta de negocio: calcular la variación diaria (%) de cada minera respecto al día anterior, y su media móvil de 7 días.
-- LAG trae el precio de la fila anterior SOLO dentro del mismo ticker. Si no pusiera PARTITION BY ticker aquí, la "fila anterior" de SCCO
-- podría terminar siendo la última fila de BVN, lo cual mezclaría empresas distintas y arruinaría el cálculo.
SELECT
    e.ticker,
    pa.fecha,
    pa.precio_cierre,
    LAG(pa.precio_cierre) OVER (PARTITION BY e.ticker ORDER BY pa.fecha) AS precio_dia_anterior,

    -- La variación % es (precio_hoy - precio_ayer) / precio_ayer * 100.
    -- Repito la misma función LAG() porque SQL no me deja reutilizar
    -- el alias de una columna calculada dentro del mismo SELECT.
    ROUND(
        (pa.precio_cierre - LAG(pa.precio_cierre) OVER (PARTITION BY e.ticker ORDER BY pa.fecha))
        / LAG(pa.precio_cierre) OVER (PARTITION BY e.ticker ORDER BY pa.fecha) * 100, 2
    ) AS variacion_pct,

    -- ROWS BETWEEN 6 PRECEDING AND CURRENT ROW = "esta fila más las 6
    -- anteriores" = 7 filas en total = media móvil de 7 días.
    ROUND(
        AVG(pa.precio_cierre) OVER (PARTITION BY e.ticker ORDER BY pa.fecha ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2
    ) AS media_movil_7d
FROM precios_acciones pa
JOIN empresas e ON e.empresa_id = pa.empresa_id
ORDER BY e.ticker, pa.fecha;