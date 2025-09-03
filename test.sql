SELECT @@VERSION

DROP DATABASE IF EXISTS db_practice;

CREATE DATABASE db_practice;

USE db_practice;


-- TABLES

-- Table: client
CREATE TABLE client (
    id int IDENTITY(1,1) NOT NULL,
    name varchar(60)  NOT NULL,
    surnames varchar(80)  NOT NULL,
    phone_num char(9)  NOT NULL,
    doc_type char(3)  NOT NULL,
    doc_num char(8)  NOT NULL,
    status tinyint  NOT NULL,
    added_at datetime  NOT NULL,
    CONSTRAINT client_pk PRIMARY KEY  (id)
);

-- Table: employee
CREATE TABLE employee (
    id int IDENTITY(1,1) NOT NULL,
    name varchar(60)  NOT NULL,
    surnames varchar(80)  NOT NULL,
    phone_num char(9)  NOT NULL,
    doc_type char(3)  NOT NULL,
    doc_num char(8)  NOT NULL,
    position varchar(50)  NOT NULL,
    salary decimal(8,2)  NOT NULL,
    status tinyint  NOT NULL,
    employed_at datetime  NOT NULL,
    CONSTRAINT employee_pk PRIMARY KEY  (id)
);

-- Table: payment_method
CREATE TABLE payment_method (
    id int IDENTITY(1,1) NOT NULL,
    name varchar(55)  NOT NULL,
    description varchar(100)  NOT NULL,
    status tinyint  NOT NULL,
    added_at datetime  NOT NULL,
    updated_at datetime  NOT NULL,
    extra_charges decimal(10,2)  NOT NULL,
    CONSTRAINT payment_method_pk PRIMARY KEY  (id)
);

-- Table: product
CREATE TABLE product (
    id int IDENTITY(1,1) NOT NULL,
    name varchar(150)  NOT NULL,
    category varchar(30)  NOT NULL,
    stock int  NOT NULL,
    unit_price decimal(8,2)  NOT NULL,
    status tinyint  NOT NULL,
    created_at datetime  NOT NULL,
    updated_at datetime  NOT NULL,
    volume_ml int  NOT NULL,
    alcohol_percentage decimal(4,2)  NOT NULL,
    CONSTRAINT product_pk PRIMARY KEY  (id)
);

-- Table: sale
CREATE TABLE sale (
    id int IDENTITY(1,1) NOT NULL,
    payment_method_id int  NOT NULL,
    employee_id int  NOT NULL,
    client_id int  NOT NULL,
    sale_date datetime  NOT NULL,
    status tinyint  NOT NULL,
    CONSTRAINT sale_pk PRIMARY KEY  (id)
);

-- Table: sale_details
CREATE TABLE sale_details (
    amount int  NOT NULL,
    unit_price decimal(8,2)  NOT NULL,
    subtotal decimal(8,2)  NOT NULL,
    sale_id int  NOT NULL,
    product_id int  NOT NULL,
    CONSTRAINT sale_details_pk PRIMARY KEY  (sale_id, product_id)
);


ALTER TABLE sale ADD CONSTRAINT payment_method_sale
    FOREIGN KEY (payment_method_id)
    REFERENCES payment_method (id);

ALTER TABLE sale_details ADD CONSTRAINT product_sale_details
    FOREIGN KEY (product_id)
    REFERENCES product (id);

ALTER TABLE sale ADD CONSTRAINT sale_client
    FOREIGN KEY (client_id)
    REFERENCES client (id);

ALTER TABLE sale ADD CONSTRAINT sale_employee
    FOREIGN KEY (employee_id)
    REFERENCES employee (id);

ALTER TABLE sale_details ADD CONSTRAINT sale_sale_details
    FOREIGN KEY (sale_id)
    REFERENCES sale (id);


