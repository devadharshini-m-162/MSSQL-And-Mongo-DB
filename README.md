# MSSQL and MongoDB Assignments

A collection of hands-on database assignments covering **Microsoft SQL Server (MSSQL)** and **MongoDB**. This repository contains SQL queries, database schemas, seed data, collection creation scripts, and query implementations organized by training day and assignment set.

## Repository Structure

```text
MSSQL-And-Mongo-DB/
│
├── Day-5/
├── Day-6/
├── Day-7/
├── Day-8/
├── Day-9/
│
└── README.md
```

## Assignment Overview

### Day 5 – Database Creation and Basic Operations

Focuses on designing database structures, creating tables and collections, inserting sample data, and performing basic database operations.

Topics include:
- Database and table creation in SQL Server.
- Schema definition and constraints.
- Inserting and managing records.
- MongoDB database and collection creation.
- JSON schema validation and document insertion.

Assignment domains:
- Retail Inventory and Product Reviews
- Bank Branch Accounts and Customer Activity
- Hospital Patient Records and Clinical Notes

### Day 6 – Functions, Aggregation and Reporting

Focuses on data retrieval, aggregation, and reporting using SQL Server and MongoDB.

Topics include:
- SQL aggregate functions.
- Grouping and filtering grouped results.
- SQL joins.
- MongoDB aggregation pipelines.
- Data grouping and reporting.

Assignment domains:
- Retail Sales Reporting
- Insurance Policy Reporting
- Telecom Usage and Billing Reporting

### Day 7 – Joins and Advanced Queries

Focuses on relational data analysis and equivalent operations in MongoDB.

Topics include:
- SQL joins and subqueries.
- Multi-table data retrieval.
- Nested queries.
- MongoDB `$lookup`.
- Aggregation pipelines and data filtering.

Assignment domains:
- Logistics Shipment Analysis
- Bank Loan Portfolio
- Retail Returns and Refunds

### Day 8 – Advanced Database Assignments

Contains additional SQL Server and MongoDB assignment sets, extending the practical implementation of database operations and query techniques.

Refer to the individual Day-8 assignment files for the specific tasks and implementations.

### Day 9 – Views, Stored Procedures, Functions and Cursors

Focuses on implementing database-level business logic, reusable database objects, and procedural operations using SQL Server and MongoDB.

Topics include:
- SQL Server views and updatable views with `WITH CHECK OPTION`.
- Stored procedures with input and output parameters.
- Transactions and error handling using `TRY...CATCH`.
- Scalar functions and table-valued functions.
- Cursor-based processing and set-based operations.
- MongoDB views using `db.createView()`.
- Comparison of cursor-based and set-based approaches.

Assignment domains:
- Retail Order Fulfilment
- Insurance Premium Processing
- Telecom Low-Balance Follow-up

## File Formats

The repository uses the following file formats:

| Extension | Description |
|---|---|
| `.sql` | SQL Server database scripts, table creation, seed data and queries |
| `.js` | MongoDB shell scripts for database, collection and query operations |
| `.md` | Documentation |

## Running the Assignments

### SQL Server

1. Open SQL Server Management Studio (SSMS).
2. Connect to your SQL Server instance.
3. Open the required `.sql` file.
4. Execute the script in the appropriate order.
5. Verify the database objects and query results.

### MongoDB

1. Start your MongoDB server.
2. Open MongoDB Shell (`mongosh`).
3. Navigate to the required assignment set.
4. Execute the corresponding `.js` scripts.
5. Verify the collections, inserted documents and query results.
