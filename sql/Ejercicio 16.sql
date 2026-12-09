
-- =========================================================
-- EJERCICIO 16. STORED PROCEDURES
-- =========================================================


-- =========================================================
-- EJERCICIO 1
-- Base de datos: nomina
-- Procedimiento: sp_empleados_departamento
-- =========================================================

USE nomina;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_empleados_departamento$$

CREATE PROCEDURE sp_empleados_departamento(
    IN p_pk_departamento INT
)
BEGIN
    DECLARE v_departamento VARCHAR(50) DEFAULT NULL;
    DECLARE v_num_empleados INT DEFAULT 0;

    -- Comprobar si existe el departamento
    SELECT departamento
    INTO v_departamento
    FROM departamento
    WHERE pk_departamento = p_pk_departamento
    LIMIT 1;

    IF v_departamento IS NULL THEN

        SELECT 'El departamento no existe' AS mensaje;

    ELSE

        -- Comprobar si tiene empleados
        SELECT COUNT(*)
        INTO v_num_empleados
        FROM empleado
        WHERE fk_departamento = p_pk_departamento;

        IF v_num_empleados = 0 THEN

            SELECT 'El departamento no tiene empleados' AS mensaje;

        ELSE

            SELECT
                e.pk_empleado,
                CONCAT(e.nombre, ' ', e.apellido) AS nombre_completo,
                e.fk_departamento,
                d.departamento AS nombre_departamento
            FROM empleado AS e
            INNER JOIN departamento AS d
                ON e.fk_departamento = d.pk_departamento
            WHERE e.fk_departamento = p_pk_departamento
            ORDER BY e.apellido, e.nombre;

        END IF;

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- EJERCICIO 2
-- Base de datos: jardineria
-- Procedimiento: sp_clasificar_stock_producto
-- =========================================================

USE jardineria;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_clasificar_stock_producto$$

CREATE PROCEDURE sp_clasificar_stock_producto(
    IN p_codigo_producto VARCHAR(15),
    OUT p_estado_stock VARCHAR(30)
)
BEGIN
    DECLARE v_stock INT DEFAULT NULL;

    -- Buscar el producto por su clave pk_producto
    SELECT cantidad_en_stock
    INTO v_stock
    FROM producto
    WHERE pk_producto = p_codigo_producto
    LIMIT 1;

    IF v_stock IS NULL THEN

        SET p_estado_stock = 'Producto no encontrado';

    ELSEIF v_stock <= 0 THEN

        SET p_estado_stock = 'Sin stock';

    ELSEIF v_stock BETWEEN 1 AND 15 THEN

        SET p_estado_stock = 'Stock bajo';

    ELSE

        SET p_estado_stock = 'Stock disponible';

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- EJERCICIO 3
-- Base de datos: jardineria
-- Procedimiento: sp_evaluar_cliente_pagos
-- =========================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_evaluar_cliente_pagos$$

