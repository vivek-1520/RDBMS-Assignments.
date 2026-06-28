/* 
Question 3: Normalize the following into 3rd Normal Form:
Member_Id | First_Name | Last_Name | Sports   | Fees
101       | Rajesh     | Chand     | Cricket  | 100
102       | Jayesh     | Raj       | Hockey   | 80
103       | Mark       | Dorson    | Football | 90

Reasoning:
In this table, the primary key is 'Member_Id'.
But the 'Fees' column depends on 'Sports', not on 'Member_Id'. 
Since Sports is a non-key attribute, this creates a transitive dependency (Member_Id -> Sports -> Fees).
To achieve 3NF, we need to remove the transitive dependency by creating a separate table for Sports and Fees.
*/

-- Creating the original 2NF table
CREATE TABLE Member_2NF (
    Member_Id INT PRIMARY KEY,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Sports VARCHAR(50),
    Fees INT
);

-- Inserting the data
INSERT INTO Member_2NF VALUES (101, 'Rajesh', 'Chand', 'Cricket', 100);
INSERT INTO Member_2NF VALUES (102, 'Jayesh', 'Raj', 'Hockey', 80);
INSERT INTO Member_2NF VALUES (103, 'Mark', 'Dorson', 'Football', 90);


-- SOLUTION: Converting to 3NF

-- Table 1: Sports Table (to hold the fees for each sport)
CREATE TABLE Sports_3NF (
    Sports VARCHAR(50) PRIMARY KEY,
    Fees INT
);

INSERT INTO Sports_3NF VALUES ('Cricket', 100);
INSERT INTO Sports_3NF VALUES ('Hockey', 80);
INSERT INTO Sports_3NF VALUES ('Football', 90);

-- Table 2: Member Details Table
CREATE TABLE Member_3NF (
    Member_Id INT PRIMARY KEY,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Sports VARCHAR(50),
    FOREIGN KEY (Sports) REFERENCES Sports_3NF(Sports)
);

INSERT INTO Member_3NF VALUES (101, 'Rajesh', 'Chand', 'Cricket');
INSERT INTO Member_3NF VALUES (102, 'Jayesh', 'Raj', 'Hockey');
INSERT INTO Member_3NF VALUES (103, 'Mark', 'Dorson', 'Football');

-- Checking the output
SELECT * FROM Sports_3NF;
SELECT * FROM Member_3NF;
