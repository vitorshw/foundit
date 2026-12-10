import 'package:material_ui/material_ui.dart';

import '../controllers/autenticacao_controller.dart';
import '../utils/constantes.dart';
import '../utils/validadores.dart';
import 'admin_home_view.dart';
import 'cadastro_view.dart';
import 'home_view.dart';
import 'recuperar_senha_view.dart';

class LoginView extends StatefulWidget {
  final AutenticacaoController? controller;

  const LoginView({super.key, this.controller});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  late final AutenticacaoController _controller;
  bool _carregando = false;
  bool _mostrarSenha = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AutenticacaoController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _carregando = true;
    });
    final erro = await _controller.entrar(
      email: _emailController.text,
      senha: _senhaController.text,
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
    final usuario = _controller.usuarioAtual!;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => usuario.ehAdmin
            ? AdminHomeView(usuario: usuario)
            : HomeView(usuario: usuario),
      ),
      (rota) => false,
    );
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem)),
    );
  }

  Future<void> _abrirCadastro() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CadastroView()),
    );
  }

  Future<void> _abrirRecuperarSenha() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecuperarSenhaView()),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 88,
                    semanticLabel: 'Logo do Found.it',
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Found.it',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: corPrincipal,
                    ),
                  ),
                  const Text(
                    'Sistema de achados e perdidos',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 24),
                  Container(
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Entrar na sua conta',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: Validadores.email,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _senhaController,
                            obscureText: !_mostrarSenha,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _entrar(),
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _mostrarSenha
                                    ? 'Ocultar senha'
                                    : 'Mostrar senha',
                                onPressed: () {
                                  setState(() {
                                    _mostrarSenha = !_mostrarSenha;
                                  });
                                },
                                icon: Icon(
                                  _mostrarSenha
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
                            ),
                            validator: Validadores.senha,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  _carregando ? null : _abrirRecuperarSenha,
                              child: const Text('Esqueci minha senha'),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: _carregando ? null : _entrar,
                            child: _carregando
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Entrar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Ainda não tem conta?'),
                      TextButton(
                        onPressed: _carregando ? null : _abrirCadastro,
                        child: const Text('Criar conta'),
                      ),
                    ],
                  ),
                   const SizedBox(height: 4),
                 ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
