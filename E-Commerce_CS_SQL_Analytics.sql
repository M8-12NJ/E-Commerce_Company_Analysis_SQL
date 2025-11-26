create database E_commerce_company_CS;
use E_commerce_company_CS;

#Basic Data Exploration
select * from customers;
select * from orderdetails;
select * from orders;
select * from products;

#Market segmentation analysis
#Top 3 cities with the highest number of customers to determine key markets for targeted marketing and logistic optimization
select location, count(*) as number_of_customers
from Customers 
group by location
order by number_of_customers desc limit 3;

#Engagement depth analysis
with numoforders as (
    select customer_id, 
    count(*) as NumberOfOrders
    from Orders group by customer_id
)
select NumberOfOrders, count(*) as CustomerCount from numoforders
group by NumberOfOrders order by NumberOfOrders;

#Purchase High-Value Products
#The average purchase quantity per order is 2 but with a high total revenue, suggesting premium product trends
select product_id, avg(quantity) as AvgQuantity, sum(quantity*price_per_unit) as TotalRevenue
from OrderDetails
group by product_id
having AvgQuantity =2
order by TotalRevenue desc;

#Category wise customer reach
#For each product category - the unique number of customers purchasing from it
select p.category, count(distinct o.customer_id) as unique_customers
from Products as p join OrderDetails as od on p.ï»¿product_id = od.product_id
join Orders as o on od.ï»¿order_id = o.ï»¿order_id
group by p.category
order by unique_customers desc;

#Sales trend analysis -- month-on-month percentage change in total sales to identify growth trends
with mom as (
    select date_format(order_date, '%Y-%m') as month,
    sum(total_amount) as TotalSales,
    lag(sum(total_amount)) over(order by date_format(order_date, '%Y-%m')) as Previous_month
    from Orders group by month
)

select month, TotalSales, Previous_month, round((TotalSales-Previous_month)/Previous_month*100,2) as PercentChange
from mom;
#Largest decline is during Feb, 2024

#Average Order Value Fluctuation
with monthly_avg as (
select date_format(order_date, '%Y-%m') as Month, avg(total_amount) as AvgOrderValue,
lag(round(avg(total_amount),2)) over(order by date_format(order_date, '%Y-%m')) as PrevMonthAvg
from Orders
group by Month
)

select Month, round(AvgOrderValue,2) as AvgOrderValue, PrevMonthAvg as PrevMonthAvgOrderVAlue, round((AvgOrderValue-PrevMonthAvg),2) as ChangeInValue
from monthly_avg order by ChangeInValue desc;

#Inventory refresh rate -  products with the fastest turnover rates, suggesting high demand and the need for frequent restocking
select product_id, count(ï»¿order_id) as SalesFrequency
from OrderDetails
group by product_id order by SalesFrequency desc limit 5;
#Highest turn over - product id 7

#Low engagement products - products purchased by less than 40% of the customer base, indicating potential mismatches between inventory and customer interest
select p.ï»¿product_id as Product_id, p.name as Name, count(distinct c.ï»¿customer_id) as UniqueCustomerCount
from Products as p join OrderDetails as od on p.ï»¿product_id = od.product_id
join Orders as o on od.ï»¿order_id = o.ï»¿order_id
join Customers as c on o.customer_id = c.ï»¿customer_id
group by Product_id, Name
having UniqueCustomerCount < (select count(*) from customers)*0.4;

#Customer acquisition trend - month-on-month growth rate in the customer base to understand the effectiveness of marketing campaigns and market expansion efforts
with FirstPurchase as(
    select customer_id, min(date_format(order_date, '%Y-%m')) as FirstPurchaseMonth
    from Orders group by customer_id
)
select FirstPurchaseMonth, count(*) as TotalNewCustomers
from FirstPurchase group by FirstPurchaseMonth order by FirstPurchaseMonth;

#Peak sales period identification
select date_format(order_date, '%Y-%m') as Month, sum(total_amount) as TotalSales
from Orders group by Month
order by TotalSales desc limit 3;