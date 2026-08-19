# 영어 찍찍이

### Retro Cassette English Player

## 1. 제품 개요

**영어 찍찍이**는 과거 카세트 어학기의 사용 경험을 스마트폰과 태블릿에서 재현하는 로컬 MP3 어학 플레이어다.

일반적인 음악 플레이어처럼 파일 목록부터 보여주는 것이 아니라,

**카세트 문 열기 → MP3 선택 → 테이프 삽입 → 문 닫힘 → 재생**

이라는 실제 카세트 사용 경험을 앱의 핵심 인터랙션으로 사용한다.

핵심 목적은 기능을 많이 넣는 것이 아니라 과거 찍찍이의 가장 중요한 학습 패턴인

**듣기 → 조금 되감기 → 다시 듣기 → 반복**

를 빠르고 직관적으로 만드는 것이다.

---

# 2. 핵심 콘셉트

앱을 실행하면 실제 1980~1990년대 카세트 플레이어처럼 보이는 화면이 나타난다.

```text
┌─────────────────────────────┐
│       영어 찍찍이            │
│                             │
│  ┌───────────────────────┐  │
│  │ I would like to...    │  │
│  │                       │  │
│  │   ◉──── tape ────◉    │  │
│  │        01:42          │  │
│  └───────────────────────┘  │
│                             │
│    ◀◀       ▶       ▶▶      │
│   -3초      재생      +3초   │
│                             │
│  ┌───────────────────────┐  │
│  │   ◀ 누르고 있기        │  │
│  │      되감기            │  │
│  └───────────────────────┘  │
│                             │
│    손을 떼면 바로 재생      │
└─────────────────────────────┘
```

UI는 현대적인 Flat UI가 아니라 **Skeuomorphic Retro UI**를 사용한다.

플라스틱 질감, 카세트 릴, 버튼 눌림, POWER 램프, TAPE 램프, 카세트 도어 등을 적극적으로 표현한다.

---

# 3. MVP 지원 플랫폼

### 스마트폰

* Android
* iPhone
* 세로모드 우선
* 가로모드 대응

### 태블릿

* Android Tablet
* iPad
* 세로/가로모드 대응

한 Flutter 프로젝트에서 공통 구현한다.

Flutter 공식 가이드도 화면 크기와 사용 가능한 공간에 따라 adaptive/responsive 레이아웃을 구성하는 방식을 제공하고 있으며 `LayoutBuilder` 등을 활용할 수 있다.

---

# 4. MVP 핵심 기능

## F01. 카세트 문 열기

카세트 영역 또는 하단 손잡이를 누르면 실제 카세트 플레이어처럼 문이 앞으로 열린다.

형태는 반드시 다음 구조로 구현한다.

```text
닫힌 상태

┌──────────────┐
│   CASSETTE   │
│   ◉      ◉   │
└──────────────┘
```

↓

```text
앞으로 열림

┌──────────────┐
│              │
│   ◉      ◉   │
│              │
│              │
└──────┐ ┌─────┘
        \ \
         \ \
          \________
          열린 문
```

사용자가 제공한 옛 카세트 플레이어처럼 **아래쪽을 힌지로 하고 상단이 앞으로 내려오는 방식**을 사용한다.

문 열림 각도:

**약 55~65°**

애니메이션:

**약 300~450ms**

---

# 5. 가장 중요한 UX — 카세트 열기 = MP3 불러오기

사용자가 카세트 문을 누른다.

```text
카세트 터치
    ↓
EJECT 효과
    ↓
카세트 문 앞으로 열림
    ↓
자동으로 OS 파일 선택창 표시
    ↓
MP3 선택
    ↓
가상 카세트 삽입
    ↓
카세트 문 닫힘
    ↓
READY
```

별도의

**파일 불러오기**

버튼을 메인 화면에 만들지 않는다.

카세트를 여는 행동 자체가 파일 불러오기다.

---

# 6. MP3 선택

MVP에서는 파일 형식을 단순화한다.

### 지원

`.mp3`

### MVP 제외

* WAV
* FLAC
* M4A
* YouTube
* URL Streaming
* Spotify
* 녹음
* 클라우드 동기화

Flutter의 `file_picker`는 OS 기본 파일 선택기를 호출하고 확장자 필터링을 지원한다. 현재 확인된 stable 버전은 `11.0.3`이다.

