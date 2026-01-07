-- CREATE DATABASE p1_retail_db;

-- USE p1_retail_db;

-- DROP TABLE IF EXISTS retail_sales;

/*
CREATE TABLE retail_sales 
(
	transactions_id	INT PRIMARY KEY, 
	sale_date DATE,
	sale_time TIME, 
	customer_id	INT,
	gender	VARCHAR (10),
	age	INT,
	category VARCHAR(35),
	quantity	INT, 
	price_per_unit FLOAT,
	cogs FLOAT,
	total_sale FLOAT
);
*/

USE p1_retail_db;

SELECT * FROM retail_sales;  

-- Checking for the data types in the table
SELECT 
    COLUMN_NAME, 
    DATA_TYPE
FROM 
    INFORMATION_SCHEMA.COLUMNS
WHERE 
    TABLE_NAME = 'retail_sales';

-- Checking for Missing Data 
SELECT * 
FROM retail_sales
WHERE 
	transactions_id IS NULL
	OR sale_date IS NULL
	OR sale_time IS NULL
	OR customer_id IS NULL
	OR gender IS NULL
	OR age IS NULL
	OR category IS NULL
	OR quantity IS NULL
	OR price_per_unit IS NULL
	OR cogs IS NULL
	OR total_sale IS NULL;

SELECT * 
FROM retail_sales
WHERE 
	transactions_id IS NULL
	OR age IS NULL
	OR quantity IS NULL
	OR price_per_unit IS NULL
	OR cogs IS NULL
	OR total_sale IS NULL;

-- How many nulls in the dataset?
SELECT COUNT(*) AS No_of_NULLS
FROM retail_sales
WHERE 
	transactions_id IS NULL
	OR sale_date IS NULL
	OR sale_time IS NULL
	OR customer_id IS NULL
	OR gender IS NULL
	OR age IS NULL
	OR category IS NULL
	OR quantity IS NULL
	OR price_per_unit IS NULL
	OR cogs IS NULL
	OR total_sale IS NULL;

-- Counting the data in the table. 
SELECT COUNT(*) AS Count
FROM retail_sales; -- b/f drop 2000, a/f drop 1997

			/* ----- Data Cleaning ----- */

-- Nulls in quantity, price_per_unit, cogs and total_sale
SELECT * 
FROM retail_sales
WHERE 
	transactions_id IS NULL
	OR sale_date IS NULL
	OR sale_time IS NULL
	OR gender IS NULL
	OR category IS NULL
	OR quantity IS NULL
	OR cogs IS NULL
	OR total_sale IS NULL;

-- Treating NULLS by dropping those 3 rows
DELETE FROM retail_sales
WHERE 
	transactions_id IS NULL
	OR sale_date IS NULL
	OR sale_time IS NULL
	OR gender IS NULL
	OR category IS NULL
	OR quantity IS NULL
	OR cogs IS NULL
	OR total_sale IS NULL;

			/* ----- Data Exploration ----- */

-- How many Sales are done?
SELECT COUNT(*) as total_sale
FROM retail_sales

-- How many Customers are there?
SELECT COUNT(DISTINCT(customer_id)) AS no_of_customers 
FROM retail_sales

-- How many different Categories are there?
SELECT COUNT(DISTINCT(category)) AS categories 
FROM retail_sales

-- Which all are the different Categories?
SELECT DISTINCT(category)
FROM retail_sales

			/* ----- Data Analysis / Key Business Problems ----- */

-- 1. Retrieve all columns for sales made on '2022-11-05'
SELECT * 
FROM retail_sales 
WHERE sale_date = '2022-11-05';

-- 2. Retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-22
SELECT * 
FROM retail_sales 
WHERE category = 'Clothing' 
	AND quantity >= 4
	AND sale_date BETWEEN '2022-11-01' AND '2022-11-30';

	-- OR 

SELECT * 
FROM retail_sales 
WHERE category = 'Clothing' 
	AND quantity >= 4
	AND FORMAT(sale_date, 'yyyy-MM') = '2022-11'; -- TO_CHAR in case of postgreSQL

