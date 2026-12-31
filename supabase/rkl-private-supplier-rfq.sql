create table public.rkl_admin_supplier_directory (
 id uuid primary key default gen_random_uuid(), name text not null check(length(name) between 1 and 200), country text not null default '', city text not null default '', categories text[] not null default '{}', email text not null default '', whatsapp text not null default '', website text not null default '', source_url text not null default '', notes text not null default '', created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create unique index rkl_supplier_name_country_uq on public.rkl_admin_supplier_directory(lower(name),country);
create table public.rkl_admin_supplier_rfqs (
 id uuid primary key default gen_random_uuid(), reference text not null unique, part text not null, brand text not null default '', model text not null default '', quantity int not null check(quantity>0), description text not null default '', attachment_name text, attachment_path text, attachment_mime text, created_at timestamptz not null default now(), created_by uuid not null);
create table public.rkl_admin_supplier_rfq_recipients (
 id uuid primary key default gen_random_uuid(), rfq_id uuid not null references public.rkl_admin_supplier_rfqs(id) on delete cascade, supplier_id uuid not null references public.rkl_admin_supplier_directory(id), channel text not null check(channel in ('email','whatsapp')), recipient text not null, supplier_name text not null, status text not null default 'draft' check(status in ('draft','sent','replied','closed')), sent_at timestamptz, response_note text not null default '', updated_at timestamptz not null default now(), unique(rfq_id,supplier_id,channel));
create index rkl_supplier_rfq_recipient_rfq_idx on public.rkl_admin_supplier_rfq_recipients(rfq_id);
alter table public.rkl_admin_supplier_directory enable row level security;
alter table public.rkl_admin_supplier_rfqs enable row level security;
alter table public.rkl_admin_supplier_rfq_recipients enable row level security;
revoke all on public.rkl_admin_supplier_directory,public.rkl_admin_supplier_rfqs,public.rkl_admin_supplier_rfq_recipients from public, anon,authenticated;
grant select,insert,update,delete on public.rkl_admin_supplier_directory,public.rkl_admin_supplier_rfqs,public.rkl_admin_supplier_rfq_recipients to service_role;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('rkl-supplier-rfq-private','rkl-supplier-rfq-private',false,2097152,array['image/jpeg','image/png','image/webp','application/pdf']);