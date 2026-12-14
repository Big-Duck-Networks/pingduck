-- Signed recognition rule packs (rules/v<schema>/latest.json and
-- latest.json.sig), downloaded by the app and published by the publish-rules
-- workflow. Anyone can read them. There are no insert, update or delete
-- policies, so only the service role, which bypasses RLS, can write.

insert into storage.buckets (id, name, public, file_size_limit)
values ('recognition', 'recognition', true, 524288)
on conflict (id) do nothing;

create policy "recognition rules are public"
    on storage.objects for select
    using (bucket_id = 'recognition');
