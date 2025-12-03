-- student management system
create database sms;
use sms;
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender CHAR(1),
    dob DATE,
    email VARCHAR(100),
    phone VARCHAR(15),
    address VARCHAR(255),
    enrollment_date DATE
);
INSERT INTO students (student_id, first_name, last_name, gender, dob, email, phone, address, enrollment_date)
VALUES
(1, 'John', 'Miller', 'M', '2003-05-12', 'john.miller@univ.edu', '1111111111', 'NY', '2022-08-01'),
(2, 'Sara', 'Lee', 'F', '2004-01-20', 'sara.lee@univ.edu', '2222222222', 'CA', '2022-08-01'),
(3, 'David', 'Clark', 'M', '2002-11-02', 'david.clark@univ.edu', '3333333333', 'TX', '2021-08-01'),
(4, 'Emily', 'Taylor', 'F', '2003-07-15', 'emily.taylor@univ.edu', '4444444444', 'FL', '2022-08-01'),
(5, 'Mike', 'Brown', 'M', '2003-09-30', 'mike.brown@univ.edu', '5555555555', 'NY', '2023-01-10'),
(6, 'Linda', 'White', 'F', '2004-03-22', 'linda.white@univ.edu', '6666666666', 'CA', '2023-01-10');


CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100)
);
INSERT INTO departments (dept_id, dept_name)
VALUES 
(1, 'Computer Science'),
(2, 'Business Management');


CREATE TABLE faculty (
    faculty_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    dept_id INT,
    email VARCHAR(100),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

INSERT INTO faculty (faculty_id, first_name, last_name, dept_id, email)
VALUES
(1, 'Alice', 'Johnson', 1, 'alice.johnson@univ.edu'),
(2, 'Brian', 'Smith', 1, 'brian.smith@univ.edu'),
(3, 'Clara', 'Davis', 2, 'clara.davis@univ.edu');

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    credits INT,
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
INSERT INTO courses (course_id, course_name, credits, dept_id)
VALUES
(101, 'Database Systems', 3, 1),
(102, 'Python Programming', 3, 1),
(201, 'Marketing Principles', 3, 2),
(202, 'Business Analytics', 4, 2);


CREATE TABLE class_schedule (
    class_id INT PRIMARY KEY,
    course_id INT,
    faculty_id INT,
    semester VARCHAR(20),
    year INT,
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (faculty_id) REFERENCES faculty(faculty_id)
);
INSERT INTO class_schedule (class_id, course_id, faculty_id, semester, year)
VALUES
(1, 101, 1, 'Fall', 2025),
(2, 102, 2, 'Fall', 2025),
(3, 201, 3, 'Fall', 2025),
(4, 202, 3, 'Fall', 2025);


CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT,
    class_id INT,
    enrollment_date DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (class_id) REFERENCES class_schedule(class_id)
);
INSERT INTO enrollments (enrollment_id, student_id, class_id, enrollment_date)
VALUES
(1, 1, 1, '2025-08-20'),
(2, 1, 2, '2025-08-20'),
(3, 2, 1, '2025-08-20'),
(4, 2, 3, '2025-08-20'),
(5, 3, 2, '2025-08-21'),
(6, 4, 4, '2025-08-21'),
(7, 5, 3, '2025-08-21'),
(8, 6, 4, '2025-08-22');


CREATE TABLE grades (
    grade_id INT PRIMARY KEY,
    enrollment_id INT,
    grade CHAR(2),
    grade_point DECIMAL(3,2),
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

CREATE TABLE attendance (
    attendance_id INT PRIMARY KEY,
    enrollment_id INT,
    class_date DATE,
    status VARCHAR(10),
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);
INSERT INTO grades (grade_id, enrollment_id, grade, grade_point)
VALUES
(1, 1, 'A', 4.00),
(2, 2, 'B', 3.00),
(3, 3, 'A', 4.00),
(4, 4, 'C', 2.00),
(5, 5, 'B', 3.00),
(6, 6, 'A', 4.00),
(7, 7, 'B', 3.00),
(8, 8, 'A', 4.00);

SELECT * FROM students;
SELECT * FROM courses;
SELECT * FROM enrollments;

-- Student GPA per semester
SELECT
  s.student_id,
  s.first_name || ' ' || s.last_name AS student_name,
  c.semester,
  c.year,
  ROUND(AVG(g.grade_point), 2) AS gpa
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN class_schedule c ON e.class_id = c.class_id
JOIN grades g ON e.enrollment_id = g.enrollment_id
GROUP BY s.student_id, student_name, c.semester, c.year
ORDER BY gpa DESC;


-- Top 5 courses by enrollment
SELECT
  c.course_name,
  COUNT(e.enrollment_id) AS total_enrolled
FROM courses c
JOIN class_schedule cs ON cs.course_id = c.course_id
JOIN enrollments e ON e.class_id = cs.class_id
GROUP BY c.course_name
ORDER BY total_enrolled DESC
LIMIT 5;

-- attendence workload
SELECT
  s.student_id,
  s.first_name || ' ' || s.last_name AS student_name,
  ROUND(SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS attendance_percentage
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
JOIN attendance a ON a.enrollment_id = e.enrollment_id
GROUP BY s.student_id, student_name
ORDER BY attendance_percentage DESC;


-- faculty workload
SELECT
  f.first_name || ' ' || f.last_name AS faculty_name,
  COUNT(DISTINCT cs.class_id) AS classes_taught,
  COUNT(DISTINCT e.student_id) AS total_students
FROM faculty f
JOIN class_schedule cs ON cs.faculty_id = f.faculty_id
JOIN enrollments e ON e.class_id = cs.class_id
GROUP BY faculty_name
ORDER BY total_students DESC;

SELECT COUNT(*) AS total_students FROM students;
SELECT COUNT(*) AS total_courses FROM courses;

-- SELECT c.course_name, COUNT(e.student_id) AS total_students
FROM courses c
LEFT JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_name
ORDER BY total_students DESC;

SELECT grade, COUNT(*) AS total
FROM grades
GROUP BY grade
ORDER BY grade;

SELECT gender, COUNT(*) AS total
FROM students
GROUP BY gender;

SELECT 
    DATE_FORMAT(enrollment_date, '%Y-%m') AS month,
    COUNT(*) AS total_enrollments
FROM enrollments
GROUP BY DATE_FORMAT(enrollment_date, '%Y-%m')
ORDER BY month;



SELECT 
    DATE_FORMAT(enrollment_date, '%Y-%m') AS month,
    COUNT(*) AS total_enrollments
FROM enrollments
GROUP BY DATE_FORMAT(enrollment_date, '%Y-%m')
ORDER BY month;




