# Changelog

All notable changes to MindLog will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.4.66] - 2026-12-20

> **핵심 6화면이 좁은 화면·넓은 화면·글자 확대에서도 잘리거나 겹치지 않게 했다.**
> 앱 버전은 `1.4.65+73` → `1.4.66+74`. Play 내부 테스트용이며 `docs/update.json`의 이용자 업데이트 안내는 바꾸지 않았다.

### Changed

- 본문을 최대 600dp로 가운데 정렬하고 좁은 화면의 여백을 줄였다. 넘치는 칩과 설정 값은 줄을 바꾼다.

### Fixed

- 마음 달력의 칸 높이를 고정해 넓은 화면에서 마지막 주가 잘리지 않게 했다.
- 감정 추이 그래프의 날짜가 글자 확대에서 겹치던 문제를 고쳤다. 글자 너비에 맞춰 날짜 수를 줄이고 최근 날짜는 항상 남긴다.
- 다크 모드 달력에서 기록한 날의 평일 숫자가 밝은 바탕에 흰색으로 그려져 안 보이던 문제를 고쳤다.

### Tests & Verification

- 화면 폭·글자 배율 조합의 넘침 시험, 그래프 날짜 겹침 시험, 달력 숫자 명암비 시험을 추가했다.
- Galaxy A34에서 글자 1.15배·2배, 320dp, 834dp를 확인했다. 달력 숫자 색 수정은 시험으로만 확인했다.

---

## [1.4.65] - 2026-10-18

> **사진은 기록으로 보관하고 AI는 글만 분석하도록 전환. Android 안전 영역과 PIN 오류 피드백도 개선.**
> `origin/main` 이후 Android UI 개선 커밋 7개와 사진 분석 경로의 로컬 변경을 함께 정리한 릴리스다. 앱 버전은 `1.4.64+72` → `1.4.65+73`.

### Changed

- **사진 저장과 AI 분석의 책임 분리**:
  - 기존 사진 분석 모델 `qwen/qwen3.6-27b`에서 HTTP 404 / `model_not_found`가 관측되던 경로를 제거했다. 사진 첨부 여부와 관계없이 `openai/gpt-oss-120b`의 텍스트 분석을 사용한다.
  - `DiaryRepository.analyzeDiary()`와 구현체에서 `imagePaths` 인자를 제거했다. `AnalyzeDiaryUseCase.execute()`의 사진 인자는 로컬 복사·저장을 위해 유지하며, 분석 요청에는 본문·캐릭터·선택한 이름만 전달한다. 사진 바이트·파일 경로·첨부 장수는 HTTP payload에 넣지 않는다.
  - 일기당 사진 최대 5장, 저장용 압축, 앱 전용 폴더 복사, 초안 복원, 갤러리·전체화면 열람을 유지한다. 기존 사진·분석 결과를 읽는 동작은 데이터를 수정하거나 재분석하지 않는다.
- **텍스트 캐시로 분석 경로 통합**:
  - 첨부 유무와 관계없이 `GroqCacheKey.forText()`를 사용해 같은 본문·캐릭터·이름의 결과를 재사용한다. 사진만 달라져도 별도 API 호출이 필요하지 않다.
  - 기존 텍스트 캐시 직렬화와 `PromptConstants.version=v1`을 유지한다. 과거 Vision 캐시는 새 분석에서 사용하지 않으며 일괄 삭제하지도 않는다. DB 스키마는 8로 유지한다.
  - `is_emergency=true` 응답의 캐시 제외 정책을 유지한다. `SafetyBlockedFailure`와 위기 대응 계약은 변경하지 않았다.
- **사용자 안내와 공개 설명 정합성**:
  - 사진 선택 영역과 분석 로딩 문구를 “사진은 기록용, 분석은 글만”으로 통일했다.
  - 앱 내 방침 asset, 공개 개인정보 처리방침 HTML/Markdown, README, 명세·계획의 현행 동작을 갱신했다. 사진 미전송은 v1.4.65 제공일부터 적용하며 이전 버전·과거 전송 이력에는 소급하지 않는다. 설정한 이름 또는 애칭의 전송도 명시했다.
  - `docs/update.json`은 사용자용 출시 안내, GitHub Pages는 문제·해결·검증 중심의 채용담당자용 설명으로 작성했다. 최소 지원 버전과 강제 업데이트 정책은 유지한다. Pages 업데이트 카드의 본문·태그 대비를 높이고 작은 화면의 긴 코드 줄 넘침을 수정했다.

### Fixed

- **Cheer Me 목록의 시스템 바·FAB·SnackBar 가림**:
  - 화면 본문에 `SafeArea(top: false)`를 적용하고 FAB 표시 조건과 목록 하단 여백을 같은 기준으로 계산한다. SnackBar의 실제 높이를 추가로 확보하고 종료 시 여백을 복원해 마지막 카드도 조작할 수 있게 했다.
  - `ScaffoldMessenger`가 여러 root Scaffold에 같은 SnackBar를 표시하는 환경에서 `GlobalKey`가 중복되던 크래시를 수정했다. 키는 화면의 Scaffold에 두고 해당 화면 안의 SnackBar를 post-frame에 측정한다. 피드백 교체·화면 이탈은 토큰으로 구분한다.
  - 좁은 화면과 글자 크기 2배에서 FAB 라벨을 줄이고 안내·메타정보를 `Flexible`/`Wrap`으로 배치했다. 알림 미리보기 헤더에는 전체 폭 제약을 줘 시간 표시의 우측 정렬을 복구했다.
- **응원 메시지 입력 시트와 PIN 화면의 인셋 계산**: 시트에 `useSafeArea: true`를 적용하고 기존 키보드 여백을 유지한다. PIN 설정·잠금해제 화면은 실제 content padding을 최소 높이 계산에 반영해 불필요한 스크롤과 하단 잘림을 줄였다.
- **PIN 오류 피드백**: 작은 화면에서 키패드·초기화 링크를 덮던 SnackBar를 키패드 도트 아래 인라인 오류로 바꿨다. `Semantics(liveRegion: true)`로 오류를 알리고 다음 입력 시작 시 숨겨 반복 실패에도 새 오류 영역이 만들어지게 했다.

### Removed

- Vision 전용 모델·이미지 전송 상수, `analyzeDiaryWithImages()`, Vision 프롬프트·캐시 키, 전송용 Base64 인코딩·다운스케일과 413/429 전용 폴백 분기를 제거했다. 로컬 사진 저장에 필요한 처리는 유지한다.
- Vision 전용 프롬프트 테스트와 에뮬레이터 스모크를 제거하고 텍스트 HTTP 계약·사진 보존 회귀 검사로 대체했다.

### Tests & Verification

- `diary_text_only_analysis_test.dart`: 사진 0/1/5장과 실제 Repository→RemoteDataSource의 최종 HTTP body를 검사한다. 문자열 메시지·정확한 payload 구조·사진 바이트/경로 부재, 사진별 텍스트 캐시 재사용, 실패 후 재시도, 없는 사진 파일, 기존 분석 결과 보존, 과거 Vision 캐시 분리, 위기 응답 캐시 제외를 검증한다.
- `diary_photo_text_analysis_smoke_test.dart`: 실제 Android SQLite 플러그인과 파일 저장을 사용하고 HTTP만 mock 처리해 사진 0/1/5장 계약을 검사하도록 구성했다.
- Android UI 회귀 테스트: 작은 화면·글자 크기 2배·측면 인셋·시트 수정 모드·SnackBar 도중 재정렬·설정 화면 위로 push 후 복귀·PIN 오류 직후 탭 가능 여부·미리보기 정렬을 추가했다.
- 이전 Galaxy A34 검증은 별도 debug 패키지에서 합성 사진 1/5장과 실제 Groq HTTP 200, 결과·사진 보존·뷰어 왕복을 확인한 기록이다. 이번 릴리스 문서 작업에서 실기 검증을 새로 실행한 것은 아니다. 상세 조건은 [실기 검증 기록](tasks/photo-text-analysis-a34-verification-2026-10-18.md)을 따른다.
- 이번 작업의 `./scripts/run.sh quality`는 **FAIL, rc=1**: 정적 분석·strict 아키텍처·포맷 통과 후 기존 디자인 감사 35건에서 중단했다. 전체 품질 PASS로 간주하지 않는다. `./scripts/run.sh test`는 **PASS, rc=0, 1,847개**, 테스트 로그 누수 검사도 통과했다. 문서·보존 검사 상세는 [릴리스 작업 기록](tasks/release-1.4.65-2026-10-18.md)에 남긴다.
- 배포 서명/R8 release 빌드, Firebase 부트스트랩, 실제 사용자 DB 업그레이드, Play Store 제공 상태는 **UNVERIFIED**다. 커밋·푸시는 스토어 배포 완료를 의미하지 않는다.

---

## [1.4.64] - 2026-08-28

> **작성 도중 앱을 벗어나면 글이 통째로 사라지던 구간을 없앴다 — 제출 이전(pre-submit) 자동 임시저장 도입.**
> 기존 `REQ-001`(제출 시 pending 저장)은 `_onSubmit()` 진입 이후만 보호했다. 즉 **사용자가 가장 오래 머무는 구간인 작성 중**은 어떤 영속화도 없었고, 프로세스 종료·강제 백그라운드 회수·뒤로가기가 곧 전량 유실이었다. 이번 릴리스가 그 구간을 담당한다.
> `flutter analyze` rc=0 · `dart format --set-exit-if-changed .` **rc=0** · Flutter 테스트 **1,814건 그린**(신규 +66) · 에뮬레이터 실기 검증 7종.

### Added

- **일기 임시저장(Draft) — `REQ-006`** (`docs/spec.md`에 명세 추가):

  **domain / data**
  - `DiaryDraft`(freezed) — `content` · `entryDate` · `updatedAt` · `imagePaths?`. 파생 게터 `hasImages`, `isExpired(now, ttl)`.
  - `DiaryDraftRepository`(domain 인터페이스) / `DiaryDraftRepositoryImpl`(`with RepositoryFailureHandler`).
  - `PreferencesLocalDataSource` — SharedPreferences **JSON 단일 슬롯**. 초안은 항상 1건만 존재하므로 테이블을 만들지 않았다. **DB 스키마 무변경 — `_currentVersion` 8 유지**(마이그레이션 리스크 0).
  - UseCase 3종:
    - `SaveDiaryDraftUseCase` — 본문·이미지가 **모두** 비면 저장 대신 기존 초안을 삭제한다(빈 폼이 초안으로 남지 않게). **최소 글자 수를 적용하지 않는다** — 10자 제한은 *제출* 게이트이지 *초안* 게이트가 아니며, 여기 적용하면 9자까지 쓴 글이 보호되지 않는다. 최대 초과 시에만 `ValidationFailure`.
    - `GetDiaryDraftUseCase` — TTL **7일** 경과 시 조회 시점에 `clearDraft()` 후 `null` 반환(별도 청소 스케줄러 없음).
    - `ClearDiaryDraftUseCase`.
  - `AppConstants.diaryDraftTtl`(7일) / `diaryDraftDebounce`(800ms).

  **presentation**
  - `DiaryDraftController`(`StateNotifier`) + sealed `DiaryDraftState`(`Loading` / `Absent` / `Restored`):
    - **800ms 디바운스** + `_operationTail` 직렬화 + `_revision` 카운터. 늦게 도착한 저장이 최신 입력을 덮어쓰는 경합을 revision 비교로 차단한다.
    - **복원 완료 전 저장 잠금** — `DiaryDraftLoading` 동안 `_canSave`(`:153`)가 `onChanged`(`:74`)를 조기 반환시킨다. 이게 없으면 화면 진입 직후의 빈 폼이 디스크의 기존 초안을 선점 저장으로 지운다.
    - 복원 **실패 시 `DiaryDraftAbsent`로 폴백** — 조회 오류가 새 일기 작성을 영구히 잠그지 않도록. 실패는 삼키지 않고 `_logFailure`로 남긴다.
  - `DiaryDraftBanner` — 복원 안내 + [삭제] / 닫기.
  - `DiaryScreen` — **`PopScope`와 `AppLifecycleListener`(`onPause`/`onHide`)를 이 화면에 처음 도입**했다(기존에 없던 것). 뒤로가기·백그라운드 전환 양쪽에서 `_flushDraft()`로 디바운스를 건너뛰고 즉시 기록한다. `PopScope`에는 flush 중 재진입으로 인한 중복 pop 가드를 두었다.
  - **이미지 즉시 승격** — picker가 돌려주는 경로는 OS 캐시라 다음 실행에 사라진다. 그대로 초안에 적으면 복원 시 깨진 경로만 남으므로, 선택 즉시 `__draft__` 디렉토리로 복사한다(`image_<n>.<ext>`, 단조 증가 인덱스로 파일명 충돌 회피).

  **테스트 +66건** — UseCase 34(save 12 · get 6 · clear 4 · repo impl 12) · 컨트롤러 13 · 배너 9 · 화면 플로우 6, 그리고 아래 D-3 보강분.

### Fixed

- **초안 폐기 시 `__draft__` 고아 이미지가 남던 문제** (D-1, `ecbef57` — 이번 릴리스의 유일한 프로덕션 동작 수정): 배너 [삭제]와 제출 승격 경로에서 참조가 끊긴 `__draft__` 파일을 함께 정리한다. 수정 후 실제 동작에 맞춰 `docs/spec.md`의 REQ-006 폐기 범위 서술도 정정했다(`ce1b9fc`).

### Changed

- **`dart format` 전역 드리프트 53개 파일 정리** (`87f5b29`):
  - **원인은 방치가 아니라 Dart 3.7+ tall-style 포맷터 규칙 변화**다. 새 포맷터는 인자를 더 적극적으로 여러 줄에 펼치므로(`Border.all(color: x)` → 3줄), 이전 규칙으로 정렬된 파일이 손대지 않아도 드리프트로 잡힌다.
  - `ci.yml:115`의 `dart format --set-exit-if-changed .`은 **저장소 전역**을 검사한다. 변경분만 고치면 CI는 계속 실패하고 포맷 불일치만 늘어나므로 **단일 전용 커밋으로 분리**했다.
  - 내역: lib 22 · test 30 · integration_test 1. **생성 파일(`.g.dart`/`.freezed.dart`) 0건**(build_runner 재생성과 충돌하지 않음), 로직 변경 0건.
  - v1.4.63 Known Issues의 "전역 43개 파일" 항목을 **해소**한다. 실측은 43도 52도 아닌 **53**이었다 — 그 사이 커밋들이 드리프트를 더 만들었다.
- **테스트 공허(vacuous)·누락 5건 보강** (D-3, `62affc4`): "X가 없어야 한다"를 X가 없는 입력으로 검증해 **항상 통과하던** 단언들을 실제로 실패할 수 있는 형태로 교체했다.
- `docs/update.json` — `latestVersion` `1.4.64`, 사용자용 변경 요약 4건 추가. (앱이 `app_constants.dart:10`의 URL로 원격 조회하는 파일)
- `docs/index.html` — 최근 개선 카드 2건 추가.
- 문서 — TIL 「기기 없이 Flutter asset 번들링 검증하기」 및 `tasks/lessons.md` 3건. v1.4.63 세션에서 커밋됐으나 원격에 올라가지 못한 잔여분이 이번 푸시에 동반된다.

### Known Issues

