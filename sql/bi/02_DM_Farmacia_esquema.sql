:ON ERROR EXIT
-- Definiciones de DM_Farmacia, recuperadas de sys.* en SQL Server 2025.
-- Solo esquema. Ejecutar con sqlcmd después de 00_crear_bases_ddl.sql.
IF DB_NAME()<>N'Farmacia_EF_DDL_DM_V2' OR EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
    THROW 51010, 'Seleccione la base de ensayo vacía Farmacia_EF_DDL_DM_V2.', 1;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE [dbo].[DimCliente] (
    [cliente_key] int IDENTITY(1,1) NOT NULL,
    [cliente_id] int NOT NULL,
    [tipo_documento] varchar(3) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [numero_documento] varchar(15) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [nombre_completo] nvarchar(250) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [tipo_cliente] varchar(10) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [sexo] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [fecha_nacimiento] date NULL,
    [rango_edad] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL
);
GO

CREATE TABLE [dbo].[DimEmpleado] (
    [empleado_key] int IDENTITY(1,1) NOT NULL,
    [empleado_id] int NOT NULL,
    [nombre_completo] nvarchar(220) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [cargo] varchar(30) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [es_quimico_farmaceutico] bit NOT NULL,
    [activo] bit NOT NULL
);
GO

CREATE TABLE [dbo].[DimMedico] (
    [medico_key] int IDENTITY(1,1) NOT NULL,
    [medico_id] int NOT NULL,
    [nombre_completo] nvarchar(220) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [colegiatura_cmp] varchar(10) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [especialidad] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL
);
GO

CREATE TABLE [dbo].[DimMetodoPago] (
    [metodo_pago_key] int IDENTITY(1,1) NOT NULL,
    [metodo_pago] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL
);
GO

CREATE TABLE [dbo].[DimProducto] (
    [producto_key] int IDENTITY(1,1) NOT NULL,
    [producto_id] int NOT NULL,
    [nombre_comercial] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [principio_activo] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [concentracion] nvarchar(50) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [forma_farmaceutica] nvarchar(50) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [categoria] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [proveedor] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [requiere_receta] bit NOT NULL,
    [precio_compra] decimal(10,2) NOT NULL,
    [precio_venta] decimal(10,2) NOT NULL,
    [activo] bit NOT NULL
);
GO

CREATE TABLE [dbo].[DimProveedor] (
    [proveedor_key] int IDENTITY(1,1) NOT NULL,
    [proveedor_id] int NOT NULL,
    [razon_social] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [tipo] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL
);
GO

CREATE TABLE [dbo].[DimSucursal] (
    [sucursal_key] int IDENTITY(1,1) NOT NULL,
    [sucursal_id] int NOT NULL,
    [nombre] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [ciudad] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL
);
GO

CREATE TABLE [dbo].[DimTiempo] (
    [tiempo_key] int NOT NULL,
    [fecha] date NOT NULL,
    [anio] smallint NOT NULL,
    [trimestre] tinyint NOT NULL,
    [mes] tinyint NOT NULL,
    [nombre_mes] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [anio_mes] char(7) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [dia] tinyint NOT NULL,
    [dia_semana] tinyint NOT NULL,
    [nombre_dia] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [es_fin_semana] bit NOT NULL
);
GO

CREATE TABLE [dbo].[EtlLog] (
    [log_id] int IDENTITY(1,1) NOT NULL,
    [proceso] varchar(60) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [filas] int NOT NULL,
    [inicio] datetime2(0) NOT NULL,
    [fin] datetime2(0) NOT NULL
);
GO

CREATE TABLE [dbo].[FactCompras] (
    [fact_compra_id] bigint IDENTITY(1,1) NOT NULL,
    [tiempo_key] int NOT NULL,
    [producto_key] int NOT NULL,
    [proveedor_key] int NOT NULL,
    [sucursal_key] int NOT NULL,
    [compra_id] int NOT NULL,
    [numero_documento] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [detalle_compra_id] int NOT NULL,
    [cantidad] int NOT NULL,
    [costo_unitario] decimal(10,2) NOT NULL,
    [importe] decimal(12,2) NOT NULL
);
GO

