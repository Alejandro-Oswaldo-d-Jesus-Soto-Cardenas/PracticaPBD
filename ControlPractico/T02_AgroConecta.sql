-- =====================================================================
-- Proyecto: AgroConecta - Base de datos empresarial en SQL Server 2022
-- Objetivo: Conectar agricultores con consumidores urbanos
-- Versión: Corregida y optimizada
-- =====================================================================

USE master;
GO

-- =====================================================================
-- 1. Eliminación y recreación de la base de datos
-- =====================================================================
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'AgroConecta')
BEGIN
    ALTER DATABASE AgroConecta SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AgroConecta;
END
GO

CREATE DATABASE AgroConecta;
GO

USE AgroConecta;
GO
PRINT 'AgroConecta database created successfully.';
GO

-- =====================================================================
-- 2. Creación de esquemas
-- =====================================================================
CREATE SCHEMA MasterData;
GO
CREATE SCHEMA Transactions;
GO
PRINT 'Schemas MasterData and Transactions created successfully.';
GO


-- =====================================================================
-- 3. Tipos de datos personalizados
-- =====================================================================
CREATE TYPE Phone FROM CHAR(9) NOT NULL;
CREATE TYPE Email FROM VARCHAR(150) NOT NULL;
CREATE TYPE UnitPrice FROM DECIMAL(10,2) NOT NULL;
CREATE TYPE Quantity FROM INT NOT NULL;
GO
PRINT 'User-defined data types created successfully.';
GO
-- =====================================================================
-- 4. Tablas maestras
-- =====================================================================
CREATE TABLE MasterData.Consumers (
    ConsumerID INT PRIMARY KEY IDENTITY(1,1),
    Name VARCHAR(100) NOT NULL,
    Phone Phone,
    Email Email
);
GO

CREATE TABLE MasterData.Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    Name VARCHAR(100) NOT NULL,
    Price UnitPrice,
    Stock Quantity CHECK (Stock >= 0)
);
GO

-- Insert Consumers
INSERT INTO MasterData.Consumers (Name, Phone, Email) VALUES
('Anna Torres', '987654321', 'anna.torres@mail.com'),
('Luis Gomez', '912345678', 'luis.gomez@mail.com'),
('Maria Perez', '956789123', 'maria.perez@mail.com'),
('Peter Ruiz', '945612378', 'peter.ruiz@mail.com'),
('Sophia Ramos', '934567812', 'sophia.ramos@mail.com'),
('Charles Diaz', '923456789', 'charles.diaz@mail.com'),
('Helen Chavez', '978123456', 'helen.chavez@mail.com'),
('Richard Lopez', '967891234', 'richard.lopez@mail.com'),
('Gabriella Soto', '956781234', 'gabriella.soto@mail.com'),
('Frank Torres', '945678912', 'frank.torres@mail.com');
GO

-- Insertar datos en Productos
INSERT INTO MasterData.Products (Name, Price, Stock) VALUES
('Papa blanca', 2.50, 500),
('Tomate', 3.20, 350),
('Zanahoria', 1.80, 420),
('Lechuga', 1.50, 200),
('Maíz amarillo', 4.00, 800),
('Fresas', 6.50, 150),
('Palta', 7.00, 100),
('Cebolla roja', 2.00, 600),
('Arroz integral', 5.00, 900),
('Camote', 2.80, 400);
GO

-- =====================================================================
-- 5. Filegroups y Particiones (simulación en PRIMARY)
-- =====================================================================
CREATE PARTITION FUNCTION PF_OrdersByYear (DATE)
AS RANGE RIGHT FOR VALUES ('2025-01-01', '2026-01-01', '2027-01-01');
GO

CREATE PARTITION SCHEME PS_OrdersByYear
AS PARTITION PF_OrdersByYear ALL TO ([PRIMARY]);
GO

-- =====================================================================
-- 6. Tablas transaccionales
-- =====================================================================
CREATE TABLE Transactions.Orders (
    OrderID INT PRIMARY KEY IDENTITY(1,1),
    ConsumerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status NVARCHAR(50) NOT NULL,
    Total DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Orders_Consumer FOREIGN KEY (ConsumerID) 
        REFERENCES MasterData.Consumers(ConsumerID)
);
GO

