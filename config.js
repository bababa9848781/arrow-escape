/* ============================================================
   화살표 탈출 (Arrow Escape) — 글로벌 서버 설정 파일
   ============================================================

   이 파일은 index.html 과 "같은 폴더"에 두고, 웹에 그대로 공개됩니다.
   여기에는 절대 비밀 값을 적지 마세요.

   ■ 어디에 있는 값을 붙여넣나요?
     1) https://supabase.com 에서 프로젝트를 만듭니다. (무료 플랜으로 충분)
     2) Supabase 대시보드 왼쪽 아래 ⚙️ Project Settings → API
        (또는 Project Settings → Data API) 페이지를 엽니다.
     3) "Project URL" 값을 복사해 아래 SUPABASE_URL 에 붙여넣습니다.
        예) "https://abcdefghijklmn.supabase.co"   ← 끝에 / 는 붙이지 마세요.
     4) "Project API keys" 중 "anon" / "public" 키를 복사해
        아래 SUPABASE_ANON_KEY 에 붙여넣습니다.
        (anon 키는 브라우저에 공개되어도 되는 공개 키입니다.
         실제 보안은 supabase_schema.sql 의 RLS 정책이 담당합니다.)
     5) 저장한 뒤 웹사이트를 새로고침하면 자동으로 글로벌 모드가 켜집니다.

   ■ ⚠️ 절대 넣으면 안 되는 것
     - service_role 키 (관리자 권한 — 공개되면 DB 전체가 위험합니다)
     - 데이터베이스 비밀번호, JWT secret, 개인 액세스 토큰 등 비밀 값
     이 파일은 누구나 열어 볼 수 있으므로 비밀 값은 절대 적지 마세요.

   ■ 값을 비워 두면?
     - SUPABASE_URL 이나 SUPABASE_ANON_KEY 가 비어 있으면 게임은 자동으로
       "로컬 모드"(이 기기의 localStorage 에만 기록·채팅 저장)로 동작합니다.
     - 글로벌 모드에서도 네트워크 오류가 나면 로컬 모드로 자동 폴백합니다.
   ============================================================ */

window.ARROW_CONFIG = { SUPABASE_URL: "", SUPABASE_ANON_KEY: "" };
