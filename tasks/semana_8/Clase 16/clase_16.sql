-- KPI: Evolución mensual de ventas netas (Northwind)
-- Pregunta: ¿Cómo evolucionaron las ventas netas mes a mes?
-- Gráfico: Gráfico de líneas (Line chart)

SELECT
    MAKE_DATE(d.year, d.month, 1) AS mes,
    SUM(f.total_amount) AS ventas_netas
FROM northwind_olap.fact_sales f
JOIN northwind_olap.dim_date d ON f.order_date = d.date_key
GROUP BY d.year, d.month
ORDER BY mes;

-- Justificación:
-- La pregunta busca analizar la evolución temporal de las ventas mes a mes, por lo que el
-- gráfico de líneas es el más adecuado al conectar puntos cronológicos continuos y resaltar
-- tendencias, picos y caídas. Un gráfico de torta no muestra continuidad temporal y uno de
-- barras dificulta seguir la pendiente entre más de 20 períodos.
