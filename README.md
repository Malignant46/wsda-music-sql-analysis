# WSDA Music: SQL Data Analysis Project

A hands-on SQL project that answers business questions about a simulated digital music store. I wrote 17 queries in SQLite (DB Browser for SQLite) covering filtering, joins, aggregates, string and date functions, and subqueries.

> **Note:** The WSDA Music database is a simulated dataset provided with LinkedIn Learning's *SQL Essential Training*. It is not real business data, and the database file is not included in this repo.

## Business questions answered

- Which cities have an average invoice above $5?
- Which employees are responsible for the 10 highest sales?
- How does each city's average invoice compare to the global average?
- Which tracks have never sold?
- How can invoices be categorized by purchase size?
- Can customer data be turned into a clean mailing list for US customers?

## Tools

- SQL (SQLite dialect)
- DB Browser for SQLite

## Skills demonstrated

| Skill | Where to find it in `wsda_music_queries.sql` |
|---|---|
| Filtering with `WHERE`, `IN`, `LIKE`, `AND`/`OR` | Section 1 |
| Sorting and limiting results (`ORDER BY`, `LIMIT`) | Section 1 |
| `CASE` statements | Query 1.4 |
| `INNER JOIN` across two and three tables | Section 2 |
| String functions (`\|\|`, `substr`, `length`, `upper`, `lower`) | Query 3.1 |
| Date functions (`strftime`, `julianday`) | Query 3.2 |
| Aggregates (`SUM`, `AVG`, `MAX`, `MIN`, `COUNT`, `ROUND`) | Section 4 |
| `GROUP BY` and `HAVING` | Queries 4.3, 4.4 |
| Subqueries in `WHERE`, `SELECT`, and with `IN` / `NOT IN` | Section 5 |

## Tables used

| Table | Columns used in these queries |
|---|---|
| `Customer` | CustomerId, FirstName, LastName, Email, Address, City, State, Country, PostalCode, SupportRepId |
| `Invoice` | InvoiceId, CustomerId, InvoiceDate, BillingAddress, BillingCity, BillingCountry, Total |
| `InvoiceLine` | TrackId |
| `Employee` | EmployeeId, FirstName, LastName, BirthDate |
| `Track` | TrackId, Name, Composer (also links to Album, MediaType, and Genre through foreign keys) |

## Featured queries

### Which employees are responsible for the 10 highest sales?

Joins three tables: each invoice to its customer, then each customer to the employee who supports them.

```sql
SELECT
    e.FirstName, e.LastName, e.EmployeeId,
    c.FirstName, c.LastName, c.SupportRepId,
    i.CustomerId, i.Total
FROM Invoice AS i
INNER JOIN Customer AS c ON i.CustomerId = c.CustomerId
INNER JOIN Employee AS e ON c.SupportRepId = e.EmployeeId
ORDER BY i.Total DESC
LIMIT 10;
```

### Average invoice by city, above $5

`WHERE` filters individual rows first, `GROUP BY` builds one row per city, and `HAVING` filters those groups by their average.

```sql
SELECT BillingCity, round(avg(Total), 2) AS AverageTotal
FROM Invoice
WHERE BillingCity LIKE 'B%'
GROUP BY BillingCity
HAVING avg(Total) > 5
ORDER BY BillingCity;
```

### City average vs. global average

A subquery in the `SELECT` list puts each city's average next to the company-wide average, so you can see which cities are above or below it.

```sql
SELECT
    BillingCity,
    avg(Total) AS 'City Average',
    (SELECT avg(Total) FROM Invoice) AS 'Global Average'
FROM Invoice
GROUP BY BillingCity
ORDER BY BillingCity;
```

### Which tracks are not selling?

The inner query lists every track that appears on at least one invoice line. `NOT IN` returns the tracks missing from that list.

```sql
SELECT TrackId, Composer, Name
FROM Track
WHERE TrackId NOT IN (SELECT DISTINCT TrackId FROM InvoiceLine);
```

### Categorizing invoices by size

```sql
SELECT
    InvoiceDate, BillingCity, Total,
    CASE
        WHEN Total < 2.00                 THEN 'Baseline Purchase'
        WHEN Total BETWEEN 2.00 AND 6.99  THEN 'Low Purchase'
        WHEN Total BETWEEN 7.00 AND 15.00 THEN 'Target Purchase'
        ELSE 'Top Performer'
    END AS PurchaseType
FROM Invoice
ORDER BY InvoiceDate;
```

## How to run

1. Install [DB Browser for SQLite](https://sqlitebrowser.org/).
2. Open the WSDA Music database file (`WSDA_Music.db`) from the course materials.
3. Go to the **Execute SQL** tab.
4. Open `wsda_music_queries.sql`, select one query, and press `Ctrl+Enter` to run it.

## What I learned

- How to think in terms of tables and relationships, using foreign keys to join data across tables.
- The difference between filtering rows (`WHERE`) and filtering groups (`HAVING`), and why clause order matters: `SELECT`, `FROM`, `WHERE`, `GROUP BY`, `HAVING`, `ORDER BY`.
- How subqueries let one query use the result of another.
- Small details that change results, like grouping by every non-aggregated column and how SQLite handles date arithmetic.

## About

Built by **Ummer Hashimi**, Computer Science student at the University of Toronto Mississauga, while completing LinkedIn Learning's *SQL Essential Training* (September 2026).
