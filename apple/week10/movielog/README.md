# MovieLog — 10주차 (릴리스 준비 · Android 릴리스 APK)

10주차는 새 기능 대신, 1~9주차 기능이 **설치 파일(release) 안에서도 똑같이 동작하는지** 확인했습니다.
공개 출시가 아니며, `https://workbook.devnoco.com`은 학습용 참조 서버로만 사용합니다.

## 10주차에 한 것

| 항목 | 내용 |
| --- | --- |
| 앱 아이콘 | `flutter_launcher_icons`(dev) — 원본 `assets/icon/app_icon.png`(로고 + MovieLog 글자, Figma 앱 아이콘 목표), Android 어댑티브 아이콘 포함 |
| 네이티브 Splash | `flutter_native_splash`(dev) — 배경 `#FAF9F5`, 가운데 이미지는 앱 아이콘 그대로. Android 12+는 런처 아이콘 표시 |
| 앱 정보 화면 | `/my/about` (하단 탭 없이 push), 마이페이지 헤더 ⓘ → 버전(`package_info_plus`), TMDB 공식 로고와 출처 문구, 라이선스 |
| 글자 스타일 | 1주차 textTheme 값을 `lib/theme/app_text_styles.dart`(`AppTextStyles`)로 분리하고 `AppTheme`이 그 값을 사용. 앱 정보 화면은 `TextStyle`을 새로 만들지 않고 `AppTextStyles` + `copyWith`만 사용 |
| 앱 정보 | 이름 `MovieLog`, 버전 `1.0.0+1`, Android `applicationId` / iOS Bundle ID `com.makeus.movielog.app`, `namespace` `com.makeus.movielog` |
| 권한 | `AndroidManifest.xml`(main)에 `INTERNET` 추가 — debug·profile에만 있어 release에서 API가 실패하는 문제 예방 |
| 서명 | `android/key.properties`의 upload keystore로 release 서명(파일이 없으면 debug 키 + 빌드 경고). keystore는 프로젝트 밖에 보관 |
| 민감정보 | `.env`, `key.properties`, `*.jks`, `*.keystore`, `*.p8`, `*.p12`, `*.mobileprovision`은 Git 제외 |

> `.env`는 Git에 올라가지 않을 뿐 **APK 안에는 그대로 들어갑니다.** `unzip -p app-release.apk assets/flutter_assets/.env`로 꺼낼 수 있음을 확인했습니다(값은 기록하지 않음).
> TMDB Read Access Token은 읽기 전용이라 학습용으로 포함했지만, 실제 서비스에서는 서버(Proxy)를 거쳐야 합니다. APK를 공유하면 토큰도 함께 전달됩니다.

## 10주차 검증 기록

`빌드 성공 / 설치 성공 / 실행 성공 / 기능 검증 성공`을 나눠 적고, 확인하지 않은 것은 `미검증`으로 둡니다.

### 자동 검증 (2026-11-30)

| 명령 | 결과 |
| --- | --- |
| `flutter clean` → `flutter pub get` | 성공 |
| `flutter analyze` | No issues found |
| `flutter test` | 297개 통과 (10주차 About 테스트 7개 포함) |

> Smoke Test 뒤에 `AppTextStyles`를 분리해 release APK를 다시 빌드했습니다. analyze·test 통과, 같은 upload 키 지문, 로그인 화면 글자 모양이 분리 전과 같은 것을 확인했습니다.

### 릴리스 빌드 (Android)

| 산출물 | 결과 |
| --- | --- |
| `flutter build apk --release` → `app-release.apk` (58.2MB) | 빌드 성공 |
| `--split-per-abi` → armeabi-v7a 19.3MB / arm64-v8a 21.8MB / x86_64 23.3MB | 빌드 성공 |
| `flutter build appbundle --release` → `app-release.aab` (56.6MB) | 빌드 성공 (Play 업로드는 하지 않음) |
| `apksigner verify --verbose --print-certs` | v2 서명 검증 통과, 서명자 1명 |
| APK 인증서 SHA-256 ↔ `keytool -list -v`(upload keystore) SHA256 | **일치** — `F1:4A:12:B1:…:DC:11:E2` (debug 키 아님) |
| `aapt2 dump badging` | `com.makeus.movielog.app`, versionName `1.0.0`, versionCode `1`, label `MovieLog`, `INTERNET` 권한 |

