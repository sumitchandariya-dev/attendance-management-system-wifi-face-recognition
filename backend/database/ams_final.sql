
-- =========================================================
-- ATTENDANCE MANAGEMENT SYSTEM
-- CLEAN DATABASE FOR GITHUB / DEMO
-- Flutter + Python FastAPI + MySQL
-- =========================================================
--
-- 16 TABLES
-- Original application structure and relationships retained.
--
-- No real student records.
-- No real contact details.
-- No real face embeddings.
-- No real verification history.
--
-- DEMO LOGIN PASSWORD FOR ALL ACCOUNTS: Demo@12345
-- Change demo passwords before real deployment.
--
-- IMPORT INTO A NEW / EMPTY DATABASE.
-- =========================================================

CREATE DATABASE IF NOT EXISTS attendance_management_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE attendance_management_db;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =========================================================
-- 1. USER ROLES
-- =========================================================

CREATE TABLE user_roles (
    role_id INT NOT NULL,
    role_name VARCHAR(30) NOT NULL,
    PRIMARY KEY (role_id),
    UNIQUE KEY uq_role_name (role_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 2. USERS
-- =========================================================

CREATE TABLE users (
    user_id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(60) NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(150) NOT NULL,
    userroleid INT NOT NULL,

    PRIMARY KEY (user_id),
    UNIQUE KEY uq_username (username),
    UNIQUE KEY uq_email (email),
    KEY idx_user_role (userroleid),

    CONSTRAINT users_ibfk_1
        FOREIGN KEY (userroleid)
        REFERENCES user_roles(role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 3. DEPARTMENTS
-- =========================================================

CREATE TABLE departments (
    department_id INT NOT NULL AUTO_INCREMENT,
    department_name VARCHAR(100) NOT NULL,
    department_code VARCHAR(10) NOT NULL,

    PRIMARY KEY (department_id),
    UNIQUE KEY uq_department_name (department_name),
    UNIQUE KEY uq_department_code (department_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 4. COURSES
-- =========================================================

CREATE TABLE courses (
    course_id INT NOT NULL AUTO_INCREMENT,
    course_name VARCHAR(50) NOT NULL,
    course_code VARCHAR(10) NOT NULL,
    department_id INT NOT NULL,
    duration_years TINYINT UNSIGNED NOT NULL,

    PRIMARY KEY (course_id),
    UNIQUE KEY uq_course_name (course_name),
    UNIQUE KEY uq_course_code (course_code),
    KEY idx_course_department (department_id),

    CONSTRAINT courses_ibfk_1
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 5. CLASSROOMS
-- =========================================================

CREATE TABLE classrooms (
    classroom_id INT NOT NULL AUTO_INCREMENT,
    room_name VARCHAR(30) NOT NULL,
    building_name VARCHAR(80) NOT NULL,
    authorized_wifi_ssid VARCHAR(100) NOT NULL,
    notes VARCHAR(255) DEFAULT NULL,

    PRIMARY KEY (classroom_id),
    UNIQUE KEY uq_room_name (room_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 6. TEACHERS
-- =========================================================

CREATE TABLE teachers (
    teacher_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    employee_id VARCHAR(30) NOT NULL,
    fname VARCHAR(60) NOT NULL,
    lname VARCHAR(60) NOT NULL,
    address VARCHAR(255) DEFAULT NULL,
    city VARCHAR(80) DEFAULT NULL,
    contact_number VARCHAR(20) DEFAULT NULL,
    department_id INT NOT NULL,

    PRIMARY KEY (teacher_id),
    UNIQUE KEY uq_teacher_user (user_id),
    UNIQUE KEY uq_employee_id (employee_id),
    KEY idx_teacher_department (department_id),

    CONSTRAINT teachers_ibfk_1
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    CONSTRAINT teachers_ibfk_2
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 7. STUDENTS
-- =========================================================

CREATE TABLE students (
    student_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    enrollment_no VARCHAR(30) NOT NULL,
    fname VARCHAR(60) NOT NULL,
    lname VARCHAR(60) NOT NULL,
    address VARCHAR(255) DEFAULT NULL,
    city VARCHAR(80) DEFAULT NULL,
    contact_number VARCHAR(20) DEFAULT NULL,
    department_id INT NOT NULL,
    course_id INT NOT NULL,
    semester TINYINT UNSIGNED NOT NULL,
    division VARCHAR(10) DEFAULT NULL,
    face_registered TINYINT(1) NOT NULL DEFAULT 0,
    face_encoding LONGTEXT DEFAULT NULL,

    PRIMARY KEY (student_id),
    UNIQUE KEY uq_student_user (user_id),
    UNIQUE KEY uq_enrollment_no (enrollment_no),
    KEY idx_student_department (department_id),
    KEY idx_student_course (course_id),

    CONSTRAINT students_ibfk_1
        FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    CONSTRAINT students_ibfk_2
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id),

    CONSTRAINT students_ibfk_3
        FOREIGN KEY (course_id)
        REFERENCES courses(course_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 8. SUBJECTS
-- =========================================================

CREATE TABLE subjects (
    subject_id INT NOT NULL AUTO_INCREMENT,
    subject_name VARCHAR(120) NOT NULL,
    subject_code VARCHAR(20) NOT NULL,
    department_id INT NOT NULL,
    course_id INT NOT NULL,
    semester TINYINT UNSIGNED NOT NULL,
    teacher_id INT NOT NULL,

    PRIMARY KEY (subject_id),
    UNIQUE KEY uq_subject_code (subject_code),
    KEY idx_subject_department (department_id),
    KEY idx_subject_course (course_id),
    KEY idx_subject_teacher (teacher_id),

    CONSTRAINT subjects_ibfk_1
        FOREIGN KEY (department_id)
        REFERENCES departments(department_id),

    CONSTRAINT subjects_ibfk_2
        FOREIGN KEY (course_id)
        REFERENCES courses(course_id),

    CONSTRAINT subjects_ibfk_3
        FOREIGN KEY (teacher_id)
        REFERENCES teachers(teacher_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 9. LECTURE SESSIONS
-- =========================================================

CREATE TABLE lecture_sessions (
    session_id VARCHAR(20) NOT NULL,
    teacher_id INT NOT NULL,
    subject_id INT NOT NULL,
    classroom_id INT NOT NULL,
    session_date DATE NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    duration_minutes SMALLINT NOT NULL DEFAULT 10,
    session_type ENUM('REGULAR','MANUAL')
        NOT NULL DEFAULT 'REGULAR',
    status ENUM('SCHEDULED','ACTIVE','CLOSED','EXPIRED')
        NOT NULL DEFAULT 'SCHEDULED',
    closed_at DATETIME DEFAULT NULL,

    PRIMARY KEY (session_id),
    UNIQUE KEY uq_session_context
        (session_id, teacher_id, classroom_id),

    KEY idx_session_teacher (teacher_id),
    KEY idx_session_subject (subject_id),
    KEY idx_session_classroom (classroom_id),

    CONSTRAINT lecture_sessions_ibfk_1
        FOREIGN KEY (teacher_id)
        REFERENCES teachers(teacher_id),

    CONSTRAINT lecture_sessions_ibfk_2
        FOREIGN KEY (subject_id)
        REFERENCES subjects(subject_id),

    CONSTRAINT lecture_sessions_ibfk_3
        FOREIGN KEY (classroom_id)
        REFERENCES classrooms(classroom_id),

    CONSTRAINT chk_session_time
        CHECK (end_time >= start_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 10. ADMINS
-- =========================================================

CREATE TABLE admins (
    admin_id INT NOT NULL AUTO_INCREMENT,
    user_id INT NOT NULL,
    fname VARCHAR(60) NOT NULL,
    lname VARCHAR(60) NOT NULL,
    address VARCHAR(255) DEFAULT NULL,
    city VARCHAR(80) DEFAULT NULL,
    contact_number VARCHAR(20) DEFAULT NULL,

    PRIMARY KEY (admin_id),
    UNIQUE KEY uq_admin_user (user_id),

    CONSTRAINT admins_ibfk_1
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 11. WIFI SETTINGS
-- =========================================================

CREATE TABLE wifi_settings (
    settings_id TINYINT NOT NULL,
    authorized_wifi_ssid VARCHAR(100) NOT NULL,
    gateway_ip VARCHAR(45) NOT NULL,
    subnet_mask VARCHAR(45) NOT NULL,
    configured_by INT DEFAULT NULL,
    configured_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (settings_id),
    KEY idx_wifi_configured_by (configured_by),

    CONSTRAINT wifi_settings_ibfk_1
        FOREIGN KEY (configured_by)
        REFERENCES users(user_id),

    CONSTRAINT chk_wifi_settings_single_row
        CHECK (settings_id = 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 12. FACE VERIFICATIONS
-- =========================================================

CREATE TABLE face_verifications (
    face_verification_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    session_id VARCHAR(20) NOT NULL,
    verified_at DATETIME NOT NULL,
    result ENUM('SUCCESS','FAILED') NOT NULL,
    result_note VARCHAR(150) DEFAULT NULL,

    PRIMARY KEY (face_verification_id),
    KEY idx_face_student (student_id),
    KEY idx_face_session (session_id),

    CONSTRAINT face_verifications_ibfk_1
        FOREIGN KEY (student_id)
        REFERENCES students(student_id),

    CONSTRAINT face_verifications_ibfk_2
        FOREIGN KEY (session_id)
        REFERENCES lecture_sessions(session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 13. WIFI VERIFICATIONS
-- =========================================================

CREATE TABLE wifi_verifications (
    wifi_verification_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    session_id VARCHAR(20) NOT NULL,
    network_ssid VARCHAR(100) NOT NULL,
    device_ip VARCHAR(45) DEFAULT NULL,
    gateway_ip VARCHAR(45) DEFAULT NULL,
    subnet_mask VARCHAR(45) DEFAULT NULL,
    verified_at DATETIME NOT NULL,
    result ENUM('SUCCESS','FAILED') NOT NULL,
    result_note VARCHAR(150) DEFAULT NULL,

    PRIMARY KEY (wifi_verification_id),
    KEY idx_wifi_student (student_id),
    KEY idx_wifi_session (session_id),

    CONSTRAINT wifi_verifications_ibfk_1
        FOREIGN KEY (student_id)
        REFERENCES students(student_id),

    CONSTRAINT wifi_verifications_ibfk_2
        FOREIGN KEY (session_id)
        REFERENCES lecture_sessions(session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 14. ATTENDANCE
-- =========================================================

CREATE TABLE attendance (
    attendance_id INT NOT NULL AUTO_INCREMENT,
    session_id VARCHAR(20) NOT NULL,
    teacher_id INT NOT NULL,
    classroom_id INT NOT NULL,
    student_id INT NOT NULL,
    marked_at DATETIME NOT NULL,
    status ENUM(
        'PRESENT',
        'ABSENT',
        'MANUALLY_PRESENT',
        'MANUALLY_ABSENT'
    ) NOT NULL,
    wifi_verified TINYINT(1) NOT NULL DEFAULT 0,
    face_verified TINYINT(1) NOT NULL DEFAULT 0,
    remarks VARCHAR(255) DEFAULT NULL,

    PRIMARY KEY (attendance_id),
    UNIQUE KEY uq_attendance_student_session
        (session_id, student_id),

    KEY idx_attendance_session
        (session_id, teacher_id, classroom_id),

    KEY idx_attendance_student (student_id),

    CONSTRAINT attendance_ibfk_1
        FOREIGN KEY (session_id, teacher_id, classroom_id)
        REFERENCES lecture_sessions
        (session_id, teacher_id, classroom_id),

    CONSTRAINT attendance_ibfk_2
        FOREIGN KEY (student_id)
        REFERENCES students(student_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 15. ATTENDANCE REPORTS
-- =========================================================

CREATE TABLE attendance_reports (
    report_id INT NOT NULL AUTO_INCREMENT,
    report_title VARCHAR(150) NOT NULL,
    generated_by INT NOT NULL,
    session_id VARCHAR(20) NOT NULL,
    teacher_id INT NOT NULL,
    classroom_id INT NOT NULL,
    subject_id INT NOT NULL,
    from_date DATE NOT NULL,
    to_date DATE NOT NULL,
    total_students INT UNSIGNED NOT NULL DEFAULT 0,
    present_count INT UNSIGNED NOT NULL DEFAULT 0,
    absent_count INT UNSIGNED NOT NULL DEFAULT 0,
    attendance_percentage DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    generated_at DATETIME NOT NULL,

    PRIMARY KEY (report_id),
    KEY idx_report_generated_by (generated_by),
    KEY idx_report_session
        (session_id, teacher_id, classroom_id),
    KEY idx_report_subject (subject_id),

    CONSTRAINT attendance_reports_ibfk_1
        FOREIGN KEY (generated_by)
        REFERENCES users(user_id),

    CONSTRAINT attendance_reports_ibfk_2
        FOREIGN KEY (session_id, teacher_id, classroom_id)
        REFERENCES lecture_sessions
        (session_id, teacher_id, classroom_id),

    CONSTRAINT attendance_reports_ibfk_3
        FOREIGN KEY (subject_id)
        REFERENCES subjects(subject_id),

    CONSTRAINT chk_report_dates
        CHECK (to_date >= from_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- 16. ATTENDANCE AUDIT LOGS
-- =========================================================

CREATE TABLE attendance_audit_logs (
    audit_id INT NOT NULL AUTO_INCREMENT,
    attendance_id INT NOT NULL,
    teacher_id INT NOT NULL,
    old_status VARCHAR(30) DEFAULT NULL,
    new_status VARCHAR(30) NOT NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (audit_id),
    KEY idx_audit_attendance (attendance_id),
    KEY idx_audit_teacher (teacher_id),

    CONSTRAINT fk_audit_attendance
        FOREIGN KEY (attendance_id)
        REFERENCES attendance(attendance_id),

    CONSTRAINT fk_audit_teacher
        FOREIGN KEY (teacher_id)
        REFERENCES teachers(teacher_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =========================================================
-- FICTIONAL DEMO DATA
-- =========================================================

-- All demo accounts use the password:
-- Demo@12345
--
-- These are Argon2id password hashes.
-- Generate new passwords for real deployment.

INSERT INTO user_roles (role_id, role_name) VALUES
(1, 'ADMIN'),
(2, 'TEACHER'),
(3, 'STUDENT');

INSERT INTO users
(user_id, username, password, email, userroleid)
VALUES
(1, 'demo.admin',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.admin@example.test', 1),

(2, 'demo.teacher1',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.teacher1@example.test', 2),

(3, 'demo.teacher2',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.teacher2@example.test', 2),

(4, 'demo.student1',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.student1@example.test', 3),

(5, 'demo.student2',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.student2@example.test', 3),

(6, 'demo.student3',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.student3@example.test', 3),

(7, 'demo.student4',
'$argon2id$v=19$m=65536,t=3,p=4$/dzcctHzQl3CcnKsZn3HBg$70/c75BXR1BJpQmVFQWX4Kj9xtR4b5CUeByjlqjCoNA',
'demo.student4@example.test', 3);

INSERT INTO departments
(department_id, department_name, department_code)
VALUES
(1, 'Computing and Science Technology', 'CST');

INSERT INTO courses
(course_id, course_name, course_code, department_id, duration_years)
VALUES
(1, 'Master of Computer Applications', 'MCA', 1, 2);

INSERT INTO classrooms
(classroom_id, room_name, building_name, authorized_wifi_ssid, notes)
VALUES
(1, 'Room 101', 'Academic Block', 'DEMO_CAMPUS_WIFI',
 'Fictional demo Wi-Fi network.'),

(2, 'Computer Lab 2', 'Computer Lab Block', 'DEMO_CAMPUS_WIFI',
 'Fictional demo Wi-Fi network.');

INSERT INTO teachers
(teacher_id, user_id, employee_id, fname, lname, department_id)
VALUES
(1, 2, 'DEMO-TCH-001', 'Alex', 'Morgan', 1),
(2, 3, 'DEMO-TCH-002', 'Taylor', 'Reed', 1);

-- No real face data is stored.
-- All face_registered values are 0.
-- All face_encoding values are NULL.

INSERT INTO students
(student_id, user_id, enrollment_no, fname, lname,
 department_id, course_id, semester, division,
 face_registered, face_encoding)
VALUES
(1, 4, 'DEMO-MCA-001', 'Jordan', 'Lee',
 1, 1, 3, 'A', 0, NULL),

(2, 5, 'DEMO-MCA-002', 'Casey', 'Brooks',
 1, 1, 3, 'A', 0, NULL),

(3, 6, 'DEMO-MCA-003', 'Riley', 'Parker',
 1, 1, 3, 'A', 0, NULL),

(4, 7, 'DEMO-MCA-004', 'Morgan', 'Blake',
 1, 1, 3, 'A', 0, NULL);

INSERT INTO subjects
(subject_id, subject_name, subject_code,
 department_id, course_id, semester, teacher_id)
VALUES
(1, 'Networking', 'MCA301', 1, 1, 3, 1),
(2, 'Java Programming', 'MCA302', 1, 1, 3, 1),
(3, 'Angular', 'MCA303', 1, 1, 3, 2),
(4, 'Android Development', 'MCA304', 1, 1, 3, 2),
(5, 'Cyber Security', 'MCA305', 1, 1, 3, 2);

INSERT INTO admins
(admin_id, user_id, fname, lname)
VALUES
(1, 1, 'Demo', 'Administrator');

INSERT INTO wifi_settings
(settings_id, authorized_wifi_ssid, gateway_ip,
 subnet_mask, configured_by)
VALUES
(1, 'DEMO_CAMPUS_WIFI', '192.0.2.1',
 '255.255.255.0', 1);

-- One closed, fictional lecture session.
INSERT INTO lecture_sessions
(session_id, teacher_id, subject_id, classroom_id,
 session_date, start_time, end_time, duration_minutes,
 session_type, status, closed_at)
VALUES
('DEMO20261220001', 1, 1, 1,
 '2026-12-20',
 '2026-12-20 09:00:00',
 '2026-12-20 09:10:00',
 10, 'REGULAR', 'CLOSED',
 '2026-12-20 09:10:00');

-- No face-verification records are seeded.
-- Face registration and verification must happen through the application.

-- No Wi-Fi verification records are seeded.
-- Wi-Fi verification must happen through the backend.

-- Manual attendance examples only.
-- Both verification flags remain 0.

INSERT INTO attendance
(attendance_id, session_id, teacher_id, classroom_id,
 student_id, marked_at, status,
 wifi_verified, face_verified, remarks)
VALUES
(1, 'DEMO20261220001', 1, 1, 1,
 '2026-12-20 09:01:00',
 'MANUALLY_PRESENT', 0, 0,
 'Fictional demo manual attendance'),

(2, 'DEMO20261220001', 1, 1, 2,
 '2026-12-20 09:02:00',
 'MANUALLY_PRESENT', 0, 0,
 'Fictional demo manual attendance'),

(3, 'DEMO20261220001', 1, 1, 3,
 '2026-12-20 09:03:00',
 'MANUALLY_ABSENT', 0, 0,
 'Fictional demo manual attendance'),

(4, 'DEMO20261220001', 1, 1, 4,
 '2026-12-20 09:10:00',
 'ABSENT', 0, 0,
 'Fictional demo absence');

INSERT INTO attendance_reports
(report_id, report_title, generated_by, session_id,
 teacher_id, classroom_id, subject_id,
 from_date, to_date, total_students, present_count,
 absent_count, attendance_percentage, generated_at)
VALUES
(1, 'Networking - Demo Attendance Report',
 1, 'DEMO20261220001', 1, 1, 1,
 '2026-12-20', '2026-12-20',
 4, 2, 2, 50.00,
 '2026-12-20 09:15:00');

INSERT INTO attendance_audit_logs
(audit_id, attendance_id, teacher_id,
 old_status, new_status, changed_at)
VALUES
(1, 1, 1, 'ABSENT', 'MANUALLY_PRESENT',
 '2026-12-20 09:05:00');

SET FOREIGN_KEY_CHECKS = 1;

-- =========================================================
-- END OF DATABASE
-- =========================================================
