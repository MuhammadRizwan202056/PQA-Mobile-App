
import 'package:flutter_test/flutter_test.dart';
import 'package:pqa_medical_app_complete/app.dart';

void main() {
  testWidgets('PQA Medical App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PqaMedicalApp());
    await tester.pump();

    expect(find.text('PQA MEDICAL SERVICES'), findsWidgets);
  });
}