-- ============================================================================
-- 화살표 탈출 (Arrow Escape) — 글로벌 리더보드 & 채팅 스키마
-- ============================================================================
-- 사용 방법
--   1. https://supabase.com 에서 새 프로젝트를 만듭니다. (무료 플랜 가능)
--   2. 대시보드 왼쪽 메뉴의 "SQL Editor" → "New query" 를 엽니다.
--   3. 이 파일 전체를 붙여넣고 "Run" 을 누릅니다. (여러 번 실행해도 안전합니다)
--   4. Project Settings → API 에서 Project URL 과 anon(public) 키를 복사해
--      config.js 의 SUPABASE_URL / SUPABASE_ANON_KEY 에 붙여넣습니다.
--
-- 보안 원칙
--   * anon 키는 브라우저에 공개됩니다. 그래서 RLS(행 수준 보안)가 필수입니다.
--   * anon 에게는 SELECT(읽기)와 INSERT(쓰기)만 허용하고,
--     UPDATE / DELETE 정책은 만들지 않습니다. (지우기·수정 불가)
--   * service_role 키는 절대 웹 코드(config.js)에 넣지 마세요.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. leaderboard : 전 세계 TOP 10 랭킹
-- ----------------------------------------------------------------------------
create table if not exists public.leaderboard (
  id         bigserial primary key,
  nickname   text not null check (char_length(nickname) between 1 and 12),
  score      integer not null check (score > 0 and score <= 500000),
  floor      integer not null check (floor >= 1 and floor <= 999),
  country    text null check (country is null or char_length(country) <= 3),
  created_at timestamptz not null default now()
);

comment on table  public.leaderboard is '화살표 탈출 글로벌 리더보드 (anon: SELECT/INSERT만 허용)';
comment on column public.leaderboard.nickname is '플레이어 닉네임 (1~12자)';
comment on column public.leaderboard.score    is '무한 모드 점수 (0 < score <= 500000)';
comment on column public.leaderboard.floor    is '도달 층 (1~999)';
comment on column public.leaderboard.country  is '선택 입력: ISO 국가 코드 (예: KR). 비어 있어도 됩니다.';


-- ----------------------------------------------------------------------------
-- 2. chat_messages : 글로벌 채팅 (이모지 포함)
-- ----------------------------------------------------------------------------
create table if not exists public.chat_messages (
  id         bigserial primary key,
  nickname   text not null check (char_length(nickname) between 1 and 12),
  body       text not null check (char_length(body) between 1 and 80),
  is_emoji   boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table  public.chat_messages is '화살표 탈출 글로벌 채팅 (anon: SELECT/INSERT만 허용)';
comment on column public.chat_messages.body     is '메시지 본문 또는 이모지 (1~80자)';
comment on column public.chat_messages.is_emoji is '이모지 전용 메시지 여부 (크게 표시용)';


-- ----------------------------------------------------------------------------
-- 3. 인덱스
--    - 리더보드: 점수 높은 순, 동점이면 먼저 등록한 사람이 위 (created_at asc)
--    - 채팅: 최신순 20개 조회용
-- ----------------------------------------------------------------------------
create index if not exists leaderboard_score_idx
  on public.leaderboard (score desc, created_at asc);

create index if not exists chat_messages_created_at_idx
  on public.chat_messages (created_at desc);


-- ----------------------------------------------------------------------------
-- 4. RLS(Row Level Security) 활성화
-- ----------------------------------------------------------------------------
alter table public.leaderboard   enable row level security;
alter table public.chat_messages enable row level security;


-- ----------------------------------------------------------------------------
-- 5. 공개(anon) 정책 — SELECT 와 INSERT 만!
--    ※ UPDATE / DELETE 정책은 일부러 만들지 않습니다.
--      정책이 없으면 anon 은 수정·삭제를 할 수 없습니다.
--      (service_role 은 RLS 를 우회하므로 대시보드에서만 정리하세요.)
-- ----------------------------------------------------------------------------
drop policy if exists "leaderboard_public_select" on public.leaderboard;
create policy "leaderboard_public_select"
  on public.leaderboard
  for select
  to anon, authenticated
  using (true);

drop policy if exists "leaderboard_public_insert" on public.leaderboard;
create policy "leaderboard_public_insert"
  on public.leaderboard
  for insert
  to anon, authenticated
  with check (
    char_length(nickname) between 1 and 12
    and score > 0 and score <= 500000
    and floor >= 1 and floor <= 999
    and (country is null or char_length(country) <= 3)
  );

drop policy if exists "chat_messages_public_select" on public.chat_messages;
create policy "chat_messages_public_select"
  on public.chat_messages
  for select
  to anon, authenticated
  using (true);

drop policy if exists "chat_messages_public_insert" on public.chat_messages;
create policy "chat_messages_public_insert"
  on public.chat_messages
  for insert
  to anon, authenticated
  with check (
    char_length(nickname) between 1 and 12
    and char_length(body) between 1 and 80
  );


-- ----------------------------------------------------------------------------
-- 6. 테이블/시퀀스 권한 (Supabase 기본 권한과 동일하지만 명시적으로 보강)
--    실제 접근 제어는 위의 RLS 정책이 담당합니다.
-- ----------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant select, insert on public.leaderboard   to anon, authenticated;
grant select, insert on public.chat_messages to anon, authenticated;
grant usage, select on sequence public.leaderboard_id_seq   to anon, authenticated;
grant usage, select on sequence public.chat_messages_id_seq to anon, authenticated;


-- ----------------------------------------------------------------------------
-- 7. 실시간(Realtime) 라이브 업데이트 설정 — 선택 사항
-- ----------------------------------------------------------------------------
-- 이 웹 패키지는 가벼운 REST fetch 로 동작합니다.
--   * 리더보드: 순위표를 열 때마다 GET
--   * 채팅: 채팅창이 열려 있는 동안 5초마다 GET (폴링)
-- 별도의 실시간 구독(WebSocket)을 쓰고 싶다면 Supabase Realtime 을 켜세요.
--   1) 대시보드 → Database → Replication → "supabase_realtime" publication 에
--      leaderboard, chat_messages 두 테이블을 추가
--   2) 또는 SQL Editor 에서 아래 두 줄을 실행합니다. (한 번만; 이미 있으면 에러 무시)
--
--   alter publication supabase_realtime add table public.leaderboard;
--   alter publication supabase_realtime add table public.chat_messages;
--
--   ※ Realtime 으로 데이터를 받으려면 위의 SELECT 정책이 켜져 있어야 하며,
--     클라이언트에는 supabase-js 같은 실시간 구독 코드가 필요합니다.
--     (이 패키지의 index.html 은 supabase-js 없이 REST 만 사용합니다.)


-- ----------------------------------------------------------------------------
-- 8. (선택) 테스트용 데이터 — 확인 후 지워도 됩니다
-- ----------------------------------------------------------------------------
-- insert into public.leaderboard (nickname, score, floor) values ('테스터', 12000, 7);
-- insert into public.chat_messages (nickname, body, is_emoji) values ('테스터', '안녕!', false);
--
-- 확인:
-- select * from public.leaderboard order by score desc, created_at asc limit 10;
-- select * from public.chat_messages order by created_at desc limit 20;
--
-- 테스트 데이터 삭제(대시보드 SQL Editor = service_role 권한이라 가능):
-- delete from public.leaderboard where nickname = '테스터';
-- delete from public.chat_messages where nickname = '테스터';
