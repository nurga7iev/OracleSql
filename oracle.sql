-- Включаем вывод сообщений из DBMS_OUTPUT
SET SERVEROUTPUT ON;


--  Создание таблиц


CREATE TABLE departments (
    department_id NUMBER PRIMARY KEY,
    department_name VARCHAR2(100),
    location VARCHAR2(100)
);

CREATE TABLE employees (
    employee_id NUMBER PRIMARY KEY,
    first_name VARCHAR2(50),
    last_name VARCHAR2(50),
    hire_date DATE,
    salary NUMBER(10,2),
    department_id NUMBER,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);


--  Создание последовательностей для генерации ID


CREATE SEQUENCE seq_employee_id START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_department_id START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;


--  Триггеры для автоматической генерации ID


CREATE OR REPLACE TRIGGER trg_employee_id
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF :NEW.employee_id IS NULL THEN
        :NEW.employee_id := seq_employee_id.NEXTVAL;
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_department_id
BEFORE INSERT ON departments
FOR EACH ROW
BEGIN
    IF :NEW.department_id IS NULL THEN
        :NEW.department_id := seq_department_id.NEXTVAL;
    END IF;
END;
/


--  Заполнение таблиц начальными данными


INSERT INTO departments (department_name, location) VALUES ('IT', 'bishkek');
INSERT INTO departments (department_name, location) VALUES ('HR', 'bishkek');

INSERT INTO employees (first_name, last_name, hire_date, salary, department_id)
VALUES ('akylbek', 'nurlanov', SYSDATE, 50000, 1);
INSERT INTO employees (first_name, last_name, hire_date, salary, department_id)
VALUES ('azamat', 'aitaliev', SYSDATE, 60000, 1);
INSERT INTO employees (first_name, last_name, hire_date, salary, department_id)
VALUES ('jyldyz', 'kanybekova', SYSDATE, 55000, 2);

COMMIT;


--  Процедура повышения зарплаты


CREATE OR REPLACE PROCEDURE raise_salary(
    p_employee_id IN NUMBER,
    p_percentage IN NUMBER
) IS
BEGIN
    UPDATE employees
    SET salary = salary + (salary * p_percentage / 100)
    WHERE employee_id = p_employee_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Сотрудник с таким ID не найден.');
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка в raise_salary: ' || SQLERRM);
END;
/


--  Процедура получения информации о сотруднике


CREATE OR REPLACE PROCEDURE get_employee_info(
    p_employee_id IN NUMBER
) IS
    v_first_name employees.first_name%TYPE;
    v_last_name employees.last_name%TYPE;
    v_hire_date employees.hire_date%TYPE;
    v_salary employees.salary%TYPE;
BEGIN
    SELECT first_name, last_name, hire_date, salary
    INTO v_first_name, v_last_name, v_hire_date, v_salary
    FROM employees
    WHERE employee_id = p_employee_id;

    DBMS_OUTPUT.PUT_LINE('Имя: ' || v_first_name);
    DBMS_OUTPUT.PUT_LINE('Фамилия: ' || v_last_name);
    DBMS_OUTPUT.PUT_LINE('Дата найма: ' || TO_CHAR(v_hire_date, 'DD.MM.YYYY'));
    DBMS_OUTPUT.PUT_LINE('Зарплата: ' || TO_CHAR(v_salary, '999999.99'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Сотрудник с ID ' || p_employee_id || ' не найден.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка в get_employee_info: ' || SQLERRM);
END;
/

--  Функция вычисления средней зарплаты по отделу


CREATE OR REPLACE FUNCTION avg_salary_by_dept (
    p_department_id IN NUMBER
) RETURN NUMBER IS
    v_avg_salary NUMBER;
BEGIN
    SELECT AVG(salary)
    INTO v_avg_salary
    FROM employees
    WHERE department_id = p_department_id;

    IF v_avg_salary IS NULL THEN
        RETURN 0; -- если нет сотрудников — возвращаем 0
    ELSE
        RETURN v_avg_salary;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Ошибка в avg_salary_by_dept: ' || SQLERRM);
        RETURN -1;
END;
/



--  Анонимный блок с неявным курсором для вывода сотрудников отдела


DECLARE
    v_department_id NUMBER := 1; -- Здесь укаживаем ID отдела, список сотрудников которого хочем увидеть
BEGIN
    DBMS_OUTPUT.PUT_LINE('Сотрудники отдела с ID ' || v_department_id || ':');

    FOR rec IN (
        SELECT first_name || ' ' || last_name AS full_name
        FROM employees
        WHERE department_id = v_department_id
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE('- ' || rec.full_name);
    END LOOP;
END;
/



-- функция повышение зарплаты 
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Повышаем зарплату сотруднику с ID=1 на 10% ===');
    raise_salary(1, 10);
END;
/
--получаем информацию о сотруднике 

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== Получаем информацию о сотруднике с ID=1 ===');
    get_employee_info(1);
END;
/
-- средняя зарплата

DECLARE
    v_avg_sal NUMBER;
BEGIN
    v_avg_sal := avg_salary_by_dept(1);
    DBMS_OUTPUT.PUT_LINE('Средняя зарплата в отделе 1: ' || TO_CHAR(v_avg_sal, '999999.99'));
END;
/

--  средняя зарплата по ID отдела
SELECT avg_salary_by_dept(1) FROM dual;

SELECT * FROM departments;
SELECT * FROM employees; 
