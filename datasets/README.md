# Fuentes de datos

ENAHO, módulo 400 Salud, Encuesta Nacional de Hogares del INEI. Consulta y documentación en el [Portal de Microdatos](https://proyectos.inei.gob.pe/microdatos/).

| Año | Descarga oficial | SHA-256 del ZIP |
| --- | --- | --- |
| 2022 | [784-Modulo04.zip](https://proyectos.inei.gob.pe/iinei/srienaho/descarga/CSV/784-Modulo04.zip) | 8cb3f685b9390ef0ccc31e863d883078b4f8051fe8c6fa175aa5872db0eaffca |
| 2023 | [906-Modulo04.zip](https://proyectos.inei.gob.pe/iinei/srienaho/descarga/CSV/906-Modulo04.zip) | 2d1ae73ff3c8e1df84df9f72745ad6ad04ae607b29233961cc46f49dd25a8374 |
| 2024 | [966-Modulo04.zip](https://proyectos.inei.gob.pe/iinei/srienaho/descarga/CSV/966-Modulo04.zip) | 02503dcf3ec9c646375828a618e4992cc71cab7a89eb232e221edbb8c1b4d805 |

La descarga nueva verificó las tres huellas. El notebook procesa el CSV de Salud de cada ZIP y el catálogo del ZIP 2022. Los ZIP también contienen diccionarios y cuestionarios. fuentes.csv añade huellas de los CSV. El Parquet es derivado de trabajo con datos de persona y se genera localmente.

Los respaldos de BI se recuperaron y restauraron en SQL Server 2025 LocalDB. Quedan en local y fuera de Git. El repositorio publica el esquema, fuentes revisadas y resultados agregados.
