SELECT * FROM swiggy_data

--Data Validation & Cleaning
--Null Check
SELECT
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_state,
	SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
	SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
	SUM(CASE WHEN Restaurant_Name IS NULL THEN 1 ELSE 0 END) AS null_restaurant,
	SUM(CASE WHEN Location IS NULL THEN 1 ELSE 0 END) AS null_location,
	SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS null_category,
	SUM(CASE WHEN Dish_Name IS NULL THEN 1 ELSE 0 END) AS null_dish,
	SUM(CASE WHEN Price_INR IS NULL THEN 1 ELSE 0 END) AS null_price,
	SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
	SUM(CASE WHEN Rating_Count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;


--Blank or Empty Strings
SELECT * 
FROM swiggy_data
WHERE
State = '' OR City =  '' OR Restaurant_Name = '' OR Location = '' OR Category = '' OR Dish_Name = '';


--Duplication Detection
SELECT 
State, City, Order_Date, Restaurant_Name, Location, Category,
Dish_Name, Price_INR, Rating, Rating_Count, COUNT(*) AS CNT
FROM swiggy_data
GROUP BY 
State, City, Order_Date, Restaurant_Name, Location, Category,
Dish_Name, Price_INR, Rating, Rating_Count
HAVING COUNT(*) > 1;


--Delete Duplication
WITH CTE AS (
SELECT *,
	ROW_NUMBER() OVER(
			PARTITION BY State, City, Order_Date, Restaurant_Name, Location, Category,
Dish_Name, Price_INR, Rating, Rating_Count
			ORDER BY (SELECT NULL)
	 ) AS rn
FROM swiggy_data
)
DELETE FROM CTE WHERE rn > 1;




--CREATING SCHEMA
--Dimension Table

--Date Table
CREATE TABLE dim_date (
	date_id INT IDENTITY(1,1) PRIMARY KEY,
	Full_Date DATE,
	YEAR INT,
	MONTH INT,
	Month_name VARCHAR(20),
	Quarter INT,
	Day INT,
	Week INT
	);

SELECT * FROM dim_date;

--Dim_location
CREATE TABLE dim_location (
	location_id INT IDENTITY(1,1) PRIMARY KEY,
	state VARCHAR(100),
	City VARCHAR(100),
	Location VARCHAR(200)
	);

--Dim_restaurant
CREATE TABLE dim_restaurant (
	restaurant_id INT IDENTITY(1,1) PRIMARY KEY,
	Restaurant_Name VARCHAR(100),
	);

--Dim_category
CREATE TABLE dim_category (
	category_id INT IDENTITY(1,1) PRIMARY KEY,
	Category VARCHAR(200)
	);

--Dim_dish
CREATE TABLE dim_dish (
	dish_id INT IDENTITY(1,1) PRIMARY KEY,
	Dish_name VARCHAR(200)
	);


SELECT * FROM swiggy_data



--Fact Table
CREATE TABLE fact_swiggy_orders (
	order_id INT IDENTITY(1,1) PRIMARY KEY,
	
	date_id INT,
	Price_INR DECIMAL(10,2),
	Rating DECIMAL(4,2),
	Rating_Count INT,
	
	location_id INT,
	restaurant_id INT,
	category_id INT,
	dish_id INT,
	
	FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
	FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
	FOREIGN KEY (restaurant_id) REFERENCES dim_resTaurant(restaurant_id),
	FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
	FOREIGN KEY (dish_id) REFERENCES dim_dish(dish_id)
);

SELECT * FROM fact_swiggy_orders;


--INSERT DATA IN TABLES
--Dim_date
INSERT INTO dim_date(Full_Date, YEAR, MONTH, Month_name, Quarter, Day, Week)
SELECT DISTINCT
	Order_Date,
	YEAR(Order_Date),
	MONTH(Order_Date),
	DATENAME(MONTH, Order_Date),
	DATEPART(QUARTER, Order_Date),
	DAY(Order_Date),
	DATEPART(WEEK, Order_Date)
FROM swiggy_data
WHERE Order_Date IS NOT NULL;

SELECT * FROM dim_date;

--Dim_location
INSERT INTO dim_location(State, City, Location)
SELECT DISTINCT
	State,
	City,
	Location
FROM swiggy_data;

SELECT * FROM dim_location;

--Dim_restaurant
INSERT INTO dim_restaurant(Restaurant_Name)
SELECT DISTINCT
	Restaurant_Name
FROM swiggy_data;

SELECT * FROM dim_restaurant;

--Dim_category
INSERT INTO dim_category(Category)
SELECT DISTINCT
	Category
FROM swiggy_data;

SELECT * FROM dim_category;

--Dim_dish
INSERT INTO dim_dish(Dish_name)
SELECT DISTINCT
	Dish_Name
FROM swiggy_data;

SELECT * FROM dim_dish;


--Fact Table
INSERT  INTO fact_swiggy_orders
(
	date_id,
	Price_INR,
	Rating,
	Rating_Count,
	location_id,
	restaurant_id,
	category_id,
	dish_id
)
SELECT
	dd.date_id,
	s.Price_INR,
	s.Rating,
	s.RatIng_Count,

	dl.location_id,
	dr.restaurant_id,
	dc.category_id,
	dsh.dish_id
FROM swiggy_data s

JOIN dim_date dd
	ON dd.Full_Date = s.Order_Date

JOIN dim_location dl
	ON dl.state = s.State
	AND dl.City = s.City
	AND dl.Location = s.Location

JOIN dim_restaurant dr
	ON dr.Restaurant_Name = s.Restaurant_Name

JOIN dim_category dc
	ON dc.Category = s.Category

JOIN dim_dish dsh
	ON dsh.Dish_name = s.Dish_Name;

SELECT * FROM fact_swiggy_orders;


SELECT * FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
JOIN dim_location l ON f.location_id = l.location_id
JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
JOIN dim_category c ON f.date_id = c.category_id
JOIN dim_dish di ON f.date_id = di.dish_id;


--KPI's
--Total Orders
SELECT COUNT(*) AS Total_Orders
FROM fact_swiggy_orders;

--Total Revenue
SELECT 
FORMAT(SUM(CONVERT(FLOAT,Price_INR)) / 1000000, 'N2') + ' INR' 
AS Total_Revenue
FROM fact_swiggy_orders;

--Average Dish Price
SELECT 
FORMAT(AVG(CONVERT(FLOAT,Price_INR)), 'N2') + ' INR' 
AS Avg_Dish_Price
FROM fact_swiggy_orders;

--Average Rating
SELECT AVG(Rating) AS Avg_Rating
FROM fact_swiggy_orders;


--Deep-Drive Business Analysis

--Monthly Order Trends
SELECT
d.year,
d.month,
d.month_name,
COUNT(*) AS Total_Orders
-- If we want total revenue here it is SUM(price_INR) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY 
d.year,
d.month, 
d.month_name
-- ORDER BY SUM(price_INR) DESC
ORDER BY COUNT(*) DESC;


--Quarterly Trend
SELECT
d.year,
d.quarter,
COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY 
d.year,
d.Quarter
ORDER BY COUNT(*) DESC;


--Yearly Trend
SELECT
d.year,
COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY 
d.year
ORDER BY COUNT(*) DESC;


--Orders by Day of Week (Mon - Sun)
SELECT
	DATENAME(WEEKDAY, d.full_date) AS day_name,
	COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
GROUP BY DATENAME(WEEKDAY, d.full_date), DATEPART(WEEKDAY, d.Full_Date)
ORDER BY DATEPART(WEEKDAY, d.full_date);


--Location-Based Analysis

--Top 10 Cities by order volume
SELECT TOP 10
l.city,
COUNT(*) AS Total_Orders
-- For Total sales SUM(PRICE_INR) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_location l 
ON F.location_id = l.location_id
GROUP BY l.City
ORDER BY COUNT(*) DESC; -- for bottom 10 change DESC to ASC


--Revenue contribution by States
SELECT
l.state,
SUM(f.Price_INR) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_location l
ON f.location_id = l.location_id
GROUP BY l.state
ORDER BY SUM(f.Price_INR) DESC;


--Food Performance

--Top 10 restaurants by orders
SELECT TOP 10
r.Restaurant_Name,
SUM(f.Price_INR) AS Total_Revenue
FROM fact_swiggy_orders f
JOIN dim_restaurant r
ON f.restaurant_id = r.restaurant_id
GROUP BY r.Restaurant_Name
ORDER BY Total_Revenue DESC;


--Top categories (Indian, Chinese, etc.)
SELECT
	c.category,
	COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_category c
ON f.category_id = c.category_id
GROUP BY c.category
ORDER BY Total_Orders DESC;


--Most Ordered dishes
SELECT TOP 10
	dis.Dish_name,
	COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_dish dis
ON f.dish_id = dis.dish_id
GROUP BY dis.Dish_name
ORDER BY Total_Orders DESC;


--Cuisine performance -> Orders + Avg Rating
SELECT
	c.category,
	COUNT(*) AS Total_Orders,
	AVG(f.Rating) AS avg_rating
FROM fact_swiggy_orders f
JOIN dim_category c
ON f.category_id = c.category_id
GROUP BY c.category
ORDER BY Total_Orders DESC;



--Customer Spending Insights Advance Practice

--Total Orders by Price Range
SELECT
	CASE
		WHEN CONVERT(FLOAT, Price_INR) < 100 THEN 'Under 100'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 100 AND 199 THEN '100 - 199'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 200 AND 299 THEN '200 - 299'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 300 AND 499 THEN '300 - 499'
		ELSE '500+'
	END AS price_range,
	COUNT(*) AS Total_Orders
FROM fact_swiggy_orders
GROUP BY 
	CASE
		WHEN CONVERT(FLOAT, Price_INR) < 100 THEN 'Under 100'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 100 AND 199 THEN '100 - 199'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 200 AND 299 THEN '200 - 299'
		WHEN CONVERT(FLOAT, Price_INR) BETWEEN 300 AND 499 THEN '300 - 499'
		ELSE '500+'
	END
ORDER BY Total_Orders DESC;


--Rating Count Distribution (1-5)
SELECT
	Rating,
	COUNT(*) AS rating_count
FROM fact_swiggy_orders
GROUP BY Rating
ORDER BY Rating;




-- DEEP-DIVE BUSINESS INSIGHTS

-- 1. Top 3 Revenue-Generating Restaurants per City (DENSE_RANK + CTE)
WITH CityRestaurantRevenue AS (
    SELECT 
        l.city,
        r.restaurant_name,
        COUNT(f.order_id) AS total_orders,
        SUM(f.price_inr) AS total_revenue,
        DENSE_RANK() OVER (PARTITION BY l.city ORDER BY SUM(f.price_inr) DESC) AS city_rank
    FROM fact_swiggy_orders f
    JOIN dim_location l ON f.location_id = l.location_id
    JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
    GROUP BY l.city, r.restaurant_name
)
SELECT 
    city, 
    restaurant_name, 
    total_orders, 
    total_revenue, 
    city_rank
FROM CityRestaurantRevenue
WHERE city_rank <= 3
ORDER BY city, city_rank;


-- 2. Month-over-Month (MoM) Revenue Growth % (LAG Window Function)
WITH MonthlySales AS (
    SELECT 
        d.year,
        d.month,
        d.month_name,
        SUM(f.price_inr) AS monthly_revenue
    FROM fact_swiggy_orders f
    JOIN dim_date d ON f.date_id = d.date_id
    GROUP BY d.year, d.month, d.month_name
)
SELECT 
    year,
    month_name,
    monthly_revenue,
    LAG(monthly_revenue) OVER (ORDER BY year, month) AS prev_month_revenue,
    CAST(
        ((monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY year, month)) * 100.0) 
        / NULLIF(LAG(monthly_revenue) OVER (ORDER BY year, month), 0) 
    AS DECIMAL(10, 2)) AS mom_growth_pct
