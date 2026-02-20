# ApiException: 10 (Google 로그인 오류) 해결

**에러:** `com.google.android.gms.common.api.ApiException: 10`

**의미:** DEVELOPER_ERROR — 앱 서명(SHA-1)이 Firebase에 등록되지 않았거나 맞지 않음.

---

## 해결 순서

### 1단계: SHA-1 지문 확인

**JDK 없을 때 (권장) – Android Studio 사용**

Android Studio에는 JDK가 포함되어 있어서 따로 JDK를 설치할 필요 없습니다.

1. **Android Studio** 실행 후 **Open** → `c:\Diary-Demo\android` 폴더 선택
2. 오른쪽 **Gradle** 패널이 없으면 **View → Tool Windows → Gradle**
3. **ai_diary_garden_android** → **Tasks** → **android** → **signingReport** 더블클릭
4. Run 창에 나온 **SHA-1** 값 복사 (예: `AA:BB:CC:...`)

**JDK 있을 때 – 터미널에서 keytool 사용**

이미 JDK를 설치했다면 터미널에서:

```powershell
keytool -list -v -keystore %USERPROFILE%\.android\debug.keystore -alias androiddebugkey -storepass android -keypass android
```

출력에서 **SHA1:** 뒤의 값을 복사하세요.  
JDK가 없다면 위 **Android Studio** 방법을 쓰면 됩니다.

---

### 2단계: Firebase에 SHA-1 등록

1. [Firebase Console](https://console.firebase.google.com/) → 해당 프로젝트 선택
2. **프로젝트 설정**(휴지통 옆 톱니바퀴) → **일반** 탭
3. **내 앱**에서 **Android 앱** (`com.dairy.demo`) 선택
4. **지문(SHA)** 섹션에서 **지문 추가**
5. 1단계에서 복사한 **SHA-1** 붙여넣기 → **저장**

---

### 3단계: google-services.json 다시 받기 (중요)

SHA-1을 추가하면 Firebase가 OAuth 클라이언트를 만들고, **새 설정이 담긴 파일**을 받아야 합니다.

1. Firebase Console → **프로젝트 설정** → **일반** → **내 앱**
2. **Android 앱** (`com.dairy.demo`) 카드에서 **google-services.json** 다운로드
3. 다운로드한 파일로 **`android/app/google-services.json`** 을 **덮어쓰기**

### 4단계: 클린 빌드 후 실행

```powershell
cd c:\Diary-Demo
flutter clean
flutter pub get
flutter run
```

휴대폰에서 앱을 완전히 종료한 뒤 위처럼 다시 실행하세요.

---

## 그래도 에러가 날 때

| 확인할 것 | 방법 |
|-----------|------|
| **SHA-256도 등록** | Firebase → 프로젝트 설정 → Android 앱 → 지문 추가에서 **SHA-256**도 추가 (signingReport 또는 keytool 출력에 있음) |
| **google-services.json 갱신** | 3단계처럼 Firebase에서 **다시 다운로드**한 파일로 `android/app/google-services.json` 교체 |
| **패키지명 일치** | Firebase Android 앱 패키지명이 **`com.dairy.demo`** 인지 확인 (현재 앱과 동일해야 함) |
| **웹 클라이언트 ID** | `lib/config/app_config.dart`의 Web Client ID가 **같은 Firebase 프로젝트**의 웹 앱 클라이언트 ID인지 확인 |
| **Google 로그인 사용** | Firebase → **Authentication** → **Sign-in method** → **Google** 사용 설정 |
| **잠시 대기** | SHA 추가 후 반영까지 몇 분 걸릴 수 있음. 5~10분 뒤 다시 시도 |

---

## 요약

| 단계 | 할 일 |
|------|--------|
| 1 | 디버그 **SHA-1**(과 **SHA-256**) 확인 |
| 2 | Firebase → 프로젝트 설정 → Android 앱 → **지문 추가** |
| 3 | **google-services.json 다시 다운로드** 후 `android/app/` 에 덮어쓰기 |
| 4 | `flutter clean` → `flutter pub get` → `flutter run` |
