# MySQL Database Projects

A library-management database for **MySQL 8**: schema with foreign keys and constraints, seed data, and five analytical queries (joins, aggregates, anti-joins, date math).

## Screenshots

![Validation run](screenshots/validation.png)

_Captured from a real run of the validation script._

## Contents

```
library/schema.sql    # database, tables, keys, constraints, indexes
library/seed.sql      # sample authors, books, members, loans
library/queries.sql   # 5 queries: open loans, top authors, availability, overdue, punctual members
tests/validate.py     # runs the same logic on SQLite (no server needed) and checks the results
```

## Setup (MySQL 8)

```bash
mysql -u root -p < library/schema.sql
mysql -u root -p < library/seed.sql
mysql -u root -p < library/queries.sql
```

Each script selects `library_db` itself, so they can be run in this order from any directory. Re-running `schema.sql` on an existing `library_db` fails because the tables already exist: drop the database first (`DROP DATABASE library_db;`).

## Validate without MySQL

```bash
python tests/validate.py
```

It translates the few MySQL-only parts (`AUTO_INCREMENT`, `DATEDIFF`, `CURDATE`) to SQLite, executes every query and asserts known results from the seed data.
