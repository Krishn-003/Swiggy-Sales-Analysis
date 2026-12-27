# Swiggy Sales Analysis using SQL

## Project Overview

This project focuses on analyzing Swiggy food-order data using SQL Server. The objective is to organize raw order data into a structured database and perform business analysis to understand order trends, revenue performance, geographical patterns, and food-category performance.

The project includes data validation, data cleaning, database design using a Star Schema, and SQL-based business analysis.

## Tools & Technologies

- SQL Server
- SQL (T-SQL)
- CSV / Excel dataset
- Relational Database Design

## Dataset

The project uses a Swiggy food-order dataset containing information about:

- State, City, and Location
- Order Date
- Restaurant Name
- Food Category
- Dish Name
- Price (INR)
- Customer Rating
- Rating Count

## Project Workflow

### 1. Data Validation and Cleaning

Performed data quality checks on the raw dataset to identify potential data issues.

- Checked for NULL values across important columns.
- Identified blank or empty string values.
- Detected duplicate records using GROUP BY and HAVING.
- Used a CTE with the ROW_NUMBER() window function to identify and remove duplicate records.

### 2. Database Design – Star Schema

Designed a Star Schema to organize the data into a central fact table and five dimension tables.

**Fact Table:**
- `fact_swiggy_orders`

**Dimension Tables:**
- `dim_date`
- `dim_location`
- `dim_restaurant`
- `dim_category`
- `dim_dish`

The fact table stores order-level measures such as price, rating, and rating count, along with foreign keys connecting it to the dimension tables.

### Database Schema

The following diagram illustrates the relationships between the fact table and dimension tables.

![Swiggy Star Schema](swiggy-star-schema.png)

### 3. Data Loading

- Created the dimension and fact tables.
- Inserted distinct records into the dimension tables.
- Populated the fact table by joining the raw dataset with the dimension tables.
- Established relationships using primary and foreign keys.

### 4. Key Performance Indicators (KPIs)

Calculated the following business metrics:

| KPI | Description |
|---|---|
| Total Orders | Total number of order records |
| Total Revenue | Overall revenue generated in INR |
| Average Dish Price | Average price per order record |
| Average Rating | Average customer rating |

### 5. Business Analysis

Used SQL queries to explore different aspects of Swiggy's order data.

**Time-Based Analysis**
- Monthly order trends
- Quarterly order trends
- Yearly order trends
- Orders by day of the week

**Location-Based Analysis**
- Top 10 cities by order volume
- Revenue contribution by state

**Restaurant and Food Performance**
- Top 10 restaurants by revenue
- Most popular food categories by order volume
- Top 10 most-ordered dishes
- Category-wise order volume and average customer ratings

## SQL Concepts Used

- SELECT, WHERE, GROUP BY, ORDER BY
- Aggregate Functions: COUNT(), SUM(), AVG()
- CASE WHEN
- Common Table Expressions (CTEs)
- ROW_NUMBER()
- JOIN operations
- Primary Keys and Foreign Keys
- Data Cleaning and Duplicate Handling
- Date Functions

## Repository Contents

| File | Description |
|---|---|
| `Real-World Swiggy Sales Analysis.sql` | SQL script containing data cleaning, database creation, data loading, KPI calculations, and business analysis |
| `Business Requirements.docx` | Project requirements and planned analytical objectives |
| `Swiggy_Data.csv` | Raw dataset in CSV format |
| `swiggy_data.xlsx` | Dataset in Excel format |
| `swiggy-star-schema.png` | Database schema diagram |

## Project Objective

The project demonstrates how SQL can be used to transform raw transactional data into a structured relational database and answer business questions related to sales, order patterns, geographical performance, and food preferences.