CREATE PROCEDURE sp_evaluar_cliente_pagos(
    IN p_codigo_cliente VARCHAR(15)
)
BEGIN
    DECLARE v_nombre_cliente VARCHAR(100) DEFAULT NULL;
    DECLARE v_total_pagado DECIMAL(15,2) DEFAULT 0.00;
    DECLARE v_categoria VARCHAR(30) DEFAULT NULL;

    -- Comprobar si existe el cliente
    SELECT nombre_cliente
    INTO v_nombre_cliente
    FROM cliente
    WHERE pk_cliente = p_codigo_cliente
    LIMIT 1;

    IF v_nombre_cliente IS NULL THEN

        SELECT 'Cliente no encontrado' AS mensaje;

    ELSE

        -- Sumar pagos; si no tiene pagos, devolver 0
        SELECT COALESCE(SUM(total), 0.00)
        INTO v_total_pagado
        FROM pago
        WHERE fk_cliente = p_codigo_cliente;

        -- Clasificar al cliente con CASE
        SET v_categoria = CASE
            WHEN v_total_pagado < 1000
                THEN 'Cliente inicial'
            WHEN v_total_pagado <= 10000
                THEN 'Cliente habitual'
            ELSE 'Cliente VIP'
        END;

        SELECT
            v_nombre_cliente AS nombre_cliente,
            v_total_pagado AS total_pagado,
            v_categoria AS categoria;

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- EJERCICIO 4
-- Base de datos: jardineria
-- Procedimiento: sp_generar_fechas_sin_pedidos
-- Bucle: REPEAT
-- =========================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos$$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos(
    IN p_anio INT
)
BEGIN
    DECLARE v_hay_pedidos INT DEFAULT 0;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- Crear tabla permanente de calendario
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE NOT NULL,
        PRIMARY KEY (fecha)
    );

    DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

    -- Comprobar si hay pedidos en el año
    SELECT COUNT(*)
    INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    IF v_hay_pedidos = 0 THEN

        SELECT CONCAT(
            'No hay pedidos en el año ',
            p_anio
        ) AS mensaje;

    ELSE

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'),
            '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'),
            '%Y-%m-%d'
        );

        -- Rellenar el calendario con REPEAT
        REPEAT

            INSERT IGNORE INTO calendario_fechas(fecha)
            VALUES (v_fecha);

            SET v_fecha = DATE_ADD(
                v_fecha,
                INTERVAL 1 DAY
            );

        UNTIL v_fecha > v_fecha_fin
        END REPEAT;

        -- Crear tabla temporal de fechas sin pedidos
        CREATE TEMPORARY TABLE fechas_sin_pedidos (
            fecha DATE NOT NULL,
            dia_semana VARCHAR(10) NOT NULL,
            PRIMARY KEY (fecha)
        );

        INSERT INTO fechas_sin_pedidos(
            fecha,
            dia_semana
        )
        SELECT
            cf.fecha,
            CASE WEEKDAY(cf.fecha)
                WHEN 0 THEN 'lunes'
                WHEN 1 THEN 'martes'
                WHEN 2 THEN 'miércoles'
                WHEN 3 THEN 'jueves'
                WHEN 4 THEN 'viernes'
                WHEN 5 THEN 'sábado'
                WHEN 6 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas AS cf
        WHERE cf.fecha BETWEEN
            STR_TO_DATE(
                CONCAT(p_anio, '-01-01'),
                '%Y-%m-%d'
            )
            AND STR_TO_DATE(
                CONCAT(p_anio, '-12-31'),
                '%Y-%m-%d'
            )
        AND NOT EXISTS (
            SELECT 1
            FROM pedido AS p
            WHERE DATE(p.fecha_pedido) = cf.fecha
        )
        ORDER BY cf.fecha;

        SELECT
            fecha,
            dia_semana
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- EJERCICIO 5
-- Base de datos: jardineria
-- Procedimiento: sp_generar_fechas_sin_pedidos_while
-- Bucle: WHILE
-- =========================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_while$$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_while(
    IN p_anio INT
)
BEGIN
    DECLARE v_hay_pedidos INT DEFAULT 0;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- Crear tabla permanente de calendario
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE NOT NULL,
        PRIMARY KEY (fecha)
    );

    DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

    -- Comprobar si hay pedidos en el año
    SELECT COUNT(*)
    INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    IF v_hay_pedidos = 0 THEN

        SELECT CONCAT(
            'No hay pedidos en el año ',
            p_anio
        ) AS mensaje;

    ELSE

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'),
            '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'),
            '%Y-%m-%d'
        );

        -- Rellenar el calendario con WHILE
        WHILE v_fecha <= v_fecha_fin DO

            INSERT IGNORE INTO calendario_fechas(fecha)
            VALUES (v_fecha);

            SET v_fecha = DATE_ADD(
                v_fecha,
                INTERVAL 1 DAY
            );

        END WHILE;

        -- Crear tabla temporal de fechas sin pedidos
        CREATE TEMPORARY TABLE fechas_sin_pedidos (
            fecha DATE NOT NULL,
            dia_semana VARCHAR(10) NOT NULL,
            PRIMARY KEY (fecha)
        );

        INSERT INTO fechas_sin_pedidos(
            fecha,
            dia_semana
        )
        SELECT
            cf.fecha,
            CASE WEEKDAY(cf.fecha)
                WHEN 0 THEN 'lunes'
                WHEN 1 THEN 'martes'
                WHEN 2 THEN 'miércoles'
                WHEN 3 THEN 'jueves'
                WHEN 4 THEN 'viernes'
                WHEN 5 THEN 'sábado'
                WHEN 6 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas AS cf
        WHERE cf.fecha BETWEEN
            STR_TO_DATE(
                CONCAT(p_anio, '-01-01'),
                '%Y-%m-%d'
            )
            AND STR_TO_DATE(
                CONCAT(p_anio, '-12-31'),
                '%Y-%m-%d'
            )
        AND NOT EXISTS (
            SELECT 1
            FROM pedido AS p
            WHERE DATE(p.fecha_pedido) = cf.fecha
        )
        ORDER BY cf.fecha;

        SELECT
            fecha,
            dia_semana
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- EJERCICIO 6
-- Base de datos: jardineria
-- Procedimiento: sp_generar_fechas_sin_pedidos_loop
-- Bucle: LOOP con etiqueta y LEAVE
-- =========================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_generar_fechas_sin_pedidos_loop$$

