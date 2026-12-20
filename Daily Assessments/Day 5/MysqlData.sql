CREATE DATABASE RetailDB;
USE RetailDB;
DROP TABLE Category,Supplier,Warehouse,Product,Inventory;
CREATE TABLE Category (
    CategoryID INT PRIMARY KEY,
    CategoryName VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE Supplier (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    Phone VARCHAR(15) UNIQUE
);

CREATE TABLE Warehouse (
    WarehouseID INT PRIMARY KEY,
    WarehouseName VARCHAR(100) NOT NULL
);

CREATE TABLE Product (
    SKU VARCHAR(20) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,

    FOREIGN KEY (CategoryID)
    REFERENCES Category(CategoryID),

    FOREIGN KEY (SupplierID)
    REFERENCES Supplier(SupplierID)
);

CREATE TABLE Inventory (
    SKU VARCHAR(20),
    WarehouseID INT,
    Quantity INT NOT NULL CHECK (Quantity >= 0),
    ReorderLevel INT NOT NULL DEFAULT 10,

    PRIMARY KEY (SKU, WarehouseID),

    FOREIGN KEY (SKU)
    REFERENCES Product(SKU)
    ON DELETE CASCADE,

    FOREIGN KEY (WarehouseID)
    REFERENCES Warehouse(WarehouseID)
    ON DELETE CASCADE
);


INSERT INTO Category VALUES
(1,'Electronics'),
(2,'Clothing'),
(3,'Furniture'),
(4,'Books'),
(5,'Beauty'),
(6,'Sports'),
(7,'Groceries'),
(8,'Toys'),
(9,'Kitchen'),
(10,'Gaming');

INSERT INTO Supplier VALUES
(1,'ABC Suppliers','9876500001'),
(2,'Global Traders','9876500002'),
(3,'Tech World','9876500003'),
(4,'Fashion Hub','9876500004'),
(5,'Home Needs','9876500005'),
(6,'Book House','9876500006'),
(7,'Beauty Mart','9876500007'),
(8,'Sport Zone','9876500008'),
(9,'Daily Needs','9876500009'),
(10,'Game Store','9876500010');

INSERT INTO Warehouse VALUES
(1,'Chennai Warehouse'),
(2,'Coimbatore Warehouse'),
(3,'Madurai Warehouse'),
(4,'Salem Warehouse'),
(5,'Trichy Warehouse'),
(6,'Erode Warehouse'),
(7,'Bangalore Warehouse'),
(8,'Hyderabad Warehouse'),
(9,'Mumbai Warehouse'),
(10,'Delhi Warehouse');

INSERT INTO Product VALUES
('P101','Laptop',1,1),
('P102','Shirt',2,2),
('P103','Sofa',3,3),
('P104','Novel',4,4),
('P105','Face Cream',5,5),
('P106','Football',6,6),
('P107','Rice',7,7),
('P108','Toy Car',8,8),
('P109','Mixer',9,9),
('P110','Game Console',10,10);

INSERT INTO Inventory VALUES
('P101',1,50,10),
('P102',2,60,10),
('P103',3,20,5),
('P104',4,100,20),
('P105',5,40,10),
('P106',6,30,5),
('P107',7,200,30),
('P108',8,70,15),
('P109',9,25,5),
('P110',10,15,5);



SELECT * FROM Category;
SELECT * FROM Supplier;
SELECT * FROM Warehouse;
SELECT * FROM Product;
SELECT * FROM Inventory;



UPDATE Supplier
SET Phone = '9999900001'
WHERE SupplierID = 1;

SELECT * FROM Supplier
WHERE SupplierID = 1;


SELECT * FROM Product
WHERE SKU = 'P110';

DELETE FROM Product
WHERE SKU = 'P110';

SELECT * FROM Product
WHERE SKU = 'P110';

SELECT * FROM Inventory;


