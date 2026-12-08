-- ATVENT 3-Actor Database Schema (Admin, Partner, Buyer)
-- Jalankan script ini di Supabase SQL Editor.

create extension if not exists pgcrypto;

-- 1. PROFILES
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  phone text default '',
  role text not null default 'buyer' check (role in ('admin', 'partner', 'buyer')),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Jika tabel profiles sudah ada sebelumnya, pastikan kolom role & is_active tersedia:
alter table public.profiles add column if not exists role text not null default 'buyer';
alter table public.profiles add column if not exists is_active boolean not null default true;
alter table public.profiles add column if not exists phone text default '';
alter table public.profiles add column if not exists created_at timestamptz not null default now();

-- 2. PARTNERS
create table if not exists public.partners (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.profiles(id) on delete cascade,
  organization_name text not null,
  description text default '',
  contact_phone text default '',
  bank_name text default '',
  bank_account_number text default '',
  bank_account_holder text default '',
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

-- 3. EVENTS
create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  partner_id uuid references public.partners(id) on delete set null,
  title text not null,
  category text not null,
  interest text default '',
  event_date text not null,
  location text not null,
  address text default '',
  description text not null default '',
  thumbnail_url text default '',
  image_url text default '',
  status text not null default 'published' check (status in ('draft', 'published', 'cancelled', 'completed')),
  created_at timestamptz not null default now()
);

alter table public.events add column if not exists partner_id uuid references public.partners(id) on delete set null;
alter table public.events add column if not exists interest text default '';
alter table public.events add column if not exists event_date text;
alter table public.events add column if not exists address text default '';
alter table public.events add column if not exists thumbnail_url text default '';
alter table public.events add column if not exists image_url text default '';
alter table public.events add column if not exists status text not null default 'published';

-- 4. TICKET TYPES
create table if not exists public.ticket_types (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  name text not null,
  description text default '',
  price integer not null check (price >= 0),
  quota integer not null check (quota >= 0),
  sold_count integer not null default 0 check (sold_count >= 0),
  created_at timestamptz not null default now()
);

-- 5. ORDERS
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_code text not null unique,
  buyer_id uuid references public.profiles(id) on delete set null,
  event_id uuid references public.events(id) on delete set null,
  ticket_type_id uuid references public.ticket_types(id) on delete set null,
  event_title text not null,
  ticket_type_name text not null default 'General Admission',
  buyer_name text not null,
  buyer_email text not null,
  buyer_phone text not null,
  quantity integer not null check (quantity > 0),
  unit_price integer not null,
  total_amount integer not null,
  payment_proof_name text,
  payment_proof_url text,
  status text not null default 'pending_payment'
    check (status in ('pending_payment', 'waiting_verification', 'paid', 'rejected', 'cancelled', 'expired')),
  verified_by uuid references public.profiles(id),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.orders add column if not exists buyer_id uuid references public.profiles(id) on delete set null;
alter table public.orders add column if not exists event_id uuid references public.events(id) on delete set null;
alter table public.orders add column if not exists ticket_type_id uuid references public.ticket_types(id) on delete set null;
alter table public.orders add column if not exists event_title text default '';
alter table public.orders add column if not exists ticket_type_name text default 'General Admission';
alter table public.orders add column if not exists buyer_name text default '';
alter table public.orders add column if not exists buyer_email text default '';
alter table public.orders add column if not exists buyer_phone text default '';
alter table public.orders add column if not exists quantity integer default 1;
alter table public.orders add column if not exists unit_price integer default 0;
alter table public.orders add column if not exists payment_proof_name text;
alter table public.orders add column if not exists payment_proof_url text;
alter table public.orders add column if not exists verified_by uuid references public.profiles(id);
alter table public.orders add column if not exists verified_at timestamptz;

-- 6. DIGITAL TICKETS (E-TICKET + QR CODE)
create table if not exists public.tickets (
  id uuid primary key default gen_random_uuid(),
  ticket_code text not null unique,
  order_id uuid not null references public.orders(id) on delete cascade,
  order_code text not null default '',
  event_id uuid references public.events(id) on delete set null,
  buyer_id uuid references public.profiles(id) on delete set null,
  event_title text not null,
  event_date text not null,
  event_location text not null,
  ticket_type_name text not null,
  holder_name text not null,
  holder_email text not null default '',
  qr_payload text not null,
  is_checked_in boolean not null default false,
  checked_in_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.tickets add column if not exists order_code text not null default '';
alter table public.tickets add column if not exists holder_email text not null default '';

-- 7. TRIGGER AUTO CREATE PROFILE & PARTNER ON SIGNUP
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  requested_role text;
begin
  requested_role := coalesce(new.raw_user_meta_data->>'role', 'buyer');
  if requested_role not in ('buyer', 'partner') then
    requested_role := 'buyer';
  end if;

  insert into public.profiles (id, full_name, email, phone, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'phone', ''),
    requested_role
  )
  on conflict (id) do update
  set full_name = excluded.full_name,
      email = excluded.email;

  if requested_role = 'partner' then
    insert into public.partners (user_id, organization_name, contact_phone, status)
    values (
      new.id,
      coalesce(nullif(new.raw_user_meta_data->>'organization_name', ''), new.raw_user_meta_data->>'full_name', 'Partner Baru'),
      coalesce(new.raw_user_meta_data->>'phone', ''),
      'pending'
    )
    on conflict (user_id) do nothing;
  end if;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 8. HELPER FUNCTION FOR ROLE CHECK IN RLS
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_active = true
  );
