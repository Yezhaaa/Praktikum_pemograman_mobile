import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world/main.dart';

void main() {
  testWidgets('Menampilkan teks sambutan Pemrograman Mobile', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Selamat Datang di Pemrograman Mobile!'), findsOneWidget);
  });
}
