/*
Hands-on Assignments for Normalization

Assignment 1 (Category: M)
Observe the structures of a given EMPLOYEE table as below and suggest if this table can be further Normalized
EMPNO, ENAME, SAL, DEPTNO, DNAME, LOC
Explain what normal form this table is and how you can make this into next normal form
*/

-- Answer for Assignment 1:
-- The table is currently in 2NF.
-- It violates 3NF because there is a transitive dependency: EMPNO -> DEPTNO -> (DNAME, LOC).
-- Department Name (DNAME) and Location (LOC) depend on DEPTNO, not directly on EMPNO.
-- To fix this, we split it into two tables:
-- 1. DEPARTMENT (DEPTNO, DNAME, LOC)
-- 2. EMPLOYEE (EMPNO, ENAME, SAL, DEPTNO)


/*
Assignment 2 (Category: S)
Observe the structures of a given STUDENT table as below and suggest if this table can be further Normalized
ROLLNO, NAME, AGE, EXAM, MARKS, GRADE
Explain what normal form this table is and how you can make this into next normal form
*/

-- Answer for Assignment 2:
-- The table is in 1NF (assuming atomic values). The primary key is (ROLLNO, EXAM).
-- It violates 2NF because of a partial dependency: NAME and AGE depend only on ROLLNO, not on EXAM.
-- It also violates 3NF because GRADE depends on MARKS (transitive dependency).
-- To fully normalize to 3NF, we need three tables:
-- 1. STUDENT (ROLLNO, NAME, AGE)
-- 2. EXAM_RECORDS (ROLLNO, EXAM, MARKS)
-- 3. GRADE_SCALE (MIN_MARKS, MAX_MARKS, GRADE)


/*
Assignment 3 (Category: S)
Observe the structure of a given EMPLOYEE table and suggest what kind of problem this table has and how to solve the problem
EMPNO, PROJECT_NO, NO_OF_DAYS, CUSTOMERNAME
In the above table EMPNO AND PROJECT_NO both are together a composite primary key
*/

-- Answer for Assignment 3:
-- Problem: This table has a Partial Dependency, meaning it is only in 1NF and violates 2NF.
-- CUSTOMERNAME depends only on PROJECT_NO, but the primary key is (EMPNO, PROJECT_NO).
-- This causes problems (update anomalies): if a customer name changes, we have to update multiple employee records.
-- Solution: Decompose into two tables to reach 2NF:
-- 1. PROJECT (PROJECT_NO, CUSTOMERNAME)
-- 2. EMPLOYEE_PROJECT (EMPNO, PROJECT_NO, NO_OF_DAYS)
