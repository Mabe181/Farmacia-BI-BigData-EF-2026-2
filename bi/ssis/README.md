# Paquete SSIS recuperado

La copia fuente conserva cuatro flujos de dimensiones y seis tareas SQL. Package.dtsx tiene conexiones integradas al origen de solo lectura Farmacia_DB y al destino exclusivo Farmacia_EF_SSIS de FarmaciaEF2025. Se eliminaron campos de credenciales y datos personales de conexión. El proyecto indica TargetServerVersion SQLServer2025.

DTExec 16 validó el paquete. En ejecución, el equipo no dispone de la edición de Integration Services necesaria fuera de SSDT. DTExec 17 de SSMS no cargó las tareas Execute SQL. La bitácora documenta los códigos. La prueba programada exitosa usó los procedimientos SQL recuperados en otra copia, Farmacia_EF_ETL.
