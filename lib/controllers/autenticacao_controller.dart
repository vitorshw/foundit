import '../models/usuario.dart';
import '../services/autenticacao_service.dart';

class AutenticacaoController {
  final AutenticacaoService _service;

  Usuario? usuarioAtual;

  AutenticacaoController({AutenticacaoService? service})
      : _service = service ?? AutenticacaoService();

  Future<Usuario?> carregarSessao() async {
    final id = await _service.obterSessaoId();
    if (id == null) {
      return null;
    }
    final usuario = await _service.buscarPorId(id);
    if (usuario == null) {
      await _service.limparSessao();
      return null;
    }
    usuarioAtual = usuario;
    return usuario;
  }

  Future<String?> entrar({
    required String email,
    required String senha,
  }) async {
    final usuario = await _service.login(email, senha);
    if (usuario == null) {
      return 'E-mail ou senha inválidos.';
    }
    usuarioAtual = usuario;
    await _service.salvarSessao(usuario.id!);
    return null;
  }

  Future<String?> cadastrar({
    required String nome,
    required String email,
    required String cpf,
    required String telefone,
    required String endereco,
    required String senha,
    required String pergunta,
    required String resposta,
  }) async {
    if (await _service.emailExiste(email)) {
      return 'Este e-mail já está cadastrado.';
    }
    await _service.cadastrar(
      nome: nome,
      email: email,
      cpf: cpf,
      telefone: telefone,
      endereco: endereco,
      senha: senha,
      pergunta: pergunta,
      resposta: resposta,
    );
    return null;
  }

  Future<String?> buscarPergunta(String email) {
    return _service.buscarPergunta(email);
  }

  Future<String?> redefinirSenha({
    required String email,
    required String resposta,
    required String novaSenha,
  }) async {
    final alterou = await _service.redefinirSenha(
      email: email,
      resposta: resposta,
      novaSenha: novaSenha,
    );
    if (!alterou) {
      return 'Resposta de segurança incorreta.';
    }
    return null;
  }

  Future<void> sair() async {
    usuarioAtual = null;
    await _service.limparSessao();
  }
}
