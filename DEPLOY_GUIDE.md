# 🌐 화살표 탈출 — 글로벌 웹 배포 가이드 (초보자용 5단계)

이 폴더(`arrow-escape-web/`)는 **그대로 웹에 올리면 바로 동작하는** 배포 패키지예요.
서버 코드나 빌드 도구 없이, 무료 서비스 2개(Supabase + 무료 정적 호스팅)만으로
전 세계 TOP 10 순위표(WR)와 글로벌 채팅이 켜진 웹 게임을 만들 수 있어요.

---

## 📦 0. 패키지 구성

| 파일 | 역할 | 웹에 올리나요? |
|---|---|---|
| `index.html` | 게임 본체 (최신 미니앱 버전 + 글로벌 서버 연결 코드 포함) | ✅ 올림 |
| `config.js` | Supabase 주소와 anon(공개) 키를 적는 설정 파일 | ✅ 올림 |
| `bgm.mp3` | 배경음악 | ✅ 올림 |
| `supabase_schema.sql` | Supabase에 만들 표·보안 정책 SQL (DB에만 실행, 웹에는 불필요) | ❌ 안 올려도 됨 |
| `DEPLOY_GUIDE.md` | 이 안내문 | ❌ 안 올려도 됨 |

> ⚠️ **핵심 규칙**: `index.html`, `config.js`, `bgm.mp3` 세 파일은 **항상 같은 폴더(사이트 최상위)** 에 있어야 해요.
> `index.html` 바로 옆에 `config.js`가 있어야 설정을 읽습니다.

**동작 방식 한눈에 보기**

- `config.js`의 `SUPABASE_URL` / `SUPABASE_ANON_KEY`가 **비어 있으면 → 로컬 모드**
  (이 기기 브라우저의 `localStorage`에만 점수·채팅 저장, 기존 미니앱과 동일)
- 두 값을 **채우면 → 글로벌 모드** (Supabase REST API로 전 세계 TOP 10·채팅 연결)
- 글로벌 모드라도 **네트워크 오류·서버 응답 실패 시 자동으로 로컬 기록으로 폴백**하고,
  순위표/채팅 안내 문구에 `⚠️ 서버 연결 실패` 상태가 표시됩니다.

---

## 1단계. Supabase 프로젝트 만들기 + SQL 실행 (약 5분)

1. <https://supabase.com> 에 접속해 무료 계정으로 로그인합니다.
2. **New project** 를 누르고:
   - **Project name**: 예) `arrow-escape`
   - **Database Password**: 자동 생성된 비밀번호를 안전한 곳에 저장 (나중에 직접 쓸 일은 거의 없어요)
   - **Region**: 가까운 지역 선택 (예: `Northeast Asia (Seoul)` 또는 `Tokyo`)
   - 플랜은 **Free** 그대로 두고 **Create new project** → 1~2분 기다립니다.
3. 프로젝트가 열리면 왼쪽 메뉴의 **SQL Editor** → **New query** 를 엽니다.
4. 이 패키지의 **`supabase_schema.sql` 파일 내용 전체**를 복사해서 붙여넣고 **Run** (또는 Ctrl+Enter)을 누릅니다.
   - 여러 번 실행해도 안전하게 작성되어 있어요.
5. 확인:
   - 왼쪽 **Table Editor** 에 `leaderboard`, `chat_messages` 두 표가 보이면 성공!
   - 두 표 모두 **RLS Enabled** 표시가 있어야 합니다.
   - 정책은 "누구나 읽기(SELECT) + 누구나 등록(INSERT)"만 있고, **수정(UPDATE)·삭제(DELETE) 정책은 없습니다.**
     (그래서 anon 키가 공개되어도 남의 기록을 고치거나 지울 수 없어요.)

> 💡 SQL이 만드는 것: `leaderboard`(닉네임 1~12자, 점수 1~500,000, 층 1~999, 국가 선택),
> `chat_messages`(닉네임 1~12자, 본문 1~80자, 이모지 여부), 점수/시간 정렬용 인덱스,
> RLS 정책, 그리고 실시간(Realtime) 구독을 켜는 방법 주석.

---

## 2단계. `config.js` 에 주소와 anon 키 넣기 (약 2분)

1. Supabase 대시보드에서 **⚙️ Project Settings → API** (최신 UI에서는 **Project Settings → Data API** 또는 **API Keys**) 로 이동합니다.
2. 두 값을 복사합니다.
   - **Project URL** — 예: `https://abcdefghijklmn.supabase.co`
   - **anon / public 키** — `eyJ...` 로 시작하는 긴 문자열
     (새 UI에서 `sb_publishable_...` 키만 보인다면, **Legacy anon, service_role API keys** 탭의 `anon` 키를 복사해도 되고
      `sb_publishable_...` 키를 그대로 넣어도 됩니다. 코드가 둘 다 지원해요.)
