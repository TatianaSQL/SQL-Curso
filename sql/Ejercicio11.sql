USE nomina;

-- =====================================================
-- PUNTO 1
-- Numero total de empleados
-- =====================================================

SELECT COUNT(*) AS total_empleados
FROM empleado;


-- =====================================================
-- PUNTO 2
-- Numero total de departamentos
-- =====================================================

SELECT COUNT(*) AS total_departamentos
FROM departamento;


-- =====================================================
-- PUNTO 3
-- Media de sueldo de todos los empleados
-- =====================================================

SELECT AVG(sueldo) AS sueldo_medio
FROM empleado;


-- =====================================================
-- PUNTO 4
-- Empleado mas joven
-- =====================================================

SELECT
    nombre,
    apellido,
    fecha_nacimiento
FROM empleado
WHERE fecha_nacimiento = (
    SELECT MAX(fecha_nacimiento)
    FROM empleado
);


-- =====================================================
-- PUNTO 5
-- Empleado menos joven (mayor)
-- =====================================================

SELECT
    nombre,
    apellido,
    fecha_nacimiento
FROM empleado
WHERE fecha_nacimiento = (
    SELECT MIN(fecha_nacimiento)
    FROM empleado
);


-- =====================================================
-- PUNTO 6
-- Numero de empleados por estado civil
-- =====================================================

SELECT
    estado_civil,
    COUNT(*) AS total_empleados
FROM empleado
GROUP BY estado_civil;


-- =====================================================
-- PUNTO 7
-- Numero de empleados que ingresaron cada año
-- =====================================================

SELECT
    YEAR(fecha_contrato) AS ano_ingreso,
    COUNT(*) AS total_empleados
FROM empleado
GROUP BY YEAR(fecha_contrato)
ORDER BY ano_ingreso;

-- =====================================================
-- PUNTO 8
-- Nombre y precio del producto mas caro
-- =====================================================

USE jardineria;

SELECT
    nombre,
    precio_venta
FROM producto
WHERE precio_venta = (
    SELECT MAX(precio_venta)
    FROM producto
);

USE nomina;

-- =====================================================
-- PUNTO 9
-- Suma de salarios por departamento
-- =====================================================

SELECT
    d.departamento,
    SUM(e.sueldo) AS suma_salarios
FROM departamento d
INNER JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento;


-- =====================================================
-- PUNTO 10
-- Suma de salarios por sexo
-- =====================================================

SELECT
    sexo,
    SUM(sueldo) AS suma_salarios
FROM empleado
GROUP BY sexo;


-- =====================================================
-- PUNTO 11
-- Numero de empleados que son Asistentes
-- =====================================================

SELECT
    COUNT(*) AS total_asistentes
FROM empleado e
INNER JOIN cargo c
    ON e.fk_cargo = c.pk_cargo
WHERE c.cargo = 'Asistente';


-- =====================================================
-- PUNTO 12
-- Media de hijos por sexo y estado civil
-- =====================================================

SELECT
    sexo,
    estado_civil,
    AVG(hijos) AS media_hijos
FROM empleado
GROUP BY sexo, estado_civil;


-- =====================================================
-- PUNTO 13
-- Sueldo mas bajo de los Analistas
-- =====================================================

SELECT
    MIN(e.sueldo) AS sueldo_minimo_analistas
FROM empleado e
INNER JOIN cargo c
    ON e.fk_cargo = c.pk_cargo
WHERE c.cargo = 'Analista';


-- =====================================================
-- PUNTO 14
-- Sueldo mas alto de los Analistas
-- =====================================================

SELECT
    MAX(e.sueldo) AS sueldo_maximo_analistas
FROM empleado e
INNER JOIN cargo c
    ON e.fk_cargo = c.pk_cargo
WHERE c.cargo = 'Analista';


-- =====================================================
-- PUNTO 15
-- Sueldo maximo, minimo, promedio y numero de empleados
-- por cargo
-- =====================================================

