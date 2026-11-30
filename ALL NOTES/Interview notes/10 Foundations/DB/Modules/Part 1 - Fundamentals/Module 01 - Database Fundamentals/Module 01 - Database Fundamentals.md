---
notion_page_id: 3f5db6aa-17a8-8121-bec9-c288aa429d4e
---
# MODULE 1 — Database Fundamentals

## 1. What is SQL?
SQL (Structured Query Language) is the standard language used to define, manipulate, and query relational databases.

## 2. What is RDBMS?
RDBMS (Relational Database Management System) stores data in tables with rows and columns and enforces relationships using keys and constraints.

## 3. What is a Table?
A table is a structured dataset of rows and columns representing an entity (e.g., users, orders).

## 4. Row vs Column
- Row: a single record (e.g., one user).
- Column: a single attribute of the record (e.g., email).

## 5. Primary Key
A primary key uniquely identifies each row in a table. It must be unique and not null.

## 6. Foreign Key
A foreign key is a column (or set of columns) that references a primary key in another table to enforce a relationship.

## 7. NULL Value
NULL means “no value / unknown / not applicable” and is different from 0 or empty string.

## 8. SQL Categories

### DDL (Data Definition Language)
- `CREATE`, `ALTER`, `DROP`
- Defines or changes schema objects.

### DML (Data Manipulation Language)
- `INSERT`, `UPDATE`, `DELETE`
- Modifies data in tables.

### DQL (Data Query Language)
- `SELECT`
- Reads data from tables.

### TCL (Transaction Control Language)
- `COMMIT`, `ROLLBACK`
- Controls transactions and saves or undoes changes.
