create table users(
id bigint generated always as identity primary key,
full_name text not null,
email text not null unique,
phone varchar(20),
role varchar(20) not null,
created_at timestamptz not null default now()
);
create table sellers(
id bigint generated always as identity primary key,
user_id bigint not null references users(id) on delete restrict,
store_name varchar(255) not null unique,
description text,
created_at timestamptz not null default now()
);
create table categories(
id bigint generated always as identity primary key,
parent_id bigint references categories(id) on delete restrict,
name text not null unique
);
create table products(
id bigint generated always as identity primary key,
seller_id bigint not null references sellers(id) on delete restrict,
category_id bigint not null references categories(id) on delete restrict,
title text not null,
description text,
price numeric(12,2) not null check(price>0),
is_active boolean not null default true,
created_at timestamptz not null default now()
);
create table stock(
product_id bigint primary key references products(id) on delete cascade,
quantity integer not null default 0 check(quantity>=0),
updated_at timestamptz not null default now()
);
create table carts(
id bigint generated always as identity primary key,
user_id bigint not null references users(id) on delete cascade,
created_at timestamptz not null default now()
);
create table cart_items(
cart_id bigint not null references carts(id) on delete cascade,
product_id bigint not null references products(id) on delete restrict,
quantity integer not null check(quantity>0),
primary key(cart_id,product_id)
);
create table orders(
id bigint generated always as identity primary key,
user_id bigint not null references users(id) on delete restrict,
status varchar(20) not null default,
total_amount numeric(12,2) not null default 0 check(total_amount>=0),
created_at timestamptz not null default now()
);
create table order_items(
order_id bigint not null references orders(id) on delete cascade,
product_id bigint not null references products(id) on delete restrict,
quantity integer not null check(quantity>0),
unit_price numeric(12,2) not null check(unit_price>0),
primary key(order_id,product_id)
);
create table payments(
id bigint generated always as identity primary key,
order_id bigint not null references orders(id) on delete cascade,
amount numeric(12,2) not null check(amount>0),
status varchar(20) not null,
paid_at timestamptz
);
create table reviews(
id bigint generated always as identity primary key,
user_id bigint not null references users(id) on delete cascade,
product_id bigint not null references products(id) on delete cascade,
score smallint not null,
comment text,
created_at timestamptz not null default now(),
);
create table addresses(
id bigint generated always as identity primary key,
user_id bigint not null references users(id) on delete cascade,
city varchar(100) not null,
street varchar(255) not null,
house varchar(20) not null,
apartment varchar(20)
);
create table deliveries(
id bigint generated always as identity primary key,
order_id bigint not null references orders(id) on delete cascade,
address_id bigint not null references addresses(id) on delete restrict,
status varchar(20) not null,
delivery_date timestamptz
);
