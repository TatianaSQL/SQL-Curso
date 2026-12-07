USE alquiler_barcelona;

-- ============================================================================
-- PROYECTO: Mercado inmobiliario - alquiler en Barcelona
-- ARCHIVO: objetos_avanzados.sql
-- OBJETIVO: Implementar objetos avanzados de MySQL
-- ============================================================================


-- ============================================================================
-- 1. VIEWS (VISTAS)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1.1 VIEW: info_tablas
-- Muestra información sobre las columnas de las tablas de la base de datos.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW info_tablas AS
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE,
    COLUMN_KEY,
    ORDINAL_POSITION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'alquiler_barcelona';


-- ----------------------------------------------------------------------------
-- 1.2 VIEW: estructura_bbdd
-- Muestra la estructura de las tablas, incluyendo tipos de datos y restricciones.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW estructura_bbdd AS
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COLUMN_TYPE,
    IS_NULLABLE,
    COLUMN_KEY,
    EXTRA
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'alquiler_barcelona';


-- ----------------------------------------------------------------------------
-- 1.3 VIEW: registros_tablas
-- Muestra el número de registros existentes en cada tabla del proyecto.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW registros_tablas AS

SELECT
    'territorio' AS tabla,
    COUNT(*) AS total_registros
FROM territorio

UNION ALL

SELECT
    'periodo' AS tabla,
    COUNT(*) AS total_registros
FROM periodo

UNION ALL

SELECT
    'indicador' AS tabla,
    COUNT(*) AS total_registros
FROM indicador

UNION ALL

SELECT
    'observacion' AS tabla,
    COUNT(*) AS total_registros
FROM observacion;


-- ============================================================================
-- 2. TRIGGERS (DISPARADORES)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 2.0 Tabla auxiliar para registrar cambios en observacion.
-- Esta tabla almacena información sobre UPDATE y DELETE.
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS registro_cambios (

    id_cambio INT AUTO_INCREMENT PRIMARY KEY,

    tipo_operacion VARCHAR(10) NOT NULL,

    id_territorio INT,

    anio SMALLINT,

    id_indicador INT,

    valor_anterior DECIMAL(10,2),

    valor_nuevo DECIMAL(10,2),

    fecha_cambio DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    usuario_mysql VARCHAR(255) NOT NULL

);


-- ----------------------------------------------------------------------------
-- 2.1 TRIGGER: trg_observacion_update
-- Registra los valores anteriores y nuevos cuando se modifica una observacion.
-- ----------------------------------------------------------------------------

DELIMITER $$

CREATE TRIGGER trg_observacion_update
AFTER UPDATE ON observacion
FOR EACH ROW
BEGIN

    INSERT INTO registro_cambios (
        tipo_operacion,
        id_territorio,
        anio,
        id_indicador,
        valor_anterior,
        valor_nuevo,
        fecha_cambio,
        usuario_mysql
    )
    VALUES (
        'UPDATE',
        OLD.id_territorio,
        OLD.anio,
        OLD.id_indicador,
        OLD.valor,
        NEW.valor,
        CURRENT_TIMESTAMP,
        CURRENT_USER()
    );

END$$

DELIMITER ;


-- ----------------------------------------------------------------------------
-- 2.2 TRIGGER: trg_observacion_delete
-- Registra la información de una observacion antes de eliminarla.
-- ----------------------------------------------------------------------------

DELIMITER $$

CREATE TRIGGER trg_observacion_delete
BEFORE DELETE ON observacion
FOR EACH ROW
BEGIN

    INSERT INTO registro_cambios (
        tipo_operacion,
        id_territorio,
        anio,
        id_indicador,
        valor_anterior,
        valor_nuevo,
        fecha_cambio,
        usuario_mysql
    )
    VALUES (
        'DELETE',
        OLD.id_territorio,
        OLD.anio,
        OLD.id_indicador,
        OLD.valor,
        NULL,
        CURRENT_TIMESTAMP,
        CURRENT_USER()
    );

END$$

DELIMITER ;


-- ============================================================================
-- 3. FUNCIONES DEFINIDAS POR EL USUARIO (UDF)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 3.1 FUNCTION: fn_precio_alquiler
-- Devuelve el precio medio del alquiler de un territorio en un año determinado.
-- ----------------------------------------------------------------------------

DELIMITER $$

