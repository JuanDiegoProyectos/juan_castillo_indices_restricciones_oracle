/*
  Actividad: Indices y restricciones en Oracle - Esquema HR
  Alumno: Juan Diego Castillo Montano
  Archivo: 03_departments2_transacciones_redo.sql
  Objetivo:
    1. Crear duplicado departments2.
    2. Insertar tres tuplas y cerrar sesion sin COMMIT para observar rollback implicito.
    3. Consultar departments2 al reconectar.
    4. Crear bloque anonimo que indique inicio y fin de una transaccion.
    5. Ejemplificar ROLLBACK, SAVEPOINT y consultas relacionadas con REDO.
*/

SET SERVEROUTPUT ON;
SET LINESIZE 200;
SET PAGESIZE 100;

PROMPT ============================================================
PROMPT 1. CREAR DUPLICADO DE DEPARTMENTS LLAMADO DEPARTMENTS2
PROMPT ============================================================

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE departments2 PURGE';
  DBMS_OUTPUT.PUT_LINE('Tabla departments2 eliminada para recrearla.');
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('La tabla departments2 no existia o no pudo eliminarse: ' || SQLERRM);
END;
/

CREATE TABLE departments2 AS
SELECT *
FROM   departments;

PROMPT Tabla departments2 creada mediante CTAS. Nota: CTAS copia datos y estructura basica, pero no copia todas las restricciones ni indices.

SELECT COUNT(*) AS total_registros_departments2
FROM   departments2;

PROMPT ============================================================
PROMPT 2. INSERTAR TRES TUPLAS EN DEPARTMENTS2
PROMPT    IMPORTANTE: NO HACER COMMIT. CERRAR SESION DESPUES DE ESTE BLOQUE.
PROMPT ============================================================

INSERT INTO departments2 (department_id, department_name, manager_id, location_id)
VALUES (301, 'Produccion Ladrillera', NULL, 1700);

INSERT INTO departments2 (department_id, department_name, manager_id, location_id)
VALUES (302, 'Recursos Humanos Ladrillera', NULL, 1700);

INSERT INTO departments2 (department_id, department_name, manager_id, location_id)
VALUES (303, 'Logistica y Despachos', NULL, 1700);

SELECT department_id, department_name, manager_id, location_id
FROM   departments2
WHERE  department_id IN (301, 302, 303)
ORDER BY department_id;

PROMPT CERRAR SESION EN SQL DEVELOPER SIN EJECUTAR COMMIT.
PROMPT Al cerrar sesion sin COMMIT, Oracle deshace los cambios DML no confirmados.

PROMPT ============================================================
PROMPT 3. DESPUES DE RECONECTAR, EJECUTAR ESTA CONSULTA
PROMPT ============================================================

SELECT department_id, department_name, manager_id, location_id
FROM   departments2
WHERE  department_id IN (301, 302, 303)
ORDER BY department_id;

PROMPT Resultado esperado: si se cerro la sesion sin COMMIT, no aparecen las tres tuplas.

PROMPT ============================================================
PROMPT 4. BLOQUE ANONIMO: INICIO Y FIN DE TRANSACCION
PROMPT ============================================================

BEGIN
  DBMS_OUTPUT.PUT_LINE('Inicio de la transaccion sobre departments2.');

  INSERT INTO departments2 (department_id, department_name, manager_id, location_id)
  VALUES (401, 'Departamento Temporal Transaccion', NULL, 1700);

  DBMS_OUTPUT.PUT_LINE('Se inserto temporalmente el departamento 401.');

  ROLLBACK;

  DBMS_OUTPUT.PUT_LINE('Fin de la transaccion sobre departments2. Se ejecuto ROLLBACK.');
END;
/

SELECT department_id, department_name, manager_id, location_id
FROM   departments2
WHERE  department_id = 401;

PROMPT Resultado esperado: no debe aparecer el departamento 401 porque se deshizo con ROLLBACK.

PROMPT ============================================================
PROMPT 5. EJEMPLO PRACTICO DE SAVEPOINT Y ROLLBACK TO SAVEPOINT
PROMPT ============================================================

SAVEPOINT antes_departamento_402;

INSERT INTO departments2 (department_id, department_name, manager_id, location_id)
VALUES (402, 'Departamento Para Probar Savepoint', NULL, 1700);

SELECT department_id, department_name
FROM   departments2
WHERE  department_id = 402;

ROLLBACK TO antes_departamento_402;

SELECT department_id, department_name
FROM   departments2
WHERE  department_id = 402;

PROMPT Resultado esperado: la segunda consulta no muestra el registro 402.

PROMPT ============================================================
PROMPT 6. CONSULTAS RELACIONADAS CON REDO LOGS
PROMPT    Nota: algunas vistas pueden requerir privilegios DBA.
PROMPT ============================================================

-- Modo de funcionamiento de la base de datos respecto a archivado de redo logs:
-- Si el usuario HR no tiene permisos, ejecutar con SYS, SYSTEM o usuario con privilegios.
SELECT log_mode
FROM   v$database;

-- Grupos de redo log en linea:
SELECT group#, thread#, sequence#, bytes/1024/1024 AS size_mb, members, status, archived
FROM   v$log
ORDER BY group#;

-- Archivos fisicos miembros de cada grupo redo:
SELECT group#, member
FROM   v$logfile
ORDER BY group#, member;

PROMPT Fin del script 03.
