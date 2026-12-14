-- Shared recognition database (.claude/plans/shared-recognition.md): the labels
-- users save, pooled by device fingerprint (features/recognition/
-- fingerprint.dart), so a device one person named can be named for others.
--
--   vote_recognition  a signed-in account says what a fingerprint is; one vote
--                     per account and fingerprint, an empty label takes it back.
--   recognize         the answers for a batch of fingerprints. Brand, model and
--                     OS are tallied separately, and each is returned only when
--                     at least 3 accounts voted on it and 2/3 of them agree.
--
-- Votes are never readable by clients: they pair a fingerprint with an account.
-- Deleting the account takes its votes with it (on delete cascade).

create table public.recognition_votes (
    fingerprint text not null check (length(fingerprint) <= 1024),
    account_id  uuid not null references auth.users on delete cascade,
    brand       text check (length(brand) <= 64),
    model       text check (length(model) <= 128),
    os          text check (length(os) <= 64),
    voted_at    timestamptz not null default now(),
    primary key (fingerprint, account_id)
);
create index recognition_votes_account_idx on public.recognition_votes (account_id);

-- RLS on, no policies. Only the RPCs touch it.
alter table public.recognition_votes enable row level security;
revoke all on public.recognition_votes from anon, authenticated;

-- Anonymous users can look up but not vote, so one person can't vote many
-- times without creating accounts.
create function public.vote_recognition(p_fingerprint text, p_brand text, p_model text, p_os text)
returns void
language plpgsql volatile security definer set search_path = ''
as $$
declare
    v_user  uuid := auth.uid();
    v_brand text := nullif(btrim(p_brand, E' \t\r\n'), '');
    v_model text := nullif(btrim(p_model, E' \t\r\n'), '');
    v_os    text := nullif(btrim(p_os, E' \t\r\n'), '');
begin
    if not exists (select 1 from auth.users u where u.id = v_user and not coalesce(u.is_anonymous, false)) then
        raise exception 'account_required' using errcode = '28000';
    end if;
    if nullif(btrim(p_fingerprint), '') is null or length(p_fingerprint) > 1024 then
        raise exception 'invalid fingerprint' using errcode = '22023';
    end if;
    if length(v_brand) > 64 or length(v_model) > 128 or length(v_os) > 64 then
        raise exception 'label too long' using errcode = '22023';
    end if;

    if v_brand is null and v_model is null and v_os is null then
        delete from public.recognition_votes v where v.fingerprint = p_fingerprint and v.account_id = v_user;
        return;
    end if;

    insert into public.recognition_votes (fingerprint, account_id, brand, model, os)
    values (p_fingerprint, v_user, v_brand, v_model, v_os)
    on conflict (fingerprint, account_id) do update set
        brand = excluded.brand, model = excluded.model, os = excluded.os, voted_at = now();
end
$$;

-- One row per fingerprint with at least one agreed field. Spellings that differ
-- only in case count together; the most common one is returned. Callable by
-- anonymous sessions too (they have the authenticated role).
create function public.recognize(p_fingerprints text[])
returns table (fingerprint text, brand text, model text, os text)
language plpgsql stable security definer set search_path = ''
as $$
begin
    if cardinality(p_fingerprints) > 256 then
        raise exception 'at most 256 fingerprints per call' using errcode = '22023';
    end if;

    return query
    with votes as (
        select v.fingerprint as fp, f.field, f.value
        from public.recognition_votes v
        cross join lateral (values ('brand', v.brand), ('model', v.model), ('os', v.os)) as f (field, value)
        where v.fingerprint = any (p_fingerprints) and f.value is not null
    ),
    tally as (
        select t.fp, t.field,
               mode() within group (order by t.value) as value,
               count(*) as agreeing,
               sum(count(*)) over (partition by t.fp, t.field) as voters
        from votes t
        group by t.fp, t.field, lower(t.value)
    )
    select w.fp,
           max(w.value) filter (where w.field = 'brand'),
           max(w.value) filter (where w.field = 'model'),
           max(w.value) filter (where w.field = 'os')
    from tally w
    where w.voters >= 3 and w.agreeing * 3 >= w.voters * 2
    group by w.fp;
end
$$;

revoke execute on function public.vote_recognition(text, text, text, text) from public, anon;
grant execute on function public.vote_recognition(text, text, text, text) to authenticated;
revoke execute on function public.recognize(text[]) from public, anon;
grant execute on function public.recognize(text[]) to authenticated;

notify pgrst, 'reload schema';
