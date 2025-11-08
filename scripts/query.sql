--Список студентов с указанием номера группы и названия специальности
SELECT st.name, st.patronymic, st.surname, st.group_number, dep.department_name, sp.specialization
FROM Students st
INNER JOIN Groups gr
ON st.group_number = gr.group_number
INNER JOIN Departments dep
ON st.department_id = dep.department_id
INNER JOIN Specializations sp
ON gr.specialization_id = sp.specialization_id;

--Cредний балл каждого студента.
SELECT st.name, st.patronymic, st.surname, AVG(gr.grade)
FROM Students st
INNER JOIN Grades gr
on st.student_version_id = gr.student_id
where gr.is_active and gr.grade IS NOT NULL
GROUP BY st.student_id, st.name, st.patronymic, st.surname;

--Cредний балл по каждому предмету.
SELECT sub.name, AVG(gr.grade) AS avg_grade
FROM Grades gr
INNER JOIN Teacher_subject ts
ON ts.teacher_subject_id = gr.teacher_subject_id
INNER JOIN Subjects sub
ON ts.subject_id = sub.subject_id
where gr.is_active and gr.grade IS NOT NULL
GROUP BY sub.subject_id;

--Список студентов, которым нужно пересдать экзамен или зачет
SELECT st.name, st.patronymic, st.surname, st.group_number, sub.name AS subject_name, gr.semester_number, gr.grade_type
FROM Students st
INNER JOIN Grades gr
on st.student_version_id = gr.student_id
INNER JOIN Teacher_subject ts ON gr.teacher_subject_id = ts.teacher_subject_id
INNER JOIN Subjects sub ON ts.subject_id = sub.subject_id
where gr.is_active and (gr.grade = 2 OR gr.is_passed = false);

--История сдач каждого предмета и номер сдачи
SELECT st.name,st.patronymic, st.surname, sub.name AS subject_name,gr.grade_type, gr.grade, gr.is_passed,
       ROW_NUMBER() OVER(PARTITION BY sub.name, st.student_id ORDER BY gr.date) AS attempt_number
FROM Grades gr
INNER JOIN Students st
ON gr.student_id = st.student_version_id
INNER JOIN Teacher_subject ts
ON gr.teacher_subject_id = ts.teacher_subject_id
INNER JOIN Subjects sub
ON ts.subject_id = sub.subject_id
ORDER BY sub.name, gr.date;

--Список студентов, у которых сданы все зачеты
SELECT DISTINCT st.name, st.surname, st.patronymic, st.group_number
FROM Students st
WHERE NOT EXISTS (
    SELECT 1
    FROM Grades gr
    INNER JOIN Teacher_subject ts ON gr.teacher_subject_id = ts.teacher_subject_id
    WHERE gr.student_id = st.student_version_id
      AND gr.grade_type = 'зачет'
      AND (gr.is_passed IS NULL OR gr.is_passed = FALSE)
)
ORDER BY st.group_number;

--Средний балл студентов каждой кафедры
SELECT dep.department_name, AVG(gr.grade) AS avg_grade
FROM Grades gr
INNER JOIN Students st ON gr.student_id = st.student_version_id
INNER JOIN Departments dep ON st.department_id = dep.department_id
WHERE gr.grade IS NOT NULL AND gr.is_active = TRUE
GROUP BY dep.department_name
ORDER BY avg_grade DESC;

--5 преподавателей с самым высоким средним баллом
SELECT t.name, t.patronymic, t.surname, ROUND(AVG(g.grade), 2) AS avg_grade
FROM Grades g
INNER JOIN Teacher_subject ts ON g.teacher_subject_id = ts.teacher_subject_id
INNER JOIN Teachers t ON ts.teacher_id = t.teacher_version_id
WHERE g.grade IS NOT NULL AND g.is_active = TRUE
GROUP BY t.name, t.patronymic, t.surname
ORDER BY avg_grade DESC
LIMIT 5;

--Средняя оценка студентов в каждом из семестров
SELECT semester_number, ROUND(AVG(grade), 2) AS avg_grade
FROM Grades
WHERE grade IS NOT NULL AND is_active = TRUE
GROUP BY semester_number
ORDER BY semester_number;

--Список преподавателей, которые ведут более одного предмета
SELECT t.name, t.patronymic, t.surname AS teacher_name,
    COUNT(DISTINCT ts.subject_id) AS subjects_count
FROM Teacher_subject ts
INNER JOIN Teachers t ON ts.teacher_id = t.teacher_version_id
WHERE t.is_active = TRUE
GROUP BY t.name, t.patronymic, t.surname
HAVING COUNT(DISTINCT ts.subject_id) > 1
ORDER BY subjects_count DESC;

