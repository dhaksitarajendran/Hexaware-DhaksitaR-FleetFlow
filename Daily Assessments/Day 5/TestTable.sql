
CREATE TABLE TestTable (ID INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50)
);

INSERT INTO TestTable (Name) VALUES
('Arun'),
('Priya'),
('Ravi');

SELECT * FROM TestTable;

DELETE FROM TestTable
WHERE ID = 1;

SELECT * FROM TestTable;

TRUNCATE TABLE TestTable;

SELECT * FROM TestTable;

INSERT INTO TestTable (Name) VALUES ('Kumar');

SELECT * FROM TestTable;

DROP TABLE TestTable;
