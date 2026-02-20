# Firestore permission-denied 해결

**에러:** `The caller does not have permission to execute the specified operation.`

**원인:** Firestore 보안 규칙이 기본값이라 쓰기가 막혀 있습니다. 로그인한 사용자가 **자신의 데이터만** 읽고 쓸 수 있도록 규칙을 바꿔야 합니다.

---

## 해결 방법

### 1. Firebase Console에서 규칙 수정

1. [Firebase Console](https://console.firebase.google.com/) → 해당 프로젝트 선택
2. 왼쪽 **Build** → **Firestore Database**
3. 상단 **규칙** 탭 클릭
4. 아래 규칙으로 **전체 교체** 후 **게시** 클릭

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      match /diaries/{diaryId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

### 2. 적용 확인

- 규칙 게시 후 1~2분 이내 반영됩니다.
- 앱에서 다시 **정원에 심기**를 눌러 보세요.

---

## 규칙 설명

- **`request.auth != null`**: 로그인한 사용자만 허용
- **`request.auth.uid == userId`**: `users/{uid}` 경로의 `uid`가 본인일 때만 읽기/쓰기
- 따라서 다른 사용자 데이터는 접근할 수 없습니다.