CREATE TABLE [dbo].[FactInventarioLotes] (
    [tiempo_key] int NOT NULL,
    [lote_id] int NOT NULL,
    [producto_key] int NOT NULL,
    [sucursal_key] int NOT NULL,
    [numero_lote] varchar(40) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [fecha_vencimiento] date NOT NULL,
    [dias_para_vencer] int NOT NULL,
    [estado_vencimiento] varchar(25) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [stock_lote] int NOT NULL,
    [costo_unitario] decimal(10,2) NOT NULL,
    [valor_stock_costo] decimal(14,2) NOT NULL,
    [valor_stock_venta] decimal(14,2) NOT NULL
);
GO

CREATE TABLE [dbo].[FactVentas] (
    [fact_venta_id] bigint IDENTITY(1,1) NOT NULL,
    [tiempo_key] int NOT NULL,
    [hora] tinyint NOT NULL,
    [producto_key] int NOT NULL,
    [cliente_key] int NOT NULL,
    [empleado_key] int NOT NULL,
    [sucursal_key] int NOT NULL,
    [medico_key] int NOT NULL,
    [metodo_pago_key] int NOT NULL,
    [venta_id] int NOT NULL,
    [detalle_id] int NOT NULL,
    [con_receta] bit NOT NULL,
    [cantidad] int NOT NULL,
    [precio_unitario] decimal(10,2) NOT NULL,
    [importe] decimal(12,2) NOT NULL,
    [costo] decimal(12,2) NOT NULL,
    [utilidad] decimal(12,2) NOT NULL
);
GO

ALTER TABLE [dbo].[DimCliente] ADD CONSTRAINT [PK_DimCliente] PRIMARY KEY CLUSTERED ([cliente_key] ASC);
ALTER TABLE [dbo].[DimCliente] ADD CONSTRAINT [UQ_DimCliente_id] UNIQUE NONCLUSTERED ([cliente_id] ASC);
ALTER TABLE [dbo].[DimEmpleado] ADD CONSTRAINT [PK_DimEmpleado] PRIMARY KEY CLUSTERED ([empleado_key] ASC);
ALTER TABLE [dbo].[DimEmpleado] ADD CONSTRAINT [UQ_DimEmpleado_id] UNIQUE NONCLUSTERED ([empleado_id] ASC);
ALTER TABLE [dbo].[DimMedico] ADD CONSTRAINT [PK_DimMedico] PRIMARY KEY CLUSTERED ([medico_key] ASC);
ALTER TABLE [dbo].[DimMedico] ADD CONSTRAINT [UQ_DimMedico_id] UNIQUE NONCLUSTERED ([medico_id] ASC);
ALTER TABLE [dbo].[DimMetodoPago] ADD CONSTRAINT [PK_DimMetodoPago] PRIMARY KEY CLUSTERED ([metodo_pago_key] ASC);
ALTER TABLE [dbo].[DimMetodoPago] ADD CONSTRAINT [UQ_DimMetodoPago] UNIQUE NONCLUSTERED ([metodo_pago] ASC);
ALTER TABLE [dbo].[DimProducto] ADD CONSTRAINT [PK_DimProducto] PRIMARY KEY CLUSTERED ([producto_key] ASC);
ALTER TABLE [dbo].[DimProducto] ADD CONSTRAINT [UQ_DimProducto_id] UNIQUE NONCLUSTERED ([producto_id] ASC);
ALTER TABLE [dbo].[DimProveedor] ADD CONSTRAINT [PK_DimProveedor] PRIMARY KEY CLUSTERED ([proveedor_key] ASC);
ALTER TABLE [dbo].[DimProveedor] ADD CONSTRAINT [UQ_DimProveedor_id] UNIQUE NONCLUSTERED ([proveedor_id] ASC);
ALTER TABLE [dbo].[DimSucursal] ADD CONSTRAINT [PK_DimSucursal] PRIMARY KEY CLUSTERED ([sucursal_key] ASC);
ALTER TABLE [dbo].[DimSucursal] ADD CONSTRAINT [UQ_DimSucursal_id] UNIQUE NONCLUSTERED ([sucursal_id] ASC);
ALTER TABLE [dbo].[DimTiempo] ADD CONSTRAINT [PK_DimTiempo] PRIMARY KEY CLUSTERED ([tiempo_key] ASC);
ALTER TABLE [dbo].[DimTiempo] ADD CONSTRAINT [UQ_DimTiempo_fecha] UNIQUE NONCLUSTERED ([fecha] ASC);
ALTER TABLE [dbo].[EtlLog] ADD CONSTRAINT [PK_EtlLog] PRIMARY KEY CLUSTERED ([log_id] ASC);
CREATE NONCLUSTERED INDEX [IX_FC_proveedor] ON [dbo].[FactCompras] ([proveedor_key] ASC) INCLUDE ([importe]);
CREATE NONCLUSTERED INDEX [IX_FC_tiempo] ON [dbo].[FactCompras] ([tiempo_key] ASC) INCLUDE ([importe], [cantidad]);
ALTER TABLE [dbo].[FactCompras] ADD CONSTRAINT [PK_FactCompras] PRIMARY KEY CLUSTERED ([fact_compra_id] ASC);
ALTER TABLE [dbo].[FactCompras] ADD CONSTRAINT [UQ_FC_detalle] UNIQUE NONCLUSTERED ([detalle_compra_id] ASC);
ALTER TABLE [dbo].[FactInventarioLotes] ADD CONSTRAINT [PK_FactInventarioLotes] PRIMARY KEY CLUSTERED ([tiempo_key] ASC, [lote_id] ASC);
CREATE NONCLUSTERED INDEX [IX_FV_cliente] ON [dbo].[FactVentas] ([cliente_key] ASC) INCLUDE ([importe], [venta_id]);
CREATE NONCLUSTERED INDEX [IX_FV_producto] ON [dbo].[FactVentas] ([producto_key] ASC) INCLUDE ([importe], [utilidad], [cantidad]);
CREATE NONCLUSTERED INDEX [IX_FV_tiempo] ON [dbo].[FactVentas] ([tiempo_key] ASC) INCLUDE ([importe], [utilidad], [cantidad]);
CREATE NONCLUSTERED INDEX [IX_FV_venta] ON [dbo].[FactVentas] ([venta_id] ASC) INCLUDE ([importe]);
ALTER TABLE [dbo].[FactVentas] ADD CONSTRAINT [PK_FactVentas] PRIMARY KEY CLUSTERED ([fact_venta_id] ASC);
ALTER TABLE [dbo].[FactVentas] ADD CONSTRAINT [UQ_FV_detalle] UNIQUE NONCLUSTERED ([detalle_id] ASC);
GO

