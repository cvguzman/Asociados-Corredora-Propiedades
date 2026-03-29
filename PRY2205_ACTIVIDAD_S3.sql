-- CASO 1 ANALISIS DE PROPIEDADES
DEFINE valor_maximo_ingresado = 1000000;

SELECT 
    p.nro_propiedad AS PROPIEDAD,
    p.direccion_propiedad AS DIRECCION,
    '$ ' || p.valor_arriendo AS ARRIENDO,
    CASE
        WHEN p.valor_gasto_comun = 0 OR p.valor_gasto_comun IS NULL
        THEN '(NULL)'
        ELSE '$ ' || p.valor_gasto_comun
    END AS GGCC_ACTUAL,
    CASE
        WHEN p.valor_gasto_comun = 0 OR p.valor_gasto_comun IS NULL
        THEN '(NULL)'
        ELSE '$ ' || ROUND(p.valor_gasto_comun * 1.10, 0) 
    END AS GGCC_AJUSTADO,
    'Propiedad ubicada en comuna ' || p.id_comuna AS UBICACION    
FROM propiedad p
WHERE p.valor_arriendo < &valor_maximo_ingresado
AND p.nro_dormitorios IS NOT NULL
AND p.id_comuna IN (82, 84, 87)
ORDER BY
    CASE 
        WHEN p.valor_gasto_comun = 0 OR p.valor_gasto_comun IS NULL THEN 1
        ELSE 0
    END,
    p.valor_gasto_comun;
    
-- CASO 2 ANALISIS DE ANTIGUEDAD DE ARRIENDO
DEFINE dias_minimos = 1000;

SELECT 
    nro_propiedad AS "Propiedad",
    numrut_cli AS "Código Arrendatario",
    LOWER(TO_CHAR(MIN(fecini_arriendo), 'DD"."mon"."YYYY', 'NLS_DATE_LANGUAGE=SPANISH')) AS "Fecha Inicio Arriendo",
    CASE
        WHEN MAX(fecter_arriendo) IS NULL
            THEN 'PROPIEDAD ACTUALMENTE ARRENDADA'
        ELSE LOWER(TO_CHAR(MAX(fecter_arriendo), 'DD"."mon"."YYYY', 'NLS_DATE_LANGUAGE=SPANISH'))
        END AS "Fecha Término Arriendo",
    TO_CHAR(ROUND(NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo), 0),'999G999G999') AS "Días Arriendo",
    ROUND((NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo))/365, 0) AS "Años Arriendo",
    CASE
        WHEN ROUND((NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo))/365, 0) >= 10
            THEN 'COMPROMISO DE VENTA'
        WHEN ROUND((NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo))/365, 0) BETWEEN 5 AND 9
            THEN 'CLIENTE ANTIGUO'
        ELSE 'CLIENTE NUEVO'
    END AS "Clasificación Estado"
FROM arriendo_propiedad
GROUP BY nro_propiedad, numrut_cli
HAVING ROUND(NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo), 0) > &dias_minimos
ORDER BY ROUND(NVL(MAX(fecter_arriendo), SYSDATE) - MIN(fecini_arriendo), 0) DESC;

-- CASO 3 ARRIENDO PROMEDIO POR TIPO DE PROPIEDAD

DEFINE arriendo_prom_min = 200000;

SELECT
    id_tipo_propiedad AS "TIPO PROPIEDAD",
    CASE
        WHEN id_tipo_propiedad = 'A' THEN 'CASA'
        WHEN id_tipo_propiedad = 'B' THEN 'DEPARTAMENTO'
        WHEN id_tipo_propiedad = 'C' THEN 'LOCAL'
        WHEN id_tipo_propiedad = 'D' THEN 'PARCELA SIN CASA'
        WHEN id_tipo_propiedad = 'E' THEN 'PARCELA CON CASA'
        ELSE 'SIN CLASICIFICACIÓN'
    END AS "DESCRIPCION",
    TO_CHAR(ROUND(AVG(valor_gasto_comun), 0), '999G999G999') AS "PROMEDIO GASTO COMUN",
    COUNT(*) AS "CANTIDAD PROPIEDADES",
    TO_CHAR(ROUND(AVG(valor_arriendo), 0), '999G999G999') AS "PROMEDIO VALOR ARRIENDO"
FROM propiedad
GROUP BY id_tipo_propiedad
HAVING AVG(valor_arriendo) >= &arriendo_prom_min
ORDER BY id_tipo_propiedad ASC, AVG(valor_arriendo) DESC;






        
    