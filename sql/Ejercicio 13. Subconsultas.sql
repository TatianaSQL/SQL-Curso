USE jardineria;

-- 1. Cliente con mayor límite de crédito
SELECT nombre_cliente
FROM cliente
WHERE limite_credito = (
    SELECT MAX(limite_credito)
    FROM cliente
);


-- 2. Producto con el precio de venta más caro
SELECT nombre
FROM producto
WHERE precio_venta = (
    SELECT MAX(precio_venta)
    FROM producto
);


-- 3. Producto del que se han vendido más unidades
SELECT nombre
FROM producto
WHERE codigo_producto = (
    SELECT codigo_producto
    FROM detalle_pedido
    GROUP BY codigo_producto
    ORDER BY SUM(cantidad) DESC
    LIMIT 1
);


-- 4. Clientes cuyo límite de crédito es mayor
-- que el total de pagos que han realizado.
-- Sin utilizar INNER JOIN.

SELECT nombre_cliente
FROM cliente
WHERE limite_credito > (
    SELECT COALESCE(SUM(p.total), 0)
    FROM pago p
    WHERE p.codigo_cliente = cliente.codigo_cliente
);


-- 5. Producto con más unidades en stock
SELECT nombre
FROM producto
WHERE cantidad_en_stock = (
    SELECT MAX(cantidad_en_stock)
    FROM producto
);


-- 6. Producto con menos unidades en stock
SELECT nombre
FROM producto
WHERE cantidad_en_stock = (
    SELECT MIN(cantidad_en_stock)
    FROM producto
);


-- 7. Nombre, apellidos y email de los empleados
-- que están a cargo de Alberto Soria.

SELECT nombre, apellido1, apellido2, email
FROM empleado
WHERE codigo_jefe = (
    SELECT codigo_empleado
    FROM empleado
    WHERE nombre = 'Alberto'
      AND apellido1 = 'Soria'
);

-- 8. Cliente con mayor límite de crédito

SELECT nombre_cliente
FROM cliente
WHERE limite_credito >= ALL (
    SELECT limite_credito
    FROM cliente
);


-- 9. Producto con el precio de venta más caro

SELECT nombre
FROM producto
WHERE precio_venta >= ALL (
    SELECT precio_venta
    FROM producto
);


-- 10. Producto con menos unidades en stock

SELECT nombre
FROM producto
WHERE cantidad_en_stock <= ALL (
    SELECT cantidad_en_stock
    FROM producto
);

-- 11. Empleados que no representan a ningún cliente

SELECT nombre, apellido1, puesto
FROM empleado
WHERE codigo_empleado NOT IN (
    SELECT codigo_empleado_rep_ventas
    FROM cliente
    WHERE codigo_empleado_rep_ventas IS NOT NULL
);


-- 12. Clientes que no han realizado ningún pago

SELECT nombre_cliente
FROM cliente
WHERE codigo_cliente NOT IN (
    SELECT codigo_cliente
    FROM pago
);


-- 13. Clientes que sí han realizado algún pago

SELECT nombre_cliente
FROM cliente
WHERE codigo_cliente IN (
    SELECT codigo_cliente
    FROM pago
);


-- 14. Productos que nunca han aparecido en un pedido

SELECT nombre
FROM producto
WHERE codigo_producto NOT IN (
    SELECT codigo_producto
    FROM detalle_pedido
);


-- 15. Nombre, apellidos, puesto y teléfono de oficina
-- de empleados que no son representantes de ventas de ningún cliente.

SELECT
    e.nombre,
    e.apellido1,
    e.apellido2,
    e.puesto,
    o.telefono
FROM empleado e
INNER JOIN oficina o
    ON e.codigo_oficina = o.codigo_oficina
WHERE e.codigo_empleado NOT IN (
    SELECT codigo_empleado_rep_ventas
    FROM cliente
    WHERE codigo_empleado_rep_ventas IS NOT NULL
);


-- 16. Oficinas donde no trabajan empleados que representan
-- a clientes que han comprado productos de la gama Frutales.

SELECT codigo_oficina
FROM oficina
WHERE codigo_oficina NOT IN (
    SELECT e.codigo_oficina
    FROM empleado e
    WHERE e.codigo_empleado IN (
        SELECT c.codigo_empleado_rep_ventas
        FROM cliente c
        WHERE c.codigo_cliente IN (
            SELECT p.codigo_cliente
            FROM pedido p
            WHERE p.codigo_pedido IN (
                SELECT dp.codigo_pedido
                FROM detalle_pedido dp
                WHERE dp.codigo_producto IN (
                    SELECT pr.codigo_producto
                    FROM producto pr
                    WHERE pr.gama = 'Frutales'
                )
            )
        )
    )
);


-- 17. Clientes que han realizado algún pedido
-- pero no han realizado ningún pago.

SELECT nombre_cliente
FROM cliente
WHERE codigo_cliente IN (
    SELECT codigo_cliente
    FROM pedido
)
AND codigo_cliente NOT IN (
    SELECT codigo_cliente
    FROM pago
);

-- 18. Clientes que no han realizado ningún pago

SELECT c.nombre_cliente
FROM cliente c
WHERE NOT EXISTS (
    SELECT 1
    FROM pago p
    WHERE p.codigo_cliente = c.codigo_cliente
);


-- 19. Clientes que sí han realizado algún pago

SELECT c.nombre_cliente
FROM cliente c
WHERE EXISTS (
    SELECT 1
    FROM pago p
    WHERE p.codigo_cliente = c.codigo_cliente
);


-- 20. Productos que nunca han aparecido en un pedido

SELECT pr.nombre
FROM producto pr
WHERE NOT EXISTS (
    SELECT 1
    FROM detalle_pedido dp
    WHERE dp.codigo_producto = pr.codigo_producto
);


-- 21. Productos que han aparecido en un pedido alguna vez

SELECT pr.nombre
FROM producto pr
WHERE EXISTS (
    SELECT 1
    FROM detalle_pedido dp
    WHERE dp.codigo_producto = pr.codigo_producto
);

-- 22.1 CTE: Productos con el total de unidades vendidas

WITH ventas_producto AS (
    SELECT
        codigo_producto,
        SUM(cantidad) AS total_vendido
    FROM detalle_pedido
    GROUP BY codigo_producto
)
SELECT
    p.nombre,
    vp.total_vendido
FROM producto p
INNER JOIN ventas_producto vp
    ON p.codigo_producto = vp.codigo_producto
ORDER BY vp.total_vendido DESC;

-- 22.2 CTE: Clientes con el total de pagos realizados

WITH total_pagos_cliente AS (
    SELECT
        codigo_cliente,
        SUM(total) AS total_pagado
    FROM pago
    GROUP BY codigo_cliente
)
SELECT
    c.nombre_cliente,
    tpc.total_pagado
FROM cliente c
INNER JOIN total_pagos_cliente tpc
    ON c.codigo_cliente = tpc.codigo_cliente
ORDER BY tpc.total_pagado DESC;

