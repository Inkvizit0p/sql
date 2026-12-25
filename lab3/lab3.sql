select p.id as product_id, p.title as product, c.name as category, s.store_name as seller, p.price
from products p
join categories c on c.id = p.category_id
join sellers s on s.id = p.seller_id
where p.is_active = true
order by p.price desc
limit 20;

select p.id, p.title, count(r.id) as reviews_count
from products p
left join reviews r on r.product_id = p.id
group by p.id, p.title
having count(r.id) = 0
order by p.id
limit 20;

select c.name as category, count(p.id) as products_count, round(avg(p.price), 2) as avg_price,
min(p.price) as min_price, max(p.price) as max_price
from categories c
left join products p on p.category_id = c.id
group by c.id, c.name
order by products_count desc;

select s.store_name, sum(oi.quantity * oi.unit_price) as revenue
from sellers s
join products p on p.seller_id = s.id
join order_items oi on oi.product_id = p.id
group by s.id, s.store_name
having sum(oi.quantity * oi.unit_price) > 500000
order by revenue desc;

select title, price
from products
where price > (select avg(price) from products)
order by price desc
limit 20;

select s.store_name
from sellers s
where s.id in (select p.seller_id from products p where p.category_id in (1, 2, 3))
order by s.store_name;
select s.store_name
from sellers s
where exists (select 1 from products p where p.seller_id = s.id)
order by s.store_name;

with recursive category_tree as (
select id, name, parent_id, 0 as level, name::text as path
from categories where parent_id is null
union all
select c.id, c.name, c.parent_id, ct.level + 1, ct.path || ' → ' || c.name
from categories c
join category_tree ct on c.parent_id = ct.id
)
select id, name, level, path
from category_tree
order by path;

create or replace view v_seller_revenue as
select s.id as seller_id, s.store_name, count(distinct oi.order_id) as orders_count,
sum(oi.quantity * oi.unit_price) as revenue
from sellers s
join products p on p.seller_id = s.id
join order_items oi on oi.product_id = p.id
group by s.id, s.store_name;

create or replace view v_category_stats as
select c.id as category_id, c.name as category, count(p.id) as products_count,
round(avg(p.price), 2) as avg_price, count(r.id) as reviews_count
from categories c
left join products p on p.category_id = c.id
left join reviews r on r.product_id = p.id
group by c.id, c.name;

select * from v_seller_revenue order by revenue desc limit 10;

select * from v_category_stats order by products_count desc limit 10
