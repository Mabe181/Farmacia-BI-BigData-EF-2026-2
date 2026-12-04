-- sqlcmd -E -C -S "(localdb)\FarmaciaEF2025" -i 20_validar_origen_dm.sql -v Mart=DM_Farmacia Corte=2026-10-23
-- Solo agregados. Mart se elige entre las dos bases restauradas de laboratorio.
SET NOCOUNT ON;
IF '$(Mart)' NOT IN ('DM_Farmacia', 'Farmacia_EF_ETL')
    THROW 51000, 'Base Data Mart fuera del ámbito autorizado.', 1;
DECLARE @corte date = CONVERT(date, '$(Corte)', 23);
DECLARE @tiempo int = CONVERT(int, CONVERT(char(8), @corte, 112));

SELECT v.estado AS estado_venta, COUNT_BIG(*) AS lineas, SUM(d.cantidad) AS unidades,
       SUM(CONVERT(decimal(19,2), d.subtotal)) AS total_linea
FROM Farmacia_DB.dbo.DetalleVentas AS d
JOIN Farmacia_DB.dbo.Ventas AS v ON v.venta_id = d.venta_id
GROUP BY v.estado
ORDER BY v.estado;

SELECT c.estado AS estado_compra, COUNT_BIG(*) AS lineas, SUM(d.cantidad) AS unidades,
       SUM(CONVERT(decimal(19,2), d.subtotal)) AS total_linea
FROM Farmacia_DB.dbo.DetalleCompras AS d
JOIN Farmacia_DB.dbo.Compras AS c ON c.compra_id = d.compra_id
GROUP BY c.estado
ORDER BY c.estado;

SELECT d.detalle_id AS id, CONVERT(bigint,d.cantidad) AS unidades,
       CONVERT(decimal(19,2), d.subtotal) AS importe
INTO #VentasOrigen
FROM Farmacia_DB.dbo.DetalleVentas AS d
JOIN Farmacia_DB.dbo.Ventas AS v ON v.venta_id=d.venta_id
WHERE v.estado='Completada';
SELECT detalle_id AS id, CONVERT(bigint,cantidad) AS unidades, CONVERT(decimal(19,2), importe) AS importe
INTO #VentasDM FROM [$(Mart)].dbo.FactVentas;

SELECT d.detalle_compra_id AS id, CONVERT(bigint,d.cantidad) AS unidades,
       CONVERT(decimal(19,2), d.subtotal) AS importe
INTO #ComprasOrigen
FROM Farmacia_DB.dbo.DetalleCompras AS d
JOIN Farmacia_DB.dbo.Compras AS c ON c.compra_id=d.compra_id
WHERE c.estado='Recibida';
SELECT detalle_compra_id AS id, CONVERT(bigint,cantidad) AS unidades, CONVERT(decimal(19,2), importe) AS importe
INTO #ComprasDM FROM [$(Mart)].dbo.FactCompras;

SELECT l.lote_id AS id, CONVERT(bigint,l.stock_lote) AS unidades,
       CONVERT(decimal(19,2), l.stock_lote*p.precio_compra) AS importe
INTO #InventarioOrigen
FROM Farmacia_DB.dbo.Lotes AS l
JOIN Farmacia_DB.dbo.Productos AS p ON p.producto_id=l.producto_id
WHERE l.stock_lote>0;
SELECT lote_id AS id, CONVERT(bigint,stock_lote) AS unidades, CONVERT(decimal(19,2),valor_stock_costo) AS importe
INTO #InventarioDM FROM [$(Mart)].dbo.FactInventarioLotes WHERE tiempo_key=@tiempo;

;WITH origen AS (
    SELECT 'Ventas' AS proceso,id,unidades,importe FROM #VentasOrigen
    UNION ALL SELECT 'Compras',id,unidades,importe FROM #ComprasOrigen
    UNION ALL SELECT 'Inventario',id,unidades,importe FROM #InventarioOrigen
), mart AS (
    SELECT 'Ventas' AS proceso,id,unidades,importe FROM #VentasDM
    UNION ALL SELECT 'Compras',id,unidades,importe FROM #ComprasDM
    UNION ALL SELECT 'Inventario',id,unidades,importe FROM #InventarioDM
), o AS (
    SELECT proceso,id,COUNT_BIG(*) AS filas,SUM(unidades) AS unidades,SUM(importe) AS importe FROM origen GROUP BY proceso,id
), m AS (
    SELECT proceso,id,COUNT_BIG(*) AS filas,SUM(unidades) AS unidades,SUM(importe) AS importe FROM mart GROUP BY proceso,id
), conciliacion AS (
    SELECT COALESCE(o.proceso,m.proceso) AS proceso,
           o.filas AS filas_o,m.filas AS filas_m,o.unidades AS unidades_o,m.unidades AS unidades_m,
           o.importe AS importe_o,m.importe AS importe_m
    FROM o FULL OUTER JOIN m ON o.proceso=m.proceso AND o.id=m.id
)
SELECT proceso,
    SUM(ISNULL(filas_o,0)) AS filas_origen, SUM(ISNULL(filas_m,0)) AS filas_dm,
    SUM(ISNULL(unidades_o,0)) AS unidades_origen, SUM(ISNULL(unidades_m,0)) AS unidades_dm,
    SUM(ISNULL(importe_o,0)) AS importe_origen_soles, SUM(ISNULL(importe_m,0)) AS importe_dm_soles,
    CONVERT(decimal(28,2), SUM(ISNULL(importe_m,0)))-CONVERT(decimal(28,2), SUM(ISNULL(importe_o,0))) AS delta_importe_soles,
    SUM(CONVERT(bigint,CASE WHEN filas_m IS NULL THEN 1 ELSE 0 END)) AS claves_faltantes_dm,
    SUM(CONVERT(bigint,CASE WHEN filas_o IS NULL THEN 1 ELSE 0 END)) AS claves_extra_dm,
    SUM(CONVERT(bigint,CASE WHEN filas_m>1 THEN filas_m-1 ELSE 0 END)) AS claves_duplicadas_dm,
    SUM(CONVERT(bigint,CASE WHEN filas_o IS NOT NULL AND filas_m IS NOT NULL AND
             (unidades_o<>unidades_m OR importe_o<>importe_m) THEN 1 ELSE 0 END)) AS claves_con_diferencia
FROM conciliacion
GROUP BY proceso
ORDER BY proceso;

