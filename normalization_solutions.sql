-- ============================================================
-- TM1 -> Introduction to RDBMS
-- Topic: Normalization
-- Solutions: 1NF, 2NF, 3NF + Hands-on Assignments
-- ============================================================


-- ============================================================
-- QUESTION 1: Normalize to 1st Normal Form (1NF)
-- ============================================================
-- Original (Unnormalized) Table:
-- Member_Id | First_Name | Last_Name | Hobbies
-- 101       | Jayson     | Mark      | Cricket, Swimming, Football
-- 102       | Ram        | Ganesh    | Swimming, Running, Music
-- 103       | Raj        | Kishore   | Dancing, Singing, Running
--
-- Problem: The 'Hobbies' column contains multiple values (not atomic).
-- 1NF Rule: Every column must contain atomic (indivisible) values.
-- Solution: Split multi-valued 'Hobbies' into separate rows.
-- ============================================================

-- Step 1: Create the original unnormalized table
CREATE TABLE Member_Unnormalized (
    Member_Id   INT,
    First_Name  VARCHAR(50),
    Last_Name   VARCHAR(50),
    Hobbies     VARCHAR(100)  -- violates 1NF: multiple values in one cell
);

INSERT INTO Member_Unnormalized VALUES (101, 'Jayson', 'Mark',    'Cricket,Swimming,Football');
INSERT INTO Member_Unnormalized VALUES (102, 'Ram',    'Ganesh',  'Swimming,Running,Music');
INSERT INTO Member_Unnormalized VALUES (103, 'Raj',    'Kishore', 'Dancing,Singing,Running');

-- Step 2: Create the 1NF-compliant table (each cell holds ONE value)
CREATE TABLE Member_1NF (
    Member_Id   INT,
    First_Name  VARCHAR(50),
    Last_Name   VARCHAR(50),
    Hobby       VARCHAR(50),  -- atomic: one hobby per row
    PRIMARY KEY (Member_Id, Hobby)
);

-- Now each hobby gets its own row
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark',    'Cricket');
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark',    'Swimming');
INSERT INTO Member_1NF VALUES (101, 'Jayson', 'Mark',    'Football');
INSERT INTO Member_1NF VALUES (102, 'Ram',    'Ganesh',  'Swimming');
INSERT INTO Member_1NF VALUES (102, 'Ram',    'Ganesh',  'Running');
INSERT INTO Member_1NF VALUES (102, 'Ram',    'Ganesh',  'Music');
INSERT INTO Member_1NF VALUES (103, 'Raj',    'Kishore', 'Dancing');
INSERT INTO Member_1NF VALUES (103, 'Raj',    'Kishore', 'Singing');
INSERT INTO Member_1NF VALUES (103, 'Raj',    'Kishore', 'Running');

-- Verify
SELECT * FROM Member_1NF ORDER BY Member_Id, Hobby;

/*
  Result after 1NF:
  Member_Id | First_Name | Last_Name | Hobby
  101       | Jayson     | Mark      | Cricket
  101       | Jayson     | Mark      | Swimming
  101       | Jayson     | Mark      | Football
  102       | Ram        | Ganesh    | Swimming
  102       | Ram        | Ganesh    | Running
  102       | Ram        | Ganesh    | Music
  103       | Raj        | Kishore   | Dancing
  103       | Raj        | Kishore   | Singing
  103       | Raj        | Kishore   | Running
*/


-- ============================================================
-- QUESTION 2: Normalize to 2nd Normal Form (2NF)
-- ============================================================
-- Original Table (already in 1NF):
-- Empno | Training   | Training_Date | Dept
-- 101   | Oracle SQL | 12-Aug-2015   | TT
-- 101   | Java       | 21-Aug-2015   | BU
-- 102   | Oracle SQL | 18-Sep-2014   | TT
--
-- Composite Primary Key: (Empno, Training)
-- Problem: 'Dept' depends ONLY on Empno, not on the full composite key.
--          This is a Partial Dependency — violates 2NF.
-- 2NF Rule: No non-key attribute should be partially dependent on
--           part of a composite primary key.
-- Solution: Decompose into two tables — remove partial dependency.
-- ============================================================

-- Original table (1NF, but NOT 2NF)
CREATE TABLE Training_1NF (
    Empno           INT,
    Training        VARCHAR(50),
    Training_Date   DATE,
    Dept            VARCHAR(10),  -- partially depends only on Empno
    PRIMARY KEY (Empno, Training)
);

