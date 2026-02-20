import 'package:cloud_firestore/cloud_firestore.dart';

/// 일기 분석 정원의 일기 데이터 모델
class Diary {
  final String id;
  final String content;
  final DateTime date;
  final String flowerType; // rose, sunflower, lavender, cactus
  final int flowerCount;   // 1~5
  final String vibeColor;  // 배경색 (hex 등)
  final String? uid;       // Firestore 저장 시 유저 UID (선택)

  const Diary({
    required this.id,
    required this.content,
    required this.date,
    required this.flowerType,
    required this.flowerCount,
    required this.vibeColor,
    this.uid,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'id': id,
      'content': content,
      'date': date.toIso8601String(),
      'flowerType': flowerType,
      'flowerCount': flowerCount,
      'vibeColor': vibeColor,
    };
    if (uid != null) map['uid'] = uid;
    return map;
  }

  factory Diary.fromMap(Map<String, dynamic> map) {
    final date = map['date'];
    final DateTime dateTime;
    if (date is DateTime) {
      dateTime = date;
    } else if (date is String) {
      dateTime = DateTime.parse(date);
    } else if (date is Timestamp) {
      dateTime = date.toDate();
    } else {
      dateTime = DateTime.now();
    }
    return Diary(
      id: map['id'] as String,
      content: map['content'] as String,
      date: dateTime,
      flowerType: map['flowerType'] as String,
      flowerCount: (map['flowerCount'] as num).toInt(),
      vibeColor: map['vibeColor'] as String,
      uid: map['uid'] as String?,
    );
  }
}
