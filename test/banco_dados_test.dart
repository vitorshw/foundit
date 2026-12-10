import 'package:flutter_application_1/controllers/item_controller.dart';
import 'package:flutter_application_1/models/item.dart';
import 'package:flutter_application_1/services/autenticacao_service.dart';
import 'package:flutter_application_1/services/banco_dados.dart';
import 'package:flutter_application_1/services/item_service.dart';
import 'package:flutter_application_1/utils/constantes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AutenticacaoService autenticacao;
  late ItemService itens;
  late ItemController itemController;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = await abrirBanco(caminho: ':memory:');
    autenticacao = AutenticacaoService(obterBanco: () async => db);
    itens = ItemService(obterBanco: () async => db);
    itemController = ItemController(service: itens);
  });

  tearDown(() async {
    await db.close();
  });

  test('banco inicia vazio com contas demo e tipos', () async {
    expect(await itens.buscar(), isEmpty);
    expect(await itemController.listarTipos(), hasLength(6));

    final usuario = await autenticacao.login(
      contaDemoEmail,
      contaDemoSenha,
    );
    expect(usuario, isNotNull);
    expect(usuario!.perfil, 'usuario');

    final admin = await autenticacao.login(
      adminDemoEmail,
      adminDemoSenha,
    );
    expect(admin, isNotNull);
    expect(admin!.perfil, 'admin');
  });

  test('cadastro e recuperação de senha', () async {
    final id = await autenticacao.cadastrar(
      nome: 'Aluno Teste',
      email: 'aluno@teste.com',
      cpf: '123',
      telefone: '9999',
      endereco: 'Rua Um',
      senha: '123456',
      pergunta: perguntasSeguranca[3],
      resposta: 'Pizza',
    );
    expect(id, greaterThan(0));

    final pergunta = await autenticacao.buscarPergunta('aluno@teste.com');
    expect(pergunta, perguntasSeguranca[3]);

    final alterou = await autenticacao.redefinirSenha(
      email: 'aluno@teste.com',
      resposta: ' pizza ',
      novaSenha: '654321',
    );
    expect(alterou, isTrue);

    final usuario = await autenticacao.login('aluno@teste.com', '654321');
    expect(usuario, isNotNull);
    expect(usuario!.cpf, '123');

    expect(
      await autenticacao.buscarPergunta(adminDemoEmail),
      isNull,
    );
  });

  test('usuário cria item perdido e admin cria item achado', () async {
    final usuario = (await autenticacao.login(
      contaDemoEmail,
      contaDemoSenha,
    ))!;

    final perdido = Item(
      nome: 'Carteira marrom',
      tipo: 'Documento',
      descricao: 'Carteira de couro com documentos.',
      local: 'Biblioteca',
      data: '2026-10-01',
      horario: '10:00',
      status: 'perdido',
      tipoRegistro: 'perdido',
      registradoPor: usuario.id,
      dataRegistro: '2026-10-01',
    );
    expect(await itemController.cadastrar(perdido), isNull);

    final achado = Item(
      nome: 'Óculos de grau',
      tipo: 'Acessório',
      descricao: 'Óculos com armação preta.',
      local: 'Recepção',
      data: '2026-10-02',
      horario: '11:00',
      status: 'achado',
      tipoRegistro: 'achado',
      registradoPor: null,
      dataRegistro: '2026-10-02',
    );
    expect(await itemController.cadastrar(achado), isNull);

    final busca = await itens.buscar(nome: 'óculos');
    expect(busca, hasLength(1));
    expect(busca.first.status, 'achado');

    final meus = await itens.listarMeus(usuario.id!);
    expect(meus, hasLength(1));
    expect(meus.first.nome, 'Carteira marrom');

    final resumo = await itens.resumo();
    expect(resumo['perdido'], 1);
    expect(resumo['achado'], 1);
  });

  test('solicitação, recusa e entrega', () async {
    final usuario = (await autenticacao.login(
      contaDemoEmail,
      contaDemoSenha,
    ))!;

    final achado = Item(
      nome: 'Fone de ouvido',
      tipo: 'Eletrônico',
      descricao: 'Fone branco com estojo.',
      local: 'Sala de reuniões',
      data: '2026-10-03',
      horario: '09:00',
      status: 'achado',
      tipoRegistro: 'achado',
      registradoPor: null,
      dataRegistro: '2026-10-03',
    );
    await itemController.cadastrar(achado);
    final encontrado = (await itens.buscar()).first;

    expect(
      await itemController.solicitar(encontrado.id!, usuario.id!),
      isNull,
    );
    expect(
      await itemController.existeSolicitacao(encontrado.id!, usuario.id!),
      isTrue,
    );
    expect((await itens.resumo())['solicitados'], 1);

    final lista = await itemController.listarSolicitacoes(encontrado.id!);
    expect(lista, hasLength(1));
    expect(lista.first.usuarioEmail, contaDemoEmail);

    expect(
      await itemController.recusarSolicitacao(
        encontrado.id!,
        usuario.id!,
      ),
      isNull,
    );
    expect(
      await itemController.existeSolicitacao(encontrado.id!, usuario.id!),
      isFalse,
    );

    await itemController.solicitar(encontrado.id!, usuario.id!);
    expect(
      await itemController.marcarEntregue(
        encontrado.id!,
        'Maria Souza',
        'maria@teste.com',
      ),
      isNull,
    );

    final entregue = await itens.buscarPorId(encontrado.id!);
    expect(entregue?.status, 'entregue');
    expect(entregue?.retiradoPorNome, 'Maria Souza');
    expect(await itens.buscar(), isEmpty);
    expect((await itens.resumo())['solicitados'], 0);
    expect((await itens.resumo())['entregue'], 1);
  });

  test('admin marca item perdido como achado', () async {
    final usuario = (await autenticacao.login(
      contaDemoEmail,
      contaDemoSenha,
    ))!;

    final perdido = Item(
      nome: 'Mochila cinza',
      tipo: 'Vestuário',
      descricao: 'Mochila com zíperes pretos.',
      local: 'Biblioteca',
      data: '2026-10-04',
      horario: '14:00',
      status: 'perdido',
      tipoRegistro: 'perdido',
      registradoPor: usuario.id,
      dataRegistro: '2026-10-04',
    );
    await itemController.cadastrar(perdido);
    final salvo = (await itens.listarMeus(usuario.id!)).first;

    final comoAchado = Item(
      id: salvo.id,
      nome: salvo.nome,
      tipo: salvo.tipo,
      descricao: salvo.descricao,
      local: salvo.local,
      data: salvo.data,
      horario: salvo.horario,
      status: 'achado',
      tipoRegistro: 'achado',
      registradoPor: salvo.registradoPor,
      dataRegistro: salvo.dataRegistro,
    );
    expect(
      await itemController.atualizar(comoAchado),
      isNull,
    );

    final atualizado = await itens.buscarPorId(salvo.id!);
    expect(atualizado?.status, 'achado');
  });

  test('tipos: adicionar e bloquear duplicado', () async {
    expect(
      await itemController.adicionarTipo('Instrumento musical'),
      isNull,
    );
    expect(
      await itemController.listarTipos(),
      contains('Instrumento musical'),
    );
    expect(
      await itemController.adicionarTipo('instrumento musical'),
      isNotNull,
    );
  });

  test('tipos: bloquear tipo em uso', () async {
    final achado = Item(
      nome: 'Caderno',
      tipo: 'Outro',
      descricao: 'Caderno de teste.',
      local: 'Sala 1',
      data: '2026-10-05',
      horario: '08:00',
      status: 'achado',
      tipoRegistro: 'achado',
      registradoPor: null,
      dataRegistro: '2026-10-05',
    );
    await itemController.cadastrar(achado);

    expect(
      await itemController.excluirTipo('Outro'),
      isNotNull,
    );
  });

  test('tipos: impedir excluir o último tipo', () async {
    for (final tipo in [
      'Acessório',
      'Eletrônico',
      'Documento',
      'Material de estudo',
      'Vestuário',
    ]) {
      expect(
        await itemController.excluirTipo(tipo),
        isNull,
      );
    }
    expect(
      await itemController.excluirTipo('Outro'),
      isNotNull,
    );
  });
}