INSERT INTO Training_1NF VALUES (101, 'Oracle SQL', '2015-08-12', 'TT');
INSERT INTO Training_1NF VALUES (101, 'Java',       '2015-08-21', 'BU');
INSERT INTO Training_1NF VALUES (102, 'Oracle SQL', '2014-09-18', 'TT');

-- Step 1: Table 1 — Employee table (Empno -> Dept, full dependency)
CREATE TABLE Employee_2NF (
    Empno   INT PRIMARY KEY,
    Dept    VARCHAR(10)
);

INSERT INTO Employee_2NF VALUES (101, 'TT');
INSERT INTO Employee_2NF VALUES (102, 'TT');

-- Step 2: Table 2 — Training table (Empno + Training -> Training_Date)
CREATE TABLE Training_2NF (
    Empno           INT,
    Training        VARCHAR(50),
    Training_Date   DATE,
    PRIMARY KEY (Empno, Training),
    FOREIGN KEY (Empno) REFERENCES Employee_2NF(Empno)
);

INSERT INTO Training_2NF VALUES (101, 'Oracle SQL', '2015-08-12');
INSERT INTO Training_2NF VALUES (101, 'Java',       '2015-08-21');
INSERT INTO Training_2NF VALUES (102, 'Oracle SQL', '2014-09-18');

-- Verify: Join to reconstruct original data
SELECT t.Empno, t.Training, t.Training_Date, e.Dept
FROM   Training_2NF t
JOIN   Employee_2NF e ON t.Empno = e.Empno
ORDER BY t.Empno, t.Training;

/*
  Result after 2NF decomposition:
  Employee_2NF:
    Empno | Dept
    101   | TT
    102   | TT

  Training_2NF:
    Empno | Training   | Training_Date
    101   | Java       | 2015-08-21
    101   | Oracle SQL | 2015-08-12
    102   | Oracle SQL | 2014-09-18
*/


-- ============================================================
-- QUESTION 3: Normalize to 3rd Normal Form (3NF)
-- ============================================================
-- Original Table (already in 2NF):
-- Member_Id | First_Name | Last_Name | Sports   | Fees
-- 101       | Rajesh     | Chand     | Cricket  | 100
-- 102       | Jayesh     | Raj       | Hockey   | 80
-- 103       | Mark       | Dorson    | Football | 90
--
-- Primary Key: Member_Id
-- Problem: Fees depends on Sports, not on Member_Id directly.
--          Sports -> Fees is a Transitive Dependency — violates 3NF.
-- 3NF Rule: No non-key attribute should transitively depend on
--           the primary key (via another non-key attribute).
-- Solution: Remove transitive dependency by splitting into two tables.
-- ============================================================

-- Original table (2NF, but NOT 3NF)
CREATE TABLE Member_2NF (
    Member_Id   INT PRIMARY KEY,
    First_Name  VARCHAR(50),
    Last_Name   VARCHAR(50),
    Sports      VARCHAR(50),
    Fees        INT             -- transitively depends on Sports, not Member_Id
);

INSERT INTO Member_2NF VALUES (101, 'Rajesh', 'Chand',  'Cricket',  100);
INSERT INTO Member_2NF VALUES (102, 'Jayesh', 'Raj',    'Hockey',   80);
INSERT INTO Member_2NF VALUES (103, 'Mark',   'Dorson', 'Football', 90);

-- Step 1: Sports table (Sports -> Fees, direct dependency)
CREATE TABLE Sports_3NF (
    Sports  VARCHAR(50) PRIMARY KEY,
    Fees    INT
);

INSERT INTO Sports_3NF VALUES ('Cricket',  100);
INSERT INTO Sports_3NF VALUES ('Hockey',   80);
INSERT INTO Sports_3NF VALUES ('Football', 90);

-- Step 2: Member table (Member_Id -> Member details + Sports FK)
CREATE TABLE Member_3NF (
    Member_Id   INT PRIMARY KEY,
    First_Name  VARCHAR(50),
    Last_Name   VARCHAR(50),
    Sports      VARCHAR(50),
    FOREIGN KEY (Sports) REFERENCES Sports_3NF(Sports)
);

INSERT INTO Member_3NF VALUES (101, 'Rajesh', 'Chand',  'Cricket');
INSERT INTO Member_3NF VALUES (102, 'Jayesh', 'Raj',    'Hockey');
INSERT INTO Member_3NF VALUES (103, 'Mark',   'Dorson', 'Football');

-- Verify: Join to reconstruct original data
SELECT m.Member_Id, m.First_Name, m.Last_Name, m.Sports, s.Fees
FROM   Member_3NF m
JOIN   Sports_3NF s ON m.Sports = s.Sports
ORDER BY m.Member_Id;

