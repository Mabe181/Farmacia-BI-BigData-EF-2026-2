:ON ERROR EXIT
-- Definiciones de Farmacia_DB, recuperadas de sys.* en SQL Server 2025.
-- Solo esquema. Ejecutar con sqlcmd después de 00_crear_bases_ddl.sql.
IF DB_NAME()<>N'Farmacia_EF_DDL_Origen_V2' OR EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0)
    THROW 51010, 'Seleccione la base de ensayo vacía Farmacia_EF_DDL_Origen_V2.', 1;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE [dbo].[Categorias] (
    [categoria_id] int IDENTITY(1,1) NOT NULL,
    [nombre] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [descripcion] nvarchar(250) COLLATE Modern_Spanish_CI_AS NULL
);
GO

CREATE TABLE [dbo].[Clientes] (
    [cliente_id] int IDENTITY(1,1) NOT NULL,
    [tipo_documento] varchar(3) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [numero_documento] varchar(15) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [nombres] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [apellidos] nvarchar(100) COLLATE Modern_Spanish_CI_AS NULL,
    [razon_social] nvarchar(150) COLLATE Modern_Spanish_CI_AS NULL,
    [telefono] varchar(20) COLLATE Modern_Spanish_CI_AS NULL,
    [email] varchar(120) COLLATE Modern_Spanish_CI_AS NULL,
    [direccion] nvarchar(200) COLLATE Modern_Spanish_CI_AS NULL,
    [sexo] char(1) COLLATE Modern_Spanish_CI_AS NULL,
    [fecha_nacimiento] date NULL,
    [fecha_registro] datetime2(0) NOT NULL CONSTRAINT [DF_Clientes_fecha] DEFAULT (sysdatetime())
);
GO

CREATE TABLE [dbo].[Compras] (
    [compra_id] int IDENTITY(1,1) NOT NULL,
    [proveedor_id] int NOT NULL,
    [sucursal_id] int NOT NULL,
    [empleado_id] int NOT NULL,
    [numero_documento] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [fecha] date NOT NULL CONSTRAINT [DF_Compras_fecha] DEFAULT (CONVERT([date],sysdatetime())),
    [subtotal] decimal(12,2) NOT NULL,
    [impuesto] decimal(12,2) NOT NULL,
    [total] decimal(12,2) NOT NULL,
    [estado] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL CONSTRAINT [DF_Compras_estado] DEFAULT ('Recibida')
);
GO

CREATE TABLE [dbo].[DetalleCompras] (
    [detalle_compra_id] int IDENTITY(1,1) NOT NULL,
    [compra_id] int NOT NULL,
    [producto_id] int NOT NULL,
    [lote_id] int NOT NULL,
    [cantidad] int NOT NULL,
    [precio_compra] decimal(10,2) NOT NULL,
    [subtotal] AS (CONVERT([decimal](12,2),[cantidad]*[precio_compra])) PERSISTED
);
GO

CREATE TABLE [dbo].[DetalleVentas] (
    [detalle_id] int IDENTITY(1,1) NOT NULL,
    [venta_id] int NOT NULL,
    [producto_id] int NOT NULL,
    [lote_id] int NOT NULL,
    [cantidad] int NOT NULL,
    [precio_unitario] decimal(10,2) NOT NULL,
    [subtotal] AS (CONVERT([decimal](12,2),[cantidad]*[precio_unitario])) PERSISTED
);
GO

CREATE TABLE [dbo].[Empleados] (
    [empleado_id] int IDENTITY(1,1) NOT NULL,
    [sucursal_id] int NOT NULL,
    [dni] char(8) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [nombres] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [apellidos] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [cargo] varchar(30) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [es_quimico_farmaceutico] bit NOT NULL CONSTRAINT [DF_Empleados_qf] DEFAULT ((0)),
    [colegiatura_cqfp] varchar(15) COLLATE Modern_Spanish_CI_AS NULL,
    [fecha_contratacion] date NOT NULL CONSTRAINT [DF_Empleados_contrato] DEFAULT (CONVERT([date],sysdatetime())),
    [activo] bit NOT NULL CONSTRAINT [DF_Empleados_activo] DEFAULT ((1))
);
GO

CREATE TABLE [dbo].[Lotes] (
    [lote_id] int IDENTITY(1,1) NOT NULL,
    [producto_id] int NOT NULL,
    [sucursal_id] int NOT NULL,
    [numero_lote] varchar(40) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [fecha_ingreso] date NOT NULL CONSTRAINT [DF_Lotes_ingreso] DEFAULT (CONVERT([date],sysdatetime())),
    [fecha_vencimiento] date NOT NULL,
    [stock_inicial] int NOT NULL,
    [stock_lote] int NOT NULL
);
GO

