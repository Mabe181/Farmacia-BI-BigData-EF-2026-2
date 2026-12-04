# Modelo SSAS recuperado

Modelo multidimensional con ocho dimensiones de negocio, tres dimensiones derivadas de hechos y tres grupos de medidas. La copia elimina el servidor personal de origen y ajusta Ventas_Anio_Anterior y Crecimiento_YToY para mantener vacía una base ausente. El KPI usa la medida Importe - Fact Ventas. Los identificadores, precios unitarios y días al vencimiento definidos como sumas en el cubo original requieren revisión semántica antes de habilitarlos en reportes agregados.

`Cubo_Farmacia_EF` quedó desplegado y procesado en `localhost\EFBI2025`, en modo multidimensional. Su cuenta de servicio leyó `Farmacia_EF_SSIS`. Las consultas MDX del [cierre v3](../../evidencias/bi/cierre_v3/) registran el total general y las dos ventanas de octubre comparadas con SQL Server y Power BI Desktop.