CREATE PROCEDURE sp_generar_fechas_sin_pedidos_loop(
    IN p_anio INT
)
BEGIN
    DECLARE v_hay_pedidos INT DEFAULT 0;
    DECLARE v_fecha DATE;
    DECLARE v_fecha_fin DATE;

    -- Crear tabla permanente de calendario
    CREATE TABLE IF NOT EXISTS calendario_fechas (
        fecha DATE NOT NULL,
        PRIMARY KEY (fecha)
    );

    DROP TEMPORARY TABLE IF EXISTS fechas_sin_pedidos;

    -- Comprobar si hay pedidos en el año
    SELECT COUNT(*)
    INTO v_hay_pedidos
    FROM pedido
    WHERE YEAR(fecha_pedido) = p_anio;

    IF v_hay_pedidos = 0 THEN

        SELECT CONCAT(
            'No hay pedidos en el año ',
            p_anio
        ) AS mensaje;

    ELSE

        SET v_fecha = STR_TO_DATE(
            CONCAT(p_anio, '-01-01'),
            '%Y-%m-%d'
        );

        SET v_fecha_fin = STR_TO_DATE(
            CONCAT(p_anio, '-12-31'),
            '%Y-%m-%d'
        );

        -- Rellenar el calendario con LOOP
        bucle_fechas: LOOP

            IF v_fecha > v_fecha_fin THEN
                LEAVE bucle_fechas;
            END IF;

            INSERT IGNORE INTO calendario_fechas(fecha)
            VALUES (v_fecha);

            SET v_fecha = DATE_ADD(
                v_fecha,
                INTERVAL 1 DAY
            );

        END LOOP bucle_fechas;

        -- Crear tabla temporal de fechas sin pedidos
        CREATE TEMPORARY TABLE fechas_sin_pedidos (
            fecha DATE NOT NULL,
            dia_semana VARCHAR(10) NOT NULL,
            PRIMARY KEY (fecha)
        );

        INSERT INTO fechas_sin_pedidos(
            fecha,
            dia_semana
        )
        SELECT
            cf.fecha,
            CASE WEEKDAY(cf.fecha)
                WHEN 0 THEN 'lunes'
                WHEN 1 THEN 'martes'
                WHEN 2 THEN 'miércoles'
                WHEN 3 THEN 'jueves'
                WHEN 4 THEN 'viernes'
                WHEN 5 THEN 'sábado'
                WHEN 6 THEN 'domingo'
            END AS dia_semana
        FROM calendario_fechas AS cf
        WHERE cf.fecha BETWEEN
            STR_TO_DATE(
                CONCAT(p_anio, '-01-01'),
                '%Y-%m-%d'
            )
            AND STR_TO_DATE(
                CONCAT(p_anio, '-12-31'),
                '%Y-%m-%d'
            )
        AND NOT EXISTS (
            SELECT 1
            FROM pedido AS p
            WHERE DATE(p.fecha_pedido) = cf.fecha
        )
        ORDER BY cf.fecha;

        SELECT
            fecha,
            dia_semana
        FROM fechas_sin_pedidos
        ORDER BY fecha;

    END IF;

END$$

DELIMITER ;


-- =========================================================
-- PRUEBAS DE LOS 6 EJERCICIOS
-- =========================================================


-- Ejercicio 1
USE nomina;

CALL sp_empleados_departamento(1);


-- Ejercicio 2
USE jardineria;

SET @estado_stock = NULL;

CALL sp_clasificar_stock_producto(
    'FR-1',
    @estado_stock
);

SELECT @estado_stock AS estado_stock;


-- Ejercicio 3
CALL sp_evaluar_cliente_pagos('1');


-- Ejercicio 4: REPEAT
CALL sp_generar_fechas_sin_pedidos(2008);


-- Ejercicio 5: WHILE
CALL sp_generar_fechas_sin_pedidos_while(2008);


-- Ejercicio 6: LOOP
CALL sp_generar_fechas_sin_pedidos_loop(2008);


-- =========================================================
-- FIN DEL EJERCICIO 16
-- =========================================================