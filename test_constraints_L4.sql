-- test_constraints_L4
DELIMITER //
CREATE OR REPLACE PROCEDURE p_delete_student_grades(
	 IN p_student_dni CHAR(9)
	)
BEGIN 
	 DECLARE v_student_id INT;
	 
	 SELECT student_id INTO v_student_id
	 FROM people p
	 JOIN students s ON s.student_id = p.person_id
	 WHERE p.dni = p_student_dni;
	 
	 DELETE FROM grades WHERE student_id = v_student_id;
END //

-- Borrar las notas del estudiante con DNI '10000006F'
CALL p_delete_student_grades('10000006F');

-- Verificar que se borraron
SELECT * FROM grades g
JOIN students s ON s.student_id = g.student_id
JOIN people p ON p.person_id = s.student_id
WHERE p.dni = '10000006F';
-- 
-- 
-- Borra todos los datos de la BD sin borrar las tablas
DELIMITER //
CREATE OR REPLACE PROCEDURE p_delete_all_data()
BEGIN
    -- Primero las tablas que referencian a otras y después las referenciadas,
    -- para que ninguna fila se quede apuntando a una que ya no existe (FK)
    DELETE FROM grades;
    DELETE FROM teaching_loads;
    DELETE FROM students_groups;
    DELETE FROM students_subjects;
    DELETE FROM groups;
    DELETE FROM subjects;
    DELETE FROM students;
    DELETE FROM professors;
    DELETE FROM degrees;
    DELETE FROM people;
END //
-- 
-- Borrar todos los datos (¡cuidado con esta operación!)
CALL p_delete_all_data();

-- Verificar que las tablas están vacías
SELECT COUNT(*) AS total_grades FROM grades;
SELECT COUNT(*) AS total_students FROM students;
SELECT COUNT(*) AS total_people FROM people;
-- 
-- 
-- 

