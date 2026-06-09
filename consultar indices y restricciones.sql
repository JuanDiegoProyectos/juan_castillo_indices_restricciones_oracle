/*
  Actividad: Indices y restricciones en Oracle - Esquema HR
  Alumno: Juan Diego Castillo Montano
  Archivo: 01_consultar_indices_y_restricciones.sql
  Objetivo: consultar indices y restricciones disponibles en EMPLOYEES y DEPARTMENTS.

  Ejecutar conectado con el usuario HR en Oracle SQL Developer.
*/

SET SERVEROUTPUT ON;
SET LINESIZE 200;
SET PAGESIZE 100;
COLUMN table_name FORMAT A18;
COLUMN index_name FORMAT A30;
COLUMN uniqueness FORMAT A12;
COLUMN status FORMAT A10;
COLUMN column_name FORMAT A25;
COLUMN constraint_name FORMAT A30;
COLUMN constraint_type FORMAT A5;
COLUMN search_condition FORMAT A60;

PROMPT ============================================================
PROMPT 1. CONSULTA DE INDICES EN EMPLOYEES Y DEPARTMENTS
PROMPT ============================================================

SELECT  i.table_name,
        i.index_name,
        i.uniqueness,
        i.status,
        c.column_position,
        c.column_name
FROM    user_indexes i
        INNER JOIN user_ind_columns c
            ON i.index_name = c.index_name
           AND i.table_name = c.table_name
WHERE   i.table_name IN ('EMPLOYEES', 'DEPARTMENTS')
ORDER BY i.table_name, i.index_name, c.column_position;

PROMPT ============================================================
PROMPT 2. CONSULTA DE RESTRICCIONES EN EMPLOYEES Y DEPARTMENTS
PROMPT    Tipo: P=Primary Key, U=Unique, R=Foreign Key, C=Check/Not Null
PROMPT ============================================================

SELECT  table_name,
        constraint_name,
        constraint_type,
        status,
        search_condition
FROM    user_constraints
WHERE   table_name IN ('EMPLOYEES', 'DEPARTMENTS')
ORDER BY table_name, constraint_type, constraint_name;

PROMPT ============================================================
PROMPT 3. COLUMNAS PARTICIPANTES EN CADA RESTRICCION
PROMPT ============================================================

SELECT  uc.table_name,
        uc.constraint_name,
        uc.constraint_type,
        ucc.column_name,
        ucc.position,
        uc.status
FROM    user_constraints uc
        LEFT JOIN user_cons_columns ucc
          ON uc.constraint_name = ucc.constraint_name
         AND uc.table_name = ucc.table_name
WHERE   uc.table_name IN ('EMPLOYEES', 'DEPARTMENTS')
ORDER BY uc.table_name, uc.constraint_name, ucc.position;

PROMPT Fin del script 01.
