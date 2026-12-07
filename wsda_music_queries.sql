/*
=====================================================================
WSDA Music Database - SQL Analysis Project
Author:   Ummer Hashimi
Created:  09/10/2026
Database: WSDA_Music.db (SQLite, simulated digital music store)
Tool:     DB Browser for SQLite (Execute SQL tab)
Course:   LinkedIn Learning - SQL Essential Training

Queries are grouped by topic. Each one runs on its own; select a single
statement in DB Browser and press Ctrl+Enter to run just that one.
=====================================================================
*/


/* ===================================================================
   SECTION 1: SELECTING, SORTING AND FILTERING
   =================================================================== */

-- 1.1 List customer names and emails: aliases, multi-column sort, LIMIT
SELECT
    FirstName AS [Customer First Name],
    LastName  AS 'Customer Last Name',
    Email     AS EMAIL
FROM
    Customer
ORDER BY
    FirstName ASC,
    LastName DESC
LIMIT 10;


-- 1.2 Invoices with a total of exactly 1.98 or 3.96 (IN list)
SELECT
    InvoiceDate,
    BillingAddress,
    BillingCity,
    Total
FROM
    Invoice
WHERE
    Total IN (1.98, 3.96)
ORDER BY
    InvoiceDate;


-- 1.3 Invoices over 1.98 where the billing city starts with P or D
--     (AND / OR with parentheses, LIKE wildcards)
SELECT
    InvoiceDate,
    BillingAddress,
    BillingCity,
    Total
FROM
    Invoice
WHERE
    Total > 1.98
    AND (BillingCity LIKE 'P%' OR BillingCity LIKE 'D%')
ORDER BY
    InvoiceDate;


-- 1.4 Categorize each invoice by size (CASE statement)
SELECT
    InvoiceDate,
    BillingAddress,
    BillingCity,
    Total,
    CASE
        WHEN Total < 2.00                THEN 'Baseline Purchase'
        WHEN Total BETWEEN 2.00 AND 6.99 THEN 'Low Purchase'
        WHEN Total BETWEEN 7.00 AND 15.00 THEN 'Target Purchase'
        ELSE 'Top Performer'
    END AS PurchaseType
FROM
    Invoice
ORDER BY
    InvoiceDate;


/* ===================================================================
   SECTION 2: JOINING TABLES
   =================================================================== */

-- 2.1 Match every invoice to the customer who made it (INNER JOIN)
SELECT
    C.LastName,
    C.FirstName,
    I.InvoiceId,
    I.CustomerId,
    I.InvoiceDate,
    I.Total
FROM
    Invoice AS I
INNER JOIN
    Customer AS C
ON
    I.CustomerId = C.CustomerId
ORDER BY
    C.CustomerId;


-- 2.2 Which employees are responsible for the 10 highest sales?
--     (three-table join: Invoice -> Customer -> Employee)
SELECT
    e.FirstName,
    e.LastName,
    e.EmployeeId,
    c.FirstName,
    c.LastName,
    c.SupportRepId,
    i.CustomerId,
    i.Total
FROM
    Invoice AS i
INNER JOIN
    Customer AS c
ON
    i.CustomerId = c.CustomerId
INNER JOIN
    Employee AS e
ON
    c.SupportRepId = e.EmployeeId
ORDER BY
    i.Total DESC
LIMIT 10;


/* ===================================================================
   SECTION 3: STRING AND DATE FUNCTIONS
   =================================================================== */

-- 3.1 Mailing list for US customers (concatenation with ||, substr,
--     length, upper, lower)
SELECT
    FirstName,
    LastName,
    Address,
    FirstName || ' ' || LastName || ', ' || City || ', ' || State || ', ' || PostalCode
        AS 'Mailing Address',
    length(PostalCode)      AS 'Postal Code Length',
    substr(PostalCode, 1, 5) AS '5 Digit Postal Code',
    upper(FirstName)        AS 'First Names All Caps',
    lower(LastName)         AS 'Last Names All Lower'
FROM
    Customer