### 설치·실행 (Android 에뮬레이터, Android 17 / API 37, release APK)

| 단계 | 결과 | 근거 |
| --- | --- | --- |
| `adb install -r app-release.apk` | 설치 성공 | `Success`, 앱 서랍에 MovieLog 아이콘·이름 |
| 홈 화면 아이콘으로 실행 | 실행 성공 | 네이티브 Splash 후 첫 화면 표시, 크래시 없음 |

### 릴리스 Smoke Test (12단계)

| # | 단계 | 결과 | 확인 내용 |
| --- | --- | --- | --- |
| 1 | 앱 시작 | 성공 | 홈 화면 아이콘(launcher intent)으로 실행 |
| 2 | 네이티브 Splash → W8 세션 Splash 구분 | 성공 | 로그인 상태 재시작: 아이콘 Splash → "FLUTTER 8주차" 세션 Splash(스피너) → 홈 |
| 3 | 로그인 화면 또는 홈 진입 | 성공 | 로그아웃 상태 → 로그인 화면, 로그인 상태 → 홈 |
| 4 | 로그인 성공 | 성공 | 실제 v8 서버 로그인, 재시작 시 세션 복원 |
| 5 | 홈 인기 영화 5개 | 성공 | 1~5위 포스터·제목·평점 |
| 6 | 영화 목록 / 검색 조회 | 성공 | 영화 탭 TMDB 목록, `/movies/search`에서 "Iron" 검색 결과 |
| 7 | 영화 상세 진입 | 성공 | 검색 결과 → 상세(포스터·제목·북마크) |
| 8 | 즐겨찾기 등록·해제 | 성공 | "즐겨찾기에 추가했습니다." → "즐겨찾기를 해제했습니다." |
| 9 | 마이페이지 → 내 즐겨찾기 | 성공 | 등록한 영화 표시, 해제 후 돌아오면 빈 상태 안내 |
| 10 | About에서 TMDB 출처 | 성공 | `버전 1.0.0 (1)`, TMDB 로고·출처 문구, 라이선스 페이지 열림 |
| 11 | 로그아웃 | 성공 | 로그인 화면으로 이동 |
| 12 | 보호 화면 접근 차단 | 성공 | 로그아웃 뒤 뒤로가기로 이전 화면에 돌아가지 않음(앱 종료), 재실행해도 로그인 화면 |

### 주차별 release 확인 범위

| 주차 | 결과 |
| --- | --- |
| 1주차 Theme·폰트·asset | 성공 — Manrope, 로고, 포스터 표시 |
| 3주차 라우팅·탭·상세 | 성공 — 탭 이동, 상세 진입·뒤로가기 |
| 5주차 `.env`·TMDB·`INTERNET` | 성공 — release에서 TMDB 조회 |
| 8주차 로그인·세션 복원·로그아웃 | 성공 |
| 9주차 즐겨찾기·검색 | 성공 |
| 2주차 Form 입력·키보드·overflow | 미검증 (release에서 따로 보지 않음) |
| 4주차 저장값 유지(장르 등) | 미검증 |
| 6·7주차 중복 확인·평점 CRUD | 미검증 |
| 9주차 "더 보기" 페이지네이션·계정 전환 | 미검증 (자동 테스트로만 확인) |

### 범위 밖 / 미검증

| 항목 | 상태 | 이유 |
| --- | --- | --- |
| Android 실기기 | 미검증 | 에뮬레이터로만 확인 |
| Android 11 이하 Splash(`launch_background`) | 미검증 | API 37 에뮬레이터만 사용 |
| iOS 무서명 릴리스 빌드 (`flutter build ios --release --no-codesign`) | 빌드 성공 | Bundle ID `com.makeus.movielog.app`, 이름 `MovieLog`, `1.0.0 (1)` 확인 |
| iOS 시뮬레이터 실행 | 미검증 | Challenge — 이번에 실행하지 않음 |
| iOS 배포용 IPA·TestFlight | 미검증 | 유료 Apple Developer Program 없음 |
| Play Console 내부 테스트 | 미검증 | 개발자 계정 없음 |

### 트러블슈팅