CREATE TABLE [dbo].[Medicos] (
    [medico_id] int IDENTITY(1,1) NOT NULL,
    [nombres] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [apellidos] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [colegiatura_cmp] varchar(10) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [especialidad] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [activo] bit NOT NULL CONSTRAINT [DF_Medicos_activo] DEFAULT ((1))
);
GO

CREATE TABLE [dbo].[Productos] (
    [producto_id] int IDENTITY(1,1) NOT NULL,
    [nombre_comercial] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [principio_activo] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [concentracion] nvarchar(50) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [forma_farmaceutica] nvarchar(50) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [registro_sanitario] varchar(30) COLLATE Modern_Spanish_CI_AS NULL,
    [codigo_barras] varchar(30) COLLATE Modern_Spanish_CI_AS NULL,
    [categoria_id] int NOT NULL,
    [proveedor_id] int NOT NULL,
    [precio_compra] decimal(10,2) NOT NULL,
    [precio_venta] decimal(10,2) NOT NULL,
    [stock_actual] int NOT NULL CONSTRAINT [DF_Productos_stock] DEFAULT ((0)),
    [stock_minimo] int NOT NULL CONSTRAINT [DF_Productos_stockmin] DEFAULT ((10)),
    [requiere_receta] bit NOT NULL CONSTRAINT [DF_Productos_receta] DEFAULT ((0)),
    [activo] bit NOT NULL CONSTRAINT [DF_Productos_activo] DEFAULT ((1))
);
GO

CREATE TABLE [dbo].[Proveedores] (
    [proveedor_id] int IDENTITY(1,1) NOT NULL,
    [razon_social] nvarchar(150) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [ruc] char(11) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [tipo] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [contacto] nvarchar(100) COLLATE Modern_Spanish_CI_AS NULL,
    [telefono] varchar(20) COLLATE Modern_Spanish_CI_AS NULL,
    [email] varchar(120) COLLATE Modern_Spanish_CI_AS NULL,
    [direccion] nvarchar(200) COLLATE Modern_Spanish_CI_AS NULL,
    [activo] bit NOT NULL CONSTRAINT [DF_Proveedores_activo] DEFAULT ((1))
);
GO

CREATE TABLE [dbo].[Recetas] (
    [receta_id] int IDENTITY(1,1) NOT NULL,
    [numero_receta] varchar(30) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [cliente_id] int NOT NULL,
    [medico_id] int NOT NULL,
    [fecha_emision] date NOT NULL,
    [diagnostico] nvarchar(150) COLLATE Modern_Spanish_CI_AS NULL
);
GO

CREATE TABLE [dbo].[Sucursales] (
    [sucursal_id] int IDENTITY(1,1) NOT NULL,
    [nombre] nvarchar(100) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [direccion] nvarchar(200) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [ciudad] nvarchar(80) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [telefono] varchar(20) COLLATE Modern_Spanish_CI_AS NULL,
    [activo] bit NOT NULL CONSTRAINT [DF_Sucursales_activo] DEFAULT ((1))
);
GO

CREATE TABLE [dbo].[Ventas] (
    [venta_id] int IDENTITY(1,1) NOT NULL,
    [sucursal_id] int NOT NULL,
    [cliente_id] int NOT NULL,
    [empleado_id] int NOT NULL,
    [quimico_id] int NULL,
    [fecha_hora] datetime2(0) NOT NULL CONSTRAINT [DF_Ventas_fecha] DEFAULT (sysdatetime()),
    [subtotal] decimal(12,2) NOT NULL,
    [impuesto] decimal(12,2) NOT NULL,
    [total] decimal(12,2) NOT NULL,
    [metodo_pago] varchar(20) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [receta_id] int NULL,
    [estado] varchar(12) COLLATE Modern_Spanish_CI_AS NOT NULL CONSTRAINT [DF_Ventas_estado] DEFAULT ('Completada')
);
GO

