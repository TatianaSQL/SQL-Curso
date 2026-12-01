USE jardineria;

-- =====================================================
-- PUNTO 1
-- Crear la vista vista_contactos usando UNION
-- =====================================================

CREATE OR REPLACE VIEW vista_contactos AS

SELECT
    LEFT(c.nombre_cliente, 1) AS inicial,
    LPAD(c.pk_cliente, 3, '0') AS id,
    c.nombre_cliente AS contacto,
    'cliente' AS tipo,
    c.telefono AS telefono,
    c.nombre_cliente AS apellido_orden
FROM cliente c

UNION

SELECT
    LEFT(e.apellido1, 1) AS inicial,
    LPAD(e.pk_empleado, 3, '0') AS id,
    CONCAT(
        e.nombre, ' ',
        e.apellido1,
        IFNULL(CONCAT(' ', e.apellido2), '')
    ) AS contacto,
    'empleado' AS tipo,
    o.telefono AS telefono,
    e.apellido1 AS apellido_orden
FROM empleado e
INNER JOIN oficina o
    ON e.fk_oficina = o.pk_oficina;

-- Consultar la vista
SELECT *
FROM vista_contactos
ORDER BY apellido_orden;


-- =====================================================
-- PUNTO 2
-- Clientes con pedidos entregados pero sin pagos
-- Operación de conjunto: EXCEPT
-- =====================================================

CREATE OR REPLACE VIEW clientes_morosos AS

SELECT fk_cliente
FROM pedido
WHERE estado = 'Entregado'

EXCEPT

SELECT fk_cliente
FROM pago;


-- Consultar la vista
SELECT *
FROM clientes_morosos;


-- =====================================================
-- PUNTO 3
-- Mostrar los datos de clientes sin pagos
-- INNER JOIN con la vista clientes_morosos
-- =====================================================

SELECT
    c.pk_cliente,
    c.nombre_cliente,
    c.telefono,
    c.ciudad,
    c.pais
FROM cliente c
INNER JOIN clientes_morosos cm
    ON c.pk_cliente = cm.fk_cliente
ORDER BY c.nombre_cliente;


-- =====================================================
-- PUNTO 4.1
-- Clientes que tienen pagos y pedidos entregados
-- Operación de conjunto: INTERSECT
-- =====================================================

CREATE OR REPLACE VIEW clientes_con_pagos AS

SELECT fk_cliente
FROM pedido
WHERE estado = 'Entregado'

INTERSECT

SELECT fk_cliente
FROM pago;


-- Consultar la vista
SELECT *
FROM clientes_con_pagos;


-- =====================================================
-- PUNTO 4.2
-- Mostrar datos de clientes con pagos
-- Fecha e importe del pago
-- INNER JOIN
-- =====================================================

SELECT
    c.pk_cliente,
    c.nombre_cliente,
    c.telefono,
    c.ciudad,
    c.pais,
    p.fecha_pago,
    p.total
FROM cliente c
INNER JOIN clientes_con_pagos cp
    ON c.pk_cliente = cp.fk_cliente
INNER JOIN pago p
    ON c.pk_cliente = p.fk_cliente
ORDER BY c.nombre_cliente, p.fecha_pago;