| 문제 | 원인 | 해결 |
| --- | --- | --- |
| release만 `:app:compressReleaseAssets` 실패 — `File name too long` | `assets/images/posters/`에 이름이 252자인 이미지. Gradle이 `.png.jar`를 붙이면 macOS 파일 이름 한도(255바이트) 초과. debug에는 이 단계가 없어 9주차까지 드러나지 않음 | 코드에서 쓰지 않는 파일이라 삭제 |
| 첫 release 빌드가 19분 | NDK 28.2, SDK Platform 36, CMake를 Gradle이 자동 설치 | 두 번째 빌드부터 약 2분 |
| `flutter_native_splash:create`가 `web/index.html`까지 수정 | 패키지 기본값이 web 포함 | `web: false` |
| 어댑티브 아이콘 로고가 너무 작음 | 패키지가 전경에 16% inset을 추가 | 전경 이미지에 여백이 있어 `adaptive_icon_foreground_inset: 0` |
| `pub get` 뒤 iOS `Podfile`·xcconfig Pods include 생성 | 프로젝트는 SwiftPM 사용 | 생성된 파일을 되돌림 |

---

## 9주차에 추가한 것

8주차 v7 API는 v8에서도 계약이 같아 경로의 `/v7`만 `/v8`로 바꿨습니다.

### 즐겨찾기 (`/v8/favorites`, 모두 JWT 보호 요청)

영화 상세의 제목·정보 텍스트 오른쪽에 북마크 버튼을 두고(3주차 하단 mock 버튼 제거), 화면 initState에서 여부를 한 번 조회합니다.
등록·해제 중에는 북마크 자리에만 로딩이 보이고, 서버 성공을 확인한 뒤에만 아이콘을 바꿉니다(optimistic update 없음). 결과는 Snackbar로 안내합니다.

| 목적 | 요청 | 성공 |
| --- | --- | --- |
| 등록 | `POST /v8/favorites` `{ "movieId": 550 }` | 201, result = `{ favoriteId, movieId, createdAt }` |
| 내 목록 | `GET /v8/favorites` | 200, result = 배열 (없으면 `[]`) |
| 특정 영화 여부 | `GET /v8/favorites/{movieId}` | 200, result = `{ "isFavorite": true }` |
| 해제 | `DELETE /v8/favorites/{movieId}` | 200, result = `null` |

- 사용자는 서버가 JWT로 구분합니다. memberId를 보내거나 JWT 안에서 추측하지 않습니다.
- 해제·여부 경로에는 `favoriteId`가 아니라 TMDB `movieId`를 넣습니다.
- 즐겨찾기 응답에는 제목·포스터가 없어, `movieId`로 TMDB `/movie/{id}`를 조회해 카드에 합칩니다.
  한 번에 최대 5개만 요청하고(`mapBounded`), 실패한 카드만 placeholder와 "정보 다시 불러오기"를 보여줍니다.

| 오류 | 화면 처리 |
| --- | --- |
| `FAVORITE409_1` 이미 등록 / `FAVORITE404_1` 이미 해제 | 같은 요청을 반복하지 않고 여부 GET으로 버튼을 맞춤 |
| `AUTH401_2/3/4` | 지금 세션의 응답일 때만 세션 만료 처리 (`SessionGuard`) |
| `MEMBER404_1` | 회원 없음 안내 — 즐겨찾기 없음(404)과 구분, 로그아웃하지 않음 |
| 네트워크·저장소 실패 | 실패 안내, 이전 버튼 상태 유지 |

### 세션·상태 보호

- `AuthSessionBridge`가 `AuthViewModel`의 `sessionVersion`과 `/members/me`로 확인한 email을 `SessionGuard`에 전달합니다.
  같은 email로 다시 로그인해도 새 세션입니다.
- 상세 즐겨찾기·내 즐겨찾기 ViewModel은 `ValueKey('email:generation')`으로 만들어, 계정이 바뀌면 새로 만듭니다.
  내 정보(`member`)가 준비되고 SessionGuard와 일치하기 전에는 만들지 않고 로딩(실패 시 "내 정보 다시 조회")을 보여 줍니다.
- `SafeNotify` mixin으로 화면이 사라진 뒤에는 `notifyListeners()`를 부르지 않습니다.

### 영화 목록 "더 보기"와 검색

- 영화 목록은 5주차의 "Discover 최대 30개 수집" 대신 `PagedMoviesViewModel`로 첫 page만 불러오고,
  그리드 아래 Footer로 다음 page를 이어 붙입니다. (더 보기 · 추가 로딩 · 다음 페이지 오류 · 마지막 페이지)
  홈의 인기 영화 5개는 그대로입니다.
