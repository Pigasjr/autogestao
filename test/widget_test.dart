import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:autogestao/main.dart';

void main() {
  testWidgets('Testa a navegação do AutoGestão', (tester) async {
    await tester.pumpWidget(const AutoGestaoApp());

    expect(find.text('Bem-vindo ao AutoGestão!'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.directions_car).last);
    await tester.pumpAndSettle();

    expect(find.text('Cadastro e consulta de veículos'), findsOneWidget);
  });
}
