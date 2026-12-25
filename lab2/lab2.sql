truncate table deliveries, addresses, reviews, payments, order_items, orders, cart_items, carts, stock, products, categories, sellers, users restart identity cascade;

insert into users (full_name, email, phone, role)
select 'пользователь ' || g, 'user' || g || '@example.com', '+7' || (9000000000 + g)::text, case when g % 10 = 0 then 'seller' else 'customer' end
from generate_series(1, 200) as g;

insert into sellers (user_id, store_name, description)
select u.id, 'магазин №' || row_number() over (order by u.id), 'описание магазина'
from users u where u.role = 'seller' limit 20;

insert into categories (name) values ('электроника'), ('книги'), ('одежда'), ('дом и сад'), ('спорт');

insert into categories (parent_id, name)
select (select id from categories where name = (array['электроника','книги','одежда','дом и сад','спорт'])[((g - 1) % 5) + 1]), 'подкатегория ' || g
from generate_series(1, 20) as g;

with c as (
select id, row_number() over (order by id) - 1 as rn from categories
),
s as (
select id, row_number() over (order by id) - 1 as rn from sellers
)
insert into products (seller_id, category_id, title, description, price, is_active)
select s.id, c.id, 'товар №' || g,
case when g % 7 = 0 then null else 'описание товара №' || g end,
(random() * 9000 + 1000)::numeric(12,2), (g % 10 <> 0)
from generate_series(1, 1500) as g
join s on s.rn = (g - 1) % (select count(*) from sellers)
join c on c.rn = (g - 1) % (select count(*) from categories);

insert into stock (product_id, quantity)
select id, (random() * 500)::int from products;

insert into carts (user_id)
select id from users order by id limit 100;

with ci as (
select id, row_number() over (order by id) - 1 as rn from carts
),
p as (
select id, row_number() over (order by id) - 1 as rn from products
)
insert into cart_items (cart_id, product_id, quantity)
select ci.id, p.id, (random() * 4 + 1)::int
from generate_series(1, 500) as g
join ci on ci.rn = (g - 1) % (select count(*) from carts)
join p on p.rn = (g - 1) % (select count(*) from products)
on conflict do nothing;

insert into orders (user_id, status, total_amount, created_at)
select (select id from users order by id limit 1 offset ((g - 1) % (select count(*) from users))),
(array['created','paid','shipped','delivered','cancelled'])[(g % 5) + 1],
0, now() - (random() * 365 || ' days')::interval
from generate_series(1, 1200) as g;

with o as (
select id, row_number() over (order by id) - 1 as rn from orders
),
p as (
select id, row_number() over (order by id) - 1 as rn from products
)
insert into order_items (order_id, product_id, quantity, unit_price)
select o.id, p.id, (random() * 3 + 1)::int, (random() * 9000 + 1000)::numeric(12,2)
from generate_series(1, 3600) as g
join o on o.rn = (g - 1) % (select count(*) from orders)
join p on p.rn = (g - 1) % (select count(*) from products)
on conflict do nothing;

insert into payments (order_id, amount, status, paid_at)
select o.id, (random() * 20000 + 1000)::numeric(12,2), 'paid', o.created_at + interval '1 hour'
from orders o where o.status in ('paid','shipped','delivered');

with u as (
select id, row_number() over (order by id) - 1 as rn from users
),
p as (
select id, row_number() over (order by id) - 1 as rn from products
)
insert into reviews (user_id, product_id, score, comment)
select u.id, p.id, (g % 5) + 1, 'отзыв №' || g
from generate_series(1, 800) as g
join u on u.rn = (g - 1) % (select count(*) from users)
join p on p.rn = (g - 1) % (select count(*) from products)
on conflict (user_id, product_id) do nothing;

insert into addresses (user_id, city, street, house, apartment)
select (select id from users order by id limit 1 offset ((g - 1) % (select count(*) from users))),
(array['москва','санкт-петербург','казань','новосибирск'])[(g % 4) + 1],
'улица ' || g, (g % 100 + 1)::text, (g % 50 + 1)::text
from generate_series(1, 300) as g;

with o as (
select id, created_at, row_number() over (order by id) - 1 as rn from orders
),
a as (
select id, row_number() over (order by id) - 1 as rn from addresses
)
insert into deliveries (order_id, address_id, status, delivery_date)
select o.id, a.id,
(array['pending','in_transit','delivered','cancelled'])[(g % 4) + 1],
o.created_at + interval '3 days'
from generate_series(1, 1200) as g
join o on o.rn = (g - 1) % (select count(*) from orders)
join a on a.rn = (g - 1) % (select count(*) from addresses);

select distinct c.name as category_name, p.is_active as active_flag
from products p
join categories c on c.id = p.category_id
where p.is_active = true
order by category_name;

select title, price, is_active, category_id
from products
where (category_id in (1, 2) and price between 1000 and 5000)
or (is_active = false and price > 8000)
order by price desc;

select title, price from products where price between 2000 and 4000 order by price;

select title, category_id from products where category_id in (1, 3, 5) order by category_id, title;

select title from products where title ilike '%товар №1%' order by title;

select id, title, coalesce(description, 'нет описания') as descr from products where description is null;

select title, price from products where is_active = true order by price desc, title asc limit 20;

select title, price from products where is_active = true order by price desc, id asc limit 20 offset 0;

select title, price from products where is_active = true order by price desc, id asc limit 20 offset 20;
