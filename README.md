# AI 일기 정원

Flutter + Firebase로 만든 일기 앱. **Google 로그인**·**게스트 로그인** 후 일기를 쓰면 **Gemini AI**가 감정을 분석해 정원(꽃)으로 바꿔 주고, **Firestore**에 저장됩니다. 429 등 API 한도 시 **로컬 키워드 분석**으로 대체됩니다.

## 요구 사항

- Flutter SDK (최신 안정 버전)
- Firebase 프로젝트 (Authentication, Firestore)
- Android: `google-services.json` (패키지명 `com.dairy.demo`)

## 빠른 시작

```bash
git clone <저장소-URL>
cd Diary-Demo
flutter pub get
flutter run
```

실기기(갤럭시 등)에서 실행: USB 디버깅 켜고 연결 후 `flutter run`.

---

## Firebase 설정 (필수)

### 1. Android 앱 등록

- [Firebase Console](https://console.firebase.google.com/) → 프로젝트 설정 → **Android 앱** 추가
- 패키지 이름: **`com.dairy.demo`**
- `google-services.json` 다운로드 후 **`android/app/google-services.json`** 에 넣기

### 2. 로그인 방법 사용 설정

- **Authentication** → **Sign-in method** → **Google**·**익명** 사용 설정

### 3. Google 로그인 (Android)

- 프로젝트 설정 → **내 앱** → **웹 앱** 추가 후 **OAuth 2.0 클라이언트 ID (웹 앱)** 복사
- `lib/config/app_config.dart` 의 `googleWebClientId` 에 붙여넣기  
- Android 앱에 **SHA-1** 등록 후 `google-services.json` 다시 다운로드 (ApiException: 10 방지)  
  → 자세한 절차: **`docs/GOOGLE_SIGNIN_ERROR_10.md`**

### 4. Gemini API 키 (일기 분석, 저장소에 올라가지 않음)

- [Google AI Studio](https://aistudio.google.com/apikey)에서 API 키 발급
- **`lib/config/api_keys.example.dart`** 를 복사해 **`lib/config/api_keys.dart`** 로 저장
- `api_keys.dart` 안의 `geminiApiKey` 에 발급받은 키 입력  
- `api_keys.dart` 는 **.gitignore** 에 있어 Git에 올려도 키가 포함되지 않습니다.

### 5. Firestore

- **Firestore Database** 생성 (위치 선택 후 사용 설정)
- **permission-denied** 시: Firestore → **규칙** 탭에서 **`firestore.rules`** 내용으로 규칙 설정 후 **게시**  
  → **`docs/FIRESTORE_PERMISSION.md`** 참고

자세한 단계: **`docs/FIREBASE_SETUP.md`**

---

## 로그인 / 저장 오류 체크리스트

| 증상 | 확인할 것 |
|------|------------|
| **ApiException: 10** | SHA-1 등록 + `google-services.json` 재다운로드 → **`docs/GOOGLE_SIGNIN_ERROR_10.md`** |
| Google 로그인 실패 | Web Client ID, Firebase에서 Google 로그인 사용 설정 |
| 게스트 로그인 실패 | Authentication → 익명 사용 설정 |
| **permission-denied** | Firestore 규칙에 `firestore.rules` 적용 → **`docs/FIRESTORE_PERMISSION.md`** |

---

## 프로젝트 구조

```
lib/
  main.dart                 # 진입점, Firebase 초기화, 로그인/홈 분기
  config/app_config.dart    # Google Web Client ID
  models/diary.dart         # 일기 모델 (id, content, date, flowerType, flowerCount, vibeColor)
  pages/
    login_page.dart         # 로그인 (Google / 게스트)
    home_page.dart         # 홈, 일기 쓰기·내 정원 진입
    write_diary_page.dart  # 일기 입력, 정원에 심기 (Gemini 또는 로컬 분석 → Firestore 저장)
    garden_page.dart       # 내 정원 (저장된 일기 목록)
  services/
    auth_service.dart      # Google/익명 로그인, Firestore users 저장
    gemini_service.dart    # Gemini API + 429 시 로컬 키워드 분석
    diary_service.dart     # Firestore users/{uid}/diaries 저장
android/app/
  google-services.json     # Firebase Android 설정 (직접 추가)
firestore.rules            # Firestore 보안 규칙 (콘솔에 복사해 사용)
docs/
  FIREBASE_SETUP.md
  GOOGLE_SIGNIN_ERROR_10.md
  FIRESTORE_PERMISSION.md
```

---

## Git에 올리는 방법

### 1. 저장소 준비 (최초 1회)

```bash
cd c:\Diary-Demo
git init
git remote add origin <원격-저장소-URL>
```

(이미 `git init`·`remote` 가 있으면 생략)

### 2. 올리기 전 확인

- **API 키**: `lib/services/gemini_service.dart` 에 실제 키가 들어 있으면 **공개 저장소에 올리지 말 것**. 공개할 경우 키를 빼고 `YOUR_GEMINI_API_KEY` 등 플레이스홀더만 두고, README에 “키는 로컬에서 설정” 안내를 넣는 것을 권장합니다.
- `flutter pub get` 후 `flutter analyze` 로 빌드/분석 오류 없는지 확인하면 좋습니다.

### 3. 커밋 후 푸시

```bash
git add .
git status
git commit -m "AI 일기 정원: Flutter + Firebase + Gemini"
git branch -M main
git push -u origin main
```

`main` 대신 `master` 를 쓰면 `git push -u origin master` 로 하면 됩니다.

---

## 테스트

```bash
flutter test
```

---

## 라이선스

MIT (필요 시 수정)