구현 개념:

```dart
FilePicker.platform.pickFiles(
  type: FileType.custom,
  allowedExtensions: ['mp3'],
);
```

※ 위 코드는 구현 구조를 설명하기 위한 MVP 예시다.

---

# 7. 파일 선택 애니메이션

MP3 파일을 선택하면 바로 재생 화면으로 넘어가지 않는다.

카세트 경험을 유지한다.

### STEP 1

파일 선택 완료

```text
lesson_01.mp3
```

### STEP 2

빈 카세트가 위에서 아래로 살짝 삽입된다.

```text
       ↓

 ┌─────────────┐
 │ lesson 01   │
 │ ◉         ◉ │
 └─────────────┘
```

### STEP 3

카세트가 플레이어 안에 들어간다.

### STEP 4

문이 자동으로 닫힌다.

### STEP 5

TAPE 램프 ON

### STEP 6

READY 상태

---

# 8. 파일 선택을 취소했을 때

사용자가 파일 선택창에서 취소한다.

카세트 문은 **열린 상태를 유지한다.**

카세트 공간에 작게 표시한다.

```text
테이프 없음

MP3를 선택하세요
```

카세트 내부를 다시 터치하면 파일 선택창이 다시 열린다.

카세트 문을 위로 밀거나 EJECT 영역을 누르면 문을 닫을 수 있다.

---

# 9. 메인 재생 화면

파일을 불러오면 다음 상태가 된다.

```text
영어 찍찍이

┌─────────────────────────┐

   I would like to...

      ◉═══════◉
      TAPE 01

     ━━━━━●━━━━
        01:42

└─────────────────────────┘


    ◀◀       ▶       ▶▶

   -3초      재생      +3초


┌─────────────────────────┐
│                         │
│      ◀ 누르고 있기       │
│                         │
│        되감기            │
│                         │
└─────────────────────────┘

     손을 떼면 바로 재생
```

---

# 10. 재생 버튼

중앙 물리 버튼 스타일.

### 정지 상태

```text
▶
재생
```

터치하면

```text
Ⅱ
일시정지
```

으로 변경한다.

버튼을 누르면 실제 카세트 버튼처럼 약간 아래로 들어가는 애니메이션을 적용한다.

---

# 11. -3초 버튼

```text
◀◀
-3초
```

한 번 터치:

**현재 위치 -3초**

예:

```text
01:42
 ↓
01:39
```

현재 위치가 3초보다 작으면 `00:00`으로 이동한다.

---

# 12. +3초 버튼

```text
▶▶
+3초
```

한 번 터치:

**현재 위치 +3초**

트랙 종료 시간을 넘어가면 트랙 끝 위치까지만 이동한다.

---

# 13. 찍찍이 핵심 기능

MVP에서 가장 중요한 기능이다.

```text
┌───────────────────────────┐
│                           │
│      ◀ 누르고 있기         │
│                           │
│         되감기             │
│                           │
└───────────────────────────┘
```

사용자가 영역을 누르고 있는 동안:

```text
01:42
01:41
01:40
01:39
01:38
...
```

계속 뒤로 이동한다.

화면의 카세트 릴도 역방향으로 회전한다.

사용자가 손을 떼면:

```text
되감기 STOP
     ↓
해당 위치에서
     ↓
즉시 재생
```

즉,

**누르고 있는 동안 되감기 / 떼는 순간 재생**

이 앱의 대표 기능이다.

---

# 14. 찍찍이 버튼 세부 동작

### Touch Down

```text
Playback Pause
        ↓
Rewind Start
        ↓
왼쪽 릴 역회전
        ↓
시간 감소
```

### Touch Up

```text
Rewind Stop
      ↓
Player Seek
      ↓
Playback Start
```

햅틱 피드백도 함께 사용한다.

---

# 15. 카세트 릴 애니메이션

재생 중:

```text
◉ →       → ◉
```

두 릴이 천천히 회전한다.

되감기 중:

```text
◉ ←←←←← ◉
```

빠른 역방향 회전.

일시정지:

```text
◉         ◉
```

정지.

실제 MP3 재생 위치와 릴 상태를 연결한다.

---

# 16. 재생 진행 표현

