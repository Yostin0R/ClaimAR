import 'package:flutter_test/flutter_test.dart';

import 'package:claimar/main.dart';

void main() {
  testWidgets('Muestra la pantalla de login', (tester) async {
    await tester.pumpWidget(const ClaimArApp());
    expect(find.text('ClaimAR'), findsOneWidget);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
