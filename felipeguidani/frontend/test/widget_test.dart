import 'package:flutter_test/flutter_test.dart';
import 'package:biblioteca_app/main.dart';

void main() {
  testWidgets('BibliotecaApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const BibliotecaApp());
    expect(find.byType(BibliotecaApp), findsOneWidget);
  });
}
