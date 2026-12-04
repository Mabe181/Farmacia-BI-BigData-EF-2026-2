# Definición del reporte Power BI

La revisión del PBIX confirmó conexión Live a SSAS multidimensional, dos páginas, cinco visuales y ausencia de DataModel embebido. Report/ contiene las definiciones y el tema, sin la conexión personal de origen ni SecurityBindings. inventario_visual.json describe los roles y campos. Se intercambiaron Indicador y Objetivo en el JSON del KPI.

El reporte Live se abrió en Power BI Desktop 2.160.1151.0 contra `localhost\EFBI2025`, catálogo `Cubo_Farmacia_EF`, cubo `DM Farmacia`. La página **Conciliación de ventas** contiene tres tablas con la misma medida. Las ventanas del 1 al 8 de octubre filtran por valores ISO del atributo `Fecha` expuesto por SSAS. Los tres importes se cotejaron con SQL Server y SSAS. La captura y el CSV están en el [cierre v3](../../evidencias/bi/cierre_v3/). La carpeta local de entrega incluye el PBIX Live. El repositorio contiene la definición de los visuales.