/*
  Result after 3NF decomposition:
  Sports_3NF:
    Sports   | Fees
    Cricket  | 100
    Football | 90
    Hockey   | 80

  Member_3NF:
    Member_Id | First_Name | Last_Name | Sports
    101       | Rajesh     | Chand     | Cricket
    102       | Jayesh     | Raj       | Hockey
    103       | Mark       | Dorson    | Football
*/


-- ============================================================
-- HANDS-ON ASSIGNMENT 1 (Category: M)
-- Table: EMPLOYEE (EMPNO, ENAME, SAL, DEPTNO, DNAME, LOC)
-- Observe the structure and suggest if it can be further normalized.
-- ============================================================

/*
  ANALYSIS:
  ---------
  Primary Key: EMPNO

  Dependencies:
    EMPNO  -> ENAME, SAL, DEPTNO   (direct dependencies on PK)
    DEPTNO -> DNAME, LOC           (DNAME and LOC depend on DEPTNO, not EMPNO)

  Current Normal Form: 2NF
  - The table is in 1NF (all atomic values, single primary key).
  - It is in 2NF (no partial dependencies since PK is a single column).
  - It VIOLATES 3NF because DNAME and LOC are transitively dependent
    on EMPNO through DEPTNO:
      EMPNO -> DEPTNO -> DNAME
      EMPNO -> DEPTNO -> LOC

  Problems (Anomalies due to Transitive Dependency):
    - Update Anomaly: Changing a department name requires updating
      every employee row in that department.
    - Insertion Anomaly: Cannot insert a new department without an employee.
    - Deletion Anomaly: Deleting all employees of a dept loses dept info.

  Next Normal Form: 3NF
  Solution: Decompose into two tables to remove transitive dependency.
*/

-- Original EMPLOYEE table (in 2NF, violates 3NF)
CREATE TABLE Employee_Original (
    EMPNO   INT PRIMARY KEY,
    ENAME   VARCHAR(50),
    SAL     DECIMAL(10,2),
    DEPTNO  INT,
    DNAME   VARCHAR(50),  -- transitively depends on DEPTNO
    LOC     VARCHAR(50)   -- transitively depends on DEPTNO
);

INSERT INTO Employee_Original VALUES (7369, 'SMITH',  800.00,  20, 'RESEARCH',   'DALLAS');
INSERT INTO Employee_Original VALUES (7499, 'ALLEN',  1600.00, 30, 'SALES',      'CHICAGO');
INSERT INTO Employee_Original VALUES (7521, 'WARD',   1250.00, 30, 'SALES',      'CHICAGO');
INSERT INTO Employee_Original VALUES (7566, 'JONES',  2975.00, 20, 'RESEARCH',   'DALLAS');
INSERT INTO Employee_Original VALUES (7839, 'KING',   5000.00, 10, 'ACCOUNTING', 'NEW YORK');

-- After converting to 3NF:

-- Table 1: DEPARTMENT (removes transitive dependency)
CREATE TABLE Department_3NF (
    DEPTNO  INT PRIMARY KEY,
    DNAME   VARCHAR(50),
    LOC     VARCHAR(50)
);

INSERT INTO Department_3NF VALUES (10, 'ACCOUNTING', 'NEW YORK');
INSERT INTO Department_3NF VALUES (20, 'RESEARCH',   'DALLAS');
INSERT INTO Department_3NF VALUES (30, 'SALES',      'CHICAGO');

-- Table 2: EMPLOYEE (only direct dependencies on EMPNO)
CREATE TABLE Employee_3NF (
    EMPNO   INT PRIMARY KEY,
    ENAME   VARCHAR(50),
    SAL     DECIMAL(10,2),
    DEPTNO  INT,
    FOREIGN KEY (DEPTNO) REFERENCES Department_3NF(DEPTNO)
);

INSERT INTO Employee_3NF VALUES (7369, 'SMITH', 800.00,  20);
INSERT INTO Employee_3NF VALUES (7499, 'ALLEN', 1600.00, 30);
INSERT INTO Employee_3NF VALUES (7521, 'WARD',  1250.00, 30);
INSERT INTO Employee_3NF VALUES (7566, 'JONES', 2975.00, 20);
INSERT INTO Employee_3NF VALUES (7839, 'KING',  5000.00, 10);

-- Verify
SELECT e.EMPNO, e.ENAME, e.SAL, d.DEPTNO, d.DNAME, d.LOC
FROM   Employee_3NF e
JOIN   Department_3NF d ON e.DEPTNO = d.DEPTNO
ORDER BY e.EMPNO;


