-- EJERCICIO 14. WINDOWS FUNCTIONS
-- Base de datos: jardineria
-- MySQL 8.0 o superior

USE jardineria;


-- =========================================================
-- EJERCICIO 1
-- Promedio por particion sin colapsar filas
-- =========================================================

SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    AVG(total) OVER (
        PARTITION BY fk_cliente
    ) AS promedio_cliente
FROM pago
ORDER BY fk_cliente, fecha_pago, id_transaccion;


-- =========================================================
-- EJERCICIO 2
-- Acumulado secuencial usando ROWS
-- =========================================================

SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    SUM(total) OVER (
        PARTITION BY fk_cliente
        ORDER BY fecha_pago, id_transaccion
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_rows
FROM pago
ORDER BY fk_cliente, fecha_pago, id_transaccion;


-- =========================================================
-- EJERCICIO 3
-- Acumulado usando RANGE
-- =========================================================

SELECT
    id_transaccion,
    fk_cliente,
    fecha_pago,
    total,
    SUM(total) OVER (
        PARTITION BY fk_cliente
        ORDER BY fecha_pago
        RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS acumulado_range
FROM pago
ORDER BY fk_cliente, fecha_pago, id_transaccion;

-- Explicacion:
-- RANGE considera peers las filas con la misma fecha_pago.
-- Dos pagos del mismo cliente en la misma fecha reciben
-- el mismo acumulado_range, que incluye los pagos de esa fecha.
-- ROWS calcula fila por fila y desempata con id_transaccion.


-- =========================================================
-- EJERCICIO 4
-- Promedio movil global de 3 filas usando ROWS
-- =========================================================

SELECT
    id_transaccion,
    codigo_cliente,
    fecha_pago,
    total,
    AVG(total) OVER (
        ORDER BY fecha_pago, id_transaccion
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS promedio_movil_3
FROM pago
ORDER BY fecha_pago, id_transaccion;


-- =========================================================
-- EJERCICIO 5
-- Crear la vista de productos con su gama
-- =========================================================

CREATE OR REPLACE VIEW view_producto_gama AS
SELECT
    p.codigo_producto AS pk_producto,
    p.nombre,
    g.gama,
    p.precio_venta
FROM producto AS p
INNER JOIN gama AS g
    ON p.gama = g.gama;


-- Suma deslizante de precio de venta por gama

SELECT
    pk_producto,
    nombre,
    gama,
    precio_venta,
    SUM(precio_venta) OVER (
        PARTITION BY gama
        ORDER BY precio_venta, pk_producto
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS suma_3_gama
FROM view_producto_gama
ORDER BY gama, precio_venta, pk_producto;


-- =========================================================
-- EJERCICIO 6
-- Ranking dentro de cada gama sin saltos
-- =========================================================

SELECT
    pk_producto,
    nombre,
    gama,
    precio_venta,
    DENSE_RANK() OVER (
        PARTITION BY gama
        ORDER BY precio_venta DESC
    ) AS ranking_precio_gama
FROM view_producto_gama
ORDER BY gama, ranking_precio_gama, nombre;