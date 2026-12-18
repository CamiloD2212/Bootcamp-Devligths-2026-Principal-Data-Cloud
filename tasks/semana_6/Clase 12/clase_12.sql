-- Ejercicio 1
SELECT p.nombre AS proveedor, pr.nombre AS producto
FROM proveedores p
INNER JOIN productos pr ON p.id = pr.proveedor_id
ORDER BY p.nombre, pr.nombre;

-- Ejercicio 2
SELECT p.nombre AS proveedor, COUNT(pr.id) AS cantidad_productos
FROM proveedores p
LEFT JOIN productos pr ON p.id = pr.proveedor_id
GROUP BY p.id, p.nombre
ORDER BY cantidad_productos DESC, p.nombre;

-- Ejercicio 3
SELECT v.id AS venta_id, v.fecha, v.total
FROM ventas v
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
WHERE vp.venta_id IS NULL
ORDER BY v.id;

-- Ejercicio 4
SELECT mp.nombre AS metodo_pago, COUNT(v.id) AS cantidad_ventas
FROM ventas v
RIGHT JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
GROUP BY mp.id, mp.nombre
ORDER BY cantidad_ventas DESC, mp.nombre;

-- Ejercicio 5
SELECT pr.id, pr.nombre AS producto
FROM productos pr
FULL OUTER JOIN venta_productos vp ON pr.id = vp.producto_id
WHERE vp.producto_id IS NULL
ORDER BY pr.id;

-- Ejercicio 6
-- Devuelve 336 filas porque hay 42 productos x 8 métodos de pago (producto cartesiano).
SELECT pr.nombre AS producto, pr.precio, mp.nombre AS metodo_pago
FROM productos pr
CROSS JOIN metodos_pago mp
ORDER BY pr.nombre, mp.nombre;

-- Ejercicio 7
SELECT c.nombre AS cliente, v.fecha, SUM(vp.cantidad) AS total_unidades
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN venta_productos vp ON v.id = vp.venta_id
GROUP BY v.id, c.nombre, v.fecha
ORDER BY v.fecha, v.id;

-- Ejercicio 8
SELECT p.nombre AS proveedor, SUM(vp.cantidad * vp.precio_unitario) AS total_facturado
FROM proveedores p
INNER JOIN productos pr ON p.id = pr.proveedor_id
INNER JOIN venta_productos vp ON pr.id = vp.producto_id
GROUP BY p.id, p.nombre
ORDER BY total_facturado DESC;

-- Ejercicio 9
SELECT pr.nombre AS producto, p.nombre AS proveedor, COALESCE(SUM(vp.cantidad), 0) AS unidades_vendidas
FROM productos pr
INNER JOIN proveedores p ON pr.proveedor_id = p.id
LEFT JOIN venta_productos vp ON pr.id = vp.producto_id
GROUP BY pr.id, pr.nombre, p.nombre
ORDER BY unidades_vendidas DESC, pr.nombre;

-- Ejercicio 10
SELECT v.id AS venta_id, c.nombre AS cliente, mp.nombre AS metodo_pago, COUNT(vp.producto_id) AS productos_distintos
FROM ventas v
INNER JOIN clientes c ON v.cliente_id = c.id
INNER JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
LEFT JOIN venta_productos vp ON v.id = vp.venta_id
GROUP BY v.id, c.nombre, mp.nombre
ORDER BY v.id;

-- Ejercicio 11
SELECT p.nombre AS proveedor, COUNT(DISTINCT vp.venta_id) AS ventas_distintas
FROM proveedores p
LEFT JOIN productos pr ON p.id = pr.proveedor_id
LEFT JOIN venta_productos vp ON pr.id = vp.producto_id
GROUP BY p.id, p.nombre
ORDER BY ventas_distintas DESC, p.nombre;

-- Ejercicio 11 (variante con INNER JOIN en el segundo JOIN)
-- Desaparecen 'Bebidas del Litoral' y 'Panificadora San Juan' (no tienen productos)
-- y cualquier proveedor cuyos productos nunca se vendieron, porque el INNER JOIN
-- descarta las filas donde vp.producto_id es NULL.
SELECT p.nombre AS proveedor, COUNT(DISTINCT vp.venta_id) AS ventas_distintas
FROM proveedores p
LEFT JOIN productos pr ON p.id = pr.proveedor_id
INNER JOIN venta_productos vp ON pr.id = vp.producto_id
GROUP BY p.id, p.nombre
ORDER BY ventas_distintas DESC, p.nombre;
