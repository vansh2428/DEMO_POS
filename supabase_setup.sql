create table if not exists public.pos_orders (
  id text primary key,
  store_id text not null check (store_id = 'bonafide-cravings'),
  order_number integer not null,
  order_date date not null,
  items jsonb not null,
  total integer not null check (total >= 0),
  done boolean not null default false
);

create table if not exists public.pos_inventory (
  store_id text not null check (store_id = 'bonafide-cravings'),
  inventory_date date not null default current_date,
  stock_type text not null check (stock_type in ('brownie', 'waffle', 'bowl')),
  opening_balance integer not null default 0 check (opening_balance >= 0),
  primary key (store_id, inventory_date, stock_type)
);

alter table public.pos_inventory
  add column if not exists inventory_date date not null default current_date;
alter table public.pos_inventory drop constraint if exists pos_inventory_pkey;
alter table public.pos_inventory
  add constraint pos_inventory_pkey primary key (store_id, inventory_date, stock_type);

alter table public.pos_orders enable row level security;
alter table public.pos_inventory enable row level security;

drop policy if exists "Staff can access Bonafide orders" on public.pos_orders;
create policy "Staff can access Bonafide orders"
  on public.pos_orders
  for all
  to authenticated
  using (store_id = 'bonafide-cravings')
  with check (store_id = 'bonafide-cravings');

drop policy if exists "Staff can access Bonafide inventory" on public.pos_inventory;
create policy "Staff can access Bonafide inventory"
  on public.pos_inventory
  for all
  to authenticated
  using (store_id = 'bonafide-cravings')
  with check (store_id = 'bonafide-cravings');

grant select, insert, update, delete on public.pos_orders to authenticated;
grant select, insert, update on public.pos_inventory to authenticated;

notify pgrst, 'reload schema';
