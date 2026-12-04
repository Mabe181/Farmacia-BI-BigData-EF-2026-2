# Evidencias del EF

corrida_ef contiene los agregados y las figuras de la corrida nueva y su entorno. El manifiesto de la corrida se conserva tal como fue generado, con huellas de los Parquet locales omitidos y de los planes antes de reemplazar rutas locales. El inventario del ZIP verifica los bytes efectivamente distribuidos.

referencia_recibida conserva los resultados del ZIP original, incluidos su LEEME y el mapa RE6 de aquel PDF. Esos tiempos y páginas documentan la referencia anterior.

auditoria conserva la comparación, el mapa físico del PDF actual y las salidas técnicas de dos intentos fallidos y la corrida completa. Se reemplazaron rutas de trabajo en logs y planes para la distribución. El notebook ejecutado contiene la corrida nueva y sus salidas.

Los CSV de fuente y Parquet por persona se reconstruyen con las fuentes y el notebook. El [cierre BI v3](bi/cierre_v3/) incluye restauración, dos ejecuciones SSIS, procesamiento SSAS, captura Live y conciliación de las tres capas. Los archivos v2 conservan los diagnósticos previos.

## Adición BI · archivo de trabajo y verificación

La carpeta bi/ contiene resultados agregados de SQL Server y del Programador de tareas, metadata de los respaldos, resultados DDL, diagnóstico de SSIS y referencia de indicadores para SSAS y Power BI. Los respaldos, la conexión personal del PBIX y los ficheros por persona se conservaron en local. El estado actual de las referencias de páginas está en auditoria/paginas_fisicas_final.json. Las salidas, CSV y gráficos de la corrida Spark son idénticos a la versión anterior.