INSERT INTO client (name, surnames, phone_num, doc_type, doc_num, status, added_at) VALUES
('Carlos', 'Ramirez Soto', '987654321', 'DNI', '12345678', 1, GETDATE()),
('Lucia', 'Martinez Perez', '912345678', 'DNI', '87654321', 1, GETDATE()),
('Pedro', 'Gomez Ruiz', '934567890', 'DNI', '23456789', 1, GETDATE()),
('Maria', 'Lopez Diaz', '945678901', 'DNI', '34567890', 1, GETDATE()),
('Jorge', 'Torres Vega', '956789012', 'CE',  '45678901', 1, GETDATE()),
('Ana', 'Fernandez Cruz', '967890123', 'DNI', '56789012', 1, GETDATE());

INSERT INTO employee (name, surnames, phone_num, doc_type, doc_num, position, salary, status, employed_at) VALUES
('Luis', 'Mendoza Ramos', '978654321', 'DNI', '11112222', 'Vendedor', 1500.00, 1, GETDATE()),
('Elena', 'Salas Torres', '988765432', 'DNI', '22223333', 'Cajera', 1300.00, 1, GETDATE()),
('Raul', 'Castillo Paredes', '998876543', 'DNI', '33334444', 'Supervisor', 2000.00, 1, GETDATE()),
('Patricia', 'Campos Silva', '977665544', 'DNI', '44445555', 'Vendedor', 1600.00, 1, GETDATE()),
('Diego', 'Navarro Huaman', '966554433', 'CE',  '55556666', 'Repartidor', 1200.00, 1, GETDATE()),
('Carmen', 'Aguilar Rojas', '955443322', 'DNI', '66667777', 'Administradora', 2500.00, 1, GETDATE());

INSERT INTO payment_method (name, description, status, added_at, updated_at, extra_charges) VALUES
('Efectivo', 'Pago en efectivo', 1, GETDATE(), GETDATE(), 0.00),
('Tarjeta Crédito', 'Pago con tarjeta de crédito', 1, GETDATE(), GETDATE(), 1.50),
('Tarjeta Débito', 'Pago con tarjeta de débito', 1, GETDATE(), GETDATE(), 0.75),
('Transferencia', 'Pago por transferencia bancaria', 1, GETDATE(), GETDATE(), 0.50),
('Yape', 'Pago con Yape', 1, GETDATE(), GETDATE(), 0.25),
('Plin', 'Pago con Plin', 1, GETDATE(), GETDATE(), 0.25);

INSERT INTO product (name, category, stock, unit_price, status, created_at, updated_at, volume_ml, alcohol_percentage) VALUES
('Vino Tinto Reservado', 'Vino', 50, 35.00, 1, GETDATE(), GETDATE(), 750, 13.50),
('Vino Blanco Dulce', 'Vino', 30, 30.00, 1, GETDATE(), GETDATE(), 750, 12.00),
('Pisco Acholado', 'Pisco', 40, 45.00, 1, GETDATE(), GETDATE(), 500, 40.00),
('Pisco Quebranta', 'Pisco', 35, 50.00, 1, GETDATE(), GETDATE(), 500, 42.00),
('Vino Rosé Joven', 'Vino', 25, 28.00, 1, GETDATE(), GETDATE(), 750, 11.50),
('Espumante Semi Seco', 'Espumante', 20, 55.00, 1, GETDATE(), GETDATE(), 750, 10.50);

INSERT INTO sale (payment_method_id, employee_id, client_id, sale_date, status) VALUES
(2, 1, 1, GETDATE(), 1),
(3, 2, 2, GETDATE(), 1),
(1, 3, 3, GETDATE(), 1),
(4, 4, 4, GETDATE(), 1),
(5, 5, 5, GETDATE(), 1),
(6, 6, 6, GETDATE(), 1);

INSERT INTO sale_details (amount, unit_price, subtotal, sale_id, product_id) VALUES
(2, 35.00, 70.00, 1, 1),
(1, 30.00, 30.00, 1, 2),
(2, 45.00, 90.00, 2, 3),
(1, 50.00, 50.00, 3, 4),
(3, 28.00, 84.00, 4, 5),
(1, 55.00, 55.00, 5, 6);




SELECT * FROM client;
SELECT * FROM employee;
SELECT * FROM payment_method;
SELECT * FROM product;
SELECT * FROM sale;
SELECT * FROM sale_details;