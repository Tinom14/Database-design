--Таблица кафедр
CREATE TABLE Departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

--Таблица предметов
CREATE TABLE Subjects (
    subject_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

--Таблица специальностей
CREATE TABLE Specializations (
    specialization_id VARCHAR(20) PRIMARY KEY,
    specialization VARCHAR(100) NOT NULL UNIQUE
);

--Таблица групп
CREATE TABLE Groups (
    group_number VARCHAR(30) PRIMARY KEY,
    specialization_id VARCHAR(20) NOT null,
    FOREIGN KEY (specialization_id) REFERENCES Specializations(specialization_id)
);

--Таблица преподавателей
CREATE TABLE Teachers (
    teacher_version_id SERIAL PRIMARY KEY,
    teacher_id INTEGER NOT NULL,
    name VARCHAR(50) NOT NULL,
    patronymic VARCHAR(50),
    surname VARCHAR(50) NOT NULL,
    department_id INTEGER NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    valid_from TIMESTAMP NOT NULL DEFAULT CURRENT_DATE,
    valid_to TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);
-- Таблица связи преподавателей и предметов
CREATE TABLE Teacher_subject (
    teacher_subject_id SERIAL PRIMARY KEY,
    teacher_id INTEGER NOT NULL,
    subject_id INTEGER NOT NULL,
    FOREIGN KEY (teacher_id) REFERENCES Teachers(teacher_version_id),
    FOREIGN KEY (subject_id) REFERENCES Subjects(subject_id)
);

--Таблица студентов
CREATE TABLE Students (
    student_version_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL,
    name VARCHAR(50) NOT NULL,
    patronymic VARCHAR(50),
    surname VARCHAR(50) NOT NULL,
    group_number VARCHAR(30) NOT NULL,
    department_id INTEGER NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    valid_from TIMESTAMP NOT NULL DEFAULT CURRENT_DATE,
    valid_to TIMESTAMP,
    FOREIGN KEY (group_number) REFERENCES Groups(group_number),
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
);

--Таблица оценок
CREATE TABLE Grades (
    grade_version_id SERIAL PRIMARY KEY,
    grade_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    teacher_subject_id INTEGER NOT NULL,
    date DATE NOT NULL,
    grade_type VARCHAR(10) NOT NULL CHECK (grade_type IN ('экзамен', 'зачет')),
    grade INTEGER CHECK (grade BETWEEN 2 AND 5),
    is_passed BOOLEAN,
    semester_number INTEGER NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    valid_from TIMESTAMP NOT NULL DEFAULT CURRENT_DATE,
    valid_to TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES Students(student_version_id),
    FOREIGN KEY (teacher_subject_id) REFERENCES Teacher_subject(teacher_subject_id)
);

