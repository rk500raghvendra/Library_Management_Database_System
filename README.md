# Library Management System (MySQL)

A MySQL database project to manage a library's **books**, **users** and **transactions**, including issuing, returning and tracking of books.

## Project objective

Design a relational database to manage books, users and transactions, with queries for issuing, returning and tracking books using proper relationships.

| Requirement | How it is covered |
|---|---|
| Books | `Books` (titles), `Book_Copies` (physical copies), with `Authors`, `Publishers`, `Categories` and `Book_Authors` |
| Users | `Users` table (library users, with account status) |
| Transactions | `Transactions` table (every issue and return, due date and fine) |
| Issuing books | `sp_issue_book` procedure and plain SQL queries in `08_issue_return_tracking.sql` |
| Returning books | `sp_return_book` procedure and plain SQL queries in `08_issue_return_tracking.sql` |
| Tracking books | Views and tracking queries: who has a book, copy status, due soon, overdue, user history |
| Proper relationships | Primary keys, foreign keys and a many-to-many link table (see Relationships below) |

## Project features

- Tables with primary keys, foreign keys, UNIQUE, NOT NULL, ENUM and CHECK constraints.
- Many-to-many relationship between books and authors.
- Separate tracking of each physical copy of a book (availability tracking).
- User registration and user status (ACTIVE, SUSPENDED, EXPIRED).
- Issuing and returning books using stored procedures.
- Triggers that update the copy status and calculate the late fine automatically.
- Views for book inventory, issued books and overdue books.
- Plain SQL queries for issuing, returning and tracking books.
- Queries using JOIN, GROUP BY, HAVING, subqueries, aggregate functions, ORDER BY, LIMIT, INSERT, UPDATE and DELETE.
- Error messages in the stored procedures using SIGNAL.

## Requirements

- MySQL Server 8.0 or later (CHECK constraints need 8.0.16+).
- MySQL Workbench or any other MySQL client.

## Setup

1. Open MySQL Workbench and connect to your server.
2. Run the files in the `sql/` folder one by one, in order, from `01` to `09`.
3. `01_database_creation.sql` drops and recreates the `library_management` database, so you can run everything again whenever you want a fresh start.
4. File `09_test_cases.sql` issues and returns books and changes the data, so run from `01` again to repeat it.

## Example operations

Issue copy 1 to user 3 (14 days):

```sql
CALL sp_issue_book(3, 1);
```

The same thing with plain SQL (the trigger marks the copy as ISSUED):

```sql
INSERT INTO Transactions (user_id, copy_id, issued_on, due_on)
VALUES (3, 1, CURDATE(), CURDATE() + INTERVAL 14 DAY);
```

Return a book (use a transaction_id from `vw_issued_books`):

```sql
CALL sp_return_book(3);
```

Who has a book right now?

```sql
SELECT u.user_name, b.title, t.due_on
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE b.title = 'Sapiens' AND t.returned_on IS NULL;
```

See overdue books and the fine so far:

```sql
SELECT * FROM vw_overdue_books;
```

See how many copies of each book are available:

```sql
SELECT * FROM vw_book_inventory;
```

## Business rules

- Only ACTIVE users can borrow books.
- A user can have at most 5 books issued at a time.
- A book is issued for 14 days.
- Only a copy with status AVAILABLE can be issued.
- Late fine is Rs. 5 for every day after the due date.
- When a book is returned, the copy becomes AVAILABLE again.
- Transaction records are never deleted, so the `Transactions` table is also the transaction history.

## Database tables

| Table | Purpose | Main columns |
|---|---|---|
| Users | Library users | user_id, user_name, email, phone, joined_on, user_status |
| Authors | Authors | author_id, author_name, country |
| Publishers | Publishers | publisher_id, publisher_name, city |
| Categories | Book categories | category_id, category_name |
| Books | One row per book title | book_id, isbn, title, publisher_id, category_id, publication_year |
| Book_Authors | Links books and authors (many-to-many) | book_id, author_id (together they form the composite primary key) |
| Book_Copies | Physical copies of a book | copy_id, book_id, accession_no, shelf_location, copy_status |
| Transactions | Issue and return records | transaction_id, user_id, copy_id, issued_on, due_on, returned_on, fine_amount |

