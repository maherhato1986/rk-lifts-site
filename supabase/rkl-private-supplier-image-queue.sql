create table public.rkl_admin_supplier_image_queue (
 id uuid primary key default gen_random_uuid(), reference text unique not null, sha256 text not null check(length(sha256)=64),
 attachment_name text not null, attachment_mime text not null check(attachment_mime in ('image/jpeg','image/png','image/webp')), attachment_path text not null,
 image_base64 text check(image_base64 is null or length(image_base64)<=2796204), created_by uuid not null,
 status text not null default 'pending' check(status in ('pending','processing','needs_review','prepared','sending','sent','replied','failed','cancelled')),
 allowed_supplier_ids uuid[] not null default '{}', approved_suppliers jsonb not null default '[]', send_authorized boolean not null default false,
 authorization_version text not null default 'image-rfq-v1', input_hints jsonb not null default '{}', analysis jsonb not null default '{}',
 matched_supplier_id uuid references public.rkl_admin_supplier_directory(id), recipient_email text,
 rfq_id uuid references public.rkl_admin_supplier_rfqs(id), message text not null default '',
 lease_until timestamptz, attempts int not null default 0 check(attempts>=0),
 sent_message_id text, sent_at timestamptz, next_follow_up_at timestamptz, last_follow_up_at timestamptz, follow_up_count int not null default 0 check(follow_up_count between 0 and 2),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check(not send_authorized or cardinality(allowed_supplier_ids)>0)
);
create index rkl_image_queue_pending_idx on public.rkl_admin_supplier_image_queue(status,created_at);
create unique index rkl_image_queue_active_image_uidx on public.rkl_admin_supplier_image_queue(created_by,sha256) where status not in ('cancelled','failed','replied');
alter table public.rkl_admin_supplier_image_queue enable row level security;
revoke all on public.rkl_admin_supplier_image_queue from public, anon,authenticated;
grant select,insert,update,delete on public.rkl_admin_supplier_image_queue to service_role;