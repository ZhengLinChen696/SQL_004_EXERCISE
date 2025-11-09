SELECT * 
FROM sql_inventory.products
WHERE unit_price > (
	SELECT unit_price
    FROM sql_inventory.products
    WHERE product_id = 3
)
;

SELECT * 
FROM sql_hr.employees
WHERE salary > (
	SELECT AVG(salary)
    FROM sql_hr.employees
)
;

-- the in operator
SELECT *
FROM sql_store.products
WHERE product_id NOT IN (
	SELECT DISTINCT product_id
	FROM sql_store.order_items
)
;


SELECT *
FROM sql_invoicing.clients
WHERE client_id NOT IN (
	SELECT DISTINCT client_id
	FROM sql_invoicing.invoices
)
;


-- subqueries vs joins
SELECT *
FROM sql_invoicing.clients
WHERE client_id NOT IN (
	SELECT DISTINCT client_id
	FROM sql_invoicing.invoices
)
;

SELECT *
FROM sql_invoicing.clients
LEFT JOIN sql_invoicing.invoices USING (client_id)
WHERE invoice_id IS NULL
;


SELECT *
FROM sql_store.customers c
WHERE c.customer_id IN (
	SELECT DISTINCT o.customer_id
	FROM sql_store.orders o
	WHERE o.order_id IN (
		SELECT DISTINCT oi.order_id
		FROM sql_store.order_items oi
		WHERE oi.product_id = 3 
    )
)
ORDER BY customer_id 
;


SELECT *
FROM sql_store.customers c
WHERE c.customer_id IN (
	SELECT DISTINCT o.customer_id
	FROM sql_store.order_items oi
    JOIN sql_store.orders o USING (order_id)
    WHERE oi.product_id = 3 
    )
ORDER BY customer_id 
;


SELECT DISTINCT c.customer_id, c.first_name, c.last_name
FROM sql_store.customers c
JOIN sql_store.orders o USING (customer_id)
JOIN sql_store.order_items oi USING (order_id)
WHERE oi.product_id = 3
ORDER BY customer_id 
;

-- the all keyword
SELECT *
FROM sql_invoicing.invoices
WHERE invoice_total > (
	SELECT MAX(invoice_total) 
	FROM sql_invoicing.invoices
	WHERE client_id = 3
)
;

SELECT *
FROM sql_invoicing.invoices
WHERE invoice_total > ALL (
	SELECT invoice_total
	FROM sql_invoicing.invoices
	WHERE client_id = 3
)
;

-- the any keyword
SELECT * 
FROM sql_invoicing.clients
WHERE client_id IN (
	SELECT client_id
	FROM sql_invoicing.invoices
	GROUP BY client_id
	HAVING COUNT(*) >= 2
)
;

SELECT * 
FROM sql_invoicing.clients
WHERE client_id = ANY (
	SELECT client_id
	FROM sql_invoicing.invoices
	GROUP BY client_id
	HAVING COUNT(*) >= 2
)
;

-- correlated subqueries
SELECT employee_id
FROM sql_hr.employees e
WHERE salary > (
	SELECT AVG(salary)
	FROM sql_hr.employees
	WHERE office_id = e.office_id
) 
;

SELECT invoice_total
FROM sql_invoicing.invoices inv
WHERE invoice_total > (
	SELECT AVG(invoice_total)
	FROM sql_invoicing.invoices
	WHERE client_id = inv.client_id
) 
;


-- the exists operator
-- solution 1 using join
SELECT DISTINCT client_id
FROM sql_invoicing.clients
JOIN sql_invoicing.invoices USING (client_id)
;

-- solution 2 using where
SELECT client_id
FROM sql_invoicing.clients
WHERE client_id IN (
	SELECT DISTINCT client_id
	FROM sql_invoicing.invoices
)
;

-- solution 3 using exists
SELECT client_id
FROM sql_invoicing.clients cl
WHERE EXISTS (
	SELECT DISTINCT client_id
	FROM sql_invoicing.invoices
	WHERE client_id = cl.client_id
)
;

-- solution 1 using join
SELECT product_id
FROM sql_store.products
LEFT JOIN sql_store.order_items USING (product_id)
WHERE order_id IS NULL
;

-- solution 2 using where
SELECT product_id
FROM sql_store.products
WHERE product_id NOT IN (
	SELECT DISTINCT product_id
	FROM sql_store.order_items
)
;


-- solution 3 using not exists
SELECT product_id
FROM sql_store.products P
WHERE NOT EXISTS (
	SELECT DISTINCT product_id
	FROM sql_store.order_items
	WHERE product_id = p.product_id
)
;


-- subqueries in the select clause
SELECT 
	invoice_id, 
	invoice_total,
    (SELECT AVG(invoice_total) FROM sql_invoicing.invoices) AS invoice_average,
	invoice_total - (SELECT invoice_average) AS difference