- **D-2 — 복원 지연 중 입력 경합**(미수정, 창 <50ms): `DiaryDraftLoading` 동안 입력 UI는 열려 있는데 `_canSave`가 저장을 막고, 뒤이어 `_applyRestoredDraft`(`diary_screen.dart:238`)가 `_textController.text`를 통째로 교체한다. 즉 **복원 조회가 끝나기 전 몇 글자를 친 경우 그 입력이 복원본으로 덮인다.** 초안 데이터 자체는 유실되지 않으며(디스크 값이 살아남는 쪽), 창이 좁아 이번 릴리스에서는 다루지 않았다.
- **D-5 — TTL 만료 시 `__draft__` 이미지 파일 잔류**(구조적): `GetDiaryDraftUseCase`는 순수 Dart라 `ImageService`(Flutter 의존)를 호출할 수 없어, 만료 처리는 SharedPreferences 슬롯만 지운다. 파일은 다음 배너 [삭제] 또는 터미널 분석 경로에서 정리되므로 누수는 유한하나 즉시 회수되지는 않는다.
- **D-4 — `SaveDiaryDraftUseCase` 미래 날짜 미검증**은 [불필요]로 판정했다. DatePicker `lastDate` + 복원 시 클램프 + `AnalyzeDiaryUseCase` 검증의 3중 방어가 이미 있고, 초안 경로에 예외를 추가하면 **자동저장이 조용히 멈추는** 쪽이 더 큰 위험이다.
- `cd.yml`의 `paths-ignore` 근본 수정(v1.4.63에서 제기)은 이번에도 이월했다.

---

## [1.4.63] - 2026-08-25

> **v1.4.62(versionCode 70) AAB에 실리지 못한 개인정보 처리방침 asset을 재빌드로 반영하고, 앱 안에서 두 개로 갈려 있던 긴급 상담전화 번호를 현행 109로 통일했다.**
> `flutter analyze` rc=0 · Flutter 테스트 **1,748건 그린**(영향 테스트 118건 별도 선행 검증).

### Fixed

- **앱 내 개인정보 처리방침 화면이 구버전 문구를 표시하던 문제 해소** (재빌드로 asset 갱신):
  - **원인.** `docs/legal/privacy-policy.md`는 문서처럼 보이지만 `pubspec.yaml:136`에 선언된 **앱 번들 asset**이다. 그런데 `cd.yml`의 `paths-ignore`가 `"**.md"`와 `"docs/**"`를 모두 제외하고 있어, v1.4.62 CD가 돈 **이후** 이 파일만 수정한 커밋은 배포 파이프라인을 트리거하지 못했다. 결과적으로 웹 게시본(GitHub Pages / Google Sites)에는 수정본이 반영됐지만, **앱 내 방침 화면만** 이름 전송에 관한 옛 서술을 계속 표시했다.
  - **조치.** 이번 릴리스는 `pubspec.yaml`(paths-ignore 대상 아님)을 변경하므로 CD가 정상 트리거되며, 번들에 현재 `privacy-policy.md`(55행 — 이름 또는 애칭 설정 시 그 값도 함께 전송됨)가 실린다.
  - **미해결 잔여 위험.** `cd.yml`의 paths-ignore는 이번 커밋에서 손대지 않았다. 방침 파일만 단독 수정하는 다음 커밋에서 **동일한 누락이 재발**한다. 대응 방침은 `memory/privacy-policy-is-an-app-asset.md` 참조.

- **긴급 상담전화 번호를 109로 통일** (앱 안에 1393과 109가 공존하던 문제):
  - **문제.** `sos_card.dart:23-24`는 이미 `자살예방 통합 상담전화 (2024년 1월 1일부터 109로 통합)` 주석과 함께 `109`를 쓰고 있었으나, 나머지 5개 파일은 통합 전 번호 `1393`을 그대로 유지하고 있었다. 즉 **같은 앱 안에서 SOS 카드는 109로, 도움말 다이얼로그와 AI 응급 응답은 1393으로** 안내하는 상태였다. 위기 상황에서 노출되는 정보라 불일치 자체가 위험 요소다.
  - 변경 대상 6곳 — `core/constants/app_strings.dart:30`(`sosHotline`), `core/constants/safety_constants.dart:78`(`emergencyContacts` 맵), `core/constants/prompt_constants.dart:293`(Groq 프롬프트의 Emergency Detection 지시문), `domain/usecases/analyze_diary_usecase.dart:84,86`(사전 안전 필터링이 생성하는 `actionItem`·`actionItems`), `presentation/widgets/help_dialog.dart:245`.
  - **조사(助詞) 동반 교정.** `1393으로`(받침 ㅁ) → `109로`(받침 없음). `help_dialog.dart`는 번호와 조사가 별도 `TextSpan`으로 분리돼 있어 `text: '으로 연락해주세요...'` → `text: '로 연락해주세요...'`까지 함께 고쳤다. 번호만 치환하면 "109으로"가 노출된다.
  - **`1577-0199`(정신건강 상담전화)는 변경하지 않았다.** `sos_card.dart:27`과 게시된 개인정보 처리방침(`docs/legal/privacy-policy.md:156`) 양쪽이 109와 **별개 회선으로 병기**하고 있어, 저장소 내 정본 표기를 따랐다.
  - 테스트 4곳 동반 갱신 — `safety_constants_test.dart:188`, `diary_fixtures.dart:66`, `analysis_response_dto_test.dart:184`, `analyze_diary_usecase_test.dart:190`.

### Changed

- `docs/update.json` — `latestVersion` `1.4.63`, 사용자용 변경 요약 2건 추가. (앱이 `app_constants.dart:10`의 URL로 원격 조회하는 파일)

### Known Issues

- `dart format --set-exit-if-changed .` 이 저장소 전역 **43개 파일**에서 rc=1을 반환한다(이번 변경분 9개 파일은 전부 포맷 클린 — 교집합 0건). 기존 드리프트이며 `cd.yml`은 format을 검사하지 않아 배포에는 영향이 없으나, `ci.yml:115`가 검사하므로 **PR 경로에서는 실패**한다. 릴리스 커밋 비대화를 피하기 위해 이번에는 분리했다.

---

## [1.4.62] - 2026-08-25

> **개인정보 고지와 실제 데이터 처리의 불일치 해소 + 인증 없이 공개돼 있던 관리자 HTTP 엔드포인트 제거.**
> Play Store 심사 정체 원인을 조사하던 중 grok·agy·codex 3자 교차 검토로 발견한 실제 결함 2건을 처리했다. (심사 정체 자체는 오류가 아닌 정상 대기로 판정 — CD 런 `32728374194` success, 실패 스텝 0건)
> `flutter analyze` rc=0 · Flutter 테스트 **1,748건 그린** · Functions `tsc --noEmit` rc=0 · `eslint` rc=0 · Jest 34건 그린.

### Security

- **인증 없이 공개돼 있던 관리자용 Cloud Functions HTTP 엔드포인트 3종 제거** (`functions/src/functions/http.ts` 삭제, 215줄):
  - 대상: `sendMindcareNotification`, `addMindcareMessage`, `getMindcareStatus`
  - **문제.** 세 함수 모두 `onRequest`에 `cors: true`(전체 허용)만 지정했을 뿐 인증·App Check 검증 코드가 없었다. 파일 상단 주석이 이미 "Firebase App Check 또는 API Key 인증 **권장** / 현재는 기본 보안만 적용 (프로덕션에서 강화 필요)"라고 미구현 상태를 자인하고 있었다. IAM에서 비인증 호출을 차단해 두지 않았다면 임의의 제3자가 `mindlog_mindcare` 토픽 **전체 구독자에게 푸시를 발송**하거나(`sendMindcareNotification`은 요청 본문의 `title`/`body`를 검증 없이 그대로 FCM에 전달) Firestore 메시지 풀에 임의 문구를 주입할 수 있었다. 후자는 v1.4.61에서 제거한 `{name}` 리터럴을 **서버 코드 밖에서 재주입**할 수 있는 경로이기도 했다.
  - **삭제 판단 근거.** `lib/` 전수 grep 결과 앱이 이 엔드포인트를 호출하는 코드 0건, 저장소 내 스크립트·문서의 호출 흔적도 0건 — 순수 관리자용이며 제거해도 클라이언트에 영향이 없음을 확인한 뒤 삭제했다.
  - `functions/src/index.ts`에서 export 3건 제거. v1.4.61의 `{name}` 재발 방지 주석과 같은 방식으로, **삭제 사유와 재도입 시 필수 조건**(App Check 또는 시크릿 헤더 인증 + CORS 도메인 제한)을 헤더 주석에 명시해 무방비 재도입을 차단.
  - **프로덕션 반영 완료.** `firebase functions:delete sendMindcareNotification addMindcareMessage getMindcareStatus --region asia-northeast3` 실행. 이후 `firebase functions:list`에서 `scheduledEveningNotification` 단독 잔존 확인, 삭제된 엔드포인트 실호출 시 **HTTP 404** 확인. 저녁 21:00 KST 발송 스케줄은 영향 없음.
  - 삭제로 호출부가 사라진 서비스 함수(`addMessage`, `getStats`, `checkIfSentToday`, `markAsSent`)와 타입(`ApiResponse`)은 인증을 갖춘 관리자 API 재도입 가능성을 고려해 존치. `fcm.service.ts`의 `sendToTopic`은 이번 변경과 무관한 기존 데드코드.

### Fixed

- **온보딩 3페이지의 사실과 다른 데이터 처리 고지 수정** (`lib/presentation/screens/onboarding_screen.dart:61`):
  - 기존 문구 — `모든 일기는 기기에만 저장돼요.\n외부로 전송되지 않으니 안심하세요.`
  - **실제 동작.** `diary_screen.dart`의 `_onSubmit()` → `_startAnalysis()` → `AnalyzeDiaryUseCase` 가 유일한 일기 저장 경로이며, 저장과 AI 분석이 분리돼 있지 않다. `DiaryRepository.createDiary()`는 인터페이스에만 존재하고 presentation 호출 0건이다. 즉 **저장하는 모든 일기의 본문이 예외 없이 Groq API(미국)로 전송**되고, 사진 첨부 시 첫 1장이 함께 전송된다(`groq_remote_datasource.dart:240,249`).
  - 따라서 기존 문구는 부정확한 정도가 아니라 **실제와 정반대**였다. 앱이 사용자에게 직접 거짓을 고지하는 상태로, 개인정보처리방침 불일치보다 무거운 문제.
  - 신규 문구 — `일기는 계정 없이 기기에 보관돼요.\nAI 분석 순간에만 암호화되어 전송돼요.` (계정 부재·기기 보관이라는 사실은 유지하면서 전송 사실을 명시)

### Changed

- **개인정보 처리방침 전면 재작성.** 기존 문서는 `App Privacy Policy Generator` 템플릿 원문 그대로였다. MindLog와 무관한 서술(IP 주소·방문 페이지·체류 시간 수집, 마케팅 프로모션 연락)을 담고 있었고 `Groq`·`Firebase`·`Analytics`·`Crashlytics` 문자열이 **전문에 단 한 건도 없었으며**, 무엇보다 "집계되고 익명화된 데이터만 주기적으로 외부 서비스로 전송"이라고 명시해 실제와 반대되는 고지를 하고 있었다.
  - `docs/privacy-policy.html` **신규** — GitHub Pages 게시본(`kaywalker91.github.io/MindLog/privacy-policy.html`). 13개 섹션, 목차 앵커, 기존 `docs/style.css` 디자인 토큰 재사용.
  - `docs/legal/privacy-policy.md` 재작성 — `pubspec.yaml:136` assets에 등록되어 앱 내 방침 화면(`privacy_policy_screen.dart:32`)이 `rootBundle.loadString()`으로 읽는 자산. 웹판의 표 3개는 목록으로 변환했다. `flutter_markdown_plus`의 `MarkdownStyleSheet`에 표 스타일 정의가 없고 기존 방침에 표가 0개였던 점을 고려한 조치로, 좁은 화면에서의 가로 오버플로를 회피한다.
  - Play Console 등록 URL(Google Sites)의 임베드 HTML도 동일 내용으로 교체 완료(임베드 문서 9,482자, 13섹션·표 3개 잘림 없이 반영 확인). **심사 진행 중인 v1.4.61에 영향을 주지 않기 위해 Play Console 설정 자체는 변경하지 않았다.**
  - 코드 근거로 확정한 실제 데이터 흐름을 항목별로 명시: (a) Groq — 일기 본문·사진 1장, (b) Firebase Analytics — 감정 점수·에너지 수준·행동 제안 문구 앞 50자(`analytics_service.dart:72-74, 90-92`), (c) Crashlytics/Performance — 릴리스 빌드 한정 수집(`firebase_service.dart:22, 26-27`), (d) FCM 등록 토큰, (e) 기기 내 저장 — SQLite·앱 문서 디렉터리·secure storage·SharedPreferences.
  - 국외 이전(미국) 내역을 수탁자·항목·시점별로 별도 항목화. Play `Data safety` 신고와 대조 가능한 형태로 구성.
  - **의료기기 아님 고지**와 위기상담 안내(109 / 1577-0199)를 독립 섹션으로 추가 — Play Health apps 정책 대응.
  - 아동 기준 연령을 국내 만 14세 / 해외 현지 법령(예: 미국 만 13세)으로 분리 표기.

### Notes

- 위기상담 번호가 코드베이스 내에서 불일치한다. `sos_card.dart`는 2024-01-01 통합 번호 `109`를 쓰지만 `app_strings.dart`, `safety_constants.dart`, `prompt_constants.dart`, `analyze_diary_usecase.dart`는 구번호 `1393`을 사용한다. 이번 릴리스에서는 방침 문서에만 `109`를 반영했고 코드 통일은 후속 과제로 남긴다.

## [1.4.61] - 2026-08-24

> **FCM 마음케어 푸시의 `{name}` 리터럴 노출 수정.** grok·agy·codex 3자 교차 진단으로 근본 원인 확정.
> 서버 템플릿 4건 교체 + 회귀 테스트 신설 · Functions 테스트 34건 그린 · `eslint` / `tsc --noEmit` rc=0.

### Fixed

- **FCM 마음케어 알림 제목에 `{name}님` 플레이스홀더가 치환되지 않고 리터럴로 노출되던 버그** (`functions/src/config/constants.ts`):
  - **근본 원인 — 발신원과 수정 지점의 불일치.** `MESSAGES_BY_SLOT`은 시간대별 제목 1건씩(총 4건)에 `{name}님, ...` 템플릿을 유지하고 있었고, 주석은 "클라이언트에서 이름으로 치환"을 전제하고 있었다. 그러나 `ad6d021`(2026-02-06, "FCM 마음케어 알림에서 userName 개인화 제거")이 클라이언트 치환 경로(`userNameProvider`, `applyNameToMessage`)를 삭제하면서 **Dart 템플릿만 정리하고 서버 템플릿은 손대지 않았다.** 이후 `FCMService.buildPersonalizedMessage()`는 이름과 달리 `applyNamePersonalization`을 한 번도 호출하지 않는다.
  - **누출 경로.** `fcm_service.dart:198` — `avgScore == null` 분기에서 `serverTitle`을 그대로 표시. `avgScore != null`이면 클라이언트 감정 메시지 풀로 통째 교체되므로 증상이 나타나지 않아 재현이 산발적이었다. 추가로 `EmotionScoreService.getRecentAverageScore()`가 SQLite 예외를 삼키고 `null`을 반환하므로(`emotion_score_service.dart:59-64`), 최근 일기가 있어도 백그라운드 isolate의 DB 접근 실패 시 동일 분기로 유입된다.
  - **노출 빈도.** 라이브 발송 슬롯은 evening 단독(`scheduled.ts` → `getEveningMessage()` → `getMessageByTimeSlot("evening")`). evening 풀 7건 중 1건이 `{name}` 보유 → 발송의 약 14%. morning/afternoon/night의 `{name}` 3건은 현재 호출 경로가 없어 dead였으나 슬롯 확장 시 즉시 활성화되는 상태였다.
  - **조치.** 4건 모두 비개인화 문구로 교체 — `기분 좋은 아침이에요` / `잠깐 숨 고르는 시간이에요` / `오늘 하루, 고생 많으셨어요` / `하루를 잘 마무리했어요`. body는 전부 보존.
  - 접두사만 제거하지 않은 이유: 단순 제거 시 morning·afternoon·evening은 각 풀의 0번 제목과 충돌하고, **night는 2번 항목과 title·body가 완전히 중복**되어 기존 `should have unique message titles` 테스트를 깬다.
  - `MESSAGES_BY_SLOT` 상단 주석을 "`{name}` 템플릿 지원" → **"플레이스홀더 금지 (spec.md REQ-073)"** 로 교체. 토픽 브로드캐스트라 수신자 이름을 알 수 없다는 사유, 클라이언트 폴백 경로, 불변식 테스트 위치를 명시해 재도입을 차단.
  - `docs/spec.md` REQ-073("FCM Mindcare 메시지: `{name}` 패턴 제거")을 서버가 위반하고 있던 상태를 해소.