3. 이 폴더의 **`config.js`** 를 메모장/VS Code 등으로 열어서 아래 두 줄에 붙여넣고 저장합니다.

   ```js
   window.ARROW_CONFIG = {
     SUPABASE_URL: "https://abcdefghijklmn.supabase.co",
     SUPABASE_ANON_KEY: "eyJhbGciOi...여기에 anon 키..."
   };
   ```

4. `config.js` 는 **`index.html` 과 같은 폴더에** 그대로 둡니다. (파일 이름·대소문자 그대로 `config.js`)

> 🚫 **절대 하지 말 것**
> - `service_role` 키(관리자 키)를 `config.js` 에 넣지 마세요. 이 파일은 웹에 그대로 공개됩니다.
> - DB 비밀번호, JWT secret 등 비밀 값도 적지 마세요.
> - `anon` 키는 원래 브라우저에 공개되는 공개 키이고, 실제 보안은 1단계의 RLS 정책이 담당합니다.
> - URL 끝에 `/` 는 붙이지 마세요. (코드가 자동으로 정리하긴 하지만 붙이지 않는 게 깔끔합니다.)

---

## 3단계. 무료 호스팅에 올리기 — 아래 중 **하나만** 고르세요

세 방법 모두 **무료**이고 HTTPS가 자동으로 켜집니다. 파일은 3개(`index.html`, `config.js`, `bgm.mp3`)만 올리면 됩니다.

### 방법 A. GitHub Pages (가장 흔한 방법)

1. <https://github.com> 로그인 → 오른쪽 위 **+ → New repository**
   - Repository name: 예) `arrow-escape-web`
   - **Public** 선택 → **Create repository**
2. 저장소 페이지에서 **Add file → Upload files** 를 누르고
   `index.html`, `config.js`, `bgm.mp3` 세 파일을 끌어다 놓습니다.
   → 아래 **Commit changes** 클릭 (업로드가 끝날 때까지 기다리세요)
3. 저장소 상단 **Settings → Pages**
   - **Build and deployment → Source**: `Deploy from a branch`
   - **Branch**: `main` / `/ (root)` 선택 → **Save**
4. 1~3분 뒤 같은 화면에 주소가 나옵니다:
   `https://<깃허브아이디>.github.io/arrow-escape-web/`
   → 이 주소를 브라우저에서 열면 게임이 실행됩니다. 🎉

> ⚠️ `index.html` 이 저장소 최상위에 있어야 합니다. 폴더째 업로드해서 `arrow-escape-web/arrow-escape-web/index.html` 처럼 한 단계 더 들어가면 안 돼요.

### 방법 B. Cloudflare Pages (가장 빠른 드래그 앤 드롭)

1. <https://dash.cloudflare.com> 로그인 → 왼쪽 **Workers & Pages → Create → Pages**
2. **Upload assets** (Direct Upload) 선택 → 프로젝트 이름 입력(예: `arrow-escape`) → **Create project**
3. `index.html`, `config.js`, `bgm.mp3` 를 끌어다 놓고 **Deploy site**
4. 잠시 후 `https://arrow-escape.pages.dev` 같은 주소가 발급됩니다.
   - Git 연결을 원하면: **Connect to Git** → 저장소 선택 → Framework preset `None`,
     Build command 비움, Build output directory `/` → Save and Deploy

### 방법 C. Vercel

1. <https://vercel.com> 로그인 → **Add New → Project**
2. 위 GitHub 저장소(`arrow-escape-web`)를 연결(Import)합니다.
   - Framework Preset: **Other**
   - Build Command: 비움 / Output Directory: `.` (루트)
   - → **Deploy**
3. `https://arrow-escape-web.vercel.app` 주소가 발급됩니다.

> 💡 **커스텀 도메인**은 나중에 각 서비스의 Domains 설정에서 연결하면 됩니다(무료).
> 이 패키지는 순수 정적 파일이라 빌드 명령이나 서버 설정이 전혀 필요 없습니다.

---

## 4단계. 배포 후 WR(순위표) · 채팅 동작 테스트 (약 10분)

강력 추천: **올리기 전에 내 컴퓨터에서 먼저 테스트**하세요.

```bash
# arrow-escape-web 폴더에서 실행
python3 -m http.server 8000
# 브라우저에서 http://localhost:8000 열기
```

> `index.html`을 파일 탐색기에서 더블클릭(`file://`)으로 열면 일부 브라우저에서 `config.js` 로딩·네트워크 요청이 제한될 수 있어요. **반드시 로컬 서버나 배포 주소(http/https)로** 여세요.

### ✅ 체크리스트

