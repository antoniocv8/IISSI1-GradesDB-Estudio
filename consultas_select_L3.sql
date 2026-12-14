-- Consultas laboratorio 3

SELECT * FROM subjects;
-- 
-- 
SELECT *
FROM subjects s
WHERE s.acronym = 'IISSI-1';
-- 
-- 
SELECT s.subject_name, s.acronym
FROM subjects s;
-- 
-- 
SELECT *
FROM subjects s
WHERE s.subject_type = 'Formación Básica';
-- 
-- 
SELECT p.first_name, p.last_name, p.dni, st.access_method
FROM students st
JOIN people p ON p.person_id = st.student_id
WHERE st.access_method = 'Selectividad';
-- 
-- 
SELECT p.first_name, p.last_name, pr.category
FROM professors pr
JOIN people p ON p.person_id = pr.professor_id
WHERE pr.category = 'Catedrático';
-- 
-- 
CREATE OR REPLACE VIEW v_professors AS
SELECT
	pr.professor_id,
	pr.category,
	p.person_id,
	p.dni,
	p.first_name,
	p.last_name,
	p.age,
	p.email
FROM professors pr 
JOIN people p ON p.person_id = pr.professor_id;
-- 
--
SELECT * FROM v_professors;
-- 
-- 
-- Vista: Estudiantes con información completa
CREATE OR REPLACE VIEW v_students AS
SELECT 
    st.student_id,
    st.access_method,
    p.person_id,
    p.dni,
    p.first_name,
    p.last_name,
    p.age,
    p.email
FROM students st
JOIN people p ON st.student_id = p.person_id;
-- 
-- 
-- 
SELECT AVG(g.grade_value) AS average_grade
FROM grades g
WHERE g.group_id = 1;
-- 
-- 
SELECT SUM(s.credits) AS total_credits
FROM subjects s
WHERE s.degree_id = 3;
-- 
-- 
SELECT COUNT(*) AS total
FROM students;
-- 
-- 
SELECT activity, COUNT(*) AS total_groups
FROM groups g
GROUP BY g.activity;
-- 
-- 
SELECT p.first_name, p.last_name, MAX(g.grade_value) AS max_grade
FROM grades g
JOIN people p ON p.person_id = g.student_id;
-- 
-- 
SELECT p.first_name, p.last_name, g.grade_value AS min_grade
FROM grades g
JOIN people p ON p.person_id = g.student_id
ORDER BY g.grade_value ASC
LIMIT 1;
-- 
-- 
SELECT g.grade_id, g.grade_value, g.exam_call
FROM grades g
WHERE g.grade_value < 5 OR g.grade_value > 9
ORDER BY g.grade_value DESC;
-- 
-- 
-- Consulta 14: Notas entre 5 y 7 (inclusive)
SELECT g.grade_id, g.grade_value, g.exam_call
FROM grades g
WHERE g.grade_value BETWEEN 5 AND 7
ORDER BY g.grade_value DESC;
-- 
-- 
 -- Consulta 15: Asignaturas de 6 o 12 créditos
SELECT s.subject_name, s.credits
FROM subjects s
WHERE s.credits IN (6, 12);
-- WHERE s.credits = 6 OR s.credits =12;
-- 
-- 
-- Consulta 16: Personas con edad entre 20 y 30 años
SELECT p.first_name, p.last_name, p.age
FROM people p
WHERE p.age BETWEEN 20 AND 30;
-- 
-- 
SELECT MAX(g.grade_value) AS max_grade
FROM grades g
WHERE g.student_id = 6;
-- 
-- 
SELECT DISTINCT ge.student_id
FROM students_groups ge
WHERE ge.student_group_id IN (
	 SELECT g.group_id
	 FROM groups g
	 WHERE g.academic_year = 2024
);
--
--
SELECT s.subject_name, s.credits
FROM subjects s
WHERE s.credits > (SELECT AVG(credits) FROM subjects);
-- 
-- 
-- Consulta 23: Personas con DNI terminado en 'A'
SELECT p.first_name, p.last_name, p.dni
FROM people p
WHERE p.dni LIKE '%A';
-- 
-- 
-- Consulta 24: Asignaturas cuyo nombre empieza por 'Fundamentos'
SELECT s.subject_name
FROM subjects s
WHERE s.subject_name LIKE 'Fundamentos%';
-- 
-- 
-- Consulta 26: Grupos del año 2024
SELECT g.group_name, g.activity, g.academic_year
FROM groups g
WHERE g.academic_year = 2024;
-- 
-- 
-- Consulta 27: Grupos entre 2020 y 2023
SELECT g.group_name, g.activity, g.academic_year
FROM groups g
WHERE g.academic_year BETWEEN 2020 AND 2023
ORDER BY g.academic_year;
-- 
-- 
-- Vista 2: Notas de todos los estudiantes con información completa
CREATE OR REPLACE VIEW v_student_grades AS
SELECT 
    p.person_id,
    p.first_name,
    p.last_name,
    p.dni,
    g.grade_value,
    g.exam_call,
    g.with_honors,
    gr.group_name,
    gr.activity,
    gr.academic_year,
    s.subject_name,
    s.acronym,
    s.credits
