# Recuperación y verificación de BI

El material T2 se conserva en el informe final. La carpeta original incluye descripciones de proyectos y capturas, sin los archivos que permitan desplegar la solución. Las menciones históricas de una estructura verificada o retroalimentación figuran en su contexto. La evidencia de ejecución en el EF queda pendiente.

## Artefactos por recuperar

- Base operacional y Data Mart autorizados, con respaldos o DDL y script de carga. Registrar edición, versión, esquema, rango de datos y granularidad.
- Solución SSIS (.sln, .dtproj, .dtsx o .ispac), conexiones parametrizadas, catálogo y acceso a SQL Server Agent o programador equivalente.
- Proyecto SSAS (.dwproj y definiciones de dimensiones/cubo), DSV, consultas MDX y roles.
- Reporte Power BI (.pbix o proyecto equivalente), fuente Live y acceso de lectura.
- Consultas de conciliación, capturas sin datos identificables y logs originales de actualización, si existen.

## Cierre experimental propuesto

| Escenario | Pasos | Evidencia y criterio |
| --- | --- | --- |
| BI-EXP-01 | Restaurar en una instancia aislada, inventariar PK/FK, cotejar grano, elegir dos cortes y conciliar el detalle con el DM. | Consulta versionada, conteos, importes y unidades. Cero diferencia al céntimo y cero duplicados de grano. |
| BI-EXP-02 | Configurar job visible, disparador y cuenta de servicio limitada. Ejecutar dos veces un mismo lote en staging. | Historial, duración, códigos de salida y filas rechazadas. Job exitoso y segunda ejecución sin duplicación. |
| BI-EXP-03 | Procesar cubo y ejecutar SQL, MDX y Power BI con fecha y sucursal iguales. Probar periodo anterior ausente o cero. | Recuento e importe coinciden a la precisión acordada. El KPI identifica correctamente actual, objetivo y base no válida. |

Guardar protocolo, versiones y salidas en evidencias/BI con roles y datos desidentificados. Validar el funcionamiento con el equipo mediante demostración y registrar observaciones reales. Si una carga falla, detener el job y restaurar un respaldo de prueba conocido conservando el log. Cada prueba está **pendiente** en esta revisión.
