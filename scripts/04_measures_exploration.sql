
--===================================
--generate a repport that shows all key entrics of the business
--====================================

select 'total sales' as measure_name,  sum(sales_amount) as measure_value from gold.fact_sales
union all
select 'total quantity' as measure_name, sum(quantity) as measure_value from gold.fact_sales
union all 
select 'average price' as measure_name, avg(price)  as measure_value from gold.fact_sales
union all
select 'total Nr.orders' as measure_name,count( distinct order_number)  as measure_value from gold.fact_sales
union all
select 'total Nr.products' as measure_name,count( distinct product_key)  as measure_value from gold.dim_products
union all
select 'total Nr.customers' as measure_name,count(distinct customer_key)  as measure_value from gold.dim_customers
