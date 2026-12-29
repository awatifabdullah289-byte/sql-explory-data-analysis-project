
--data segmentation
/* segment products into cost ranges ans 
count how many products fall into each segment*/
with product_segment as (
select product_key, product_name,cost,
case 
	when cost < 100 then 'below 100'
	when cost between 100 and 500 then ' 100-500'
	when cost between 500 and 1000 then '500-1000'
	else 'above 1000'
end as cost_range
from gold.dim_products
)
select 
cost_range,
count(product_key) as total_products
from product_segment
group by cost_range
order by cost_range desc

/* group customers into three segments based on their spending behaviour
	-VIP : customers with at least 12 months of history and spending more than 3000
	-regular: customers with at least 12 month of history and spending 3000 or less
	- new: customers with lifespan less than 12 months
and find the total number of customers by each group 
*/
with customer_segment as (
select 
c.customer_key,
sum(f.sales_amount) as total_spending,
min(f.order_date) as first_order,
max(f.order_date) as last_order,
datediff(MONTH,min(f.order_date),max(f.order_date)) as lifespan
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key =f.customer_key
group by c.customer_key
)
select 
customer_segment,
count (customer_key) as total_customers
from(
	select 
	customer_key,
	case when total_spending> 5000 and lifespan>= 12 then 'VIP'
		when total_spending <= 5000 and lifespan>= 12 then 'Regular'
		else 'New'
	end as customer_segment
	from customer_segment) t 
group by customer_segment