FROM MonthlySales
ORDER BY year, month;


-- 3. Price-Tier Segmentation & Revenue Contribution (CASE WHEN + Subquery)
SELECT 
    CASE 
        WHEN price_inr < 150 THEN '1. Budget (< INR 150)'
        WHEN price_inr BETWEEN 150 AND 350 THEN '2. Mid-Range (INR 150 - 350)'
        ELSE '3. Premium (> INR 350)'
    END AS price_tier,
    COUNT(*) AS total_orders,
    SUM(price_inr) AS tier_revenue,
    CAST(
        SUM(price_inr) * 100.0 / (SELECT SUM(price_inr) FROM fact_swiggy_orders) 
    AS DECIMAL(10, 2)) AS revenue_share_pct,
    CAST(AVG(CAST(rating AS FLOAT)) AS DECIMAL(10, 2)) AS avg_customer_rating
FROM fact_swiggy_orders
GROUP BY 
    CASE 
        WHEN price_inr < 150 THEN '1. Budget (< INR 150)'
        WHEN price_inr BETWEEN 150 AND 350 THEN '2. Mid-Range (INR 150 - 350)'
        ELSE '3. Premium (> INR 350)'
    END
ORDER BY price_tier;


-- 4. "Hidden Gems": High-Rated Restaurants with Low Order Volume (HAVING + Subquery)
SELECT TOP 15
    r.restaurant_name,
    l.city,
    COUNT(*) AS order_volume,
    CAST(AVG(CAST(f.rating AS FLOAT)) AS DECIMAL(10, 2)) AS avg_rating,
    SUM(f.price_inr) AS total_revenue
