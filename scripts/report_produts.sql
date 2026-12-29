/*
===============================================
product report
===============================================
purpose:
	-this report consolidate key product metrics and behaviios.

highlights:
	1. gathers essentional fields such as product names, category, subcategory and cost.
	2.segments products by revenue to identify High-Performers, Mid-Performers, or Low-Performers .
	3.aggregate product-level metrics:
		-total orders
		-total sales
		-total quantity sold
		-total products
		-lifespan (in months)
	4.calculates valuable KPIs:
		-recency (months since last order)
		-average order value (AOR)
		-average monthly revenue
===============================================
*/
create or alter view gold.report_products as 
with base_query as (
--retrieves core columns from facs_sales and dim_products
	select 
		f.order_number,
		f.order_date,
		f.customer_key,
		f.sales_amount,
		f.quantity,
		f.product_key,
		p.product_name,
		p.category,
		p.subcategory,
		p.cost
	from gold.fact_sales f
	left join gold.dim_products p
		on f.product_key= p.product_key
	where order_date is not null 
),
product_aggregation as(
	select 
		product_key,
		product_name,
		category,
		subcategory,
		cost,
		datediff(month,min(order_date),max(order_date)) as lifespan,
		max(order_date) as last_sale_date,
		count(distinct order_number) as total_orders,
		count( distinct customer_key) as total_customers,
		sum(sales_amount) as total_sales,
		sum(quantity) as total_quantity,
		round(avg(cast(sales_amount as float)/nullif(quantity,0) ),2)as avg_selling_price
	from base_query
	group by 
		product_key,
		product_name,
		category,
		subcategory,
		cost
)
--final query : combains all product results into one output
select
	product_key,
	product_name,
	category,
	subcategory,
	cost,
	last_sale_date,
	datediff(month,last_sale_date,getdate()) as recency,
	case 
		when total_sales >50000 then 'High_performers'
		when total_sales >=10000 then 'Mid_performers'
		else 'Low-performers'
	end as product_segment,
	lifespan,
	total_orders,
	total_sales,
	total_quantity,
	total_customers,
	avg_selling_price,
	--avg order revenue(AOR)
	case 
		when total_orders=0 then 0
		else total_sales / total_orders 
	end as avg_order_revenue,
	case
		when lifespan= 0 then total_sales
		else total_sales /lifespan
	end as avg_monthly_revenue
from product_aggregation
