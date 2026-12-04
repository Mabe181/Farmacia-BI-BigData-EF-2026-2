-- Ejecutar exclusivamente en Farmacia_EF_ETL de LocalDB. El procedimiento original
-- restaura hechos sobre la copia de trabajo y no modifica el origen de solo lectura.
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF DB_NAME()<>'Farmacia_EF_ETL' OR ISNULL(CONVERT(int,SERVERPROPERTY('IsLocalDB')),0)<>1
    THROW 51001, 'Destino fuera de la instancia LocalDB de laboratorio.', 1;
IF ISNULL(CONVERT(nvarchar(60),DATABASEPROPERTYEX('Farmacia_DB','Updateability')),'') <> 'READ_ONLY'
    THROW 51002, 'Se requiere el origen restaurado en modo solo lectura.', 1;
DECLARE @corte date=CONVERT(date,'$(Corte)',23), @lock int;
DECLARE @tk int=CONVERT(int,CONVERT(char(8),@corte,112));
DECLARE @log_anterior int=(SELECT ISNULL(MAX(log_id),0) FROM dbo.EtlLog);
BEGIN TRY
    BEGIN TRAN;
    EXEC @lock=sys.sp_getapplock @Resource='Farmacia_EF_ETL', @LockMode='Exclusive',
        @LockOwner='Transaction', @LockTimeout=0;
    IF @lock<0 THROW 51003, 'Ya existe una carga de laboratorio en curso.', 1;
    EXEC dbo.usp_ETL_Cargar_Todo @fecha_corte=@corte;
    IF EXISTS(SELECT detalle_id FROM dbo.FactVentas GROUP BY detalle_id HAVING COUNT_BIG(*)>1)
        THROW 51004, 'La carga duplicó detalles de venta.', 1;
    IF EXISTS(SELECT detalle_compra_id FROM dbo.FactCompras GROUP BY detalle_compra_id HAVING COUNT_BIG(*)>1)
        THROW 51005, 'La carga duplicó detalles de compra.', 1;
    IF EXISTS(SELECT lote_id FROM dbo.FactInventarioLotes WHERE tiempo_key=@tk GROUP BY lote_id HAVING COUNT_BIG(*)>1)
        THROW 51006, 'La carga duplicó lotes en el corte.', 1;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK;
    THROW;
END CATCH;

SELECT proceso,filas,DATEDIFF(millisecond,inicio,fin) AS duracion_log_ms
FROM dbo.EtlLog WHERE log_id>@log_anterior
ORDER BY log_id;

SELECT 'Ventas' AS proceso,COUNT_BIG(*) AS filas,SUM(CONVERT(bigint,cantidad)) AS unidades,
       SUM(CONVERT(decimal(19,2),importe)) AS importe,
       CONVERT(varchar(64),HASHBYTES('SHA2_256',STRING_AGG(CONVERT(nvarchar(max),
         CONCAT(detalle_id,':',venta_id,':',tiempo_key,':',cantidad,':',importe,':',costo,':',utilidad)),N'|')
         WITHIN GROUP (ORDER BY detalle_id)),2) AS sha_negocio
FROM dbo.FactVentas
UNION ALL
SELECT 'Compras',COUNT_BIG(*),SUM(CONVERT(bigint,cantidad)),SUM(CONVERT(decimal(19,2),importe)),
       CONVERT(varchar(64),HASHBYTES('SHA2_256',STRING_AGG(CONVERT(nvarchar(max),
         CONCAT(detalle_compra_id,':',compra_id,':',tiempo_key,':',cantidad,':',importe)),N'|')
         WITHIN GROUP (ORDER BY detalle_compra_id)),2)
FROM dbo.FactCompras
UNION ALL
SELECT 'Inventario',COUNT_BIG(*),SUM(CONVERT(bigint,stock_lote)),SUM(CONVERT(decimal(19,2),valor_stock_costo)),
       CONVERT(varchar(64),HASHBYTES('SHA2_256',STRING_AGG(CONVERT(nvarchar(max),
         CONCAT(lote_id,':',stock_lote,':',valor_stock_costo,':',valor_stock_venta)),N'|')
         WITHIN GROUP (ORDER BY lote_id)),2)
FROM dbo.FactInventarioLotes WHERE tiempo_key=@tk;
