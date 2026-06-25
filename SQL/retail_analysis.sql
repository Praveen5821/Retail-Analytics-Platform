DROP TABLE retail_sales;
CREATE TABLE retail_sales (
    row_id INT,
    order_id VARCHAR(50),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(50),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code FLOAT,
    region VARCHAR(50),
    product_id VARCHAR(50),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name TEXT,
    sales NUMERIC,
    quantity NUMERIC,
    discount NUMERIC,
    profit NUMERIC
);

SELECT * FROM retail_sales;

--Total Revenue ,profit ,customers and orders generated
SELECT ROUND(SUM(sales),2) AS total_revenue ,
       ROUND(SUM(profit),2) AS total_profit ,
	   COUNT(DISTINCT customer_id) AS total_customers,
	   COUNT(DISTINCT order_id) AS total_orders FROM retail_sales;
	   
--Average Order Value
SELECT ROUND(SUM(sales)/COUNT(DISTINCT order_id),2) AS avg_order_value FROM retail_sales;

--Top 10 Products by Sales
SELECT product_name ,ROUND(SUM(sales),2) AS revenue FROM retail_sales
GROUP BY product_name
ORDER BY revenue DESC
LIMIT 10;

--Top 10 product by profit
SELECT product_name ,ROUND(SUM(profit),2) AS profit FROM retail_sales
GROUP BY product_name
ORDER BY profit DESC
LIMIT 10;

--Sales by catagory
SELECT category,ROUND(SUM(sales),2) AS sales FROM retail_sales
GROUP BY category
ORDER BY sales DESC;

--Profit by catagory
SELECT category, ROUND(SUM(profit),2) AS profit FROM retail_sales
GROUP BY category
ORDER BY profit DESC;

--Top 10 Customers by Revenue
SELECT customer_name, ROUND(SUM(sales),2) revenue FROM retail_sales
GROUP BY customer_name
ORDER BY revenue DESC
LIMIT 10;

--Top 10 Customers by Profit
SELECT customer_name, ROUND(SUM(profit),2) profit FROM retail_sales
GROUP BY customer_name
ORDER BY profit DESC
LIMIT 10;

--Segment Wise Revenue
SELECT segment,ROUND(SUM(sales),2) revenue FROM retail_sales
GROUP BY segment;

--Segment Wise Profit
SELECT segment,ROUND(SUM(profit),2) profit FROM retail_sales
GROUP BY segment;

--Top 10 States by Sales
SELECT state, ROUND(SUM(sales),2) revenue FROM retail_sales
GROUP BY state
ORDER BY revenue DESC
LIMIT 10;

--Top 10 Cities by Sales
SELECT city, ROUND(SUM(sales),2) revenue FROM retail_sales
GROUP BY city
ORDER BY revenue DESC
LIMIT 10;

--Monthly Sales Trend
SELECT DATE_TRUNC('month',order_date)::date AS month,ROUND(SUM(sales),2) sales FROM retail_sales
GROUP BY month
ORDER BY month;

--Best Sales Month
SELECT DATE_TRUNC('month',order_date)::date AS month,ROUND(SUM(sales),2) sales FROM retail_sales
GROUP BY month
ORDER BY sales DESC
LIMIT 1;

--Top Product in Each Category
WITH top_product AS (
SELECT category ,product_name , sum(sales) AS sales , ROW_NUMBER() OVER(PARTITION BY category ORDER BY sum(sales) DESC) AS rn FROM retail_sales
GROUP BY category,product_name
)
SELECT * FROM top_product
WHERE rn=1;

--Running Revenue
WITH monthly_sales AS(
SELECT DATE_TRUNC('month',order_date)::date AS month, SUM(sales) AS sales FROM retail_sales
GROUP BY month
)
SELECT *,SUM(sales) OVER(ORDER BY month) running_revenue
FROM monthly_sales;

--Category Profit Contribution %
SELECT category, ROUND( 100*SUM(profit)/ SUM(SUM(profit)) OVER(),2) AS profit_percentage FROM retail_sales
GROUP BY category;

