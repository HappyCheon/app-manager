-- ============================================================
-- 앱 관리 런처 · Supabase 테이블 (2026-12-24)
-- Supabase 대시보드 → SQL Editor 에 통째로 붙여 실행한다.
--
-- 저장하는 것: 앱 이름 · 주소 · 한 줄 설명 · 분류 · 상태 메모 · 정렬 순서
-- 저장하지 않는 것: 비밀번호 · 전화번호 · 주소 · 계정 이메일 같은 개인정보
-- 앱(브라우저)에는 anon(공개) 키만 넣는다. service_role 키는 절대 넣지 않는다.
-- ============================================================

create extension if not exists pgcrypto;

create table if not exists public.apps (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  url         text not null default '',
  description text not null default '',
  category    text not null default '기타',
  memo        text not null default '',
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

alter table public.apps enable row level security;

-- 이번 버전은 로그인 없이 공개 읽기 · 쓰기 (비밀 값은 넣지 않는 전제)
drop policy if exists apps_public_read on public.apps;
create policy apps_public_read on public.apps for select using (true);

drop policy if exists apps_public_insert on public.apps;
create policy apps_public_insert on public.apps for insert with check (true);

drop policy if exists apps_public_update on public.apps;
create policy apps_public_update on public.apps for update using (true) with check (true);

drop policy if exists apps_public_delete on public.apps;
create policy apps_public_delete on public.apps for delete using (true);

grant select, insert, update, delete on table public.apps to anon, authenticated;

create or replace function public.apps_touch() returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

drop trigger if exists apps_touch on public.apps;
create trigger apps_touch before update on public.apps
  for each row execute function public.apps_touch();

-- ------------------------------------------------------------
-- 처음 들어 둘 앱 8개 (앱의 기본 목록과 같은 아이디 · 같은 순서)
-- 이미 있는 줄은 건드리지 않는다.
-- ------------------------------------------------------------
insert into public.apps (id, name, url, description, category, memo, sort_order) values
  ('a1b2c3d4-0001-4000-8000-000000000001', '쇼츠 스튜디오', 'https://happycheon.github.io/shorts-studio/', '유튜브 쇼츠 대본·제목·SRT 제작', '유튜브', '', 1),
  ('a1b2c3d4-0002-4000-8000-000000000002', '목구멍 POS', 'https://happycheon.github.io/mokgumeong-pos/', '수라바야 매장 계산·영수증·장부', '매장', '', 2),
  ('a1b2c3d4-0003-4000-8000-000000000003', '체험단 관리', 'https://blogmanager-psi.vercel.app/', '체험단 현황·리뷰 관리', '체험단', '', 3),
  ('a1b2c3d4-0004-4000-8000-000000000004', '대본·지침서 보관함', 'pickle://mini-app?id=0e0f2bdc-03f5-427c-a783-e9728fa398a4', '채널별 대본·지침서 보관', '유튜브', '', 4),
  ('a1b2c3d4-0005-4000-8000-000000000005', '체험단 자동화', 'http://127.0.0.1:8765', 'PC에서만 동작', '체험단', '', 5),
  ('a1b2c3d4-0006-4000-8000-000000000006', 'AI 클래스 허브', '', '준비 중', '기타', '지시서 전달됨', 6),
  ('a1b2c3d4-0007-4000-8000-000000000007', '색깔 순서 기억', 'https://cccbbbsss1126.github.io/colormemory/', '미니 게임 · 색깔 순서 기억', '기타', '', 7),
  ('a1b2c3d4-0008-4000-8000-000000000008', '풍선 터트리기', 'https://cccbbbsss1126.github.io/balloon/', '미니 게임 · 풍선 터트리기', '기타', '', 8)
on conflict (id) do nothing;
