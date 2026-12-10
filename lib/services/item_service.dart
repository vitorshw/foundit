import 'package:sqflite/sqflite.dart';

import '../models/item.dart';
import 'banco_dados.dart';

class ItemService {
  final Future<Database> Function() _obterBanco;

  ItemService({Future<Database> Function()? obterBanco})
      : _obterBanco = obterBanco ?? (() => BancoDados().banco);

  Future<List<Item>> buscar({
    String? nome,
    String? tipo,
    String? local,
    String? data,
  }) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'itens',
      where: 'status != ?',
      whereArgs: ['entregue'],
      orderBy: 'data_registro DESC, id DESC',
    );
    final nomeBusca = (nome ?? '').trim().toLowerCase();
    final localBusca = (local ?? '').trim().toLowerCase();
    return resultado.map(Item.fromMap).where((item) {
      if (nomeBusca.isNotEmpty &&
          !item.nome.toLowerCase().contains(nomeBusca)) {
        return false;
      }
      if (tipo != null && tipo.isNotEmpty && item.tipo != tipo) {
        return false;
      }
      if (localBusca.isNotEmpty &&
          !item.local.toLowerCase().contains(localBusca)) {
        return false;
      }
      if (data != null && data.isNotEmpty && item.data != data) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<List<Item>> listarMeus(int usuarioId) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'itens',
      where: 'registrado_por = ?',
      whereArgs: [usuarioId],
      orderBy: 'data_registro DESC, id DESC',
    );
    return resultado.map(Item.fromMap).toList();
  }

  Future<List<Item>> listarTodos() async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'itens',
      orderBy: 'data_registro DESC, id DESC',
    );
    return resultado.map(Item.fromMap).toList();
  }

  Future<Item?> buscarPorId(int id) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'itens',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (resultado.isEmpty) {
      return null;
    }
    return Item.fromMap(resultado.first);
  }

  Future<int> cadastrar(Item item) async {
    final db = await _obterBanco();
    final dados = item.toMap();
    dados.remove('id');
    return db.insert('itens', dados);
  }

  Future<void> atualizar(Item item) async {
    final db = await _obterBanco();
    final dados = item.toMap();
    dados.remove('id');
    await db.update(
      'itens',
      dados,
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> excluir(int id) async {
    final db = await _obterBanco();
    await db.delete('itens', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> marcarEntregue({
    required int itemId,
    required String nome,
    required String email,
  }) async {
    final db = await _obterBanco();
    await db.update(
      'itens',
      {
        'status': 'entregue',
        'data_devolucao': DateTime.now().toIso8601String().substring(0, 10),
        'retirado_por_nome': nome.trim(),
        'retirado_por_email': email.trim().toLowerCase(),
      },
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  Future<Map<String, int>> resumo() async {
    final db = await _obterBanco();
    final resultado = await db.rawQuery(
      'SELECT status, COUNT(*) AS total FROM itens GROUP BY status',
    );
    final mapa = <String, int>{
      'perdido': 0,
      'achado': 0,
      'entregue': 0,
      'solicitados': 0,
    };
    for (final linha in resultado) {
      final status = linha['status'] as String;
      mapa[status] = (linha['total'] as int?) ?? 0;
    }
    final solicitados = await db.rawQuery(
      'SELECT COUNT(DISTINCT s.item_id) AS total '
      'FROM solicitacoes s '
      'INNER JOIN itens i ON i.id = s.item_id '
      'WHERE i.status = ?',
      ['achado'],
    );
    mapa['solicitados'] = (solicitados.first['total'] as int?) ?? 0;
    return mapa;
  }

  Future<bool> existeSolicitacao(int itemId, int usuarioId) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'solicitacoes',
      where: 'item_id = ? AND usuario_id = ?',
      whereArgs: [itemId, usuarioId],
      limit: 1,
    );
    return resultado.isNotEmpty;
  }

  Future<void> solicitar(int itemId, int usuarioId) async {
    final db = await _obterBanco();
    final item = await db.query(
      'itens',
      columns: ['status'],
      where: 'id = ?',
      whereArgs: [itemId],
      limit: 1,
    );
    if (item.isEmpty || item.first['status'] != 'achado') {
      throw Exception('Só é possível solicitar a devolução de itens achados.');
    }
    if (await existeSolicitacao(itemId, usuarioId)) {
      return;
    }
    await db.insert('solicitacoes', {
      'item_id': itemId,
      'usuario_id': usuarioId,
      'criada_em': DateTime.now().toIso8601String().substring(0, 10),
    });
  }

  Future<void> cancelarSolicitacao(int itemId, int usuarioId) async {
    final db = await _obterBanco();
    await db.delete(
      'solicitacoes',
      where: 'item_id = ? AND usuario_id = ?',
      whereArgs: [itemId, usuarioId],
    );
  }

  Future<void> recusarSolicitacao(int itemId, int usuarioId) async {
    final db = await _obterBanco();
    await db.delete(
      'solicitacoes',
      where: 'item_id = ? AND usuario_id = ?',
      whereArgs: [itemId, usuarioId],
    );
  }

  Future<List<Solicitacao>> listarSolicitacoes(int itemId) async {
    final db = await _obterBanco();
    final resultado = await db.rawQuery(
      'SELECT s.*, u.nome AS usuario_nome, u.email AS usuario_email '
      'FROM solicitacoes s '
      'INNER JOIN usuarios u ON u.id = s.usuario_id '
      'WHERE s.item_id = ? '
      'ORDER BY s.criada_em, s.id',
      [itemId],
    );
    return resultado.map(Solicitacao.fromMap).toList();
  }

  Future<Set<int>> idsComSolicitacoes() async {
    final db = await _obterBanco();
    final resultado = await db.rawQuery(
      'SELECT DISTINCT s.item_id FROM solicitacoes s '
      'INNER JOIN itens i ON i.id = s.item_id '
      'WHERE i.status = ?',
      ['achado'],
    );
    return resultado.map((linha) => linha['item_id'] as int).toSet();
  }

  Future<List<String>> listarTipos() async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'tipos',
      orderBy: 'nome COLLATE NOCASE',
    );
    return resultado.map((linha) => linha['nome'] as String).toList();
  }

  Future<List<TipoUso>> listarTiposComUso() async {
    final db = await _obterBanco();
    final resultado = await db.rawQuery(
      'SELECT t.nome AS nome, COUNT(i.id) AS quantidade '
      'FROM tipos t '
      'LEFT JOIN itens i ON i.tipo = t.nome '
      'GROUP BY t.id '
      'ORDER BY t.nome COLLATE NOCASE',
    );
    return resultado
        .map(
          (linha) => TipoUso(
            nome: linha['nome'] as String,
            quantidadeItens: (linha['quantidade'] as int?) ?? 0,
          ),
        )
        .toList();
  }

  Future<void> adicionarTipo(String nome) async {
    final db = await _obterBanco();
    final nomeLimpo = nome.trim();
    final existentes = await db.query('tipos');
    final nomeNormalizado = nomeLimpo.toLowerCase();
    final jaExiste = existentes.any(
      (linha) =>
          (linha['nome'] as String).toLowerCase() == nomeNormalizado,
    );
    if (jaExiste) {
      throw Exception('Esse tipo de objeto já existe.');
    }
    await db.insert('tipos', {'nome': nomeLimpo});
  }

  Future<void> excluirTipo(String nome) async {
    final db = await _obterBanco();
    final uso = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM itens WHERE tipo = ?',
      [nome],
    );
    if (((uso.first['total'] as int?) ?? 0) > 0) {
      throw Exception(
        'Esse tipo está em uso por itens cadastrados e não pode ser excluído.',
      );
    }
    final total = await db.rawQuery('SELECT COUNT(*) AS total FROM tipos');
    if (((total.first['total'] as int?) ?? 0) <= 1) {
      throw Exception('É preciso manter pelo menos um tipo de objeto.');
    }
    await db.delete('tipos', where: 'nome = ?', whereArgs: [nome]);
  }
}