일반적인 Slider를 그대로 노출하기보다는 카세트 느낌을 유지한다.

카세트 아래쪽에 작은 아날로그 카운터를 배치한다.

```text
   100       50        0
────│────────│────────│────

            01:42
```

시간 텍스트는 실제 재생 시간을 표시한다.

사용자가 시간 영역을 좌우 Drag하면 Seek할 수도 있게 한다.

---

# 17. 파일명 표시

MP3의 실제 파일명을 카세트 라벨로 사용한다.

예:

```text
english_lesson_01.mp3
```

↓

카세트에서는

```text
┌──────────────────────┐
│ ENGLISH LESSON 01    │
│                      │
│     ◉        ◉       │
└──────────────────────┘
```

처럼 보여준다.

긴 파일명은 말줄임 처리한다.

---

# 18. 앱 시작 상태

처음 설치한 경우:

```text
POWER ●

TAPE ○


┌─────────────────────────┐
│                         │
│       NO TAPE           │
│                         │
│       ◉       ◉         │
│                         │
└─────────────────────────┘

카세트를 열어
MP3를 넣어주세요.
```

카세트 부분을 터치하면 EJECT된다.

---

# 19. 마지막 파일 기억

앱 종료 전 사용했던 파일 정보를 로컬에 저장한다.

다음 실행 시:

```text
지난 테이프를 다시 넣을까요?
```

같은 별도 팝업을 띄우지 않고 자동으로 테이프 모습을 복원한다.

가능하면 마지막 재생 위치도 복원한다.

예:

```text
english_03.mp3

13:52 / 42:31
```

---

# 20. 최근 테이프

MVP에서는 최대 **10개**만 기억한다.

카세트 상단을 길게 누르면

```text
최근 테이프
```

Bottom Sheet를 표시한다.

```text
━━━━━━━━━━━━━━━━━━━━

최근 테이프

English Lesson 01
12:31 / 32:10

TOEIC Listening 04
03:12 / 18:41

Travel English
21:22 / 51:07

━━━━━━━━━━━━━━━━━━━━
```

선택하면 해당 테이프가 삽입되는 애니메이션 후 재생 준비 상태가 된다.

---

# 21. 스마트폰 UI

### 360~599 logical px 폭

화면 전체가 하나의 카세트 플레이어처럼 보이게 한다.

```text
┌──────────────────┐
│ 영어 찍찍이       │
│                  │
│ Cassette         │
│                  │
│ ◀◀   ▶   ▶▶      │
│                  │
│ REWIND           │
└──────────────────┘
```

모든 주요 조작을 한 화면에 넣는다.

스크롤은 최대한 사용하지 않는다.

---

# 22. 태블릿 세로 UI

태블릿에서는 플레이어 자체를 무한정 확대하지 않는다.

중앙 최대 폭을 제한한다.

예:

```text
┌───────────────────────────────┐
│                               │
│       ┌───────────────┐       │
│       │               │       │
│       │ 영어 찍찍이    │       │
│       │               │       │
│       │ Cassette      │       │
│       │               │       │
│       │ Controls      │       │
│       │               │       │
│       └───────────────┘       │
│                               │
└───────────────────────────────┘
```

배경은 오래된 책상이나 어학실 기기 느낌의 아주 약한 텍스처를 사용할 수 있다.

---

# 23. 태블릿 가로 UI

넓은 화면에서는 2단 레이아웃을 사용할 수 있다.

```text
┌────────────────────────────────────────┐
│                                        │
│ ┌─────────────────────┐ ┌────────────┐ │
│ │                     │ │ 최근 테이프 │ │
│ │    영어 찍찍이       │ │            │ │
│ │                     │ │ Lesson 01  │ │
│ │    CASSETTE         │ │ Lesson 02  │ │
│ │                     │ │ Lesson 03  │ │
│ │ ◀◀    ▶    ▶▶       │ │            │ │
│ │                     │ │ 설정       │ │
│ │ REWIND              │ │            │ │
│ └─────────────────────┘ └────────────┘ │
│                                        │
└────────────────────────────────────────┘
```

왼쪽:

**실제 찍찍이**

오른쪽:

**테이프 케이스**

라는 콘셉트로 디자인한다.

---

# 24. Responsive 기준

