/* 
3. Normalize into Third Normal Form (3NF)

Given Table:
Member_Id | First_Name | Last_Name | Sports   | Fees
101       | Rajesh     | Chand     | Cricket  | 100
102       | Jayesh     | Raj       | Hockey   | 80
103       | Mark       | Dorson    | Football | 90

Functional Dependencies:
- Member_Id -> First_Name, Last_Name, Sports
- Sports -> Fees

Since Fees depends on Sports (not directly on Member_Id), there is a transitive dependency.
Split into two tables.
*/

-- Creating the given table
CREATE TABLE Given_Table (
    Member_Id INT PRIMARY KEY,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Sports VARCHAR(50),
    Fees INT
);

INSERT INTO Given_Table VALUES (101, 'Rajesh', 'Chand', 'Cricket', 100);
INSERT INTO Given_Table VALUES (102, 'Jayesh', 'Raj', 'Hockey', 80);
INSERT INTO Given_Table VALUES (103, 'Mark', 'Dorson', 'Football', 90);


-- SOLUTION: Converting to 3NF

-- Table 1: Member Table
CREATE TABLE Member_Table (
    Member_Id INT PRIMARY KEY,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Sports VARCHAR(50)
);

INSERT INTO Member_Table VALUES (101, 'Rajesh', 'Chand', 'Cricket');
INSERT INTO Member_Table VALUES (102, 'Jayesh', 'Raj', 'Hockey');
INSERT INTO Member_Table VALUES (103, 'Mark', 'Dorson', 'Football');

-- Table 2: Sports_Fees Table
CREATE TABLE Sports_Fees_Table (
    Sports VARCHAR(50) PRIMARY KEY,
    Fees INT
);

INSERT INTO Sports_Fees_Table VALUES ('Cricket', 100);
INSERT INTO Sports_Fees_Table VALUES ('Hockey', 80);
INSERT INTO Sports_Fees_Table VALUES ('Football', 90);

-- Now there are no transitive dependencies, so the tables are in 3NF.
SELECT * FROM Member_Table;
SELECT * FROM Sports_Fees_Table;
