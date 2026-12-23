CREATE DATABASE EmployeeDB;

USE EmployeeDB;

CREATE TABLE Employee (
    EmpId INT PRIMARY KEY,
    EmpName VARCHAR(50),
    Age INT,
    Salary DECIMAL(10,2),
    Department VARCHAR(50)
);
INSERT INTO Employee
VALUES (101, 'Ravi', 25, 35000, 'IT');

INSERT INTO Employee VALUES

(102, 'Priya', 28, 45000, 'HR'),

(103, 'Rajesh', 30, 55000, 'IT'),

(104, 'Sneha', 26, 40000, 'Finance'),

(105, 'Kiran', 35, 65000, 'Manager'),

(106, 'Anjali', 24, 30000, 'IT'),

(107, 'Manoj', 32, 50000, 'Sales'),

(108, 'Divya', 29, 48000, 'HR'),

(109, 'Arun', 31, 52000, 'Finance'),

(110, 'Pooja', 27, 38000, 'Sales');
 
SELECT * FROM Employee WHERE EmpId = 101;
 
SELECT * FROM Employee;
 
SELECT * FROM Employee WHERE Department = 'IT';
 
SELECT * FROM Employee WHERE Salary > 40000;
 
SELECT EmpName, Salary FROM Employee;
 
SELECT TOP 5 * FROM Employee ORDER BY EmpId;
 
UPDATE Employee SET Salary = 60000, Department = 'HR'
WHERE EmpId = 103;
 
UPDATE Employee SET Salary = 50000 WHERE EmpId = 101;
 
 CREATE TABLE Student ( StudentId INT IDENTITY(1,1) PRIMARY KEY, StudentName VARCHAR(50), Age INT );

 INSERT INTO Student (StudentName, Age) VALUES ('Ravi', 22), ('Priya', 23); 
 
 SELECT * FROM Student ORDER BY StudentId;

 BEGIN TRANSACTION;
 INSERT INTO Student (StudentName, Age) VALUES ('Rani', 22), ('Ram', 23); 
 SELECT * FROM Student ORDER BY StudentId;
 ROLLBACK TRANSACTION;

 SELECT COUNT(*) AS TotalEmployees FROM Employee;

 SELECT MAX(Salary) AS HighestSalary FROM Employee;

 SELECT MIN(Salary) AS LowestSalary FROM Employee;

 SELECT AVG(Salary) AS AverageSalary FROM Employee;

 SELECT * FROM Employee WHERE EmpName LIKE 'A%';

 SELECT * FROM Employee WHERE Salary BETWEEN 30000 AND 45000;


CREATE TABLE Department (
    DeptID INT PRIMARY KEY,
    Department VARCHAR(50),
    Location VARCHAR(50)
);

INSERT INTO Department VALUES
(1, 'IT', 'Chennai'),
(2, 'HR', 'Coimbatore'),
(3, 'Finance', 'Bangalore'),
(4, 'Manager', 'Chennai'),
(5, 'Sales', 'Hyderabad');

SELECT 
    E.EmpId,
    E.EmpName,
    E.Department,
    D.Location
FROM Employee E
INNER JOIN Department D
ON E.Department = D.Department;

SELECT  E.EmpId , E.EmpName,D.Department,D.location from Employee E INNER JOIN  Department D  on E.EmpId = D.DeptID; 

--Question from Gpt and answer here

select * from Employee where age>28;

select E.EmpName, D.Department from Employee E join Department D on E.salary<50000;

select * from Employee where Department='IT' or Department='HR';

select COUNT(EmpId) as TotalEmployees ,Department from Employee Group by Department;

--q5-Secon Max salary

SELECT MAX(Salary) AS SecondHighestSalary
FROM Employee
WHERE Salary < (
    SELECT MAX(Salary)
    FROM Employee
);

 select *from Employee order by salary DESC;

 SELECT * FROM Employee WHERE EmpName LIKE '%a';

 select e. EmpName,e.Department,d.Location from Employee e INNER JOIN Department d on e.Department = d.Department; 

 select e.EmpId, e.EmpName,d.Department,d.Location from Employee e LEFT JOIN Department d on e.Department = d.Department;

 select e.EmpId, e.EmpName,d.Department,d.Location from Employee e RIGHT JOIN Department d on e.Department = d.Department;