- 장르·검색어가 바뀌면 요청 generation을 올려 이전 조건의 늦은 응답을 버립니다.
- 5주차 동작(장르 저장, Pull to Refresh, 장르 변경 실패 시 재시도 Dialog)은 유지합니다.
- TMDB page는 1~500까지라 `total_pages`가 더 커도 501은 요청하지 않습니다. 다음 page 실패는 `nextPage`를 그대로 둬 같은 page를 다시 요청합니다.
- 탭 헤더의 검색 버튼은 `/movies/search`(TMDB `/search/movie`) 화면을 하단 탭 없이 엽니다.
  정적인 `/movies/search`를 동적인 `/movies/:movieId`보다 먼저 등록해 `search`가 영화 ID로 해석되지 않게 합니다.
  빈 검색어는 보내지 않고, 처음 진입(idle)과 결과 없음(empty)을 구분합니다.

## 9주차 검증 기록

### 자동 검증 (2026-11-25)

- `flutter analyze` — No issues found
- `flutter test` — 290개 전부 통과

| 체크 항목 | 확인한 테스트 |
| --- | --- |
| 상세 즐겨찾기 등록·해제·실패·재조회가 movieId 기준 | `favorite_detail_view_model_test.dart`, `movie_detail_test.dart` (경로 `/v8/favorites/{movieId}`, 409·404 뒤 여부 재조회, 실패 시 이전 아이콘 유지, 첫 조회 실패 시 새로고침) |
| 내 즐겨찾기 진입·복귀 갱신·뒤로가기·하단 탭 경계 | `favorites_test.dart` (마이 → 내 즐겨찾기는 하단 탭 없음, 상세에서 해제 후 복귀 시 사라짐, 뒤로가면 마이페이지) |
| 홈 인기 5개 유지, 목록 30개 제한 없이 더 보기 | 홈 코드(`movie_home_view_model.dart`, `home_screen.dart`)는 8주차와 동일. `movie_list_test.dart` (45개를 page 3까지) |
| 초기·추가·빈·오류·끝 상태, 실패한 page 그대로 재시도 | `movie_list_test.dart`, `movie_search_test.dart` (실패 후 같은 page 재요청, 500 page 상한) |
| 검색·장르 변경·화면 이탈·로그아웃·계정 전환에서 늦은 응답 무시 | 장르 변경 늦은 다음 page, 이전 검색어 늦은 응답, dispose 뒤 응답, 로그아웃 뒤 목록·401, 계정 전환 뒤 상세·목록 |
| TMDB 보충 1건 실패로 목록 전체가 비지 않음 | `favorites_test.dart` (한 카드만 placeholder + 정보 다시 불러오기) |
| 토큰을 다른 호스트·로그에 보내지 않음 | `favorite_core_test.dart`, `auth_interceptor_test.dart` (workbook 호스트의 보호 경로에만 JWT), 로그는 Authorization 마스킹·JWT 가림 |
| 세션 만료 1회 정리, 403·네트워크 실패는 로그아웃 안 함 | `favorites_test.dart` (AUTH401_4 → 토큰 삭제 1회 + /login, 403·연결 실패는 signedIn 유지) |

### 수동 검증 (iOS 시뮬레이터, 실제 v8 서버)

| 순서 | 요청 | 결과 |
| --- | --- | --- |
| 이전 주차 토큰으로 시작 | `GET /v8/members/me` | 401 → 세션 정리, 로그인 화면에 만료 안내 |
| v8 회원가입 → 로그인 | `POST /v8/members` → `POST /v8/auth/login` | 201 → 200, signedIn |
| 상세 진입 | `GET /v8/favorites/{movieId}` | 200, 북마크에 서버 여부 반영 |
| 북마크 등록 | `POST /v8/favorites` | 201, 채워진 북마크 + Snackbar |
| 내 즐겨찾기 | `GET /v8/favorites` | 200, 등록한 영화 카드 표시 |
| 카드 → 상세 재진입 | `GET /v8/favorites/{movieId}` | 200, 등록 상태로 시작 |
| 북마크 해제 → 뒤로가기 | `DELETE /v8/favorites/{movieId}` → `GET /v8/favorites` | 200(result null) → 목록에서 사라짐 |
| 영화 목록·검색 | TMDB `discover/movie?page=1`, `search/movie?query=…&page=1` | 첫 page 표시 |

