import 'package:flutter_test/flutter_test.dart';

import 'package:taskdek_flutter/main.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskDeskApp());
    await tester.pumpAndSettle();
  });
}