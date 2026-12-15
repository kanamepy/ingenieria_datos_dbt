CREATE TABLE IF NOT EXISTS clientes (
    cliente_id INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ciudad VARCHAR(60),
    segmento VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS productos (
    producto_id INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    categoria VARCHAR(60),
    precio_unitario DECIMAL(15,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS facturas (
    factura_id INT PRIMARY KEY,
    cliente_id INT NOT NULL,
    fecha_factura DATE NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    moneda CHAR(3) DEFAULT 'PYG',
    FOREIGN KEY (cliente_id)
        REFERENCES clientes(cliente_id)
);

CREATE TABLE IF NOT EXISTS detalle_facturas (
    detalle_id INT PRIMARY KEY,
    factura_id INT NOT NULL,
    producto_id INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(15,2) NOT NULL,
    tasa_iva DECIMAL(5,2) NOT NULL DEFAULT 10,
    FOREIGN KEY (factura_id)
        REFERENCES facturas(factura_id),
    FOREIGN KEY (producto_id)
        REFERENCES productos(producto_id)
);

CREATE TABLE IF NOT EXISTS cobranzas (
    cobranza_id INT PRIMARY KEY,
    factura_id INT NOT NULL,
    fecha_cobro DATE NOT NULL,
    importe DECIMAL(15,2) NOT NULL,
    medio_pago VARCHAR(50),
    FOREIGN KEY (factura_id)
        REFERENCES facturas(factura_id)
);