ALTER TABLE [dbo].[Categorias] ADD CONSTRAINT [PK_Categorias] PRIMARY KEY CLUSTERED ([categoria_id] ASC);
ALTER TABLE [dbo].[Categorias] ADD CONSTRAINT [UQ_Categorias_nombre] UNIQUE NONCLUSTERED ([nombre] ASC);
ALTER TABLE [dbo].[Clientes] ADD CONSTRAINT [PK_Clientes] PRIMARY KEY CLUSTERED ([cliente_id] ASC);
ALTER TABLE [dbo].[Clientes] ADD CONSTRAINT [UQ_Clientes_documento] UNIQUE NONCLUSTERED ([tipo_documento] ASC, [numero_documento] ASC);
CREATE NONCLUSTERED INDEX [IX_Compras_fecha] ON [dbo].[Compras] ([proveedor_id] ASC, [fecha] ASC) INCLUDE ([total]);
ALTER TABLE [dbo].[Compras] ADD CONSTRAINT [PK_Compras] PRIMARY KEY CLUSTERED ([compra_id] ASC);
ALTER TABLE [dbo].[Compras] ADD CONSTRAINT [UQ_Compras_documento] UNIQUE NONCLUSTERED ([proveedor_id] ASC, [numero_documento] ASC);
CREATE NONCLUSTERED INDEX [IX_DetCompra_compra] ON [dbo].[DetalleCompras] ([compra_id] ASC) INCLUDE ([producto_id], [cantidad]);
ALTER TABLE [dbo].[DetalleCompras] ADD CONSTRAINT [PK_DetalleCompras] PRIMARY KEY CLUSTERED ([detalle_compra_id] ASC);
ALTER TABLE [dbo].[DetalleCompras] ADD CONSTRAINT [UQ_DetCompra_lote] UNIQUE NONCLUSTERED ([lote_id] ASC);
CREATE NONCLUSTERED INDEX [IX_Detalle_lote] ON [dbo].[DetalleVentas] ([lote_id] ASC);
CREATE NONCLUSTERED INDEX [IX_Detalle_venta] ON [dbo].[DetalleVentas] ([venta_id] ASC) INCLUDE ([producto_id], [lote_id], [cantidad]);
ALTER TABLE [dbo].[DetalleVentas] ADD CONSTRAINT [PK_DetalleVentas] PRIMARY KEY CLUSTERED ([detalle_id] ASC);
ALTER TABLE [dbo].[DetalleVentas] ADD CONSTRAINT [UQ_Detalle_venta_lote] UNIQUE NONCLUSTERED ([venta_id] ASC, [lote_id] ASC);
ALTER TABLE [dbo].[Empleados] ADD CONSTRAINT [PK_Empleados] PRIMARY KEY CLUSTERED ([empleado_id] ASC);
ALTER TABLE [dbo].[Empleados] ADD CONSTRAINT [UQ_Empleados_dni] UNIQUE NONCLUSTERED ([dni] ASC);
CREATE NONCLUSTERED INDEX [IX_Lotes_FIFO] ON [dbo].[Lotes] ([producto_id] ASC, [sucursal_id] ASC, [fecha_vencimiento] ASC, [lote_id] ASC) INCLUDE ([stock_lote], [numero_lote]) WHERE ([stock_lote]>(0));
CREATE NONCLUSTERED INDEX [IX_Lotes_Vencimiento] ON [dbo].[Lotes] ([fecha_vencimiento] ASC) INCLUDE ([producto_id], [sucursal_id], [numero_lote], [stock_lote]) WHERE ([stock_lote]>(0));
ALTER TABLE [dbo].[Lotes] ADD CONSTRAINT [PK_Lotes] PRIMARY KEY CLUSTERED ([lote_id] ASC);
ALTER TABLE [dbo].[Lotes] ADD CONSTRAINT [UQ_Lotes_producto_sucursal_lote] UNIQUE NONCLUSTERED ([producto_id] ASC, [sucursal_id] ASC, [numero_lote] ASC);
ALTER TABLE [dbo].[Medicos] ADD CONSTRAINT [PK_Medicos] PRIMARY KEY CLUSTERED ([medico_id] ASC);
ALTER TABLE [dbo].[Medicos] ADD CONSTRAINT [UQ_Medicos_cmp] UNIQUE NONCLUSTERED ([colegiatura_cmp] ASC);
CREATE NONCLUSTERED INDEX [IX_Productos_categoria] ON [dbo].[Productos] ([categoria_id] ASC);
CREATE NONCLUSTERED INDEX [IX_Productos_proveedor] ON [dbo].[Productos] ([proveedor_id] ASC);
ALTER TABLE [dbo].[Productos] ADD CONSTRAINT [PK_Productos] PRIMARY KEY CLUSTERED ([producto_id] ASC);
CREATE UNIQUE NONCLUSTERED INDEX [UX_Productos_codigo_barras] ON [dbo].[Productos] ([codigo_barras] ASC) WHERE ([codigo_barras] IS NOT NULL);
CREATE UNIQUE NONCLUSTERED INDEX [UX_Productos_presentacion] ON [dbo].[Productos] ([nombre_comercial] ASC, [concentracion] ASC, [forma_farmaceutica] ASC, [proveedor_id] ASC);
ALTER TABLE [dbo].[Proveedores] ADD CONSTRAINT [PK_Proveedores] PRIMARY KEY CLUSTERED ([proveedor_id] ASC);
ALTER TABLE [dbo].[Proveedores] ADD CONSTRAINT [UQ_Proveedores_ruc] UNIQUE NONCLUSTERED ([ruc] ASC);
CREATE NONCLUSTERED INDEX [IX_Recetas_cliente] ON [dbo].[Recetas] ([cliente_id] ASC, [fecha_emision] ASC);
CREATE NONCLUSTERED INDEX [IX_Recetas_medico] ON [dbo].[Recetas] ([medico_id] ASC);
ALTER TABLE [dbo].[Recetas] ADD CONSTRAINT [PK_Recetas] PRIMARY KEY CLUSTERED ([receta_id] ASC);
ALTER TABLE [dbo].[Recetas] ADD CONSTRAINT [UQ_Recetas_numero] UNIQUE NONCLUSTERED ([numero_receta] ASC);
ALTER TABLE [dbo].[Sucursales] ADD CONSTRAINT [PK_Sucursales] PRIMARY KEY CLUSTERED ([sucursal_id] ASC);
ALTER TABLE [dbo].[Sucursales] ADD CONSTRAINT [UQ_Sucursales_nombre] UNIQUE NONCLUSTERED ([nombre] ASC);
CREATE NONCLUSTERED INDEX [IX_Ventas_cliente] ON [dbo].[Ventas] ([cliente_id] ASC);
CREATE NONCLUSTERED INDEX [IX_Ventas_fecha] ON [dbo].[Ventas] ([sucursal_id] ASC, [fecha_hora] ASC) INCLUDE ([total]);
CREATE NONCLUSTERED INDEX [IX_Ventas_receta] ON [dbo].[Ventas] ([receta_id] ASC) WHERE ([receta_id] IS NOT NULL);
ALTER TABLE [dbo].[Ventas] ADD CONSTRAINT [PK_Ventas] PRIMARY KEY CLUSTERED ([venta_id] ASC);
GO