FROM sql_invoicing.invoices
;


SELECT 
	cl.client_id, 
    cl.name, 
    SUM(invoice_total) AS total_sales,
	(SELECT AVG(invoice_total) FROM sql_invoicing.invoices) AS average,
    SUM(invoice_total) -  (SELECT average) AS difference
FROM sql_invoicing.invoices inv
RIGHT JOIN sql_invoicing.clients cl USING (client_id)
GROUP BY cl.client_id
;


SELECT 
	c.client_id, 
    c.name, 
    (SELECT SUM(invoice_total) FROM sql_invoicing.invoices WHERE client_id = c.client_id) AS total_sales,
	(SELECT AVG(invoice_total) FROM sql_invoicing.invoices) AS average,
    (SELECT total_sales - average) AS difference
FROM sql_invoicing.clients c 
;


-- subqueries in the from clause
SELECT *
FROM (
	SELECT 
		c.client_id, 
		c.name, 
		(SELECT SUM(invoice_total) FROM sql_invoicing.invoices WHERE client_id = c.client_id) AS total_sales,
		(SELECT AVG(invoice_total) FROM sql_invoicing.invoices) AS average,
		(SELECT total_sales - average) AS difference
	FROM sql_invoicing.clients c
) AS sales_summary
WHERE total_sales IS NOT NULL
;


-- numeric functions
SELECT ROUND(5.73);
SELECT ROUND(5.3);
SELECT ROUND(5.73, 1);
SELECT ROUND(5.7345, 2);
SELECT TRUNCATE(5.7345, 2);
SELECT CEILING(5.7);
SELECT CEILING(5.2);
SELECT FLOOR(5.2);
SELECT ABS(5.2);
SELECT ABS(-5.2);
SELECT RAND();

-- STRING functions
SELECT LENGTH('sky');
SELECT UPPER('sky');
SELECT LOWER('Sky');
SELECT LTRIM('  Sky');
SELECT RTRIM('Sky   ');
SELECT TRIM('   Sky   ');
SELECT LEFT('kindergarden',4);
SELECT RIGHT('kindergarden',6);
SELECT SUBSTRING('kindergarden',3);
SELECT SUBSTRING('kindergarden',3,5);
SELECT LOCATE('n','kindergarden');
SELECT LOCATE('q','kindergarden');
SELECT LOCATE('garden','kindergarden');
SELECT REPLACE('kindergarten', 'garten', 'garden');
SELECT CONCAT('kindergarten', 'garten');

SELECT CONCAT(first_name, ' ', last_name) AS full_name
FROM sql_store.customers
;


-- data functions
SELECT NOW();
SELECT CURDATE();
SELECT CURTIME();
SELECT YEAR(NOW());
SELECT MONTH(NOW());
SELECT DAY(NOW());
SELECT HOUR(NOW());
SELECT MINUTE(NOW());
SELECT SECOND(NOW());
SELECT DAYNAME(NOW());
SELECT MONTHNAME(NOW());
SELECT EXTRACT(YEAR FROM NOW());


SELECT * 
FROM sql_store.orders
WHERE YEAR(order_date) = YEAR('2019-01-01');


-- formatting datas and times
SELECT DATE_FORMAT(NOW(), '%y');
SELECT DATE_FORMAT(NOW(), '%Y');
SELECT DATE_FORMAT(NOW(), '%m %Y');
SELECT DATE_FORMAT(NOW(), '%M %Y');
SELECT DATE_FORMAT(NOW(), '%d %M %Y');
SELECT DATE_FORMAT(NOW(), '%D %M %Y');

SELECT TIME_FORMAT(NOW(), '%H: %i');
SELECT TIME_FORMAT(NOW(), '%H: %i %p');


-- calculating datas and times
SELECT DATE_ADD(NOW(), INTERVAL 1 DAY);
SELECT DATE_ADD(NOW(), INTERVAL 1 YEAR);
SELECT DATE_ADD(NOW(), INTERVAL -1 YEAR);
SELECT DATE_SUB(NOW(), INTERVAL 1 YEAR);
SELECT DATEDIFF('2019-01-05', '2019-01-01');
SELECT DATEDIFF('2019-01-05 09:00', '2019-01-01 17:00');
SELECT DATEDIFF('2019-01-01 17:00', '2019-01-05 09:00');
SELECT TIME_TO_SEC('09:00');
SELECT TIME_TO_SEC('09:00') - TIME_TO_SEC('09:02');
SELECT TIME_TO_SEC('09:02') - TIME_TO_SEC('09:00');


-- the ifnull and coalesce functions
SELECT 
	order_id, 
    IFNULL(shipper_id, 'NOT ASSIGNED') AS SHIPPER
FROM sql_store.orders
;