프로젝트 자체의 UI breakpoint는 다음처럼 정의한다.

```text
Compact
< 600

Medium
600 ~ 899

Large
>= 900
```

Flutter `LayoutBuilder`에서 현재 화면 constraint를 확인하여 레이아웃을 선택한다.

Flutter 공식 문서 역시 고정된 기기명보다는 사용 가능한 화면 공간을 기준으로 UI를 조정하는 adaptive/responsive 설계를 설명한다.

---

# 25. Flutter 기술 구성

## Framework

Flutter

Android / iOS / Tablet / iPad를 하나의 UI 코드베이스로 관리한다.

---

## Audio Player

### just_audio

현재 확인된 stable 버전:

```yaml
just_audio: ^0.10.6
```

`just_audio`는 로컬 파일을 포함한 오디오 소스 재생과 seek, loop 등의 플레이어 기능을 제공한다.

---

## File Picker

```yaml
file_picker: ^11.0.3
```

MP3 파일 선택에 사용한다.

OS 기본 파일 탐색기와 확장자 필터를 지원한다.

---

## Audio Session

```yaml
audio_session: ^0.2.4
```

전화나 다른 오디오 앱과의 audio focus 및 interruption 처리를 담당하도록 구성한다. 현재 해당 패키지는 iOS audio session과 Android audio attributes/focus 관련 기능을 제공한다.

---

## State Management

```yaml
flutter_riverpod: ^3.4.2
```

Player 상태와 Cassette 상태를 분리해서 관리한다.

현재 pub.dev에서 확인되는 `flutter_riverpod` 버전은 3.4.2다.

---

## Local Setting

```yaml
shared_preferences: ^2.5.5
```

다음 정도의 단순 설정만 저장한다.

```text
rewindSeconds
forwardSeconds
lastTrack
lastPosition
mechanicalSound
haptic
```

현재 공식 Flutter publisher 패키지 버전은 2.5.5이며 단순 key-value 저장 용도로 제공된다. 공식 문서는 critical data 저장소로 사용하지 말 것을 명시하고 있으므로 MP3 자체 저장소로는 사용하지 않는다.

---

## Local MP3 Storage

```yaml
path_provider: ^2.1.6
```

사용자가 MP3를 가져온 후 필요하면 앱 내부 Documents 영역에 복사하여 관리한다.

`path_provider`는 Flutter 앱이 플랫폼별 application documents/cache 등의 경로를 얻는 기능을 제공하며 현재 확인된 버전은 2.1.6이다.

---

# 26. 권장 프로젝트 구조

```text
lib/

├─ main.dart
│
├─ app/
│   ├─ app.dart
│   ├─ theme.dart
│   └─ responsive.dart
│
├─ features/
│
│   ├─ cassette/
│   │   ├─ cassette_screen.dart
│   │   ├─ cassette_controller.dart
│   │   ├─ cassette_state.dart
│   │   │
│   │   └─ widgets/
│   │       ├─ cassette_deck.dart
│   │       ├─ cassette_door.dart
│   │       ├─ cassette_tape.dart
│   │       ├─ cassette_reel.dart
│   │       └─ indicator_light.dart
│   │
│   ├─ player/
│   │   ├─ player_controller.dart
│   │   ├─ player_state.dart
│   │   ├─ audio_repository.dart
│   │   │
│   │   └─ widgets/
│   │       ├─ play_button.dart
│   │       ├─ rewind_button.dart
│   │       ├─ forward_button.dart
│   │       └─ time_counter.dart
│   │
│   ├─ file_import/
│   │   ├─ mp3_picker.dart
│   │   └─ imported_file.dart
│   │
│   └─ library/
│       ├─ recent_tapes.dart
│       └─ recent_tape_model.dart
│
├─ services/
│   ├─ audio_service.dart
│   ├─ storage_service.dart
│   └─ preference_service.dart
│
└─ shared/
    ├─ animations/
    └─ widgets/
```

---

# 27. Cassette 상태 머신

핵심 로직은 상태 머신으로 만드는 것을 권장한다.

