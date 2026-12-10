import 'package:flutter_application_1/views/login_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('tela de login mostra os campos principais', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LoginView()),
    );
    await tester.pump();

    expect(find.text('Found.it'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
  });
}
