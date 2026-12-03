-- Lovely Chicken - Script DDL y Semilla para PostgreSQL
CREATE TABLE IF NOT EXISTS product (
    id_product SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS dining_table (
    id_table SERIAL PRIMARY KEY,
    number INTEGER NOT NULL,
    capacity INTEGER NOT NULL,
    available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS orders (
    id_order SERIAL PRIMARY KEY,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL,
    total NUMERIC(10,2) NOT NULL DEFAULT 0.00,
    id_table INTEGER NULL REFERENCES dining_table(id_table)
);

CREATE TABLE IF NOT EXISTS order_detail (
    id_order_detail SERIAL PRIMARY KEY,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(10,2) NOT NULL,
    id_order INTEGER NOT NULL REFERENCES orders(id_order) ON DELETE CASCADE,
    id_product INTEGER NOT NULL REFERENCES product(id_product)
);

CREATE TABLE IF NOT EXISTS payment (
    id_payment SERIAL PRIMARY KEY,
    amount NUMERIC(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL,
    paid_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_order INTEGER NOT NULL REFERENCES orders(id_order)
);

INSERT INTO product (name, description, price, category, available)
SELECT v.name, v.description, v.price, v.category, v.available
FROM (VALUES
    ('1/4 Pollo a la Brasa', 'Incluye papas fritas y ensalada clásica', 22.90, 'POLLO', TRUE),
    ('1/2 Pollo a la Brasa', 'Incluye papas fritas grandes y ensalada clásica', 39.90, 'POLLO', TRUE),
    ('1 Pollo a la Brasa Entero', 'Incluye papas fritas familiares, ensalada y salsas de la casa', 72.90, 'POLLO', TRUE),
    ('Porción de Tequeños', '6 tequeños rellenos de queso con salsa guacamole', 16.00, 'PORCION', TRUE),
    ('Inca Kola 1.5L', 'Gaseosa sabor original 1.5 litros helada', 10.00, 'BEBIDA', TRUE),
    ('Chicha Morada 1L', 'Elaborada con maíz morado, piña, manzana y canela', 12.00, 'BEBIDA', TRUE),
    ('Porción de Papas Fritas', 'Papas fritas crujientes tamaño regular', 8.50, 'PORCION', TRUE)
) AS v(name, description, price, category, available)
WHERE NOT EXISTS (SELECT 1 FROM product);

INSERT INTO dining_table (number, capacity, available)
SELECT v.number, v.capacity, v.available
FROM (VALUES
    (1, 4, TRUE),
    (2, 4, TRUE),
    (3, 2, TRUE),
    (4, 6, TRUE),
    (5, 8, TRUE)
) AS v(number, capacity, available)
WHERE NOT EXISTS (SELECT 1 FROM dining_table);
