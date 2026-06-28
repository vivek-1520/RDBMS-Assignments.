/* 
Question 2: Normalize the following Table into 2nd Normal Form:
Empno | Training   | Training_Date | Dept
101   | Oracle SQL | 12-Aug-2015   | TT
101   | Java       | 21-Aug-2015   | BU
102   | Oracle SQL | 18-Sep-2014   | TT

Reasoning:
The primary key for this table is a combination of (Empno, Training).
However, the 'Dept' column only depends on 'Empno', not on 'Training'.
This is called a partial dependency, which is not allowed in 2NF.
To fix this, we will split this into two separate tables.
*/

-- Creating the original 1NF table
CREATE TABLE Training_1NF (
    Empno INT,
    Training VARCHAR(50),
    Training_Date DATE,
    Dept VARCHAR(10),
    PRIMARY KEY (Empno, Training)
);

-- Inserting the given data
INSERT INTO Training_1NF VALUES (101, 'Oracle SQL', '2015-08-12', 'TT');
INSERT INTO Training_1NF VALUES (101, 'Java', '2015-08-21', 'BU');
INSERT INTO Training_1NF VALUES (102, 'Oracle SQL', '2014-09-18', 'TT');


-- SOLUTION: Converting to 2NF by splitting into two tables

-- Table 1: Employee Department Table (removes the partial dependency)
CREATE TABLE Employee_2NF (
    Empno INT PRIMARY KEY,
    Dept VARCHAR(10)
);

INSERT INTO Employee_2NF VALUES (101, 'TT');
INSERT INTO Employee_2NF VALUES (102, 'TT');

-- Table 2: Employee Training Table
CREATE TABLE Training_2NF (
    Empno INT,
    Training VARCHAR(50),
    Training_Date DATE,
    PRIMARY KEY (Empno, Training),
    FOREIGN KEY (Empno) REFERENCES Employee_2NF(Empno)
);

INSERT INTO Training_2NF VALUES (101, 'Oracle SQL', '2015-08-12');
INSERT INTO Training_2NF VALUES (101, 'Java', '2015-08-21');
INSERT INTO Training_2NF VALUES (102, 'Oracle SQL', '2014-09-18');

-- Checking the output
SELECT * FROM Employee_2NF;
SELECT * FROM Training_2NF;
