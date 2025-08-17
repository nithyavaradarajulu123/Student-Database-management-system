--creating tables
-- Students Table
CREATE TABLE Students (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    dob DATE,
    gender CHAR(1),
    address TEXT,
    email VARCHAR(100),
    phone VARCHAR(15)
);

-- Departments Table
CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100)
);

-- Courses Table
CREATE TABLE Courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id)
);

-- Enrollments Table
CREATE TABLE Enrollments (
    student_id INT,
    course_id INT,
    enrollment_date DATE,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- Attendance Table
CREATE TABLE Attendance (
    attendance_id INT PRIMARY KEY ,
    student_id INT,
    course_id INT,
    date DATE,
    status VARCHAR(10), -- 'Present' or 'Absent'
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- Performance Table
CREATE TABLE Performance (
    student_id INT,
    course_id INT,
    grade CHAR(2),
    semester VARCHAR(10),
    PRIMARY KEY (student_id, course_id, semester),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);
--inserting values
-- Departments
INSERT INTO Departments VALUES (1, 'Computer Science'), (2, 'Mathematics');

-- Courses
INSERT INTO Courses VALUES 
(101, 'Data Structures', 1),
(102, 'Algorithms', 1),
(201, 'Calculus', 2),
(202, 'Statistics', 2);

-- Students
INSERT INTO Students VALUES 
(1, 'nav', 'raj', '2003-04-19', 'F', 'cmk', 'nav132@gmail.com', '7865482432'),
(2, 'vino', 'varad', '2002-11-03', 'M', 'pvpur', 'vinayra@gmail.com', '8965473424');
(3, 'bhargav', 'mano', '2004-01-06', 'M', 'pandari', 'bhargav3@gmail.com', '6342498765');
(4, 'hani', 'mani', '2003-11-18', 'F', 'deshk', 'hani98@gmail.com', '8924789310');



-- Enrollments
INSERT INTO Enrollments VALUES 
(1, 101, '2025-08-01'),
(3, 201, '2025-08-01'),
(2, 101, '2025-08-01'),
(2, 102, '2025-08-01');

-- Attendance
INSERT INTO Attendance (student_id, course_id, date, status) VALUES
(4, 101, '2025-08-10', 'Present'),
(1, 101, '2025-08-11', 'Absent'),
(2, 101, '2025-08-10', 'Present'),
(2, 102, '2025-08-11', 'Present');

-- Performance
INSERT INTO Performance VALUES
(1, 101, 'A', 'Fall2025'),
(4, 201, 'B', 'Fall2025'),
(2, 101, 'C', 'Fall2025'),
(2, 102, 'B', 'Fall2025');

--Get list of all students with department names
SELECT s.student_id, s.first_name, s.last_name, d.dept_name
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses c ON e.course_id = c.course_id
JOIN Departments d ON c.dept_id = d.dept_id
GROUP BY s.student_id, c.dept_id;

--Attendance percentage of each student in a course
SELECT 
    s.first_name || ' ' || s.last_name AS student_name,
    c.course_name,
    COUNT(CASE WHEN a.status = 'Present' THEN 1 END)*100.0 / COUNT(*) AS attendance_percentage
FROM Attendance a
JOIN Students s ON s.student_id = a.student_id
JOIN Courses c ON c.course_id = a.course_id
GROUP BY a.student_id, a.course_id;

--GPA (Grade Point Average) per student
SELECT
    s.first_name || ' ' || s.last_name AS student_name,
    ROUND(AVG(CASE grade
        WHEN 'A' THEN 4
        WHEN 'B' THEN 3
        WHEN 'C' THEN 2
        WHEN 'D' THEN 1
        ELSE 0 END), 2) AS GPA
FROM Performance p
JOIN Students s ON s.student_id = p.student_id
GROUP BY s.student_id;

--Courses offered by each department
SELECT d.dept_name, COUNT(c.course_id) AS total_courses
FROM Courses c
JOIN Departments d ON d.dept_id = c.dept_id
GROUP BY d.dept_id;

--Get top-performing students (grade = A) per Course
SELECT 
    c.course_name,
    s.first_name || ' ' || s.last_name AS top_student
FROM Performance p
JOIN Students s ON p.student_id = s.student_id
JOIN Courses c ON p.course_id = c.course_id
WHERE p.grade = 'A'
ORDER BY c.course_name;

--List of students with attendance < 75% in any course
SELECT 
    s.student_id,
    s.first_name || ' ' || s.last_name AS student_name,
    c.course_name,
    ROUND(100.0 * SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attendance_percent
FROM Attendance a
JOIN Students s ON s.student_id = a.student_id
JOIN Courses c ON c.course_id = a.course_id
GROUP BY s.student_id, c.course_id
HAVING attendance_percent < 75;




