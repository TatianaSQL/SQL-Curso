USE jardineria;

-- =====================================================
-- EJERCICIO 18
-- Procedimiento: sp_insertar_pago_simple
-- =====================================================

DROP PROCEDURE IF EXISTS sp_insertar_pago_simple;

DELIMITER $$

CREATE PROCEDURE sp_insertar_pago_simple(
    IN p_codigo_cliente INT,
    IN p_forma_pago VARCHAR(40),
    IN p_id_transaccion VARCHAR(50),
    IN p_fecha_pago DATE,
    IN p_total DECIMAL(15,2)
)
BEGIN

    -- Control de errores SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;

        SELECT
            'Error al insertar el pago. Se ha hecho ROLLBACK.'
            AS mensaje;
    END;

    -- Comprobar que el importe sea positivo
    IF p_total <= 0 THEN

        SELECT
            'El importe debe ser mayor que 0.'
            AS mensaje;

    ELSE

        -- Iniciar transacción
        START TRANSACTION;

        -- Insertar el pago
        INSERT INTO pago (
            fk_cliente,
            forma_pago,
            id_transaccion,
            fecha_pago,
            total
        )
        VALUES (
            p_codigo_cliente,
            p_forma_pago,
            p_id_transaccion,
            p_fecha_pago,
            p_total
        );

        -- Confirmar la transacción
        COMMIT;

        SELECT
            'Pago insertado correctamente.'
            AS mensaje;

    END IF;

END$$

DELIMITER ;


-- =====================================================
-- COMPROBACIÓN 1
-- Verificar que el procedimiento existe
-- =====================================================

SHOW PROCEDURE STATUS
WHERE Db = 'jardineria'
  AND Name = 'sp_insertar_pago_simple';


-- =====================================================
-- COMPROBACIÓN 2
-- Mostrar el código del procedimiento
-- =====================================================

SHOW CREATE PROCEDURE sp_insertar_pago_simple;

USE jardineria;

-- =====================================================
-- PREPARACIÓN DE LAS PRUEBAS
-- Obtener un cliente existente desde la tabla pago
-- =====================================================

SET @cliente_valido = (
    SELECT fk_cliente
    FROM pago
    LIMIT 1
);

SELECT @cliente_valido AS cliente_valido;


-- =====================================================
-- Eliminar pagos de pruebas anteriores
-- =====================================================

DELETE FROM pago
WHERE id_transaccion IN (
    'TEST-1',
    'TEST-2',
    'TEST-OK-18'
);


-- =====================================================
-- PRUEBA 1
-- Importe negativo: no debe insertar
-- =====================================================

CALL sp_insertar_pago_simple(
    @cliente_valido,
    'PayPal',
    'TEST-1',
    '2026-12-01',
    -10.00
);


-- Comprobar que TEST-1 no existe

SELECT *
FROM pago
WHERE id_transaccion = 'TEST-1';


-- =====================================================
-- PRUEBA 2
-- Cliente inexistente: debe hacer ROLLBACK
-- =====================================================

CALL sp_insertar_pago_simple(
    999999,
    'PayPal',
    'TEST-2',
    '2026-12-01',
    150.00
);


-- Comprobar que TEST-2 no existe

SELECT *
FROM pago
WHERE id_transaccion = 'TEST-2';


-- =====================================================
-- PRUEBA 3
-- Inserción correcta
-- =====================================================

CALL sp_insertar_pago_simple(
    @cliente_valido,
    'PayPal',
    'TEST-OK-18',
    '2026-12-01',
    150.00
);


-- Comprobar que el pago se insertó correctamente

SELECT *
FROM pago
WHERE id_transaccion = 'TEST-OK-18';


-- =====================================================
-- COMPROBACIÓN FINAL
-- =====================================================

SELECT
    id_transaccion,
    fk_cliente,
    forma_pago,
    fecha_pago,
    total
FROM pago
WHERE id_transaccion IN (
    'TEST-1',
    'TEST-2',
    'TEST-OK-18'
);