See `docs/ER_Diagram.png` for the diagram (all columns, data types and relationships) and `docs/EXECUTION_ORDER.txt` for the order in which to run the SQL files.

## Relationships

- One category has many books, one publisher has many books (Books -> Categories, Books -> Publishers).
- A book has many authors and an author has many books (through `Book_Authors`).
- One book has many copies (`Book_Copies.book_id`).
- One user has many transactions, and one copy has many transactions over time (`Transactions.user_id`, `Transactions.copy_id`).

`copy_status` can be AVAILABLE, ISSUED, LOST or DAMAGED. `returned_on` is NULL while the book is still issued.

## Sample data

| Table | Rows |
|---|---|
| Users | 15 |
| Authors | 15 |
| Publishers | 5 |
| Categories | 5 |
| Books | 12 |
| Book_Authors | 15 |
| Book_Copies | 15 |
| Transactions | 15 |

Publishers and Categories have only 5 rows each because they are small lookup tables.
The transaction dates are written relative to today's date (`CURDATE()`), so there are always some overdue, active and returned transactions. The data contains 9 active transactions (4 of them overdue) and 6 returned ones, 4 of which were returned late with a fine. One user is SUSPENDED, one is EXPIRED and one copy is DAMAGED, so the rules can be tested.

## What each file contains

| File | Content |
|---|---|
| 01_database_creation.sql | Creates the database |
| 02_table_creation.sql | Creates the 8 tables |
| 03_sample_data.sql | Inserts the sample data |
| 04_views.sql | `vw_book_inventory`, `vw_issued_books`, `vw_overdue_books` |
| 05_triggers.sql | `trg_after_transaction_insert`, `trg_before_book_return` |
| 06_stored_procedures.sql | `sp_issue_book`, `sp_return_book` |
| 07_queries.sql | Part 1: 6 basic queries. Part 2: INSERT, UPDATE, DELETE. Part 3: 8 report queries with GROUP BY, HAVING, subqueries and date functions |
| 08_issue_return_tracking.sql | Plain SQL for issuing, returning and tracking books (check user, issue, who has a book, copy status, due soon, overdue, history, return) |
| 09_test_cases.sql | Tests for issuing, returning, fines and error cases |

### Triggers

- `trg_after_transaction_insert` - after a transaction is added, the copy is marked ISSUED.
- `trg_before_book_return` - when `returned_on` is filled in, it calculates the fine (days late x 5) and marks the copy AVAILABLE.

### Stored procedures

- `sp_issue_book(user_id, copy_id)` - checks that the user is active, has fewer than 5 books and the copy is available, then adds the transaction.
- `sp_return_book(transaction_id)` - checks the transaction exists and is not already returned, then sets `returned_on` to today.

## Project structure

```text
library_management_system/
├── sql/
│   ├── 01_database_creation.sql
│   ├── 02_table_creation.sql
│   ├── 03_sample_data.sql
│   ├── 04_views.sql
│   ├── 05_triggers.sql
│   ├── 06_stored_procedures.sql
│   ├── 07_queries.sql
│   ├── 08_issue_return_tracking.sql
│   └── 09_test_cases.sql
├── docs/
│   ├── ER_Diagram.png
│   └── EXECUTION_ORDER.txt
└── README.md
```

## Limitations

- This is an educational database project, not a production-ready library system.
- There is no login, no librarian roles, no payment of fines and no user interface.
- The sample data is fictional.
- The fine rate (Rs. 5 per day) and issue period (14 days) are fixed in the code.

## Possible improvements

- Add book reservations and a waiting list.
- Add a librarian table and role-based access.
- Add configurable fine rates and fine payment records.
- Add an audit log for changes to users and books.
- Build a simple front end (for example in Python or Java).
