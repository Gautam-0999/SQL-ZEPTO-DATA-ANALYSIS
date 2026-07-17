-- CREATING DATABASE

drop database if exists zepto_data_analysis;
create database zepto_data_analysis;
use zepto_data_analysis;

-- CREATING TABLE 

drop table if exists zepto;
create table zepto(
    sku_id Serial PRIMARY KEY ,
    Category VARCHAR(120),
	name VARCHAR(150) NOT NULL,
	mrp numeric(8,2) ,
	discountPercent numeric(5,2) ,
	availableQuantity INT,
	discountedSellingPrice numeric(8,2),
	weightInGms INT,
	outOfStock VARCHAR(10),
	quantity INT
);
select * from zepto;
select count(*) from zepto;

-- CHECKING NULL VALUES 
SELECT * FROM zepto 
where name is null
or 
category is null
or 
mrp is null
or 
discountPercent is null
or 
availableQuantity is null
or 
discountedSellingPrice is null
or 
weightInGms is null
or 
outOfStock is null
or 
quantity is null
;

-- DIFFERENT PRODUCT CATEGORIES
SELECT DISTINCT category
from zepto 
order by category;

-- product in stock vs product out of stock 
select outofStock, count(sku_id) from zepto
group by outofStock;

-- product names present multiple times 

select name, count(sku_id) as 'Number of SKUs'
from zepto
group by name
having count(sku_id)>1
order by count(sku_id) DESC;

-- data cleaning
-- products with mrp or discounted selling price is 0 

select * from zepto 
where mrp = 0 or discountedSellingPrice=0;

SET SQL_SAFE_UPDATES = 0;

delete from zepto 
where mrp = 0 or discountedSellingPrice=0;

-- converting paise to rupee
update zepto 
set mrp=mrp/100.0,
discountedSellingPrice=discountedSellingPrice/100
;

-- BUSINESS PROBLEMS
-- Q1. Find the top 10 best-value products based on the discount percentage.

select distinct name ,mrp, discountPercent
from zepto
order by discountPercent DESC
Limit 10;

-- Q2. What are the products with High MRP but Out of Stock?
select DISTINCT name,mrp from zepto 
where outOfStock='TRUE'and mrp>150
order by mrp DESC;

-- Q3. Calculate Estimated Revenue for each Category.
select category , sum(discountedSellingPrice*availableQuantity) as total_revenue from zepto 
group by category 
order by total_revenue ;


-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
select DISTINCT name,mrp discountPercent from zepto 
where discountPercent <10 and mrp>550
order by mrp DESC;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.
select category , round(avg(discountPercent),2) AS avg_discount
from zepto 
group by category 
order by avg_discount DESC
limit 5 ;


-- Q6. Find the price per gram for products above 100g and sort by best value.
select distinct name weightInGms, discountedSellingPrice , round(discountedSellingPrice/weightInGms,2) 
as price_per_gram 
from zepto 
where weightInGms>=100
order by price_per_gram DESC;

-- Q7. Group the products into categories like Low, Medium, Bulk.
select distinct name, weightInGms ,
case when weightInGms<1000 then 'Low'
     when weightInGms<5000 then 'Medium'
     ELSE 'Bulk'
     end as Weight_category
from zepto
order by  weightInGms DESC ;

-- Q8. What is the Total Inventory Weight Per Category?
SELECT category , sum(weightInGms*availableQuantity) as total_weight
from zepto 
group by category 
order by total_weight;