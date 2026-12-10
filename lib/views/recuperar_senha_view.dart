import 'package:material_ui/material_ui.dart';

import '../controllers/autenticacao_controller.dart';
import '../utils/validadores.dart';

class RecuperarSenhaView extends StatefulWidget {
  const RecuperarSenhaView({super.key});

  @override
  State<RecuperarSenhaView> createState() => _RecuperarSenhaViewState();
}

class _RecuperarSenhaViewState extends State<RecuperarSenhaView> {
  final _formEmailKey = GlobalKey<FormState>();
  final _formSenhaKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _respostaController = TextEditingController();
  final _senhaController = TextEditingController();
  final _confirmarController = TextEditingController();

  final _controller = AutenticacaoController();
  String? _pergunta;
  int _etapa = 1;
  bool _carregando = false;

  @override
  void dispose() {
    _emailController.dispose();
    _respostaController.dispose();
    _senhaController.dispose();
    _confirmarController.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (!_formEmailKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _carregando = true;
    });
    final pergunta = await _controller.buscarPergunta(_emailController.text);
    if (!mounted) {
      return;
    }
    setState(() {
      _carregando = false;
    });
    if (pergunta == null) {
      _mostrarMensagem('E-mail não encontrado.');
      return;
    }
    setState(() {
      _pergunta = pergunta;
      _etapa = 2;
    });
  }

  Future<void> _alterarSenha() async {
    if (!_formSenhaKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _carregando = true;
    });
    final erro = await _controller.redefinirSenha(
      email: _emailController.text,
      resposta: _respostaController.text,
      novaSenha: _senhaController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _carregando = false;
    });
    if (erro != null) {
      _mostrarMensagem(erro);
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Senha alterada'),
          content: const Text('Sua senha foi alterada. Use a nova senha para entrar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar senha'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: _etapa == 1 ? _construirEtapaEmail() : _construirEtapaSenha(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirEtapaEmail() {
    return Form(
      key: _formEmailKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Informe o e-mail da sua conta',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Vamos buscar a pergunta de segurança escolhida no cadastro.',
            style: TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _continuar(),
            decoration: const InputDecoration(
              labelText: 'E-mail',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: Validadores.email,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _carregando ? null : _continuar,
            child: _carregando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Continuar'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _carregando ? null : () => Navigator.of(context).pop(),
            child: const Text('Voltar ao login'),
          ),
        ],
      ),
    );
  }

  Widget _construirEtapaSenha() {
    return Form(
      key: _formSenhaKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Criar nova senha',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            _emailController.text,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pergunta de segurança',
                  style: TextStyle(fontSize: 11, color: Colors.black45),
                ),
                const SizedBox(height: 4),
                Text(
                  _pergunta ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _respostaController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Sua resposta',
              prefixIcon: Icon(Icons.key_outlined),
            ),
            validator: (valor) =>
                Validadores.obrigatorio(valor, 'a resposta'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _senhaController,
            obscureText: true,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Nova senha',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            validator: Validadores.senha,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _confirmarController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Confirmar nova senha',
              prefixIcon: Icon(Icons.lock_reset),
            ),
            validator: (valor) => Validadores.confirmarSenha(
              valor,
              _senhaController.text,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _carregando ? null : _alterarSenha,
            child: _carregando
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Alterar senha'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _carregando
                ? null
                : () {
                    setState(() {
                      _etapa = 1;
                    });
                  },
            child: const Text('Usar outro e-mail'),
          ),
        ],
      ),
    );
  }
}
