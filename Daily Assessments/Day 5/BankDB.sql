CREATE DATABASE BankDB;
USE BankDB;

CREATE TABLE Customer (
    CustomerID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL
);

CREATE TABLE Address (
    AddressID INT AUTO_INCREMENT PRIMARY KEY,
    CustomerID INT NOT NULL,
    Address VARCHAR(200) NOT NULL,

    FOREIGN KEY (CustomerID)
    REFERENCES Customer(CustomerID)
    ON DELETE CASCADE
);

CREATE TABLE Branch (
    BranchID INT AUTO_INCREMENT PRIMARY KEY,
    BranchName VARCHAR(100) NOT NULL
);

CREATE TABLE RelationshipManager (
    ManagerID INT AUTO_INCREMENT PRIMARY KEY,
    ManagerName VARCHAR(100) NOT NULL
);

CREATE TABLE AccountType (
    TypeID INT AUTO_INCREMENT PRIMARY KEY,
    TypeName VARCHAR(30) UNIQUE NOT NULL
);

CREATE TABLE Account (
    AccountNo VARCHAR(20) PRIMARY KEY,
    CustomerID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NOT NULL,
    TypeID INT NOT NULL,
    Balance DECIMAL(12,2) NOT NULL,

    CONSTRAINT CK_SavingsBalance
    CHECK (
        TypeID <> 1 OR Balance >= 0
    ),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    FOREIGN KEY (BranchID)
        REFERENCES Branch(BranchID),

    FOREIGN KEY (ManagerID)
        REFERENCES RelationshipManager(ManagerID),

    FOREIGN KEY (TypeID)
        REFERENCES AccountType(TypeID)
);

CREATE TABLE CustomerAccount (
    CustomerID INT,
    AccountNo VARCHAR(20),

    PRIMARY KEY (CustomerID, AccountNo),

    FOREIGN KEY (CustomerID)
        REFERENCES Customer(CustomerID),

    FOREIGN KEY (AccountNo)
        REFERENCES Account(AccountNo)
);


CREATE TABLE CustomerActivity (
    ActivityID INT AUTO_INCREMENT PRIMARY KEY,
    AccountNo VARCHAR(20),
    ActivityDescription VARCHAR(200),
    ActivityDate DATETIME DEFAULT NOW(),

    FOREIGN KEY (AccountNo)
    REFERENCES Account(AccountNo)
);


INSERT INTO Customer (CustomerName) VALUES
('Arun'),
('Priya'),
('Ravi'),
('Divya'),
('Kumar');


INSERT INTO Address (CustomerID, Address) VALUES
(1,'Chennai'),
(2,'Coimbatore'),
(3,'Madurai'),
(4,'Salem'),
(5,'Trichy');


INSERT INTO Branch (BranchName) VALUES
('Chennai Branch'),
('Coimbatore Branch'),
('Madurai Branch');


INSERT INTO RelationshipManager (ManagerName) VALUES
('Manager A'),
('Manager B'),
('Manager C');


INSERT INTO AccountType (TypeName) VALUES
('Savings'),
('Current');


INSERT INTO Account VALUES
('ACC101',1,1,1,1,50000),
('ACC102',2,2,2,2,75000),
('ACC103',3,3,1,1,30000),
('ACC104',4,1,3,1,45000),
('ACC105',5,2,2,2,90000);


INSERT INTO CustomerAccount VALUES
(1,'ACC101'),
(2,'ACC102'),
(3,'ACC103'),
(4,'ACC104'),
(5,'ACC105');


INSERT INTO CustomerActivity
(AccountNo, ActivityDescription)
VALUES
('ACC101','Login'),
('ACC101','Money Deposited'),
('ACC102','Login'),
('ACC103','Money Withdrawn'),
('ACC104','Login'),
('ACC105','Balance Checked');


SELECT * FROM Customer;
SELECT * FROM Address;
SELECT * FROM Branch;
SELECT * FROM RelationshipManager;
SELECT * FROM AccountType;
SELECT * FROM Account;
SELECT * FROM CustomerAccount;
SELECT * FROM CustomerActivity;


UPDATE Account
SET Balance = 60000
WHERE AccountNo = 'ACC101';

SELECT * FROM Account
WHERE AccountNo = 'ACC101';


DELETE FROM CustomerAccount
WHERE AccountNo = 'ACC105';

DELETE FROM CustomerActivity
WHERE AccountNo = 'ACC105';

DELETE FROM Account
WHERE AccountNo = 'ACC105';

SELECT * FROM Account;


SELECT * FROM Account WHERE TypeID = 1 AND Balance > 30000;

SELECT a.AccountNo, b.BranchName FROM Account a
JOIN Branch b ON a.BranchID = b.BranchID
WHERE b.BranchName = 'Chennai Branch'
OR b.BranchName = 'Coimbatore Branch';

SELECT * FROM Account WHERE BranchID IN (1, 2, 3);

SELECT * FROM Account WHERE Balance BETWEEN 30000 AND 75000;


SELECT c.CustomerName, a.AccountNo,b.BranchName, a.Balance
FROM Customer c JOIN Account a
ON c.CustomerID = a.CustomerID JOIN Branch b ON a.BranchID = b.BranchID;

