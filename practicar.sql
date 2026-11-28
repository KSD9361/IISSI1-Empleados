USE employees.sql;

-- Resolviendo sin mirar la solucion

-- RN01
CONSTRAINT RN01_nameemployee UNIQUE (name_emp),
-- RN02 : Un departamento no puede tener más de cinco empleados
CREATE OR REPLACE TRIGGER RN02_maxempleados
BEFORE INSERT ON employees
FOR EACH ROW 
BEGIN 
	if (SELECT COUNT(empleadoId) FROM employees
				WHERE department_id = NEW.department_id ) => 5 then 
				SIGNAL SQLSTATE '45000'
					SET MESSAGE_TEXT = ' a department cant have more than five employees '
	end if;
END //

-- RN03 :La combinación nombre y localidad informada no puede repetirse
-- si loc = NUll puede existir varios nombres 

CONSTRAINT RN03_nl UNIQUE (name_emp, localidad),
			
-- RN04 : Un empleado no puede ser jefe de sí mismo.
CREATE OR REPLACE TRIGGER RN04_empjefe
BEFORE INSERT ON employees 
FOR EACH ROW 
BEGIN 
	if NEW.employee_id = NEW.boss_id then 
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'An employee cannot be its own boss'
	END if;
	
END //

-- Como employee_id es AUTO_INCREMENT we have to write an AFTER trigger as well

CREATE OR REPLACE TRIGGER RN04_empjefe
AFTER INSERT ON employees 
FOR EACH ROW 
BEGIN 
	if NEW.employee_id = NEW.boss_id then 
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'An employee cannot be its own boss'
	END if;
	
END //

-- RN05 : La comisión es un porcentaje del salario y no puede ser negativa.
CONSTRAINT RN05_comision CHECK (fee >=0 AND fee <=1 ),

-- RN06 : a fee can't move up 20% in a go 
CREATE OR REPLACE TRIGGER RN05_comision
BEFORE INSERT ON employees 
FOR EACH ROW 
BEGIN 
	if ABS( NEW.fee - OLD.fee ) > 0.2 then 
			SIGNAL SQLSTATE '45000'
				SET MESSAGE_TEXT = 'YOU CANT DO THAT'
	END if;
END //

	

