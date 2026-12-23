# 앱 관리 런처

내가 바이브코딩으로 만든 앱들을 한 화면에서 보고, 눌러서 여는 웹앱입니다. 설치 없이 브라우저에서 바로 쓰고, 목록은 **Supabase**와 이 기기(localStorage)에 함께 저장되어 폰과 PC가 같은 목록을 씁니다.

- 주소: https://happycheon.github.io/app-manager/
- 저장 구조: 순수 HTML5 · CSS3 · 바닐라 JS 한 파일(`index.html`), 빌드 도구 없음, 외부 라이브러리·폰트·CDN 없음

## 하는 일

- **앱 카드**: 이름 · 한 줄 설명 · 분류 배지 · [열기 ↗] 버튼(새 탭). 카드마다 **상태 메모**(예: `다음: 3화`)를 카드 안에서 바로 고칠 수 있습니다.
- **앱 추가 · 수정 · 삭제**: 이름, 주소, 한 줄 설명, 분류, 상태 메모. `pickle://` 앱 링크, `http://127.0.0.1:8765` 같은 로컬 주소도 그대로 씁니다. 주소가 없으면 ‘준비 중’으로 표시합니다.
- **거르기 · 검색**: 전체 · 유튜브 · 체험단 · 매장 · 기타(직접 만든 분류 포함) 칩과 이름 검색. 맨 위에 앱 개수(`앱 8개`)를 보여 줍니다.
- **JSON 내보내기 · 불러오기**: 목록 전체를 `앱관리_런처_YYYY-MM-DD.json` 파일로 내려받고, 파일을 골라 목록을 통째로 바꿉니다.
- **폰·PC 동기화 (Supabase)**: 켜면 Supabase에서 읽고, 추가·수정·삭제·메모 변경을 Supabase에 씁니다. 인터넷이 끊기면 이 기기에 먼저 저장해 두고, 다시 연결되면 자동으로 맞춥니다. 다른 기기에서 바꾼 내용은 탭으로 돌아올 때 다시 읽습니다.

## 처음 들어 있는 앱 (시드 8개)

| 분류 | 앱 | 주소 |
|---|---|---|
| 유튜브 | 쇼츠 스튜디오 | https://happycheon.github.io/shorts-studio/ |
| 매장 | 목구멍 POS | https://happycheon.github.io/mokgumeong-pos/ |
| 체험단 | 체험단 관리 | https://blogmanager-psi.vercel.app/ |
| 유튜브 | 대본·지침서 보관함 | `pickle://mini-app?id=0e0f2bdc-03f5-427c-a783-e9728fa398a4` |
| 체험단 | 체험단 자동화 (PC 전용) | http://127.0.0.1:8765 |
| 기타 | AI 클래스 허브 (준비 중) | — (메모: 지시서 전달됨) |
| 기타 | 색깔 순서 기억 | https://cccbbbsss1126.github.io/colormemory/ |
| 기타 | 풍선 터트리기 | https://cccbbbsss1126.github.io/balloon/ |

## Supabase

- 프로젝트: `mokgumeong-pos-test` — `https://bvfvmzrhneusucviacpc.supabase.co`
- 테이블: `public.apps` (id, name, url, description, category, memo, sort_order, created_at, updated_at)
- 스키마 · RLS 정책 · 시드 SQL: [`supabase/schema.sql`](supabase/schema.sql)
  - RLS: 로그인 없이 공개 읽기 · 쓰기(select / insert / update / delete). 비밀 값은 넣지 않는 전제입니다.
- 페이지에는 **anon(공개) 키만** 들어 있습니다. `service_role`(비밀) 키는 절대 넣지 않습니다.
- 키가 없거나 연결을 끄면 이 기기의 localStorage 목록 + JSON 백업으로 그대로 동작합니다. 페이지 맨 위 `☁️` 칩을 눌러 프로젝트 주소와 anon 키를 넣거나 뺄 수 있습니다.
- 개인정보 금지: 앱 이름 · 주소 · 한 줄 설명 · 분류 · 상태 메모만 저장합니다. 전화번호 · 주소 · 계정 이메일 · 비밀번호는 넣지 않습니다.

### 다른 Supabase 프로젝트에 붙이려면

1. Supabase 대시보드 → **SQL Editor** 에 `supabase/schema.sql` 을 붙여 실행합니다.
2. **Project Settings → API Keys** 에서 `anon` 키를 복사합니다.
3. 페이지 맨 위 `☁️` 칩 → 프로젝트 주소(`https://xxxx.supabase.co`)와 anon 키를 넣고 **[저장하고 연결]**.

## 파일 구성

```
index.html            화면 · 동작 전부 (한 파일)
supabase/schema.sql   apps 테이블 · RLS 정책 · 시드 SQL
.nojekyll             GitHub Pages 그대로 올리기
README.md
```

## 배포

`main` 브랜치에 push하면 GitHub Pages(`https://happycheon.github.io/app-manager/`)에 반영됩니다.
저장소 **Settings → Pages → Build and deployment → Source** 는 `Deploy from a branch` · `main` · `/ (root)` 입니다.

## 저장 방식 메모

- 로컬: `localStorage`의 `haengbok_app_launcher_v1` (목록 · 변경 번호 · 마지막 동기화 시각)
- Supabase 설정: `localStorage`의 `haengbok_app_launcher_supabase_v1` (프로젝트 주소 · anon 키 · 켜짐 여부)
- 동기화: 켤 때 Supabase에서 읽기 → 변경마다 해당 줄만 쓰기(POST · PATCH · DELETE) → 실패하면 `rev`가 뒤처져 다음 기회에 이 기기 목록 전체를 다시 올림. JSON 불러오기는 전체를 바꾸므로 클라우드 전체를 교체.
- 공개 테이블이라 링크를 아는 사람은 누구나 읽고 쓸 수 있습니다. 비밀 정보를 넣지 마세요.
