# Firebase 프로젝트 설정 가이드 (AI 일기 정원)

## 사전 준비

- [Firebase Console](https://console.firebase.google.com/) 접속 (Google 계정 로그인)
- Node.js 설치 (Firebase CLI용, [nodejs.org](https://nodejs.org/))

---

## 1단계: Flutter 플랫폼 폴더 생성 (아직 없다면)

프로젝트 루트에서 실행:

```bash
flutter create .
```

이미 `android/`, `ios/`, `web/` 폴더가 있으면 건너뛰세요.

---

## 2단계: Firebase Console에서 프로젝트 만들기

1. **Firebase Console** → [console.firebase.google.com](https://console.firebase.google.com/)
2. **프로젝트 추가** 클릭 → 프로젝트 이름 입력 (예: `ai-diary-garden`) → 계속
3. Google Analytics 사용 여부 선택 (선택 사항) → **프로젝트 만들기**
4. 프로젝트가 생성되면 **프로젝트 설정**(휴지통 옆 톱니바퀴)으로 이동

---

## 3단계: 앱 플랫폼 등록

같은 Firebase 프로젝트에 **Android / iOS / 웹** 앱을 각각 등록합니다.

### 3-1. Android 앱 등록

1. **프로젝트 설정** → **일반** 탭 → **내 앱**에서 **Android 아이콘** 클릭
2. **Android 패키지 이름** 입력  
   - Flutter 기본값: `com.example.ai_diary_garden`  
   - 실제 값은 `android/app/build.gradle`의 `applicationId`를 확인하세요.
3. (선택) 닉네임, SHA-1 입력 후 **앱 등록**
4. **google-services.json** 파일이 다운로드됨
5. 다운로드한 파일을 아래 위치에 **복사**:
   ```
   android/app/google-services.json
   ```
6. **다음** → 나머지 단계(빌드 설정)는 FlutterFire CLI 사용 시 자동 적용될 수 있음

### 3-2. iOS 앱 등록

1. **프로젝트 설정** → **내 앱** → **iOS 아이콘** 클릭
2. **iOS 번들 ID** 입력  
   - Flutter 기본값: `com.example.aiDiaryGarden`  
   - 실제 값은 Xcode에서 `ios/Runner.xcworkspace` 열어 **Runner** 타겟 → **General** → **Bundle Identifier** 확인
3. (선택) 닉네임 입력 후 **앱 등록**
4. **GoogleService-Info.plist** 다운로드
5. 다운로드한 파일을 아래 위치에 **복사**:
   ```
   ios/Runner/GoogleService-Info.plist
   ```
6. Xcode에서 `ios/Runner.xcworkspace` 열고, **Runner** 프로젝트에 `GoogleService-Info.plist`를 드래그해서 추가 (이미 `Runner` 폴더 안에 넣었다면 자동 인식되는 경우 많음)

### 3-3. 웹 앱 등록

1. **프로젝트 설정** → **내 앱** → **웹(</>)** 아이콘 클릭
2. **앱 닉네임** 입력 (예: `ai-diary-garden-web`) → **앱 등록**
3. 나오는 **Firebase SDK 설정** 객체(apiKey, authDomain 등)는 **FlutterFire CLI**가 사용합니다.  
   웹만 쓸 때는 이 객체를 `web/index.html`에 넣을 수 있지만, **FlutterFire CLI 사용을 권장**합니다.

---

## 4단계: FlutterFire CLI로 한 번에 설정 (권장)

Android/iOS/웹 설정 파일과 `lib/firebase_options.dart`를 자동으로 맞춰줍니다.

### 4-1. 도구 설치

```bash
# Firebase CLI
npm install -g firebase-tools

# 로그인 (브라우저 열림)
firebase login

# FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 4-2. 프로젝트에서 실행

프로젝트 루트(`c:\Diary-Demo`)에서:

```bash
flutterfire configure
```

실행하면:

1. Firebase 프로젝트 선택 (또는 새로 만들기)
2. 사용할 플랫폼 선택 (Android, iOS, Web 등)
3. **자동으로**:
   - `android/app/google-services.json` 생성/갱신
   - `ios/Runner/GoogleService-Info.plist` 생성/갱신
   - **`lib/firebase_options.dart`** 생성 (웹 포함 모든 플랫폼 설정)

### 4-3. main.dart에서 firebase_options 사용

`flutterfire configure` 후 `lib/main.dart`에서 다음처럼 사용합니다:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AiDiaryGardenApp());
}
```

---

## 5단계: Android 빌드 설정 (수동으로 추가한 경우)

`google-services.json`만 직접 넣었다면, Android 쪽에서 플러그인 적용이 필요합니다.

**android/settings.gradle** (또는 **android/build.gradle**)에 플러그인 경로가 있어야 하고,  
**android/app/build.gradle** 맨 위에 다음이 있어야 합니다:

```gradle
plugins {
    id "com.google.gms.google-services" version "4.4.2" apply false
}
```

그리고 **android/app/build.gradle** 하단:

```gradle
apply plugin: 'com.google.gms.google-services'
```

`flutterfire configure`를 썼다면 보통 이미 적용되어 있습니다.

---

## 6단계: iOS 빌드 설정

- `GoogleService-Info.plist`가 `ios/Runner/` 안에 있으면 됩니다.
- CocoaPods 설치: `cd ios && pod install && cd ..`

---

## 요약 체크리스트

| 항목 | 방법 |
|------|------|
| Firebase 프로젝트 생성 | Firebase Console에서 수동 생성 |
| Android | Console에서 앱 등록 → `google-services.json` → `android/app/` **또는** `flutterfire configure` |
| iOS | Console에서 앱 등록 → `GoogleService-Info.plist` → `ios/Runner/` **또는** `flutterfire configure` |
| 웹 + firebase_options.dart | **`flutterfire configure`** 한 번 실행으로 모두 생성 권장 |

가장 간단한 흐름: **Firebase Console에서 프로젝트 생성 → 터미널에서 `flutterfire configure`** 한 번 실행하면 됩니다.