SELECT 
	order_id, 
    COALESCE(shipper_id, comments, 'NOT ASSIGNED') AS SHIPPER
FROM sql_store.orders
;


SELECT 
	CONCAT(first_name, ' ', last_name) AS customer,
    IFNULL(phone, 'Unknown') AS phone
FROM sql_store.customers
;


SELECT 
	CONCAT(first_name, ' ', last_name) AS customer,
    COALESCE(phone, 'Unknown') AS phone
FROM sql_store.customers
;


-- the if functions
SELECT 
	order_id, 
    order_date,
    IF(
		YEAR(order_date) = YEAR('2018-01-01'),
		'ACTIVE',
        'ARCHIVED') AS STATUS
FROM sql_store.orders;


SELECT 
	p.product_id, 
    p.name,
	COUNT(*) AS orders,
	IF(COUNT(*) = 1, 'ONCE', 'MANY TIMES') AS FREQUENCY
FROM sql_store.products p
JOIN sql_store.order_items oi USING (product_id)
GROUP BY p.product_id, p.name
;


-- the case functions
SELECT 
	order_id, 
    CASE 
		WHEN YEAR(order_date) = YEAR('2019-01-01') THEN 'ACTIVE'
        WHEN YEAR(order_date) = YEAR('2019-01-01') - 1 THEN 'LAST YEAR'
        WHEN YEAR(order_date) < YEAR('2019-01-01') - 1 THEN 'ARCHIVED'
        ELSE 'FUTURE'
	END AS status
FROM sql_store.orders;


SELECT 
	CONCAT(first_name, ' ', last_name) AS customer,
    points,
    CASE 
		WHEN points > 3000 THEN 'GOLD'
        WHEN points BETWEEN 2000 AND 3000 THEN 'SILVER'
        ELSE 'BRONZE'
	END AS category
FROM sql_store.customers
ORDER BY points DESC
;


-- creating views

CREATE VIEW sales_by_client AS 
SELECT 
	c.client_id,
    c.name,
    SUM(invoice_total) AS total_sales
FROM sql_invoicing.clients c
JOIN sql_invoicing.invoices i USING (client_id)
GROUP BY client_id, c.name
;


SELECT * 
FROM sql_invoicing.sales_by_client
WHERE total_sales > 500
ORDER BY total_sales DESC
;


SELECT * 
FROM sql_invoicing.sales_by_client
JOIN sql_invoicing.clients USING (client_id)
;



-- DROP VIEW balance_by_client;

CREATE VIEW balance_by_client AS 
SELECT 
	c.client_id, 
    c.name, 
    SUM(invoice_total - payment_total) AS balance
FROM sql_invoicing.clients c
JOIN sql_invoicing.invoices i USING (client_id)
GROUP BY c.client_id, c.name
ORDER BY balance
;


-- ALTERING OR DROPPING VIEWS

DROP VIEW sales_by_client;


CREATE OR REPLACE VIEW sales_by_client AS 
SELECT 
	c.client_id,
    c.name,
    SUM(invoice_total) AS total_sales
FROM sql_invoicing.clients c
JOIN sql_invoicing.invoices i USING (client_id)
GROUP BY client_id, c.name
;

-- UPDATABLE VIEWS
-- if the view does not have
-- DISTINCT, AGGREAGTE FUNCTIONS (MIN, MAX, SUM)
-- GROUP BY/HAVING, UNION

CREATE OR REPLACE VIEW invoices_with_balance AS 
SELECT
	invoice_id,
    number,
    client_id,
    invoice_total,
    payment_total,
    invoice_total - payment_total AS balance,
    invoice_date,
    due_date,
    payment_date
FROM sql_invoicing.invoices
WHERE (invoice_total - payment_total) > 0;

DELETE FROM sql_invoicing.invoices_with_balance
WHERE invoice_id = 1
;

UPDATE sql_invoicing.invoices_with_balance
SET due_date = DATE_ADD(due_date, INTERVAL 2 DAY)
WHERE invoice_id = 2
;


-- the with option check clause
--  after excuse below code, the invoice 2 disappeared.
UPDATE sql_invoicing.invoices_with_balance
SET payment_total = invoice_total
WHERE invoice_id = 2
;


CREATE OR REPLACE VIEW invoices_with_balance AS 
SELECT
	invoice_id,
    number,
    client_id,
    invoice_total,
    payment_total,
    invoice_total - payment_total AS balance,
    invoice_date,
    due_date,
    payment_date
FROM sql_invoicing.invoices
WHERE (invoice_total - payment_total) > 0
WITH CHECK OPTION
;


-- we can not excuse below code because of the 'WITH CHECK OPTION' clause
-- prevent us from deleting invoice_id = 3
UPDATE sql_invoicing.invoices_with_balance
SET payment_total = invoice_total
WHERE invoice_id = 3
;





































