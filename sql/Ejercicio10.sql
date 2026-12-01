USE jardineria;

-- =====================================================
-- PUNTO 1
-- Crear la vista pedidos_no_entregados
-- =====================================================

CREATE VIEW pedidos_no_entregados AS
SELECT
    p.pk_pedido,
    p.fecha_pedido,
    c.nombre_cliente,
    p.estado
FROM pedido p
INNER JOIN cliente c
    ON p.fk_cliente = c.pk_cliente
WHERE p.estado <> 'Entregado'
ORDER BY p.estado;


-- =====================================================
-- PUNTO 2
-- Crear la vista listado_pagos_clientes
-- =====================================================

CREATE VIEW listado_pagos_clientes AS
SELECT
    CONCAT(c.nombre_contacto, ' ', c.apellido_contacto) AS nombre_completo,
    c.telefono,
    c.ciudad,
    c.pais,
    p.fecha_pago,
    p.total,
    p.id_transaccion
FROM cliente c
LEFT JOIN pago p
    ON c.pk_cliente = p.fk_cliente;


-- =====================================================
-- PUNTO 3
-- Crear la vista listado_pedidos_clientes
-- =====================================================

CREATE VIEW listado_pedidos_clientes AS
SELECT
    c.pk_cliente,
    CONCAT(c.nombre_contacto, ' ', c.apellido_contacto) AS nombre_completo,
    c.telefono,
    c.ciudad,
    c.pais,
    p.pk_pedido,
    p.fecha_pedido,
    p.fecha_esperada,
    p.fecha_entrega
FROM cliente c
LEFT JOIN pedido p
    ON c.pk_cliente = p.fk_cliente;


-- =====================================================
-- PUNTO 4
-- Crear variable @ciudad y consultar Madrid
-- =====================================================

SET @ciudad = 'Madrid';

SELECT *
FROM listado_pagos_clientes
WHERE ciudad = @ciudad
  AND fecha_pago IS NOT NULL;


-- =====================================================
-- PUNTO 5
-- Cambiar variable @ciudad a Miami
-- =====================================================

SET @ciudad = 'Miami';

SELECT *
FROM listado_pagos_clientes
WHERE ciudad = @ciudad
  AND fecha_pago IS NOT NULL;


-- =====================================================
-- PUNTO 6
-- Crear 8 vistas basadas en Ejercicio 9
-- 4 vistas en NOMINA y 4 en JARDINERIA
-- =====================================================


-- -----------------------------------------------------
-- BASE DE DATOS NOMINA
-- -----------------------------------------------------

USE nomina;


-- VIEW 1: Empleados con más de 20 años en la empresa

CREATE VIEW vista_nomina_antiguedad_20 AS
SELECT
    e.nombre,
    e.apellido,
    c.cargo,
    d.departamento,
    e.fecha_contrato
FROM empleado e
INNER JOIN cargo c
    ON e.fk_cargo = c.pk_cargo
INNER JOIN departamento d
    ON e.fk_departamento = d.pk_departamento
WHERE TIMESTAMPDIFF(YEAR, e.fecha_contrato, CURDATE()) > 20;


-- VIEW 2: Empleados solteros, divorciados o viudos
-- con más de un hijo

CREATE VIEW vista_nomina_estado_hijos AS
SELECT
    e.nombre,
    e.apellido,
    TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE()) AS edad,
    c.cargo,
    d.departamento
FROM empleado e
INNER JOIN cargo c
    ON e.fk_cargo = c.pk_cargo
INNER JOIN departamento d
    ON e.fk_departamento = d.pk_departamento
WHERE e.estado_civil IN ('Soltero', 'Divorciado', 'Viudo')
  AND e.hijos > 1;


-- VIEW 3: Departamentos con y sin empleados

CREATE VIEW vista_nomina_departamentos_empleados AS
SELECT
    d.pk_departamento,
    d.departamento,
    e.pk_empleado,
    e.nombre,
    e.apellido