### Added

- **`functions/src/__tests__/constants.test.ts`** (신규) — 마음케어 메시지 상수 불변식 테스트:
  - 4개 슬롯 전체 title/body에 대해 `{name}` 리터럴 및 **모든 중괄호 플레이스홀더**(`/\{[a-zA-Z_][a-zA-Z0-9_]*\}/`) 금지 — `{userName}` 등 미래 변형까지 차단.
  - 과거 실제 노출된 제목 4건을 문자열 리터럴로 고정해 재도입 금지.
  - `getMessageByTimeSlot()`을 `Math.random` 목킹으로 **인덱스 전수 순회** 검증 — 확률적으로만 새는 문구를 결정론적으로 포착.
  - 그 전수 순회가 실제로 풀 전체를 덮었는지 확인하는 메타 테스트 추가(스윕 자체의 공허화 방지).
  - 슬롯별 제목 중복 금지 검증을 evening 전용에서 4개 슬롯 전체로 확대.
- **`functions/src/__tests__/firestore.service.test.ts`** — 프로덕션 진입점 `getEveningMessage()`에 대한 evening 풀 전수 순회 `{name}` 금지 테스트 추가. `scheduledEveningNotification`이 실제로 호출하는 경로를 직접 검증.

### Changed

- **AI 에이전트 가이드라인 정본화**:
  - `docs/ai-guidelines.md` (신규) — 모델 중립 정본. 빌드/검증 명령, 하드 룰, 코딩 전 절차를 단일 소스로 통합. 세션 상태·PR 번호 등 휘발성 이력은 제외.
  - `AGENTS.md` (신규) — Codex/멀티에이전트 진입점. 정본 문서로의 포인터 + 하드 룰 요약.
  - `CLAUDE.md` — 상단에 정본(`docs/ai-guidelines.md`) 및 Codex 진입점(`AGENTS.md`) 포인터 추가.
- `.claude/settings.json` — deny 규칙을 `Write(...)` → `Edit(...)` 로 정정. 기존 규칙은 keystore·`key.properties`·`google-services.json`·`.env*` 에 대한 **편집** 경로를 실제로 막지 못하고 있었다.
- `.serena/project.yml` — Serena 스키마 마이그레이션(`languages:` → `language_servers:`) 및 주석 블록 갱신.
- `.claude/progress/current.md`, `tasks/lessons.md` — v1.4.60 릴리스 마무리 동기화 및 RTK 래핑이 `git diff --stat/--numstat` 출력을 손상시키는 교훈 기록 (commit `10471b7`).

### Notes

- **본 릴리스는 서버(Cloud Functions) 수정이므로 `firebase deploy --only functions` 재배포 후에야 효력이 발생한다.** `functions/lib/`는 gitignore 대상이며 `firebase.json` predeploy가 `npm run lint && npm run build`를 수행하므로 `src`에서 재컴파일된다.
- **클라이언트 측 sanitize는 본 릴리스 범위에 미포함.** 정기 발송 경로는 서버 수정만으로 차단되지만, `functions/src/functions/http.ts`의 수동 발송(커스텀 title)과 `fcm_service.dart:299-306` background handler catch 폴백(원본 `serverTitle` 사용)은 여전히 열려 있다. 표시 직전 단일 지점 sanitize는 후속 과제.
- 기존 `{name}` 관련 테스트가 회귀를 놓친 이유: `{name}`이 없는 입력(`'서버 제목'`, `'좋은 하루'`)으로 `{name}` 부재를 검증하는 **공허한(vacuous) 테스트**였다. 이번 신규 테스트는 수정 전 코드에 대해 15건 실패함을 확인해 비공허성을 검증했다.

## [1.4.60] - 2026-07-11

> **Health Check 리팩토링 (S0~S5).** 사용자 화면·동작 변화 없는 내부 구조 개선 릴리스.
> 57파일 · +2,949 / −2,433 · 게이트: `flutter analyze` 클린 · `arch-smoke --strict` 통과 · **1,748 테스트 그린**.

### Added

- **아키텍처 불변식 게이트** (`scripts/arch-smoke.sh`, S0):
  - 2단 구조 — (1) 즉시 실패 불변식: `domain` 순수 Dart(Flutter import 0), `SafetyBlockedFailure` 존재, `safetyFollowupId=2004` 유지, `NotificationService.isCheerMeId` 헬퍼 유지 / (2) S2 목표 지표: `presentation → data` import 카운트, `PreferencesLocalDataSource()` 직접 생성 카운트.
  - `rg`는 대화형 zsh 함수라 `#!/bin/bash` 하에서 미동작 → **POSIX `grep`** 으로 구현.
  - `./scripts/run.sh arch-smoke` 등록 + `quality` Step 2/5에 편입, `--strict` 승격으로 레이어 위반 회귀를 머지 전 차단.
- **`DateFormatter` 신규 API 5종** (`lib/core/utils/date_formatter.dart`, S1-B): `formatDetailDateTime` / `formatListDate` / `formatChartShort` / `formatChartTooltip` / `formatRelativeWritten(now 주입)` — 호출부 실측 패턴 1:1 복원. 골든 테스트 9건으로 출력 문자열(요일·오전오후·제로패딩) 고정.
- **onboarding domain API** (S2-B): `SettingsRepository.isOnboardingCompleted` / `setOnboardingCompleted` + `GetOnboardingCompletedUseCase` / `CompleteOnboardingUseCase` (TDD). splash/onboarding 화면이 `PreferencesLocalDataSource`를 직접 생성하던 레이어 위반 해소.
- **`ReorderSelfEncouragementMessagesUseCase`** (S2-C): 자가응원 5번째 UseCase 신설(TDD) — 빈 리스트 `ValidationFailure` + `Failure` 전파.
- **`ReminderToggleCoordinator`** (`lib/presentation/services/`, S4): 정확 알람·배터리 최적화 권한 오케스트레이션을 `NotificationSection`에서 분리. sealed `ReminderEnableResult`(NeedExactAlarm / NeedBattery / Enabled+warnings / Disabled / Failed) — 위젯은 결과로 dialog/SnackBar **표시만**.
- **`DiaryInputForm` 위젯** (`lib/presentation/widgets/diary/`, S4): `DiaryScreen`에서 입력 UI 분리. 네트워크 오버레이·햅틱·2초 성공 타이머는 위젯 로컬 State 유지(분석 컨트롤러 이전 금지).
- **`cheerme/` 모듈 4종** (`lib/core/services/cheerme/`, S5): `CheerMeWeight`(감정 거리→가중치, 순수) / `CheerMeMessageSelector`(seed 결정론 vs `Random` 레거시 경로 분리) / `CheerMeQueuePlanner`(plan/signature/payload/rebuild) / `cheer_me_types.dart`(`CheerMeQueuePlan` 등). 단위 테스트 `cheer_me_weight_test.dart` 추가.

### Changed

- **레이어 경계 강제 — `presentation → data` import 0 달성** (S2):
  - secret pin infra(`secureStorageDataSourceProvider` / `secretPinRepositoryProvider`)를 `core/di/infra_providers.dart`(조립 루트)로 이전, `secret_diary_providers.dart`는 UseCase provider만 유지.
  - onboarding·SE 경로 domain 경유 전환. `quality` Step 2를 `--strict`로 승격.
- **자가응원 컨트롤러 → UseCase 위임** (S2-C): build/add/update/delete/reorder 전부 `UseCase.execute()` 경유. 중복 validation(빈 내용·길이·개수) 제거 → UseCase 담당. **계약 보존**: `ValidationFailure`만 catch해 UI용 `bool(false)`로 변환, 영속화 오류(`CacheFailure` 등)는 전파. `SettingsRepository` import 제거 → 컨트롤러 Repository 직접 호출 **0건**.
- **`NotificationSettingsService` facade 분해** (S5): 1,262줄 God class → 얇은 facade **729줄**. `applySettings` / 권한 / FCM / `@visibleForTesting` static override는 facade 유지, `CheerMeQueuePlan`은 facade에서 `export`해 기존 import 경로 보존. deterministic(seed/SHA1)·legacy(`Random`) 경로 **통합하지 않고 분리만** — RNG 의미 보존.
- **날짜 포맷 단일 진입점** (S1-B): 호출부 5파일(diary_detail / diary_item_card / emotion_line_chart / emotion_calendar day_cell / message_card `_DateFormatter`) 인라인 `DateFormat` 제거 → production 인라인 `DateFormat` **0건**.

### Removed

- **데드코드 10파일 삭제** (production 8 + test 2, S1-A) — 심볼명·배럴 import 전수 교차 검증 후 삭제:
  - `widgets/emotion_garden.dart`(+test), `widgets/activity_heatmap.dart`(statistics heatmap_card 대체), `widgets/settings_components.dart`(settings/ 대체), `widgets/delete_all_diaries_dialog.dart`(data_management_section 인라인), `widgets/common/expandable_text.dart`, `widgets/settings/settings.dart`(미사용 배럴), `core/constants/app_changelog.dart`(원격 JSON 전환), `core/utils/time_utils.dart`(+test).

### Fixed

- **diagnostic Cheer Me pending 카운트** (S4): `id==1001`만 세어 1002–1007을 누락하던 것을 `NotificationService.isCheerMeId`로 전체 큐 범위(1001–1007) 반영.
- **`prompt_constants` lint** (S0): `'${visionScopeNote}'` 뒤 문자가 한글이라 보간 브레이스 불필요(`unnecessary_brace_in_string_interps`) → `--fatal-infos` 게이트 실패. `'$visionScopeNote'`로 교정, 출력 문자열 불변.

---

## [1.4.59] - 2026-07-05

### Fixed (Groq Vision API — 8K TPM 413/429 실측 대응)

- **Vision API 전송 이미지 상한 1장으로 축소** (`AppConstants.maxImagesPerVisionAnalysis = 1`):
  - v1.4.58의 3장 클램프 + 768px 다운스케일만으로는 Groq 무료 티어 **8K TPM** 한도에서 2장 이상 첨부 시 413 `rate_limit_exceeded`가 지속 발생 (에뮬레이터 실측: 1장 ✅, 2·4장 ❌ 413).
  - 저장·갤러리 한도(5장)는 유지하고, `GroqRemoteDataSource`는 **첫 번째 사진 1장만** Vision payload에 포함 (`sublist(0, 1)`).
  - `maxImagesPerVisionRequest` 상수를 `AppConstants.maxImagesPerVisionAnalysis`에 위임해 단일 SSOT 유지.
- **Vision API 전송용 별도 다운스케일 파이프라인** (`ImageService.encodeMultipleForVisionApi`):
  - 저장본(최대 1920px, quality 85)과 분리하여 API 전송 시에만 **384px / JPEG Q55** 임시 파일 생성 (`Directory.systemTemp`).
  - 인코딩 완료 후 임시 파일 즉시 삭제 — 사용자 갤러리·일기 저장 품질 불변.
  - 압축 실패(손상 이미지·테스트 더미 바이트) 시 원본 경로 폴백 + debug assert 로그.
- **413/429 Vision 실패 시 텍스트 분석 폴백** (`DiaryRepositoryImpl`):
  - `ApiException` statusCode 413(TPM) / 429(RPM) 캐치 → Vision 경로 중단 후 `analyzeDiary()` 텍스트 분석으로 전환.
  - 첨부 사진은 DB에 그대로 저장; 캐시 키는 `GroqCacheKey.forText()`로 전환해 Vision 해시 캐시 오염 방지.
  - 기타 API 오류(400, 5xx 등)는 기존과 동일하게 rethrow.
- **프롬프트 Vision 범위 명시** (`PromptConstants.createAnalysisPromptWithImages`):
  - `imageCount` 단일 파라미터 → `attachedImageCount` + `analyzedImageCount` 분리.
  - 첨부 N장·분석 1장 불일치 시 `"AI 이미지 분석에는 대표 사진 1장만 반영됩니다."` 문구 자동 삽입.

### Changed (UI)

- `ImagePickerSection` 안내 문구 상태별 분기:
  - 0장: `"사진을 첨부하면 AI가 대표 사진 1장을 함께 분석해요"`
  - 1장: `"첨부 1장 · AI가 사진과 함께 분석해요"`
  - 2장+: `"첨부 N장 · AI 분석에는 첫 번째 사진 1장만 반영"`

### Testing

- `groq_remote_datasource_test.dart`: Vision payload 1장 클램프·`encodeMultipleForVisionApi` 호출 검증 갱신.
- `diary_repository_impl_test.dart`: 413/429 Vision 폴백 시나리오 + 텍스트 캐시 키 전환 테스트 추가.
- `image_service_test.dart`: `encodeToBase64DataUrlForVision` / `encodeMultipleForVisionApi` 단위 테스트 추가.
- `prompt_constants_vision_test.dart` (신규): `attachedImageCount`/`analyzedImageCount` 프롬프트 문구 검증.
- `integration_test/groq_vision_emulator_smoke_test.dart` (신규): 에뮬레이터 실 Groq API 1/2/4장 스모크 (1장 제한 후 전 케이스 green).
- `integration_test/assets/photo_{0..3}.jpg` (신규): 스모크 테스트용 고해상도 샘플 이미지.
- `mock_datasources.dart`: `visionShouldThrow` / `visionException` mocktail 스텁 추가.

### Docs

- `.claude/rules/architecture-layers.md`: Vision 1장 정책, 384px API 전송, 413/429 폴백 문서화.
- `docs/update.json`, `docs/index.html` v1.4.59 릴리스 노트 동기화.

### Verified (에뮬레이터 실측)

- API 스모크: 1장 ~1.5s ✅, 2장(클램프→1) ~22.7s ✅, 4장(클램프→1) ~22.7s ✅ (이전 2·4장 413).
- UI E2E: 안내 문구, 텍스트-only 분석, **사진 2장 + Vision 분석** 성공 (sentiment 8, 413/429 없음).

## [1.4.58] - 2026-07-05

### Fixed (Groq Vision API — qwen3.6-27b 실측 회귀 수정)

