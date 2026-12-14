-- triggers_estudio

DELIMTER //
CREATE OR REPLACE TRIGGER t_biu_students_rn08
BEFORE INSERT OR UPDATE ON students 
FOR EACH ROW 
BEGIN 
	 DECLARE v_age TINYINT;
	 IF NEW.access_method = 'Selectividad' THEN
	 	SELECT p.age INTO v_age FROM people p WHERE p.person_id = NEW.student_id;
	 	IF v_age < 16 THEN
	 		 SIGNAL SQLSTATE '45000'
	 		 	SET MESSAGE_TEXT = 'RN08: No se puede acceder por Selectividad con menos de 16 años';
	 	END IF;
	END IF;
END//
DELIMITER ;
-- 
-- 
-- 
-- 
DELIMITER //
CREATE OR REPLACE TRIGGER t_biu_grades_rn02
BEFORE INSERT OR UPDATE ON grades
FOR EACH ROW
BEGIN
	 DECLARE v_count INT;
	 SELECT COUNT(*) INTO v_count
	 FROM students_groups sg
	 WHERE sg.student_id = NEW.student_id AND sg.group_id=NEW.group_id;
	 
	 IF v_count = 0 THEN 
		SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN02: El alumno no pertenece al grupo indicado';
    END IF;
END//
DELIMITER ;
-- 
-- 
-- 
-- RN17: un alumno no puede tener más de una nota para la misma asignatura,
-- convocatoria y año académico (aunque sean de grupos distintos)
CREATE OR REPLACE TRIGGER t_biu_grades_rn17
BEFORE INSERT OR UPDATE ON grades
FOR EACH ROW
BEGIN
    DECLARE v_subject_id INT;
    DECLARE v_academic_year YEAR;
    DECLARE v_exists INT;

    -- Asignatura y año académico del grupo de la nota
    SELECT subject_id, academic_year INTO v_subject_id, v_academic_year
    FROM groups
    WHERE group_id = NEW.group_id;

    -- Otras notas del alumno en esa asignatura, convocatoria y año, en cualquier grupo
    SELECT COUNT(*) INTO v_exists
    FROM grades g
    JOIN groups gr ON gr.group_id = g.group_id
    WHERE g.student_id = NEW.student_id
      AND g.exam_call = NEW.exam_call
      AND gr.subject_id = v_subject_id
      AND gr.academic_year = v_academic_year
      -- excluye la propia fila al actualizar (en INSERT, NEW.grade_id vale 0)
      AND g.grade_id <> NEW.grade_id;

    IF v_exists > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN17: Ya existe una nota para la misma asignatura, convocatoria y año académico';
    END IF;
END//
-- 
-- 
-- 
--
-- RN05: una nota no puede modificarse en más de 4 puntos (solo en UPDATE:
-- al insertar no hay valor anterior)
CREATE OR REPLACE TRIGGER t_bu_grades_rn05
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    -- ABS: cuenta igual una subida que una bajada
    IF ABS(NEW.grade_value - OLD.grade_value) > 4 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN05: No se puede modificar la nota en más de 4 puntos';
    END IF;
END//