FROM departamento d
LEFT JOIN empleado e
    ON d.pk_departamento = e.fk_departamento;


-- VIEW 4: Cargos con y sin empleados

CREATE VIEW vista_nomina_cargos_empleados AS
SELECT
    c.pk_cargo,
    c.cargo,
    e.nombre,
    e.apellido,
    TIMESTAMPDIFF(YEAR, e.fecha_nacimiento, CURDATE()) AS edad,
    e.estado_civil
FROM cargo c
LEFT JOIN empleado e
    ON c.pk_cargo = e.fk_cargo;


-- -----------------------------------------------------
-- BASE DE DATOS JARDINERIA
-- -----------------------------------------------------

USE jardineria;


-- VIEW 5: Clientes sin pagos, representantes y ciudad

CREATE VIEW vista_jardineria_clientes_sin_pagos AS
SELECT
    c.nombre_cliente,
    e.nombre,
    e.apellido1,
    e.apellido2,
    o.ciudad
FROM cliente c
LEFT JOIN pago p
    ON c.pk_cliente = p.fk_cliente
INNER JOIN empleado e
    ON c.fk_representante_ventas = e.pk_empleado
INNER JOIN oficina o
    ON e.fk_oficina = o.pk_oficina
WHERE p.fk_cliente IS NULL;


-- VIEW 6: Clientes y gamas de productos comprados

CREATE VIEW vista_jardineria_clientes_gamas AS
SELECT DISTINCT
    c.nombre_cliente,
    g.gama
FROM cliente c
INNER JOIN pedido p
    ON c.pk_cliente = p.fk_cliente
INNER JOIN detalle_pedido dp
    ON p.pk_pedido = dp.fk_pedido
INNER JOIN producto pr
    ON dp.fk_producto = pr.pk_producto
INNER JOIN gama_producto g
    ON pr.fk_gama = g.pk_gama;


-- VIEW 7: Oficinas sin representantes de clientes
-- que compraron productos de la gama Frutales

CREATE VIEW vista_jardineria_oficinas_sin_frutales AS
SELECT
    o.pk_oficina,
    o.ciudad,
    o.pais,
    o.linea_direccion1,
    o.linea_direccion2
FROM oficina o
WHERE NOT EXISTS (
    SELECT 1
    FROM empleado e
    INNER JOIN cliente c
        ON e.pk_empleado = c.fk_representante_ventas
    INNER JOIN pedido p
        ON c.pk_cliente = p.fk_cliente
    INNER JOIN detalle_pedido dp
        ON p.pk_pedido = dp.fk_pedido
    INNER JOIN producto pr
        ON dp.fk_producto = pr.pk_producto
    INNER JOIN gama_producto g
        ON pr.fk_gama = g.pk_gama
    WHERE e.fk_oficina = o.pk_oficina
      AND g.gama = 'Frutales'
);


-- VIEW 8: Empleados sin clientes y sus jefes

CREATE VIEW vista_jardineria_empleados_sin_clientes_jefes AS
SELECT
    e.pk_empleado,
    e.nombre,
    e.apellido1,
    e.apellido2,
    j.nombre AS jefe,
    j.apellido1 AS apellido_jefe
FROM empleado e
LEFT JOIN cliente c
    ON e.pk_empleado = c.fk_representante_ventas
LEFT JOIN empleado j
    ON e.fk_jefe = j.pk_empleado
WHERE c.pk_cliente IS NULL;


-- =====================================================
-- PUNTO 7
-- Eliminar la vista listado_pedidos_clientes
-- =====================================================

USE jardineria;

DROP VIEW listado_pedidos_clientes;


-- =====================================================
-- PUNTO 8
-- Crear una tabla a partir de una consulta sencilla
-- del Ejercicio 9
-- =====================================================

CREATE TABLE tabla_clientes_representantes AS
SELECT
    c.nombre_cliente,
    e.nombre,
    e.apellido1,
    e.apellido2
FROM cliente c
INNER JOIN empleado e
    ON c.fk_representante_ventas = e.pk_empleado;