ALTER TABLE [dbo].[Compras] WITH CHECK ADD CONSTRAINT [FK_Compras_Empleados] FOREIGN KEY ([empleado_id]) REFERENCES [dbo].[Empleados] ([empleado_id]);
ALTER TABLE [dbo].[Compras] WITH CHECK ADD CONSTRAINT [FK_Compras_Proveedores] FOREIGN KEY ([proveedor_id]) REFERENCES [dbo].[Proveedores] ([proveedor_id]);
ALTER TABLE [dbo].[Compras] WITH CHECK ADD CONSTRAINT [FK_Compras_Sucursales] FOREIGN KEY ([sucursal_id]) REFERENCES [dbo].[Sucursales] ([sucursal_id]);
ALTER TABLE [dbo].[DetalleCompras] WITH CHECK ADD CONSTRAINT [FK_DetCompra_Compras] FOREIGN KEY ([compra_id]) REFERENCES [dbo].[Compras] ([compra_id]) ON DELETE CASCADE;
ALTER TABLE [dbo].[DetalleCompras] WITH CHECK ADD CONSTRAINT [FK_DetCompra_Lotes] FOREIGN KEY ([lote_id]) REFERENCES [dbo].[Lotes] ([lote_id]);
ALTER TABLE [dbo].[DetalleCompras] WITH CHECK ADD CONSTRAINT [FK_DetCompra_Productos] FOREIGN KEY ([producto_id]) REFERENCES [dbo].[Productos] ([producto_id]);
ALTER TABLE [dbo].[DetalleVentas] WITH CHECK ADD CONSTRAINT [FK_Detalle_Lotes] FOREIGN KEY ([lote_id]) REFERENCES [dbo].[Lotes] ([lote_id]);
ALTER TABLE [dbo].[DetalleVentas] WITH CHECK ADD CONSTRAINT [FK_Detalle_Productos] FOREIGN KEY ([producto_id]) REFERENCES [dbo].[Productos] ([producto_id]);
ALTER TABLE [dbo].[DetalleVentas] WITH CHECK ADD CONSTRAINT [FK_Detalle_Ventas] FOREIGN KEY ([venta_id]) REFERENCES [dbo].[Ventas] ([venta_id]) ON DELETE CASCADE;
ALTER TABLE [dbo].[Empleados] WITH CHECK ADD CONSTRAINT [FK_Empleados_Sucursales] FOREIGN KEY ([sucursal_id]) REFERENCES [dbo].[Sucursales] ([sucursal_id]);
ALTER TABLE [dbo].[Lotes] WITH CHECK ADD CONSTRAINT [FK_Lotes_Productos] FOREIGN KEY ([producto_id]) REFERENCES [dbo].[Productos] ([producto_id]);
ALTER TABLE [dbo].[Lotes] WITH CHECK ADD CONSTRAINT [FK_Lotes_Sucursales] FOREIGN KEY ([sucursal_id]) REFERENCES [dbo].[Sucursales] ([sucursal_id]);
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [FK_Productos_Categorias] FOREIGN KEY ([categoria_id]) REFERENCES [dbo].[Categorias] ([categoria_id]) ON UPDATE CASCADE;
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [FK_Productos_Proveedores] FOREIGN KEY ([proveedor_id]) REFERENCES [dbo].[Proveedores] ([proveedor_id]) ON UPDATE CASCADE;
ALTER TABLE [dbo].[Recetas] WITH CHECK ADD CONSTRAINT [FK_Recetas_Clientes] FOREIGN KEY ([cliente_id]) REFERENCES [dbo].[Clientes] ([cliente_id]);
ALTER TABLE [dbo].[Recetas] WITH CHECK ADD CONSTRAINT [FK_Recetas_Medicos] FOREIGN KEY ([medico_id]) REFERENCES [dbo].[Medicos] ([medico_id]);
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [FK_Ventas_Clientes] FOREIGN KEY ([cliente_id]) REFERENCES [dbo].[Clientes] ([cliente_id]);
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [FK_Ventas_Empleados] FOREIGN KEY ([empleado_id]) REFERENCES [dbo].[Empleados] ([empleado_id]);
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [FK_Ventas_Quimico] FOREIGN KEY ([quimico_id]) REFERENCES [dbo].[Empleados] ([empleado_id]);
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [FK_Ventas_Recetas] FOREIGN KEY ([receta_id]) REFERENCES [dbo].[Recetas] ([receta_id]);
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [FK_Ventas_Sucursales] FOREIGN KEY ([sucursal_id]) REFERENCES [dbo].[Sucursales] ([sucursal_id]);
ALTER TABLE [dbo].[Clientes] WITH CHECK ADD CONSTRAINT [CK_Clientes_dni] CHECK ([tipo_documento]<>'DNI' OR NOT [numero_documento] like '%[^0-9]%' AND len([numero_documento])=(8));
ALTER TABLE [dbo].[Clientes] WITH CHECK ADD CONSTRAINT [CK_Clientes_nacimiento] CHECK ([fecha_nacimiento] IS NULL OR [fecha_nacimiento]>='1900-01-01');
ALTER TABLE [dbo].[Clientes] WITH CHECK ADD CONSTRAINT [CK_Clientes_ruc] CHECK ([tipo_documento]<>'RUC' OR NOT [numero_documento] like '%[^0-9]%' AND len([numero_documento])=(11));
ALTER TABLE [dbo].[Clientes] WITH CHECK ADD CONSTRAINT [CK_Clientes_sexo] CHECK ([sexo] IS NULL OR ([sexo]='F' OR [sexo]='M'));
ALTER TABLE [dbo].[Clientes] WITH CHECK ADD CONSTRAINT [CK_Clientes_tipo_doc] CHECK ([tipo_documento]='PAS' OR [tipo_documento]='CE' OR [tipo_documento]='RUC' OR [tipo_documento]='DNI');
ALTER TABLE [dbo].[Compras] WITH CHECK ADD CONSTRAINT [CK_Compras_estado] CHECK ([estado]='Anulada' OR [estado]='Recibida');
ALTER TABLE [dbo].[Compras] WITH CHECK ADD CONSTRAINT [CK_Compras_montos] CHECK ([subtotal]>(0) AND [impuesto]>=(0) AND [total]=([subtotal]+[impuesto]));
ALTER TABLE [dbo].[DetalleCompras] WITH CHECK ADD CONSTRAINT [CK_DetCompra_cantidad] CHECK ([cantidad]>(0));
ALTER TABLE [dbo].[DetalleCompras] WITH CHECK ADD CONSTRAINT [CK_DetCompra_precio] CHECK ([precio_compra]>(0));
ALTER TABLE [dbo].[DetalleVentas] WITH CHECK ADD CONSTRAINT [CK_Detalle_cantidad] CHECK ([cantidad]>(0));
ALTER TABLE [dbo].[DetalleVentas] WITH CHECK ADD CONSTRAINT [CK_Detalle_precio] CHECK ([precio_unitario]>(0));
ALTER TABLE [dbo].[Empleados] WITH CHECK ADD CONSTRAINT [CK_Empleados_cargo] CHECK ([cargo]='Administrador' OR [cargo]='Quimico Farmaceutico' OR [cargo]='Vendedor');
ALTER TABLE [dbo].[Empleados] WITH CHECK ADD CONSTRAINT [CK_Empleados_dni] CHECK (NOT [dni] like '%[^0-9]%');
ALTER TABLE [dbo].[Empleados] WITH CHECK ADD CONSTRAINT [CK_Empleados_qf] CHECK ([es_quimico_farmaceutico]=(0) OR [colegiatura_cqfp] IS NOT NULL);
ALTER TABLE [dbo].[Lotes] WITH CHECK ADD CONSTRAINT [CK_Lotes_fechas] CHECK ([fecha_vencimiento]>[fecha_ingreso]);
ALTER TABLE [dbo].[Lotes] WITH CHECK ADD CONSTRAINT [CK_Lotes_stock_inicial] CHECK ([stock_inicial]>(0));
ALTER TABLE [dbo].[Lotes] WITH CHECK ADD CONSTRAINT [CK_Lotes_stock_lote] CHECK ([stock_lote]>=(0) AND [stock_lote]<=[stock_inicial]);
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [CK_Productos_margen] CHECK ([precio_venta]>=[precio_compra]);
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [CK_Productos_precio_compra] CHECK ([precio_compra]>(0));
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [CK_Productos_precio_venta] CHECK ([precio_venta]>(0));
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [CK_Productos_stock_actual] CHECK ([stock_actual]>=(0));
ALTER TABLE [dbo].[Productos] WITH CHECK ADD CONSTRAINT [CK_Productos_stock_minimo] CHECK ([stock_minimo]>=(0));
ALTER TABLE [dbo].[Proveedores] WITH CHECK ADD CONSTRAINT [CK_Proveedores_ruc] CHECK (NOT [ruc] like '%[^0-9]%' AND len([ruc])=(11));
ALTER TABLE [dbo].[Proveedores] WITH CHECK ADD CONSTRAINT [CK_Proveedores_tipo] CHECK ([tipo]='Distribuidor' OR [tipo]='Laboratorio');
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [CK_Ventas_estado] CHECK ([estado]='Anulada' OR [estado]='Completada');
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [CK_Ventas_montos] CHECK ([subtotal]>(0) AND [impuesto]>=(0) AND [total]=([subtotal]+[impuesto]));
ALTER TABLE [dbo].[Ventas] WITH CHECK ADD CONSTRAINT [CK_Ventas_pago] CHECK ([metodo_pago]='Transferencia' OR [metodo_pago]='Billetera Digital' OR [metodo_pago]='Tarjeta' OR [metodo_pago]='Efectivo');
GO

