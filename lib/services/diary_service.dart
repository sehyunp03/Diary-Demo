import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/diary.dart';

/// 현재 로그인 사용자 UID 아래 Firestore에 일기 저장
class DiaryService {
  DiaryService._();
  static final DiaryService _instance = DiaryService._();
  factory DiaryService() => _instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// 사용자별 일기 컬렉션 경로: users/{uid}/diaries/{diaryId}
  CollectionReference<Map<String, dynamic>> _diariesRef() {
    final uid = _uid;
    if (uid == null) throw Exception('로그인이 필요합니다.');
    return _firestore.collection('users').doc(uid).collection('diaries');
  }

  /// 새 일기 문서 ID 생성 (저장 전에 호출)
  String newDiaryId() => _diariesRef().doc().id;

  /// 분석된 Diary를 현재 사용자 UID 아래 Firestore diaries 컬렉션에 저장 (uid 필드 포함)
  Future<void> saveDiary(Diary diary) async {
    final uid = _uid;
    if (uid == null) throw Exception('로그인이 필요합니다.');
    final data = diary.toMap();
    data['uid'] = uid;
    await _diariesRef().doc(diary.id).set(data);
  }
}
