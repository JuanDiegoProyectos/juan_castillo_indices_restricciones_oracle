/*
  Actividad: Indices y restricciones en Oracle - Esquema HR
  Alumno: Juan Diego Castillo Montano
  Archivo: 02_desactivar_insertar_reactivar_restricciones.sql
  Objetivo:
    1. Desactivar restricciones de tipo FK y CHECK en EMPLOYEES y DEPARTMENTS.
    2. Insertar tuplas que no cumplen las restricciones.
    3. Intentar reactivar con validacion para documentar el error esperado.
    4. Eliminar los registros invalidos y reactivar las restricciones correctamente.

  Nota:
    Se trabajan restricciones de tipo R y C para evitar afectar claves primarias/indices
    que pueden tener dependencias externas. Esto permite demostrar el efecto de
    desactivar restricciones sin comprometer la integridad final del esquema HR.
*/

SET SERVEROUTPUT ON;
SET LINESIZE 200;
SET PAGESIZE 100;

PROMPT ============================================================
PROMPT 1. ESTADO INICIAL DE RESTRICCIONES
PROMPT ============================================================

SELECT table_name, constraint_name, constraint_type, status
FROM   user_constraints
WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
AND    constraint_type IN ('R', 'C')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT ============================================================
PROMPT 2. DESACTIVAR RESTRICCIONES FK Y CHECK
PROMPT ============================================================

BEGIN
  FOR c IN (
    SELECT table_name, constraint_name
    FROM   user_constraints
    WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
    AND    constraint_type IN ('R', 'C')
    AND    status = 'ENABLED'
    ORDER BY table_name, constraint_name
  ) LOOP
    EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name ||
                      ' DISABLE CONSTRAINT ' || c.constraint_name;
    DBMS_OUTPUT.PUT_LINE('Restriccion desactivada: ' || c.table_name || '.' || c.constraint_name);
  END LOOP;
END;
/

SELECT table_name, constraint_name, constraint_type, status
FROM   user_constraints
WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
AND    constraint_type IN ('R', 'C')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT ============================================================
PROMPT 3. INSERTAR TUPLAS QUE NO CUMPLEN LAS RESTRICCIONES
PROMPT ============================================================

/*
   DEPARTMENTS: se inserta una ubicacion inexistente y un manager inexistente.
   Esto viola las claves foraneas DEPT_LOC_FK y DEPT_MGR_FK cuando estan activas.
*/
INSERT INTO departments (department_id, department_name, manager_id, location_id)
VALUES (999, 'DPTO_INVALIDO_RH_LADRILLERA', 99999, 99999);

/*
   EMPLOYEES: se inserta salario negativo, cargo inexistente y manager inexistente.
   Esto viola restricciones CHECK y FOREIGN KEY cuando estan activas.
*/
INSERT INTO employees (
    employee_id, first_name, last_name, email, phone_number, hire_date,
    job_id, salary, commission_pct, manager_id, department_id
) VALUES (
    9999, 'Juan', 'PruebaRestriccion', 'JPRUEBA9999', '000.000.0000', SYSDATE,
    'CARGO_X', -100, NULL, 99999, 999
);

PROMPT Registros invalidos insertados mientras las restricciones estaban desactivadas.

SELECT employee_id, first_name, last_name, job_id, salary, manager_id, department_id
FROM   employees
WHERE  employee_id = 9999;

SELECT department_id, department_name, manager_id, location_id
FROM   departments
WHERE  department_id = 999;

PROMPT ============================================================
PROMPT 4. INTENTO DE REACTIVACION CON VALIDACION - ERROR ESPERADO
PROMPT ============================================================

BEGIN
  FOR c IN (
    SELECT table_name, constraint_name
    FROM   user_constraints
    WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
    AND    constraint_type IN ('R', 'C')
    AND    status = 'DISABLED'
    ORDER BY table_name, constraint_name
  ) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name ||
                        ' ENABLE VALIDATE CONSTRAINT ' || c.constraint_name;
      DBMS_OUTPUT.PUT_LINE('Restriccion reactivada con validacion: ' || c.table_name || '.' || c.constraint_name);
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error esperado al validar ' || c.table_name || '.' || c.constraint_name || ': ' || SQLERRM);
    END;
  END LOOP;
END;
/

PROMPT Explicacion: Oracle no permite validar restricciones si ya existen datos que las incumplen.

PROMPT ============================================================
PROMPT 5. LIMPIEZA DE DATOS INVALIDOS
PROMPT ============================================================

DELETE FROM employees
WHERE  employee_id = 9999;

DELETE FROM departments
WHERE  department_id = 999;

COMMIT;

PROMPT Datos invalidos eliminados y transaccion confirmada.

PROMPT ============================================================
PROMPT 6. REACTIVAR RESTRICCIONES FINALMENTE
PROMPT ============================================================

BEGIN
  FOR c IN (
    SELECT table_name, constraint_name
    FROM   user_constraints
    WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
    AND    constraint_type IN ('R', 'C')
    AND    status = 'DISABLED'
    ORDER BY table_name, constraint_name
  ) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'ALTER TABLE ' || c.table_name ||
                        ' ENABLE VALIDATE CONSTRAINT ' || c.constraint_name;
      DBMS_OUTPUT.PUT_LINE('Restriccion reactivada correctamente: ' || c.table_name || '.' || c.constraint_name);
    EXCEPTION
      WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Revisar manualmente ' || c.table_name || '.' || c.constraint_name || ': ' || SQLERRM);
    END;
  END LOOP;
END;
/

SELECT table_name, constraint_name, constraint_type, status
FROM   user_constraints
WHERE  table_name IN ('EMPLOYEES', 'DEPARTMENTS')
AND    constraint_type IN ('R', 'C')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT Fin del script 02.