- **Vision `reasoning_effort: none` 추가** (`groq_remote_datasource.dart`):
  - qwen/qwen3.6-27b 기본 thinking 모드가 completion 토큰 예산을 추론에 소진 → `response_format: json_object` 검증 실패(400 `json_validate_failed`) 발생.
  - Vision 요청에만 `reasoning_effort: 'none'` 설정하여 JSON 응답 안정화 (텍스트 gpt-oss-120b 경로는 기존 `low` 유지).
- **Vision 이미지 상한 클램프** (`maxImagesPerVisionRequest = 3`):
  - Groq Vision API는 요청당 최대 3장 — 4장 이상 전송 시 400 "Too many images provided".
  - 앱 저장 한도(5장)와 분리하여 분석 요청에는 앞 3장만 `sublist(0, 3)`으로 전송.
  - 프롬프트 `imageCount`도 클램프된 개수와 동기화.
- **413 TPM 한도 오류 메시지** (`_mapHttpStatusToMessage`):
  - Groq 무료 티어 8K TPM 초과 시 413 `rate_limit_exceeded` 반환 — 고해상도 이미지 3장 조합에서 발생 가능.
  - 사용자 안내: "요청이 너무 큽니다. 사진 수를 줄여 다시 시도해주세요." (재시도 무의미, 요청 축소 필요).

### Testing
- `groq_remote_datasource_test.dart` 회귀 테스트 2건 추가:
  - Vision 요청 body에 `reasoning_effort: none` 포함 검증.
  - 4장 이미지 입력 시 API payload에 image_url 3개만 포함 검증.
- `groq_remote_datasource_test.dart` 전체 46건 green.

### Docs
- `.claude/rules/architecture-layers.md`: Vision `reasoning_effort`, 이미지 상한, 413 TPM 제약 문서화.
- `docs/update.json`, `docs/index.html` v1.4.58 릴리스 노트 동기화.

## [1.4.57] - 2026-07-04

### Changed (Groq AI Model Migration)

- **텍스트 감정 분석 모델 교체**: `llama-3.3-70b-versatile` → `openai/gpt-oss-120b` (Production 등급, 비용 효율 ↑, 한국어 성능 유지)
- **비전(이미지 분석) 모델 교체**: `meta-llama/llama-4-scout-17b-16e-instruct` → `qwen/qwen3.6-27b` (폐기 모델 대체, 유일한 비전 지원 후보)
- Groq 요청 파라미터 대응 (reasoning 모델 특성 반영):
  - `max_tokens` → `max_completion_tokens: 2048` (텍스트/비전 모두)
  - 텍스트 요청에만 `reasoning_effort: "low"`, `include_reasoning: false` 추가 (JSON 응답 잘림 방지 + 방어)
- 관련 코드/테스트/문서 동기화:
  - `app_constants.dart`, `groq_remote_datasource.dart`
  - `image_service_test.dart`
  - CLAUDE.md, `.claude/rules/architecture-layers.md`, `.claude/skills/groq-expert.md`
- 실 API 검증 완료 (에뮬레이터 + 실제 키): 3개 캐릭터 분석, 위기 감지(`is_emergency`) 경로, JSON 스키마, 한국어 응답 품질, truncation 없음 확인
- deprecation 대응: 7/17(비전), 8/16(텍스트) 마감 전 조기 릴리스로 미업데이트 사용자 보호

### Notes
- 캐시 키, 프롬프트, 파서 등은 모델 독립적이라 변경 불필요 (자동 무효화됨)
- Phase 2 (원격 설정) 는 후속 작업 예정

## [1.4.56] - 2026-07-04

### Improved (P1 Notification Defense Completion - P1-3/P1-4)

**P1-3: 알림 ID 중앙화 및 충돌 방어 강화 (id-conflict-checker 관점)**

- `NotificationService`에 모든 고정 ID 중앙 상수화:
  - `weeklyInsightId = 2002`
  - `safetyFollowupId = 2004`
  - `cbtBaseId = 3001`, `cbtIdRange = 1000`
  - `generateCbtNotificationId(patternName)` 헬퍼 추가 (결정적 해시 기반 생성).
- `scheduleWeeklyInsight()` 내부 `const weeklyInsightId = 2002` 제거, 중앙 상수 참조로 변경.
- `SafetyFollowupService.notificationId = NotificationService.safetyFollowupId`로 중앙 참조.
- `scheduleNextMorning()` (CBT 동적 ID) 에 collision defense 추가:
  - `getPendingNotifications()` 로 현재 예약 상태 조회.
  - 고정 ID (daily, fcm, weekly, safety)와 pending ID와 충돌 시 범위 내 perturbation (최대 20회).
  - pending 조회 실패 시 fail-open (스케줄링 우선).
- 테스트: `notification_service_test.dart` 에 ID 상수 고정값 검증, generator 결정성 테스트 추가.

**P1-4: 시나리오 커버리지 + 추가 레질리언스 (scenario-tester + resilience)**

- `_applyCheerMeQueueDiff()` 강화:
  - cancel 루프와 schedule 루프를 per-item try/catch 로 변경.
  - 실패 시 해당 항목만 스킵, 나머지 계속 처리.
  - kDebugMode 디버그 로그 + analyticsLog null 시 `CrashlyticsService.recordError` (reason: 'cheerme_*_partial_failure').
  - success 플래그 집계 유지.
- 테스트 보강:
  - `fcm_service_test.dart`: mindcare 메시지 `{name}` 패턴 절대 미포함 검증, low(1.0)/high(10.0) 경계 커버 테스트.
  - `notification_settings_service_test.dart`: "일부 스케줄 실패 시에도 나머지 진행" resilience 테스트 (override로 2번째 실패 시뮬).
  - 기존 경계값(null, empty, 3.0/3.1/6.0/6.1) 및 static reset 패턴 보강.
- NotificationMessages: mindcare 경로는 applyNamePersonalization 호출 안 함 (CheerMe만 허용) 검증 강화.

### Testing
- P1-3/P1-4 관련 신규/보강 테스트 다수 추가. notification_*_test, fcm_service_test, safety_followup_service_test 등 전체 green.
- `flutter analyze --fatal-infos` clean, format check 통과.
- `scripts/run.sh quality` 핵심 게이트 (analyze + format + test) 통과 (design-audit 는 pre-existing presentation color 이슈).

### Docs
- CHANGELOG.md, tasks/lessons.md, docs/til/FCM_IDEMPOTENCY_LOCK.md 에 P1 교훈 및 변경사항 기록.
- update.json (사용자 릴리스 노트), docs/index.html (GitHub Pages) 업데이트.

---

## [1.4.55] - 2026-07-02

### Added
- **일기 작성 시 과거 날짜 선택 및 백필 지원** (`lib/presentation/screens/diary_screen.dart`, `lib/domain/usecases/analyze_diary_usecase.dart`, `lib/domain/repositories/diary_repository.dart`, `lib/data/repositories/diary_repository_impl.dart`):
  - 작성 화면에 날짜 선택 ActionChip 추가 (기본값 "오늘"). 탭 시 DatePicker 표시 (하한: 5년 전, 상한: 오늘, 미래 선택 불가).
  - 라벨 동적 표시: "오늘" / "어제 (7월 1일)" / "6월 15일 (17일 전)".
  - `AnalyzeDiaryUseCase.execute()`에 `entryDate` 파라미터 추가. 내부 `_resolveCreatedAt()`에서:
    - 미지정 또는 오늘 → 현재 시각
    - 과거 날짜 → 선택한 날짜 + 현재 시:분:초 병합 (동일 날짜의 여러 일기 작성 순서 보존)
    - 미래 날짜 → `ValidationFailure` (도메인 레벨 차단)
  - `DiaryRepository.createDiary(createdAt)` 파라미터 지원. Repository/DataSource 레이어에서 `now()` 하드코딩 제거.
  - `getTodayDiaries()`에 `< 내일 0시` 상한 방어 추가.
  - DB 스키마 변경 없음 (기존 `createdAt` 필드 활용).

- **KST 타임존 유틸리티** (`lib/core/utils/time_utils.dart`): `getCurrentKstTime()`, `utcToKst()`, `formatIso8601Kst()`. `timezone` 패키지 기반 정확한 한국 시간 처리. 전용 단위 테스트 6건 추가.

### Changed
- Diary 생성 전체 파이프라인에 `entryDate` 지원 전파 (UI → UseCase → Repository → LocalDataSource).
- `DiaryScreen` 상태 관리에 `_screenEntryDay` / `_selectedDate` 도입으로 자정 넘김 시에도 기준일 유지.

### Testing
- 신규 테스트 대거 추가 및 기존 테스트 보강:
  - UseCase 6건 (날짜 해결 로직, 미래 차단, createdAt 병합)
  - Widget 테스트 3건 (날짜 칩 렌더링, DatePicker 상호작용, 과거 선택 시 createdAt 전달)
  - `time_utils_test.dart` 6건
  - 다수 provider / repository 테스트 리팩토링
- `scripts/run.sh test-affected`로 12개 affected 테스트 + 전체 스위트 (1,711건) green 확인.

### Chore / Infrastructure
- **CI 안정화**: `scripts/run.sh` 상단에 fvm shim 추가 (`flutter()` → `fvm flutter`). pre-push hook이 사용자의 PATH flutter(3.41.4 user-branch) 대신 프로젝트 fvm pinned `stable` (3.38.9)을 사용하도록 보호. ink_sparkle.frag 셰이더 디코드 실패 같은 환경 드리프트 버그 차단. (CLAUDE.md "flutter 대신 fvm flutter" 규약 준수)
- 세션/프로젝트 관리: `tasks/lessons.md`에 mocktail 관련 교훈 기록, `.gitignore` (.claude/tmp/, harness runs/), `.serena/project.yml` 갱신.

---

## [1.4.54] - 2026-05-02

### Added
- **Firebase Performance 측정 인프라** (`lib/core/observability/performance_traces.dart`, `pubspec.yaml`): `firebase_performance: ^0.10.0+11` 의존성 추가. `PerformanceTraces.measure()` 헬퍼로 `TimelineTask` + Firebase Trace를 동시에 래핑하는 추상화 도입. 4개 trace 상수 정의 — `db.getAllDiaries`, `groq.analyze`, `notification.applySettings`, `first.diaryList.paint`. `FirebaseService`에서 prod 환경에만 collection enable, debug는 `dart:developer` Timeline로 폴백.
- **Groq 응답 SQLite 캐싱** (`lib/data/datasources/local/sqlite_local_datasource.dart`, `lib/data/datasources/local/groq_cache_key.dart`): DB schema v7 → v8 마이그레이션으로 `groq_analysis_cache` 테이블 + `last_used_at` 인덱스 신설. `GroqCacheKey`는 `model + content_normalized + character + userName + imageHashes + promptVersion`을 SHA-256으로 해싱하며 content는 공백 압축 정규화. LRU 1000건 임계 도달 시 `last_used_at` 오래된 순으로 eviction. `is_emergency=true` 응답은 캐시 미저장 (위기 감지 매번 재평가). `PromptConstants.version` 상수로 프롬프트 변경 시 캐시 일괄 무효화 가능.
- **알림 큐 diff 알고리즘** (`lib/core/services/notification_diff_planner.dart`): 신규 91줄 순수 함수 모듈. `getPendingNotifications()`로 추출한 현재 예약 상태와 새 plan을 비교하여 cancel/reschedule 변경분만 산출. 동일 plan 재적용 시 platform channel 호출 0건 달성. ID는 일기 ID/날짜 기반 결정적 생성으로 재계산마다 동일.
- **DiaryListController.addOrUpdateDiary** (`lib/presentation/providers/diary_list_controller.dart`): 분석 후 메모리 상태 직접 갱신용 메서드. `DiaryAnalysisController`의 `invalidate()` 풀스캔 호출을 `addOrUpdateDiary(diary)`로 교체하여 분석 후 SQLite 풀스캔 0건.

### Changed
- **Cheer Me 7일 알림 큐 재구축** (`lib/core/services/notification_settings_service.dart`, `lib/core/services/notification_service.dart`, `lib/main.dart`): 단일 시점 reminder를 7일치 일별 큐로 재설계 (+1176/-322 lines). `requiresCheerMeQueueRebuild()` 게이트, `getPendingNotifications()` 노출, `getRandomMindcareBody()` 폴백 로직 정비. 자가응원 메시지 변경/이름 변경/시간 변경 등 트리거에서 큐 전체를 멱등적으로 재생성.
- **applySettings diff 통합** (`lib/core/services/notification_settings_service.dart`): `notification_diff_planner.diffCheerMeQueue()` 결과만 cancel/schedule. diff 결과가 비어있으면 `reminder_unchanged` analytics 이벤트 발행으로 캐시 적중 모니터링. `PerformanceTraces.measure(notificationApplySettings)` trace로 응답성 측정.
- **DiaryRepositoryImpl 캐시 통합** (`lib/data/repositories/diary_repository_impl.dart`): `analyze()`에서 cache lookup → miss 시 remote 호출 → 응답 저장 흐름 도입. 캐시 read/write 실패는 분석 흐름을 막지 않고 graceful degrade.
- **AnalysisResponseParser top-level 함수 추출** (`lib/data/dto/analysis_response_parser.dart`, `lib/data/datasources/remote/groq_remote_datasource.dart`): `parseAnalysisResponseString` top-level 함수로 분리. `groq_remote_datasource`는 4KB+ 응답을 `compute()`로 isolate 오프로드하여 메인 isolate jank 방지. `compute()` 실패 시 메인 isolate fallback 안전장치.

### Fixed
- **Groq retry 복원력 회복** (`lib/data/datasources/remote/groq_remote_datasource.dart`): 이전 리팩토링 과정에서 누락된 retry 로직을 복원. 5xx/타임아웃에 대한 지수 백오프 재시도가 다시 활성화되어 일시 장애 내성 회복. 테스트 472줄 전면 재구성으로 retry 시나리오 검증 강화.

### Testing
- **신규 +41 / 회귀 보강 +다수** (`test/`): 1696/1696 그린.
  - `notification_diff_planner_test.dart` 8건 (동일 plan 재적용 0-call, 변경분만 reschedule)
  - `notification_settings_service_test.dart` P1-1 회귀 4건 + 기타 +454줄
  - `groq_analysis_cache_test.dart` 7건 (CRUD + LRU + emergency 제외)
  - `groq_cache_key_test.dart` 9건 (해시 결정성, 정규화, 컴포넌트 변경 시 키 분리)
  - `diary_repository_impl_test.dart` cache 7건 + 추가 254줄
  - `diary_analysis_controller_test.dart` invalidate → addOrUpdateDiary 동작 갱신
  - `analysis_response_parser_test.dart` 3건 (top-level 함수 + 빈 입력)

### Chore
- **DB 마이그레이션 ADD-only 준수** (`lib/data/datasources/local/sqlite_local_datasource.dart`): v7 → v8 ALTER만 사용, DROP 없음 (`CLAUDE.md` 규약 준수). `_onCreate`/`_onUpgrade` 동기화 유지.
- **CI/CD 게이트**: `flutter analyze` clean, marionette_flutter info만 잔존.

---

## [1.4.53] - 2026-04-05