$$;

-- 9. ENABLE RLS & POLICIES
alter table public.profiles enable row level security;
alter table public.partners enable row level security;
alter table public.events enable row level security;
alter table public.ticket_types enable row level security;
alter table public.orders enable row level security;
alter table public.tickets enable row level security;

-- Profiles policies
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin" on public.profiles
  for select using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin" on public.profiles
  for update using (id = auth.uid() or public.is_admin());

-- Partners policies
drop policy if exists "partners_select" on public.partners;
create policy "partners_select" on public.partners
  for select using (
    user_id = auth.uid() or status = 'approved' or public.is_admin()
  );

drop policy if exists "partners_insert_own" on public.partners;
create policy "partners_insert_own" on public.partners
  for insert with check (user_id = auth.uid() or public.is_admin());

drop policy if exists "partners_update_own_or_admin" on public.partners;
create policy "partners_update_own_or_admin" on public.partners
  for update using (user_id = auth.uid() or public.is_admin());

-- Events policies
drop policy if exists "events_select_public_or_owner" on public.events;
create policy "events_select_public_or_owner" on public.events
  for select using (
    status = 'published'
    or public.is_admin()
    or exists (
      select 1 from public.partners p
      where p.id = events.partner_id and p.user_id = auth.uid()
    )
  );

drop policy if exists "events_manage_partner_or_admin" on public.events;
create policy "events_manage_partner_or_admin" on public.events
  for all using (
    public.is_admin()
    or exists (
      select 1 from public.partners p
      where p.id = events.partner_id and p.user_id = auth.uid() and p.status = 'approved'
    )
  );

-- Ticket types policies
drop policy if exists "ticket_types_select_all" on public.ticket_types;
create policy "ticket_types_select_all" on public.ticket_types
  for select using (true);

drop policy if exists "ticket_types_manage_partner_or_admin" on public.ticket_types;
create policy "ticket_types_manage_partner_or_admin" on public.ticket_types
  for all using (
    public.is_admin()
    or exists (
      select 1 from public.events e
      join public.partners p on p.id = e.partner_id
      where e.id = ticket_types.event_id and p.user_id = auth.uid()
    )
  );

-- Orders policies
drop policy if exists "orders_select_actors" on public.orders;
create policy "orders_select_actors" on public.orders
  for select using (
    buyer_id = auth.uid()
    or public.is_admin()
    or exists (
      select 1 from public.events e
      join public.partners p on p.id = e.partner_id
      where e.id = orders.event_id and p.user_id = auth.uid()
    )
  );

drop policy if exists "orders_insert_buyer" on public.orders;
create policy "orders_insert_buyer" on public.orders
  for insert with check (buyer_id = auth.uid() or public.is_admin());

drop policy if exists "orders_update_admin_or_buyer" on public.orders;
create policy "orders_update_admin_or_buyer" on public.orders
  for update using (buyer_id = auth.uid() or public.is_admin());

-- Tickets policies
drop policy if exists "tickets_select_actors" on public.tickets;
create policy "tickets_select_actors" on public.tickets
  for select using (
    buyer_id = auth.uid()
    or public.is_admin()
    or exists (
      select 1 from public.events e
      join public.partners p on p.id = e.partner_id
      where e.id = tickets.event_id and p.user_id = auth.uid()
    )
  );

drop policy if exists "tickets_manage_admin_or_partner" on public.tickets;
create policy "tickets_manage_admin_or_partner" on public.tickets
  for all using (
    public.is_admin()
    or exists (
      select 1 from public.events e
      join public.partners p on p.id = e.partner_id
      where e.id = tickets.event_id and p.user_id = auth.uid()
    )
  );

-- 10. SUPABASE STORAGE BUCKETS (POSTER EVENT & BUKTI PEMBAYARAN)
insert into storage.buckets (id, name, public)
values ('event-posters', 'event-posters', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public)
values ('payment-proofs', 'payment-proofs', true)
on conflict (id) do nothing;

drop policy if exists "event_posters_public_read" on storage.objects;
create policy "event_posters_public_read" on storage.objects
  for select using (bucket_id = 'event-posters');

drop policy if exists "event_posters_auth_upload" on storage.objects;
create policy "event_posters_auth_upload" on storage.objects
  for insert with check (bucket_id = 'event-posters' and auth.role() = 'authenticated');

drop policy if exists "payment_proofs_auth_read" on storage.objects;
create policy "payment_proofs_auth_read" on storage.objects
  for select using (bucket_id = 'payment-proofs' and auth.role() = 'authenticated');

drop policy if exists "payment_proofs_auth_upload" on storage.objects;
create policy "payment_proofs_auth_upload" on storage.objects
  for insert with check (bucket_id = 'payment-proofs' and auth.role() = 'authenticated');

-- Catatan Admin:
-- Untuk menjadikan sebuah akun sebagai Admin pertama, jalankan query berikut dengan email Anda:
-- update public.profiles set role = 'admin' where email = 'admin@atvent.id';
