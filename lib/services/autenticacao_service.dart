import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/usuario.dart';
import '../utils/seguranca.dart';
import 'banco_dados.dart';

class AutenticacaoService {
  static const String _chaveSessao = 'foundit_usuario_id_v2';

  final Future<Database> Function() _obterBanco;

  AutenticacaoService({Future<Database> Function()? obterBanco})
      : _obterBanco = obterBanco ?? (() => BancoDados().banco);

  Future<void> salvarSessao(int usuarioId) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setInt(_chaveSessao, usuarioId);
  }

  Future<int?> obterSessaoId() async {
    final preferencias = await SharedPreferences.getInstance();
    return preferencias.getInt(_chaveSessao);
  }

  Future<void> limparSessao() async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.remove(_chaveSessao);
  }

  Future<Usuario?> login(String email, String senha) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (resultado.isEmpty) {
      return null;
    }
    final usuario = Usuario.fromMap(resultado.first);
    if (usuario.senhaHash != Seguranca.gerarHash(senha)) {
      return null;
    }
    return usuario;
  }

  Future<Usuario?> buscarPorId(int id) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (resultado.isEmpty) {
      return null;
    }
    return Usuario.fromMap(resultado.first);
  }

  Future<bool> emailExiste(String email) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return resultado.isNotEmpty;
  }

  Future<int> cadastrar({
    required String nome,
    required String email,
    required String cpf,
    required String telefone,
    required String endereco,
    required String senha,
    required String pergunta,
    required String resposta,
  }) async {
    final db = await _obterBanco();
    return db.insert('usuarios', {
      'nome': nome.trim(),
      'email': email.trim().toLowerCase(),
      'senha_hash': Seguranca.gerarHash(senha),
      'perfil': 'usuario',
      'cpf': cpf.trim(),
      'telefone': telefone.trim(),
      'endereco': endereco.trim(),
      'pergunta_seguranca': pergunta,
      'resposta_hash': Seguranca.gerarHash(
        Seguranca.normalizarResposta(resposta),
      ),
      'criado_em': DateTime.now().toIso8601String().substring(0, 10),
    });
  }

  Future<String?> buscarPergunta(String email) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'usuarios',
      columns: ['pergunta_seguranca'],
      where: 'email = ? AND perfil = ?',
      whereArgs: [email.trim().toLowerCase(), 'usuario'],
      limit: 1,
    );
    if (resultado.isEmpty) {
      return null;
    }
    final pergunta = resultado.first['pergunta_seguranca'] as String?;
    if (pergunta == null || pergunta.isEmpty) {
      return null;
    }
    return pergunta;
  }

  Future<bool> redefinirSenha({
    required String email,
    required String resposta,
    required String novaSenha,
  }) async {
    final db = await _obterBanco();
    final resultado = await db.query(
      'usuarios',
      where: 'email = ? AND perfil = ?',
      whereArgs: [email.trim().toLowerCase(), 'usuario'],
      limit: 1,
    );
    if (resultado.isEmpty) {
      return false;
    }
    final usuario = Usuario.fromMap(resultado.first);
    final respostaHash = Seguranca.gerarHash(
      Seguranca.normalizarResposta(resposta),
    );
    if (usuario.respostaHash != respostaHash) {
      return false;
    }
    await db.update(
      'usuarios',
      {'senha_hash': Seguranca.gerarHash(novaSenha)},
      where: 'id = ?',
      whereArgs: [usuario.id],
    );
    return true;
  }
}
