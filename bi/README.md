# Solución BI y guía de cierre

La evidencia se obtuvo de los respaldos y proyectos del ZIP T2 recuperado. Los archivos originales, las bases por persona y el PBIX con conexión histórica quedan en local.

## Antecedente histórico v2

| Escenario | Resultado comprobado en v2 | Limitación registrada en v2 |
| --- | --- | --- |
| BI-EXP-01, conciliación | 8 709 líneas completadas y S/ 160 796,96 de ventas en origen y respaldo DM. En el respaldo, compras e inventario estaban vacíos. La copia ETL conciliaba después 825 líneas de compra y 346 lotes con stock positivo, además de las ventas. Cero diferencias por clave en los tres hechos de la copia. | Validación de la operación con usuarios. |
| BI-EXP-02, automatización | El Programador de tareas ejecutó dos veces dbo.usp_ETL_Cargar_Todo sobre la copia, con salida 0 y las mismas huellas por hecho. Se usó el corte del 23 de octubre de 2026. | DTExec 16 validó el paquete, pero al ejecutarlo se encontró el error 0xC000F427 de edición de SSIS. DTExec 17 del entorno tampoco cargó las tareas Execute SQL. |
| BI-EXP-03, KPI | SQL generó valores de referencia. Entre el 1 y el 8 de octubre las ventas fueron S/ 4 291,18 en 2025 y S/ 2 636,72 en 2026. El PBIX Live tenía el KPI con roles invertidos y el cálculo MDX rellenaba una base ausente con el valor actual. | No se dispuso de SSAS multidimensional ni Power BI Desktop para conciliar los valores de las tres capas. |

Las copias de SQL Server 2025 LocalDB se verificaron, restauraron y revisaron con DBCC CHECKDB. Los scripts en sql/bi se probaron sobre bases de esquema vacías. Los datos de cliente y el inventario de IDs quedan fuera de las evidencias.

## Reproducir las pruebas históricas de LocalDB

1. En PowerShell, confirmar que SqlLocalDB versions anuncia una versión 17. Verificar el nombre con SqlLocalDB info. Si FarmaciaEF2025 no existe, crearla con SqlLocalDB create FarmaciaEF2025 17.0 -s. Si ya existe, revisar sus bases antes de reutilizarla.
2. En SSMS conectarse al tipo Motor de base de datos, servidor (localdb)\FarmaciaEF2025, autenticación de Windows. Restaurar Farmacia_DB.bak como Farmacia_DB y DM_Farmacia.bak como DM_Farmacia, solo si esos nombres están disponibles en la instancia aislada. En Archivos, elegir ubicaciones nuevas y distintas para cada MDF y LDF. Mantener desactivada la opción de sobrescribir.
3. Restaurar una segunda copia de DM_Farmacia.bak como Farmacia_EF_ETL. Dejar Farmacia_DB y DM_Farmacia en solo lectura. Ejecutar VERIFYONLY con los mismos MOVE antes de restaurar y DBCC CHECKDB después. La instancia Express 2022 no admite estos respaldos de versión 17.
4. Ejecutar los siguientes comandos desde la raíz del repositorio. Los dos primeros consultan el respaldo. El tercero ejecuta una carga de prueba solo en Farmacia_EF_ETL.

       sqlcmd -S "(localdb)\FarmaciaEF2025" -E -C -b -i sql\bi\20_validar_origen_dm.sql -v Mart=DM_Farmacia Corte=2026-10-23
       sqlcmd -S "(localdb)\FarmaciaEF2025" -E -C -b -i sql\bi\30_referencia_kpi.sql -v Mart=DM_Farmacia Corte=2026-10-23
       powershell -NoProfile -File scripts\ejecutar_etl_bi.ps1 -DirectorioEvidencia "$env:TEMP\FarmaciaEF" -IdCorrida comprobacion_01 -Corte 2026-10-23

5. Para repetir la automatización, abrir el Programador de tareas, elegir Crear tarea, usar la cuenta de Windows dueña de LocalDB y seleccionar Ejecutar solo cuando el usuario haya iniciado sesión. Crear un disparador Una vez. En Acción, usar powershell.exe y los argumentos del comando anterior, con rutas absolutas al script y a la salida. Programar un segundo disparador en otra tarea o corrida con otro IdCorrida. Confirmar código 0 en el historial y comparar conteos, montos y huellas de negocio. La copia se distingue del proyecto SSIS.
6. Si se desea comprobar el DDL sin cargar datos, ejecutar 00_crear_bases_ddl.sql en master de la instancia aislada y luego cada script de esquema en la base vacía que indica su cabecera. El script de creación se detiene al encontrar un nombre existente.

## Reproducir la ejecución nativa SSIS de v3

