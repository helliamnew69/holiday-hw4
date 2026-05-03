-- =====================================
-- 1. TẠO DATABASE
-- =====================================
CREATE DATABASE IF NOT EXISTS EduPro;
USE EduPro;

-- =====================================
-- 2. TẠO BẢNG (DDL)
-- =====================================

CREATE TABLE teachers (
    id INT PRIMARY KEY,
    full_name VARCHAR(100),
    salary DECIMAL(12,2) CHECK (salary >= 0)
);

CREATE TABLE courses (
    id INT PRIMARY KEY,
    course_name VARCHAR(100),
    teacher_id INT NULL,
    credits INT CHECK (credits > 0),
    tuition_fee DECIMAL(12,2) CHECK (tuition_fee >= 0),
    FOREIGN KEY (teacher_id) REFERENCES teachers(id)
);

CREATE TABLE students (
    id INT PRIMARY KEY,
    full_name VARCHAR(100),
    date_of_birth DATE,
    gender ENUM('Male','Female','Other')
);

CREATE TABLE enrollments (
    id INT PRIMARY KEY,
    student_id INT,
    course_id INT,
    date DATE,
    score DECIMAL(4,2) NULL,
    FOREIGN KEY (student_id) REFERENCES students(id),
    FOREIGN KEY (course_id) REFERENCES courses(id)
);

-- =====================================
-- 3. INSERT DỮ LIỆU (DML)
-- =====================================

INSERT INTO teachers VALUES
(1,'Nguyen Van IT',10000000),
(2,'Tran Thi Math',9000000),
(3,'Le Van IT',11000000);

INSERT INTO courses VALUES
(1,'Java Programming',1,3,3000000),
(2,'Database Systems',1,3,3200000),
(3,'Web Development',3,4,3500000),
(4,'Data Structures',2,3,2800000),
(5,'Operating Systems',2,3,3000000),
(6,'Machine Learning',NULL,4,5000000),
(7,'Tiếng Anh Giao Tiếp',NULL,2,2000000),
(8,'Triết học',NULL,2,1500000);

INSERT INTO students VALUES
(1,'Student A','2005-01-01','Male'),
(2,'Student B','2005-02-02','Female'),
(3,'Student C','2004-03-03','Male'),
(4,'Student D','2005-04-04','Female'),
(5,'Student E','2003-05-05','Male'),
(6,'Student F','2002-06-06','Female'),
(7,'Student G','2001-07-07','Male'),
(8,'Student H','2000-08-08','Female'),
(9,'Student I','1999-09-09','Male'),
(10,'Student J','2005-10-10','Female');

INSERT INTO enrollments VALUES
(1,1,1,'2024-01-01',8.5),
(2,2,1,'2024-01-02',7.0),
(3,3,2,'2024-01-03',9.0),
(4,4,2,'2024-01-04',NULL),
(5,5,3,'2024-01-05',6.5),
(6,6,3,'2024-01-06',7.5),
(7,7,4,'2024-01-07',8.0),
(8,8,4,'2024-01-08',NULL),
(9,9,5,'2024-01-09',7.2),
(10,10,5,'2024-01-10',6.8),
(11,1,3,'2024-01-11',9.1),
(12,2,4,'2024-01-12',8.3),
(13,3,5,'2024-01-13',7.9),
(14,4,1,'2024-01-14',6.0),
(15,5,2,'2024-01-15',8.7),
(16,1,7,'2024-01-16',9.5),
(17,2,7,'2024-01-17',9.5),
(18,3,7,'2024-01-18',8.0),
(19,4,8,'2024-01-19',6.0);

-- =====================================
-- 4. UPDATE
-- =====================================

UPDATE teachers
SET salary = salary * 1.1
WHERE full_name LIKE '%IT%';

-- =====================================
-- 5. TRUY VẤN CƠ BẢN
-- =====================================

SELECT c.id, c.course_name, t.full_name
FROM courses c
LEFT JOIN teachers t ON c.teacher_id = t.id;

SELECT *
FROM students
WHERE YEAR(date_of_birth) = 2005;

SELECT s.id, s.full_name, e.score
FROM enrollments e
JOIN students s ON e.student_id = s.id
JOIN courses c ON e.course_id = c.id
WHERE c.course_name = 'Web Development'
ORDER BY e.score DESC;

SELECT s.full_name, c.course_name, t.full_name
FROM enrollments e
JOIN students s ON e.student_id = s.id
JOIN courses c ON e.course_id = c.id
LEFT JOIN teachers t ON c.teacher_id = t.id;

-- =====================================
-- 6. PHÂN TÍCH
-- =====================================

SELECT t.full_name, COUNT(c.id)
FROM teachers t
LEFT JOIN courses c ON t.id = c.teacher_id
GROUP BY t.id;

SELECT c.course_name,
       COUNT(e.id) * c.tuition_fee
FROM courses c
LEFT JOIN enrollments e ON c.id = e.course_id
GROUP BY c.id;

SELECT s.full_name, COUNT(e.course_id)
FROM students s
JOIN enrollments e ON s.id = e.student_id
GROUP BY s.id
HAVING COUNT(e.course_id) >= 3;

SELECT c.course_name, AVG(e.score)
FROM courses c
JOIN enrollments e ON c.id = e.course_id
WHERE e.score IS NOT NULL
GROUP BY c.id
HAVING AVG(e.score) < 5;

-- =====================================
-- 7. TRUY VẤN NÂNG CAO
-- =====================================

-- SV trẻ hơn SV001 (id=1)
SELECT *
FROM students
WHERE date_of_birth > (
    SELECT date_of_birth FROM students WHERE id = 1
);

-- Thủ khoa môn Tiếng Anh
SELECT s.id, s.full_name, e.score
FROM enrollments e
JOIN students s ON e.student_id = s.id
JOIN courses c ON e.course_id = c.id
WHERE c.course_name = 'Tiếng Anh Giao Tiếp'
AND e.score = (
    SELECT MAX(e2.score)
    FROM enrollments e2
    JOIN courses c2 ON e2.course_id = c2.id
    WHERE c2.course_name = 'Tiếng Anh Giao Tiếp'
);

-- SV chưa đăng ký
SELECT *
FROM students s
WHERE NOT EXISTS (
    SELECT 1 FROM enrollments e WHERE e.student_id = s.id
);

-- =====================================
-- 8. DELETE AN TOÀN
-- =====================================

-- Xóa enrollments trước
DELETE FROM enrollments
WHERE course_id = (
    SELECT id FROM courses WHERE course_name = 'Triết học'
);

-- Sau đó xóa course
DELETE FROM courses
WHERE course_name = 'Triết học';

-- =====================================
-- 9. BONUS
-- =====================================

SELECT *
FROM enrollments
WHERE score IS NULL;

SELECT t.full_name, COUNT(c.id)
FROM teachers t
JOIN courses c ON t.id = c.teacher_id
GROUP BY t.id
HAVING COUNT(c.id) > 2;