-- 3. Calculate the total sales (total_sale) for each category
SELECT 
	category, 
	SUM(total_sale) AS total_sales, 
	COUNT(*) AS total_orders
FROM retail_sales 
GROUP BY category;

-- 4. Find the average age of customers who purchased items from the 'Beauty' Category
SELECT 
	category, 
	AVG(age) AS avg_age
FROM retail_sales
WHERE category = 'Beauty'
GROUP BY category;

	-- OR 

SELECT 
	ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';

-- 5. Transactions where the total-sale is greater than 1000
SELECT * 
FROM retail_sales 
WHERE total_sale > 1000;

-- 6. Find the total number of transactions (transaction_id) made by each gender in each category
SELECT 
	category, 
	gender, 
	COUNT(transactions_id) AS num_transactions 
FROM retail_sales
GROUP BY category, gender;

-- 7. Calculate the average sale for each month. Find out best selling month in each year
SELECT 
	YEAR(sale_date) AS years, 
	MONTH(sale_date) AS months, 
	ROUND(AVG(total_sale), 2) AS avg_sale 
FROM retail_sales 
GROUP BY 
	YEAR(sale_date), 
	MONTH(sale_date)
ORDER BY 
	years, 
	months;

	-- best selling month in each year
SELECT 
	years, 
	months, 
	avg_sale 
FROM (
	SELECT 
		YEAR(sale_date) AS years, 
		MONTH(sale_date) AS months, 
		ROUND(AVG(total_sale), 2) AS avg_sale,
		RANK() OVER (PARTITION BY YEAR(sale_date) ORDER BY AVG(total_sale) DESC) AS rnk
	FROM retail_sales 
	GROUP BY 
		YEAR(sale_date), 
		MONTH(sale_date)
) AS tab
WHERE rnk = 1

	-- OR 

SELECT 
	years,
	months,
	avg_sale
FROM (
	SELECT 
		YEAR(sale_date) AS years, 
		MONTH(sale_date) AS months, 
		ROUND(AVG(total_sale), 2) AS avg_sale,
		RANK() OVER(PARTITION BY YEAR(sale_date) ORDER BY ROUND(AVG(total_sale), 2) DESC) AS rnk
	FROM retail_sales 
	GROUP BY 
		YEAR(sale_date), 
		MONTH(sale_date)
) AS t1
WHERE rnk = 1;

-- 8. Find the top 5 customers based on the highest total sales
SELECT TOP 5 
	customer_id, 
	SUM(total_sale) as total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY 
	SUM(total_sale) DESC;

-- 9. Find the number of unique customers who purchased items from each category
SELECT 
	category, 
	COUNT(DISTINCT(customer_id)) AS num_cust
FROM retail_sales
GROUP BY category

-- 10. Create each shift and number of orders (Morning <=12, Afternoon between 12 & 17, Evening > 17)
SELECT 
	CASE 
		WHEN DATEPART(HOUR, sale_time) <= 12 THEN 'Morning'
		WHEN DATEPART(HOUR, sale_time) BETWEEN 13 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END AS shifts,
	COUNT(transactions_id) as num_orders
FROM retail_sales
GROUP BY 
	CASE 
		WHEN DATEPART(HOUR, sale_time) <= 12 THEN 'Morning'
		WHEN DATEPART(HOUR, sale_time) BETWEEN 13 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END;

	-- OR

SELECT shifts, COUNT(transactions_id) AS tot_orders
FROM (
	SELECT *,
		CASE
			WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
			WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
			ELSE 'Evening'
		END AS shifts
	FROM retail_sales
) AS Tab 
GROUP BY shifts

 -- OR Using CTE

WITH hourly_sale
AS
(
	SELECT *,  
		CASE
			WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
			WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
			ELSE 'Evening'
		END AS shifts
	FROM retail_sales
) 
SELECT 
	shifts,
	COUNT(transactions_id) AS tot_orders 
FROM hourly_sale
GROUP BY shifts