### Fixed
- **Self-Encouragement timeAware 모드 실제 구현** (`lib/core/services/notification_settings_service.dart`): `MessageRotationMode.timeAware` 선택 시 `messages[Random().nextInt(messages.length)]`로 random과 동일하게 동작하던 버그 수정. morning(5-11h)/afternoon(12-17h)/evening(18-4h) 시간대별 `timeCategory` 필터링 로직 추가, 매칭 메시지 없을 때 전체 풀 폴백 안전장치 포함. `selectMessage()`에 `DateTime? now` 파라미터 추가로 테스트 주입 가능.
- **emotionAware 이중 로직 통일** (`lib/core/di/infra_providers.dart`): `GetNextSelfEncouragementMessageUseCase` + 테스트 (485줄) 전량 삭제. Service가 유일한 메시지 선택 경로로 통일되어 emotionAware/timeAware 로직 분기가 한 곳에서만 관리됨. Provider 등록(`infra_providers.dart`)도 함께 제거.
- **freezed `@JsonKey` invalid_annotation_target 경고 해소** (`analysis_options.yaml`): freezed constructor parameter에 `@JsonKey(includeIfNull: false)` 사용 시 발생하는 경고를 `invalid_annotation_target: ignore`로 처리 (freezed 공식 권장 패턴).

### Added
- **timeCategory 입력 UI** (`lib/presentation/widgets/self_encouragement/message_input_dialog.dart`): `MessageInputResult` record 타입 도입. ChoiceChip 4종(전체/아침/오후/저녁) UI 추가. 수정 모드에서 기존 timeCategory 프리로드 지원. `SelfEncouragementController.addMessage()`/`updateMessage()`에 `{String? timeCategory}` optional 파라미터 추가.
- **시간대 뱃지 표시** (`lib/presentation/widgets/self_encouragement/message_card.dart`): `_timeCategoryIcon()`/`_timeCategoryLabel()` 헬퍼로 메시지 카드에 시간대 아이콘+라벨 뱃지 렌더링.
- **RotationModeSheet timeAware 옵션** (`lib/presentation/widgets/settings/message_rotation_mode_sheet.dart`): 기존 3개(random/sequential/emotionAware) RadioListTile에 timeAware용 '시간대 맞춤 선택' 항목 추가.

### Testing
- **selectMessage() 단위 테스트 220줄** (`test/core/services/notification_settings_service_select_message_test.dart`): timeAware 시간대 필터링 (morning/evening 경계값), 매칭 없을 때 폴백, emotionAware 가중치(거리 ≤1→3x) 및 null writtenScore 균등 가중치 검증 6개 케이스.
- **MessageInputDialog 위젯 테스트 17건** (`test/presentation/widgets/self_encouragement/message_input_dialog_test.dart`): timeCategory ChoiceChip 선택/해제, 수정 모드 프리로드, `MessageInputResult` record 반환값 검증, 빈 입력 유효성 검사 등.

---

## [1.4.52] - 2026-03-23

### Fixed
- **공감 메시지 4줄 잘림 제거** (`lib/presentation/widgets/result_card/empathy_message.dart`): `ResultCard`는 `diary_screen`, `diary_detail_screen` 모두 `SingleChildScrollView` 안에 렌더링되므로 내부 truncation이 불필요했음. `maxLines: 4` + `TextOverflow.ellipsis` + `AnimatedCrossFade` + `TextPainter` 측정 + "전체보기/접기" 토글 로직 전체 제거. `StatefulWidget` → `StatelessWidget` 전환으로 코드 90줄 → 62줄 단순화.

---

## [1.4.51] - 2026-03-15

### Added
- **Accessibility Sprint 3 — L1 AppAccessibility 유틸 점진적 도입** (`lib/core/accessibility/app_accessibility.dart`): 기존 AppAccessibility 유틸 중 `diaryItemLabel`, `dateLabel` 2종 적용에 그쳤던 구조에서 L1 레벨 유틸을 코드베이스 전반에 점진적으로 도입 시작. Sprint 3 백로그 항목과 연계.

### Fixed
- **Fastlane `Dir.chdir("..")` 경로 오류** (`android/fastlane/Fastfile`): Fastfile CWD는 `android/fastlane/`이므로 `Dir.chdir("..")` → `android/` 이동 — `pubspec.yaml` 미발견으로 CD 파이프라인 실패. `PROJECT_ROOT = File.expand_path("../..", __dir__).freeze` 상수로 교체하고 4곳 `Dir.chdir` + 3곳 `aab:` 경로 모두 절대경로 기반으로 수정.

### Changed
- **도메인 엔티티 freezed 패턴 전환** (`lib/domain/entities/`): `Statistics`, `NotificationSettings`, `Diary`, `SelfEncouragementMessage` 4개 엔티티를 freezed 패턴으로 전환 완료 (Phase 3-1). `copyWith` 자동 생성, `==`/`hashCode` 일관성 보장.
- **mocktail `extends Mock` 전환** (`test/`): 수동 Mock 클래스에서 `extends Mock` 패턴으로 전환 (Phase 1+2). talker 기반 로깅 인프라 추가로 테스트 디버깅 가시성 향상.

### Chore
- **riverpod_annotation + riverpod_generator 추가** (`pubspec.yaml`): `riverpod_annotation: ^2.6.1`, `riverpod_generator: ^2.6.3` 의존성 추가 (Phase 3-3). 신규 코드 전용 코드젠 기반 Provider 작성 경로 확보.

---

## [1.4.50] - 2026-03-14

### Fixed
- **Cheer Me {name}님 플레이스홀더 미치환 (4개 복합 원인)** (`lib/core/constants/notification_messages.dart`, `lib/presentation/providers/user_name_controller.dart`, `lib/main.dart`):
  - Fix D: `_nameWithSuffixPattern` 정규식 `[,의은을이]?` → `(?:[,의은을이]|에게|께)?` — 2자 조사 `에게`/`께` 미커버로 `님에게`, `님께` 잔류 해소
  - Fix C: `getRandomReminderTitle()` / `getRandomReminderMessage()`에 optional `[String? userName]` 파라미터 추가 + `applyNamePersonalization()` 호출 — 개인화 미적용 경로 해소
  - Fix B: `setUserName()`에서 `selfEncouragementProvider.valueOrNull ?? []`(AsyncLoading=null → 스킵) → `await selfEncouragementProvider.future`로 교체 — 로딩 완료 전 reschedule 누락 해소
  - Fix A: `main.dart` `hasReminder` 조기반환에 `hasPlaceholder` 체크 추가 — 이전 버전에서 bake-in된 `{name}` 리터럴 알림을 강제 재스케줄로 덮어쓰기
- **KoreanTextFilter 중복 동사 패턴 오탐** (`lib/core/services/korean_text_filter.dart`): `~하고 하기` 패턴을 `hasIssue` 트리거에서 제외하고 경량 교정 브랜치에 이동 — `filterMessage` length guard가 정상 교정 결과를 차단하는 문제 해소

### Testing
- **알림 개인화 테스트 확장** (`test/core/constants/notification_messages_test.dart`): `에게`/`께` 조사 커버리지 9개 케이스, `getRandomReminderTitle` userName 파라미터 5개 케이스 추가; 테스트 기대값 `reminderTitles contains` → `{name} 미포함` 검증으로 변경
- **UserNameController reschedule 테스트 수정** (`test/presentation/providers/user_name_controller_test.dart`): 빈 메시지 목록에서 reschedule 스킵 → 1회 호출 검증으로 변경 (Fix B 반영)

### Chore
- **CLAUDE.md 보호 파일 섹션 추가**: GitHub Pages (`docs/`) + GitHub Actions (`.github/workflows/`) 삭제 금지 목록 명시
- **메모리 파일 분할 재구성** (`.claude/memories/`): 7개 대용량 TIL 파일 → 13개 포커스 파일로 분할 (MEMORY.md 200줄 제한 준수)
- **진행 아카이브 정리** (`.claude/progress/archive/`): 누적된 분석/요약 파일 정리 → `.gitkeep` 유지

---

## [1.4.49] - 2026-02-27

