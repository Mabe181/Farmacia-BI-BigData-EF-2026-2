# Checklist del Examen Final · cierre BI v3

| Requisito | Estado | Evidencia o brecha |
| --- | --- | --- |
| Originales y T2 | Verificado | ZIP recuperado con 59 archivos, huellas y 41 páginas T2 preservadas. El grupo informó que no entregó informe en el parcial. |
| NRC y grupo | Verificado | NRC 21432 y Grupo 7 según la captura parcial del aula. |
| Restaurar SQL Server | Verificado | LocalDB corresponde a v2. En v3, EFBI2025 registró VERIFYONLY y DBCC CHECKDB sin errores reportados, origen de solo lectura y Data Mart de prueba escribible. |
| DDL origen y Data Mart | Ejecutado | 13 y 12 tablas, respectivamente; recreación de restricciones, tipos tabla y módulos en dos bases vacías. |
| BI-EXP-01 conciliación | Ejecutado | 8 709 ventas conciliadas en el respaldo. Compras e inventario inicialmente vacíos, conciliados tras el ETL SQL en copia: 825 y 346 filas. |
| BI-EXP-02 automatización | Verificado | Se conservan las corridas SQL programadas. Las dos ejecuciones nativas de DTExec 17 salieron con código 0 y mantuvieron los importes de ventas. |
| BI-EXP-03 SQL, SSAS y Power BI | Verificado | Cubo procesado y reporte conectado en vivo. Importes iguales en el total y en las dos ventanas de octubre. |
| Solución BI del laboratorio | Verificado | Motor, paquete SSIS, cubo multidimensional y reporte Live operativos en la instancia aislada. |
| ENAHO y Spark | Conservado | Notebook, gráficos y CSV ya validados. 337 690 filas, 95 576 pagadores, 7 controles y 21 tiempos; ejecución local. |
| Informes y RE6 | Verificado | DOCX y PDF. C6.1 cita pp. 67 y 71, C6.2 cita pp. 68–69 y 70–71, y C6.3 cita pp. 68–71 del informe. |
| Sustentación | Entregado | PPTX editable 16:9, guion de cuatro turnos y preguntas. |
| Privacidad y Git | Verificado | Fuentes saneadas y agregados en el repositorio privado. Excluidos respaldos, compilados, configuraciones personales y datos por cliente. |
| Aportes, firmas y validación docente | Pendiente de acreditación | Esta revisión no agrega porcentajes ni atribuciones individuales. |

## Verificación BI del 3 de diciembre de 2026

- SQL Server 2025 Enterprise Developer 17.0.1000.7 y SSAS 17.0.25.218 quedaron operativos en EFBI2025. VERIFYONLY y DBCC CHECKDB concluyeron sin errores reportados. El origen Farmacia_DB quedó en solo lectura y Farmacia_EF_SSIS se usó para las cargas del laboratorio.
- DTExec 17.0.1000.7 ejecutó dos veces el paquete nativo con código 0. Ambas corridas dejaron 8 709 líneas de ventas por S/ 160 796,96. Los procedimientos SQL complementarios cargaron 825 líneas de compra y 346 lotes con existencias positivas al 23 de octubre de 2026.
- El catálogo Cubo_Farmacia_EF se desplegó y quedó en estado Processed tras Process Full en modo multidimensional.
- Power BI Desktop 2.160.1151.0 abrió el reporte en modo Live conectado a DM Farmacia. Las dos tablas de ventana usan los ocho valores ISO de Fecha de cada año, tal como SSAS expone ese atributo al reporte.
- SQL Server, SSAS y Power BI coincidieron al céntimo en los tres casos. El total general fue S/ 160 796,96. Del 1 al 8 de octubre se verificaron S/ 4 291,18 en 2025 y S/ 2 636,72 en 2026. La conciliación utilizó la misma medida de ventas y todas las sucursales.

La evidencia de esta actualización está en [cierre BI v3](../evidencias/bi/cierre_v3/). Consulte la [guía de EFBI2025](../bi/Guia_EFBI2025.md) para repetir las pruebas.
