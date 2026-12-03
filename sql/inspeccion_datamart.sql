-- Consulta de inventario y línea de base. Seleccionar el Data Mart autorizado en SSMS.
-- Solo lectura. Pendiente de ejecutar con el esquema recuperado.
SET NOCOUNT ON;

SELECT
    SCHEMA_NAME(t.schema_id) AS esquema,
    t.name AS tabla,
    c.column_id,
    c.name AS columna,
    TYPE_NAME(c.user_type_id) AS tipo,
    c.is_nullable
FROM sys.tables AS t
JOIN sys.columns AS c ON c.object_id = t.object_id
WHERE t.name IN (N'FactVentas', N'FactCompras', N'FactInventarioLotes')
ORDER BY esquema, tabla, c.column_id;

IF OBJECT_ID(N'dbo.FactVentas', N'U') IS NOT NULL
    EXEC sys.sp_executesql N'SELECT N''FactVentas'' AS tabla, COUNT_BIG(*) AS filas FROM dbo.FactVentas;';
IF OBJECT_ID(N'dbo.FactCompras', N'U') IS NOT NULL
    EXEC sys.sp_executesql N'SELECT N''FactCompras'' AS tabla, COUNT_BIG(*) AS filas FROM dbo.FactCompras;';
IF OBJECT_ID(N'dbo.FactInventarioLotes', N'U') IS NOT NULL
    EXEC sys.sp_executesql N'SELECT N''FactInventarioLotes'' AS tabla, COUNT_BIG(*) AS filas FROM dbo.FactInventarioLotes;';

-- Antes de adaptar la conciliación, cotejar corte, columnas de importe y claves naturales.
-- Conciliar agregados en SQL, MDX y Power BI con los mismos filtros de origen y Data Mart.
