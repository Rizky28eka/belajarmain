import 'package:flutter_test/flutter_test.dart';
import 'package:belajarmain/main.dart';

void main() {
  testWidgets('menampilkan judul aplikasi', (tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Belajarmain'), findsOneWidget);
  });
}