CREATE TABLE Transactions.OrderDetails (
    DetailID INT PRIMARY KEY IDENTITY(1,1),
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity Quantity NOT NULL,
    UnitPrice UnitPrice NOT NULL,
    Subtotal AS (Quantity * UnitPrice) PERSISTED,
    CONSTRAINT FK_OrderDetails_Order FOREIGN KEY (OrderID) 
        REFERENCES Transactions.Orders(OrderID),
    CONSTRAINT FK_OrderDetails_Product FOREIGN KEY (ProductID) 
        REFERENCES MasterData.Products(ProductID)
);
GO

-- Insert Orders
INSERT INTO Transactions.Orders (ConsumerID, OrderDate, Status, Total) VALUES
(1, '2025-09-01', 'PENDIENTE', 50.00),
(2, '2025-09-02', 'ENVIADO', 30.00),
(3, '2025-09-03', 'ENTREGADO', 45.00),
(4, '2025-09-04', 'PENDIENTE', 25.00),
(5, '2025-09-05', 'ENVIADO', 60.00),
(6, '2025-09-06', 'ENTREGADO', 75.00),
(7, '2025-09-07', 'PENDIENTE', 90.00),
(8, '2025-09-08', 'ENVIADO', 35.00),
(9, '2025-09-09', 'ENTREGADO', 120.00),
(10, '2025-09-10', 'PENDIENTE', 15.00);
GO

-- Insertar datos en DetallePedidos
INSERT INTO Transactions.OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1, 1, 10, 2.50),
(1, 2, 5, 3.20),
(2, 3, 8, 1.80),
(3, 4, 4, 1.50),
(4, 5, 6, 4.00),
(5, 6, 3, 6.50),
(6, 7, 2, 7.00),
(7, 8, 12, 2.00),
(8, 9, 20, 5.00),
(9, 10, 7, 2.80);
GO

-- =====================================================================
-- 7. Tablas Temporales
-- =====================================================================
CREATE TABLE #ShoppingCart (
    ProductID INT,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(10,2)
);
INSERT INTO #ShoppingCart VALUES (1, 3, 2.50), (2, 2, 3.20);
SELECT 'Local Shopping Cart:' AS Context, * FROM #ShoppingCart;

CREATE TABLE #DailySummary (
    OrderDate DATE,
    TotalDay DECIMAL(10,2)
);
INSERT INTO #DailySummary
SELECT OrderDate, SUM(Total) FROM Transactions.Orders GROUP BY OrderDate;
SELECT 'Local Daily Summary:' AS Context, * FROM #DailySummary;

CREATE TABLE ##TopProducts (
    ProductID INT,
    TotalSold INT
);
INSERT INTO ##TopProducts
SELECT ProductID, SUM(Quantity) 
FROM Transactions.OrderDetails GROUP BY ProductID;
SELECT 'Global Product Ranking:' AS Context, * FROM ##TopProducts;

CREATE TABLE ##FrequentConsumers (
    ConsumerID INT,
    TotalOrders INT
);
INSERT INTO ##FrequentConsumers
SELECT ConsumerID, COUNT(*) 
FROM Transactions.Orders GROUP BY ConsumerID HAVING COUNT(*) > 1;
SELECT 'Global Frequent Consumers:' AS Context, * FROM ##FrequentConsumers;
GO

-- =====================================================================
-- 8. Verificación de particiones
-- =====================================================================
SELECT 'Partitioned Orders:' AS Message, * FROM Transactions.Orders;
SELECT 'Partition Info:' AS Message, * 
FROM sys.partitions WHERE object_id = OBJECT_ID('Transactions.Orders');
GO
-- =====================================================================
-- 9. Consulta de Verificación
-- =====================================================================
SELECT * FROM MasterData.Consumers;
SELECT * FROM MasterData.Products;
SELECT * FROM Transactions.Orders;
SELECT * FROM Transactions.OrderDetails;
GO