-- ============================================================
-- HANDS-ON ASSIGNMENT 2 (Category: S)
-- Table: STUDENT (ROLLNO, NAME, AGE, EXAM, MARKS, GRADE)
-- Observe the structure and suggest if it can be further normalized.
-- ============================================================

/*
  ANALYSIS:
  ---------
  Composite Primary Key: (ROLLNO, EXAM)

  Dependencies:
    (ROLLNO, EXAM) -> MARKS, GRADE  (full dependency on composite PK)
    ROLLNO         -> NAME, AGE     (partial dependency — violates 2NF!)
    MARKS          -> GRADE         (transitive dependency — violates 3NF!)

  Current Normal Form: 1NF
  - All values are atomic.
  - Has a composite primary key.

  Violation 1 — Partial Dependency (fails 2NF):
    NAME and AGE depend only on ROLLNO, not on the full (ROLLNO, EXAM) key.

  Violation 2 — Transitive Dependency (fails 3NF):
    GRADE depends on MARKS, not directly on the composite key.
    ROLLNO, EXAM -> MARKS -> GRADE

  Solution: Normalize step by step.
*/

-- Original STUDENT table (only 1NF)
CREATE TABLE Student_1NF (
    ROLLNO  INT,
    NAME    VARCHAR(50),
    AGE     INT,
    EXAM    VARCHAR(50),
    MARKS   INT,
    GRADE   VARCHAR(5),
    PRIMARY KEY (ROLLNO, EXAM)
);

INSERT INTO Student_1NF VALUES (1, 'Alice', 20, 'Math',    85, 'A');
INSERT INTO Student_1NF VALUES (1, 'Alice', 20, 'Science', 72, 'B');
INSERT INTO Student_1NF VALUES (2, 'Bob',   21, 'Math',    60, 'C');
INSERT INTO Student_1NF VALUES (2, 'Bob',   21, 'Science', 91, 'A');

-- After 2NF: Remove partial dependency (NAME, AGE depend only on ROLLNO)

-- Table 1: STUDENT details
CREATE TABLE Student_2NF (
    ROLLNO  INT PRIMARY KEY,
    NAME    VARCHAR(50),
    AGE     INT
);

INSERT INTO Student_2NF VALUES (1, 'Alice', 20);
INSERT INTO Student_2NF VALUES (2, 'Bob',   21);

-- Table 2: EXAM details (composite PK: ROLLNO + EXAM)
CREATE TABLE StudentExam_2NF (
    ROLLNO  INT,
    EXAM    VARCHAR(50),
    MARKS   INT,
    GRADE   VARCHAR(5),  -- still transitively depends on MARKS
    PRIMARY KEY (ROLLNO, EXAM),
    FOREIGN KEY (ROLLNO) REFERENCES Student_2NF(ROLLNO)
);

INSERT INTO StudentExam_2NF VALUES (1, 'Math',    85, 'A');
INSERT INTO StudentExam_2NF VALUES (1, 'Science', 72, 'B');
INSERT INTO StudentExam_2NF VALUES (2, 'Math',    60, 'C');
INSERT INTO StudentExam_2NF VALUES (2, 'Science', 91, 'A');

-- After 3NF: Remove transitive dependency (GRADE depends on MARKS)

-- Table 3: Grade scale (MARKS range -> GRADE)
CREATE TABLE GradeScale_3NF (
    Min_Marks   INT,
    Max_Marks   INT,
    GRADE       VARCHAR(5) PRIMARY KEY
);

INSERT INTO GradeScale_3NF VALUES (90, 100, 'A');
INSERT INTO GradeScale_3NF VALUES (70, 89,  'B');
INSERT INTO GradeScale_3NF VALUES (50, 69,  'C');
INSERT INTO GradeScale_3NF VALUES (0,  49,  'D');

-- Table 4: Updated EXAM table without GRADE (3NF)
CREATE TABLE StudentExam_3NF (
    ROLLNO  INT,
    EXAM    VARCHAR(50),
    MARKS   INT,
    PRIMARY KEY (ROLLNO, EXAM),
    FOREIGN KEY (ROLLNO) REFERENCES Student_2NF(ROLLNO)
);

INSERT INTO StudentExam_3NF VALUES (1, 'Math',    85);
INSERT INTO StudentExam_3NF VALUES (1, 'Science', 72);
INSERT INTO StudentExam_3NF VALUES (2, 'Math',    60);
INSERT INTO StudentExam_3NF VALUES (2, 'Science', 91);

