-- EJERCICIO 20. EVENTOS
-- Preparación de tienda_eventos + creación, comprobación y gestión de eventos.
-- ATENCIÓN: el bloque de preparación elimina y vuelve a crear tienda_eventos.
-- Ejecuta este archivo completo una sola vez para preparar el ejercicio.

DROP DATABASE IF EXISTS tienda_eventos;
CREATE DATABASE tienda_eventos;
USE tienda_eventos;

-- 1. TABLAS Y DATOS DE PRUEBA (tienda_eventos.sql)

CREATE TABLE productos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    en_oferta BOOLEAN DEFAULT FALSE
);

CREATE TABLE registros_auditoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    accion VARCHAR(150) NOT NULL,
    fecha_registro DATETIME NOT NULL
);

CREATE TABLE carritos_abandonados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    fecha_creacion DATETIME NOT NULL
);

INSERT INTO productos (nombre, precio, en_oferta) VALUES
('Teclado Mecánico', 85.00, FALSE),
('Ratón Inalámbrico', 45.00, FALSE),
('Monitor 27"', 260.00, FALSE);

INSERT INTO registros_auditoria (accion, fecha_registro) VALUES
('Inicio de sesión admin', NOW() - INTERVAL 45 DAY),
('Cambio de tarifa', NOW() - INTERVAL 15 DAY),
('Exportación de catálogo', NOW() - INTERVAL 2 DAY);

INSERT INTO carritos_abandonados (usuario_id, fecha_creacion) VALUES
(101, NOW() - INTERVAL 10 DAY),
(102, NOW() - INTERVAL 5 DAY),
(103, NOW() - INTERVAL 1 DAY);

-- 2. COMPROBAR Y ACTIVAR EVENT SCHEDULER
SHOW GLOBAL VARIABLES LIKE 'event_scheduler';

-- Requiere privilegios administrativos. Activo hasta reiniciar el servidor.
SET GLOBAL event_scheduler = ON;

SHOW GLOBAL VARIABLES LIKE 'event_scheduler';

-- 3. EVENTO DE UNA SOLA EJECUCIÓN: activar_oferta_flash
-- Se ejecuta dentro de 2 minutos y se conserva después de ejecutarse.
DROP EVENT IF EXISTS activar_oferta_flash;

CREATE EVENT activar_oferta_flash
ON SCHEDULE AT CURRENT_TIMESTAMP + INTERVAL 2 MINUTE
ON COMPLETION PRESERVE
DO
    UPDATE productos
    SET en_oferta = TRUE
    WHERE precio > 50.00;

-- 4. EVENTO DIARIO: limpiar_auditoria_antigua
-- Comienza mañana a las 02:00 y elimina registros de más de 30 días.
DROP EVENT IF EXISTS limpiar_auditoria_antigua;

CREATE EVENT limpiar_auditoria_antigua
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURRENT_DATE + INTERVAL 1 DAY, '02:00:00')
DO
    DELETE FROM registros_auditoria
    WHERE fecha_registro < NOW() - INTERVAL 30 DAY;

-- 5. EVENTO CADA 6 HORAS: depurar_carritos_campana
-- Empieza dentro de 1 hora y termina 7 días después de su inicio.
-- 169 horas desde ahora = 1 hora hasta el inicio + 168 horas de duración.
DROP EVENT IF EXISTS depurar_carritos_campana;

CREATE EVENT depurar_carritos_campana
ON SCHEDULE EVERY 6 HOUR
STARTS CURRENT_TIMESTAMP + INTERVAL 1 HOUR
ENDS CURRENT_TIMESTAMP + INTERVAL 169 HOUR
DO
    DELETE FROM carritos_abandonados
    WHERE fecha_creacion < NOW() - INTERVAL 7 DAY;

-- 6. CONSULTA Y VERIFICACIÓN DE METADATOS
SHOW EVENTS FROM tienda_eventos;

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    EVENT_DEFINITION,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';

-- 7. GESTIÓN Y CICLO DE VIDA
-- Deshabilitar temporalmente el evento diario sin eliminarlo.
ALTER EVENT limpiar_auditoria_antigua DISABLE;

-- Eliminar el evento de limpieza de carritos si existe.
DROP EVENT IF EXISTS depurar_carritos_campana;

-- 8. COMPROBACIÓN FINAL DEL ESTADO DE LOS EVENTOS
SHOW EVENTS FROM tienda_eventos;

SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    EVENT_DEFINITION,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos'
ORDER BY EVENT_NAME;


SELECT
    EVENT_NAME,
    STATUS,
    EVENT_TYPE,
    STARTS,
    ENDS
FROM INFORMATION_SCHEMA.EVENTS
WHERE EVENT_SCHEMA = 'tienda_eventos';


SELECT nombre, precio, en_oferta
FROM tienda_eventos.productos
WHERE precio > 50;
