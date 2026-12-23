# Análisis SQL: Precio del cobre vs. desempeño de mineras en la BVL

Proyecto personal que conecta directamente: "Relación entre el precio internacional del cobre y
el desempeño de las mineras en la Bolsa de Valores de Lima (BVL)". Los datos son extraídos vía API
con la librería `yfinance` y cargados a PostgreSQL con pandas (`to_sql`).

## Objetivo
Explorar la relación entre el precio internacional del cobre y el desempeño bursátil
de empresas mineras, usando SQL para responder preguntas de negocio progresivamente
más complejas (de consultas básicas a funciones de ventana y optimización de rendimiento).

## Dataset
- `empresas`: catálogo de tickers mineros usados en este proyecto (SCCO, BVN, FCX)
- `precios_acciones`: precios de cierre y volumen diario, extraídos con `yfinance`
- `precios_cobre`: precio diario del futuro de cobre (HG=F)
- Periodo cubierto: 2024-2026
- Nota: inicialmente consideré incluir un ticker local de la BVL (ej. VOLCABC1), pero
  los tickers locales no siempre tienen datos completos en Yahoo Finance, así que usé
  ADRs mineros que cotizan en NYSE (SCCO, BVN, FCX) para tener un dataset confiable.

## Estructura del repositorio

```text
analisis-sql-bvl-cobre/
├── schema/
│ ├── 01_create_tables.sql
├── scripts/
│ └── seed_data.py
├── data/
│ ├── raw/
│ │ ├── empresas.csv
│ │ ├── precios_acciones.csv
│ │ └── precios_cobre.csv
├── queries/
│ ├── 01_basico/
│ │ ├── 01_select_filtros.sql
│ │ └── 02_ordenamiento_limit.sql
│ ├── 02_intermedio/
│ │ ├── 03_joins.sql
│ │ ├── 04_agregaciones_groupby.sql
│ │ └── 05_subconsultas.sql
│ └── 03_avanzado/
│ ├── 06_window_functions.sql
│ ├── 07_ctes.sql
│ └── 08_optimizacion_explain.sql
├── docs/
│ └── capturas_explain_analyze/
│ ├── 01_antes_seq_scan.png
│ └── 02_despues_index_scan.png
├── .env.example
├── .gitignore
├── requirements.txt
└── README.md
```

## Cómo ejecutar este proyecto
1. Clonar el repo y crear entorno virtual: `python -m venv venv` y activarlo.
2. Instalar dependencias: `pip install -r requirements.txt`
3. Copiar `.env.example` como `.env` y colocar tu propia contraseña de PostgreSQL.
4. Ejecutar `schema/01_create_tables.sql` en DBeaver para crear las tablas.
5. Ejecutar `python scripts/seed_data.py` para poblar la base de datos desde Yahoo Finance.
6. Abrir cualquier archivo de `queries/` en DBeaver y ejecutar con Ctrl+Enter.

## Consultas por nivel

### Básico
| Archivo | Pregunta de negocio | Conceptos SQL usados |
|---|---|---|
| `01_select_filtros.sql` | Precios de SCCO en enero 2026 | SELECT, WHERE, JOIN simple |
| `02_ordenamiento_limit.sql` | Top 5 días de mayor volumen de BVN | ORDER BY, LIMIT |

### Intermedio
| Archivo | Pregunta de negocio | Conceptos SQL usados |
|---|---|---|
| `03_joins.sql` | Comparar cobre vs. precio de mineras día a día | INNER JOIN múltiple |
| `04_agregaciones_groupby.sql` | Precio promedio y volatilidad por minera | GROUP BY, HAVING, STDDEV |
| `05_subconsultas.sql` | Días donde el precio superó su propio promedio | Subconsulta correlacionada |

### Avanzado
| Archivo | Pregunta de negocio | Conceptos SQL usados |
|---|---|---|
| `06_window_functions.sql` | Variación diaria % y media móvil de 7 días | LAG, media móvil con ROWS BETWEEN |
| `07_ctes.sql` | Ranking mensual de rendimiento por minera | CTE, RANK() |
| `08_optimizacion_explain.sql` | Mejora de tiempo de respuesta del JOIN principal | Índices, EXPLAIN ANALYZE |

## Optimización de rendimiento
Ver `docs/capturas_explain_analyze/`. El archivo `08_optimizacion_explain.sql` está dividido
en 3 pasos que deben ejecutarse en orden (antes de los índices, creación de índices, después
de los índices), para poder comparar el plan de ejecución real en lugar de solo asumir la mejora.

## Qué aprendí
- Al cargar los datos por primera vez, el script se conectó a la base `postgres` por defecto
  en vez de a `analisis_bvl_cobre` donde tenía el schema real creado. Lo detecté comparando
  el conteo de filas esperado (2193 en precios_acciones) contra lo que realmente aparecía en
  DBeaver, y corregí la variable `DB_NAME` en el script. Esto me hizo entender que verificar
  los datos después de cargarlos no es opcional, es parte del trabajo.
- La diferencia entre `WHERE` y `HAVING` no es solo sintáctica: cambia en qué momento del
  procesamiento se aplica el filtro (antes o después de agrupar).
- Un índice no acelera todo por igual: con un volumen de datos pequeño como el mío, el
  optimizador de Postgres a veces decide que escanear toda la tabla sigue siendo más rápido
  que usar el índice — el beneficio real se nota en tablas de millones de filas.