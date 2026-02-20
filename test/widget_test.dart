import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_diary_garden/pages/login_page.dart';

void main() {
  testWidgets('로그인 화면에 앱 타이틀과 버튼 표시', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginPage()),
    );
    expect(find.text('AI 일기 정원'), findsOneWidget);
    expect(find.text('Google 로그인'), findsOneWidget);
    expect(find.text('게스트로 둘러보기'), findsOneWidget);
  });
}
