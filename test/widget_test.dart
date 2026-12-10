import 'package:flutter_test/flutter_test.dart';
import 'package:comparadoisprecosweb/main.dart';

void main() {
  testWidgets('Admin app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ComparaAdminApp());
    expect(find.text('Compara Dois Preços - Painel Administrativo'), findsOneWidget);
  });
}
