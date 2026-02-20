import 'package:flutter/material.dart';

import '../services/diary_service.dart';
import '../services/gemini_service.dart';
import 'garden_page.dart';

/// 일기 입력 후 Gemini 분석 → Firestore 저장 → 정원 페이지 이동
class WriteDiaryPage extends StatefulWidget {
  const WriteDiaryPage({super.key});

  @override
  State<WriteDiaryPage> createState() => _WriteDiaryPageState();
}

class _WriteDiaryPageState extends State<WriteDiaryPage> {
  final _controller = TextEditingController();
  final _geminiService = GeminiService();
  final _diaryService = DiaryService();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _plantInGarden() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('일기 내용을 입력해 주세요.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // 1. Gemini 분석
      final id = _diaryService.newDiaryId();
      final diary = await _geminiService.analyzeAndBuildDiary(
        id: id,
        content: content,
        date: DateTime.now(),
      );
      // 2. Firestore 저장 (유저 UID와 함께 diaries 컬렉션에)
      await _diaryService.saveDiary(diary);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('정원에 심었어요.'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _controller.clear();
      // 3. 저장 완료 후 정원 페이지로 이동
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const GardenPage()),
      );
    } catch (e) {
      if (!mounted) return;
      final message = _isQuotaError(e)
          ? '잠시 후 다시 시도해 주세요.'
          : _isFirestoreError(e)
              ? 'Firestore 데이터베이스를 먼저 생성해 주세요.\n(Firebase 콘솔 → Firestore Database → 데이터베이스 만들기)'
              : '오류: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// 429(할당량 초과) 또는 quota 관련 에러인지 확인
  bool _isQuotaError(dynamic e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('429') ||
        msg.contains('quota') ||
        msg.contains('exceeded') ||
        msg.contains('rate limit');
  }

  /// Firestore 미생성/권한 오류인지 확인
  bool _isFirestoreError(dynamic e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('permission-denied') ||
        msg.contains('permission_denied') ||
        msg.contains('unavailable') ||
        msg.contains('not-found') ||
        msg.contains('firestore');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('일기 쓰기'),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 24),
                      Text(
                        'AI 정원사가 일기를 읽고 있습니다...',
                        style: Theme.of(context).textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      const LinearProgressIndicator(),
                    ],
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      maxLines: 12,
                      decoration: const InputDecoration(
                        hintText: '오늘 하루를 적어 주세요...',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _isLoading ? null : _plantInGarden,
                      icon: const Icon(Icons.eco),
                      label: const Text('정원에 심기'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
