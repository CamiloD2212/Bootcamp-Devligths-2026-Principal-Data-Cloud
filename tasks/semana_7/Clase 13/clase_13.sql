-- Ejercicio 1
CREATE OR REPLACE VIEW vista_detalle_ventas AS
SELECT
    v.id AS venta_id,
    v.fecha,
    c.nombre AS cliente,
    mp.nombre AS metodo_pago,
    p.nombre AS producto,
    pr.nombre AS proveedor,
    vp.cantidad,
    vp.precio_unitario,
    vp.cantidad * vp.precio_unitario AS subtotal
FROM venta_productos vp
JOIN ventas v ON vp.venta_id = v.id
JOIN clientes c ON v.cliente_id = c.id
JOIN metodos_pago mp ON v.metodo_pago_id = mp.id
JOIN productos p ON vp.producto_id = p.id
JOIN proveedores pr ON p.proveedor_id = pr.id;

SELECT * FROM vista_detalle_ventas ORDER BY venta_id, producto LIMIT 10;

-- Ejercicio 2
SELECT cliente, SUM(subtotal) AS total_gastado
FROM vista_detalle_ventas
GROUP BY cliente
ORDER BY total_gastado DESC;

SELECT producto, SUM(cantidad) AS unidades_vendidas
FROM vista_detalle_ventas
GROUP BY producto
ORDER BY unidades_vendidas DESC;

-- Ejercicio 3
CREATE OR REPLACE VIEW vista_stock_bajo AS
SELECT
    p.id,
    p.nombre,
    p.stock,
    pr.nombre AS proveedor,
    pr.telefono AS telefono_proveedor
FROM productos p
JOIN proveedores pr ON p.proveedor_id = pr.id
WHERE p.stock < 10;

SELECT * FROM vista_stock_bajo ORDER BY stock;

-- Ejercicio 4
CREATE MATERIALIZED VIEW mv_ventas_por_mes AS
SELECT
    DATE_TRUNC('month', fecha)::date AS mes,
    COUNT(*) AS cantidad_ventas,
    COALESCE(SUM(total), 0) AS total_vendido
FROM ventas
GROUP BY DATE_TRUNC('month', fecha)::date
ORDER BY mes;

SELECT * FROM mv_ventas_por_mes ORDER BY mes;

INSERT INTO ventas (cliente_id, metodo_pago_id, fecha, total)
VALUES (1, 1, '2025-11-15 12:00:00', 50.00);

-- Al consultar sin REFRESH, los datos no cambian porque la vista materializada guarda una foto estática.
SELECT * FROM mv_ventas_por_mes ORDER BY mes;

REFRESH MATERIALIZED VIEW mv_ventas_por_mes;

-- Después del REFRESH ya aparece el mes nuevo actualizado.
SELECT * FROM mv_ventas_por_mes ORDER BY mes;

-- Ejercicio 5
-- Ya tienen índice todas las PRIMARY KEY (id en cada tabla, y (venta_id, producto_id) en venta_productos)
-- y la columna clientes.email por tener constraint UNIQUE. PostgreSQL crea índices B-tree automáticamente
-- para garantizar la unicidad de PK y UNIQUE.
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- Ejercicio 6
CREATE TABLE prueba_indices (
    id INT,
    cliente_id INT,
    fecha DATE,
    total NUMERIC(10,2)
);

INSERT INTO prueba_indices (id, cliente_id, fecha, total)
SELECT
    gs,
    (random() * 10000)::int + 1,
    DATE '2025-01-01' + (random() * 365)::int,
    ROUND((random() * 500)::numeric, 2)
FROM generate_series(1, 1000000) AS gs;

EXPLAIN ANALYZE
SELECT * FROM prueba_indices WHERE cliente_id = 500;

CREATE INDEX idx_prueba_cliente_id ON prueba_indices(cliente_id);

EXPLAIN ANALYZE
SELECT * FROM prueba_indices WHERE cliente_id = 500;

-- Sin índice: Parallel Seq Scan (Execution Time: 137.320 ms)
-- Con índice: Bitmap Heap Scan / Bitmap Index Scan (Execution Time: 2.169 ms)

DROP TABLE prueba_indices;

-- Ejercicio 7
CREATE INDEX idx_ventas_cliente_id ON ventas(cliente_id);
CREATE INDEX idx_venta_productos_producto_id ON venta_productos(producto_id);
CREATE INDEX idx_ventas_fecha ON ventas(fecha);

SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- Ejercicio 8
CREATE OR REPLACE FUNCTION fn_total_gastado(p_cliente_id INT)
RETURNS NUMERIC(10,2)
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC(10,2);
BEGIN
    SELECT COALESCE(SUM(vp.cantidad * vp.precio_unitario), 0)
    INTO v_total
    FROM ventas v
    JOIN venta_productos vp ON v.id = vp.venta_id
    WHERE v.cliente_id = p_cliente_id;

    RETURN v_total;
END;
$$;

SELECT id, nombre, fn_total_gastado(id) AS total_gastado
FROM clientes
ORDER BY total_gastado DESC, id;

-- Ejercicio 9
CREATE OR REPLACE PROCEDURE sp_aumentar_precios(p_proveedor_id INT, p_porcentaje NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    v_actualizados INT;
BEGIN
    UPDATE productos
    SET precio = ROUND(precio * (1 + p_porcentaje / 100.0), 2)
    WHERE proveedor_id = p_proveedor_id;

    GET DIAGNOSTICS v_actualizados = ROW_COUNT;
    RAISE NOTICE 'Productos actualizados: %', v_actualizados;
END;
$$;

-- Precios antes
SELECT id, nombre, precio FROM productos WHERE proveedor_id = 8 ORDER BY id;

CALL sp_aumentar_precios(8, 10);

-- Precios después
SELECT id, nombre, precio FROM productos WHERE proveedor_id = 8 ORDER BY id;

-- Ejercicio 10
CREATE OR REPLACE FUNCTION fn_descontar_stock()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE productos
    SET stock = stock - NEW.cantidad
    WHERE id = NEW.producto_id;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_descontar_stock
AFTER INSERT ON venta_productos
FOR EACH ROW
EXECUTE FUNCTION fn_descontar_stock();

-- Stock antes de la venta
SELECT id, nombre, stock FROM productos WHERE id = 1;

INSERT INTO ventas (cliente_id, metodo_pago_id, total)
VALUES (1, 1, 3.00)
RETURNING id;

INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
VALUES ((SELECT MAX(id) FROM ventas), 1, 2, 1.50);

-- Stock después de la venta
SELECT id, nombre, stock FROM productos WHERE id = 1;

-- Ejercicio 11
-- Al intentar insertar Jamón Cocido 200g (id 25, stock 0), el trigger intenta dejar stock = -1.
-- Eso viola el constraint CHECK (stock >= 0) de la tabla productos, Postgres lanza un error
-- y revierte todo el INSERT: la línea NO se guarda en venta_productos.
-- Se deja comentado para que el script pueda ejecutarse completo sin interrupciones:
-- INSERT INTO venta_productos (venta_id, producto_id, cantidad, precio_unitario)
-- VALUES ((SELECT MAX(id) FROM ventas), 25, 1, 3.10);
