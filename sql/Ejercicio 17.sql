-- =========================================================
-- EJERCICIO 17. STORED PROCEDURES
-- CURSOR + NOT FOUND HANDLER
-- Base de datos: jardineria
-- =========================================================

USE jardineria;

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_calcular_bonificaciones_empleados$$

CREATE PROCEDURE sp_calcular_bonificaciones_empleados()
BEGIN

    -- =====================================================
    -- 1. DECLARACIONES
    -- Todas deben ir antes de las sentencias ejecutables
    -- =====================================================

    DECLARE v_fin INT DEFAULT 0;

    DECLARE v_codigo_empleado INT;
    DECLARE v_nombre_completo VARCHAR(160);
    DECLARE v_total_cobrado DECIMAL(15,2);

    DECLARE v_porcentaje_bono DECIMAL(5,2);
    DECLARE v_importe_bono DECIMAL(15,2);

    -- Cursor: empleados con clientes que tienen pagos
    DECLARE cur_empleados CURSOR FOR
        SELECT
            e.pk_empleado,
            CONCAT_WS(
                ' ',
                e.nombre,
                e.apellido1,
                e.apellido2
            ) AS nombre_completo,
            COALESCE(SUM(p.total), 0) AS total_cobrado
        FROM empleado AS e
        INNER JOIN cliente AS c
            ON c.fk_representante_ventas = e.pk_empleado
        INNER JOIN pago AS p
            ON p.fk_cliente = c.pk_cliente
        GROUP BY
            e.pk_empleado,
            e.nombre,
            e.apellido1,
            e.apellido2
        ORDER BY e.pk_empleado;

    -- Handler: indica cuando el cursor termina
    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_fin = 1;


    -- =====================================================
    -- 2. CREAR TABLA DE DESTINO
    -- =====================================================

    CREATE TABLE IF NOT EXISTS bonificacion_empleados (
        codigo_empleado INT PRIMARY KEY,
        nombre_completo VARCHAR(160),
        total_cobrado DECIMAL(15,2),
        porcentaje_bono DECIMAL(5,2),
        importe_bono DECIMAL(15,2)
    );

    -- Vaciar tabla antes de cada ejecución
    TRUNCATE TABLE bonificacion_empleados;


    -- =====================================================
    -- 3. ABRIR CURSOR Y RECORRER LOS EMPLEADOS
    -- =====================================================

    OPEN cur_empleados;

    bucle_empleados: LOOP

        FETCH cur_empleados
        INTO
            v_codigo_empleado,
            v_nombre_completo,
            v_total_cobrado;

        -- Comprobar inmediatamente si terminó el cursor
        IF v_fin = 1 THEN
            LEAVE bucle_empleados;
        END IF;


        -- =================================================
        -- 4. CALCULAR PORCENTAJE DE BONIFICACIÓN
        -- =================================================

        IF v_total_cobrado > 50000 THEN

            SET v_porcentaje_bono = 5.00;

        ELSEIF v_total_cobrado >= 20000
            AND v_total_cobrado <= 50000 THEN

            SET v_porcentaje_bono = 3.00;

        ELSE

            SET v_porcentaje_bono = 1.00;

        END IF;


        -- Calcular importe de la bonificación
        SET v_importe_bono = ROUND(
            v_total_cobrado * (v_porcentaje_bono / 100),
            2
        );


        -- =================================================
        -- 5. INSERTAR RESULTADO EN LA TABLA
        -- =================================================

        INSERT INTO bonificacion_empleados (
            codigo_empleado,
            nombre_completo,
            total_cobrado,
            porcentaje_bono,
            importe_bono
        )
        VALUES (
            v_codigo_empleado,
            v_nombre_completo,
            v_total_cobrado,
            v_porcentaje_bono,
            v_importe_bono
        );

    END LOOP bucle_empleados;


    -- =====================================================
    -- 6. CERRAR CURSOR
    -- =====================================================

    CLOSE cur_empleados;

END$$

DELIMITER ;


-- =========================================================
-- PRUEBA DEL EJERCICIO 17
-- =========================================================

CALL sp_calcular_bonificaciones_empleados();

SELECT *
FROM bonificacion_empleados
ORDER BY total_cobrado DESC;


-- =========================================================
-- FIN DEL EJERCICIO 17
-- =========================================================