FROM fact_swiggy_orders f
JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY r.restaurant_name, l.city
HAVING AVG(CAST(f.rating AS FLOAT)) >= 4.3 
   AND COUNT(*) < (
       SELECT AVG(order_cnt) 
       FROM (SELECT COUNT(*) AS order_cnt FROM fact_swiggy_orders GROUP BY restaurant_id) sub
   )
ORDER BY avg_rating DESC, total_revenue DESC;


-- 5. Category Revenue Pareto Analysis (Cumulative Running Total)
WITH CategoryRev AS (
    SELECT 
        c.category,
        SUM(f.price_inr) AS category_revenue
    FROM fact_swiggy_orders f
    JOIN dim_category c ON f.category_id = c.category_id
    GROUP BY c.category
)
SELECT 
    category,
    category_revenue,
    SUM(category_revenue) OVER (ORDER BY category_revenue DESC ROWS UNBOUNDED PRECEDING) AS running_total_revenue,
    CAST(
        SUM(category_revenue) OVER (ORDER BY category_revenue DESC ROWS UNBOUNDED PRECEDING) * 100.0 
        / SUM(category_revenue) OVER () 
    AS DECIMAL(10, 2)) AS cumulative_pct
FROM CategoryRev
ORDER BY category_revenue DESC;