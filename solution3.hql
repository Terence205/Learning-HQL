-- Task: Create a 0NF table for student evaluations, insert data, and select from it.
-- This script is intended for processing with Beeline in Hive.

-- Drop the table if it already exists to ensure a clean run
DROP TABLE IF EXISTS students_0nf;

-- (1) Create an internal (managed) table with a nested structure (0NF).
-- The 'evaluations' column is an ARRAY of STRUCTs to hold subject codes and their evaluations.
CREATE TABLE students_0nf (
  student_number INT,
  evaluations ARRAY<STRUCT<subject: STRING, evaluation: INT>>
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.lazy.LazySimpleSerDe'
WITH SERDEPROPERTIES (
  'field.delim'=',',
  'collection.delim'=',',
  'mapkey.delim'=':'
);

-- (2) Load sample data into the table using INSERT statements.
-- The data is structured to match the complex column type defined above.
-- Using separate INSERT...SELECT statements for better compatibility.
INSERT INTO TABLE students_0nf
SELECT 1111, array(named_struct('subject', 'CSIT111', 'evaluation', 1), named_struct('subject', 'CSIT121', 'evaluation', 23), named_struct('subject', 'CSIT101', 'evaluation', 50), named_struct('subject', 'CSIT235', 'evaluation', 99), named_struct('subject', 'ISIT312', 'evaluation', 2));

INSERT INTO TABLE students_0nf
SELECT 1112, array(named_struct('subject', 'CSIT101', 'evaluation', 56), named_struct('subject', 'CSIT111', 'evaluation', 78), named_struct('subject', 'CSIT115', 'evaluation', 10), named_struct('subject', 'ISIT312', 'evaluation', 5));

INSERT INTO TABLE students_0nf
SELECT 1113, array(named_struct('subject', 'CSIT121', 'evaluation', 76), named_struct('subject', 'CSIT235', 'evaluation', 87), named_struct('subject', 'ISIT312', 'evaluation', 49));

INSERT INTO TABLE students_0nf
SELECT 1114, array(named_struct('subject', 'CSIT111', 'evaluation', 50), named_struct('subject', 'ISIT312', 'evaluation', 45));

INSERT INTO TABLE students_0nf
SELECT 1115, array(named_struct('subject', 'ISIT115', 'evaluation', 67), named_struct('subject', 'CSCI235', 'evaluation', 45), named_struct('subject', 'CSIT127', 'evaluation', 56));

-- (3) List the contents of the table.
-- This SELECT statement retrieves all records from the newly created and populated table.
SELECT * FROM students_0nf;
