# 🛒 Retail Sales Analysis (SQL Server)

## 📌 Project Overview

This project focuses on analyzing retail sales data using **SQL Server**. The objective is to clean the dataset, explore key metrics, and solve real-world business questions using SQL queries. The project demonstrates strong fundamentals in **database creation, data cleaning, data exploration, and analytical querying**.

This project is ideal for showcasing SQL skills for **Data Analyst / Business Analyst** roles.

---

## 🗄️ Database & Table Setup

### Database Creation

```sql
CREATE DATABASE p1_retail_db;
USE p1_retail_db;
```

### Table Structure

```sql
CREATE TABLE retail_sales
(
    transactions_id INT PRIMARY KEY,
    sale_date DATE,
    sale_time TIME,
    customer_id INT,
    gender VARCHAR(10),
    age INT,
    category VARCHAR(35),
    quantity INT,
    price_per_unit FLOAT,
    cogs FLOAT,
    total_sale FLOAT
);
```

### Description of Columns

| Column Name     | Description                    |
| --------------- | ------------------------------ |
| transactions_id | Unique ID for each transaction |
| sale_date       | Date of sale                   |
| sale_time       | Time of sale                   |
| customer_id     | Unique customer identifier     |
| gender          | Gender of the customer         |
| age             | Age of the customer            |
| category        | Product category               |
| quantity        | Number of units sold           |
| price_per_unit  | Price per unit                 |
| cogs            | Cost of goods sold             |
| total_sale      | Total sales value              |

---

## 🧹 Data Cleaning

### Identifying NULL Values

Checked for missing values across critical columns such as:

* transaction ID
* sale date & time
* gender & category
* quantity, COGS, and total sales

```sql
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
```

### Handling Missing Data

* Found **3 records with NULL values**
* Removed those records to maintain data quality

```sql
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
```

---

## 🔍 Data Exploration

Key exploratory questions answered:

* **Total number of sales transactions**

```sql
SELECT COUNT(*) AS total_sales
FROM retail_sales;
```
* **Total number of unique customers**

```sql
SELECT COUNT(DISTINCT customer_id) AS no_of_customers
FROM retail_sales;
```
* **Number of distinct product categories**

```sql
SELECT COUNT(DISTINCT category) AS categories
FROM retail_sales;
```
* **List of available product categories**

```sql
SELECT DISTINCT category
FROM retail_sales;
```


---

## 📊 Data Analysis & Business Questions

### 1️⃣ Sales on a Specific Date

Retrieved all transactions made on **2022-11-05**.

```sql
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';
```

### 2️⃣ High-Volume Clothing Sales

Filtered **Clothing category** transactions with:

* Quantity ≥ 4
* Sales during **November 2022**

```sql
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
    AND quantity >= 4
    AND sale_date BETWEEN '2022-11-01' AND '2022-11-30';
```

### 3️⃣ Category-wise Performance

Calculated:

* Total sales per category
* Total number of orders per category

```sql
SELECT 
    category,
    SUM(total_sale) AS total_sales,
    COUNT(*) AS total_orders
FROM retail_sales
GROUP BY category;
```

### 4️⃣ Customer Demographics

Found the **average age** of customers purchasing from the **Beauty** category.

```sql
SELECT 
    ROUND(AVG(age), 2) AS avg_age
FROM retail_sales
WHERE category = 'Beauty';
```

### 5️⃣ High-Value Transactions

Identified transactions where **total sales exceeded 1000**.

```sql
SELECT *
FROM retail_sales
WHERE total_sale > 1000;
```

### 6️⃣ Gender-Based Insights

Analyzed the number of transactions:

* By **gender**
* Across **each category**

```sql
SELECT 
    category,
    gender,
    COUNT(transactions_id) AS num_transactions
FROM retail_sales
GROUP BY category, gender;
```

### 7️⃣ Best Performing Month (Year-wise)

* Calculated average monthly sales
* Identified the **best-selling month for each year** using `RANK()` window function

```sql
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
```

### 8️⃣ Top Customers

Identified the **Top 5 customers** based on highest total sales.

```sql
SELECT TOP 5 
	customer_id, 
	SUM(total_sale) as total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY 
	SUM(total_sale) DESC;
```

### 9️⃣ Customer Reach per Category

Calculated the number of **unique customers** purchasing from each category.

```sql
SELECT 
	category, 
	COUNT(DISTINCT(customer_id)) AS num_cust
FROM retail_sales
GROUP BY category;
```

### 🔟 Sales by Time of Day (Shift Analysis)

Classified sales into:

* **Morning** (Before 12 PM)
* **Afternoon** (12 PM – 5 PM)
* **Evening** (After 5 PM)

Implemented using:

* Subqueries

```sql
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
GROUP BY shifts;
```

* Common Table Expressions (CTEs)

```sql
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
GROUP BY shifts;
```

---

## 🛠️ SQL Concepts Used

* Database & table creation
* Data cleaning using `DELETE`
* Aggregate functions (`SUM`, `AVG`, `COUNT`)
* Filtering (`WHERE`, `BETWEEN`)
* Grouping & sorting
* Window functions (`RANK()`)
* Date & time functions
* CASE statements
* Subqueries & CTEs

---

## 📈 Key Insights

* Clear sales trends by **category, time, and customer demographics**
* Identification of **top customers and high-value transactions**
* Understanding **peak sales shifts** during the day
* Strong foundation for building dashboards in **Power BI / Tableau**

---

## 🚀 Future Enhancements

* Create views for recurring analysis
* Add indexes for performance optimization
* Integrate with Power BI for visualization
* Perform profitability analysis using COGS

---

## 👩‍💻 Author

**Trisa Paul**
MBA | Business Analytics & Data Analysis Enthusiast

---

⭐ *If you find this project useful, feel free to star the repository!*
