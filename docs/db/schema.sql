-- ===================================================================
-- Lovely Chicken - Script DDL y Semilla para Microsoft SQL Server
-- Base de Datos: LovelyChickenDB
-- ===================================================================

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'LovelyChickenDB')
BEGIN
    CREATE DATABASE LovelyChickenDB;
END
GO

USE LovelyChickenDB;
GO

-- 1. Tabla de Productos
IF OBJECT_ID(N'dbo.product', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.product (
        id_product INT IDENTITY(1,1) PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        description VARCHAR(255) NOT NULL,
        price DECIMAL(10,2) NOT NULL,
        category VARCHAR(50) NOT NULL,
        available BIT NOT NULL DEFAULT 1
    );
END
GO

-- 2. Tabla de Mesas
IF OBJECT_ID(N'dbo.dining_table', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.dining_table (
        id_table INT IDENTITY(1,1) PRIMARY KEY,
        number INT NOT NULL,
        capacity INT NOT NULL,
        available BIT NOT NULL DEFAULT 1
    );
END
GO

-- 3. Tabla de Pedidos
IF OBJECT_ID(N'dbo.orders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.orders (
        id_order INT IDENTITY(1,1) PRIMARY KEY,
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        order_type VARCHAR(20) NOT NULL,
        status VARCHAR(20) NOT NULL,
        total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
        id_table INT NULL,
        CONSTRAINT FK_orders_dining_table FOREIGN KEY (id_table) REFERENCES dbo.dining_table(id_table)
    );
END
GO

-- 4. Tabla de Detalles del Pedido
IF OBJECT_ID(N'dbo.order_detail', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.order_detail (
        id_order_detail INT IDENTITY(1,1) PRIMARY KEY,
        quantity INT NOT NULL,
        unit_price DECIMAL(10,2) NOT NULL,
        subtotal DECIMAL(10,2) NOT NULL,
        id_order INT NOT NULL,
        id_product INT NOT NULL,
        CONSTRAINT FK_order_detail_orders FOREIGN KEY (id_order) REFERENCES dbo.orders(id_order) ON DELETE CASCADE,
        CONSTRAINT FK_order_detail_product FOREIGN KEY (id_product) REFERENCES dbo.product(id_product)
    );
END
GO

-- 5. Tabla de Pagos
IF OBJECT_ID(N'dbo.payment', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.payment (
        id_payment INT IDENTITY(1,1) PRIMARY KEY,
        amount DECIMAL(10,2) NOT NULL,
        payment_method VARCHAR(50) NOT NULL,
        status VARCHAR(20) NOT NULL,
        paid_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        id_order INT NOT NULL,
        CONSTRAINT FK_payment_orders FOREIGN KEY (id_order) REFERENCES dbo.orders(id_order)
    );
END
GO

-- ===================================================================
-- Datos semilla de prueba
-- ===================================================================

IF NOT EXISTS (SELECT 1 FROM dbo.product)
BEGIN
    INSERT INTO dbo.product (name, description, price, category, available) VALUES
    ('1/4 Pollo a la Brasa', 'Incluye papas fritas y ensalada clásica', 22.90, 'POLLO', 1),
    ('1/2 Pollo a la Brasa', 'Incluye papas fritas grandes y ensalada clásica', 39.90, 'POLLO', 1),
    ('1 Pollo a la Brasa Entero', 'Incluye papas fritas familiares, ensalada y salsas de la casa', 72.90, 'POLLO', 1),
    ('Porción de Tequeños', '6 tequeños rellenos de queso con salsa guacamole', 16.00, 'PORCION', 1),
    ('Inca Kola 1.5L', 'Gaseosa sabor original 1.5 litros helada', 10.00, 'BEBIDA', 1),
    ('Chicha Morada 1L', 'Elaborada con maíz morado, piña, manzana y canela', 12.00, 'BEBIDA', 1),
    ('Porción de Papas Fritas', 'Papas fritas crujientes tamaño regular', 8.50, 'PORCION', 1);
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.dining_table)
BEGIN
    INSERT INTO dbo.dining_table (number, capacity, available) VALUES
    (1, 4, 1),
    (2, 4, 1),
    (3, 2, 1),
    (4, 6, 1),
    (5, 8, 1);
END
GO
