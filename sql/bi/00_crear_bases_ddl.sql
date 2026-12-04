:ON ERROR EXIT
-- Instancia aislada recomendada: (localdb)\FarmaciaEF2025.
-- Las bases del respaldo permanecen intactas.
IF CONVERT(int,SERVERPROPERTY('IsLocalDB'))<>1
    THROW 51011, 'Seleccione la instancia LocalDB aislada.', 1;
IF DB_ID(N'Farmacia_EF_DDL_Origen_V2') IS NOT NULL OR DB_ID(N'Farmacia_EF_DDL_DM_V2') IS NOT NULL
    THROW 51012, 'Una base de ensayo ya existe. Este script no sobrescribe bases.', 1;
GO
CREATE DATABASE [Farmacia_EF_DDL_Origen_V2];
GO
CREATE DATABASE [Farmacia_EF_DDL_DM_V2];
GO

