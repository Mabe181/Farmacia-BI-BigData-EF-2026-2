# Paquete SSIS recuperado

La copia fuente conserva cuatro flujos de dimensiones y seis tareas SQL. Package.dtsx tiene conexiones integradas a Farmacia_DB, en solo lectura, y Farmacia_EF_SSIS, destino de prueba de EFBI2025. El proyecto tiene como destino SQL Server 2025.

El runtime de servidor DTExec 17.0.1000.7 ejecutó dos corridas con código 0. En ambas quedaron 8 709 líneas de ventas por S/ 160 796,96. Compras e inventario se cargaron con los procedimientos SQL complementarios. Consulte los [extractos de DTExec y sus resultados](../../evidencias/bi/cierre_v3/).