### Added
- **디자인 토큰 시스템 확립** (`lib/core/theme/app_colors.dart`): Primary 팔레트를 스카이 블루(#87CEEB)로 정의; 텍스트용 `primaryDark`(#4A90B8, WCAG AA 충족), theme 경유 `primaryColor`(#7EC8E3) 삼각형 토큰 체계 수립 — 분산된 하드코딩 색상을 단일 소스로 통합
- **스플래시 화면 리디자인** (`lib/presentation/screens/splash_screen.dart`): `_entranceController`(800ms one-shot, easeOutBack) + `_loopController`(2500ms repeat/reverse) 이중 컨트롤러 아키텍처 도입; `Listenable.merge()` 기반 `AnimatedBuilder` 연결로 상태 관리 단순화; 디자인 토큰 마이그레이션 완료
- **접근성 Sprint 1+2 완료** (`lib/presentation/`): 14개 화면 전체 `AccessibilityWrapper(screenTitle:)` 추가; `fullscreen_image_viewer`, `mindcare_welcome_dialog`, `activity_heatmap` 등 theme-aware 색상 매핑(`Colors.black87→scrim.withValues()`, `Colors.white→onSurface`) 완료

### Fixed
- **Stack 내부 Column 좌측 쏠림** (`lib/presentation/screens/splash_screen.dart`): `Stack` 내부에서 `loose constraints`가 전파되어 `Column`이 자식 너비로 수축하는 현상 수정; `SizedBox(width: double.infinity)` 추가로 부모 너비 명시적 상속 적용
- **Zone mismatch 오류** (`lib/main.dart`): `runZonedGuarded` + `runApp` 병용 시 `WidgetsFlutterBinding` 등 binding 초기화가 outer zone에서 실행되어 발생하는 불일치 수정; `bindingInitializer`를 `runZonedGuarded` 콜백 내부로 이동

### Testing
- **스카이 블루 팔레트 테스트 기대값 갱신** (`test/core/theme/app_colors_test.dart`): Primary 토큰 변경에 따라 테스트 expected 값 일괄 업데이트; 색상 시스템 회귀 방지
- **`withAlpha` → `withValues` 기대값 갱신** (`test/`): Flutter 3.x deprecation에 따른 diagnostic 위젯 테스트 기대값 업데이트

### Chore
- **세션 자동화 파이프라인 강화** (`.claude/`): session-wrap v2 (MEMORY.md / progress / TIL INDEX 자동화), task-done 스킬, model-strategy 규칙, MCP 설정, 메모리 파이프라인 P1+P2 개선

---

## [1.4.48] - 2026-02-27

### Added
- **`AppDurations`** (`lib/core/theme/app_durations.dart`): 애니메이션 지속 시간 토큰 클래스 도입; `fast(200ms)`, `normal(300ms)`, `slow(500ms)` 상수 추가 — 분산된 Duration 리터럴을 단일 소스로 통합
- **`darkTheme` textTheme 완성** (`lib/core/theme/app_theme.dart`): `displayLarge`→`labelSmall` 전 범위 textTheme 정의; 공백으로 남아있던 스타일 모두 채움
- **빈 상태 화면** (`lib/presentation/screens/diary_screen.dart`): 일기 미작성 시 빈 상태 안내 위젯 추가 (TASK-UI-006)
- **글자수 카운터** (`lib/presentation/screens/diary_screen.dart`): 일기 입력 중 실시간 글자수 카운터 표시 (TASK-UI-007)
- **분석 단계 UI** (`lib/presentation/screens/diary_screen.dart`): 분석 중 단계별 진행상황 표시 (TASK-UI-008~009)
- **에이전트 명세 3종** (`.claude/agents/`): `a11y-audit`, `l10n-manager`, `notification-tester` 에이전트 spec 추가

### Fixed
- **FCM 마음케어 중복 알림** (`functions/src/services/fcm.service.ts`): Firebase Functions retry + 부분 실패 시 3회 중복 발송되던 문제를 Firestore `create()` 원자적 잠금(pre-lock 패턴)으로 해결; `acquireSendLock` / `completeSendLock` / `releaseSendLockOnFailure` 3-함수 패턴 도입 — fail-open → fail-safe 전환
- **라이트 전용 그라디언트** (`lib/presentation/widgets/`): `Colors.white` 기반 그라디언트가 다크모드에서 깨지던 문제 수정 (TASK-UI-013)
- **`withAlpha` → `withValues` 마이그레이션** (`lib/`): Flutter 3.x deprecation에 따라 `withAlpha()` → `withValues(alpha:)` 전환

### Changed
- **하드코딩 색상 토큰화** (`lib/presentation/`): `Colors.*`, `Color(0x...)` 직접 사용 → `AppColors.*` 테마 토큰 교체 (TASK-UI-004~005); 다크/라이트 양 모드 자동 대응

### Testing
- **FCM 백그라운드 핸들러 테스트** (`test/core/services/`): `notification != null` guard 로직 검증, data-only 메시지 처리 조건 커버; guard log 개선

### Chore
- **Skill 커맨드 래퍼 69개** (`.claude/commands/`): 모든 스킬에 대한 슬래시 커맨드 명세 파일 추가
- **스킬 자동 트리거 시스템 강화** (`.claude/rules/`): P0~P5 우선순위 레이어 기반 트리거 조건 명확화

---

## [1.4.47] - 2026-02-24

### Added
- **`ApplyNotificationSettingsUseCase`** (`domain/usecases/`): 알림 설정 적용 로직을 Domain UseCase로 분리; `NotificationSettingsController`에서 Service 직접 호출 제거 → 의존성 역전 원칙 완성
- **`NotificationScheduler` 추상 인터페이스** (`domain/repositories/notification_scheduler.dart`): Port/Adapter 패턴으로 알림 스케줄러를 Domain 계층으로 편입; `NotificationSchedulerImpl`이 어댑터로 `NotificationSettingsService`를 감쌈
- **EmotionAware 메시지 선택** (`GetNextSelfEncouragementMessageUseCase`): 최근 감정 점수 기반 레벨 필터링 (low≤3, medium 4-6, high>6) + 매칭 메시지 없을 시 전체 풀 랜덤 폴백; `recentEmotionScore` 파라미터 추가
- **`cancelNotificationOverride` + `resetForTesting()`** (`NotificationService`): 미초기화 환경(테스트)에서 `LateInitializationError` 우회용 `@visibleForTesting static Function? override` 패턴 추가
- **SDD 문서 트리오** (`docs/spec.md`, `docs/plan.md`, `docs/tasks.md`): REQ-001~083 요구사항 명세, 아키텍처 결정 기록(ADR), REQ 매핑 태스크 백로그 신규 작성; `sdd-workflow.md` 규칙 활성화
- **알림 중복 방지** (`NotificationService`, `splash_screen.dart`): 앱 시작 시 리마인더(ID 1001)가 이미 pending이면 재스케줄 skip; FCM 백그라운드 핸들러에서 `notification` 필드 있을 시 early-return → OS 표시 1회만 보장
- **`dailyReminderId` 공개 상수** (`NotificationService`): pending 체크 외부 접근용으로 visibility 확대

### Testing
- **DiaryScreen 위젯 테스트** (`test/presentation/screens/diary_creation_flow_test.dart`, 9개):
  - `_FirebaseFreeNotifier`: Firebase 없이 `analyzeDiary` 오버라이드 — 순수 Widget 테스트 가능
  - `_ControllableMock(Completer)`: Loading 상태 지속 제어 패턴
  - `devicePixelRatio=1.0 + physicalSize(800×2000)`: 버튼 viewport 확보
  - flutter_animate `delay:600ms` Timer 정리: `pump(700ms)` 패턴 확립 (memory/timer leak 방지)
  - `SafetyBlocked` → followup 알림 예약 검증 (`SafetyFollowupService.scheduleOneTimeOverride` static override)
- **StatisticsScreen 위젯 테스트** (`test/presentation/screens/statistics_screen_test.dart`, 6개):
  - loading / data / error / retry / period-tab / empty-data 6개 상태 전환 커버
  - `AnalyticsService._instance()` Firebase 미초기화 방어 (`try-catch`) — 테스트 환경 안정화
- **NotificationSchedulerImpl 통합 테스트** (`test/core/services/notification_scheduler_impl_test.dart`, 9개):
  - `apply()` → `applySettings()` 위임 end-to-end 검증
  - `recentEmotionScore` emotionAware 전파: single-message 선택, no-score fallback, empty-list skip
  - sequential 모드 wrap-around 및 nextIndex 진행 검증
- **총 1,623 테스트 통과** (신규 16개: TASK-001/002/003 완료)

### Fixed
- **FCM 마음케어 이중 알림** (`fcm_service.dart`): background handler에서 OS 직접 표시 + `showNotification()` 중복 호출 방지
- **앱 재시작 시 리마인더 중복** (`splash_screen.dart`): pending alarm 존재 시 재스케줄 skip; 재부팅 후는 정상 재스케줄
- **`prefer_const_constructors` lint** (`notification_scheduler_impl_test.dart:90`): `final` → `const`
- **dart format** 테스트 파일 3개 자동 포맷 적용

---

## [1.4.46] - 2026-02-20

### Fixed
- **timezone 테스트 CI 호환성** (`test/core/services/safety_followup_service_test.dart`):
  - `safety_followup_service_test.dart` — 기대값 DateTime을 `tz.TZDateTime.from(dt, tz.local)`로 감싸도록 수정
  - CI 환경(TZ=UTC)에서 Seoul 로컬 타임존 기준 예약 시각이 다르게 계산되던 테스트 실패 해소
  - 원인: `DateTime(2026, 2, 6, 10, 0).add(Duration(hours: 24))`는 UTC plain DateTime이어서 TZDateTime 비교 시 불일치

### Added
- **`test-tz` 빌드 명령어** (`scripts/run.sh`):
  - `TZ=UTC flutter test` 래퍼 — CI(UTC 서버)와 동일한 타임존 환경에서 로컬 테스트 실행
  - 사용법: `./scripts/run.sh test-tz [test-path]` — `--coverage` 자동 적용
  - 타임존 민감 테스트(알림 예약 시각, KST 날짜 경계) 사전 검증 용도

### Chore
- **`.gitignore` 개행 정규화**: 파일 말미 누락된 `\n` 추가 (POSIX 호환)

---

## [1.4.45] - 2026-02-19

### Added
- **StatisticsThemeTokens** (`lib/core/theme/statistics_theme_tokens.dart`): 통계 탭 전용 디자인 토큰 시스템 신규 추가
  - `ThemeExtension<StatisticsThemeTokens>` 기반으로 Light/Dark 모드 완전 분리
  - 40여 개 명명된 토큰: 카드·페이지 배경, 텍스트 계층(Primary/Secondary/Tertiary), AppBar 그라데이션, 내비게이션 바, 감정 달력, 차트 툴팁 등 전 영역 커버
  - `StatisticsThemeTokens.of(context)` 헬퍼로 어느 위젯에서나 O(1) 조회
- **`MindlogAppBarVariant` enum**: `defaultStyle` / `statistics` 두 변형 추가
  - `statistics` 변형: 라이트/다크 모드에 따라 그라데이션 색상·버블 투명도·타이틀 색상 자동 전환
- **통계 스크린 다크모드 전면 지원**: 통계 화면 전체가 SystemUI 다크모드와 완벽히 연동

### Changed
- **`AppTheme`** (`lib/core/theme/app_theme.dart`):
  - `extensions` 필드에 `StatisticsThemeTokens.light` / `.dark` 주입 — ThemeExtension 패턴 도입
  - `primaryDark` 색상 `#3A7BC8 → #5BA4C9` 미세 조정 (채도·밝기 보정)
- **`AppColors`** (`lib/core/theme/app_colors.dart`):
  - `statsTextPrimary` `#2C3E50 → #1F2A37` (명도 대비 강화)
  - `statsTextSecondary` `#7F8C9A → #4B5F72` (가독성 향상)
  - `statsTextTertiary` `#A8B5C4 → #617488` (힌트 텍스트 최소 대비 충족)
- **`StatisticsScreen`**: `AppColors` 직접 참조 → `StatisticsThemeTokens` 전환, `MindlogAppBarVariant.statistics` 적용
- **`MainScreen` NavigationBar**: `AppColors` 하드코딩 → `StatisticsThemeTokens` (navGradientTop/Bottom, navBorder, navShadow, navSelected/Unselected, navIndicator)
- **통계 위젯 일괄 토큰화** — 아래 위젯 모두 `AppColors` → `StatisticsThemeTokens` 마이그레이션 완료:
  - `StatisticsHeatmapCard` — isDark 분기·카드 그림자 토큰화
  - `_SummaryCard` / `_StreakCard` — 카드 배경·텍스트·스트릭 컬러 전환
  - `ChartCard`, `KeywordCard` — 카드 스타일 토큰화
- **`PinKeypadWidget`** (비밀일기): 반응형 레이아웃 개선
  - `isCompact` 분기 (screenWidth < 360px): padding·spacing·dot 간격 동적 조정
  - 카드 컨테이너 추가 (`BoxDecoration` 그림자+테두리) — 시각적 강조
- **비밀일기 화면 UI 개선** (`SecretDiaryUnlockScreen`, `SecretPinSetupScreen`): 패딩·폰트 사이즈 미세 조정

### Refactored
- **Skills 문서 구조 개편**: `docs/skills/` (70여 개 MD) → `.claude/skills/` 이동, 경로 단순화
  - `CLAUDE.md`, `.claude/rules/skill-catalog.md`, `skill-workflows.md`, `parallel-agents.md`, `workflow.md` 경로 참조 업데이트
  - 중복 규칙 통합 및 token 최적화 (~20% 절감)

### Tests
- `test/core/theme/statistics_theme_tokens_test.dart` 신규 추가 — ThemeExtension 등록·of() 조회·Light/Dark 값 검증
- `test/presentation/screens/secret_pin_setup_screen_test.dart` 신규 추가 — 2단계 PIN 입력 플로우 위젯 테스트
- `test/presentation/widgets/statistics/statistics_visual_states_test.dart` 신규 추가 — 통계 카드 다크모드 시각 상태 테스트
- `statistics_dark_mode_sections_test.dart` 확장 — 토큰 기반 색상 검증

---

## [1.4.44] - 2026-02-19

### Added
- **비밀일기 기능**:
  - 4자리 PIN 설정/인증 (SHA-256 해시 + salt, flutter_secure_storage 저장)
  - 비밀일기 목록 화면 (SecretDiaryListScreen) — 인증 해제 시 자동 잠금
  - PIN 잠금 해제 화면 (SecretDiaryUnlockScreen) — 3회 실패 시 초기화 링크
  - PIN 설정 화면 (SecretPinSetupScreen) — 2단계 확인 플로우
  - PIN 키패드 위젯 (PinKeypadWidget) — 오류 시 sin 파형 shake 애니메이션
  - 일기 목록에서 롱프레스 → "비밀일기로 설정" / "비밀 해제" 메뉴
  - AppBar `_SecretDiaryEntryButton` — PIN 설정 여부 감시 (hasPinProvider)

### Changed
- **DB 마이그레이션 v7**: `diary` 테이블에 `is_secret` 컬럼 추가
- **통계 제외**: 비밀일기는 통계/히트맵에서 완전 제외
- **비밀 해제 버그 수정**: 비밀 해제 후 일반 목록에 즉시 반영 (`ref.invalidate(diaryListControllerProvider)`)

---

## [1.4.43] - 2026-02-13

### Added
- **Healing Color Schemes 시스템**:
  - `healing_color_schemes.dart` 신규 추가: `mutedTeal`, `pastelComfort` 2종 힐링 테마
  - `cheer_me_section_palette.dart` 신규 추가: Cheer Me 추천 영역 전용 팔레트 (13개 색상 역할 정의)
  - Light/Dark 모드 대응 완료
  - Material 3 ColorScheme 기반 설계
- **Cheer Me 프리셋 템플릿**:
  - 5개 카테고리 추가 (아침 다짐, 자기 위로, 감사 확인, 성장 인정, 과거의 나에게)
  - 각 카테고리당 4개 프리셋 메시지 (총 20개)
  - 가로 스크롤 카테고리 칩 UI
  - 선택 시 자동 입력 필드 채우기
  - 햅틱 피드백 및 애니메이션 전환
- **접근성 문서화**:
  - `CHEER_ME_SECTION_ACCESSIBILITY_CHECKLIST.md` 추가
  - WCAG 대비 요구사항 (4.5:1) 체크리스트
  - 뷰포트/텍스트 스케일 호환성 가이드
- **포트폴리오 문서**:
  - `PORTFOLIO.md` (한글), `PORTFOLIO_EN.md` (영문) 추가
  - 프로젝트 개요, 주요 기능, 아키텍처, 개발 하이라이트

### Changed
- **app_theme.dart**:
  - `healingColorScheme()` 메서드 추가 (Cheer Me 모달 전용 팔레트 반환)
  - `defaultHealingPaletteMode` 상수 추가 (`HealingPaletteMode.mutedTeal`)
- **message_input_dialog.dart** (대규모 리팩토링):
  - 프리셋 템플릿 UI 추가 (카테고리 칩 + 추천 카드)
  - Theme 통합: Light 모드에서 healing color scheme 자동 적용
  - 수정 모드에서는 프리셋 숨김 (입력 필드만 표시)
  - 스크롤 가능 영역 + 고정 버튼 레이아웃

### Added (Tests)
- `app_theme_test.dart`: Healing color scheme 메서드 검증 (+24줄)
- `cheer_me_section_palette_test.dart`: 팔레트 색상 무결성 테스트 (신규)
- `healing_color_schemes_test.dart`: ColorScheme 완전성 검증 (신규)
- `message_input_dialog_test.dart`: 프리셋 템플릿 위젯 테스트 (신규)

### Technical Details
- **Color System Architecture**:
  - 3-tier palette: Base theme → Healing schemes → Section palette
  - Context-aware theme switching (modal-scoped)
  - Material 3 semantic color roles 준수
- **UX Patterns**:
  - Chip selection: background + 1dp border + 6px blur shadow (alpha 0.10)
  - State differentiation: color + weight + shadow
  - Minimum touch target: 48dp (accessibility compliance)

---

## [1.4.42] - 2026-02-11

### Fixed
- **Provider 무효화 버그 수정**:
  - 일기 생성/분석 후 `diaryListControllerProvider` 무효화 누락 수정
  - 두 번째 일기 작성 시 목록에 즉시 표시되지 않던 버그 해결
  - `DiaryAnalysisController.analyzeDiary()` 완료 후 `statisticsProvider` + `diaryListController` 함께 invalidate
  - Provider 무효화 체인 패턴 확립: 생성은 invalidate, 삭제는 낙관적 업데이트
- **Lint 수정**:
  - `prefer_const_constructors` 8개 수정 (테스트 파일)
  - `unnecessary_const` 5개 수정 (lint fix 부작용)

### Changed
- **UI/UX 더보기 패턴 복원** (MEMORY.md 2026-02-05 패턴 적용):
  - 복잡한 인라인 펼치기/바텀시트 분리 방식 제거 → 단일 더보기 방식으로 UX 일관성 확보
  - `EmpathyMessage`: 3줄 축약 → 4줄 기본 표시 + 하단 "전체보기/접기" 토글 버튼 추가
  - `EmotionInsightCard`: 주석 정리 및 포맷팅 개선
  - InkWell ripple + "자세히 보기" 힌트 + chevron 아이콘 패턴 권장

### Removed
- **불필요한 파일 제거**:
  - `lib/presentation/widgets/result_card/analysis_detail_sheet.dart` 삭제 (370줄)
    - 바텀시트 분리 방식 제거로 더 이상 사용하지 않음

### Added
- **FCM 통합 테스트**:
  - `test/integration/fcm_notification_flow_test.dart` 추가 (포그라운드/백그라운드/killed 상태 시나리오)
  - Data-only payload 및 notification payload 처리 검증
  - 개인화 메시지 빌드 로직 테스트
- **위젯 테스트**:
  - `test/presentation/widgets/result_card/emotion_insight_card_test.dart` 추가
  - `test/presentation/widgets/result_card/empathy_message_test.dart` 추가 (펼치기/접기 토글 검증)
- **배포 검증 가이드**:
  - `.claude/deployment-validation-guide.md` 추가 (4-level 검증 프레임워크)
  - MindLog 특수 검증 항목 포함 (SafetyBlockedFailure 무결성, FCM 알림 ID 충돌 체크)
- **구현 로그**:
  - `.claude/implementation-log-view-all-restoration.md` 추가 (더보기 패턴 복원 과정 기록)

### Technical Details
- **Architecture**:
  - Provider Invalidation Chain 패턴 문서화 (MEMORY.md)
  - DiaryListController는 AsyncNotifier → invalidate 없으면 캐시된 오래된 리스트 유지
  - 테스트 전략: `identical()` 사용한 Provider rebuild 검증
- **Test Coverage**:
  - 총 1,505개 테스트 (전체 통과)
  - 커버리지 50.2% (domain/data 레이어 별도 검증 필요)

---

## [1.4.41] - 2026-02-10

### Added
- **DevTools 관측성 강화**:
  - `AppProviderObserver` 신규 추가 (`lib/core/observability/app_provider_observer.dart`)
  - 디버그 모드 전용 Provider 상태 전이 로깅 (생성/업데이트/폐기/실패)
  - `assert()` 기반 zero overhead 구현 (프로덕션 빌드에 완전히 제거됨)
  - main.dart에 `ProviderContainer.observers` 등록
- **알림 진단 UI 추가**:
  - `NotificationDiagnosticWidget` 신규 추가 (600줄, Material 3 기반)
  - 설정 화면에서 알림 예약 상태, 정확한 알람 권한, 배터리 최적화, 시간대 실시간 표시
  - 권한 문제 발견 시 해결 액션 버튼 제공 (정확한 알람 설정, 배터리 최적화 해제)
  - 접기/펼치기 토글, 새로고침 버튼, 요약 배너 (정상/경고 tone)
- **주간 인사이트 가이드 다이얼로그**:
  - `WeeklyInsightGuideDialog` 신규 추가 (269줄)
  - 주간 감정 리포트 기능 소개 (매주 일요일 밤 8시 알림 안내)
  - "나중에" / "통계 보기" 액션 제공
  - mindcareAccent 기반 브랜딩 적용
- **테스트 추가** (8개 파일):
  - `app_provider_observer_test.dart`: ProviderObserver 동작 검증
  - `notification_diagnostic_widget_test.dart`: 진단 위젯 UI 테스트
  - `weekly_insight_guide_dialog_test.dart`: 가이드 다이얼로그 테스트
  - `diary_image_gallery_cachewidth_test.dart`: 이미지 갤러리 cacheWidth 검증
  - `fullscreen_image_viewer_nocache_test.dart`: 전체화면 뷰어 cacheWidth=null 검증
  - `image_picker_section_cachewidth_test.dart`: 이미지 피커 섹션 cacheWidth 검증
  - `character_banner_cachewidth_test.dart`: 캐릭터 배너 cacheWidth 검증
  - `groq_remote_datasource_test.dart`: HTTP timeout 동작 검증 테스트 추가

### Changed
- **DevTools 성능 최적화**:
  - `GroqRemoteDataSource`: HTTP POST 요청에 30초 timeout 추가 (vision/text analysis 모두)
  - 기존 `TimeoutException` 핸들러 활용 (Network Failure로 매핑)
- **Image cacheWidth 최적화**:
  - `DiaryImageGallery`, `ImagePickerSection`, `CharacterBanner`: 표시크기 × 3 (DPR 대응)
  - `MediaQuery.size == 0` guard 추가 (테스트 환경 대응)
  - cacheWidth 적용으로 메모리 사용량 감소 (고해상도 이미지 다운샘플링)
- **위젯 리팩토링 및 성능 개선**:
  - `emotion_calendar/day_cell.dart`: AnimationController 제거 → StatefulWidget 단순화 (131줄 → 재구성)
    - `SingleTickerProviderStateMixin` 제거, `_isPressed` state 기반 탭 애니메이션으로 전환
    - const 생성자 + == 연산자 오버라이드로 불필요한 리빌드 방지
  - `mindcare_welcome_dialog.dart`: IntrinsicHeight accent stripe 패턴 제거 (307줄 리팩토링)
    - Row(stretch) + Container(4px) → Container(decoration: Border(left)) 패턴으로 전환
    - RenderFlex overflow 위험 제거, 동적 콘텐츠 대응 개선
  - `emotion_linked_prompt_card.dart`: IntrinsicHeight 제거 (107줄 리팩토링)
  - `message_input_dialog.dart`: IntrinsicHeight 제거 (347줄 리팩토링)
  - `ai_character_sheet.dart`: cacheWidth 적용
  - `notification_section.dart`: 303줄 → 간소화 (진단 위젯 통합)

### Fixed
- **테스트 환경 대응**:
  - `MediaQuery.size.width == 0` 테스트 환경에서 cacheWidth 계산 오류 방지
  - `rawSize > 0 ? rawSize : null` guard 적용

### Docs
- **DevTools 개선 패턴 문서화**: `.claude/RESTART-CHECKLIST.md`, `.claude/verification-updates.md` 추가
- **Performance Expert 스킬 강화**: `docs/skills/performance-expert.md` 업데이트 (121줄 추가)
  - HTTP timeout 자동 감사 기능 추가
  - Image cacheWidth 자동 감사 기능 추가
  - 성능 리포트 생성 기능 추가

---

## [1.4.40] - 2026-02-09

### Fixed
- **FCM 마음케어 중복 알림 근본 수정**: Android 백그라운드/killed 상태에서 OS 자동 표시 + 핸들러 표시로 인한 이중 알림 해결
  - 서버(`fcm.service.ts`): `notification` 필드 제거 → `data`에 title/body 이동 (data-only payload)
  - iOS 호환: `apns.payload.aps.alert`에 title/body 별도 추가
  - `sendToTopic()`도 동일하게 data-only 전환 + APNS 설정 추가
  - 미사용 `ANDROID_CHANNEL_ID` import 제거
- **빈 알림 방어 3-Layer Defense**:
  - Layer 1: `FCMService.buildPersonalizedMessage()` — 빈 title/body를 `'MindLog'`/`getRandomMindcareBody()`로 대체
  - Layer 2: `firebaseMessagingBackgroundHandler` fallback — catch 블록에서도 빈 메시지 방어
  - Layer 3: `NotificationService.showNotification()` — 최종 guard (`safeTitle`/`safeBody`)
- **Background Isolate FCM 초기화 누락 수정**: 백그라운드 핸들러 내 `NotificationService.initialize()` 호출 추가
  - 미초기화 시 `MissingPluginException` → Android OS가 빈 알림 표시하던 문제 해결
- **클라이언트 data-first 읽기**: `message.data['title'] ?? message.notification?.title` (구/신 서버 하위 호환)
- **고정 Notification ID**: FCM 알림에 `fcmMindcareId = 2001` 상수 ID 사용 → 핸들러 중복 실행 시 덮어쓰기
- **main.dart 재스케줄링 전략 변경**: "스마트 재스케줄링(이미 예약된 알림 스킵)" → "항상 재스케줄"
  - `PendingNotificationRequest`에 `scheduledDate` 필드 없음 → 설정과 실제 불일치 확인 불가
- **notification_section.dart**: 중복 `SettingsDivider` 1개 제거

### Added
- **NotificationDiagnosticService** (`notification_diagnostic_service.dart` 신규):
  - 알림 권한, 예약 상태, 정확한 알람 허용, 배터리 최적화, 시간대 정보 수집
  - `NotificationDiagnosticData` 데이터 클래스 + `hasAnyIssue` 판별
- **알림 진단 UI 위젯** (`_NotificationDiagnosticWidget`):
  - 설정 화면 리마인더 섹션 하단에 항상 표시
  - 예약 알림 개수, 정확한 알람 허용 여부, 배터리 최적화 상태, 시간대 표시
  - FutureBuilder 기반 비동기 로딩 + 새로고침 버튼
- **Analytics breadcrumb 강화**:
  - `AnalyticsService.logReminderScheduled()`에 `scheduleMode`, `timezoneName` 파라미터 추가
  - `NotificationSettingsService.applySettings()`에서 스케줄 모드/시간대 자동 기록
- **테스트 7개 추가**:
  - `fcm_service_test.dart`: 빈 문자열 title/body 방어 테스트 4개 (null, empty, title-only empty, body-only empty)
  - `notification_service_test.dart`: 빈 title/body showNotification 방어 테스트 3개
  - `notification_settings_service_test.dart`: timezone 초기화 `setUpAll` 추가

### Changed
- **서버-클라이언트 FCM 페이로드 구조**: `notification` + `data` 혼합 → `data`-only (Android) + `apns.alert` (iOS)
- **`NotificationService.showNotification()` 시그니처**: `id` optional 파라미터 추가 (기존: timestamp 기반 동적 ID)
- **claude-mem 메모리 수출 스크립트**: API 엔드포인트 `/api/observation` → `/api/memory/save` 변경, `PROJECT_NAME` 추가

### Docs
- claude-mem Phase 1~2 문서: 평가 보고서, 수출 스크립트 가이드, Phase 완료 보고서

---

## [1.4.39] - 2026-02-07

### Fixed
- **테스트 동기화**: Phase 2 프로덕션 코드 변경에 맞춰 테스트 3개 수정
  - `notification_service_test.dart`: payload type `test_mindcare` → `mindcare` 정정
  - `mindcare_welcome_dialog_test.dart`: 새 다이얼로그 UI 반영 (제목, 아이콘, CBT 텍스트, 뷰포트 800x1400 확장)
  - `settings_sections_test.dart`: Cheer Me/마음케어 섹션 라벨 텍스트 동기화

### Added
- **CI/CD 개선**:
  - `.github/workflows/test-health.yml`: 테스트 실패 자동 감지 워크플로우 추가
  - `scripts/test-health.sh`: 테스트 실패 패턴 분석 스크립트
  - `scripts/githooks/`: Git 훅 디렉토리 구조 추가
  - `scripts/setup-hooks.sh`: Git 훅 설정 자동화 스크립트
- **빌드 스크립트 강화**:
  - `scripts/run.sh`: `build-appbundle`, `quality-gate` 명령어 개선
  - 환경별 빌드 파라미터 자동 주입 (`GROQ_API_KEY`, `ENVIRONMENT`)

### Changed
- **CD 워크플로우 개선**: `cd.yml`에 API 키 주입 검증 및 환경 변수 처리 강화

---

## [1.4.38] - 2026-02-07

### Added

#### 알림 차별화 Phase 2 — 감정 인식 알림 시스템
- **주간 인사이트 알림**: 매주 일요일 20:00 한 주간의 감정 리뷰 알림 (`NotificationService.scheduleWeeklyInsight()`)
  - `isWeeklyInsightEnabled` 설정 토글 (`NotificationSettings`, `PreferencesLocalDatasource`)
  - 4종 제목 + 4종 본문 랜덤 조합 (`NotificationMessages.getRandomWeeklyInsightMessage()`)
  - 알림 ID: 2002, 채널: `mindlog_mindcare`
- **인지 패턴 CBT 알림**: 일기 분석 시 인지 왜곡 감지 → 다음 날 08:00 인지 재구조화 메시지 전송
  - 4패턴(흑백사고/과일반화/감정적추론/당위적사고) × 3메시지 = 12개 CBT 풀
  - `NotificationService.scheduleNextMorning()` — 패턴 이름 기반 동적 ID (3001+)
  - `NotificationMessages.getCognitivePatternMessage()` — null-safe 패턴 매칭
- **EmotionAware 메시지 로테이션 모드**: `MessageRotationMode.emotionAware` 추가
  - 감정 점수 거리 기반 가중치: ≤1.0→3x, ≤3.0→2x, else→1x
  - `recentEmotionScore` 파라미터를 `applySettings()`/`selectMessage()`에 전파
  - `_selectEmotionAwareMessage()` — 누적 가중치 랜덤 선택 알고리즘
  - `PreferencesLocalDatasource` 직렬화/역직렬화 지원 (알 수 없는 문자열 → `random` 폴백)
- **감정 트렌드 서비스** (신규 파일):
  - `EmotionTrendService.analyzeTrend()` — gap/steady/recovering/declining 4종 분석 (264줄)
  - `EmotionTrendNotificationService.notifyTrend()` — 트렌드 기반 알림 전송 (159줄)
- **Safety Followup 서비스** (신규 파일):
  - `SafetyFollowupService.scheduleFollowup()` — 위기 감지 24h 후 안부 확인 (241줄)
  - 알림 ID: 2004, `SafetyBlockedFailure` 읽기 전용 (기존 위기 감지 로직 무수정)
- **Emotion Linked Prompt Card** (신규 파일):
  - 감정 연동 프롬프트 카드 위젯 (132줄, `result_card/emotion_linked_prompt_card.dart`)
- **1회성 예약 알림 API**: `NotificationService.scheduleOneTimeNotification()` / `cancelNotification()`
- **분석 후 알림 트리거**: `DiaryAnalysisNotifier._triggerPostAnalysisNotifications()` — `unawaited`로 비블로킹
- **주간 인사이트 설정 UI**: `notification_section.dart` 토글 + `NotificationSettingsController.updateWeeklyInsightEnabled()`
- **메시지 로테이션 모드 시트**: emotionAware 옵션 추가

#### 테스트 (33개+ 추가)
- 인지 패턴 CBT 메시지 테스트 12개 (패턴별 유효성, 빈 패턴, Mock Random, 불변성, 글자 수 제한)
- EmotionAware 가중치 테스트 11개 (거리별 가중치, 경계값 1.0/3.0, null 처리, 1-10 범위, 단일 메시지)
- 메시지 로테이션 모드 직렬화 테스트 8개 (random/sequential/emotionAware 왕복, 알 수 없는 모드 폴백)
- 주간 인사이트 설정 테스트 2개 (enabled/disabled Analytics 기록)
- EmotionTrend 서비스 테스트 (신규 파일)
- EmotionTrendNotification 서비스 테스트 (신규 파일)
- SafetyFollowup 서비스 테스트 (신규 파일)

#### 인프라/문서
- `CONTRIBUTING.md` — 기여 가이드 추가
- `LICENSE` 추가
- `README.ko.md` — 한국어 README 추가
- `.github/workflows/readme-sync.yml` — README 동기화 워크플로우
- `.github/scripts/` — CI 스크립트 디렉토리
- Skill 문서: `notification-enum-gen.md`, `settings-card-gen.md`, `test-agent-consolidate.md`, `troubleshoot-save.md`
- Skill catalog: `/crisis-check`, `/emotion-analyze`, `/troubleshoot-save`, `/suppress-pattern`, `/periodic-timer` 추가

### Changed
- GitHub Pages 스크린샷 경로 마이그레이션: `docs/assets/images/` → `assets/screenshots/v3/`
- `docs/index.html` 이미지 src 경로 8개 업데이트
- `NotificationSettingsService.applySettings()` 시그니처에 `recentEmotionScore` 파라미터 추가
- `NotificationSettingsService.selectMessage()`에 `recentEmotionScore` named 파라미터 추가
- `MessageRotationMode` enum에 `emotionAware` 값 추가 (기존 `random`, `sequential` 유지)
- `NotificationSettings`에 `isWeeklyInsightEnabled` 필드 추가 (기본값 `true`)
- 기존 테스트: `hasLength` 단언 → `greaterThanOrEqualTo` 완화 (주간 인사이트 로그 추가 대응)
- `result_card.dart`에 `EmotionLinkedPromptCard` import 추가
- `docs/index.html` CSS 캐시 버스팅 파라미터 유지

### Removed
- `docs/assets/images/` 중복 이미지 15개 삭제 (screenshots/v3로 통합)

---

## [1.4.37] - 2026-02-06

### Added
- **Cheer Me 알림 제목 개인화**: 기존 하드코딩 "Cheer Me" → 8개 제목 템플릿 풀 + `{name}` 치환
  - `_cheerMeTitles`: `'{name}님의 응원 메시지'`, `'오늘의 응원 한마디'` 등 8종
  - `getCheerMeTitle(userName)`: 랜덤 선택 + 이름 개인화 적용
  - 62.5% `{name}` 포함 → 이름 등록 사용자에게 따뜻한 경험 제공
- **알림 본문 이름 개인화**: `NotificationSettingsService.applySettings()`에 `userName` 파라미터 추가
  - 메시지 본문에 `applyNamePersonalization()` 적용
  - `{name}님, 힘내세요!` → `지수님, 힘내세요!` 변환
- **이름 변경 → 알림 자동 재스케줄링**: `UserNameController.setUserName()` 호출 시 `rescheduleWithMessages()` 자동 트리거
  - try-catch로 감싸 재스케줄링 실패가 이름 저장을 방해하지 않음
- **FCM getUserName DI**: `FCMService.initialize(getUserName:)` 콜백 주입
  - Riverpod 컨테이너에서 이름을 읽는 콜백을 main.dart에서 전달
  - null이면 SharedPreferences fallback 사용 (백그라운드 isolate 호환)
- **앱 시작 시 메시지+이름 전달**: `_rescheduleNotificationsIfNeeded()`에서 `selfEncouragementProvider.future` + `userNameProvider.future` 읽기
  - 미전달 시 빈 리스트 → 리마인더 취소되는 버그 수정

### Changed
- **MessageCard → ConsumerStatefulWidget**: `ref.watch(userNameProvider)`로 실시간 이름 반영
  - 메시지 본문에 `applyNamePersonalization()` 적용하여 `{name}` 치환 표시
- **NotificationPreviewWidget**: `previewTitle` 파라미터 추가
  - 미리보기에 `getCheerMeTitle()` 결과 표시 (기존: 하드코딩 `'Cheer Me'`)
- **SelfEncouragementScreen**: 미리보기 메시지/제목 모두 이름 개인화 적용

### Added (Tests — 22+개)
- **NotificationMessages 테스트 7개**: `cheerMeTitles` 목록 검증, `getCheerMeTitle()` 이름 치환/제거, 결정론적 선택, `{name}` 비율 검증, 전체 풀 개인화 검증
- **FCMService 테스트 3개**: `getUserName` DI 콜백 호출 확인, SharedPreferences fallback, `resetForTesting` 초기화
- **NotificationSettingsService 테스트 8개**: `userName` 본문 개인화 5개 + `cheerMeTitle` 제목 개인화 3개
- **UserNameController 테스트 4개**: 이름 변경 시 reschedule 트리거, 메시지 없을 때 skip, reschedule 실패 시 이름 저장 유지, 이름 삭제 시 reschedule
- **신규 테스트 파일 2개**:
  - `test/integration/name_propagation_test.dart` (244줄): 이름 전파 통합 테스트
  - `test/presentation/widgets/self_encouragement/message_card_test.dart` (225줄): MessageCard 위젯 테스트

---

## [1.4.36] - 2026-02-06

### Fixed
- **[C-1] 마음케어알림 Critical 수정**: FCM 백그라운드 핸들러 개인화 실패 시 Crashlytics 로깅 + 이중 try-catch 폴백 처리
- **[P1-1~P1-4] 알림 시스템 방어 코드 강화**:
  - `reminderHour`/`reminderMinute` 값에 `.clamp(0, 23)` / `.clamp(0, 59)` 방어 (`PreferencesLocalDataSource`)
  - `selectMessage()` 인덱스 경계값 방어 (`NotificationMessages`)
  - FCM 백그라운드 핸들러 Crashlytics 에러 로깅 추가 (`FCMService`)
- **이름 개인화 정규식 확장**: `{name}님을`, `{name}님이` 등 한글 조사(을/이) 패턴 매칭 추가
  - 정규식: `\{name\}님[,의은]?` → `\{name\}님[,의은을이]?`

### Refactored
- **[P2-4] NotificationSettingsService 메서드 추출**:
  - `_checkPermissions()`: 권한 확인 로직 분리 (platform channel 실패 시 안전한 기본값)
  - `_manageFcmTopics()`: FCM 토픽 구독/해제 로직 분리
  - `applySettings()` 메서드 복잡도 감소 (모듈화)
- **NotificationSettings 엔티티**: `adjustIndexAfterDeletion()` 코멘트 개선 (playlist-style wrap-around 설명)

### Added (Tests — 80개 이상)
- **NotificationSettingsService 테스트 48개**: applySettings 16개 + selectMessage 16개 + 엔티티 인덱스 15개 + 기타
- **SelfEncouragementController 테스트 32개**: CRUD, 순서 변경, 순차 재생, 인덱스 보정, 에러 전파
- **NotificationMessages 테스트 확장 6개**: 한글 조사(을/이) + 에지 케이스(한 글자, 이모지, {name} 포함 이름)
- **SelfEncouragementController 에러 전파 테스트 2개**: addMessage/deleteMessage repository 에러 전파
- **DB Recovery Service 테스트**: `db_recovery_service_test.dart` 신규
- **Validators 테스트**: `validators_test.dart` 신규
- **SOS Card 위젯 테스트**: `sos_card_test.dart` 신규

### Added (Docs & Tooling)
- **README 재구성**: 빅테크 스타일 751줄 → 177줄 압축
- **Superpowers 패턴 문서**: 디버깅, 브레인스토밍, 2단계 리뷰, TDD 워크플로우
- **마음케어알림 점검 보고서**: 85/100점 평가 + 이슈 트래킹
- **Flutter 공식 문서 가이드**: Context7 연동 스킬 (`c7-flutter.md`)
- **신규 스킬**: `feature-pipeline-v2.md`, `openspec-review.md`, `responsive-overflow-fix.md`, `test-quality-review.md`
- **OpenSpec 템플릿**: `docs/templates/` 디렉토리 추가
- **테스트 품질 리뷰 에이전트**: `.claude/agents/test-quality-review/`

### Dependencies
- `url_launcher_platform_interface: ^2.3.0` dev dependency 추가 (위젯 테스트 URL 런처 모킹용)

---

## [1.4.35]
### Added
- **Cheer Me - 나만의 응원 메시지 기능:**
  - SelfEncouragementMessage 엔티티 (최대 10개, 각 100자)
  - 메시지 로테이션 모드: random(무작위) / sequential(순차)
  - 응원 메시지 관리 화면: CRUD 작업 및 미리보기
  - NotificationSettings 확장: `rotationMode`, `lastDisplayedIndex`

### Improved
- **공감 메시지(EmpathyMessage) UI:**
  - 인라인 확장 패턴: AnimatedCrossFade로 부드러운 확장
  - TextPainter 기반 오버플로우 감지
  - 햅틱 피드백 적용
- **분석 결과 카드:**
  - EmotionInsightCard: 더보기 힌트 + chevron 아이콘
  - ResultCard InkWell ripple 효과
- **설정 화면 구조:**
  - Cheer Me / 마음 케어 알림 카드 분리
  - Provider select() 최적화

---

## [1.4.34]
### Added
- **시간대별 알림 메시지 시스템:**
  - TimeSlot enum: morning/afternoon/evening/night 4단계
  - 시간대별 메시지 풀 (제목 5개 + 본문 6개)
  - 이름 개인화 API: `applyNamePersonalization()`
  - 감정 레벨 기반 메시지 분기

### Improved
- **CI/CD 파이프라인:**
  - pub cache, generated code 캐싱
  - Setup Job 분리로 병렬 실행 효율화
  - GitHub Reporter 적용
- **코드 품질:** 209개 파일 린트 및 포매팅 정리

---

## [1.4.33]
### Added
- **최초 사용자 온보딩:**
  - 3단계 PageView 기반 OnboardingScreen
  - smooth_page_indicator 적용
  - Analytics 이벤트 추적

### Improved
- **SOS 카드 소프트 랜딩:**
  - 빨간색 → 따뜻한 amber 톤으로 변경
  - 순차적 페이드인 애니메이션
  - 공감 메시지 우선 표시
- **분석 대기 메시지 로테이션:** 2초 간격 안심 메시지 전환
- **공감적 에러 메시지:** 부드러운 톤의 에러 안내

---

## [1.4.32]
### Fixed
- **일기 삭제 기능 안정화:**
  - deleteImmediately() 즉시 삭제 구현
  - confirmDelete() 에러 복구 시 정렬 유지
  - DeleteDiaryDialog 리팩토링 (9줄 → 2줄)

### Improved
- **Statistics Layer:**
  - 미사용 메서드 제거: `getKeywordFrequency()`
  - endDate 정규화로 당일 통계 반영
- **테스트:** DiaryListController 테스트 456줄 추가

---

## [1.4.31]
### Added
- **인앱 업데이트 시스템:**
  - Google Play In-App Update (Flexible/Immediate)
  - 1시간 주기 자동 체크
  - 업데이트 해제 상태 저장

### Improved
- **설정 화면 위젯 분해:** 600줄 → 5개 파일
  - AppInfoSection, NotificationSection, EmotionCareSection 등
- **대형 위젯 분해:** 3개 위젯 → 14개 파일
- **SOS 긴급 전화번호:** 109 자살예방 통합번호 적용
- **테스트:** 28개 신규, 전체 903개 통과

---

## [1.4.30]
### Added
- **홈 화면 헤더 UX:**
  - 시간대별 인사말 ('좋은 아침이에요' 등)
  - HomeHeaderTitle 위젯

### Improved
- **뒤로가기 UX:** PopScope 적용, 앱 종료 확인 다이얼로그
- **go_router:** go() → push() 마이그레이션
- **DB 복구:** Provider 무효화 강화

---

## [1.4.29]
### Improved
- **통계 화면 위젯 분해:** 501줄 삭감, 4개 독립 위젯
- **알림 스케줄링:** Android 14+ Graceful 실패 처리
- **go_router:** Navigator.pop → context.pop() 마이그레이션
- **테스트:** app_router_test.dart 신규

---

## [1.4.28]
### Fixed
- **CI/CD:** Concurrency 설정으로 중복 배포 방지
- **Fastlane:** GROQ_API_KEY 환경변수 전달
- **Firebase Functions:** timeSlot 파라미터 추가, 데드 코드 제거

---

## [1.4.27]
### Added
- **저녁 마음케어 알림:** 아침 9시 + 저녁 9시 2회 알림
- **스크린샷 v3:** 9개 스크린샷 시맨틱 네이밍

### Improved
- **KST 시간대 버그 수정:** 명시적 KST 변환
- **CI/CD:** Fastlane 통합 배포

---

## [1.4.26]
### Improved
- **아키텍처:**
  - DI 계층 분리: `infra_providers.dart` → `core/di/`
  - main.dart 리팩토링: MaterialApp.router 전환
  - 15초 안전 타임아웃 적용
- **FCMService:** force unwrap 제거, APNS 재시도 3회
- **하드코딩 색상 중앙화:** AppColors에 16개 신규 상수

---

## [1.4.25]
### Added
- **DiaryListScreen 분해:** TappableCard, WriteFab, ExpandableText
- **DiaryDisplayExtension:** Entity 표시 로직 Extension 분리
- **Soft Delete & Undo 패턴:** 5초 Timer 후 실제 삭제

### Improved
- **go_router:** 레거시 Navigator.push 전면 교체
- **테마 색상:** 하드코딩 제거
- **한국어 텍스트 필터:** 4단계 NLP 파이프라인

---

## [1.4.24]
### Added
- **Isolate 기반 이미지 처리:** UI 스레드 블로킹 방지
- **RepaintBoundary:** 차트, 히트맵 리페인트 방지

### Improved
- **위젯 모듈화:**
  - SettingsScreen: 1,224줄 → 200줄 + 9개 서브 컴포넌트
  - ResultCard: 791줄 → 100줄 + 7개 서브 컴포넌트
  - EmotionCalendar: 414줄 → 100줄 + 3개 서브 컴포넌트
- **Provider 중앙화:** ui_state_providers.dart

---

## [1.4.23]
### Changed
- **Google Play 정책 준수:** READ_MEDIA_IMAGES 권한 제거
- **Android Photo Picker:** API 33+ 시스템 Photo Picker 사용
- **image_picker:** ^1.0.7 → ^1.2.1

---

## [1.4.22]
### Added
- **이미지 첨부 기능:**
  - 최대 5개 이미지 첨부
  - Groq Vision API 통합
  - 4MB 초과 시 자동 압축
- **새 위젯:** ImageService, ImagePickerSection, DiaryImageGallery

---

## [1.4.21]
### Added
- **감정 달력(EmotionCalendar):**
  - 월간 캘린더 UI (PageView 기반)
  - 식물 성장 이모지 시각화
  - 마이크로 인터랙션

### Improved
- **시간대별 푸시 알림:** 아침/저녁 메시지 분리
- **테마 색상:** gardenWarm1~5, gardenGlow, todayGlow

---

## [1.4.20]
### Improved
- **테스트 커버리지 92.5%:** 665개 테스트
- **core/theme 완전 테스트:** 0% → 95.7%

---

## [1.4.19]
### Improved
- **테스트 커버리지 확대:** 608개 → 665개

---

## [1.4.18]
### Added
- **알림 메시지 다양화:** 8x8 랜덤 조합
- **기본 알림 시간:** 21:00 → 19:00 (연구 기반)
- **DB 복구 시스템:** forceReconnect(), DbRecoveryService

---

## [1.4.17]
### Added
- **감정 정원(Emotion Garden):** 이모지 기반 시각화

---

## [1.4.16]
### Fixed
- **P0 Critical:** Circuit Breaker 레이스 컨디션, SQLite 파싱 안전성
- **P1 High:** Rate Limit 429 핸들링

### Improved
- **P3 Optimization:** 시스템 프롬프트 캐싱, SQLite 복합 인덱스

---

## [1.4.15]
### Added
- **감정 이모지 동적 애니메이션:** 감정별 차별화된 효과
- **UI 마이크로 인터랙션:** stagger 애니메이션, 카드 탭 피드백

### Improved
- **접근성:** Reduced Motion 지원 (WCAG 2.1 AA)

---

## [1.4.14]
### Added
- **유저 이름 기반 개인화:** AI가 이름을 불러줌
- **UserNameController:** Riverpod AsyncNotifier 기반

---

## [1.4.13]
### Improved
- **GitHub Pages:** 앱 테마와 색상 통일
- **스킬 문서 77% 압축**

---

## [1.4.12]
### Added
- **마음 케어 알림:**
  - 설정 토글, 환영 다이얼로그
  - Cloud Functions: 매일 오전 9시 자동 발송
  - FCM 토픽 발송 서비스

---

## [1.4.11]
### Added
- **트러블슈팅 문서 시스템:** GitHub Pages 게시판
- **알림 안정성:** Proguard keep 규칙

---

## [1.4.10]
### Changed
- **광고 ID 권한 제거**
- **Analytics:** 광고 ID 수집 비활성화

---

## [1.4.9]
### Added
- **알림 리마인더:** 시간 설정, 테스트 알림, 재부팅 복구
- **Firebase:** Analytics, Crashlytics, FCM

---

## [1.4.8]
### Added
- **AI 분석 고도화:**
  - 1차/2차 감정 분류
  - 에너지 레벨 측정
  - 단계별 행동 지침

### Improved
- **분석 결과 카드:** 감정 온도계, 미션 체크박스

---

## [1.4.7]
### Added
- **일기 개별/스와이프 삭제**
- **삭제 확인 다이얼로그**

---

## [1.4.6]
### Fixed
- **분석 안정성:** 실패/차단 상태 처리
- **로딩 애니메이션:** dispose 이후 오류 방지

### Added
- **서킷 브레이커:** 네트워크 보호 로직

---

## [1.4.5]
### Added
- **원격 변경사항 연동:** GitHub Pages JSON
- **이전 버전 변경사항:** 접이식 표시

---

## [1.4.4]
### Added
- **AI 캐릭터 이름:**
  - 온이 (따뜻한 상담사)
  - 콕이 (현실적 코치)
  - 웃음이 (유쾌한 친구)

---

## [1.4.3]
### Added
- **AI 캐릭터:** 3종 선택 가능
- **캐릭터별 응답 스타일**
- **일기별 캐릭터 고정 기록**

---

## [1.4.2]
### Improved
- **성능 최적화:**
  - KeyedSubtree + ValueKey로 60fps 유지
  - 히트맵 O(n²) → O(n)
  - DB 복합 인덱스
  - 통계 4-pass → 1-pass
  - autoDispose 메모리 관리

---

## [1.4.1]
### Added
- **앱 버전/변경사항 화면**
- **업데이트 확인 기능**
- **원격 업데이트 JSON 연동**

### Improved
- **로딩 온보딩:** 테마 컬러 기반 인디케이터
- **앱 크롬:** 그라데이션 AppBar
- **통계 화면:** '마음 달력' 섹션
- **스플래시:** 파스텔 그라데이션

---

## [1.4.0]
### Added
- **AI 감정 분석 고도화:**
  - 시간대별 맞춤 추천
  - 12가지 Few-shot 예시
  - 다국어 필터링
- **인앱 웹뷰**

### Improved
- **감정 분석 리포트:** 감정 온도계, 미션 체크박스
- **메인 화면:** Pull-to-refresh
- **애니메이션:** flutter_animate 적용

---

## [1.3.1]
### Changed
- **앱 아이콘 리뉴얼**
- **반응형 UI:** ResponsiveUtils, 가로모드/태블릿 개선
- **AI 프롬프트:** 8종 카테고리 세분화

---

## [1.3.0]
### Fixed
- **RenderFlex 오버플로우**
- **터치 타겟 44dp 보장**

### Added
- **활동 히트맵:** 월~일 전체 7일 표시
- **UI 가이드라인 문서**

---

## [1.2.0]
### Added
- **통계 화면 전면 개편:**
  - GitHub 스타일 활동 히트맵
  - 감정 추이 라인 차트
  - 키워드 태그 애니메이션
- **한글 필터링:** KoreanTextFilter

---

## [1.1.0]
### Added
- **통계 기능:** 감정 대시보드, 히트맵, 키워드 클라우드
- **새 화면:** 메인, 설정, 통계
- **테스트:** 핵심 로직 단위 테스트

---

## [1.0.1]
### Changed
- **AI 모델:** Groq (llama-3.3-70b-versatile)
- **보안:** API Key dart-define 주입
