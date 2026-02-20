import 'dart:async';
import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../config/api_keys.dart';
import '../models/diary.dart';

/// Google Gemini API로 일기를 분석해 정원 요소(꽃 종류, 개수, 배경색) JSON 반환
class GeminiService {
  GeminiService._();
  static final GeminiService _instance = GeminiService._();
  factory GeminiService() => _instance;

  /// API 키는 lib/config/api_keys.dart 에서 가져옴 (해당 파일은 .gitignore 대상)
  static String get _apiKey => geminiApiKey;

  static const String _systemInstruction =
      '너는 일기를 분석해 정원을 가꾸는 정원사야. '
      '분석 결과는 반드시 순수한 JSON 형식으로만 응답해. '
      '형식: {"flowerType": "rose|sunflower|lavender|cactus", "flowerCount": 1~5, "vibeColor": "#HEXCODE"}';

  /// v1beta 지원 모델: gemini-2.0-flash-lite (무료 한도 있을 수 있음)
  GenerativeModel get _model => GenerativeModel(
        model: 'gemini-2.0-flash-lite',
        apiKey: _apiKey,
        systemInstruction: Content.system(_systemInstruction),
      );

  /// Gemini API 호출 타임아웃 (초과 시 로컬 분석으로 대체)
  static const Duration _apiTimeout = Duration(seconds: 15);

  /// 일기 내용을 분석해 flowerType, flowerCount, vibeColor 반환.
  /// Gemini API 호출 후 실패(429·타임아웃 등) 시 로컬 키워드 분석으로 대체.
  Future<({String flowerType, int flowerCount, String vibeColor})>
      analyzeDiary(String diaryContent) async {
    try {
      return await _analyzeDiaryWithGemini(diaryContent).timeout(
        _apiTimeout,
        onTimeout: () => throw TimeoutException('Gemini 응답 대기 시간 초과'),
      );
    } catch (e) {
      if (_isQuotaOrServerError(e) || e is TimeoutException) {
        return _analyzeDiaryLocally(diaryContent);
      }
      rethrow;
    }
  }

  bool _isQuotaOrServerError(dynamic e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('429') ||
        msg.contains('quota') ||
        msg.contains('exceeded') ||
        msg.contains('rate limit') ||
        msg.contains('503') ||
        msg.contains('500');
  }

  /// Gemini API 호출 (실패 시 예외 발생)
  Future<({String flowerType, int flowerCount, String vibeColor})>
      _analyzeDiaryWithGemini(String diaryContent) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_GEMINI_API_KEY') {
      throw Exception(
          'Gemini API 키를 설정해 주세요. (lib/services/gemini_service.dart의 _apiKey)');
    }

    final response = await _model.generateContent(
      [Content.text(diaryContent)],
    );

    final text = response.text?.trim();
    if (text == null || text.isEmpty) {
      throw Exception('Gemini 응답이 비어 있습니다.');
    }

    String jsonStr = text;
    if (text.startsWith('```')) {
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}') + 1;
      if (start != -1 && end > start) {
        jsonStr = text.substring(start, end);
      }
    }

    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    final flowerType = (map['flowerType'] as String? ?? 'lavender')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z]'), '');
    const allowed = ['rose', 'sunflower', 'lavender', 'cactus'];
    final type = allowed.contains(flowerType) ? flowerType : 'lavender';
    final flowerCount = (map['flowerCount'] as num? ?? 1).toInt().clamp(1, 5);
    var vibeColor = map['vibeColor'] as String? ?? '#E8F5E9';
    if (!vibeColor.startsWith('#')) {
      vibeColor = '#$vibeColor';
    }
    return (flowerType: type, flowerCount: flowerCount, vibeColor: vibeColor);
  }

  /// 429 등 API 실패 시 사용하는 로컬 키워드 기반 분석 (동일 형식 반환)
  ({String flowerType, int flowerCount, String vibeColor})
      _analyzeDiaryLocally(String diaryContent) {
    final content = diaryContent.trim();
    final length = content.length;

    // 꽃 종류: 키워드 필터링
    String flowerType = 'rose';
    if (content.contains('기쁘다') || content.contains('좋다')) {
      flowerType = 'sunflower';
    } else if (content.contains('슬프다') || content.contains('힘들다')) {
      flowerType = 'lavender';
    }

    // 꽃 개수: 글자 수 (10자 미만 1개, 50자 미만 3개, 그 이상 5개)
    int flowerCount = 1;
    if (length >= 50) {
      flowerCount = 5;
    } else if (length >= 10) {
      flowerCount = 3;
    }

    // 배경색: 꽃 종류별 기본값 (AI와 동일한 필드로 저장)
    final vibeColor = switch (flowerType) {
      'sunflower' => '#FFF9C4',
      'lavender' => '#E1BEE7',
      _ => '#F8BBD9', // rose
    };

    return (flowerType: flowerType, flowerCount: flowerCount, vibeColor: vibeColor);
  }

  /// 일기 내용을 분석해 Diary 인스턴스 생성
  Future<Diary> analyzeAndBuildDiary({
    required String id,
    required String content,
    required DateTime date,
  }) async {
    final result = await analyzeDiary(content);
    return Diary(
      id: id,
      content: content,
      date: date,
      flowerType: result.flowerType,
      flowerCount: result.flowerCount,
      vibeColor: result.vibeColor,
    );
  }
}