SELECT
    c.cargo,
    MAX(e.sueldo) AS sueldo_maximo,
    MIN(e.sueldo) AS sueldo_minimo,
    AVG(e.sueldo) AS sueldo_promedio,
    COUNT(e.pk_empleado) AS total_empleados
FROM cargo c
LEFT JOIN empleado e
    ON c.pk_cargo = e.fk_cargo
GROUP BY c.cargo;


-- =====================================================
-- PUNTO 16
-- Sueldos y numero de empleados por departamento
-- Orden descendente por sueldo promedio
-- =====================================================

SELECT
    d.departamento,
    MAX(e.sueldo) AS sueldo_maximo,
    MIN(e.sueldo) AS sueldo_minimo,
    AVG(e.sueldo) AS sueldo_promedio,
    COUNT(e.pk_empleado) AS total_empleados
FROM departamento d
LEFT JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
ORDER BY sueldo_promedio DESC;


-- =====================================================
-- PUNTO 17
-- Edad maximo, minimo, promedio y numero de empleados
-- Departamentos con edad promedio superior a 45 anos
-- =====================================================

SELECT
    d.departamento,
    MAX(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) AS edad_maxima,
    MIN(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) AS edad_minima,
    AVG(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) AS edad_promedio,
    COUNT(e.pk_empleado) AS total_empleados
FROM departamento d
INNER JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
HAVING AVG(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) > 45;


-- =====================================================
-- PUNTO 18
-- Numero de empleados con sueldo >= 1800
-- =====================================================

SELECT
    COUNT(*) AS total_empleados
FROM empleado
WHERE sueldo >= 1800;


-- =====================================================
-- PUNTO 19
-- Numero de empleados con edad <= 28 anos
-- =====================================================

SELECT
    COUNT(*) AS total_empleados
FROM empleado
WHERE TIMESTAMPDIFF(YEAR, fecha_nacimiento, CURDATE()) <= 28;


-- =====================================================
-- PUNTO 20
-- Departamentos con edad promedio >= 35 anos
-- =====================================================

SELECT
    d.departamento
FROM departamento d
INNER JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
HAVING AVG(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) >= 35;


-- =====================================================
-- PUNTO 21
-- Cargos con 5 o mas empleados
-- =====================================================

SELECT
    c.cargo,
    COUNT(e.pk_empleado) AS total_empleados
FROM cargo c
INNER JOIN empleado e
    ON c.pk_cargo = e.fk_cargo
GROUP BY c.cargo
HAVING COUNT(e.pk_empleado) >= 5;


-- =====================================================
-- PUNTO 22
-- Departamentos con edad promedio superior a 40 anos
-- =====================================================

SELECT
    d.departamento
FROM departamento d
INNER JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
HAVING AVG(TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE())) > 40;


-- =====================================================
-- PUNTO 23
-- Numero de empleados por departamento
-- Incluir departamentos sin empleados
-- Orden descendente por numero de empleados
-- =====================================================

SELECT
    d.departamento,
    COUNT(e.pk_empleado) AS total_empleados
FROM departamento d
LEFT JOIN empleado e
    ON d.pk_departamento = e.fk_departamento
GROUP BY d.departamento
ORDER BY total_empleados DESC;


-- =====================================================
-- PUNTO 24
-- Diferencias entre WHERE y HAVING

-- La cláusula WHERE se utiliza para filtrar filas antes de realizar la agrupación. 
-- Permite seleccionar los registros que cumplen una determinada condición.

-- La cláusula HAVING se utiliza para filtrar los grupos después de aplicar GROUP BY. 
-- Permite establecer condiciones sobre funciones de agregación como COUNT(), AVG(), SUM(), MIN() y MAX().

-- En resumen: WHERE filtra filas antes de agrupar, mientras que HAVING filtra grupos después de agrupar.
-- =====================================================