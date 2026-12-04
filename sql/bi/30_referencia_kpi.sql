-- Base SQL de conciliación. Para comparar con SSAS y Power BI usar total sin filtros, mismas fechas y ventas completadas.
SET NOCOUNT ON;
IF '$(Mart)' NOT IN ('DM_Farmacia', 'Farmacia_EF_ETL')
    THROW 51000, 'Base Data Mart fuera del ámbito autorizado.', 1;
;WITH periodos AS (
    SELECT t.anio,COUNT_BIG(*) AS lineas,SUM(CONVERT(decimal(19,2),f.importe)) AS venta,
           SUM(CONVERT(decimal(19,2),f.utilidad)) AS utilidad
    FROM [$(Mart)].dbo.FactVentas f
    JOIN [$(Mart)].dbo.DimTiempo t ON f.tiempo_key=t.tiempo_key
    GROUP BY t.anio
)
SELECT act.anio,act.lineas,act.venta AS ventas_soles,act.utilidad AS utilidad_soles,
       ant.venta AS ventas_anio_anterior_soles,
       CAST((CONVERT(decimal(19,2),act.venta)-CONVERT(decimal(19,2),ant.venta))/NULLIF(CONVERT(decimal(19,2),ant.venta),0) AS decimal(18,8)) AS crecimiento_interanual
FROM periodos act
LEFT JOIN periodos ant ON ant.anio=act.anio-1
ORDER BY act.anio;


-- Cobertura observada y un corte al mismo día de calendario por año.
DECLARE @corte date=CONVERT(date,'$(Corte)',23);
;WITH pagos AS (
    SELECT t.anio,t.fecha,f.importe
    FROM [$(Mart)].dbo.FactVentas f
    JOIN [$(Mart)].dbo.DimTiempo t ON f.tiempo_key=t.tiempo_key
), cobertura AS (
    SELECT anio,MIN(fecha) AS fecha_min,MAX(fecha) AS fecha_max,
           DATEADD(year,anio-YEAR(@corte),@corte) AS corte_equivalente
    FROM pagos GROUP BY anio
), ytd AS (
    SELECT c.anio,c.fecha_min,c.fecha_max,c.corte_equivalente,COUNT_BIG(p.fecha) AS lineas_hasta_corte,
           SUM(CONVERT(decimal(19,2),p.importe)) AS venta
    FROM cobertura c LEFT JOIN pagos p ON p.anio=c.anio AND p.fecha<=c.corte_equivalente
    GROUP BY c.anio,c.fecha_min,c.fecha_max,c.corte_equivalente
)
SELECT a.anio,a.fecha_min,a.fecha_max,a.corte_equivalente,a.lineas_hasta_corte,a.venta AS ventas_hasta_corte_soles,
       p.venta AS ventas_anterior_hasta_corte_soles,
       CAST((CONVERT(decimal(19,2),a.venta)-CONVERT(decimal(19,2),p.venta))/NULLIF(CONVERT(decimal(19,2),p.venta),0) AS decimal(18,8)) AS crecimiento_hasta_corte
FROM ytd a LEFT JOIN ytd p ON p.anio=a.anio-1
ORDER BY a.anio;

-- Intersección de las ventanas observadas en el calendario de ambos años.
DECLARE @anio int=YEAR(@corte),@desde int,@hasta int;
SELECT @desde=MAX(inicio),@hasta=MIN(fin)
FROM (
    SELECT t.anio,MIN(MONTH(t.fecha)*100+DAY(t.fecha)) AS inicio,
           MAX(MONTH(t.fecha)*100+DAY(t.fecha)) AS fin
    FROM [$(Mart)].dbo.FactVentas f
    JOIN [$(Mart)].dbo.DimTiempo t ON f.tiempo_key=t.tiempo_key
    WHERE t.anio IN (@anio-1,@anio)
    GROUP BY t.anio
    HAVING COUNT_BIG(*)>0
) AS limites
HAVING COUNT(*)=2;
;WITH totales AS (
    SELECT t.anio,COUNT_BIG(*) AS lineas,SUM(CONVERT(decimal(19,2),f.importe)) AS ventas
    FROM [$(Mart)].dbo.FactVentas f
    JOIN [$(Mart)].dbo.DimTiempo t ON f.tiempo_key=t.tiempo_key
    WHERE t.anio IN (@anio-1,@anio) AND MONTH(t.fecha)*100+DAY(t.fecha) BETWEEN @desde AND @hasta
    GROUP BY t.anio
)
SELECT a.anio,DATEFROMPARTS(a.anio,@desde/100,@desde%100) AS desde,
       DATEFROMPARTS(a.anio,@hasta/100,@hasta%100) AS hasta,a.lineas,a.ventas AS ventas_soles,
       b.ventas AS anterior_soles,
       CAST((CONVERT(decimal(19,2),a.ventas)-CONVERT(decimal(19,2),b.ventas))/
            NULLIF(CONVERT(decimal(19,2),b.ventas),0) AS decimal(18,8)) AS variacion_periodo
FROM totales a LEFT JOIN totales b ON b.anio=a.anio-1
ORDER BY a.anio;
