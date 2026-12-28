-- Replace YOUR_EMAIL@example.com (4 places) with your login email, in lowercase.
create table public.products (
  no bigint generated always as identity primary key,
  name text not null,
  link text not null check (link like 'https://%'),
  category text not null,
  store text not null default 'Amazon',
  photo text not null default ''
);
alter table public.products enable row level security;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;

create policy "anyone can view" on public.products for select using (true);
create policy "owner manages" on public.products for all to authenticated
  using ((auth.jwt() ->> 'email') = 'YOUR_EMAIL@example.com')
  with check ((auth.jwt() ->> 'email') = 'YOUR_EMAIL@example.com');

insert into storage.buckets (id, name, public) values ('photos', 'photos', true);
create policy "owner uploads" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos'
    and (auth.jwt() ->> 'email') = 'YOUR_EMAIL@example.com'
    and (auth.jwt() ->> 'email') is not null);
