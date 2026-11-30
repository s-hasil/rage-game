-- ASTRIXAL leaderboard: show each player's most recent completed run score.
-- Safe public projection only; no user IDs or raw score history are exposed.
-- This replaces the existing leaderboard view and preserves all profiles/scores.

begin;

create or replace view public.leaderboard
with (security_invoker = false)
as
select
  p.username,
  p.avatar_url,
  latest.score::integer as high_score,
  latest.created_at as last_played
from public.profiles p
join lateral (
  select s.score, s.created_at
  from public.scores s
  where s.user_id = p.id
  order by s.created_at desc, s.id desc
  limit 1
) latest on true;

revoke all on public.leaderboard from public;
grant select on public.leaderboard to anon, authenticated;

commit;

-- The existing frontend reads high_score, so no client-side schema change is needed.
-- It now contains the latest score, not the player's all-time maximum.
