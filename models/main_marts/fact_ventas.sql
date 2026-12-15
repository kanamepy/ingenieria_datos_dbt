SELECT
    d.detalle_id,
    f.factura_id,
    c.cliente_id,
    p.producto_id,
    cal.fecha_id,
    f.fecha_factura,
    c.nombre_cliente,
    c.ciudad,
    c.segmento,
    p.nombre_producto,
    p.categoria,
    f.moneda,
    d.cantidad,
    d.precio_unitario,
    d.tasa_iva,
    d.importe_neto,
    d.importe_iva,
    d.importe_total
FROM {{ ref('stg_detalle_facturas') }} d
JOIN {{ ref('stg_facturas') }} f
    ON d.factura_id = f.factura_id
JOIN {{ ref('dim_cliente') }} c
    ON f.cliente_id = c.cliente_id
JOIN {{ ref('dim_producto') }} p
    ON d.producto_id = p.producto_id
JOIN {{ ref('dim_fecha_ventas') }} cal
    ON f.fecha_factura = cal.fecha