**1) 로컬 모드 (config.js 가 비어 있을 때)**
- [ ] 순위표(WR 배너 또는 🏆 버튼)를 열면 안내 문구에
      "config.js에 Supabase 주소와 anon 키를 넣으면 전 세계 TOP 10이 실시간으로 연결돼요…" 가 보인다.
- [ ] 한 판 플레이 → 게임 오버 → 닉네임 입력 → **등록** → 순위표에 내 기록이 보인다. (새로고침해도 유지)
- [ ] 💬 채팅 → 메시지·이모지 전송 → 채팅 목록에 보인다. (새로고침해도 유지)

**2) 글로벌 모드 (config.js 에 URL·anon 키 입력 후 새로고침)**
- [ ] 페이지를 새로고침하면 순위표/채팅 안내 문구 끝에 **"🌐 지금 글로벌 서버에 연결됨."** 이 붙는다.
- [ ] 한 판 플레이 → 게임 오버 → **등록** →
      Supabase 대시보드 **Table Editor → leaderboard** 에 새 행(닉네임·score·floor)이 생겼는지 확인.
- [ ] 순위표를 다시 열거나 WR 배너를 보면 서버의 1위 기록이 표시된다.
      (다른 브라우저/시크릿 창/휴대폰에서 같은 주소를 열어 **같은 순위표**가 보이면 진짜 글로벌 모드!)
- [ ] 💬 채팅 → 메시지와 이모지 전송 →
      **Table Editor → chat_messages** 에 행이 생기고, 다른 창의 채팅창에 **5초 이내** 나타난다.
      (채팅창이 열려 있는 동안 5초마다 자동으로 새 메시지를 확인합니다.)
- [ ] 순위표를 열 때마다 서버에서 최신 TOP 10을 다시 불러온다.

**3) 장애 폴백 테스트 (꼭 해 보세요)**
- [ ] `config.js` 의 `SUPABASE_URL` 을 일부러 틀린 주소(예: `https://xxx.supabase.co`)로 바꾸고 새로고침
      → 안내 문구에 **"⚠️ 서버 연결 실패 — 이 기기의 로컬 기록/채팅으로 표시 중."** 이 붙고,
        게임·순위표·채팅은 로컬 기록으로 계속 동작한다. (약 6초 안에 실패 처리 후 폴백)
- [ ] 테스트가 끝나면 `config.js` 를 올바른 값으로 되돌립니다.

**4) 자주 겪는 문제와 해결**
| 증상 | 원인 / 해결 |
|---|---|
| `401` / `403` 오류 | anon 키 복사 오류(앞뒤 공백·따옴표) 또는 SQL 미실행. `supabase_schema.sql` 을 다시 Run 하고 키를 다시 붙여넣기 |
| `404` / `relation does not exist` | SQL Editor에서 스키마가 실행되지 않음 → 1단계 4번 다시 실행 |
| `400` (Bad Request) | DB 제약 위반: 닉네임 1~12자, 점수 1~500,000, 층 1~999, 메시지 1~80자 확인 |
| 계속 로컬 모드로 보임 | `config.js` 파일 이름/위치 확인( index.html 과 같은 폴더 ), 저장 후 **강력 새로고침**(Ctrl+Shift+R) |
| 안내 문구에 ⚠️ 연결 실패 | Supabase 프로젝트가 일시정지(pause)되었는지 대시보드에서 확인 (무료 플랜은 한동안 미사용 시 일시정지됨 → Restore) |

브라우저 개발자 도구(**F12 → Console / Network**)를 열어 두면 오류 원인을 바로 볼 수 있어요.

---

## 5단계. 출시·확장 전에 꼭 확인하세요 (안티치트 · 요청 제한 · 등급)

지금 구조는 **가볍게 시작하기 위한 프로토타입 수준**이에요. 사람이 많이 모이기 전에 아래를 꼭 점검하세요.

### 🛡️ 안티치트 / 어뷰징 방지
- **anon 키는 공개됩니다.** 누구나 브라우저 밖에서 직접 API를 호출해 점수·채팅을 INSERT할 수 있고,
  클라이언트가 계산한 점수는 조작될 수 있어요. 지금 SQL의 CHECK 제약(점수 상한 500,000 등)은
  "말이 안 되는 값"만 막아 줄 뿐, 정상 범위의 조작까지는 못 막습니다.
- 단기 대응:
  - Supabase 대시보드의 **Rate Limits / API 요청 제한** 설정, 이상 트래픽 모니터링(Logs)
  - 채팅 도배 방지: 같은 닉네임/IP의 분당 전송 횟수 제한(클라이언트 쿨다운 + 서버 측 제한)
  - Cloudflare를 앞에 두면 **WAF · Bot Fight Mode · Turnstile(사람 확인)** 을 붙일 수 있어요.
