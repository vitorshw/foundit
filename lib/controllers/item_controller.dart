import '../models/item.dart';
import '../services/item_service.dart';

class ItemController {
  final ItemService _service;

  ItemController({ItemService? service}) : _service = service ?? ItemService();

  Future<List<Item>> buscar({
    String? nome,
    String? tipo,
    String? local,
    String? data,
  }) {
    return _service.buscar(
      nome: nome,
      tipo: tipo,
      local: local,
      data: data,
    );
  }

  Future<List<Item>> listarMeus(int usuarioId) {
    return _service.listarMeus(usuarioId);
  }

  Future<List<Item>> listarTodos() {
    return _service.listarTodos();
  }

  Future<Item?> buscarPorId(int id) {
    return _service.buscarPorId(id);
  }

  Future<Map<String, int>> resumo() {
    return _service.resumo();
  }

  Future<String?> cadastrar(Item item) async {
    await _service.cadastrar(item);
    return null;
  }

  Future<String?> atualizar(Item item) async {
    await _service.atualizar(item);
    return null;
  }

  Future<String?> excluir(Item item) async {
    if (item.id == null) {
      return 'Item inválido.';
    }
    await _service.excluir(item.id!);
    return null;
  }

  Future<String?> marcarEntregue(
    int itemId,
    String nome,
    String email,
  ) async {
    await _service.marcarEntregue(
      itemId: itemId,
      nome: nome,
      email: email,
    );
    return null;
  }

  Future<bool> existeSolicitacao(int itemId, int usuarioId) {
    return _service.existeSolicitacao(itemId, usuarioId);
  }

  Future<String?> solicitar(int itemId, int usuarioId) async {
    try {
      await _service.solicitar(itemId, usuarioId);
      return null;
    } catch (erro) {
      return erro.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> cancelarSolicitacao(int itemId, int usuarioId) async {
    await _service.cancelarSolicitacao(itemId, usuarioId);
    return null;
  }

  Future<String?> recusarSolicitacao(int itemId, int usuarioId) async {
    await _service.recusarSolicitacao(itemId, usuarioId);
    return null;
  }

  Future<List<Solicitacao>> listarSolicitacoes(int itemId) {
    return _service.listarSolicitacoes(itemId);
  }

  Future<Set<int>> idsComSolicitacoes() {
    return _service.idsComSolicitacoes();
  }

  Future<List<String>> listarTipos() {
    return _service.listarTipos();
  }

  Future<List<TipoUso>> listarTiposComUso() {
    return _service.listarTiposComUso();
  }

  Future<String?> adicionarTipo(String nome) async {
    try {
      await _service.adicionarTipo(nome);
      return null;
    } catch (erro) {
      return erro.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> excluirTipo(String nome) async {
    try {
      await _service.excluirTipo(nome);
      return null;
    } catch (erro) {
      return erro.toString().replaceFirst('Exception: ', '');
    }
  }
}
