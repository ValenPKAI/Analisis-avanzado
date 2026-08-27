WITH ventas_mensuales AS (
    SELECT 
        DATE_TRUNC('month', v.fecha_venta) AS mes,
        p.categoria,
        SUM(v.cantidad * p.precio) AS venta_total
    FROM ventas v
    JOIN productos p ON v.producto_id = p.id
    GROUP BY DATE_TRUNC('month', v.fecha_venta), p.categoria
),
metricas_ventana AS (
    SELECT 
        mes,
        categoria,
        venta_total,
        RANK() OVER (PARTITION BY mes ORDER BY venta_total DESC) AS ranking_categoria,
        SUM(venta_total) OVER (PARTITION BY categoria ORDER BY mes) AS running_total,
        AVG(venta_total) OVER (PARTITION BY categoria) AS promedio_categoria
    FROM ventas_mensuales
)
SELECT 
    mes,
    categoria,
    venta_total,
    ranking_categoria,
    running_total,
    CASE 
        WHEN venta_total >= promedio_categoria THEN 'Exitoso'
        ELSE 'Bajo el promedio'
    END AS evaluacion_rendimiento
FROM metricas_ventana
ORDER BY mes, ranking_categoria;
