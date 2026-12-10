import 'package:flutter_application_1/utils/validadores.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aceita e-mail válido', () {
    expect(Validadores.email('aluno@ifpi.edu.br'), isNull);
  });

  test('recusa e-mail inválido', () {
    expect(Validadores.email('aluno'), isNotNull);
  });

  test('exige campo obrigatório', () {
    expect(Validadores.obrigatorio('', 'o nome'), isNotNull);
    expect(Validadores.obrigatorio('Aluno', 'o nome'), isNull);
  });

  test('recusa senha curta', () {
    expect(Validadores.senha('123'), isNotNull);
    expect(Validadores.senha('123456'), isNull);
  });

  test('recusa confirmação diferente', () {
    expect(Validadores.confirmarSenha('123456', '654321'), isNotNull);
  });
}