```text
EMPTY
 │
 │ cassette tap
 ▼
OPENING
 │
 ▼
OPEN
 │
 │ file picker
 ▼
SELECTING_FILE
 │
 │ MP3 selected
 ▼
INSERTING
 │
 ▼
CLOSING
 │
 ▼
READY
 │
 ├─────────────┐
 ▼             ▼
PLAYING       PAUSED
 │
 ▼
REWINDING
 │
 │ finger up
 ▼
PLAYING
```

취소하면:

```text
SELECTING_FILE
       ↓
     OPEN
```

으로 돌아간다.

---

# 28. Player 상태

```dart
enum PlayerStatus {
  empty,
  loading,
  ready,
  playing,
  paused,
  rewinding,
  completed,
  error,
}
```

Cassette Door 상태:

```dart
enum CassetteDoorStatus {
  closed,
  opening,
  open,
  closing,
}
```

두 상태를 분리한다.

---

# 29. MP3 Import 로직

개념적으로 다음 순서다.

```text
openCassette()

await doorAnimation()

openFilePicker()

if file == null
    door = OPEN
else
    validate MP3
    import file
    load audio
    insertCassetteAnimation()
    closeDoorAnimation()
    player = READY
```

중요한 점:

**파일 Picker를 먼저 띄우고 문을 여는 것이 아니라**

```text
문 열림
   ↓
Picker
```

순서를 지킨다.

그래야 카세트 메타포가 깨지지 않는다.

---

# 30. 카세트 문 Animation

별도의 3D 엔진은 필요하지 않은 방향으로 설계한다.

Flutter 기본 애니메이션을 활용하여:

```text
Transform
+
Matrix4 perspective
+
rotationX
+
AnimationController
```

형태로 만든다.

레이어:

```text
Cassette Frame
      │
      ├─ Inner Mechanism
      ├─ Cassette
      │
      └─ Door
```

Door만 독립적으로 회전시킨다.

---

# 31. 실제 카세트 문 구조

닫힘:

```text
│ cassette │
│   door   │
```

열림:

```text
│ cassette │
│          │
└──────────┐
           \
            \
             \
```

즉 **상부 힌지 방식이 아니다.**

사용자가 제공한 레퍼런스처럼 **하단 힌지 + 앞으로 숙여지는 구조**를 고정 디자인 규칙으로 한다.

---

# 32. Retro UI Animation

### 버튼 누름

```text
scale 1.00
   ↓
scale 0.96
```

* 내부 그림자

### EJECT

```text
CLICK
 ↓
Door 60°
```

### PLAY

PLAY 버튼이 눌린 상태를 유지.

### REWIND

REWIND 버튼을 누르는 동안 물리 버튼이 내려가 있고 릴이 빠르게 역회전.

---

# 33. 사운드 효과

MVP에서 선택 사항으로 둔다.

### Mechanical Sound

```text
EJECT
CLICK

PLAY
CLICK

STOP
CLICK
```

설정에서

```text
기계음

ON / OFF
```

가능하게 한다.

기본값은 **ON**으로 제안한다.

---

# 34. MVP 설정

설정은 별도 큰 화면이 아니라 Bottom Sheet로 구성한다.

```text
찍찍이 설정

되감기
3초

앞으로
3초

기계음
ON

진동
ON

마지막 위치 기억
ON
```

되감기 기본값:

**3초**

선택:

```text
2초
3초
5초
10초
```

---

# 35. 오류 처리

### MP3가 아닌 파일

```text
이 테이프는 재생할 수 없습니다.

MP3 파일을 선택해주세요.
```

카세트 문은 열린 상태 유지.

---

### 파일 읽기 실패

```text
MP3 파일을 읽을 수 없습니다.

다른 파일을 선택해주세요.
```

---

### 손상된 MP3

```text
재생할 수 없는 MP3입니다.
```

---

# 36. 오프라인 중심

MVP에는 서버가 필요하지 않다.

```text
Flutter App
     │
     ├─ File Picker
     │
     ├─ Local MP3
     │
     ├─ Audio Player
     │
     └─ Local Settings
```

회원가입도 없다.

백엔드도 없다.

네트워크 기반 기능도 넣지 않는다.

따라서 최초 MVP는 **완전한 로컬 어학 플레이어**로 범위를 제한한다.

---

# 37. MVP에서 제외할 기능

초기 버전에서는 다음 기능을 넣지 않는다.

