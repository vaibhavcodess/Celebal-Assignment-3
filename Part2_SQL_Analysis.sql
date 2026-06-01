ASSIGNMENT 3 - PART 2
SQL Analysis using Subqueries, CTEs & Window Functions


1. Orders with Sales Greater than Average Sales
(Subquery)


SELECT *
FROM orders
WHERE Sales >
(
    SELECT AVG(Sales)
    FROM orders
);

2. Highest Sales Order for Each Customer
(Subquery)

SELECT o.*
FROM orders o
WHERE Sales =
(
    SELECT MAX(o2.Sales)
    FROM orders o2
    WHERE o2.`Customer ID` = o.`Customer ID`
);

3. Total Sales for Each Customer
   (CTE)

WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT *
FROM customer_sales
ORDER BY total_sales DESC;


4. Customers with Above Average Total Sales
   (CTE + Subquery)

WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT *
FROM customer_sales
WHERE total_sales >
(
    SELECT AVG(total_sales)
    FROM customer_sales
);


5. Rank Customers Based on Total Sales
   (Window Function)

WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT
    `Customer ID`,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS customer_rank
FROM customer_sales;


6. Assign Row Numbers to Orders
   Within Each Customer
   (PARTITION BY)

SELECT
    `Customer ID`,
    `Order ID`,
    Sales,
    ROW_NUMBER() OVER (
        PARTITION BY `Customer ID`
        ORDER BY Sales DESC
    ) AS order_row_num
FROM orders;


7. Top 3 Customers by Total Sales
   (Window Function)


WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT *
FROM (
    SELECT
        `Customer ID`,
        total_sales,
        RANK() OVER (ORDER BY total_sales DESC) AS customer_rank
    FROM customer_sales
) ranked_customers
WHERE customer_rank <= 3;

8. Final Query
   JOIN + CTE + Window Function

WITH customer_sales AS (
    SELECT
        o.`Customer ID`,
        SUM(o.Sales) AS total_sales
    FROM orders o
    GROUP BY o.`Customer ID`
)
SELECT
    c.`Customer ID`,
    c.`Customer Name`,
    cs.total_sales,
    RANK() OVER (ORDER BY cs.total_sales DESC) AS customer_rank
FROM customers c
JOIN customer_sales cs
    ON c.`Customer ID` = cs.`Customer ID`
ORDER BY customer_rank;


 MINI PROJECT - CUSTOMER SALES INSIGHTS


 Top 5 Customers 

WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT
    `Customer ID`,
    total_sales
FROM customer_sales
ORDER BY total_sales DESC
LIMIT 5;


/* Bottom 5 Customers */

WITH customer_sales AS (
    SELECT
        `Customer ID`,
        SUM(Sales) AS total_sales
    FROM orders
    GROUP BY `Customer ID`
)
SELECT
    `Customer ID`,
    total_sales
FROM customer_sales
ORDER BY total_sales ASC
LIMIT 5;

 Customers with Only One Order 

SELECT *
FROM customers
WHERE `Customer ID` IN (
    SELECT `Customer ID`
    FROM orders
    GROUP BY `Customer ID`
    HAVING COUNT(DISTINCT `Order ID`) = 1
);

 Customers with Above Average Sales

SELECT
    `Customer ID`,
    SUM(Sales) AS total_sales
FROM orders
GROUP BY `Customer ID`
HAVING SUM(Sales) >
(
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(Sales) AS customer_total
        FROM orders
        GROUP BY `Customer ID`
    ) avg_sales
);

 Highest Order Value Per Customer

SELECT
    `Customer ID`,
    MAX(Sales) AS highest_order_value
FROM orders
GROUP BY `Customer ID`;