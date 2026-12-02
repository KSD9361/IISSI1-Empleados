USE employees_db;



DELIMITER //
CREATE OR REPLACE PROCEDURE p_end_contract(
	p_employee_id INT,
	p_end_date DATE
	)
BEGIN 
		DECLARE v_boss_id INT;
      DECLARE v_old_end DATE;

    
    	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    	BEGIN
        ROLLBACK;
        RESIGNAL;
      END;

    START TRANSACTION;

    IF NOT EXISTS (SELECT * FROM employees WHERE employee_id = p_employee_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado no existe';
    END IF;

    SELECT boss_id, end_date INTO v_boss_id, v_old_end
    FROM employees WHERE employee_id = p_employee_id;

    IF v_old_end IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado ya ha terminado su contrato';
    END IF;

    
    UPDATE employees SET boss_id = v_boss_id
    WHERE boss_id = p_employee_id AND end_date IS NULL;

    UPDATE employees SET end_date = p_end_date
    WHERE employee_id = p_employee_id;

    COMMIT;
END //
DELIMITER ; 

CALL p_populate();

CALL p_end_contract(1, '2026-12-31');
SELECT f_num_subordinates(1);

DELIMITER //
CREATE OR REPLACE PROCEDURE p_raise_department_salaries(
		p_department_id INT,
		p_percentage DOUBLE)
BEGIN 
	
	
	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    	BEGIN
        ROLLBACK;
        RESIGNAL;
      END;
      
   START TRANSACTION;
-- Department_id = 1, counting rows associated to that column return 
   IF (SELECT COUNT(*) FROM employees WHERE department_id = p_department_id AND end_date IS NULL ) < 1 THEN 
   		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Departments without employees';
    END IF;
    
    
   if NOT (p_percentage > 0 AND  p_percentage <= 10 ) then 
   		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'percentage not right';
   END IF;
    
   
   UPDATE employees SET salary = salary * (1 + (p_percentage/100)) 
   WHERE department_id = p_department_id AND end_date IS NULL;
   
   
   COMMIT;
END //
DELIMITER ; 

CALL p_populate();
CALL p_raise_department_salaries(1,5);






	
