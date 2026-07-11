# SQL & Database Design Portfolio

A collection of SQL database design and querying work, covering schema design, conceptual ER modeling, and a wide range of query patterns — from basic aggregations to correlated subqueries and every major join type.

## Contents

1. **Database Design** — original schema design with constraints, built from scratch
2. **ER Diagrams** — conceptual entity-relationship models for three different real-world systems
3. **SQL Queries** — 40+ queries across subqueries, joins, aggregations, and string/date functions, run against the Northwind sample database

## 1. Database Design: Library Management System

`schema/library_schema_and_queries.sql`

A self-designed relational schema for a library system, including:
- **Books, Members, Borrowings** tables with primary/foreign keys, `CHECK` constraints, and cascading deletes
- Sample data (10 books, 10 members, 10 borrowing records)
- 21 queries covering aggregation, `HAVING`, string functions (`LEFT`, `UPPER`, `LEN`), date functions (`DATEDIFF`, `FORMAT`, `GETDATE`), and subqueries

**Example — genres where the average book price exceeds $50:**
```sql
SELECT Genre, AVG(Price) AS AvgPrice
FROM Books
GROUP BY Genre
HAVING AVG(Price) > 50;
```

## 2. ER Diagrams: Conceptual Database Design

`diagrams/`

Three entity-relationship diagrams modeling different domains, designed from written case study requirements (entities, attributes, relationships, and cardinality).

**University Enrollment System** — colleges, departments, courses, instructors, students, and sections, with many-to-many student-section grade tracking.

![University ER Diagram](diagrams/er_university_database.png)

**Ride Service Management System** (Careem/Uber-style) — drivers, cars, areas, customers, and rides, with business rules like one driver per car and one car per active ride.

![Ride Service ER Diagram](diagrams/er_ride_service_system.png)

**Spotify-style Music Streaming App** — users, songs, artists, genres, playlists, and an upvote system for generating weekly top-hits charts.

![Spotify ER Diagram](diagrams/er_spotify_app.png)

> The original editable diagram source is available in `diagrams/er_diagrams_source.drawio.xml` — open it at [app.diagrams.net](https://app.diagrams.net) to view or edit.

## 3. SQL Queries: Northwind Database

Two query sets written against the Northwind sample database, covering different query patterns:

**`queries/subqueries_northwind.sql`** — correlated and nested subqueries:
- Finding records that exceed an aggregate value (`WHERE x > (SELECT AVG...)`)
- `ALL` / `NOT EXISTS` patterns for "greater than every row in a group" and "ordered every product in a category" logic
- Grouped `HAVING` filters combined with subquery comparisons

**`queries/joins_aggregations_northwind.sql`** — every major join type and aggregation pattern:
- `INNER JOIN`, `LEFT JOIN`, `FULL OUTER JOIN`, `CROSS JOIN`, and self-joins (employee → manager hierarchy)
- Grouped aggregations with `HAVING` (e.g. employees who processed more than 4 orders for a single customer)
- Correlated subqueries for "most recent order per customer"

**Example — a self-join finding each employee's manager:**
```sql
SELECT e1.EmployeeID, e1.FirstName AS EmployeeName, e2.FirstName AS ManagerName
FROM Employees e1
LEFT JOIN Employees e2 ON e1.ReportsTo = e2.EmployeeID;
```

## Tech Stack

- **T-SQL** (Microsoft SQL Server)
- **Northwind** sample database
- **draw.io** for ER diagram design

## Project Structure

```
├── schema/
│   └── library_schema_and_queries.sql   # Original schema design + queries
├── queries/
│   ├── subqueries_northwind.sql          # Subquery patterns
│   └── joins_aggregations_northwind.sql  # Joins, aggregations, self-joins
├── diagrams/
│   ├── er_university_database.png
│   ├── er_ride_service_system.png
│   ├── er_spotify_app.png
│   └── er_diagrams_source.drawio.xml
├── LICENSE
└── README.md
```

## How to Use

1. Restore or attach the [Northwind sample database](https://learn.microsoft.com/en-us/sql/samples/northwind-pubs-install-scripts?view=sql-server-ver16) in SQL Server to run the queries in `queries/`.
2. Run `schema/library_schema_and_queries.sql` on a fresh database to create the Library schema, populate sample data, and run its accompanying queries.
3. View the ER diagrams directly as images, or open the `.drawio.xml` source in [draw.io](https://app.diagrams.net) to explore or modify them.

## Key Learnings

- Designing a normalized relational schema from scratch, including constraints and referential integrity (`FOREIGN KEY ... ON DELETE CASCADE`, `CHECK` constraints)
- Translating written business requirements into entity-relationship diagrams with correct cardinality
- Writing correlated subqueries, `HAVING` clauses, and every major SQL join type
- Query patterns for common business questions: top-N reporting, "never happened" queries (anti-joins), and hierarchical self-joins

## License

This project is licensed under the [MIT License](LICENSE).
