-- Ejecutar en el contexto de la sesión del notebook después de crear gasto_farmacia.
SELECT
    ANIO,
    DEP,
    COUNT(*) AS n,
    SUM(CENTIMOS) AS centimos
FROM gasto_farmacia
GROUP BY ANIO, DEP
ORDER BY ANIO, DEP;