FROM people p
JOIN students st ON p.person_id = st.student_id
JOIN grades g ON st.student_id = g.student_id
JOIN groups gr ON g.group_id = gr.group_id
JOIN subjects s ON gr.subject_id = s.subject_id;
-- 
SELECT * FROM v_student_grades;
-- 
-- 
-- Vista 3: Información de profesores con sus cargas docentes
CREATE OR REPLACE VIEW v_professor_loads AS
SELECT
    p.person_id,
    p.first_name,
    p.last_name,
    pr.category,
    tl.credits AS teaching_credits,
    gr.group_name,
    gr.activity,
    gr.academic_year,
    s.subject_name,
    s.acronym
FROM people p
JOIN professors pr ON p.person_id = pr.professor_id
JOIN teaching_loads tl ON pr.professor_id = tl.professor_id
JOIN groups gr ON tl.group_id = gr.group_id
JOIN subjects s ON gr.subject_id = s.subject_id;
-- 
SELECT * FROM v_professor_loads;
-- 
-- 
-- Vista 4: Estudiantes por grado
CREATE OR REPLACE VIEW v_degree_students AS
SELECT DISTINCT
    d.degree_id,
    d.degree_name,
    p.person_id,
    p.first_name,
    p.last_name,
    st.access_method,
    gr.academic_year
FROM degrees d
JOIN subjects s ON d.degree_id = s.degree_id
JOIN groups gr ON s.subject_id = gr.subject_id
JOIN students_groups ge ON gr.group_id = ge.group_id
JOIN students st ON ge.student_id = st.student_id
JOIN people p ON st.student_id = p.person_id;
-- 
-- 
-- Consulta 29: Nota media de cada estudiante
SELECT v.first_name, v.last_name, AVG(v.grade_value) AS average_grade
FROM v_student_grades v
GROUP BY v.person_id, v.first_name, v.last_name;
-- 
-- 
-- Consulta 32: Las 5 mejores notas
SELECT g.grade_id, g.student_id, g.grade_value, g.exam_call
FROM grades g
ORDER BY g.grade_value DESC
LIMIT 5;
-- 
-- 
-- Consulta 36: Grupos ordenados por año académico descendente
SELECT g.group_name, g.activity, g.academic_year
FROM groups g
ORDER BY g.academic_year DESC, g.group_name ASC;
-- 
-- 
-- Consulta 44: Número de estudiantes por método de acceso
SELECT 
    st.access_method,
    COUNT(*) AS total_students
FROM students st
GROUP BY st.access_method;
--  
-- 
SELECT d.degree_name, COUNT(*) AS total_subjects
FROM degrees d
JOIN subjects s ON d.degree_id = s.degree_id
GROUP BY d.degree_id, d.degree_name;
-- 
-- 
SELECT s.subject_name, s.acronym, COUNT(*) AS total_groups
FROM subjects s
JOIN groups gr ON s.subject_id = gr.group_id
GROUP BY s.subject_id, s.subject_name, s.acronym;
-- 
-- 
-- Consulta 48: Nota media por asignatura en cada convocatoria
SELECT 
    s.subject_name,
    g.exam_call,
    AVG(g.grade_value) AS average_grade,
    COUNT(*) AS total_grades
FROM grades g
JOIN groups gr ON g.group_id = gr.group_id
JOIN subjects s ON gr.subject_id = s.subject_id
GROUP BY s.subject_id, s.subject_name, g.exam_call
ORDER BY s.subject_name, g.exam_call;
-- 
-- 
-- Consulta 49: Número de estudiantes por año académico
SELECT 
    gr.academic_year,
    COUNT(DISTINCT ge.student_id) AS total_students
FROM groups gr
JOIN students_groups ge ON gr.group_id = ge.group_id
GROUP BY gr.academic_year
ORDER BY gr.academic_year DESC;
-- 
--
SELECT s.subject_name, COUNT(*) AS total_groups
FROM subjects s
JOIN groups g ON s.subject_id = g.subject_id
GROUP BY s.subject_id, subject_name
HAVING COUNT(*) > 2;
-- 
-- 
SELECT s.subject_name, COUNT(DISTINCT ge.student_id) AS total_students
FROM subjects s
JOIN groups gr ON gr.subject_id = s.subject_id
JOIN students_groups ge ON ge.group_id = gr.group_id
WHERE gr.academic_year = 2024
GROUP BY s.subject_id, s.subject_name ASC 
LIMIT 3;
-- 
-- 
-- Consulta 60: Asignaturas que pertenecen a grados con más de 15 asignaturas
SELECT DISTINCT s.subject_name, d.degree_name
FROM subjects s
JOIN degrees d ON s.degree_id = d.degree_id
WHERE d.degree_id IN (
    SELECT degree_id
    FROM subjects
    GROUP BY degree_id
    HAVING COUNT(*) > 15
);