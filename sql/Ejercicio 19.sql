USE jardineria;

-- =====================================================
-- EJERCICIO 19: GESTIÓN DE USUARIOS
-- =====================================================

-- Eliminar los usuarios si ya existen
DROP USER IF EXISTS 'lector_jardineria'@'localhost';
DROP USER IF EXISTS 'gestor_ventas_jardineria'@'localhost';


-- =====================================================
-- 1. CREAR USUARIO LECTOR
-- =====================================================

CREATE USER 'lector_jardineria'@'localhost'
IDENTIFIED BY 'Lector2026!';


-- Permiso de lectura (SELECT) en toda la base de datos
GRANT SELECT
ON jardineria.*
TO 'lector_jardineria'@'localhost';


-- =====================================================
-- 2. CREAR USUARIO GESTOR DE PEDIDOS Y PAGOS
-- =====================================================

CREATE USER 'gestor_ventas_jardineria'@'localhost'
IDENTIFIED BY 'Gestor2026!';


-- Permiso de lectura en todas las tablas
GRANT SELECT
ON jardineria.*
TO 'gestor_ventas_jardineria'@'localhost';


-- Permisos INSERT y UPDATE solamente en pedido
GRANT INSERT, UPDATE
ON jardineria.pedido
TO 'gestor_ventas_jardineria'@'localhost';


-- Permisos INSERT y UPDATE solamente en pago
GRANT INSERT, UPDATE
ON jardineria.pago
TO 'gestor_ventas_jardineria'@'localhost';


-- =====================================================
-- 3. VERIFICAR LOS PERMISOS
-- =====================================================

SHOW GRANTS FOR 'lector_jardineria'@'localhost';

SHOW GRANTS FOR 'gestor_ventas_jardineria'@'localhost';


USE jardineria;

-- =====================================================
-- EJERCICIO 19
-- COMPROBACIÓN COMPLETA DE PERMISOS
-- =====================================================


-- =====================================================
-- 1. VERIFICAR PERMISOS DEL USUARIO LECTOR
-- =====================================================

SHOW GRANTS FOR 'lector_jardineria'@'localhost';


-- =====================================================
-- 2. VERIFICAR PERMISOS DEL USUARIO GESTOR
-- =====================================================

SHOW GRANTS FOR 'gestor_ventas_jardineria'@'localhost';


-- =====================================================
-- 3. COMPROBAR QUE EL USUARIO LECTOR PUEDE CONSULTAR
-- =====================================================

-- Ejecutar estas consultas desde la conexión
-- Lector Jardineria

SELECT *
FROM cliente;

SELECT *
FROM pedido;

SELECT *
FROM pago;


-- =====================================================
-- 4. COMPROBAR QUE EL LECTOR NO PUEDE INSERTAR
-- =====================================================

-- Ejecutar desde la conexión Lector Jardineria.
-- Debe producir error de permisos.

INSERT INTO pago (
    fk_cliente,
    forma_pago,
    id_transaccion,
    fecha_pago,
    total
)
VALUES (
    1,
    'PayPal',
    'TEST-LECTOR-19',
    '2026-12-01',
    100.00
);


-- =====================================================
-- 5. COMPROBAR QUE EL GESTOR PUEDE CONSULTAR
-- =====================================================

-- Ejecutar desde la conexión Gestor Ventas Jardineria

SELECT *
FROM pedido;

SELECT *
FROM pago;


-- =====================================================
-- 6. COMPROBAR QUE EL GESTOR NO PUEDE BORRAR
-- =====================================================

-- Ejecutar desde la conexión Gestor Ventas Jardineria.
-- Debe producir error de permisos.

DELETE FROM pago
WHERE id_transaccion = 'TEST-LECTOR-19';


-- =====================================================
-- 7. COMPROBAR QUE EL GESTOR NO PUEDE MODIFICAR
-- OTRAS TABLAS
-- =====================================================

-- Debe producir error de permisos.

UPDATE cliente
SET nombre_cliente = nombre_cliente
WHERE codigo_cliente = 1;


-- =====================================================
-- 8. COMPROBAR QUE EL GESTOR PUEDE INSERTAR Y
-- ACTUALIZAR EN PEDIDO Y PAGO
-- =====================================================

-- Estos permisos se verifican con SHOW GRANTS.
-- Para no modificar datos reales, no ejecutamos
-- INSERT ni UPDATE sobre registros reales.


USE jardineria;

SELECT *
FROM cliente;

-- Debe dar error de permisos
INSERT INTO pago (
    fk_cliente,
    forma_pago,
    id_transaccion,
    fecha_pago,
    total
)
VALUES (
    1,
    'PayPal',
    'TEST-LECTOR-19',
    '2026-12-01',
    100.00
);