CREATE FUNCTION fn_precio_alquiler(
    p_territorio VARCHAR(150),
    p_anio SMALLINT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN

    DECLARE v_precio DECIMAL(10,2);

    SELECT o.valor
    INTO v_precio
    FROM observacion o
    INNER JOIN territorio t
        ON o.id_territorio = t.id_territorio
    INNER JOIN indicador i
        ON o.id_indicador = i.id_indicador
    WHERE t.nombre_territorio = p_territorio
      AND o.anio = p_anio
      AND i.nombre_indicador = 'Precio medio del alquiler de viviendas'
    LIMIT 1;

    RETURN v_precio;

END$$

DELIMITER ;


-- ----------------------------------------------------------------------------
-- 3.2 FUNCTION: fn_variacion_porcentual
-- Calcula la variación porcentual del alquiler entre dos años.
-- ----------------------------------------------------------------------------

DELIMITER $$

CREATE FUNCTION fn_variacion_porcentual(
    p_territorio VARCHAR(150),
    p_anio_inicial SMALLINT,
    p_anio_final SMALLINT
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN

    DECLARE v_precio_inicial DECIMAL(10,2);

    DECLARE v_precio_final DECIMAL(10,2);

    DECLARE v_variacion DECIMAL(10,2);

    SET v_precio_inicial = fn_precio_alquiler(
        p_territorio,
        p_anio_inicial
    );

    SET v_precio_final = fn_precio_alquiler(
        p_territorio,
        p_anio_final
    );

    IF v_precio_inicial IS NULL
       OR v_precio_final IS NULL
       OR v_precio_inicial = 0 THEN

        RETURN NULL;

    END IF;

    SET v_variacion =
        ((v_precio_final - v_precio_inicial)
        / v_precio_inicial) * 100;

    RETURN ROUND(v_variacion, 2);

END$$

DELIMITER ;


-- ============================================================================
-- 4. PROCEDIMIENTO ALMACENADO Y TRANSACCIÓN
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 4.1 PROCEDURE: sp_mantenimiento_registro_cambios
-- Elimina registros antiguos de la tabla de auditoría.
-- Utiliza una transacción para garantizar la integridad de la operación.
-- ----------------------------------------------------------------------------

DELIMITER $$

CREATE PROCEDURE sp_mantenimiento_registro_cambios()

BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN

        ROLLBACK;

        RESIGNAL;

    END;

    START TRANSACTION;

    DELETE FROM registro_cambios
    WHERE fecha_cambio < DATE_SUB(
        CURRENT_TIMESTAMP,
        INTERVAL 365 DAY
    );

    COMMIT;

END$$

DELIMITER ;


-- ============================================================================
-- 5. EVENTO PROGRAMADO (EVENT)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 5.1 EVENT: ev_mantenimiento_registro_cambios
-- Ejecuta el procedimiento de mantenimiento diariamente.
-- ----------------------------------------------------------------------------

CREATE EVENT IF NOT EXISTS ev_mantenimiento_registro_cambios

ON SCHEDULE EVERY 1 DAY

STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY

DO

CALL sp_mantenimiento_registro_cambios();


-- ============================================================================
-- 6. ROLES Y USUARIOS
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 6.1 ROLE: administrador
-- Permite consultar, insertar, modificar y eliminar datos.
-- ----------------------------------------------------------------------------

CREATE ROLE IF NOT EXISTS 'administrador';

GRANT SELECT, INSERT, UPDATE, DELETE
ON alquiler_barcelona.*
TO 'administrador';


-- ----------------------------------------------------------------------------
-- 6.2 ROLE: usuario
-- Permite únicamente consultar información de la base de datos.
-- ----------------------------------------------------------------------------

CREATE ROLE IF NOT EXISTS 'usuario';

GRANT SELECT
ON alquiler_barcelona.*
TO 'usuario';


-- ----------------------------------------------------------------------------
-- 6.3 Creación de usuarios de ejemplo.
-- Las contraseñas deben cambiarse antes de utilizar estos usuarios.
-- ----------------------------------------------------------------------------

CREATE USER IF NOT EXISTS 'admin_proyecto'@'localhost'
IDENTIFIED BY 'Cambiar_Clave_Admin_2026!';

CREATE USER IF NOT EXISTS 'consulta_proyecto'@'localhost'
IDENTIFIED BY 'Cambiar_Clave_Consulta_2026!';


-- ----------------------------------------------------------------------------
-- 6.4 Asignación de roles a los usuarios.
-- ----------------------------------------------------------------------------

GRANT 'administrador'
TO 'admin_proyecto'@'localhost';

GRANT 'usuario'
TO 'consulta_proyecto'@'localhost';


-- ----------------------------------------------------------------------------
-- 6.5 Activación automática de los roles por defecto.
-- ----------------------------------------------------------------------------

SET DEFAULT ROLE 'administrador'
TO 'admin_proyecto'@'localhost';

SET DEFAULT ROLE 'usuario'
TO 'consulta_proyecto'@'localhost';


-- ============================================================================
-- FIN DEL ARCHIVO: objetos_avanzados.sql
-- ============================================================================