-- Verify: Reconstruct full data
SELECT s.ROLLNO, s.NAME, s.AGE, e.EXAM, e.MARKS, g.GRADE
FROM   StudentExam_3NF e
JOIN   Student_2NF s     ON e.ROLLNO = s.ROLLNO
JOIN   GradeScale_3NF g  ON e.MARKS BETWEEN g.Min_Marks AND g.Max_Marks
ORDER BY s.ROLLNO, e.EXAM;


-- ============================================================
-- HANDS-ON ASSIGNMENT 3 (Category: S)
-- Table: EMPLOYEE (EMPNO, PROJECT_NO, NO_OF_DAYS, CUSTOMERNAME)
-- Composite Primary Key: (EMPNO, PROJECT_NO)
-- Identify the problem and suggest a solution.
-- ============================================================

/*
  ANALYSIS:
  ---------
  Composite Primary Key: (EMPNO, PROJECT_NO)

  Dependencies:
    (EMPNO, PROJECT_NO) -> NO_OF_DAYS    (full dependency — correct)
    PROJECT_NO          -> CUSTOMERNAME  (partial dependency — violates 2NF!)

  Current Normal Form: 1NF
  Problem: CUSTOMERNAME depends only on PROJECT_NO, not on the full
           composite key (EMPNO, PROJECT_NO). This is a Partial Dependency.

  Anomalies caused:
    - Update Anomaly: Changing a customer name for a project requires
      updating every row with that project number.
    - Insertion Anomaly: Cannot add a new project without assigning
      at least one employee to it.
    - Deletion Anomaly: Removing the only employee from a project
      causes loss of the customer name.

  Solution: Normalize to 2NF by removing the partial dependency.
  Decompose into two tables:
    1. PROJECT table: PROJECT_NO -> CUSTOMERNAME
    2. EMPLOYEE_PROJECT table: (EMPNO, PROJECT_NO) -> NO_OF_DAYS
*/

-- Original table (1NF, violates 2NF)
CREATE TABLE EmpProject_1NF (
    EMPNO           INT,
    PROJECT_NO      INT,
    NO_OF_DAYS      INT,
    CUSTOMERNAME    VARCHAR(100),  -- partially depends only on PROJECT_NO
    PRIMARY KEY (EMPNO, PROJECT_NO)
);

INSERT INTO EmpProject_1NF VALUES (101, 1, 30, 'Infosys');
INSERT INTO EmpProject_1NF VALUES (101, 2, 15, 'TCS');
INSERT INTO EmpProject_1NF VALUES (102, 1, 25, 'Infosys');
INSERT INTO EmpProject_1NF VALUES (103, 3, 40, 'Wipro');

-- After 2NF decomposition:

-- Table 1: PROJECT (PROJECT_NO -> CUSTOMERNAME)
CREATE TABLE Project_2NF (
    PROJECT_NO      INT PRIMARY KEY,
    CUSTOMERNAME    VARCHAR(100)
);

INSERT INTO Project_2NF VALUES (1, 'Infosys');
INSERT INTO Project_2NF VALUES (2, 'TCS');
INSERT INTO Project_2NF VALUES (3, 'Wipro');

-- Table 2: EMPLOYEE_PROJECT (full composite key dependency)
CREATE TABLE EmpProject_2NF (
    EMPNO       INT,
    PROJECT_NO  INT,
    NO_OF_DAYS  INT,
    PRIMARY KEY (EMPNO, PROJECT_NO),
    FOREIGN KEY (PROJECT_NO) REFERENCES Project_2NF(PROJECT_NO)
);

INSERT INTO EmpProject_2NF VALUES (101, 1, 30);
INSERT INTO EmpProject_2NF VALUES (101, 2, 15);
INSERT INTO EmpProject_2NF VALUES (102, 1, 25);
INSERT INTO EmpProject_2NF VALUES (103, 3, 40);

-- Verify: Join to reconstruct original data
SELECT ep.EMPNO, ep.PROJECT_NO, ep.NO_OF_DAYS, p.CUSTOMERNAME
FROM   EmpProject_2NF ep
JOIN   Project_2NF p ON ep.PROJECT_NO = p.PROJECT_NO
ORDER BY ep.EMPNO, ep.PROJECT_NO;

/*
  Result after 2NF decomposition:

  Project_2NF:
    PROJECT_NO | CUSTOMERNAME
    1          | Infosys
    2          | TCS
    3          | Wipro

  EmpProject_2NF:
    EMPNO | PROJECT_NO | NO_OF_DAYS
    101   | 1          | 30
    101   | 2          | 15
    102   | 1          | 25
    103   | 3          | 40
*/

-- ============================================================
-- END OF NORMALIZATION SOLUTIONS
-- ============================================================
