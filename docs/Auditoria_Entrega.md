# Auditoría del paquete recibido

## Alcance y precedencia

Se cotejaron las dos plantillas DOCX, la captura parcial del aula, los dos PDF, el notebook, el ZIP y las notas de entrega. MANIFIESTO_ENTREGA.json conserva dimensiones y huellas de los nueve archivos de entrada. La captura muestra **NRC 21432** y **Grupo 7**. También muestra una evaluación grupal y un vencimiento de 5/12/26 00:00 (UTC−5), como dato de la captura. El resto de la consigna y su estado actual en el aula quedan fuera de lo observado.

El equipo informó que no presentó informe en el parcial. La regla visible de continuidad se aplica conservando el material BI disponible del T2 en dos anexos. Las diapositivas T2 son 22 (PDF recibido, páginas físicas 3–24) y el informe T2 son 19 (páginas 25–43). En el PDF nuevo aparecen como páginas físicas 25–46 y 48–66. Se conservaron todas las imágenes y el texto del bloque técnico en orden. El DOCX contiene facsímiles de esas páginas y texto editable en el cuerpo actual del informe.

## Requerimientos, hallazgos y cierre

| Origen | Hallazgo | Resolución y estado |
| --- | --- | --- |
| Captura EF y plantillas UPN | Los PDF de entrada declaran NRC y grupo pendientes. La captura sí los muestra. | NRC y grupo colocados en portada, RE6 y sustentación. |
| Captura EF | La consigna menciona un informe de parcial, pero el equipo declaró que no lo entregó. | T2 se conserva como material histórico identificado. |
| Informe T2 y presentación T2 | La presentación indica estructura verificada o diseñada en algunos escenarios. El informe T2 deja la reconciliación, job y conexión pendientes. Hay diferencias de nomenclatura y dimensiones, como lote o almacén, según el artefacto. | Cotejar contra DDL y DSV reales. Las afirmaciones históricas se preservan y no se usan como resultados del EF. |
| Plantilla proyecto, capítulos III a VI | Requiere BI funcional, automatización de BD y experimentos que cubran ambas soluciones. El paquete carece de respaldos SQL, solución SSIS, proyecto SSAS y Power BI ejecutable. | Requisito de ambas soluciones incumplido. Tres pruebas BI propuestas en §4.3 y bi/README.md. Sigue abierto. |
| Plantilla proyecto, capítulo V | Control de cambios, retroalimentación, contribuciones y porcentaje por autor. | Se registra el commit técnico local, sin atribuir porcentajes, firmas, validaciones docentes ni aportes individuales. |
| Plantilla RE6 | C6.1, C6.2 y C6.3 deben citar evidencia verificable. El PDF recibido usa la paginación anterior. | Se rehicieron las tres matrices contra el PDF final de 66 páginas. C6.1 en pp. 6, 8–11 y 23. C6.2 en pp. 12–19 y 23. C6.3 en pp. 13–21. Cada fila cita su ubicación concreta. |
| Notebook y ZIP recibidos | El PDF, los agregados y conclusiones registran 337 690 filas, 95 576 pagadores, 75 grupos y 0,2875 s para la menor mediana DF. Sus salidas ejecutadas son históricas. | Se cotejaron los cuatro escenarios, las tres escalas y los siete controles de esa referencia. Quedó archivada sin mezclar tiempos. |
| Notebook recibido | Faltaba validar versiones exactas, registrar huellas de CSV, preservar corridas separadas y exportar planes y perfil de nulos completo. T05 verificaba tres mediciones de los cuatro escenarios, con comprobación separada de los resultados de escala. | Se fijó entorno, reforzaron claves y pruebas de ambos bloques, añadieron planes, perfil, metadatos y manifiesto. La primera variación anual ahora se serializa como null JSON. La referencia histórica contiene NaN. |
| Ejecución local | DNS de la red restringida, instalación PySpark con ruta larga, arranque Java con ruta Windows y falta de distutils al usar Python 3.12. | Descarga autorizada y cotejada, unidad temporal con ruta corta, Java 17 y setuptools 80.9.0. Se completó la tercera ejecución. |
| Evidencia docente de ejemplo | El notebook recibido menciona MiVivienda21432_S2. No está en el paquete. | Su contenido no se certifica. La referencia indica que se menciona en el material recibido. |
| Datos personales y reproducibilidad | El Parquet registra variables de encuesta por persona, sin claves directas. | Se conserva su huella y control de lectura. El archivo individual y los microdatos quedan locales. La distribución contiene agregados y fuentes de reconstrucción. |

