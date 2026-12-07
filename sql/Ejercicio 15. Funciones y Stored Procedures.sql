-- =========================================================
-- EJERCICIO 15. FUNCIONES Y STORED PROCEDURES
-- =========================================================


-- =========================================================
-- EJERCICIO 1
-- Base de datos: nomina
-- Funcion: nombre_resumido
-- =========================================================

USE nomina;

DELIMITER $$

DROP FUNCTION IF EXISTS nombre_resumido$$

CREATE FUNCTION nombre_resumido(
    p_nombre VARCHAR(50),
    p_apellido VARCHAR(100)
)
RETURNS VARCHAR(152)
DETERMINISTIC
BEGIN
    RETURN UPPER(
        CONCAT(
            LEFT(p_nombre, 1),
            '. ',
            p_apellido
        )
    );
END$$

DELIMITER ;


-- Probar la funcion

SELECT
    pk_empleado,
    nombre_resumido(nombre, apellido) AS nombre_resumido,
    nombre,
    apellido
FROM empleado
ORDER BY apellido;


-- =========================================================
-- EJERCICIO 2
-- Base de datos: nomina
-- Funcion: fx_bonos_mes
-- =========================================================

DELIMITER $$

DROP FUNCTION IF EXISTS fx_bonos_mes$$

CREATE FUNCTION fx_bonos_mes(
    p_mes INT,
    p_fecha_nacimiento DATE,
    p_fecha_contrato DATE,
    p_sueldo DECIMAL(10,2)
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_bono DECIMAL(10,2) DEFAULT 0;

    -- Bono de 500 euros por cumpleaños
    IF MONTH(p_fecha_nacimiento) = p_mes THEN
        SET v_bono = v_bono + 500;
    END IF;

    -- Bono del 10% del sueldo por aniversario laboral
    IF MONTH(p_fecha_contrato) = p_mes THEN
        SET v_bono = v_bono + (p_sueldo * 0.10);
    END IF;

    RETURN v_bono;
END$$

DELIMITER ;


-- Consulta de prueba con la tabla empleado

SELECT
    pk_empleado,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    MONTH(CURDATE()) AS mes_actual,
    sueldo,
    fecha_contrato,
    fecha_nacimiento,
    fx_bonos_mes(
        MONTH(CURDATE()),
        fecha_nacimiento,
        fecha_contrato,
        sueldo
    ) AS bono
FROM empleado
ORDER BY bono DESC;


-- Crear la vista solicitada

CREATE OR REPLACE VIEW vista_bonos_del_mes AS
SELECT
    pk_empleado,
    CONCAT(nombre, ' ', apellido) AS nombre_completo,
    MONTH(CURDATE()) AS mes_actual,
    sueldo,
    fecha_contrato,
    fecha_nacimiento,
    fx_bonos_mes(
        MONTH(CURDATE()),
        fecha_nacimiento,
        fecha_contrato,
        sueldo
    ) AS bono
FROM empleado;


-- Comprobar la vista

SELECT *
FROM vista_bonos_del_mes
ORDER BY bono DESC;


-- =========================================================
-- EJERCICIO 3
-- Base de datos: jardineria
-- Stored Procedure: sp_mayor_limite_credito
-- =========================================================

USE jardineria;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_mayor_limite_credito$$

CREATE PROCEDURE sp_mayor_limite_credito(
    IN lc DECIMAL(15,2)
)
BEGIN
    SELECT
        nombre_cliente,
        limite_credito
    FROM cliente
    WHERE limite_credito > lc
    ORDER BY limite_credito DESC;
END$$

DELIMITER ;


-- Probar la stored procedure

CALL sp_mayor_limite_credito(50000);

SELECT `nomina`.`fx_bonos_mes`(
    11, '2000/11/02', '2026/01/02', 1200.00
);

SELECT `nomina`.`fx_bonos_mes`(
    11, '2000/05/02', '2026/11/02', 1200.00
);

SELECT `nomina`.`fx_bonos_mes`(
    11, '2000/11/02', '2026/11/02', 1200.00
);