CREATE TYPE [dbo].[TVP_ItemCompra] AS TABLE (
    [producto_id] int NOT NULL,
    [numero_lote] varchar(40) COLLATE Modern_Spanish_CI_AS NOT NULL,
    [fecha_vencimiento] date NOT NULL,
    [cantidad] int NOT NULL,
    [precio_compra] decimal(10,2) NOT NULL,
    PRIMARY KEY CLUSTERED ([producto_id] ASC, [numero_lote] ASC)
);
GO

CREATE TYPE [dbo].[TVP_ItemVenta] AS TABLE (
    [producto_id] int NOT NULL,
    [cantidad] int NOT NULL,
    PRIMARY KEY CLUSTERED ([producto_id] ASC)
);
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE   PROCEDURE dbo.sp_RegistrarCompra
    @proveedor_id     INT,
    @sucursal_id      INT,
    @empleado_id      INT,
    @numero_documento VARCHAR(20),
    @items            dbo.TVP_ItemCompra READONLY,
    @tasa_igv         DECIMAL(5,4) = 0.18,
    @compra_id        INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM @items)
            THROW 50011, 'La compra no contiene productos.', 1;

        IF EXISTS (SELECT 1 FROM @items i
                   LEFT JOIN dbo.Productos p ON p.producto_id = i.producto_id AND p.proveedor_id = @proveedor_id
                   WHERE p.producto_id IS NULL)
            THROW 50012, 'Hay productos inexistentes o que no pertenecen al proveedor indicado.', 1;

        IF EXISTS (SELECT 1 FROM @items WHERE fecha_vencimiento <= CAST(SYSDATETIME() AS DATE))
            THROW 50013, 'No se pueden ingresar lotes ya vencidos.', 1;

        BEGIN TRAN;

        DECLARE @subtotal DECIMAL(12,2) = (SELECT SUM(cantidad * precio_compra) FROM @items);
        DECLARE @impuesto DECIMAL(12,2) = ROUND(@subtotal * @tasa_igv, 2);

        INSERT INTO dbo.Compras (proveedor_id, sucursal_id, empleado_id, numero_documento, subtotal, impuesto, total)
        VALUES (@proveedor_id, @sucursal_id, @empleado_id, @numero_documento, @subtotal, @impuesto, @subtotal + @impuesto);
        SET @compra_id = SCOPE_IDENTITY();

        INSERT INTO dbo.Lotes (producto_id, sucursal_id, numero_lote, fecha_vencimiento, stock_inicial, stock_lote)
        SELECT producto_id, @sucursal_id, numero_lote, fecha_vencimiento, cantidad, cantidad
        FROM @items;

        INSERT INTO dbo.DetalleCompras (compra_id, producto_id, lote_id, cantidad, precio_compra)
        SELECT @compra_id, i.producto_id, l.lote_id, i.cantidad, i.precio_compra
        FROM @items i
        JOIN dbo.Lotes l ON l.producto_id = i.producto_id
                        AND l.sucursal_id = @sucursal_id
                        AND l.numero_lote = i.numero_lote;

        UPDATE p
           SET p.stock_actual = p.stock_actual + t.total
          FROM dbo.Productos p
          JOIN (SELECT producto_id, SUM(cantidad) AS total FROM @items GROUP BY producto_id) t
            ON t.producto_id = p.producto_id;

        COMMIT;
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
CREATE   PROCEDURE dbo.sp_RegistrarVenta
    @sucursal_id   INT,
    @cliente_id    INT,
    @empleado_id   INT,
    @metodo_pago   VARCHAR(20),
    @items         dbo.TVP_ItemVenta READONLY,
    @quimico_id    INT          = NULL,    
    @receta_id     INT          = NULL,    
    @tasa_igv      DECIMAL(5,4) = 0.18,
    @venta_id      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;               

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM @items)
            THROW 50001, 'La venta no contiene productos.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Empleados
                       WHERE empleado_id = @empleado_id AND sucursal_id = @sucursal_id AND activo = 1)
            THROW 50002, 'El empleado no existe, está inactivo o no pertenece a la sucursal.', 1;

        IF EXISTS (SELECT 1 FROM @items i
                   LEFT JOIN dbo.Productos p ON p.producto_id = i.producto_id AND p.activo = 1
                   WHERE p.producto_id IS NULL)
            THROW 50003, 'Hay productos inexistentes o inactivos en la venta.', 1;

        IF EXISTS (SELECT 1 FROM @items i
                   JOIN dbo.Productos p ON p.producto_id = i.producto_id
                   WHERE p.requiere_receta = 1)
        BEGIN
            IF @receta_id IS NULL OR NOT EXISTS (
                   SELECT 1 FROM dbo.Recetas
                   WHERE receta_id = @receta_id AND cliente_id = @cliente_id
                     AND fecha_emision >= DATEADD(DAY, -30, CAST(SYSDATETIME() AS DATE)))
                THROW 50004, 'Hay medicamentos con receta: se requiere una receta vigente (30 días) del mismo cliente.', 1;

            IF EXISTS (SELECT 1 FROM dbo.Ventas WHERE receta_id = @receta_id AND estado = 'Completada')
                THROW 50007, 'La receta ya fue utilizada en otra venta.', 1;

            IF @quimico_id IS NULL OR NOT EXISTS (
                   SELECT 1 FROM dbo.Empleados
                   WHERE empleado_id = @quimico_id AND es_quimico_farmaceutico = 1
                     AND activo = 1 AND sucursal_id = @sucursal_id)
                THROW 50005, 'Hay medicamentos con receta: se requiere un Químico Farmacéutico activo de la sucursal.', 1;
        END

        BEGIN TRAN;

        CREATE TABLE #Asignacion (
            producto_id     INT NOT NULL,
            lote_id         INT NOT NULL,
            cantidad        INT NOT NULL,
            precio_unitario DECIMAL(10,2) NOT NULL
        );

        ;WITH Disp AS (
            SELECT i.producto_id,
                   l.lote_id,
                   l.stock_lote,
                   i.cantidad AS requerida,
                   SUM(l.stock_lote) OVER (
                        PARTITION BY l.producto_id
                        ORDER BY l.fecha_vencimiento, l.lote_id
                        ROWS UNBOUNDED PRECEDING) AS acumulado
            FROM @items i
            JOIN dbo.Lotes l WITH (UPDLOCK, HOLDLOCK)
              ON l.producto_id = i.producto_id
             AND l.sucursal_id = @sucursal_id
             AND l.stock_lote  > 0
             AND l.fecha_vencimiento > CAST(SYSDATETIME() AS DATE)
        )
        INSERT INTO #Asignacion (producto_id, lote_id, cantidad, precio_unitario)
        SELECT d.producto_id,
               d.lote_id,
               CASE WHEN d.acumulado <= d.requerida
                    THEN d.stock_lote                                   
                    ELSE d.requerida - (d.acumulado - d.stock_lote)     
               END,
               p.precio_venta
        FROM Disp d
        JOIN dbo.Productos p ON p.producto_id = d.producto_id
        WHERE d.acumulado - d.stock_lote < d.requerida;                

        IF EXISTS (SELECT 1
                   FROM @items i
                   LEFT JOIN (SELECT producto_id, SUM(cantidad) AS asignado
                              FROM #Asignacion GROUP BY producto_id) a
                          ON a.producto_id = i.producto_id
                   WHERE ISNULL(a.asignado, 0) < i.cantidad)
            THROW 50006, 'Stock insuficiente (en lotes vigentes) para uno o más productos.', 1;

        DECLARE @subtotal DECIMAL(12,2), @impuesto DECIMAL(12,2);
        SELECT @subtotal = SUM(cantidad * precio_unitario) FROM #Asignacion;
        SET @impuesto = ROUND(@subtotal * @tasa_igv, 2);

        INSERT INTO dbo.Ventas (sucursal_id, cliente_id, empleado_id, quimico_id,
                                subtotal, impuesto, total, metodo_pago, receta_id)
        VALUES (@sucursal_id, @cliente_id, @empleado_id, @quimico_id,
                @subtotal, @impuesto, @subtotal + @impuesto, @metodo_pago, @receta_id);
        SET @venta_id = SCOPE_IDENTITY();

        INSERT INTO dbo.DetalleVentas (venta_id, producto_id, lote_id, cantidad, precio_unitario)
        SELECT @venta_id, producto_id, lote_id, cantidad, precio_unitario
        FROM #Asignacion;

        UPDATE l
           SET l.stock_lote = l.stock_lote - a.cantidad
          FROM dbo.Lotes l
          JOIN #Asignacion a ON a.lote_id = l.lote_id;

        UPDATE p
           SET p.stock_actual = p.stock_actual - t.total
          FROM dbo.Productos p
          JOIN (SELECT producto_id, SUM(cantidad) AS total
                FROM #Asignacion GROUP BY producto_id) t
            ON t.producto_id = p.producto_id;

        COMMIT;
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
CREATE   VIEW dbo.vw_AlertasInventario
AS

SELECT
    CASE WHEN l.fecha_vencimiento <= CAST(SYSDATETIME() AS DATE)
         THEN 'VENCIDO' ELSE 'PROXIMO_A_VENCER' END   AS tipo_alerta,
    s.nombre                                          AS sucursal,
    p.producto_id,
    p.nombre_comercial,
    p.principio_activo,
    p.concentracion,
    l.numero_lote,
    l.fecha_vencimiento,
    DATEDIFF(DAY, CAST(SYSDATETIME() AS DATE), l.fecha_vencimiento) AS dias_para_vencer,
    l.stock_lote                                      AS cantidad,
    p.stock_minimo
FROM dbo.Lotes l
JOIN dbo.Productos  p ON p.producto_id  = l.producto_id
JOIN dbo.Sucursales s ON s.sucursal_id  = l.sucursal_id
WHERE l.stock_lote > 0
  AND l.fecha_vencimiento <= DATEADD(DAY, 90, CAST(SYSDATETIME() AS DATE))

UNION ALL

SELECT
    'STOCK_CRITICO',
    CAST(NULL AS NVARCHAR(100)),
    p.producto_id,
    p.nombre_comercial,
    p.principio_activo,
    p.concentracion,
    CAST(NULL AS VARCHAR(40)),
    CAST(NULL AS DATE),
    CAST(NULL AS INT),
    p.stock_actual,
    p.stock_minimo
FROM dbo.Productos p
WHERE p.activo = 1
  AND p.stock_actual <= p.stock_minimo;
GO