--Rank Customers by Revenue
SELECT customer_name,SUM(sales) AS revenue , RANK() OVER (ORDER BY SUM(sales) DESC) AS customer_rank FROM retail_sales
GROUP BY customer_name;

--Top 5 Customers per Region
WITH customer_rank AS (
SELECT customer_name,region, SUM(sales) AS revenue , RANK() OVER (PARTITION BY region ORDER BY SUM(sales) DESC) AS rn FROM retail_sales
GROUP BY customer_name,region
)
SELECT * FROM customer_rank
WHERE rn <=5;

--Most Profitable Sub-Category
SELECT sub_category, ROUND(SUM(profit),2) profit FROM retail_sales
GROUP BY sub_category
ORDER BY profit DESC;

--Average Shipping Days
SELECT ROUND( AVG(ship_date - order_date),2) AS avg_shipping_days
FROM retail_sales;

--Customers Spending More Than Average Customer
SELECT customer_name, SUM(sales) AS revenue FROM retail_sales
GROUP BY customer_name
HAVING SUM(sales) >( SELECT AVG(customer_sales)
   FROM(SELECT SUM(sales) AS customer_sales FROM retail_sales
   GROUP BY customer_name)t
);

--Same Customer Multiple Orders
SELECT a.customer_name, a.order_id, b.order_id FROM retail_sales a JOIN retail_sales b
ON a.customer_id = b.customer_id
AND a.order_id < b.order_id;

--Profit Status
SELECT product_name, profit,
CASE
    WHEN profit > 100 THEN 'High Profit'
    WHEN profit > 0 THEN 'Profit'
    ELSE 'Loss'
END AS status
FROM retail_sales;

--Top 3 product per category
WITH ranked_products AS(
SELECT category, product_name,ROUND(SUM(sales),2) AS sales,ROW_NUMBER() OVER(PARTITION BY category ORDER BY SUM(sales) DESC) rn FROM retail_sales
GROUP BY category,product_name
)
SELECT *
FROM ranked_products
WHERE rn <= 3;

-- Creating Customer and Order tables from retail_sales to improve data organization and perform JOIN operations efficiently
CREATE TABLE customers AS
SELECT DISTINCT
    customer_id,
    customer_name,
    segment,
    country,
    city,
    state,
    region
FROM retail_sales;

CREATE TABLE orders AS
SELECT
    order_id,
    order_date,
    ship_date,
    ship_mode,
    customer_id,
    product_id,
    category,
    sub_category,
    product_name,
    sales,
    quantity,
    discount,
    profit
FROM retail_sales;

SELECT * FROM customers;
SELECT * FROM orders;

--Customer Name, Product Name and Sales
SELECT c.customer_name, o.product_name, o.sales
FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id;

--Customers Generating More Than 10000 Revenue
SELECT c.customer_name, SUM(o.sales)AS revenue FROM orders o JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING SUM(o.sales) > 10000
ORDER BY revenue DESC;

--Top Revenue Customer in Each Region
WITH customer_sales AS(
SELECT c.region,c.customer_name,SUM(o.sales) revenue,ROW_NUMBER() OVER(PARTITION BY c.region ORDER BY SUM(o.sales) DESC) rn
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.region,c.customer_name
)
SELECT *
FROM customer_sales
WHERE rn = 1;

--Rank Customers by Revenue
SELECT c.customer_name, SUM(o.sales) revenue, RANK() OVER(ORDER BY SUM(o.sales) DESC) customer_rank
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name;

--Customer Classification
SELECT c.customer_name,SUM(o.sales) revenue,
CASE WHEN SUM(o.sales) > 10000 THEN 'Premium'
     WHEN SUM(o.sales) > 5000 THEN 'Gold'
     ELSE 'Regular'
     END AS customer_type
FROM orders o JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name;

--Repeated Customers
SELECT c.customer_name, COUNT(DISTINCT o.order_id) total_orders FROM orders o JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_name
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC;

--Average Order Value by Segment
SELECT c.segment, ROUND( SUM(o.sales) /COUNT(DISTINCT o.order_id), 2) avg_order_value FROM orders o
JOIN customers c
ON o.customer_id = c.customer_id
GROUP BY c.segment;












