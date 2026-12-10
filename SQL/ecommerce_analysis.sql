create database e_commerece_analysis;
use e_commerece_analysis;
select * 
from ordersecom;
alter table order_itemsecom
rename order_item;
show tables;
select count(*) from customers;
select count(*) from orders;
select count(*) from products;
select count(*) from order_item;
select count(*) from payments;

select customer_id,count(*)
from customers
group by customer_id
having count(*)>1;

select order_id,count(*)
from orders
group by order_id
having count(*)>1;

select product_id,count(*)
from products
group by product_id
having count(*)>1;
select order_item_id,count(*)
from order_item
group by order_item_id
having count(*)>1;

select payment_id,count(*)
from payments
group by payment_id
having count(*)>1;

select  o.customer_id
from customers c left join orders o
on c.customer_id = o.customer_id
where c.customer_id is null;

select oi.order_id
from order_item oi left join orders o
on oi.order_id = o.order_id
where o.order_id is null;

select oi.product_id
from order_item oi left join products p
on oi.product_id = p.product_id
where p.product_id is null;

select p.order_id
from payments p left join  orders o
on p.order_id= o.order_id
where o.order_id is null;

select sum(line_sales) as total_sales
from order_item;

select sum(oi.line_sales) as total_sales
from order_item oi join orders o
on oi.order_id = o.order_id;

select o.order_month,sum(oi.line_sales) as total_sales
from orders o join order_item oi
on o.order_id=oi.order_id
group by o.order_month
order by total_sales desc;

select product_category,sum(line_sales) as total_sales
from order_item
group by product_category
order by total_sales desc
limit 5;


select p.product_name,sum(oi.line_sales) as total_sales
from products p join order_item oi
on p.product_id = oi.product_id
group by p.product_name
order by total_sales desc
limit 5;

select o.customer_id,c.customer_name,sum(oi.line_sales) as total_sales
from orders o join order_item oi 
on o.order_id = oi.order_id
join customers c
on o.customer_id=c.customer_id
group by o.customer_id,c.customer_name
order by total_sales desc
limit 5;

select p.payment_method,sum(oi.line_sales) as total_sales
from payments p join order_item oi
on p.order_id = oi.order_id
group by p.payment_method 
order by total_sales desc;

select order_status,count(order_status) as total_orders
from orders
group by order_status
order by total_orders desc;

select sum(line_sales)/count(distinct order_id) as avg_price_per_order
from order_item;

select o.shipping_city as city,sum(oi.line_sales) as total_sales
from orders o join order_item oi
on o.order_id = oi.order_id
group by city
order by total_sales desc
limit 5;

select p.product_name,sum(oi.line_profit) as total_profit
from products p join order_item oi
on p.product_id = oi.product_id
group by p.product_name
order by total_profit desc
limit 5;

select product_category,sum(line_profit) as total_profit
from order_item
group by product_category
order by total_profit desc
limit 5;

select o.shipping_city,sum(oi.line_profit) as total_profit
from orders o join order_item oi
on o.order_id = oi.order_id
group by o.shipping_city
order by total_profit desc
limit 5;

select o.order_status,sum(oi.line_sales) as total_sales
from orders o join order_item oi
on o.order_id = oi.order_id
group by o.order_status
order by total_sales desc;

select o.sales_channel,sum(oi.line_sales) as total_sales
from order_secom o join order_item oi
on o.order_id = oi.order_id
group by o.sales_channel
order by total_sales desc;

select o.order_month,sum(oi.line_profit) as total_profit
from orders o join order_item oi
on o.order_id = oi.order_id
group by o.order_month
order by STR_TO_DATE(o.order_month, '%b-%y');

select 
round(count(case when order_status = 'cancelled' then order_id end) *100 / count(order_id),2) as rate_of_cancel
from orders;

select 
round(count(case when order_status = 'returned' then order_id end)*100 / count(order_id),2) as rate_of_return
from orders;

select 
  customer_id,
  total_sales,
case 
   when total_sales > 100000 then "High value"
   when total_sales between 50000 and 100000 then "Medium Value"
   else "low value" 
   end as customer_segment
from (
 select
 c.customer_id,sum(oi.line_sales) as total_sales
 from customers c join orders o
 on c.customer_id = o.customer_id
 join order_item oi
 on o.order_id = oi.order_id
 group by c.customer_id
) as cust
order by total_sales desc;

select 
  customer_id,
  total_sales,
case 
   when total_sales > 100000 then "High value"
   when total_sales between 50000 and 100000 then "Medium Value"
   else "low value" 
   end as customer_segment
from (
 select
 c.customer_id,sum(oi.line_sales) as total_sales
 from customers c join orders o
 on c.customer_id = o.customer_id
 join order_item oi
 on o.order_id = oi.order_id
 group by c.customer_id
) as cust
order by total_sales desc;


select 
  customer_segment,
  count(customer_id)as total_cust,
  round(sum(total_sales),2) as seg_sales,
  round(avg(total_sales),2) as avg_sales
 from( 
  
select 
  customer_id,
  total_sales,
case 
   when total_sales > 100000 then "High value"
   when total_sales between 50000 and 100000 then "Medium Value"
   else "low value" 
   end as customer_segment
from (
 select
 c.customer_id,sum(oi.line_sales) as total_sales
 from customers c join orders o
 on c.customer_id = o.customer_id
 join order_item oi
 on o.order_id = oi.order_id
 group by c.customer_id
) as cust
) as sale_seg
group by customer_segment;

select customer_type,count(customer_type)
from
(
select customer_id,count(order_id),
case 
when count(order_id)>1 then "Repeat customer"
when count(order_id)=1 then "one-time customer"
end as customer_type
from orders
group by customer_id
) as cust
group by customer_type; 

with product_sales as(
  select p.category,p.product_name,sum(oi.line_sales) as total_sales
  from products p join order_item oi
  on p.product_id = oi.product_id
  group by p.category,p.product_name
)
select category,product_name,total_sales,dense_rank() over(partition by category order by total_sales desc)
as product_rank
from product_sales
order by category,product_rank;



