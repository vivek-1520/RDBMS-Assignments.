/* 
Question 1: Normalize the following table into 1 Normal form:
Member_Id | First_Name | Last_Name | Hobbies
101       | Jayson     | Mark      | Cricket,Swimming,Football
102       | Ram        | Ganesh    | Swimming,Running,Music
103       | Raj        | Kishore   | Dancing,Singing,Running

Reasoning: 
The table has multiple values in the 'Hobbies' column. 
To convert it to 1st Normal Form (1NF), we need to make sure every column has only atomic (single) values.
We will split the comma-separated hobbies into separate rows.
*/

-- Creating the original unnormalized table
CREATE TABLE Member_Unnormalized (
    Member_Id INT,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Hobbies VARCHAR(100)
);

-- Inserting the raw data
INSERT INTO Member_Unnormalized VALUES (101, 'Jayson', 'Mark', 'Cricket,Swimming,Football');
INSERT INTO Member_Unnormalized VALUES (102, 'Ram', 'Ganesh', 'Swimming,Running,Music');
INSERT INTO Member_Unnormalized VALUES (103, 'Raj', 'Kishore', 'Dancing,Singing,Running');


-- SOLUTION: Creating the 1NF table
CREATE TABLE Member_1NF (
    Member_Id INT,
    First_Name VARCHAR(50),
    Last_Name VARCHAR(50),
    Hobby VARCHAR(50),
    PRIMARY KEY (Member_Id, Hobby)
);

-- Inserting the normalized data (one hobby per row)
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark', 'Cricket');
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark', 'Swimming');
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark', 'Football');

INSERT INTO Member_1NF VALUES (102, 'Ram', 'Ganesh', 'Swimming');
INSERT INTO Member_1NF VALUES (102, 'Ram', 'Ganesh', 'Running');
INSERT INTO Member_1NF VALUES (102, 'Ram', 'Ganesh', 'Music');

INSERT INTO Member_1NF VALUES (103, 'Raj', 'Kishore', 'Dancing');
INSERT INTO Member_1NF VALUES (103, 'Raj', 'Kishore', 'Singing');
INSERT INTO Member_1NF VALUES (103, 'Raj', 'Kishore', 'Running');

-- Checking the final output
SELECT * FROM Member_1NF;
