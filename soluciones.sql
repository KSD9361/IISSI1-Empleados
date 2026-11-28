USE employees_db;

DELIMITER // 
-- rows whose boss is employee 1
CREATE OR REPLACE FUNCTION f_num_subordinates(p_employee_id INT) RETURNS INT
READS SQL DATA 
BEGIN 
		RETURN (
			SELECT COUNT(*)
			FROM employees 
			WHERE boss_id = p_employee_id AND end_date IS NULL); 
END //




CREATE OR REPLACE PROCEDURE p_end_contract(
	p_employee_id INT,
	p_end_date DATE
	)
BEGIN 
		DECLARE v_boss_id INT;
      DECLARE v_old_end DATE;

    -- any error (including our SIGNALs) undoes everything and is re-raised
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

    -- active subordinates go to the leaving employee's boss (NULL if there is none)
    UPDATE employees SET boss_id = v_boss_id
    WHERE boss_id = p_employee_id AND end_date IS NULL;

    UPDATE employees SET end_date = p_end_date
    WHERE employee_id = p_employee_id;

    COMMIT;
END //