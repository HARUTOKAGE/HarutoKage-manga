-- Run this in the Supabase SQL Editor after salehziad04@gmail.com has registered.
-- Running it as the project owner is required; public clients cannot elevate roles.
do $$
declare
  target_id uuid;
begin
  select id into target_id
  from auth.users
  where lower(email) = lower('salehziad04@gmail.com')
  limit 1;

  if target_id is null then
    raise exception 'No Supabase Auth account found for salehziad04@gmail.com. Register that email first, then rerun this script.';
  end if;

  insert into public.profiles (id, username, role)
  select id, coalesce(raw_user_meta_data->>'username', split_part(email, '@', 1)), 'admin'
  from auth.users
  where id = target_id
  on conflict (id) do update set role = 'admin';
end $$;

select u.email, p.role
from auth.users u
join public.profiles p on p.id = u.id
where lower(u.email) = lower('salehziad04@gmail.com');