1. Preparar una instalación de desarrollo compatible con el objetivo SQL Server 2025 del proyecto. En Visual Studio, instalar la extensión SQL Server Integration Services Projects. Para ejecutarlo fuera de SSDT, instalar el componente Integration Services de una edición Standard o superior habilitada para ese uso. La utilidad DTExec por sí sola no habilita el runtime.
2. Abrir bi/ssis/eltdelafarmacia.dtproj en Visual Studio. En Package.dtsx, revisar cada conexión OLE DB. El origen debe ser la copia en solo lectura y el destino una restauración de prueba separada, Farmacia_EF_SSIS. Usar autenticación integrada y cambiar los nombres en ambas conexiones si se usa otra instancia.
3. Validar y ejecutar el paquete. Revisar cuatro flujos de dimensiones y la tarea Hecho_Ventas. Este paquete no orquesta compras ni inventario. Para probar los tres hechos, ejecutar por separado el procedimiento SQL recuperado o agregar tareas Execute SQL equivalentes con un corte fijado y volver a probar.
4. Programar dos corridas del mismo paquete mediante SSISDB y SQL Server Agent cuando la edición lo soporte, o DTExec desde el Programador de tareas con una cuenta que tenga acceso al laboratorio. Guardar duración, código, registros de cada corrida e igualdad de claves e importes. El error de edición del equipo queda documentado en evidencias/bi/dt_exec_resultados.log.

## Reproducir el procesamiento SSAS y la conexión Live de v3

1. Instalar SQL Server Analysis Services en **modo multidimensional**, en una instancia de desarrollo. Instalar la extensión Analysis Services Projects en Visual Studio. Preparar un motor SQL Server 2025 de servicio accesible desde la cuenta de SSAS y restaurar las copias en nombres nuevos. LocalDB se ejecuta por usuario; para el procesamiento del cubo se recomienda un motor accesible desde la cuenta del servicio.
2. Abrir bi/ssas/Cubo_Farmacia.dwproj y cambiar la fuente DM Farmacia a la base de prueba conciliada. Si se requieren compras e inventario, la fuente debe corresponder a la copia cargada. Configurar la suplantación de SSAS con una cuenta de solo lectura autorizada para el Data Mart.
3. En propiedades del proyecto, definir el servidor SSAS y un nombre de base de Analysis Services exclusivo, por ejemplo Cubo_Farmacia_EF. Desplegar y ejecutar Process Full para dimensiones y cubo. Guardar el registro XMLA o la salida de procesamiento sin rutas ni credenciales.
4. Ejecutar bi/ssas/Comparar_KPI.mdx. Para la comprobación comparable, aplicar el filtro de Fecha del 1 al 8 de octubre por año con la medida de importe de ventas. Validar los nombres únicos de los miembros de Fecha con el navegador del cubo. Contrastar con evidencias/bi/kpi_ventana_comun.csv. Probar el primer periodo sin base, en el que el KPI debe quedar vacío.
5. Instalar Power BI Desktop desde el canal oficial. Abrir una copia local del PBIX original. En Configuración de origen de datos, seleccionar el servidor SSAS de laboratorio y conectar en modo Live. Si esa versión no permite editar el destino Live desde el PBIX, crear una conexión nueva de SQL Server Analysis Services al cubo de laboratorio y reconstruir los cinco visuales a partir de bi/powerbi/inventario_visual.json.
6. En la página 1, seleccionar el KPI. Configurar Indicador como Importe - Fact Ventas, Objetivo como Ventas_Anio_Anterior y Eje de tendencia como Año. Comparar primero una tabla de ventas con los mismos filtros de SSAS y SQL. Guardar captura y exportación agregada sin identificadores. Se acepta igualdad al céntimo en los importes y el mismo tratamiento de base ausente.

La v3 procesó el cubo y verificó la conexión Live. El cotejo registrado cubre el importe de ventas con tres filtros equivalentes. Las pruebas de ausencia de base del KPI interanual y aceptación de usuarios quedan fuera de ese cotejo.

## Verificación BI del 3 de diciembre de 2026

- SQL Server 2025 Enterprise Developer 17.0.1000.7 y SSAS 17.0.25.218 quedaron operativos en EFBI2025. VERIFYONLY y DBCC CHECKDB concluyeron sin errores reportados. El origen Farmacia_DB quedó en solo lectura y Farmacia_EF_SSIS se usó para las cargas del laboratorio.
- DTExec 17.0.1000.7 ejecutó dos veces el paquete nativo con código 0. Ambas corridas dejaron 8 709 líneas de ventas por S/ 160 796,96. Los procedimientos SQL complementarios cargaron 825 líneas de compra y 346 lotes con existencias positivas al 23 de octubre de 2026.
- El catálogo Cubo_Farmacia_EF se desplegó y quedó en estado Processed tras Process Full en modo multidimensional.
- Power BI Desktop 2.160.1151.0 abrió el reporte en modo Live conectado a DM Farmacia. Las dos tablas de ventana usan los ocho valores ISO de Fecha de cada año, tal como SSAS expone ese atributo al reporte.
- SQL Server, SSAS y Power BI coincidieron al céntimo en los tres casos. El total general fue S/ 160 796,96. Del 1 al 8 de octubre se verificaron S/ 4 291,18 en 2025 y S/ 2 636,72 en 2026. La conciliación utilizó la misma medida de ventas y todas las sucursales.

La evidencia de esta actualización está en [cierre BI v3](../evidencias/bi/cierre_v3/). Consulte la [guía de EFBI2025](Guia_EFBI2025.md) para repetir las pruebas.
