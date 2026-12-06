-- キレトコ データベース設定
-- Supabase の「SQL Editor」にこのファイルの中身を全部貼り付けて「Run」を押すだけでOKです。

-- お店・施設
create table if not exists places (
  id text primary key,
  name text not null check (char_length(name) between 1 and 60),
  area text not null check (char_length(area) between 1 and 30),
  created_at timestamptz not null default now()
);

-- トイレ（お店の中の「3F 女性用」など）
create table if not exists toilets (
  id text primary key,
  place_id text not null references places(id) on delete cascade,
  label text not null check (char_length(label) between 1 and 40),
  kind text not null check (kind in ('女性用','男性用','男女共用','多目的')),
  created_at timestamptz not null default now()
);

-- 来店報告（1人1トイレにつき1日1回まで）
create table if not exists visits (
  id bigint generated always as identity primary key,
  toilet_id text not null references toilets(id) on delete cascade,
  place_id text not null references places(id) on delete cascade,
  v smallint not null check (v between 0 and 2),            -- 0=イマイチ 1=ふつう 2=綺麗
  feats text[] not null default '{}' check (cardinality(feats) <= 20),
  slot text not null check (slot in ('朝','昼','夕方','夜')),
  weekend boolean not null,
  device text not null check (char_length(device) between 8 and 64),
  day date not null default ((now() at time zone 'Asia/Tokyo')::date),
  comment text check (comment is null or char_length(comment) <= 300),
  created_at timestamptz not null default now(),
  unique (toilet_id, device, day)
);
create index if not exists visits_toilet_idx on visits (toilet_id);

-- だれでも読める・書ける（ログイン不要）。消したり書き換えたりはできない。
alter table places  enable row level security;
alter table toilets enable row level security;
alter table visits  enable row level security;

drop policy if exists "read places"  on places;   create policy "read places"  on places  for select using (true);
drop policy if exists "add places"   on places;   create policy "add places"   on places  for insert with check (true);
drop policy if exists "read toilets" on toilets;  create policy "read toilets" on toilets for select using (true);
drop policy if exists "add toilets"  on toilets;  create policy "add toilets"  on toilets for insert with check (true);
drop policy if exists "read visits"  on visits;   create policy "read visits"  on visits  for select using (true);
drop policy if exists "add visits"   on visits;   create policy "add visits"   on visits  for insert with check (comment is null);

-- サイトからデータを読み書きできるようにする（「新しいテーブルへのAPIアクセス」がオフでも動くように）
grant usage on schema public to anon, authenticated;
grant select, insert on places, toilets to anon, authenticated;
grant insert on visits to anon, authenticated;
grant usage, select on all sequences in schema public to anon, authenticated;

-- 報告者の端末IDは外から読めないようにする
revoke select on visits from anon, authenticated;
grant select (id, toilet_id, place_id, v, feats, slot, weekend, day, comment, created_at) on visits to anon, authenticated;

-- 「ひとこと」は自分の報告にだけ、あとから1回だけ追加できる
create or replace function add_comment(p_id bigint, p_device text, p_comment text)
returns void language sql security definer set search_path = public as $$
  update visits set comment = left(trim(p_comment), 300)
  where id = p_id and device = p_device and comment is null and char_length(trim(p_comment)) > 0;
$$;
revoke all on function add_comment(bigint, text, text) from public;
grant execute on function add_comment(bigint, text, text) to anon, authenticated;

-- 位置情報（お店のだいたいの場所。100m単位に丸めて保存。「近い順」に使う）
alter table places add column if not exists lat double precision check (lat is null or lat between -90 and 90);
alter table places add column if not exists lng double precision check (lng is null or lng between -180 and 180);
create or replace function set_place_location(p_id text, p_lat double precision, p_lng double precision)
returns void language sql security definer set search_path = public as $$
  update places set lat = round(p_lat::numeric, 3), lng = round(p_lng::numeric, 3)
  where id = p_id and lat is null;
$$;
revoke all on function set_place_location(text, double precision, double precision) from public;
grant execute on function set_place_location(text, double precision, double precision) to anon, authenticated;

-- 設備の項目を増やしたときのための上限変更（2026-12 追加）
alter table visits drop constraint if exists visits_feats_check;
alter table visits add constraint visits_feats_check check (cardinality(feats) <= 20);
