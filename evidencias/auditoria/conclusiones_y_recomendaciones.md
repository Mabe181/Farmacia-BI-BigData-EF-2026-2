# Conclusiones

C1. Linaje y cobertura. Los tres archivos sumaron 337 690 registros. La selección reproducible dejó 95 576 pagadores residentes con monto válido. Los códigos especiales se trataron como faltantes según la regla de cada campo. EF-E02 a EF-E04.

C2. Asimetría del gasto. El criterio IQR marcó 11 155 casos (11,67 %). La media muestral de S/ 42,67 se reduce a S/ 20,00 en la sensibilidad sin extremos superiores. EF-E05 y EF-F01.

C3. Variación nominal. La media ponderada entre pagadores pasó de S/ 45,08 en 2022 a S/ 42,45 en 2024 (-5,83 % acumulado). La cobertura y la definición del indicador delimitan su uso como contexto. EF-E06 y EF-F02.

C4. Asociaciones exploratorias. Spearman fue 0,1687 para edad–medicinas y 0,5452 para medicinas–consulta en 10 865 casos completos. La selección, el diseño muestral y el carácter descriptivo limitan la inferencia. EF-E08 y EF-F05.

C5. Rendimiento y exactitud. DF-P2 obtuvo la menor mediana DataFrame (0,4730 s) y SQL y RDD conciliaron recuento e importes en 75 grupos. La elección de particiones depende del entorno. EF-E09, EF-E10 y EF-F06.

C6. Escala local. El escenario 8× procesó 764 608 filas replicadas, con sumas y recuentos multiplicados por ocho en cada grupo. El alcance se limita a volumen sintético para rendimiento en un equipo. EF-E11 y EF-F07.

# Recomendaciones

R1. Mantener las huellas, contrastar los diccionarios y revisar los controles de nulos, claves y cobertura antes de incorporar otro año (C1).

R2. Medir nuevamente con más repeticiones, registrar recursos y separar las políticas de caché. Elegir particiones por mediana y dispersión del entorno de destino (C5).

R3. Recuperar el proyecto BI y conciliar ventas e inventario interno con su origen. Presentar el agregado ENAHO como contexto al lado de los KPI operativos según periodo y cobertura (C3).

R4. Ampliar la serie, deflactar con un IPC documentado y aplicar el diseño muestral para intervalos y comparaciones. Mantener mediana y sensibilidad de extremos (C2–C4).

R5. Si la carga real justifica infraestructura distribuida, medir costo, tiempos, uso de recursos y recuperación ante fallos con datos de prueba autorizados (C6).