* 로그인
* 회원가입
* 서버
* 광고
* 결제
* AI
* STT
* 자막 생성
* 번역
* 단어장
* 녹음
* 쉐도잉 평가
* YouTube
* Streaming
* 온라인 강의
* 커뮤니티

먼저

**카세트 UX + 찍찍이 UX**

가 실제로 재미있고 편리한지 검증한다.

---

# 38. MVP 완료 기준

다음 시나리오가 모두 동작하면 1차 MVP 완료로 정의한다.

### Scenario 01

```text
앱 실행
→ 카세트 없음
→ 카세트 터치
→ 문 앞으로 열림
→ MP3 Picker 자동 실행
→ MP3 선택
→ 테이프 삽입 Animation
→ 문 닫힘
→ READY
```

### Scenario 02

```text
PLAY
→ 오디오 재생
→ 카세트 릴 회전
→ 시간 증가
```

### Scenario 03

```text
-3초
→ 정확히 이전 위치로 Seek
```

### Scenario 04

```text
+3초
→ 다음 위치로 Seek
```

### Scenario 05

```text
되감기 영역 Touch Down
→ 계속 뒤로 이동

Touch Up
→ 해당 위치에서 즉시 재생
```

### Scenario 06

```text
EJECT
→ 재생 정지
→ 문 앞으로 열림
→ 파일 Picker
```

### Scenario 07

```text
앱 종료
→ 재실행
→ 마지막 테이프
→ 마지막 재생 위치 복원
```

### Scenario 08

```text
Phone
Tablet Portrait
Tablet Landscape
```

세 환경에서 UI가 깨지지 않아야 한다.

---

# 39. 개발 우선순위

## P0 — 반드시 구현

1. Retro Cassette UI
2. 하단 힌지 카세트 문
3. EJECT Animation
4. MP3 Picker
5. MP3 Playback
6. Play/Pause
7. -3초
8. +3초
9. 누르고 되감기
10. 손 떼면 재생
11. Cassette Reel Animation
12. Phone Responsive
13. Tablet Responsive

## P1

1. 최근 테이프
2. 마지막 위치 저장
3. Mechanical Sound
4. Haptic
5. MP3 제목 표시

## P2

MVP 검증 이후 고려.

1. A-B 반복
2. 재생속도 0.5~2.0x
3. 문장 자동 구간
4. STT
5. 자막
6. 쉐도잉
7. 발음평가
8. AI 영어 튜터

---

# 40. 예상 개발 단계

[Inference] Flutter 경험이 있는 1인 개발자를 기준으로 한 대략적인 작업 분할이다.

### Phase 1

**Retro UI**

* Cassette frame
* Buttons
* Reel
* Indicator
* Responsive

### Phase 2

**Cassette Interaction**

* Door open
* Door close
* EJECT
* File Picker
* Insert Animation

### Phase 3

**Audio**

* Load MP3
* Play
* Pause
* Seek
* Duration
* Position

### Phase 4

**찍찍이**

* -3
* +3
* Hold Rewind
* Release Play

### Phase 5

**Persistence**

* recent files
* last position
* settings

### Phase 6

**Tablet**

* portrait
* landscape
* two-column tape-case layout

### Phase 7

**QA**

* Android phone
* Android tablet
* iPhone
* iPad

---

# 41. 가장 중요한 제품 원칙

이 앱은 일반 음악 플레이어처럼 만들면 안 된다.

핵심은

```text
MP3 Player
```

가 아니라

```text
Digital Cassette Player
```

다.

사용자는 파일을

**Open**

하는 것이 아니라

**Tape를 넣는다.**

파일을 바꾸는 것이 아니라

**Tape를 꺼낸다.**

되감기 기능을 선택하는 것이 아니라

**버튼을 누르고 있는다.**

손을 떼면

**테이프가 다시 돌아간다.**

이 메타포를 끝까지 유지하는 것이 영어 찍찍이 앱의 핵심 UX다.

---

# 42. MVP 한 줄 정의

> **“카세트를 열어 MP3를 넣고, 듣다가 안 들리면 버튼을 누르고 되감고, 손을 떼는 순간 다시 들려주는 디지털 영어 찍찍이.”**

이 정도 범위라면 Flutter로 먼저 **백엔드 없는 로컬 MVP**를 만드는 것이 가장 적합하다.