- 실행 로그에서 JWT 형태 문자열·`Bearer` 토큰 값이 0건임을 확인했습니다. (TMDB 헤더는 `Bearer ***`로 마스킹)
- Challenge는 선택하지 않았습니다.

## 내 평점 목록: 현재 계약의 한계 (8주차부터)

### v8 API에도 없는 것 (v7과 계약 동일)

- 로그인(`POST /v8/auth/login`)과 내 정보(`GET /v8/members/me`) 응답에 **memberId가 없습니다.**
- **토큰으로 "내 평점 목록"을 조회하는 GET이 없습니다.** 평점 조회는 공개 API `GET /v8/members/{memberId}/ratings` 하나뿐이고 memberId path가 필요합니다.
- 명세에 없는 JWT claim(payload의 회원 번호 등)은 추정해서 꺼내지 않습니다.

그래서 "로그인한 계정의 기존 평점 전체를 언제든 불러오기"는 지금 계약으로는 구현할 수 없습니다.

### 앱이 대신 하는 일

"내가 등록한 평점" 화면은 아래 두 곳을 합쳐서 보여줍니다.

| 출처 | 언제 | 내용 |
| --- | --- | --- |
| 이번 로그인 세션의 등록분 | 항상 | 등록(`POST /v8/ratings`)과 수정(`PATCH /v8/ratings/{id}`) 응답의 Rating 객체를 메모리(`SessionRatingStore`)에 보관합니다. 이 평점들은 JWT로 수정·삭제할 수 있습니다. |
| 공개 조회 | 이 앱에서 회원가입한 계정과 **같은 email로 로그인했을 때만** | 가입 응답의 memberId를 email과 함께 기억해 두었다가(`LearningMemberSession`) `GET /v8/members/{memberId}/ratings`를 호출합니다. 토큰은 보내지 않습니다. |

- 다른 계정으로 로그인하면 기억해 둔 memberId를 쓰지 않습니다. 다른 회원의 평점을 내 평점처럼 보여주지 않기 위해서입니다.
- 공개 조회를 할 수 없으면 화면에 **"이번 로그인에서 등록한 평점만 보여요. 이전에 남긴 평점은 아직 불러올 수 없어요."** 라는 안내를 함께 표시합니다.
- memberId는 조회 경로에만 씁니다. 등록·수정·삭제 요청에는 memberId가 없고, 회원 식별과 소유자 확인(`RATING403_1`)은 서버가 JWT로 합니다.

### 지원하지 않는 것 (완료 기능으로 표시하지 않음)

- **앱 재시작 뒤 기존 내 평점 전체 복원.** 세션 등록분과 가입 memberId는 메모리에만 있어서 앱을 다시 켜면 사라집니다. 로그인 상태(JWT)는 secure storage로 복원되지만 평점 목록은 복원되지 않습니다.
- **다른 기기나 이전 설치에서 가입한 계정의 기존 평점 조회.** 이 앱에서 가입하지 않았으면 memberId를 알 방법이 없습니다.
- 로그아웃, 세션 만료, 다른 계정으로 로그인하면 이전 세션의 등록분을 버립니다. 늦게 도착한 이전 세션 응답도 반영하지 않습니다.

### 계약이 바뀌면

- 서버가 토큰 기반 "내 평점 목록 GET"(예: `GET /v8/ratings/me`)을 제공하거나 내 정보 응답에 memberId를 담으면, `MyRatingsViewModel.load()`의 조회 출처만 바꾸면 됩니다.
- 그때는 `SessionRatingStore`와 email 기반 memberId 매칭(`LearningMemberSession.memberIdFor`)을 정리할 수 있습니다.

### 관련 코드

- [`lib/view_models/session_rating_store.dart`](lib/view_models/session_rating_store.dart) — 세션 등록분 보관, 이전 세션 응답 무시
- [`lib/view_models/learning_member_session.dart`](lib/view_models/learning_member_session.dart) — 가입 memberId를 email과 묶어 같은 계정일 때만 반환
- [`lib/view_models/my_ratings_view_model.dart`](lib/view_models/my_ratings_view_model.dart) — 두 출처 합치기, `sessionOnlyNotice`
- [`lib/data/services/rating_api_service.dart`](lib/data/services/rating_api_service.dart) — 공개 조회는 public Client, 쓰기는 auth Client