- 본격 대응(공개 출시용):
  - **Supabase Edge Function(서버 측 검증)** 을 두고, 클라이언트가 점수를 직접 INSERT하지 못하게
    INSERT 정책을 닫은 뒤(또는 RPC/Edge Function 경유로만 쓰기) 서버에서 게임 시드·플레이 시간·점수 상한을 검증
  - 채팅: **금칙어 필터**, 신고/차단, 닉네임 사칭 방지, 운영자 모더레이션(삭제는 service_role로만)
  - 리더보드: 상위 기록 재검증, 시즌 초기화 배치
- `service_role` 키는 절대 `config.js`·`index.html`·저장소에 넣지 말고, 실수로 올렸다면 Supabase에서 즉시 **키 재발급(rotate)** 하세요.

### ⚖️ 게임 등급 · 법적 체크
- **국내 공개 서비스**: 게임산업법상 게임물 등급분류가 필요할 수 있습니다.
  게임물관리위원회(GRAC)의 **자체등급분류 / 등급분류** 대상 여부를 확인하고, 등급 표시를 페이지에 넣으세요.
  (청소년 이용가·전체이용가 여부, 확률형 아이템 여부 — 현재 상점의 보석 충전은 "테스트 UI"이므로
   실제 결제를 붙이면 확률형 아이템·인앱결제 고지 대상이 됩니다.)
- **해외·앱스토어**: IARC 등 연령 등급 설문, 스토어 정책(로그인·결제·채팅) 확인.
- **채팅 기능**: 청소년 보호를 위한 신고·차단 절차와 이용약관(금지 행위, 제재)을 마련하세요.
- **개인정보**: 글로벌 모드에서는 **닉네임·점수·채팅이 Supabase 서버에 저장되어 모든 이용자에게 공개**됩니다.
  - 개인정보처리방침 게시(수집 항목, 목적, 보관 기간, 국외 이전: Supabase 리전, 문의처)
  - 실명·연락처 등 민감정보를 입력하지 말라고 안내(게임 내 동의 문구에도 반영되어 있음)
  - 미성년자 이용 안내, 채팅 내용 보관·삭제 요청 절차 마련
- **저작권/라이선스**: `bgm.mp3`(직접 만든 곡인지, 사용권 확인), 폰트( Pretendard 등 ) 라이선스 확인.
- **비용/한도**: Supabase 무료 플랜의 DB 저장량·트래픽·동시 연결 한도를 확인하고, 넘칠 것 같으면 Pro 플랜을 검토하세요.
  채팅은 5초 폴링이라 사용자가 많아지면 요청 수가 늘어납니다 — 필요하면 Supabase Realtime 구독으로 전환하세요
  (방법은 `supabase_schema.sql` 7번 주석 참고).

---

## 🔧 참고: 글로벌 연결이 실제로 하는 일

| 기능 | 요청 | 비고 |
|---|---|---|
| WR 배너 · TOP 10 순위표 | `GET /rest/v1/leaderboard?select=nickname,score,floor,created_at&order=score.desc,created_at.asc&limit=10` | 순위표를 열 때마다 최신 목록 조회 |
| 점수 등록 | `POST /rest/v1/leaderboard` (`{ nickname, score, floor }`) | 로컬 저장 후 서버에도 등록, 실패 시 로컬만 유지 |
| 채팅 불러오기 | `GET /rest/v1/chat_messages?select=nickname,body,is_emoji,created_at&order=created_at.desc&limit=20` | 최신 20개, 채팅창이 열려 있는 동안 5초마다 |
| 채팅 보내기 | `POST /rest/v1/chat_messages` (`{ nickname, body, is_emoji }`) | 실패 시 로컬 채팅으로 폴백 |

- 모든 요청은 `apikey: <anon key>` 헤더를 사용합니다(레거시 JWT anon 키는 `Authorization: Bearer` 헤더도 함께 전송).
- 요청 타임아웃은 6초이며, 실패·타임아웃 시 로컬 모드로 자동 폴백합니다.
- 설정 전(빈 값)에는 네트워크 요청을 전혀 보내지 않습니다.

---

## 📋 배포 전 최종 체크리스트

- [ ] `supabase_schema.sql` 실행 → `leaderboard`, `chat_messages` 표 + **RLS Enabled** 확인
- [ ] `config.js` 에 Project URL 과 **anon(public)** 키만 입력 (service_role 키 아님!)
- [ ] `index.html`, `config.js`, `bgm.mp3` 세 파일이 같은 폴더(사이트 루트)에 업로드됨
- [ ] 배포 주소에서 WR 등록 → Supabase Table Editor에 행 생성 확인
- [ ] 다른 기기에서 같은 순위표·채팅이 보이는지 확인
- [ ] `config.js` 를 일부러 틀리게 해서 로컬 폴백 동작 확인 후 원복
- [ ] 출시 전 안티치트/요청 제한·게임 등급·개인정보처리방침 점검
