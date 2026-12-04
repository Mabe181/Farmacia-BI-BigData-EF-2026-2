# Proyecto Farmacia / Examen Final UPN

Grupo 7 · NRC 21432 · 2026-2 · Base de Datos Avanzadas y Big Data  
Trujillo, Perú.

Versión actual **ef-2026.2-g7-bi-v3**. Versiones previas **ef-2026.2-g7-bi-v2** y **ef-2026.2-g7-v1**.

La rama `main` conserva el historial en el [repositorio privado](https://github.com/Mabe181/Farmacia-BI-BigData-EF-2026-2).

## Cierre funcional BI v3

- SQL Server 2025 Enterprise Developer 17.0.1000.7 y SSAS 17.0.25.218 quedaron operativos en EFBI2025. VERIFYONLY y DBCC CHECKDB concluyeron sin errores reportados. El origen Farmacia_DB quedó en solo lectura y Farmacia_EF_SSIS se usó para las cargas del laboratorio.
- DTExec 17.0.1000.7 ejecutó dos veces el paquete nativo con código 0. Ambas corridas dejaron 8 709 líneas de ventas por S/ 160 796,96. Los procedimientos SQL complementarios cargaron 825 líneas de compra y 346 lotes con existencias positivas al 23 de octubre de 2026.
- El catálogo Cubo_Farmacia_EF se desplegó y quedó en estado Processed tras Process Full en modo multidimensional.
- Power BI Desktop 2.160.1151.0 abrió el reporte en modo Live conectado a DM Farmacia. Las dos tablas de ventana usan los ocho valores ISO de Fecha de cada año, tal como SSAS expone ese atributo al reporte.
- SQL Server, SSAS y Power BI coincidieron al céntimo en los tres casos. El total general fue S/ 160 796,96. Del 1 al 8 de octubre se verificaron S/ 4 291,18 en 2025 y S/ 2 636,72 en 2026. La conciliación utilizó la misma medida de ventas y todas las sucursales.

La evidencia de esta actualización está en [cierre BI v3](evidencias/bi/cierre_v3/). Consulte la [guía de EFBI2025](bi/Guia_EFBI2025.md) para repetir las pruebas.

## Arquitectura y alcance

- **BI del proyecto:** SQL Server operacional → SSIS y procedimientos SQL → Data Mart → SSAS multidimensional → Power BI Live. El informe preserva las 22 diapositivas y 19 páginas de T2. El grupo señala que no entregó informe en el parcial.
- **Big Data reproducido:** ZIP oficiales del INEI → CSV de Salud 2022–2024 → Spark local (tipado, filtros, catálogo por broadcast, agregados SQL/RDD) → Parquet por año y reportes agregados. Cada corrida conserva métricas, configuraciones, planes y huellas.
- **Verificación BI:** la v3 acredita la ejecución nativa de SSIS, el procesamiento de SSAS y el cotejo de ventas con Power BI Live. La aceptación de usuarios y los aportes individuales requieren acreditación por separado.

## Instalación y ejecución

Se verificaron Python 3.12.14, Java 17 y Spark 3.5.9 en Windows. Use Python 3.10–3.12, Java 17, al menos 8 GB de memoria recomendada y 4 GB libres para dependencias, fuentes, temporales y salidas. Configure JAVA_HOME con el directorio de Java y revise java -version. En Windows conviene una ruta local corta, idealmente sin espacios ni caracteres no ASCII, para el proyecto, el entorno virtual, TEMP y JAVA_HOME. En una ruta profunda, la compilación del paquete PySpark puede fallar. Con Python 3.12, setuptools provee la compatibilidad de distutils que usa toPandas.

Ejemplo PowerShell, desde esta carpeta:

    py -3.12 -m venv .venv
    .\.venv\Scripts\python.exe -m pip install -r requirements.txt
    .\.venv\Scripts\python.exe scripts\ejecutar_notebook.py notebooks\EF_Farmacia_ENAHO_Spark.ipynb --workdir .\trabajo_local --out .\trabajo_local\ejecutado.ipynb

El ejecutor usa el kernel Python del entorno de ejecución. Para Jupyter, instale JupyterLab en el entorno o registre este kernel con python -m ipykernel install --user --name farmacia-spark. Abra el notebook, seleccione el kernel y ejecute las celdas en orden. En Colab, compruebe Python y Java compatibles, instale previamente las dependencias fijadas y reinicie el kernel. El flujo también admite reutilizar los tres ZIP como 2022.zip, 2023.zip y 2024.zip en trabajo_local/datos_enaho/. El código valida las huellas antes de extraer.

Cada corrida escribe en trabajo_local/resultados_farmacia/<ID UTC>/. El ejecutor conserva una copia del notebook ejecutado y un .log, incluso al fallar. Use un valor nuevo para --out en cada corrida. El archivo MANIFIESTO_CORRIDA_SHA256.json indica que se llegó al final. La distribución incluye el resultado del 3 de diciembre de 2026 a las 17:46:59 de Lima en evidencias/corrida_ef/. Sus Parquet se regeneran localmente.

    .\.venv\Scripts\python.exe scripts\verificar_resultados.py evidencias\corrida_ef notebooks\EF_Farmacia_ENAHO_Spark.ipynb
    git log -1 --oneline
    git tag --list

## Resultados de la corrida nueva

| Indicador | Resultado |
| --- | --- |
| Registros, residentes con factor válido y pagadores válidos | 337 690; 332 598; 95 576 |
| Media ponderada de cuatro semanas (2022 / 2023 / 2024) | S/ 45,08 / S/ 44,54 / S/ 42,45, a precios corrientes |
| Atípicos IQR y casos completos de correlación | 11 155 (11,67 %) y 10 865 |
| Spearman / Pearson, medicinas y consulta | 0,5452 / 0,4163 |
| Medianas DF-P2 / DF-P4 / DF-P8 / RDD-P4 | 0,4730 / 0,4876 / 0,7078 / 6,4495 s |
| Escalas 1× / 4× / 8× | 95 576 / 382 304 / 764 608 filas |
| Aceptación técnica de Spark | T01 a T07 satisfechas, 75 grupos conciliados, 21 repeticiones medidas |

La corrida recibida registró 0,2875 s en DF-P2. Se conservan sus métricas por separado. Tres repeticiones y el entorno local limitan las inferencias de rendimiento. La replicación compara carga en una máquina. Las cifras ENAHO son descriptivas, nominales y condicionadas a la población del indicador. Carecen de estimación de incertidumbre bajo el diseño complejo.

## Antecedente BI v2 y alcance de la conciliación

- El respaldo del Data Mart concilió 8 709 líneas completadas y S/ 160 796,96 en ventas. Compras e inventario estaban vacíos en el respaldo.
- La copia de prueba, tras dos cargas programadas del procedimiento SQL, concilió también 825 líneas de compra y 346 lotes. Los tres hechos registraron cero diferencias por clave.
- En v2, DTExec 16 validó el paquete y la edición disponible bloqueó su ejecución. En esa fase, SQL aportó la referencia y faltaban el cubo procesado y Power BI Desktop. En v3 se completó el cotejo del total y de las dos ventanas equivalentes del 1 al 8 de octubre. Los años completos tienen coberturas distintas.
- El DDL se ejecutó sobre dos bases vacías y recreó 13 tablas de origen y 12 de Data Mart, además de restricciones y módulos. La restauración y las pruebas se explican en [bi/README.md](bi/README.md).
- [evidencias/bi/](evidencias/bi/) contiene conciliaciones, programación, pruebas, KPI y el diagnóstico de SSIS. Los backups, archivos binarios de ejecución y conexiones personales permanecen locales.

## Carpetas

- docs/ contiene el informe, RE6, checklist y auditoría.
- notebooks/ guarda el notebook ejecutado y su código editable.
- sql/ contiene una consulta Spark SQL y un guion de validación para SQL Server.
- bi/ incluye fuentes saneadas de SSIS y SSAS, la definición visual Power BI y el cierre reproducible.
- datasets/ identifica fuentes y huellas. Los microdatos se descargan directamente del INEI.
- evidencias/ contiene tablas, gráficos, logs, huellas y corridas separadas.
- scripts/ contiene el ejecutor y el cotejo técnico.
- presentacion/ contiene el PPTX, guion y preguntas.

## Uso responsable de IA y privacidad

Codex asistió en auditoría, revisión de código, ejecución local, redacción y preparación de los archivos. La entrega documenta verificaciones técnicas y límites. La revisión y responsabilidad académica corresponden al equipo. El turno propuesto de sustentación no acredita trabajo previo. Se versionan agregados y documentos académicos. Los respaldos, microdatos, Parquet por persona y credenciales se mantienen fuera de Git. Consulte la documentación del INEI antes de redistribuir microdatos. El repositorio privado conserva material académico del curso.
