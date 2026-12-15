START TRANSACTION;

INSERT INTO clientes VALUES
(1,'Cliente 001','Asuncion','Farmacia'),
(2,'Cliente 002','San Lorenzo','Farmacia'),
(3,'Cliente 003','Capiata','Distribuidora'),
(4,'Cliente 004','Luque','Farmacia'),
(5,'Cliente 005','Lambare','Hospital'),
(6,'Cliente 006','Fernando de la Mora','Farmacia'),
(7,'Cliente 007','Nemby','Distribuidora'),
(8,'Cliente 008','Ciudad del Este','Farmacia'),
(9,'Cliente 009','Encarnacion','Hospital'),
(10,'Cliente 010','Mariano Roque Alonso','Distribuidora');

INSERT INTO productos VALUES
(1,'Producto A','Medicamentos',25000),
(2,'Producto B','Medicamentos',45000),
(3,'Producto C','Medicamentos',32000),
(4,'Producto D','Vitaminas',65000),
(5,'Producto E','Vitaminas',85000),
(6,'Producto F','Higiene',18000),
(7,'Producto G','Higiene',22000),
(8,'Producto H','Medicamentos',55000),
(9,'Producto I','Suplementos',95000),
(10,'Producto J','Suplementos',120000);

INSERT INTO facturas
WITH RECURSIVE numeros AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n+1 FROM numeros WHERE n<120
)
SELECT
    n,
    MOD(n-1,10)+1,
    DATE_ADD('2026-01-01', INTERVAL (n-1)*3 DAY),
    DATE_ADD('2026-01-01', INTERVAL ((n-1)*3+30) DAY),
    'PYG'
FROM numeros;

INSERT INTO detalle_facturas
WITH RECURSIVE numeros AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n+1 FROM numeros WHERE n<360
)
SELECT
    n,
    FLOOR((n-1)/3)+1,
    p.producto_id,
    MOD(n*7,20)+1,
    p.precio_unitario,
    10.00
FROM numeros
JOIN productos p
    ON p.producto_id=MOD(n-1,10)+1;

INSERT INTO cobranzas
SELECT
    f.factura_id,
    f.factura_id,
    DATE_ADD(f.fecha_factura, INTERVAL 15 DAY),
    ROUND(
        SUM(d.cantidad*d.precio_unitario*
        (1+d.tasa_iva/100)) *
        CASE
            WHEN MOD(f.factura_id,3)=0 THEN 0.5
            ELSE 1
        END,0),
    CASE
        WHEN MOD(f.factura_id,2)=0
        THEN 'Transferencia'
        ELSE 'Efectivo'
    END
FROM facturas f
JOIN detalle_facturas d
    ON f.factura_id=d.factura_id
WHERE f.factura_id<=90
GROUP BY f.factura_id,f.fecha_factura;

COMMIT;