WHERE
    Country = 'USA';


-- 3.2 Employee ages (date functions)
-- Note: subtracting the two date strings compares the YEAR part only, so
-- 'Age (years)' is the difference in calendar years. 'Age (exact)' uses
-- julianday for a precise figure.
SELECT
    LastName,
    FirstName,
    BirthDate,
    strftime('%Y-%m-%d', BirthDate) AS 'BirthDate No TimeCode',
    strftime('%Y-%m-%d', 'now') - strftime('%Y-%m-%d', BirthDate) AS 'Age (years)',
    CAST((julianday('now') - julianday(BirthDate)) / 365.25 AS INTEGER) AS 'Age (exact)'
FROM
    Employee;


/* ===================================================================
   SECTION 4: AGGREGATE FUNCTIONS AND GROUPING
   =================================================================== */

-- 4.1 All-time global sales (SUM, AVG, MAX, MIN, COUNT)
SELECT
    sum(Total)  AS 'Total Sales',
    avg(Total)  AS 'Average Sales',
    max(Total)  AS 'Maximum Sales',
    min(Total)  AS 'Minimum Sales',
    count(*)    AS 'Sales Count'
FROM
    Invoice;


-- 4.2 Same summary with ROUND nested around AVG
SELECT
    sum(Total)           AS 'Total Sales',
    round(avg(Total), 2) AS 'Average Sales',
    max(Total)           AS 'Maximum Sales',
    min(Total)           AS 'Minimum Sales',
    count(*)             AS 'Sales Count'
FROM
    Invoice;


-- 4.3 Average invoice total above $5 for cities starting with B
--     (GROUP BY + HAVING; HAVING filters groups, WHERE filters rows)
SELECT
    BillingCity,
    round(avg(Total), 2) AS AverageTotal
FROM
    Invoice
WHERE
    BillingCity LIKE 'B%'
GROUP BY
    BillingCity
HAVING
    avg(Total) > 5
ORDER BY
    BillingCity;


-- 4.4 Average invoice total by billing city and country
--     (grouping on more than one field)
SELECT
    BillingCity,
    BillingCountry,
    round(avg(Total), 2) AS AverageTotal
FROM
    Invoice
GROUP BY
    BillingCity,
    BillingCountry
ORDER BY
    BillingCountry;


/* ===================================================================
   SECTION 5: SUBQUERIES
   =================================================================== */

-- 5.1 The global average invoice total on its own
SELECT
    round(avg(Total), 2) AS 'Average Total'
FROM
    Invoice;


-- 5.2 All invoices below that average (subquery in WHERE)
SELECT
    InvoiceDate,
    BillingCity,
    BillingAddress,
    Total
FROM
    Invoice
WHERE
    Total < (SELECT avg(Total) FROM Invoice)
ORDER BY
    Total DESC;


-- 5.3 City average next to the global average (subquery in SELECT)
SELECT
    BillingCity,
    avg(Total) AS 'City Average',
    (SELECT avg(Total) FROM Invoice) AS 'Global Average'
FROM
    Invoice
GROUP BY
    BillingCity
ORDER BY
    BillingCity;


-- 5.4 Invoices dated after invoice #251 (single-value subquery)
SELECT
    InvoiceDate,
    BillingAddress,
    BillingCity
FROM
    Invoice
WHERE
    InvoiceDate >
    (SELECT InvoiceDate FROM Invoice WHERE InvoiceId = 251);


-- 5.5 Invoices sharing a date with invoices #251, #252 or #253
--     (multi-value subquery with IN)
SELECT
    InvoiceDate,
    BillingAddress,
    BillingCity
FROM
    Invoice
WHERE
    InvoiceDate IN
    (SELECT InvoiceDate FROM Invoice WHERE InvoiceId IN (251, 252, 253));


-- 5.6 Which tracks are not selling? (NOT IN subquery)
SELECT
    TrackId,
    Composer,
    Name
FROM
    Track
WHERE
    TrackId NOT IN
    (SELECT DISTINCT TrackId FROM InvoiceLine);
