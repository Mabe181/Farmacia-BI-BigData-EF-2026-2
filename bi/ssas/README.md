# Modelo SSAS recuperado

Modelo multidimensional con ocho dimensiones de negocio, tres dimensiones derivadas de hechos y tres grupos de medidas. La copia elimina el servidor personal de origen y ajusta Ventas_Anio_Anterior y Crecimiento_YToY para mantener vacía una base ausente. El KPI usa la medida Importe - Fact Ventas. Los identificadores, precios unitarios y días al vencimiento definidos como sumas en el cubo original requieren revisión semántica antes de habilitarlos en reportes agregados.

Comparar_KPI.mdx y sql/bi/30_referencia_kpi.sql establecen el cotejo. El servidor local requerido no fue detectado. El modelo no se desplegó ni se procesó en esta revisión.