## Cotejo de fuentes y métodos

- Los tres ZIP oficiales se descargaron y conciliaron con SHA-256. También se cotejó el módulo 400 de los tres diccionarios oficiales contenidos en las descargas.
- Páginas físicas de diccionario para recepción, pago, importe, edad, gasto anualizado y factor. **2022**: 149, 151, 171, 189, 203 y 210. **2023**: 157, 159, 179, 196, 209 y 216. **2024**: 150, 152, 172, 189, 203 y 211.
- Se verificaron portal INEI, diccionario 2024, guías de Spark 3.5.9 y material de Microsoft Learn, y las publicaciones originales de RDD y Spark SQL. Los enlaces citados dentro del T2 permanecen como parte de su facsímil.
- La nueva ejecución activa es 20261203T224659357822Z. Spark local[4], 12 CPU lógicas visibles, Java 17, Python 3.12.14. 12 corridas comparables y 9 de escala. Las medianas globales cambian entre equipos. Los resultados sociales coinciden a la precisión publicada.
- Se recalcularon todas las medianas, medias, desviaciones, mínimos, máximos, CV y ritmos desde los CSV de repeticiones de ambas corridas. Se conciliaron los agregados mensuales y territoriales con el anual, las conclusiones con la celda de salida, las 15 celdas ejecutadas y los siete gráficos en cada notebook.
- Se inspeccionaron los PDF y las 16 diapositivas renderizadas. El registro de páginas y la validación técnica acompañan la entrega. El aviso nativo de Hadoop en Windows no impidió la lectura ni la conciliación. La corrida no midió memoria máxima, tolerancia a fallos ni rendimiento multinodo.

## Revisión de la copia para GitHub

La segunda revisión encontró rutas absolutas del perfil de Windows en cinco planes, dos logs y una salida de texto del notebook. Las rutas se sustituyeron por marcadores. Se revalidaron tablas, gráficos, pruebas, los 41 folios históricos y las referencias del RE6. Se revisó el texto, los metadatos y los enlaces de los archivos versionados, además de los anexos visuales. El repositorio original y su etiqueta se conservan en local con sus huellas originales.

La etiqueta ef-2026.2-g7-v1 del [repositorio privado](https://github.com/Mabe181/Farmacia-BI-BigData-EF-2026-2) apunta al commit saneado 3fe503c17f9e480e634aea486fb272e110b6bc5e. El siguiente commit incorpora el enlace y el SHA etiquetado a la documentación. La bitácora de publicación conserva el alcance del cotejo.

## Actualización BI con T2_BDAyBD.zip

El estado anterior corresponde a la carpeta sin los proyectos de BI. La revisión nueva recuperó 59 archivos y verificó por huella el ZIP y sus copias. Se encontró SQL Server 2025 LocalDB además de la instancia Express 2022, que rechazó respaldos de versión interna 998. Se restauraron copias sin sobrescribir bases, se ejecutó CHECKDB y se conservaron origen y Data Mart en solo lectura. Se hicieron pruebas de esquema en bases vacías.

Como antecedente de la fase v2, la conciliación constató cero diferencias para ventas del respaldo. Compras e inventario estaban vacíos. Se completaron y conciliaron los tres hechos en la copia que recibió dos ejecuciones programadas del procedimiento SQL. El DTExec 16 validó el paquete SSIS, pero la ejecución fuera de SSDT se bloqueó por la edición instalada. DTExec 17 falló durante la carga de tareas SQL. SQL Server produjo los KPI de referencia. En esa fase faltaban la instancia SSAS multidimensional y Power BI Desktop. La v3 ejecutó dos corridas SSIS con código 0, procesó el cubo y comprobó los mismos importes en SQL Server, SSAS y Power BI Live para los tres filtros documentados.

Se suprimieron conexiones personales y se excluyeron datos identificables, respaldos y compilados. El PBIX original se mantiene local. El repositorio conserva la definición de visuales con roles de KPI corregidos y una versión saneada del proyecto SSAS con tratamiento de base ausente. Ninguna de esas correcciones de presentación se declara probada en ejecución. La auditoría nueva y la guía de cierre están en evidencias/bi y bi/README.md. Los resultados de Spark se conservaron byte a byte.
