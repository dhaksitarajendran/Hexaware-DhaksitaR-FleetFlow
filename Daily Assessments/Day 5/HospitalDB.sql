CREATE DATABASE HospitalDB;
USE HospitalDB;

CREATE TABLE Patient (
    PatientID INT PRIMARY KEY AUTO_INCREMENT,
    PatientName VARCHAR(100) NOT NULL,
    Address VARCHAR(200)
);

CREATE TABLE Department (
    DepartmentID INT PRIMARY KEY AUTO_INCREMENT,
    DepartmentName VARCHAR(100) NOT NULL
);

CREATE TABLE Doctor (
    DoctorID INT PRIMARY KEY AUTO_INCREMENT,
    DoctorName VARCHAR(100) NOT NULL,
    DepartmentID INT,
    FOREIGN KEY (DepartmentID)
    REFERENCES Department(DepartmentID)
);

CREATE TABLE Visit (
    VisitID INT PRIMARY KEY AUTO_INCREMENT,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(200),
    Prescription VARCHAR(200),
    Notes TEXT,
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID)
);

CREATE TABLE Billing (
    BillID INT PRIMARY KEY AUTO_INCREMENT,
    VisitID INT NOT NULL,
    BillAmount DECIMAL(10,2),
    FOREIGN KEY (VisitID) REFERENCES Visit(VisitID)
);

ALTER TABLE Visit
ADD Status VARCHAR(20) DEFAULT 'Open';

ALTER TABLE Visit
ADD CONSTRAINT chk_visit_date
CHECK (VisitDate >= '1900-01-01');

ALTER TABLE Billing
MODIFY BillAmount DECIMAL(10,2) NOT NULL;

ALTER TABLE Billing
ADD CONSTRAINT chk_bill_amount
CHECK (BillAmount >= 0);

INSERT INTO Department (DepartmentName)
VALUES
('Cardiology'),
('Neurology'),
('Orthopedics');

INSERT INTO Patient (PatientName, Address)
VALUES
('Arun', 'Coimbatore'),
('Priya', 'Chennai'),
('Ravi', 'Madurai');

INSERT INTO Doctor (DoctorName, DepartmentID)
VALUES
('Dr. Kumar', 1),
('Dr. Meena', 2),
('Dr. Raj', 3);

INSERT INTO Visit
(PatientID, DoctorID, VisitDate, Diagnosis, Prescription, Notes)
VALUES
(1, 1, '2026-12-15', 'Heart Checkup', 'Medicine A', 'Regular checkup'),
(2, 2, '2026-12-16', 'Headache', 'Medicine B', 'Follow up required'),
(3, 3, '2026-12-17', 'Knee Pain', 'Medicine C', 'Rest recommended');

INSERT INTO Billing (VisitID, BillAmount)
VALUES
(1, 1500),
(2, 2000),
(3, 1200);

SELECT * FROM Department;
SELECT * FROM Patient;
SELECT * FROM Doctor;
SELECT * FROM Visit;
SELECT * FROM Billing;


USE HospitalDB;

INSERT INTO HospitalPatient (PatientName, Address, Insurance_ID)
VALUES ('Karthik', 'Chennai', 'INS101');

UPDATE HospitalPatient
SET Address = 'Coimbatore'
WHERE PatientID = 1;

DELETE FROM HospitalPatient
WHERE PatientID = 4;

SELECT DISTINCT
    p.PatientID,
    p.PatientName,
    v.VisitDate
FROM HospitalPatient p
JOIN Visit v ON p.PatientID = v.PatientID
WHERE v.VisitDate >= '2026-12-01'
AND v.VisitDate < '2027-01-01';

SELECT
    d.DoctorID,
    d.DoctorName,
    dep.DepartmentName
FROM Doctor d
JOIN Department dep ON d.DepartmentID = dep.DepartmentID
WHERE dep.DepartmentName LIKE '%Cardiology%';

DELETE FROM HospitalPatient
WHERE PatientID = 4;

SELECT * FROM HospitalPatient;
SELECT * FROM Doctor;
SELECT * FROM Visit;
SELECT * FROM Billing;