ALTER TABLE [dbo].[FactCompras] WITH CHECK ADD CONSTRAINT [FK_FC_Producto] FOREIGN KEY ([producto_key]) REFERENCES [dbo].[DimProducto] ([producto_key]);
ALTER TABLE [dbo].[FactCompras] WITH CHECK ADD CONSTRAINT [FK_FC_Proveedor] FOREIGN KEY ([proveedor_key]) REFERENCES [dbo].[DimProveedor] ([proveedor_key]);
ALTER TABLE [dbo].[FactCompras] WITH CHECK ADD CONSTRAINT [FK_FC_Sucursal] FOREIGN KEY ([sucursal_key]) REFERENCES [dbo].[DimSucursal] ([sucursal_key]);
ALTER TABLE [dbo].[FactCompras] WITH CHECK ADD CONSTRAINT [FK_FC_Tiempo] FOREIGN KEY ([tiempo_key]) REFERENCES [dbo].[DimTiempo] ([tiempo_key]);
ALTER TABLE [dbo].[FactInventarioLotes] WITH CHECK ADD CONSTRAINT [FK_FI_Producto] FOREIGN KEY ([producto_key]) REFERENCES [dbo].[DimProducto] ([producto_key]);
ALTER TABLE [dbo].[FactInventarioLotes] WITH CHECK ADD CONSTRAINT [FK_FI_Sucursal] FOREIGN KEY ([sucursal_key]) REFERENCES [dbo].[DimSucursal] ([sucursal_key]);
ALTER TABLE [dbo].[FactInventarioLotes] WITH CHECK ADD CONSTRAINT [FK_FI_Tiempo] FOREIGN KEY ([tiempo_key]) REFERENCES [dbo].[DimTiempo] ([tiempo_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Cliente] FOREIGN KEY ([cliente_key]) REFERENCES [dbo].[DimCliente] ([cliente_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Empleado] FOREIGN KEY ([empleado_key]) REFERENCES [dbo].[DimEmpleado] ([empleado_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Medico] FOREIGN KEY ([medico_key]) REFERENCES [dbo].[DimMedico] ([medico_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_MetodoPago] FOREIGN KEY ([metodo_pago_key]) REFERENCES [dbo].[DimMetodoPago] ([metodo_pago_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Producto] FOREIGN KEY ([producto_key]) REFERENCES [dbo].[DimProducto] ([producto_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Sucursal] FOREIGN KEY ([sucursal_key]) REFERENCES [dbo].[DimSucursal] ([sucursal_key]);
ALTER TABLE [dbo].[FactVentas] WITH CHECK ADD CONSTRAINT [FK_FV_Tiempo] FOREIGN KEY ([tiempo_key]) REFERENCES [dbo].[DimTiempo] ([tiempo_key]);
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_DimTiempo
    @desde DATE = '2025-01-01',
    @hasta DATE = '2028-12-31'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ini DATETIME2(0) = SYSDATETIME(), @n INT;

    ;WITH Fechas AS (
        SELECT @desde AS fecha
        UNION ALL
        SELECT DATEADD(DAY, 1, fecha) FROM Fechas WHERE fecha < @hasta
    ), Dias AS (
        SELECT fecha,
               (DATEDIFF(DAY, '19000101', fecha) % 7) + 1 AS dia_semana,   -- 1900-01-01 fue lunes (independiente de DATEFIRST)
               MONTH(fecha) AS mes
        FROM Fechas
    )
    INSERT INTO dbo.DimTiempo (tiempo_key, fecha, anio, trimestre, mes, nombre_mes, anio_mes, dia, dia_semana, nombre_dia, es_fin_semana)
    SELECT CONVERT(INT, CONVERT(CHAR(8), f.fecha, 112)),
           f.fecha,
           YEAR(f.fecha),
           DATEPART(QUARTER, f.fecha),
           f.mes,
           CHOOSE(f.mes,'Enero','Febrero','Marzo','Abril','Mayo','Junio','Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
           CONVERT(CHAR(7), f.fecha, 120),
           DAY(f.fecha),
           f.dia_semana,
           CHOOSE(f.dia_semana,'Lunes','Martes','Miercoles','Jueves','Viernes','Sabado','Domingo'),
           CASE WHEN f.dia_semana >= 6 THEN 1 ELSE 0 END
    FROM Dias f
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DimTiempo t WHERE t.fecha = f.fecha)
    OPTION (MAXRECURSION 0);
    SET @n = @@ROWCOUNT;

    INSERT INTO dbo.EtlLog (proceso, filas, inicio, fin) VALUES ('DimTiempo', @n, @ini, SYSDATETIME());
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_Dimensiones
    @fecha_corte DATE = NULL            
AS
BEGIN
    SET NOCOUNT ON;
    SET @fecha_corte = ISNULL(@fecha_corte, CAST(SYSDATETIME() AS DATE));
    DECLARE @ini DATETIME2(0), @n INT;
    DECLARE @hoy_int INT = CONVERT(INT, CONVERT(CHAR(8), @fecha_corte, 112));

    SET @ini = SYSDATETIME();
    MERGE dbo.DimProducto AS t
    USING (SELECT p.producto_id, p.nombre_comercial, p.principio_activo, p.concentracion, p.forma_farmaceutica,
                  c.nombre AS categoria, pr.razon_social AS proveedor, p.requiere_receta,
                  p.precio_compra, p.precio_venta, p.activo
           FROM Farmacia_DB.dbo.Productos p
           JOIN Farmacia_DB.dbo.Categorias  c  ON c.categoria_id = p.categoria_id
           JOIN Farmacia_DB.dbo.Proveedores pr ON pr.proveedor_id = p.proveedor_id) AS s
       ON t.producto_id = s.producto_id
    WHEN MATCHED THEN UPDATE SET
         t.nombre_comercial = s.nombre_comercial, t.principio_activo = s.principio_activo, t.concentracion = s.concentracion,
         t.forma_farmaceutica = s.forma_farmaceutica, t.categoria = s.categoria, t.proveedor = s.proveedor,
         t.requiere_receta = s.requiere_receta, t.precio_compra = s.precio_compra, t.precio_venta = s.precio_venta, t.activo = s.activo
    WHEN NOT MATCHED THEN INSERT
         (producto_id, nombre_comercial, principio_activo, concentracion, forma_farmaceutica, categoria, proveedor,
          requiere_receta, precio_compra, precio_venta, activo)
         VALUES (s.producto_id, s.nombre_comercial, s.principio_activo, s.concentracion, s.forma_farmaceutica, s.categoria, s.proveedor,
          s.requiere_receta, s.precio_compra, s.precio_venta, s.activo);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimProducto', @n, @ini, SYSDATETIME());

    SET @ini = SYSDATETIME();
    MERGE dbo.DimCliente AS t
    USING (SELECT c.cliente_id, c.tipo_documento, c.numero_documento,
                  CASE WHEN c.apellidos IS NULL THEN ISNULL(c.razon_social, c.nombres)
                       ELSE c.nombres + N' ' + c.apellidos END AS nombre_completo,
                  CASE WHEN c.numero_documento = '00000000' THEN 'Generico'
                       WHEN c.tipo_documento = 'RUC' THEN 'Empresa' ELSE 'Persona' END AS tipo_cliente,
                  CASE c.sexo WHEN 'M' THEN 'Masculino' WHEN 'F' THEN 'Femenino' ELSE 'No aplica' END AS sexo,
                  c.fecha_nacimiento,
                  CASE WHEN c.fecha_nacimiento IS NULL THEN 'No aplica'
                       ELSE CASE
                            WHEN (@hoy_int - CONVERT(INT, CONVERT(CHAR(8), c.fecha_nacimiento, 112))) / 10000 < 18 THEN '0-17'
                            WHEN (@hoy_int - CONVERT(INT, CONVERT(CHAR(8), c.fecha_nacimiento, 112))) / 10000 < 30 THEN '18-29'
                            WHEN (@hoy_int - CONVERT(INT, CONVERT(CHAR(8), c.fecha_nacimiento, 112))) / 10000 < 45 THEN '30-44'
                            WHEN (@hoy_int - CONVERT(INT, CONVERT(CHAR(8), c.fecha_nacimiento, 112))) / 10000 < 60 THEN '45-59'
                            ELSE '60+' END
                  END AS rango_edad
           FROM Farmacia_DB.dbo.Clientes c) AS s
       ON t.cliente_id = s.cliente_id
    WHEN MATCHED THEN UPDATE SET
         t.tipo_documento = s.tipo_documento, t.numero_documento = s.numero_documento, t.nombre_completo = s.nombre_completo,
         t.tipo_cliente = s.tipo_cliente, t.sexo = s.sexo, t.fecha_nacimiento = s.fecha_nacimiento, t.rango_edad = s.rango_edad
    WHEN NOT MATCHED THEN INSERT
         (cliente_id, tipo_documento, numero_documento, nombre_completo, tipo_cliente, sexo, fecha_nacimiento, rango_edad)
         VALUES (s.cliente_id, s.tipo_documento, s.numero_documento, s.nombre_completo, s.tipo_cliente, s.sexo, s.fecha_nacimiento, s.rango_edad);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimCliente', @n, @ini, SYSDATETIME());

    -- Empleado
    SET @ini = SYSDATETIME();
    MERGE dbo.DimEmpleado AS t
    USING (SELECT empleado_id, nombres + N' ' + apellidos AS nombre_completo, cargo, es_quimico_farmaceutico, activo
           FROM Farmacia_DB.dbo.Empleados) AS s
       ON t.empleado_id = s.empleado_id
    WHEN MATCHED THEN UPDATE SET t.nombre_completo = s.nombre_completo, t.cargo = s.cargo,
         t.es_quimico_farmaceutico = s.es_quimico_farmaceutico, t.activo = s.activo
    WHEN NOT MATCHED THEN INSERT (empleado_id, nombre_completo, cargo, es_quimico_farmaceutico, activo)
         VALUES (s.empleado_id, s.nombre_completo, s.cargo, s.es_quimico_farmaceutico, s.activo);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimEmpleado', @n, @ini, SYSDATETIME());

    -- Sucursal
    SET @ini = SYSDATETIME();
    MERGE dbo.DimSucursal AS t
    USING (SELECT sucursal_id, nombre, ciudad FROM Farmacia_DB.dbo.Sucursales) AS s
       ON t.sucursal_id = s.sucursal_id
    WHEN MATCHED THEN UPDATE SET t.nombre = s.nombre, t.ciudad = s.ciudad
    WHEN NOT MATCHED THEN INSERT (sucursal_id, nombre, ciudad) VALUES (s.sucursal_id, s.nombre, s.ciudad);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimSucursal', @n, @ini, SYSDATETIME());

    -- Proveedor
    SET @ini = SYSDATETIME();
    MERGE dbo.DimProveedor AS t
    USING (SELECT proveedor_id, razon_social, tipo FROM Farmacia_DB.dbo.Proveedores) AS s
       ON t.proveedor_id = s.proveedor_id
    WHEN MATCHED THEN UPDATE SET t.razon_social = s.razon_social, t.tipo = s.tipo
    WHEN NOT MATCHED THEN INSERT (proveedor_id, razon_social, tipo) VALUES (s.proveedor_id, s.razon_social, s.tipo);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimProveedor', @n, @ini, SYSDATETIME());

    SET @ini = SYSDATETIME();
    MERGE dbo.DimMedico AS t
    USING (SELECT medico_id, nombres + N' ' + apellidos AS nombre_completo, colegiatura_cmp, especialidad
           FROM Farmacia_DB.dbo.Medicos) AS s
       ON t.medico_id = s.medico_id
    WHEN MATCHED THEN UPDATE SET t.nombre_completo = s.nombre_completo, t.colegiatura_cmp = s.colegiatura_cmp, t.especialidad = s.especialidad
    WHEN NOT MATCHED THEN INSERT (medico_id, nombre_completo, colegiatura_cmp, especialidad)
         VALUES (s.medico_id, s.nombre_completo, s.colegiatura_cmp, s.especialidad);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimMedico', @n, @ini, SYSDATETIME());

    SET @ini = SYSDATETIME();
    INSERT INTO dbo.DimMetodoPago (metodo_pago)
    SELECT DISTINCT v.metodo_pago
    FROM Farmacia_DB.dbo.Ventas v
    WHERE NOT EXISTS (SELECT 1 FROM dbo.DimMetodoPago m WHERE m.metodo_pago = v.metodo_pago);
    SET @n = @@ROWCOUNT;
    INSERT INTO dbo.EtlLog VALUES ('DimMetodoPago', @n, @ini, SYSDATETIME());
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_FactVentas
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @ini DATETIME2(0) = SYSDATETIME(), @n INT;
    BEGIN TRY
        BEGIN TRAN;
        TRUNCATE TABLE dbo.FactVentas;

        INSERT INTO dbo.FactVentas
            (tiempo_key, hora, producto_key, cliente_key, empleado_key, sucursal_key, medico_key, metodo_pago_key,
             venta_id, detalle_id, con_receta, cantidad, precio_unitario, importe, costo, utilidad)
        SELECT CONVERT(INT, CONVERT(CHAR(8), v.fecha_hora, 112)),
               DATEPART(HOUR, v.fecha_hora),
               dp.producto_key, dc.cliente_key, de.empleado_key, ds.sucursal_key,
               ISNULL(dm.medico_key, 0),
               dmp.metodo_pago_key,
               v.venta_id, d.detalle_id,
               CASE WHEN v.receta_id IS NULL THEN 0 ELSE 1 END,
               d.cantidad, d.precio_unitario, d.subtotal,
               CONVERT(DECIMAL(12,2), d.cantidad * p.precio_compra),
               d.subtotal - CONVERT(DECIMAL(12,2), d.cantidad * p.precio_compra)
        FROM Farmacia_DB.dbo.DetalleVentas d
        JOIN Farmacia_DB.dbo.Ventas    v ON v.venta_id = d.venta_id AND v.estado = 'Completada'
        JOIN Farmacia_DB.dbo.Productos p ON p.producto_id = d.producto_id
        LEFT JOIN Farmacia_DB.dbo.Recetas r ON r.receta_id = v.receta_id
        JOIN dbo.DimProducto   dp  ON dp.producto_id   = d.producto_id
        JOIN dbo.DimCliente    dc  ON dc.cliente_id    = v.cliente_id
        JOIN dbo.DimEmpleado   de  ON de.empleado_id   = v.empleado_id
        JOIN dbo.DimSucursal   ds  ON ds.sucursal_id   = v.sucursal_id
        JOIN dbo.DimMetodoPago dmp ON dmp.metodo_pago  = v.metodo_pago
        LEFT JOIN dbo.DimMedico dm ON dm.medico_id     = r.medico_id;
        SET @n = @@ROWCOUNT;

        COMMIT;
        INSERT INTO dbo.EtlLog VALUES ('FactVentas', @n, @ini, SYSDATETIME());
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_FactCompras
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @ini DATETIME2(0) = SYSDATETIME(), @n INT;
    BEGIN TRY
        BEGIN TRAN;
        TRUNCATE TABLE dbo.FactCompras;

        INSERT INTO dbo.FactCompras
            (tiempo_key, producto_key, proveedor_key, sucursal_key, compra_id, numero_documento,
             detalle_compra_id, cantidad, costo_unitario, importe)
        SELECT CONVERT(INT, CONVERT(CHAR(8), c.fecha, 112)),
               dp.producto_key, dpr.proveedor_key, ds.sucursal_key,
               c.compra_id, c.numero_documento,
               d.detalle_compra_id, d.cantidad, d.precio_compra, d.subtotal
        FROM Farmacia_DB.dbo.DetalleCompras d
        JOIN Farmacia_DB.dbo.Compras c ON c.compra_id = d.compra_id AND c.estado = 'Recibida'
        JOIN dbo.DimProducto  dp  ON dp.producto_id  = d.producto_id
        JOIN dbo.DimProveedor dpr ON dpr.proveedor_id = c.proveedor_id
        JOIN dbo.DimSucursal  ds  ON ds.sucursal_id  = c.sucursal_id;
        SET @n = @@ROWCOUNT;

        COMMIT;
        INSERT INTO dbo.EtlLog VALUES ('FactCompras', @n, @ini, SYSDATETIME());
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_FactInventarioLotes
    @fecha_corte DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @fecha_corte = ISNULL(@fecha_corte, CAST(SYSDATETIME() AS DATE));
    DECLARE @ini DATETIME2(0) = SYSDATETIME(), @n INT;
    DECLARE @tk INT = CONVERT(INT, CONVERT(CHAR(8), @fecha_corte, 112));
    BEGIN TRY
        BEGIN TRAN;
        DELETE FROM dbo.FactInventarioLotes WHERE tiempo_key = @tk;     -- re-ejecutar el mismo día no duplica

        INSERT INTO dbo.FactInventarioLotes
            (tiempo_key, lote_id, producto_key, sucursal_key, numero_lote, fecha_vencimiento, dias_para_vencer,
             estado_vencimiento, stock_lote, costo_unitario, valor_stock_costo, valor_stock_venta)
        SELECT @tk, l.lote_id, dp.producto_key, ds.sucursal_key, l.numero_lote, l.fecha_vencimiento,
               DATEDIFF(DAY, @fecha_corte, l.fecha_vencimiento),
               CASE WHEN l.fecha_vencimiento <= @fecha_corte                       THEN 'Vencido'
                    WHEN l.fecha_vencimiento <= DATEADD(DAY, 90, @fecha_corte)     THEN 'Por vencer (90 dias)'
                    ELSE 'Vigente' END,
               l.stock_lote, p.precio_compra,
               CONVERT(DECIMAL(14,2), l.stock_lote * p.precio_compra),
               CONVERT(DECIMAL(14,2), l.stock_lote * p.precio_venta)
        FROM Farmacia_DB.dbo.Lotes l
        JOIN Farmacia_DB.dbo.Productos p ON p.producto_id = l.producto_id
        JOIN dbo.DimProducto dp ON dp.producto_id = l.producto_id
        JOIN dbo.DimSucursal ds ON ds.sucursal_id = l.sucursal_id
        WHERE l.stock_lote > 0;
        SET @n = @@ROWCOUNT;

        COMMIT;
        INSERT INTO dbo.EtlLog VALUES ('FactInventarioLotes', @n, @ini, SYSDATETIME());
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.usp_ETL_Cargar_Todo
    @fecha_corte DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.usp_ETL_DimTiempo;
    EXEC dbo.usp_ETL_Dimensiones        @fecha_corte = @fecha_corte;
    EXEC dbo.usp_ETL_FactVentas;
    EXEC dbo.usp_ETL_FactCompras;
    EXEC dbo.usp_ETL_FactInventarioLotes @fecha_corte = @fecha_corte;
END;
GO
