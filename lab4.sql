select p.category_id, p.title, p.price,
row_number() over (partition by p.category_id order by p.price desc) as rn,
rank()       over (partition by p.category_id order by p.price desc) as rnk,
dense_rank() over (partition by p.category_id order by p.price desc) as drnk
from products p
where p.is_active = true
order by p.category_id, p.price desc
limit 20;

with ranked as (
select p.category_id, p.title, p.price,
row_number() over (partition by p.category_id order by p.price desc) as rn
from products p  where p.is_active = true
)
select category_id, title, price, rn
from ranked
where rn <= 3
order by category_id, rn;
select o.created_at::date as day, sum(oi.quantity * oi.unit_price) as day_revenue,
sum(sum(oi.quantity * oi.unit_price)) over (order by o.created_at::date) as running_total
from orders o
join order_items oi on oi.order_id = o.id
group by o.created_at::date
order by day;

with seller_cat_rev as (
select p.category_id, p.seller_id, sum(oi.quantity * oi.unit_price) as revenue
from products p join order_items oi on oi.product_id = p.id group by p.category_id, p.seller_id
)
select category_id, seller_id, revenue,
round(100.0 * revenue / sum(revenue) over (partition by category_id), 2) as share_pct
from seller_cat_rev
order by category_id, revenue desc;
with daily as (
select o.created_at::date as day, sum(oi.quantity * oi.unit_price) as day_revenue
from orders o join order_items oi on oi.order_id = o.id group by o.created_at::date
)
select
day, day_revenue, lag(day_revenue)  over (order by day) as prev_day_revenue,
lead(day_revenue) over (order by day) as next_day_revenue,
day_revenue - lag(day_revenue) over (order by day) as diff_prev,
round(100.0 * (day_revenue - lag(day_revenue) over (order by day))
/ nullif(lag(day_revenue) over (order by day), 0), 2) as growth_pct
from daily
order by day;

select p.id, p.title, p.category_id, p.price, round(avg(p.price)
over (partition by p.category_id), 2) as avg_cat_price
from products p
where p.is_active = true
order by p.category_id, p.price desc
limit 20;

select p.category_id, round(avg(p.price), 2) as avg_cat_price
from products p
where p.is_active = true
group by p.category_id
order by p.category_id;

