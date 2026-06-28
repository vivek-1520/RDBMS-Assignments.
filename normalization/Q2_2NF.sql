/* 
Question 2: Normalize the following Table into 2nd Normal Form:
Empno | Training   | Training_Date | Dept
101   | Oracle SQL | 12-Aug-2015   | TT
101   | Java       | 21-Aug-2015   | BU
102   | Oracle SQL | 18-Sep-2014   | TT

Reasoning:
Composite Key: (Empno, Training)

Partial Dependency:
- Training -> Dept
- (Empno, Training) -> Training_Date

Since 'Dept' depends only on 'Training' (part of the composite key), there is a partial dependency.
So we split the table into two tables to remove this partial dependency.
*/

-- Creating the original 1NF table
CREATE TABLE Employee_Training_1NF (
    Empno INT,
    Training VARCHAR(50),
    Training_Date DATE,
    Dept VARCHAR(10),
    PRIMARY KEY (Empno, Training)
);

INSERT INTO Employee_Training_1NF VALUES (101, 'Oracle SQL', '2015-08-12', 'TT');
INSERT INTO Employee_Training_1NF VALUES (101, 'Java', '2015-08-21', 'BU');
INSERT INTO Employee_Training_1NF VALUES (102, 'Oracle SQL', '2014-09-18', 'TT');


-- SOLUTION: Converting to 2NF by splitting into two tables

-- Table 1: Training_Details (removes the partial dependency)
CREATE TABLE Training_Details (
    Training VARCHAR(50) PRIMARY KEY,
    Dept VARCHAR(10)
);

INSERT INTO Training_Details VALUES ('Oracle SQL', 'TT');
INSERT INTO Training_Details VALUES ('Java', 'BU');

-- Table 2: Employee_Training
CREATE TABLE Employee_Training (
    Empno INT,
    Training VARCHAR(50),
    Training_Date DATE,
    PRIMARY KEY (Empno, Training),
    FOREIGN KEY (Training) REFERENCES Training_Details(Training)
);

INSERT INTO Employee_Training VALUES (101, 'Oracle SQL', '2015-08-12');
INSERT INTO Employee_Training VALUES (101, 'Java', '2015-08-21');
INSERT INTO Employee_Training VALUES (102, 'Oracle SQL', '2014-09-18');

-- Now there are no partial dependencies.
SELECT * FROM Employee_Training;
SELECT * FROM Training_Details;
